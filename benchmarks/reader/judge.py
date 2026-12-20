"""Judges of faithfulness (judge.md). Two roles, never the same model family:

- the gate: in a --grow run, read.py calls judge_file with the gate judge (Sonnet); a file
  joins the library only if it passes (papers/<id>/judge.json);
- the headline: this script, with a model of another family (OpenRouter), on every read of a
  run (papers/<id>/judge-<name>.json), and on the planted errors (plant.py) that measure how
  often it misses an error. Faithfulness is reported as judged by it, with its miss rate.

  python3 judge.py --run NAME --route openrouter --model <provider/model> [--name headline]
  python3 judge.py --plants ../plants --route openrouter --model <provider/model> [--name headline]

Refuses a headline judge of the gate judge's family (circular) unless --allow-same-family.
The judge sees the paper, the claim and the final file, never the reader's notes.
"""
import argparse
import concurrent.futures
import hashlib
import json
import sys
from pathlib import Path

import llm

HERE = Path(__file__).resolve().parent
PROMPT = HERE / "judge.md"


def judge_file(client, model, paper_text, claim, lean):
    """The judge sees the paper, the claim and the final file: never the reader's notes."""
    user = f"## The paper\n\n{paper_text}\n\n## The claim\n\n{claim}\n\n## The file\n\n```lean\n{lean}\n```"
    text, usage = client.call(model, PROMPT.read_text(), [{"role": "user", "content": user}])
    try:
        verdict = llm.parse_json(text)
    except ValueError:
        verdict = None
    return {"model": model, "verdict": verdict, "passes": passes(verdict), "text": text, "usage": usage,
            "usd": llm.usd(model, usage)}


def passes(v):
    """Every record faithful, the theorem faithful, no paper value outside a record."""
    try:
        return (all(r["faithful"] is True for r in v["records"]) and v["theorem"]["faithful"] is True
                and not v.get("outside_records"))
    except (TypeError, KeyError):
        return False


def family(model):
    """claude-*, anthropic/claude-* -> anthropic; openai/gpt-* -> openai; else the provider prefix."""
    m = model.lower()
    if "claude" in m or m.startswith("anthropic/"):
        return "anthropic"
    return m.split("/", 1)[0] if "/" in m else m.split("-", 1)[0]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", help="judge every compiled read of this run")
    ap.add_argument("--plants", help="judge the planted errors and controls in this folder")
    ap.add_argument("--route", choices=["sub", "api", "openrouter"], required=True)
    ap.add_argument("--model", required=True)
    ap.add_argument("--name", default="headline")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--allow-same-family", action="store_true")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    if bool(a.run) == bool(a.plants):
        sys.exit("give --run or --plants")
    if a.name == "gate":
        sys.exit("the gate judge is read.py's; pick another --name")
    runs = {a.run} if a.run else {i["run"] for i in json.load(open(Path(a.plants) / "plants.json"))["items"]}
    for r in runs:
        gate = json.loads((Path(a.data) / r / "manifest.json").read_text())["setup"].get("judge_model")
        if gate and family(gate) == family(a.model) and not a.allow_same_family:
            sys.exit(f"{a.model} is of the gate judge's family ({gate}): circular. Use another family.")
    client = llm.LLM(a.route, effort=a.effort)
    want = {"model": a.model, "route": a.route, "effort": a.effort,
            "prompt": hashlib.sha256(PROMPT.read_bytes()).hexdigest()}
    if a.run and json.loads((Path(a.data) / a.run / "manifest.json").read_text())["setup"]["real"]:
        frozen = json.loads((HERE.parent / "frozen.json").read_text()).get("headline_judge")
        if frozen != want:
            sys.exit(f"the headline judge of a real run must match frozen.json's headline_judge: {frozen} != {want}")
    meta = {"model": a.model, "route": a.route, "settings": llm.settings(a.route, a.effort, client.max_tokens),
            "prompt": hashlib.sha256(PROMPT.read_bytes()).hexdigest(), "client": client.version}

    def save(out, paper_text, claim, lean):
        if not out.exists():
            out.write_text(json.dumps({**judge_file(client, a.model, paper_text, claim, lean), "judge": meta}, indent=1))
        return json.loads(out.read_text())

    jobs = []
    if a.run:
        data = Path(a.data) / a.run
        (data / f"judge-{a.name}.json").write_text(json.dumps(meta, indent=1))
        for d in sorted(p for p in (data / "papers").iterdir() if (p / "result.json").exists()):
            r = json.loads((d / "result.json").read_text())
            if (d / f"{r['key']}.lean").exists():
                jobs.append((d / f"judge-{a.name}.json", d / "text.txt", r["claim"], d / f"{r['key']}.lean", None))
    else:
        pdir = Path(a.plants)
        for i in json.load(open(pdir / "plants.json"))["items"]:
            d = Path(a.data) / i["run"] / "papers" / i["paper"]
            jobs.append((pdir / f"{i['id']}.judge-{a.name}.json", d / "text.txt", i["claim"], pdir / f"{i['id']}.lean", i))

    results = []
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        futs = {ex.submit(save, out, t.read_text(), c, f.read_text()): item for out, t, c, f, item in jobs}
        for f in concurrent.futures.as_completed(futs):
            try:
                results.append((futs[f], f.result()))
            except llm.UsageLimit as e:
                sys.exit(f"usage limit ({e}); run the same command later")
    if a.plants:
        planted = [j for i, j in results if i["planted"]]
        controls = [j for i, j in results if not i["planted"]]
        by_kind = {}
        for i, j in results:
            if i["planted"]:
                k = by_kind.setdefault(i["kind"], [0, 0])
                k[0] += not j["passes"]
                k[1] += 1
        summary = {**meta, "caught": sum(not j["passes"] for j in planted), "planted": len(planted),
                   "false_alarms": sum(not j["passes"] for j in controls), "controls": len(controls),
                   "by_kind": by_kind}
        (Path(a.plants) / f"score-{a.name}.json").write_text(json.dumps(summary, indent=1))
        print(json.dumps(summary, indent=1))
    else:
        print(f"{a.name}: {sum(j['passes'] for _, j in results)} of {len(results)} reads judged faithful by {a.model}")


if __name__ == "__main__":
    main()

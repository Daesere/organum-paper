"""Planted errors for measuring the headline judge, made by a fixed procedure that no judge
takes part in: files compiled in a dev run are drawn by seed, and a model (plant.md) puts
one error of a given kind into each; controls are the same kind of files left unchanged.

  python3 plant.py --run DEV_RUN --out ../plants --n 40 --controls 20 --route sub [--seed 0]

Plants and controls come from dev papers only, never test papers. Each planted file must still
compile (checked in a copy of the run's library); a plant that does not compile is asked
again once, then skipped and counted. Writes <out>/plants.json and one .lean per item.
"""
import argparse
import json
import random
import shutil
import sys
from pathlib import Path

import llm
from read import run, sha

HERE = Path(__file__).resolve().parent
KINDS = ["value", "unit", "subject", "condition", "source", "claim stronger", "claim weaker", "outside record"]


def compiles(lib, key, lean):
    """Build the planted file in place of the original, in the copy; put the original back."""
    path = lib / "Organum" / f"{key}.lean"
    original = path.read_text() if path.exists() else None
    try:
        path.write_text(lean)
        rc, out = run(["lake", "build", f"Organum.{key}"], lib)
        return rc == 0, out
    finally:
        if original is None:
            path.unlink(missing_ok=True)
        else:
            path.write_text(original)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True, help="a dev run")
    ap.add_argument("--out", required=True)
    ap.add_argument("--n", type=int, default=40)
    ap.add_argument("--controls", type=int, default=20)
    ap.add_argument("--route", choices=["sub", "api"], required=True)
    ap.add_argument("--model", default="claude-opus-5-5", help="the plant maker")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    data = Path(a.data) / a.run
    if json.loads((data / "manifest.json").read_text())["setup"]["real"]:
        sys.exit("plants come from dev runs only")
    test_f = HERE.parent / "test.json"
    test = {p["id"] for p in json.load(open(test_f))["papers"]} if test_f.exists() else set()
    files = []
    for d in sorted((data / "papers").iterdir()):
        r = json.loads((d / "result.json").read_text()) if (d / "result.json").exists() else {}
        if r.get("status") in ("proved", "negation proved") and r["id"] not in test:
            files.append((d, r))
    if not files:
        sys.exit("no compiled files in that run")
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    lib = out / "library"
    if not lib.exists():
        shutil.copytree(data / "library", lib, symlinks=True)
    rnd = random.Random(a.seed)
    picks = [rnd.choice(files) for _ in range(a.n + a.controls)]      # with replacement when files are few
    prompt = (HERE / "plant.md").read_text()
    client = llm.LLM(a.route, effort=a.effort)
    items, skipped = [], 0
    for i, (d, r) in enumerate(picks):
        key, lean = r["key"], (d / f"{r['key']}.lean").read_text()
        item = {"id": f"P{i:03d}", "run": a.run, "paper": r["id"], "key": key, "claim": r["claim"]}
        if i >= a.n:
            (out / f"{item['id']}.lean").write_text(lean)
            items.append({**item, "planted": False})
            continue
        kind = KINDS[i % len(KINDS)]
        cache = out / f"{item['id']}.reply.json"
        turns = [{"role": "user", "content": f"## The paper\n\n{(d / 'text.txt').read_text()}\n\n## The claim\n\n"
                  f"{r['claim']}\n\n## The file\n\n```lean\n{lean}\n```\n\n## The kind of error\n\n{kind}"}]
        done = None
        for attempt in range(2):
            f = cache.with_suffix(f".{attempt}.json")
            if not f.exists():
                text, usage = client.call(a.model, prompt, turns)
                f.write_text(json.dumps({"text": text, "usage": usage}))
            text = json.loads(f.read_text())["text"]
            leans = llm.blocks(text, "lean")
            if leans and leans[-1].strip() != lean.strip():
                ok, errs = compiles(lib, key, leans[-1])
                if ok:
                    try:
                        desc = llm.parse_json(text).get("description", "")
                    except ValueError:
                        desc = ""
                    done = (leans[-1], desc)
                    break
            else:
                errs = "no changed file in the reply"
            turns = turns + [{"role": "assistant", "content": text},
                             {"role": "user", "content": f"That file was not accepted:\n\n{errs[:6000]}\n\nReply again."}]
        if not done:
            skipped += 1
            continue
        (out / f"{item['id']}.lean").write_text(done[0])
        items.append({**item, "planted": True, "kind": kind, "description": done[1]})
    json.dump({"run": a.run, "seed": a.seed, "maker": a.model, "plant_prompt": sha((HERE / "plant.md").read_bytes()),
               "skipped": skipped, "items": items}, open(out / "plants.json", "w"), indent=1)
    print(f"{sum(i['planted'] for i in items)} plants, {sum(not i['planted'] for i in items)} controls, "
          f"{skipped} skipped -> {out / 'plants.json'}")


if __name__ == "__main__":
    main()

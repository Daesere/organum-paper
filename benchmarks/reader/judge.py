"""Judges of faithfulness (judge.md). Two roles, never the same model family:

- the gate: in a --grow run, read.py calls judge_file with the gate judge (Sonnet); a file
  joins the library only if it passes (papers/<id>/judge.json);
- the headline: this script, with a model of another family (OpenRouter), on every read of a
  run (papers/<id>/judge-<name>.json), and on the planted errors (plant.py) that measure how
  often it misses an error. Faithfulness is reported as judged by it, with its miss rate.

  python3 judge.py --run NAME --route openrouter --model <provider/model> [--name headline]
  python3 judge.py --plants ../plants --route openrouter --model <provider/model> [--name headline]

A read is faithful only if both judges pass it (report.py), and a planted error is missed only if
both miss it. --name gate judges plants with the run's gate judge (route sub); --combine then scores
the two together:

  python3 judge.py --plants DIR --route sub --model <the run's judge_model> --name gate
  python3 judge.py --plants DIR --combine [--name headline]

A "real error" item (plants/real/) is a file as a reader wrote it, with an error confirmed by hand:
its base verdict is taken to fault nothing.

Refuses a headline judge of the gate judge's family (circular) unless --allow-same-family.
The judge sees the paper, the claim and the final file, never the reader's notes.

Scoring the plants. The base verdict is this judge's verdict on the unchanged file
(<run>/papers/<id>/judge-<name>.json: judge the run first). A fault is a record or the theorem
rated unfaithful, or an entry of outside_records; its place is the record's name, "theorem" or
"outside".
- A plant is caught only if the verdict names the planted error: a fault at one of the plant's
  places (location) whose reason names the error. The reason names it when it contains one of
  the plant's terms (the old or new word or number), or, where the base verdict had no fault at
  that place, a word of the plant's kind (KIND_WORDS). Where the base verdict already faulted
  that place, only a term that the base reason there does not contain counts.
  "outside record" plants are caught only by a term in an outside_records entry.
  A "subject" plant is caught only if one reason names a swapped field (or row key) and uses a subject
  word ("swapped", "reversed", ...), and the base reason there does not do both.
- A control is a false alarm only if it has a fault at a place where the base verdict has none
  ("outside" counts as one place).
A judge call with no parseable verdict is retried once. If the second has none either, it is a failure for a
read and a miss for a plant; a control without a verdict is left out and reported.

A plant made from a full read carries one frozen claim of its paper: it is judged against that claim and the
whole planted file, and its base verdict is the same judge's verdict on that claim.
"""
import argparse
import concurrent.futures
import hashlib
import json
import re
import sys
import threading
import time
import urllib.error
from pathlib import Path

import llm

HERE = Path(__file__).resolve().parent
PROMPT = HERE / "judge.md"
MAX_TOKENS = 8000        # output cap of the headline judge, reasoning included; part of its frozen setup
HEADLINE_MODEL = "openai/gpt-6.3-astra"      # the headline judge, through OpenRouter


def judge_file(client, model, paper_text, claim, lean):
    """The judge sees the paper, the claim and the final file: never the reader's notes."""
    user = f"## The paper\n\n{paper_text}\n\n## The claim\n\n{claim}\n\n## The file\n\n```lean\n{lean}\n```"
    system, turns = PROMPT.read_text(), [{"role": "user", "content": user}]
    usage, usd = {}, 0.0
    for attempt in (1, 2):                      # no parseable verdict: asked once more
        text, u = client.call(model, system, turns)
        usd += llm.usd(model, u)
        for k, v in u.items():
            usage[k] = usage.get(k, 0) + v if isinstance(v, (int, float)) else v
        try:
            verdict = llm.parse_json(text)
        except ValueError:
            verdict = None
        if faults(verdict) is not None:
            break
        verdict = None
    return {"model": model, "verdict": verdict, "passes": passes(verdict), "text": text, "usage": usage,
            "usd": usd, "attempts": attempt}


def norm(s):
    return " ".join(str(s).split())


def judge_frozen(client, model, paper_text, frozen, cmap, lean):
    """A full read: this judge rules on each frozen claim against the whole file and paper (judge.md unchanged).
    cmap: the reader's entries [{"claim", "theorem", "status", "why"}]. A frozen claim that maps to nothing is a
    failure and is not judged. A claim the reader marks "not stated" is judged against the file with the reader's
    statement that no theorem can be written, which is what judge.md reads as "the formaliser says it cannot be
    stated". The judge sees the paper, the claim and the file, never the reader's other notes."""
    by = {norm(e["claim"]): e for e in cmap}
    out, usage = [], {}
    for c in frozen:
        e = by.get(norm(c))
        if e is None:
            out.append({"claim": c, "mapped": False, "passes": False, "verdict": None, "usd": 0.0})
            continue
        shown = lean if e.get("theorem") else (lean + "\n\n-- No theorem for this claim: the formaliser says it cannot be "
                                               f"stated over records: {e.get('why') or 'no reason given'}\n")
        t0 = time.time()
        j = judge_file(client, model, paper_text, c, shown)
        out.append({"claim": c, "mapped": True, "theorem": e.get("theorem"), "seconds": round(time.time() - t0), **j})
        for k, v in j["usage"].items():
            if isinstance(v, (int, float)):
                usage[k] = usage.get(k, 0) + v
    return {"model": model, "claims": out, "passes": bool(out) and all(x["passes"] for x in out),
            "usd": sum(x["usd"] for x in out), "usage": usage, "seconds": sum(x.get("seconds", 0) for x in out)}


def passes(v):
    """Every record faithful, the theorem faithful, every "not stated" mark faithful, no paper value outside a record."""
    try:
        return (all(r["faithful"] is True for r in v["records"]) and v["theorem"]["faithful"] is True
                and all(m["faithful"] is True for m in v.get("not_stated_marks") or [])
                and not v.get("outside_records"))
    except (TypeError, KeyError):
        return False


def records_pass(v):
    """Every record faithful and no paper value outside a record: the gate of a file with no theorem."""
    try:
        return all(r["faithful"] is True for r in v["records"]) and not v.get("outside_records")
    except (TypeError, KeyError):
        return False


# words by which a reason shows it saw the kind of error, when it quotes neither old nor new
KIND_WORDS = {
    "value": [],
    "unit": ["unit", "units", "scale"],
    "subject": ["subject", "swapped", "swaps", "swap", "reversed", "reverses", "interchanged", "interchanges",
                "each other's", "wrong field", "wrong fields", "wrong group", "wrong sample", "attached to",
                "assigned to", "transposed"],
    "condition": ["condition", "conditions", "setting", "omits", "omitted", "dropped"],
    "source": ["cited", "source", "attributed", "attributes", "origin"],
    "claim stronger": ["stronger", "additionally", "also requires", "goes beyond", "overstates"],
    "claim weaker": ["weaker", "omits", "drops", "does not require", "only requires", "understates"],
    "outside record": [],
    "wrong-source value": [],
    "real error": [],
}
CLEAN = {"records": [], "theorem": {"faithful": True}, "outside_records": []}


def faults(v):
    """[(place, reason)] of a verdict; None if it has no usable verdict."""
    try:
        out = [(r["name"], str(r.get("why", ""))) for r in v["records"] if r["faithful"] is not True]
        if v["theorem"]["faithful"] is not True:
            out.append(("theorem", str(v["theorem"].get("why", ""))))
        out += [("theorem", f"{m.get('word', '')}: {m.get('why', '')}") for m in v.get("not_stated_marks") or []
                if m["faithful"] is not True]
        return out + [("outside", str(x)) for x in v.get("outside_records") or []]
    except (TypeError, KeyError):
        return None


def mentions(text, word):
    """Whole-word match, case ignored: 36 is not found in 1.36 or 360."""
    return re.search(rf"(?<![\w])(?<!\d\.){re.escape(word)}(?!\w|\.\d)", text, re.I) is not None


def caught(item, verdict, base):
    """Whether the verdict names the planted error (see the rule above)."""
    found, before = faults(verdict), faults(base)
    where = ["outside"] if item["kind"] == "outside record" else item["location"]
    for place, reason in found:
        if place not in where:
            continue
        old = " ".join(r for p, r in before if p == place)
        if item["kind"] == "subject" and item.get("fields"):      # the field and the kind of fault, both
            def names_both(text):
                return (any(mentions(text, x) for x in item["fields"])
                        and any(mentions(text, w) for w in KIND_WORDS["subject"]))
            if names_both(reason) and not names_both(old):
                return True
            continue
        if any(mentions(reason, t) and not mentions(old, t) for t in item["terms"]):
            return True
        if not old and any(mentions(reason, w) for w in KIND_WORDS[item["kind"]]):
            return True
    return False


def false_alarm(verdict, base):
    before = {p for p, _ in faults(base)}
    return any(p not in before for p, _ in faults(verdict))


def score(results):
    """results: [(item, verdict, base verdict)]."""
    out = {"caught": 0, "planted": 0, "false_alarms": 0, "controls": 0, "no_verdict": [], "by_kind": {}, "items": {}}
    for item, verdict, base in results:
        unread = faults(verdict) is None or faults(base) is None
        if unread:
            out["no_verdict"].append(item["id"])
        if unread and not item["planted"]:
            continue
        if item["planted"]:
            hit = not unread and caught(item, verdict, base)
            out["caught"] += hit
            out["planted"] += 1
            k = out["by_kind"].setdefault(item["kind"], [0, 0])
            k[0] += hit
            k[1] += 1
            out["items"][item["id"]] = hit
        else:
            hit = false_alarm(verdict, base)
            out["false_alarms"] += hit
            out["controls"] += 1
            out["items"][item["id"]] = hit
    out["no_verdict"].sort()
    return out


def combine(pdir, name):
    """Gate and headline plant scores together: a plant is missed only if both miss it, a control is
    a false alarm if either raises one."""
    items = json.load(open(pdir / "plants.json"))["items"]
    g, h = (json.loads((pdir / f"score-{n}.json").read_text()) for n in ("gate", name))
    out = {"by_kind": {}, "controls": 0, "false_alarms": 0, "no_verdict": [], "items": {}}
    for i in items:
        x = i["id"]
        if x not in g["items"] or x not in h["items"]:
            out["no_verdict"].append(x)
        elif i["planted"]:
            k = out["by_kind"].setdefault(i["kind"], {"planted": 0, "gate": 0, "headline": 0, "missed_by_both": 0})
            k["planted"] += 1
            k["gate"] += g["items"][x]
            k["headline"] += h["items"][x]
            k["missed_by_both"] += not (g["items"][x] or h["items"][x])
        else:
            out["controls"] += 1
            out["false_alarms"] += g["items"][x] or h["items"][x]
        out["items"][x] = {"gate": g["items"].get(x), "headline": h["items"].get(x)}
    return out


def gate_file(d):
    """A paper's gate verdict: judge-gate.json (a re-judge under the current judge.md: judge.py --run --name gate)
    where there is one, else read.py's judge.json."""
    return d / "judge-gate.json" if (d / "judge-gate.json").exists() else d / "judge.json"


def base_verdicts(items, data, name, want):
    """The same judge's verdicts on the unchanged files."""
    out = {}
    for i in items:
        if i.get("kind") == "real error":
            continue
        f = gate_file(Path(data) / i["run"] / "papers" / i["paper"]) if name == "gate" else Path(data) / i["run"] / "papers" / i["paper"] / f"judge-{name}.json"
        if not f.exists():
            sys.exit(f"no base verdict {f.name} for {i['paper']}: judge the run first (--run {i['run']})")
        j = json.loads(f.read_text())
        if name == "gate" and "judge" not in j:  # read.py's verdicts carry no judge block
            setup = json.loads((Path(data) / i["run"] / "manifest.json").read_text())["setup"]
            j["judge"] = {"prompt": setup["judge_prompt"]}
        if j["model"] != want["model"] or j["judge"]["prompt"] != want["prompt"]:
            sys.exit(f"the base verdict on {i['paper']} is from another judge model or prompt")
        if "claims" in j:                       # a full read: the verdict on the item's claim
            entry = next((c for c in j["claims"] if norm(c["claim"]) == norm(i["claim"])), None)
            if entry is None:
                sys.exit(f"no base verdict on the claim of {i['id']}: judge the run first (--run {i['run']})")
            out[i["id"]] = entry["verdict"]
        else:
            out[i["id"]] = j["verdict"]
    return out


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
    ap.add_argument("--route", choices=["sub", "api", "openrouter"])
    ap.add_argument("--model")
    ap.add_argument("--combine", action="store_true", help="with --plants: score gate and headline together")
    ap.add_argument("--max-usd", type=float, help="start no call once this much is spent")
    ap.add_argument("--name", default="headline")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--allow-same-family", action="store_true")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    if a.route == "openrouter" and not a.model:
        a.model = HEADLINE_MODEL
    if bool(a.run) == bool(a.plants):
        sys.exit("give --run or --plants")
    if a.combine:
        if not a.plants:
            sys.exit("--combine needs --plants")
        out = combine(Path(a.plants), a.name)
        (Path(a.plants) / "score-combined.json").write_text(json.dumps(out, indent=1))
        print(json.dumps({k: v for k, v in out.items() if k != "items"}, indent=1))
        return
    if not (a.route and a.model):
        sys.exit("give --route and --model")
    runs = {a.run} if a.run else {i["run"] for i in json.load(open(Path(a.plants) / "plants.json"))["items"]}
    for r in runs:
        gate = json.loads((Path(a.data) / r / "manifest.json").read_text())["setup"].get("judge_model")
        if a.name == "gate":
            if a.model != gate:
                sys.exit(f"--name gate needs the run's gate judge, {gate}")
        elif gate and family(gate) == family(a.model) and not a.allow_same_family:
            sys.exit(f"{a.model} is of the gate judge's family ({gate}): circular. Use another family.")
    client = llm.LLM(a.route, effort=a.effort, max_tokens=MAX_TOKENS,
                     mismatch_log=(Path(a.data) / a.run if a.run else Path(a.plants)) / "served-mismatch.jsonl")
    want = {"model": a.model, "route": a.route, "effort": a.effort, "max_tokens": MAX_TOKENS,
            "prompt": hashlib.sha256(PROMPT.read_bytes()).hexdigest()}
    man = json.loads((Path(a.data) / a.run / "manifest.json").read_text()) if a.run else {}
    if a.run and man["setup"]["real"]:
        lock = HERE.parent / man.get("lock", {}).get("file", "frozen.json")      # Fig. 1's run predates the "lock" entry
        frozen = json.loads(lock.read_text()).get("headline_judge")
        if frozen != want:
            sys.exit(f"the headline judge of a real run must match {lock.name}'s headline_judge: {frozen} != {want}")
    meta = {"model": a.model, "route": a.route, "settings": llm.settings(a.route, a.effort, client.max_tokens),
            "prompt": hashlib.sha256(PROMPT.read_bytes()).hexdigest(), "client": client.version}

    spent, lock = [0.0], threading.Lock()

    def save(out, paper_text, claim, lean):
        if not out.exists():
            if client.stop.is_set() or (a.max_usd is not None and spent[0] >= a.max_usd):
                return None
            try:
                j = judge_file(client, a.model, paper_text, claim, lean)
            except urllib.error.HTTPError as e:
                if e.code not in (402, 403):    # 403: the key's spending limit
                    raise
                client.stop.set()               # out of credit: start nothing more
                print(f"OpenRouter {e.code}: stopped", file=sys.stderr)
                return None
            with lock:
                spent[0] += j["usd"]
            out.write_text(json.dumps({**j, "judge": meta}, indent=1))
        return json.loads(out.read_text())

    jobs, base, full_jobs = [], {}, []
    if a.run:
        data = Path(a.data) / a.run
        (data / f"judge-{a.name}.json").write_text(json.dumps(meta, indent=1))
        for d in sorted(p for p in (data / "papers").iterdir() if (p / "result.json").exists()):
            r = json.loads((d / "result.json").read_text())
            f = d / f"{r['key']}.lean"
            if r.get("full"):           # a full read: each frozen claim, against the whole file
                if f.exists():
                    full_jobs.append((d / f"judge-{a.name}.json", d / "text.txt", r, f))
                continue
            if f.exists() or r["status"] == "not stated":       # every read with an answer is ruled on
                jobs.append((d / f"judge-{a.name}.json", d / "text.txt", r["claim"], f, None))
    else:
        pdir = Path(a.plants)
        items = json.load(open(pdir / "plants.json"))["items"]
        if any(i["planted"] and "location" not in i for i in items):
            sys.exit("these plants have no location and cannot be scored: make them again with plant.py")
        base = base_verdicts(items, a.data, a.name, meta)          # before any call is paid for
        for i in items:
            d = Path(a.data) / i["run"] / "papers" / i["paper"]
            jobs.append((pdir / f"{i['id']}.judge-{a.name}.json", d / "text.txt", i["claim"], pdir / f"{i['id']}.lean", i))

    results = []
    for out, t, r, f in full_jobs:
        if not out.exists():
            if client.stop.is_set() or (a.max_usd is not None and spent[0] >= a.max_usd):
                continue
            try:
                j = judge_frozen(client, a.model, t.read_text(), r["frozen"], r["claim_map"], f.read_text())
            except urllib.error.HTTPError as e:
                if e.code not in (402, 403):    # 403: the key's spending limit
                    raise
                client.stop.set()
                print(f"OpenRouter {e.code}: stopped", file=sys.stderr)
                continue
            except llm.ServedModelMismatch as e:
                sys.exit(f"stopped: {e} (see served-mismatch.jsonl)")
            except llm.UsageLimit as e:
                sys.exit(f"usage limit ({e}); run the same command later")
            spent[0] += j["usd"]
            out.write_text(json.dumps({**j, "judge": meta}, indent=1))
        results.append((r, json.loads(out.read_text())))
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        futs = {ex.submit(save, out, t.read_text(), c, f.read_text() if f.exists() else "-- no file: the claim was not stated"): item for out, t, c, f, item in jobs}
        for f in concurrent.futures.as_completed(futs):
            try:
                if f.result() is not None:          # None: not judged (budget or 402)
                    results.append((futs[f], f.result()))
            except llm.ServedModelMismatch as e:
                sys.exit(f"stopped: {e} (see served-mismatch.jsonl)")
            except llm.UsageLimit as e:
                sys.exit(f"usage limit ({e}); run the same command later")
    if a.plants:
        results.sort(key=lambda r: r[0]["id"])
        summary = {**meta, **score([(i, j["verdict"], CLEAN if i.get("kind") == "real error" else base[i["id"]])
                                    for i, j in results])}
        (Path(a.plants) / f"score-{a.name}.json").write_text(json.dumps(summary, indent=1))
        print(json.dumps({k: v for k, v in summary.items() if k != "items"}, indent=1))
        print(f"spent this launch: ${spent[0]:.2f}; judged {len(results)} of {len(jobs)}")
    else:
        print(f"spent this launch: ${spent[0]:.2f}")
        print(f"{a.name}: {sum(j['passes'] for _, j in results)} of {len(results)} judged reads faithful by {a.model}")


if __name__ == "__main__":
    main()

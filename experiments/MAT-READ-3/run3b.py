"""MAT-READ-3b: broad candidates, stage 2 does not gate, one shared layer built once and frozen, every paper read twice on it.

Usage (python3 -u run3b.py ...), ANTHROPIC_API_KEY set:
  tables                    code only: candidates (broad rule) and the log of tables the parser misses -> 3b/candidates.json
  build                     stages 1-2 on all 20 papers (new words allowed), then ONE layer: grouping + definitions, probe, freeze
  read RUN                  RUN r1|r2: every paper read on the frozen layer (stages 1, 2 without new words, 4, 5, 6, ledger)
  sonnet RUN KEY...         stages 4-6 again with claude-sonnet-5-5 as the stage 4-5 reader, on RUN's stage 1-2 results
  pick                      the 5 papers for the Sonnet comparison (seed 0)
  opus                      claude-opus-5-5 judges a random 40 of the records the judge called "different"
Round ceiling: $20 imputed (the guard raises when the round's calls pass it). Spend is kept in 3b/spend.json.
"""
import json, os, random, re, shutil, sys, traceback, hashlib
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import llm, staged, staged_new, libindex, paperparse, candidates  # noqa: E402

H = Path.home() / "organum-data"
D = H / "mat-read-3" / "3b"
FROZEN = H / "mat-read-1d" / "frozen"
TEXTS = H / "mat-read-1" / "papers"
ORDER = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
PAPERS = [e["key"] for e in ORDER if e["kind"] == "paper" and 13 <= e["rank"] <= 32]
LNS = "W3b"
CEILING = 20.0
SPEND = D / "spend.json"


def spent_before():
    return json.loads(SPEND.read_text()) if SPEND.exists() else {}


def arm_guard(phase):
    D.mkdir(parents=True, exist_ok=True)
    llm.GUARD["limit"], llm.GUARD["spent"] = CEILING, sum(spent_before().values())
    llm.GUARD["base"] = llm.GUARD["spent"]


def log_spend(phase):
    s = spent_before()
    s[phase] = round(s.get(phase, 0) + llm.GUARD["spent"] - llm.GUARD["base"], 4)   # this process's calls added
    SPEND.write_text(json.dumps(s, indent=1) + "\n")
    print("spend by phase:", s, "total", round(sum(s.values()), 3), flush=True)


def text(key):
    return (TEXTS / f"{key}.txt").read_text()


def tables():
    out = {}
    for k in PAPERS:
        t = text(k)
        p = paperparse.parse(t)
        c = candidates.candidates_broad(p)
        out[k] = {"cands": c, "missed": candidates.missed_tables(t, p), "tables_parsed": [x["label"] for x in p["tables"]]}
        print(k, "cands", len(c), "values", sum(len(x["values"]) for x in c), "missed", out[k]["missed"]["captions_without_table"], len(out[k]["missed"]["table_like_sentences"]))
    D.mkdir(parents=True, exist_ok=True)
    (D / "candidates.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    return sum(len(v["cands"]) for v in out.values()) > 0


def restore(m, tokens):
    for k, t in tokens.items():
        s, mod = k.split("|")
        m.tally[(s, mod)] = dict(t)


def new_reader(tag, key, client, frozen, wdname):
    work = libindex.Work(FROZEN, D / "work" / wdname / key)
    return staged_new.ReaderNew(key, text(key), llm.LLM(client), work, tag=tag, lns=LNS, broad=True, frozen=frozen)


def stage12(r, prefile):
    prefile.parent.mkdir(parents=True, exist_ok=True)
    if prefile.exists():
        d = json.loads(prefile.read_text())
        r.items, r.new_words, r.log = d["items"], d["new_words"], d["log"]
        for c in r.cands:
            x = next(y for y in d["cands"] if y["id"] == c["id"])
            c["votes"], c["label"] = x["votes"], x["label"]
        restore(r.m, d["tokens"])
        return
    r.stage1()
    r.stage2()
    prefile.write_text(json.dumps({"items": r.items, "new_words": r.new_words, "log": r.log, "tokens": r.m.snapshot(),
                                   "cands": [{k: c[k] for k in ("id", "votes", "label")} for c in r.cands]}, ensure_ascii=False) + "\n")
    print("stage1-2", prefile.parent.name, r.key, "cands", len(r.cands), "items", len(r.items), r.log["labels"], f"${r.m.cost():.3f}", flush=True)


# ------------------------------------------------------------------------------------------------ build
def build():
    import anthropic
    arm_guard("build")
    client = anthropic.Anthropic(max_retries=8)
    lf = D / "layer.json"
    assert not lf.exists(), "layer already built and frozen"
    readers = {}

    def one(k):
        r = new_reader("S3bB", k, client, False, "build")
        stage12(r, D / "build_pre" / f"{k}.json")
        return k, r

    try:
        with ThreadPoolExecutor(6) as ex:
            readers = dict(ex.map(one, PAPERS))
        for r in readers.values():
            r.propose()
        proposals = [p for r in readers.values() for p in r.proposals.values()]
        items = {(r.key, it["id"]): it for r in readers.values() for it in r.items}
        layer_dir = D / "layer_work"
        shutil.rmtree(layer_dir, ignore_errors=True)
        layer = libindex.Work(FROZEN, layer_dir)
        m = llm.LLM(client)

        def sites_of(pid):
            p = next(x for x in proposals if x["pid"] == pid)
            out = []
            for iid in p["sites"]:
                it = items[(p["paper"], iid)]
                libw = [w for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str) and not w.startswith("@") and w not in ("PUnit", "none")]
                out.append((p["paper"], iid, it["quote"], it["what"], libw))
            return out

        log = staged_new.group_and_define(proposals, sites_of, m, layer, LNS, next(iter(readers.values())).core_text())
        okm = [c["module"] for c in log["concepts"] if c["ok"]]
        log["probe_ok"], log["probe_out"] = layer.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in okm))
        files = sorted((layer_dir / "Reading").glob(f"{LNS}C*.lean"))
        log["frozen_sha256"] = {f.name: hashlib.sha256(f.read_bytes()).hexdigest() for f in files if f.stem in okm}
        d = {"log": log, "modules": okm, "tokens": m.snapshot(), "cost_usd": m.cost()}
        if not log["probe_ok"]:
            (D / "layer_FAILED.json").write_text(json.dumps(d, indent=1, ensure_ascii=False) + "\n")
            sys.exit("LAYER PROBE FAILED: " + log["probe_out"][:600])
        lf.write_text(json.dumps(d, indent=1, ensure_ascii=False) + "\n")
        build_cost = sum(r.m.cost() for r in readers.values())
        print("BUILD proposals", log["proposals"], "concepts", len(log["concepts"]), "defined", log.get("defined"),
              f"layer ${m.cost():.3f} stage 1-2 ${build_cost:.3f}", flush=True)
    finally:
        log_spend("build")


def open_layer():
    d = json.loads((D / "layer.json").read_text())
    layer = libindex.Work(FROZEN, D / "layer_work")
    layer.own = list(d["modules"])
    for f in sorted((D / "layer_work" / "Reading").glob(f"{LNS}C*.lean")):        # frozen: sources must be what was probed
        if f.stem in d["modules"]:
            assert hashlib.sha256(f.read_bytes()).hexdigest() == d["log"]["frozen_sha256"][f.name], f"layer file changed: {f.name}"
    return layer, d


# ------------------------------------------------------------------------------------------------ reads
def finish(r, out, arm, run, variant=""):
    err = None
    try:
        r.stage4(); r.stage5(); r.stage6(); r.ledger()
    except Exception as e:
        err = f"{type(e).__name__}: {e}"
        if "APIStatusError" in str(type(e).__mro__) or "APIConnectionError" in str(type(e).__mro__):
            print("API failure, not recorded (rerun resumes):", r.key, err[:100], flush=True)
            return
        if not isinstance(e, staged.LedgerError):
            err += "\n" + traceback.format_exc()[-1500:]
    res = r.result()
    res.update({"arm": arm, "run": run, "error": err, "tokens": r.m.snapshot(), "cost_usd": r.m.cost()})
    out.write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    led = r.log.get("ledger", {})
    print("done", arm, run, r.key, "items", led.get("items_in"), "rec", led.get("record"), "claims", sum(led.get(k, 0) for k in ("claim proved", "claim disproved", "claim open")),
          "closes", led.get("closes"), f"${r.m.cost():.3f}", "ERR" if err else "", flush=True)
    shutil.rmtree(r.work.work, ignore_errors=True)


def read(run, keys=None, sonnet=False):
    import anthropic
    client = anthropic.Anthropic(max_retries=8)
    layer, ld = open_layer()
    phase = f"{'sonnet' if sonnet else 'read'}_{run}"
    arm_guard(phase)
    keys = keys or PAPERS
    outdir = D / (f"read_{run}_sonnet" if sonnet else f"read_{run}")
    outdir.mkdir(parents=True, exist_ok=True)

    def one(k):
        out = outdir / f"{k}.json"
        if out.exists():
            return
        r = new_reader(f"S3b{run}", k, client, True, phase)
        r.adopt(layer, LNS)                       # the frozen layer's words are in stage 2's index
        stage12(r, D / f"read_{run}_pre" / f"{k}.json")
        if sonnet:
            r.model45 = llm.SONNET
        r.propose()
        finish(r, out, "3b" + ("_sonnet" if sonnet else ""), run)

    try:
        with ThreadPoolExecutor(6) as ex:
            list(ex.map(one, keys))
    finally:
        log_spend(phase)
        shutil.rmtree(D / "work" / phase, ignore_errors=True)


# ------------------------------------------------------------------------------------------------ the 5 papers and Opus
def load(d):
    d = Path(d)
    return {f.stem: json.loads(f.read_text()) for f in sorted(d.glob("*.json"))} if d.exists() else {}


def pick():
    """5 papers for the Sonnet comparison: seed 0, among papers with at least 5 items labelled data or both in each of the two reads."""
    elig = []
    for k in PAPERS:
        ok = True
        for run in ("r1", "r2"):
            r = load(D / f"read_{run}").get(k)
            ok &= bool(r) and sum(1 for i in r["items"] if i["kind"] == "data") >= 5
        if ok:
            elig.append(k)
    chosen = sorted(random.Random(0).sample(elig, min(5, len(elig))))
    (D / "sonnet_papers.json").write_text(json.dumps({"eligible": elig, "chosen": chosen}) + "\n")
    print("eligible", len(elig), "chosen", chosen)
    return chosen


P_OPUS = """Below are records written from a paper and judged "different" by a judge. For each, you see the sentence (or table row) with the
paragraph or table around it, the record as fields, a plain restatement of the record, and the judge's reason. Decide which it is:
- "wrong record": the record (its value, unit, subject, quantity or conditions) misstates what the sentence or its surroundings say;
- "strict judge": the record is a fair reading of the text and the judge objected to something the text supports, the sentence leaves to the
  rest of the paper, or the restatement's wording rather than the record;
- "unclear": the text does not settle it.
Reply with a JSON list in a single ```json block: {"id": "...", "verdict": "wrong record|strict judge|unclear", "line": "<one line why>"}.

%s"""


def opus():
    import anthropic
    arm_guard("opus")
    client = anthropic.Anthropic(max_retries=8)
    pool = []
    for run in ("r1", "r2"):
        for k, r in load(D / f"read_{run}").items():
            for rec in r["records"]:
                if rec.get("verdict") == "different":
                    pool.append((run, k, rec))
    rng = random.Random(0)
    pick40 = rng.sample(pool, min(40, len(pool)))
    m = llm.LLM(client)
    readers = {}
    try:
        res = []
        for i in range(0, len(pick40), 10):
            b = pick40[i:i + 10]
            blk = []
            for j, (run, k, rec) in enumerate(b):
                rd = readers.setdefault(k, staged_new.ReaderNew(k, text(k), m, None, tag="x", lns=LNS, broad=True))
                blk.append(f"{j}: {rd.quote_of(rec['unit'], rec['quote'])}\n    record: {rec['fields']}\n    restatement: \"{rec['says']}\"\n    judge's reason: {rec['why']}")
            out = m.json("opus", llm.OPUS, P_OPUS % "\n".join(blk))
            ver = {str(x.get("id")): x for x in (out if isinstance(out, list) else []) if isinstance(x, dict)}
            for j, (run, k, rec) in enumerate(b):
                v = ver.get(str(j), {})
                res.append({"run": run, "paper": k, "record": rec["name"], "item": rec["item"], "quote": rec["quote"][:200], "fields": rec["fields"][:300],
                            "says": rec["says"], "judge_why": rec["why"], "opus": v.get("verdict", "no answer"), "line": v.get("line", "")})
        (D / "opus.json").write_text(json.dumps({"pool": len(pool), "sampled": len(res), "seed": 0, "rows": res, "tokens": m.snapshot(), "cost_usd": m.cost()},
                                                indent=1, ensure_ascii=False) + "\n")
        print("opus", {v: sum(x["opus"] == v for x in res) for v in {x["opus"] for x in res}}, f"${m.cost():.3f}", flush=True)
    finally:
        log_spend("opus")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "tables":
        sys.exit(0 if tables() else 1)
    if cmd in ("build", "read", "sonnet", "opus") and not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
    if cmd == "build":
        build()
    elif cmd == "read":
        read(sys.argv[2], sys.argv[3:])
    elif cmd == "sonnet":
        read(sys.argv[2], sys.argv[3:], sonnet=True)
    elif cmd == "pick":
        pick()
    elif cmd == "opus":
        opus()
    else:
        sys.exit(__doc__)

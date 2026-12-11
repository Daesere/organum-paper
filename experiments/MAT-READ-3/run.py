"""MAT-READ-3: S-new (fixed candidates, 3-run majority labels, per-layer definitions, Sonnet judge with context) vs A0 vs
MAT-READ-2's S, on the 20 MAT-READ-1d papers.

Usage (python3 -I -u run.py ...), with the `anthropic` package and ANTHROPIC_API_KEY:
  cands                       step a: candidates of the 20 papers by code (no model); writes candidates.json
  snew RUN [paper ...]        S-new, RUN in r1, r2, chk (chk: the stop check; give 2 papers). Resumes from what is on disk.
  a0 RUN                      A0 (unchanged from MAT-READ-2), RUN in r1, r2
  plant                       planted errors on S-new r1 (seed 0): 50 records, 30 claims
Everything under ~/organum-data/mat-read-3/. All arms start from the library at 7f3e2c8 (read only); nothing is merged into it;
each arm writes new words to its own namespace in its own work directory. Models see text only, through llm.LLM (harness).
"""
import json, os, shutil, sys, traceback
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import formalise, reader, llm, staged, staged_new, libindex, paperparse, candidates  # noqa: E402
import merge  # noqa: E402
from lib import Lib  # noqa: E402

H = Path.home() / "organum-data"
D = H / "mat-read-3"
FROZEN = H / "mat-read-1d" / "frozen"
TEXTS = H / "mat-read-1" / "papers"
ORDER = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
PAPERS = [e["key"] for e in ORDER if e["kind"] == "paper" and 13 <= e["rank"] <= 32]
CHK = ["2012.09314", "2103.00608"]      # the two papers MAT-READ-2's stop check used


def paper_text(key):
    return (TEXTS / f"{key}.txt").read_text()


def step_a():
    out, tot = {}, {"candidates": 0, "sentences": 0, "cells": 0, "values": 0}
    for k in PAPERS:
        c = candidates.candidates(paperparse.parse(paper_text(k)))
        out[k] = c
        tot["candidates"] += len(c); tot["values"] += sum(len(x["values"]) for x in c)
        tot["sentences"] += sum(x["kind"] == "sentence" for x in c); tot["cells"] += sum(x["kind"] == "cell" for x in c)
        print(k, "candidates", len(c), "values", sum(len(x["values"]) for x in c))
    D.mkdir(parents=True, exist_ok=True)
    (D / "candidates.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    print(tot)
    return tot["candidates"] > 0


# ------------------------------------------------------------------------------------------------ S-new
def restore(m, tokens):
    for k, t in tokens.items():
        s, mod = k.split("|")
        m.tally[(s, mod)] = dict(t)


def new_reader(run, key, client):
    lns = f"WSnew{run}"
    wd = D / "work" / f"Snew_{run}" / key
    work = libindex.Work(FROZEN, wd)
    m = llm.LLM(client)
    return staged_new.ReaderNew(key, paper_text(key), m, work, tag=f"Snew{run}", lns=lns)


def phase_a(run, key, client):
    pre = D / f"Snew_{run}_pre" / f"{key}.json"
    pre.parent.mkdir(parents=True, exist_ok=True)
    r = new_reader(run, key, client)
    if pre.exists():
        d = json.loads(pre.read_text())
        r.items, r.new_words, r.log = d["items"], d["new_words"], d["log"]
        r.votes = {c["id"]: c["votes"] for c in d["cands"]}
        for c in r.cands:
            x = next(y for y in d["cands"] if y["id"] == c["id"])
            c["votes"], c["label"] = x["votes"], x["label"]
        restore(r.m, d["tokens"])
        return r
    r.stage1()
    r.stage2()
    pre.write_text(json.dumps({"items": r.items, "new_words": r.new_words, "log": r.log, "tokens": r.m.snapshot(),
                               "cands": [{k: c[k] for k in ("id", "votes", "label")} for c in r.cands]}, ensure_ascii=False) + "\n")
    print("A", run, key, "cands", len(r.cands), "items", len(r.items), "labels", r.log["labels"], f"${r.m.cost():.3f}", flush=True)
    return r


def phase_b(run, readers, client):
    """Layer: proposals of all papers -> concepts (Sonnet, grouping) -> one definition call per concept (Sonnet)."""
    lns = f"WSnew{run}"
    lf = D / f"Snew_{run}_layer.json"
    layer = libindex.Work(FROZEN, D / "work" / f"Snew_{run}" / "_layer")
    for r in readers.values():
        r.propose()
    proposals = [p for r in readers.values() for p in r.proposals.values()]
    if lf.exists():
        d = json.loads(lf.read_text())
        for c in d["log"]["concepts"]:
            if c["ok"]:
                ok, out = layer.build(c["module"], c["src"])
                assert ok, out
        return layer, d
    items = {(r.key, it["id"]): it for r in readers.values() for it in r.items}
    m = llm.LLM(client)

    def sites_of(pid):
        p = next(x for x in proposals if x["pid"] == pid)
        out = []
        for iid in p["sites"]:
            it = items[(p["paper"], iid)]
            libw = [w for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str) and not w.startswith("@") and w != "PUnit"]
            out.append((p["paper"], iid, it["quote"], it["what"], libw))
        return out

    core = next(iter(readers.values())).core_text()
    log = staged_new.group_and_define(proposals, sites_of, m, layer, lns, core)
    okm = [c["module"] for c in log["concepts"] if c["ok"]]
    probe = "import Organum\n" + "".join(f"import Reading.{x}\n" for x in okm)       # every paper imports the layer's modules together
    log["probe_ok"], log["probe_out"] = layer.check(probe)
    d = {"log": log, "tokens": m.snapshot(), "cost_usd": m.cost()}
    if not log["probe_ok"]:
        (D / f"Snew_{run}_layer_FAILED.json").write_text(json.dumps(d, indent=1, ensure_ascii=False) + "\n")
        sys.exit("LAYER PROBE FAILED (the layer's modules do not import together): " + log["probe_out"][:600])
    lf.write_text(json.dumps(d, indent=1, ensure_ascii=False) + "\n")
    print("B", run, "proposals", log["proposals"], "concepts", len(log["concepts"]), "defined", log.get("defined"), f"${m.cost():.3f}", flush=True)
    return layer, d


def phase_c(run, r, layer, ld, client, variant=""):
    out = D / f"Snew_{run}{variant}" / f"{r.key}.json"
    if variant:
        r.model45 = llm.SONNET
    out.parent.mkdir(parents=True, exist_ok=True)
    lns = f"WSnew{run}"
    cmap = {}
    for c in ld["log"]["concepts"]:
        for pid in c["members"]:
            cmap[pid] = c["qname"] if c["ok"] else None
    r.adopt(layer, lns)
    r.apply_concepts(cmap)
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
    res.update({"arm": "Snew", "run": run, "error": err, "tokens": r.m.snapshot(), "cost_usd": r.m.cost()})
    out.write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    led = r.log.get("ledger", {})
    print("C", run, r.key, "items", led.get("items_in"), "rec", led.get("record"), "claims", sum(led.get(k, 0) for k in ("claim proved", "claim disproved", "claim open")),
          "closes", led.get("closes"), f"${r.m.cost():.3f}", "ERR" if err else "", flush=True)
    shutil.rmtree(r.work.work, ignore_errors=True)


def snew(run, keys, variant=""):
    """variant "_sonnet": stages 4-6 again with Sonnet as the stage 4-5 reader, on the stage 1-2 results and the layer
    of the same run (read from disk; the layer's modules are rebuilt by compiling, no model call)."""
    import anthropic
    client = anthropic.Anthropic(max_retries=8)
    keys = keys or PAPERS
    if variant:
        for k in keys:
            assert (D / f"Snew_{run}_pre" / f"{k}.json").exists()
        assert (D / f"Snew_{run}_layer.json").exists()
    with ThreadPoolExecutor(6) as ex:
        readers = dict(zip(keys, ex.map(lambda k: phase_a(run, k, client), keys)))
    if variant:         # the layer was defined over all 20 papers: rebuild it from every paper's pre file
        allk = PAPERS
        readers_all = dict(zip(allk, [phase_a(run, k, client) if k not in readers else readers[k] for k in allk]))
        layer, ld = phase_b(run, readers_all, client)
    else:
        layer, ld = phase_b(run, readers, client)
    with ThreadPoolExecutor(6) as ex:
        list(ex.map(lambda k: phase_c(run, readers[k], layer, ld, client, variant) if not (D / f"Snew_{run}{variant}" / f"{k}.json").exists() else None, keys))
    shutil.rmtree(D / "work" / f"Snew_{run}", ignore_errors=True)


# ------------------------------------------------------------------------------------------------ A0 (as MAT-READ-2)
def run_a0(run, key, client, base, lib):
    out = D / f"A0_{run}" / f"{key}.json"
    if out.exists():
        return
    out.parent.mkdir(parents=True, exist_ok=True)
    text = paper_text(key)
    index = merge.index_lines(lib, 9)
    r = formalise.formalise(text, base, ROOT, client, lean_path=str(FROZEN), instruction=formalise.INSTRUCTION_1D,
                            index_text=index, tool_fn=merge.definition_fn(lib, 9))
    toks = {k: sum(a[k] for a in r["attempts"]) for k in ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")}
    rec = {"paper": key, "arm": "A0", "run": run, "compiled": r["ok"], "repairs": r["repairs"], "final_lean": r["final_lean"],
           "records": (r["records"] or {}).get("obs") or [], "sources": (r["records"] or {}).get("sources") or [],
           "not_fitting": r["attempts"][-1].get("not_fitting", []), "source_failures": r["source_failures"],
           "tokens": {"a0|" + llm.HAIKU: {**toks, "calls": len(r["attempts"])}}, "cost_usd": formalise.cost(r["attempts"])}
    out.write_text(json.dumps(rec, indent=1, ensure_ascii=False) + "\n")
    print("A0", run, key, "compiled", r["ok"], "records", len(rec["records"]), "not fitting", len(rec["not_fitting"]), f"${rec['cost_usd']:.3f}", flush=True)


def a0(run, keys):
    import anthropic
    client = anthropic.Anthropic(max_retries=8)
    lib = Lib(FROZEN, ROOT)
    base = reader.public_library(ROOT)
    with ThreadPoolExecutor(8) as ex:
        for f in [ex.submit(run_a0, run, k, client, base, lib) for k in (keys or PAPERS)]:
            f.result()


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "cands":
        sys.exit(0 if step_a() else 1)
    if cmd in ("snew", "a0") and not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
    if cmd == "snew":
        snew(sys.argv[2], [a for a in sys.argv[3:] if a != "--sonnet"], "_sonnet" if "--sonnet" in sys.argv else "")
    elif cmd == "a0":
        a0(sys.argv[2], sys.argv[3:])
    elif cmd == "plant":
        import plant
        plant.main()
    else:
        sys.exit(__doc__)

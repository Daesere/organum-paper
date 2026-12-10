"""MAT-READ-2: staged reader (S) vs plain stages (A1) vs one-call reader (A0), on the 20 MAT-READ-1d papers.

Usage (python3 -I -u run.py ...), with the `anthropic` package and ANTHROPIC_API_KEY:
  libcheck                      the frozen library (7f3e2c8) holds the 12 defining sources' words
  arm ARM RUN [paper ...]       ARM in S, A1, A0; RUN in r1, r2; papers default to all 20 (resumes: finished papers are skipped)
  plant                         planted errors on S r1 (seed 0): 50 records, 30 claims
Everything under ~/organum-data/mat-read-2/. Nothing is merged into the library; every arm writes new words to its own
per-paper namespace in its own work directory. Models see text only, through llm.LLM / formalise (harness).
"""
import json, os, random, re, shutil, sys, traceback
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import formalise, reader, records, llm, staged, libindex, paperparse  # noqa: E402
import grounding, merge  # noqa: E402
from lib import Lib  # noqa: E402

H = Path.home() / "organum-data"
D = H / "mat-read-2"
FROZEN = H / "mat-read-1d" / "frozen"
TEXTS = H / "mat-read-1" / "papers"
ORDER = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
PAPERS = [e["key"] for e in ORDER if e["kind"] == "paper" and 13 <= e["rank"] <= 32]


def libcheck():
    entries = json.loads((FROZEN / "order.json").read_text())
    src = [e for e in entries if e["kind"] != "paper"]
    w = libindex.Work(FROZEN, D / "work_check")
    allw = w.words()
    rows = []
    for e in src:
        mine = [n for n, d in allw.items() if d["module"] == e["module"]]
        rows.append((e["module"], len(mine), (FROZEN / "Reading" / f"{e['module']}.olean").exists()))
    ok = len(src) == 12 and all(n > 0 and o for _, n, o in rows)
    print("defining sources:", len(src), "words:", sum(n for _, n, _ in rows), "all compiled:", all(o for *_, o in rows), "OK" if ok else "FAIL")
    for r in rows:
        print("  ", *r)
    return ok


def paper_text(key):
    return (TEXTS / f"{key}.txt").read_text()


def run_staged(arm, run, key, client, public):
    out = D / f"{arm}_{run}" / f"{key}.json"
    if out.exists():
        return
    out.parent.mkdir(parents=True, exist_ok=True)
    wd = D / "work" / f"{arm}_{run}" / key
    shutil.rmtree(wd, ignore_errors=True)
    work = libindex.Work(FROZEN, wd)
    m = llm.LLM(client)
    r = staged.Reader(key, paper_text(key), m, work, tag=f"{arm}{run}", numbered=(arm == "S"), verify=(arm == "S"), public_lib=public)
    err = None
    try:
        r.run()
    except Exception as e:           # ledger failures are kept, not hidden
        err = f"{type(e).__name__}: {e}"
        if "APIStatusError" in str(type(e).__mro__) or "APIConnectionError" in str(type(e).__mro__):
            print("API failure, not recorded (rerun resumes):", key, err[:100], flush=True)
            shutil.rmtree(wd, ignore_errors=True)
            return
        if not isinstance(e, staged.LedgerError):
            err += "\n" + traceback.format_exc()[-1500:]
        try:
            r.ledger() if arm != "S" else None
        except Exception:
            pass
    res = r.result()
    res.update({"arm": arm, "run": run, "error": err, "tokens": m.snapshot(), "cost_usd": m.cost()})
    out.write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
    led = r.log.get("ledger", {})
    print(arm, run, key, "items", led.get("items_in"), "rec", led.get("record"), "claims", sum(led.get(k, 0) for k in ("claim proved", "claim disproved", "claim open")),
          "reasons", sum((led.get("reasons") or {}).values()), "closes", led.get("closes"), f"${m.cost():.3f}", "ERR" if err else "", flush=True)
    shutil.rmtree(wd, ignore_errors=True)       # oleans are large; the Lean sources are in the result json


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


def arm(a, run, keys):
    import anthropic
    client = anthropic.Anthropic(max_retries=8)
    keys = keys or PAPERS
    if a == "A0":
        lib = Lib(FROZEN, ROOT)
        base = reader.public_library(ROOT)
        with ThreadPoolExecutor(8) as ex:
            for f in [ex.submit(run_a0, run, k, client, base, lib) for k in keys]:
                f.result()
    else:
        public = reader.public_library(ROOT)
        with ThreadPoolExecutor(6) as ex:
            for f in [ex.submit(run_staged, a, run, k, client, public) for k in keys]:
                f.result()


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "libcheck":
        sys.exit(0 if libcheck() else 1)
    elif cmd == "arm":
        if not os.environ.get("ANTHROPIC_API_KEY"):
            sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
        arm(sys.argv[2], sys.argv[3], sys.argv[4:])
    elif cmd == "plant":
        import plant
        plant.main()
    else:
        sys.exit(__doc__)

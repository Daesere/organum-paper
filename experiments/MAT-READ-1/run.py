"""MAT-READ-1: the baseline formaliser on papers 13 to 32 of the MAT-READ-0 order.

Usage: python3 -I run.py STAGE   with STAGE one of
  main    all 20 papers, one citation layer at a time (up to 8 papers at once within a layer)
  rerun   papers 13, 17, 21, 25, 29 again (up to 8 at once), with the library each saw the first time

Each paper's library is the public library plus the final Lean of every paper in the earlier layers
that compiled (shown as `-- FILE: Reading/P<id>.lean`, and importable as `Reading.P<id>` from the
compiled modules in DATA/lib). Needs `anthropic`, ANTHROPIC_API_KEY, lake. Everything goes under
~/organum-data/mat-read-1/ (papers/, lib/, runs/, reruns/).
"""
import json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness")); sys.path.insert(0, str(HERE))
from organum_harness import formalise, reader  # noqa: E402
import datacheck, grounding  # noqa: E402

DATA = Path.home() / "organum-data" / "mat-read-1"
ORDER = [e for e in json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text()) if 13 <= e["rank"] <= 32]
RERUN = [13, 17, 21, 25, 29]


def mod(key):
    return "P" + key.replace(".", "_")


def library(layer, base):
    """Public library plus the files of the compiled papers of every earlier layer, in rank order."""
    parts = [base]
    for e in ORDER:
        f = DATA / "lib" / "Reading" / f"{mod(e['key'])}.lean"
        if e["layer"] < layer and f.exists():
            parts.append(f"-- FILE: Reading/{f.name}\n{f.read_text()}")
    return "\n\n".join(parts)


def build_module(key, lean):
    d = DATA / "lib" / "Reading"; d.mkdir(parents=True, exist_ok=True)
    f = d / f"{mod(key)}.lean"; f.write_text(lean)
    env = dict(os.environ, LEAN_PATH=str(DATA / "lib") + (":" + os.environ["LEAN_PATH"] if os.environ.get("LEAN_PATH") else ""))
    p = subprocess.run(["lake", "env", "lean", "-R", str(DATA / "lib"), "-o", str(d / f"{mod(key)}.olean"), str(f)], cwd=ROOT,
                       capture_output=True, text=True, env=env)
    if p.returncode:
        f.unlink(); raise RuntimeError(p.stdout + p.stderr)


def one(e, client, store, base, outdir, *, keep_module):
    text = (DATA / "papers" / f"{e['key']}.txt").read_text()
    lib = library(e["layer"], base)
    r = formalise.formalise(text, lib, ROOT, client, lean_path=str(DATA / "lib"))
    tot = {k: sum(a[k] for a in r["attempts"]) for k in ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")}
    rec = {"rank": e["rank"], "layer": e["layer"], "paper": e["key"], "title": e["title"], "compiled": r["ok"], "repairs": r["repairs"],
           "truncations": r["truncations"], "tokens": tot, "cost_usd": formalise.cost(r["attempts"]),
           "library_chars": len(lib), "not_fitting": r["attempts"][-1].get("not_fitting", []),
           "source_failures": r["source_failures"], "final_lean": r["final_lean"],
           "records": (r["records"] or {}).get("obs"), "sources": (r["records"] or {}).get("sources"),
           "extract_error": (r["records"] or {}).get("error"),
           "attempts": [{k: v for k, v in a.items() if k != "reply"} | {"reply_chars": len(a["reply"])} for a in r["attempts"]]}
    if r["ok"]:
        rec["datacheck"] = datacheck.check_paper(store, rec["records"])      # Materials Project
        rec["grounding"] = grounding.check_paper(text, rec["sources"], rec["records"])  # paper text
    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / f"{e['key']}.json").write_text(json.dumps(rec, indent=1) + "\n")
    d, g = rec.get("datacheck", {}), rec.get("grounding", {})
    print(e["rank"], e["key"], "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], "trunc", r["truncations"],
          "records", d.get("records"), "named", d.get("named"), "checkable", d.get("checkable"), "matched", d.get("matched"),
          "grounded", g.get("grounded"),
          "srcfail", len(r["source_failures"] or []), f"${rec['cost_usd']:.4f}", flush=True)
    return rec


def main(stage):
    if not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
    import anthropic
    client = anthropic.Anthropic()
    store = datacheck.Store()
    base = reader.public_library(ROOT)
    if stage == "main":
        out, keep, groups = DATA / "runs", True, [[e for e in ORDER if e["layer"] == L] for L in sorted({e["layer"] for e in ORDER})]
    elif stage == "rerun":
        out, keep, groups = DATA / "reruns", False, [[e for e in ORDER if e["rank"] in RERUN]]
        assert all((DATA / "runs" / f"{e['key']}.json").exists() for e in ORDER), "run `main` first"
    else:
        sys.exit(__doc__)
    for grp in groups:
        todo = [e for e in grp if not (out / f"{e['key']}.json").exists()]
        with ThreadPoolExecutor(8) as ex:
            futs = [ex.submit(one, e, client, store, base, out, keep_module=keep) for e in todo]
            for f in futs:
                f.result()
        if keep:      # modules for the next layer, built once the layer is done
            for e in grp:
                rec = json.loads((out / f"{e['key']}.json").read_text())
                if rec["compiled"] and not (DATA / "lib" / "Reading" / f"{mod(e['key'])}.olean").exists():
                    build_module(e["key"], rec["final_lean"])


main(sys.argv[1] if len(sys.argv) > 1 else "")

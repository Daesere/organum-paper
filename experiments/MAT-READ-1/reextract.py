"""Recompute records, source check, Materials Project check and grounding from the saved final Lean of each run
(no model call). Usage: python3 -I reextract.py RUNS_DIR"""
import json, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent; ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness")); sys.path.insert(0, str(HERE))
from concurrent.futures import ThreadPoolExecutor
from organum_harness import formalise, records
import datacheck, grounding
DATA = Path.home() / "organum-data" / "mat-read-1"
store = datacheck.Store()

def go(f):
    r = json.loads(f.read_text())
    if not r["compiled"]:
        return
    text = (DATA / "papers" / f"{r['paper']}.txt").read_text()
    x = records.extract(r["final_lean"], ROOT, str(DATA / "lib"))
    r["records"], r["sources"], r["extract_error"] = x["obs"], x["sources"], x["error"]
    r["source_failures"] = formalise.source_check(x["sources"], x["obs"], text)
    r["datacheck"] = datacheck.check_paper(store, x["obs"])
    r["grounding"] = grounding.check_paper(text, x["sources"], x["obs"])
    f.write_text(json.dumps(r, indent=1) + "\n")
    d, g = r["datacheck"], r["grounding"]
    print(r["rank"], r["paper"], "records", d["records"], "named", d["named"], "checkable", d["checkable"], "matched", d["matched"],
          "grounded", g["grounded"], "srcfail", len(r["source_failures"]), flush=True)

files = sorted(Path(sys.argv[1]).glob("*.json"))
with ThreadPoolExecutor(8) as ex:
    list(ex.map(go, files))

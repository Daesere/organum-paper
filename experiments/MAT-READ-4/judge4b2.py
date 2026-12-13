"""MAT-READ-4b2 step 3: stage 6 (restatement with words shown by name, then the judge) and the ledger on the four saved 4b reads.

  python3 -u judge4b2.py check     no model call: what the restating model will read, and the number of batches
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u judge4b2.py run
Replies are saved after every call (judge_{run}/{paper}.json); a stopped run resumes with the same command. Writes
read_{run}/{paper}.json beside the before_judge.json it was made from, and one line per call to calls_4b2.jsonl."""
import json
import math
import os
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

D = Path.home() / "organum-data" / "mat-read-4" / "4b"
os.environ["ORG3D_D"] = str(D)
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "MAT-READ-3"))

import run3p  # noqa: E402  (also puts the harness on sys.path)
from run3p import run3d  # noqa: E402
from organum_harness import libindex, llm, staged_3c, staged_3d, staged_4b  # noqa: E402

staged_3d.Reader3d = staged_4b.Reader4b
READS = [(r, k) for r in run3d.RUNS for k in run3d.PAPERS]


def load(run_, k, known):
    saved = json.loads((D / f"read_{run_}" / f"{k}.before_judge.json").read_text())
    r = run3p.reader(k, run_, libindex.Work(run3d.FROZEN, D / "work" / run_ / k), {}, known=dict(known))
    r.known.update(staged_3c.known_units([{"concepts": json.loads((D / "units.json").read_text())["concepts"]}]))
    r.items, r.records, r.claims, r.log = saved["items"], saved["records"], saved["claims"], saved["log"]
    r.methods = saved.get("methods", r.methods)
    r.judge_path = D / f"judge_{run_}" / f"{k}.json"
    return saved, r


def judge(arg):
    (run_, k), (saved, r) = arg
    r.stage6()
    r.ledger()
    out = dict(saved, items=r.items, records=r.records, claims=r.claims, log=r.log, tokens={**saved["tokens"], **r.m.snapshot()},
               cost_usd=round(saved["cost_usd"] + r.m.cost(), 4))
    (D / f"read_{run_}" / f"{k}.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    print("done", run_, k, sum(i["status"] == "record" for i in r.items), "records kept,", sum(x.get("verdict") == "different" for x in r.records), "judged different,",
          sum(x.get("verdict") == "unclear" for x in r.records), "unclear", flush=True)


def main(cmd):
    L, known = run3d.layer()
    readers = {rk: load(*rk, known) for rk in READS}
    try:
        if cmd == "check":
            for (run_, k), (_, r) in readers.items():
                solid = sum(bool(c.get("outcome")) for c in r.claims)
                print(run_, k, len(r.records), "records,", solid, "claims:", math.ceil(len(r.records) / 25) + math.ceil(solid / 25), "batches")
                for z in r.records[:2] + [z for z in r.records if "MGGAC" in z["types"]["M"]][:2]:
                    print("   ", staged_3d.Reader3d.fields_of(r, z))
                print("    bare ⟨⟩ left:", sum("⟨⟩" in r.fields_of(z) for z in r.records))
        else:
            if run3d.ROUTE != "sub":
                sys.exit("4b2 runs on the subscription route only (ORG_ROUTE=sub)")
            llm.CALL_LOG["path"] = str(D / "calls_4b2.jsonl")
            with ThreadPoolExecutor(4) as ex:
                list(ex.map(judge, readers.items()))
    finally:
        shutil.rmtree(D / "work", ignore_errors=True)


if __name__ == "__main__":
    if sys.argv[1:] not in (["check"], ["run"]):
        sys.exit(__doc__)
    main(sys.argv[1])

"""MAT-READ-3m step 3: stage 2 only, six samples of each paper with the field lists in the index (3l's P2D) and six without (3k's).
No definition pass, no stage 4-6. The stage 1 labels are r1's of 3c (3l's r1), the same for every sample, so the numbers match.
Words are resolved by code as in the pipeline (`Reader3d.propose`).
  ORG_ROUTE=sub python3 -u run3m.py        samples already saved are skipped"""
import json
import os
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

os.environ.setdefault("ORG3D_D", str(Path.home() / "organum-data" / "mat-read-3" / "3m"))
import run3d  # noqa: E402  (also puts the harness on sys.path)
from organum_harness import libindex, llm, staged_3d  # noqa: E402

D, ARMS, N = run3d.D, {"with": True, "without": False}, 6
assert run3d.ROUTE == "sub", "3m runs on the subscription route only"


def path(arm, k, n):
    return D / arm / f"{k}_s{n}.json"


def sample(arm, k, n, L, known):
    work = libindex.Work(run3d.FROZEN, D / "work" / arm / k / f"s{n}")
    r = staged_3d.Reader3d(k, run3d.text(k), llm.LLM(None, route="sub"), work, tag=f"S3m{arm}{n}", run=f"s{n}", known=dict(known),
                           labels=run3d.labels_of("r1", k))
    r.members = ARMS[arm]
    run3d.adopt_all(r, L)
    r.stage2()
    r.propose()
    items = {}
    for it in r.items:
        o = it.get("s2")
        if it["kind"] == "data" and o and it["status"] is None and not it.get("condition_of"):
            items[it["id"]] = {"words": o["words"], "alternatives": o.get("alternatives") or [], "what": it["what"]}
    path(arm, k, n).parent.mkdir(parents=True, exist_ok=True)
    path(arm, k, n).write_text(json.dumps({"arm": arm, "paper": k, "sample": n, "numbers": r.log["counts"]["numbers"],
                                           "omitted": r.log["counts"]["stage2_omitted"], "items": items, "tokens": r.m.snapshot(),
                                           "cost_usd": r.m.cost()}, indent=1, ensure_ascii=False) + "\n")
    print("done", arm, k, n, "observations", len(items), "omitted", r.log["counts"]["stage2_omitted"], f"${r.m.cost():.3f}", flush=True)


def main():
    D.mkdir(parents=True, exist_ok=True)
    llm.SUB_LOG["path"] = str(D / "sub_command.log")
    L, known = run3d.layer()
    todo = [(a, k, n) for n in range(1, N + 1) for a in ARMS for k in run3d.PAPERS if not path(a, k, n).exists()]
    try:
        with ThreadPoolExecutor(6) as ex:
            list(ex.map(lambda j: sample(*j, L, known), todo))
        print("phase reached: done", flush=True)
    except llm.UsageLimit as e:
        (D / "STATUS.md").write_text(f"# MAT-READ-3m stopped at the usage limit\n\n{e}\n\nSaved samples are kept; run run3m.py again.\n")
        print("USAGE LIMIT: stopped; see", D / "STATUS.md", flush=True)
        sys.exit(3)
    finally:
        shutil.rmtree(D / "work", ignore_errors=True)


if __name__ == "__main__":
    main()

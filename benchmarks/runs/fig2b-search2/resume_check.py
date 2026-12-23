"""Before resuming the search pilot after a hard crash (the same rule as runs/fig2b-cx-v3/resume_check.py; combo_run.py writes files the same way).

combo_run.py counts a task as done when results/ID.json exists, and it writes replies/ID.json first and
results/ID.json last, each by a temporary file and a rename. A hard crash (the whole VM, not just the
process) can still leave a file empty or cut off, a .tmp file, or a replies file with no result. This
script finds those, moves them out of the way (nothing is deleted), and logs every task that will
therefore be rerun from its first step. It reads only the file structure: whether each file parses and
has its fields. It never prints a reply, an answer or a result.

    python3 resume_check.py ARM_DIR [ARM_DIR ...]      # writes ARM_DIR/crash-quarantine/ and ARM_DIR/crash-log.json
"""
import json, sys, time
from pathlib import Path


def ok_json(p, keys):
    try:
        v = json.loads(p.read_text())
    except (ValueError, OSError, UnicodeDecodeError):
        return False
    return isinstance(v, dict) and all(k in v for k in keys)


def check(arm):
    arm = Path(arm); rep, res = arm / "replies", arm / "results"
    q = arm / "crash-quarantine"; moved = []

    def move(p, why):
        q.mkdir(exist_ok=True)
        dst = q / f"{p.parent.name}-{p.name}"
        p.rename(dst); moved.append({"file": f"{p.parent.name}/{p.name}", "why": why, "kept_as": str(dst.relative_to(arm))})

    for d in (rep, res):
        for p in sorted(d.glob("*.tmp")):
            move(p, "temporary file left by the crash")
    rerun = set()
    for p in sorted(res.glob("*.json")):
        r = rep / p.name
        if not ok_json(p, ("final", "usd")):
            rerun.add(p.stem); move(p, "result file empty or cut off")
        elif not r.exists() or not ok_json(r, ("task", "attempts")):
            rerun.add(p.stem); move(p, "result without a whole replies file")
    for p in sorted(rep.glob("*.json")):
        if p.stem in rerun or not (res / p.name).exists():
            rerun.add(p.stem); move(p, "replies saved but no whole result (task was finishing when the crash came)")
    done = sorted(x.stem for x in res.glob("*.json"))
    log = {"checked": time.strftime("%FT%T"), "arm": arm.name, "tasks_kept": len(done),
           "rerun_from_first_step": sorted(rerun), "moved": moved,
           "note": "Tasks in flight at the crash had nothing saved; they rerun from their first step too. "
                   "Their unsaved replies were never written by the runner and are not read."}
    (arm / "crash-log.json").write_text(json.dumps(log, indent=1))
    print(json.dumps({"arm": arm.name, "tasks_kept": len(done), "rerun_logged": len(rerun), "files_moved": len(moved)}))


if __name__ == "__main__":
    for a in sys.argv[1:]:
        check(a)

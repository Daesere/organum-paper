"""The real test, after the lock: tries before training, three trainings, tries after each. Two T4 cards.

    python real.py CHALLENGES_DIR OUT_DIR [EARLIER_OUT_DIR]

CHALLENGES_DIR has train.json (800 challenges) and test.json (300). lock.json gives the prompt, the steps and the hash of every
file; a changed file stops the run. No reward is shown on the screen. A finished part is never run again, so a second session
continues from EARLIER_OUT_DIR. No part is started that might not end in time.
"""
import hashlib, json, shutil, sys, threading, time
from pathlib import Path

from check import HERE, start

SESSION_HOURS = 11.0                    # Kaggle ends a session at 12
CARDS = [[1, 3], [2]]                   # the trainings of each card; the second card also does the tries before training


def changed(lock, qdir):
    path = lambda f: (qdir if f in ("train.json", "test.json") else HERE) / f
    return [f for f, h in lock["sha256"].items() if hashlib.sha256(path(f).read_bytes()).hexdigest() != h]


def main(qdir, out, earlier=None):
    lock = json.loads((HERE / "lock.json").read_text())
    if bad := changed(lock, qdir):
        sys.exit(f"changed since the lock: {bad}")
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    t0, failed, style = time.time(), [], lock["prompt"]

    def card(i):
        parts = [(out / "before.jsonl", ("try", qdir / "test.json", out / "before.jsonl", style))] if i == 1 else []
        for s in CARDS[i]:
            run = out / f"training-{s}"
            parts += [(run / "done.json", ("train", qdir / "train.json", run, style, s, lock["steps"])),
                      (run / "after.jsonl", ("try", qdir / "test.json", run / "after.jsonl", style, run / "adapter"))]
        for done, args in parts:
            if done.exists():
                continue
            if (time.time() - t0) / 3600 + lock["longest_part_hours"] > SESSION_HOURS:
                return print(f"card {i}: not enough time left in this session for {done}", flush=True)
            if code := start(i, *args).wait():
                return failed.append((str(done), code))

    threads = [threading.Thread(target=card, args=(i,)) for i in (0, 1)]
    [t.start() for t in threads]
    [t.join() for t in threads]
    left = [str(p) for p in [out / "before.jsonl"] + [out / f"training-{s}/after.jsonl" for c in CARDS for s in c] if not p.exists()]
    if failed:
        sys.exit(f"failed: {failed}. The message is above. Starting again continues from here.")
    print("ALL PARTS FINISHED" if not left else f"STILL TO DO in the next session: {left}")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

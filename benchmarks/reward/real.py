"""The real test, after the lock: the untrained model, then three trainings per reward. Two T4 cards.

    python real.py QUESTIONS_DIR OUT_DIR [EARLIER_OUT_DIR]

QUESTIONS_DIR has train.json (800 questions) and test.json (500). lock.json gives the model, the level, the steps and the
hash of every file; a changed file stops the run. Nothing about right answers is shown on the screen. A finished part is
never run again, so a second session continues from EARLIER_OUT_DIR. No part is started that might not end in time.
"""
import hashlib, json, os, shutil, sys, threading, time
from pathlib import Path

from check import HERE, S, start

SESSION_HOURS = 11.0                                     # Kaggle ends a session at 12
CARDS = [[("lean", 1), ("judge", 2), ("lean", 3)], [("judge", 1), ("lean", 2), ("judge", 3)]]


def files(lock, qdir):
    """The files whose hash differs from the lock."""
    return [f for f, h in lock["sha256"].items()
            if hashlib.sha256(((qdir if f in ("train.json", "test.json") else HERE) / f).read_bytes()).hexdigest() != h]


def main(qdir, out, earlier=None):
    lock = json.loads((HERE / "lock.json").read_text())
    if changed := files(lock, qdir):
        sys.exit(f"changed since the lock: {changed}")
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    t0, failed, model = time.time(), [], lock["model"]

    def part(card, *args):
        code = start(card, model, *args).wait()
        if code:
            failed.append((args, code))
        return not code

    def card(i):
        if i == 0 and not (out / "untrained.jsonl").exists() and not part(0, "ask", qdir / "test.json", out / "untrained.jsonl"):
            return
        for arm, seed in CARDS[i]:
            run = out / f"{arm}-{seed}"
            for done, args in [(run / "done.json", ("train", qdir / "train.json", run, arm, seed, lock["steps"])),
                               (run / "test.jsonl", ("ask", qdir / "test.json", run / "test.jsonl", run / "adapter"))]:
                if done.exists():
                    continue
                if (time.time() - t0) / 3600 + lock["longest_part_hours"] > SESSION_HOURS:
                    return print(f"card {i}: not enough time left in this session for {run.name}", flush=True)
                if not part(i, *args):
                    return

    threads = [threading.Thread(target=card, args=(i,)) for i in (0, 1)]
    [t.start() for t in threads]
    [t.join() for t in threads]
    runs = [f"{a}-{s}" for c in CARDS for a, s in c]
    left = [r for r in runs if not (out / r / "test.jsonl").exists()]
    if failed:
        sys.exit(f"failed: {failed}. The message is above. Starting again continues from here.")
    print("ALL PARTS FINISHED" if not left else f"STILL TO DO in the next session: {left}")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

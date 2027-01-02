"""The short check before the lock, on throwaway challenges. Two T4 cards.

    python check.py CHALLENGES_DIR OUT_DIR

1. The untrained model gets 8 tries at each of 100 challenges, once with the plain prompt and once with two finished examples
   in it. The plain prompt is used if it settles at least 10 of 100; else the one with examples, by the same rule; else STOP.
   STOP also if the average reward of a try is already above 0.7.
2. A training of 20 steps, to measure the time and the memory. The real test has 3 trainings on two cards.
Finished parts are skipped when it is started again. The summary is printed and saved in summary.json.
"""
import json, os, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
S = json.loads((HERE / "settings.json").read_text())
STEPS, HOURS, MIN_STEPS, TESTS = 20, 25, 50, 300


def summary_of(path):
    rows, by = [json.loads(x) for x in Path(path).read_text().splitlines()], {}
    for r in rows:
        by.setdefault(r["id"], []).append(r)
    return {"challenges": len(by), "settled in 8 tries": sum(any(r["proved"] is not None for r in v) for v in by.values()),
            "tries accepted, percent": round(100 * sum(r["proved"] is not None for r in rows) / len(rows), 1),
            "average reward of a try": round(sum(r["reward"] for r in rows) / len(rows), 3)}


def choose(res):
    for style in ("plain", "examples"):
        r = res[style]
        if r["average reward of a try"] > 0.7:
            return None
        if 100 * r["settled in 8 tries"] >= 10 * r["challenges"]:
            return style


def plan(step, try_seconds):
    """Hours of quota for the real test and the steps that fit. One card has two trainings; the four rounds of tries on the
    test challenges (before, and after each training) are two or fewer per card, plus one."""
    tests = 3 * try_seconds * TESTS / 3600
    hours = 2 * step * S["steps"] / 3600 + tests
    steps = S["steps"] if hours <= HOURS else int((HOURS - tests) * 3600 / (2 * step))
    return hours, steps if steps >= MIN_STEPS else None


def start(card, *args, **more):
    env = {**os.environ, **more, "CUDA_VISIBLE_DEVICES": str(card), "TOKENIZERS_PARALLELISM": "false"}
    return subprocess.Popen([sys.executable, str(HERE / "train.py"), *map(str, args)], env=env)


def finish(procs):
    codes = [p.wait() for p in procs]
    if any(codes):
        sys.exit(f"a part failed (exit codes {codes}); the message is above. Starting again continues from here.")


def main(qdir, out):
    import time
    out.mkdir(parents=True, exist_ok=True)
    files, t = {s: out / f"untrained-{s}.jsonl" for s in ("plain", "examples")}, time.time()
    todo = [s for s in files if not files[s].exists()]
    finish([start(i, "try", qdir / "check.json", files[s], s) for i, s in enumerate(todo)])
    timing = out / "try-seconds.json"
    if len(todo) == 2:
        timing.write_text(json.dumps((time.time() - t) / 100))
    res = {s: summary_of(f) for s, f in files.items()}
    style = choose(res)
    summary = {"untrained": res, "prompt": style, "result": "STOP: the untrained model settles too little, or too much"}
    if style:
        run = out / "timing"
        if not (run / "done.json").exists():
            finish([start(0, "train", qdir / "timing.json", run, style, 0, STEPS)])
        d = json.loads((run / "done.json").read_text())
        hours, steps = plan(d["seconds"] / STEPS, json.loads(timing.read_text()) if timing.exists() else 15)
        summary.update({"seconds per step": d["seconds"] / STEPS, "of which Lean": d["lean_seconds"] / STEPS, "peak GiB": d["peak_gib"],
                        "model version": d["model_version"], "hours for the full test": round(hours, 1), "steps that fit": steps,
                        "result": "GO" if steps else "STOP: fewer than 50 steps fit in 25 hours"})
    (out / "summary.json").write_text(json.dumps(summary, indent=1))
    print("\n" + json.dumps(summary, indent=1))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))

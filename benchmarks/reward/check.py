"""The two checks before the lock, on throwaway questions. Runs on Kaggle with two T4 cards.

    python check.py QUESTIONS_DIR OUT_DIR

1. The untrained model answers 100 questions per level. The level whose share of right answers is closest to 40% is
   used, if it is between 20 and 60%. If even the easy level is under 20%, the larger model is tried once.
2. One training per reward for 20 steps, side by side on the two cards as in the real test, to measure the time.
Finished parts are skipped when it is started again. The summary is printed and saved in summary.json.
"""
import json, os, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
S = json.loads((HERE / "settings.json").read_text())
LEVELS, STEPS, HOURS, MIN_STEPS = ["easy", "middle", "hard"], 20, 25, 50


def choose(share):
    """The level the rule picks from {level: percent right}, or None. A tie goes to the easier level."""
    ok = [l for l in LEVELS if 20 <= share[l] <= 60]
    return min(ok, key=lambda l: abs(share[l] - 40)) if ok else None


def plan(lean_step, judge_step):
    """Hours of quota for the six trainings at full length (one card has 2 judge trainings and 1 with Lean, the other
    the reverse; both cards count once), and the steps that fit. Under MIN_STEPS the test isn't worth running."""
    worst = max(2 * judge_step + lean_step, 2 * lean_step + judge_step)
    hours = worst * S["steps"] / 3600
    steps = S["steps"] if hours <= HOURS else int(HOURS * 3600 / worst)
    return hours, steps if steps >= MIN_STEPS else None


def start(card, model, *args):
    env = {**os.environ, "CUDA_VISIBLE_DEVICES": str(card), "MODEL": model, "TOKENIZERS_PARALLELISM": "false"}
    return subprocess.Popen([sys.executable, str(HERE / "train.py"), *map(str, args)], env=env)


def finish(procs):
    codes = [p.wait() for p in procs]
    if any(codes):
        sys.exit(f"a part failed (exit codes {codes}); the message is above. Starting again continues from here.")


def shares(model, qdir, out):
    tag, res = model.split("/")[-1], {}
    files = {l: out / f"untrained-{tag}-{l}.jsonl" for l in LEVELS}
    todo = [l for l in LEVELS if not files[l].exists()]
    while todo:                                   # two at a time, one per card
        now, todo = todo[:2], todo[2:]
        finish([start(i, model, "ask", qdir / f"check-{l}.json", files[l]) for i, l in enumerate(now)])
    for l, f in files.items():
        rows = [json.loads(x) for x in f.read_text().splitlines()]
        res[l] = {"right": sum(r["right"] for r in rows), "of": len(rows), "no readable answer": sum(r["answer"] is None for r in rows)}
    return res


def main(qdir, out):
    out.mkdir(parents=True, exist_ok=True)
    summary = {"untrained": {}}
    for model in (S["model"], S["fallback_model"]):
        res = summary["untrained"][model] = shares(model, qdir, out)
        pct = {l: 100 * r["right"] / r["of"] for l, r in res.items()}
        level = choose(pct)
        if level or pct["easy"] >= 20:
            break
    summary.update(model=model, level=level)
    if level:
        finish([start(i, model, "train", qdir / f"timing-{level}.json", out / f"timing-{arm}", arm, 0, STEPS)
                for i, arm in enumerate(("lean", "judge"))])
        d = {arm: json.loads((out / f"timing-{arm}" / "done.json").read_text()) for arm in ("lean", "judge")}
        per = {arm: x["seconds"] / STEPS for arm, x in d.items()}
        hours, steps = plan(per["lean"], per["judge"])
        summary.update(seconds_per_step=per, peak_gib={arm: x["peak_gib"] for arm, x in d.items()},
                       hours_for_the_full_test=round(hours, 1), steps_that_fit=steps,
                       revisions={d["judge"]["model"]: d["judge"]["model_revision"], d["judge"]["judge"]: d["judge"]["judge_revision"]})
    summary["result"] = ("STOP: no level is between 20 and 60% right" if not level else
                         "STOP: fewer than 50 steps fit in 25 hours" if not steps else "GO")
    (out / "summary.json").write_text(json.dumps(summary, indent=1))
    print("\n" + json.dumps(summary, indent=1))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))

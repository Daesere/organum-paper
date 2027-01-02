"""A second exploratory training, in which no fixed answer earns much (see SECOND-RUN.md, written before it was run). Two T4 cards.

    python second.py CHALLENGES_DIR OUT_DIR [EARLIER_OUT_DIR]

As in first.py: one training step to test the memory, the untrained model's tries, a gate, two trainings, their tries, and
summary.json, the only file that has to be sent back. Finished parts are skipped when it is started again.
"""
import collections, json, shutil, sys, time
from pathlib import Path

from check import S, finish, start
from first import AFTER, SESSION, examples, jsonl
from score import compare, per_challenge
from solve import best_constant, change
from train import average, save, share

STYLE, STEPS, STOP_AT, SEEDS = "plain", 200, 100, (1, 2)


def describe(rows, C):
    """What the tries of one model were. The true change is used only here, after the test."""
    k, ok = {c["id"]: change(c) for c in C}, [r for r in rows if r["proved"] is not None]
    by = collections.Counter(r["id"] for r in ok)
    return {"average reward of a try": sum(r["reward"] for r in rows) / len(rows), "tries accepted, percent": 100 * len(ok) / len(rows),
            "settled in 8 tries, percent": 100 * len(by) / len(C),
            "tries that prove the exact change, percent": 100 * sum(r["proved"] == [k[r["id"]] - 1, k[r["id"]]] for r in ok) / len(rows),
            "different claims among the accepted": len({tuple(r["proved"]) for r in ok}),
            "most frequent accepted claims": [[list(c), n] for c, n in collections.Counter(tuple(r["proved"]) for r in ok).most_common(5)],
            "examples": examples(rows)}


def main(qdir, out, earlier=None):
    t0 = time.time()
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "started.json").write_text(json.dumps({"settings": S, "steps": STEPS, "stop at": STOP_AT}))
    test, tries = json.loads((qdir / "test.json").read_text()), out / "before.jsonl"
    summary = {"exploratory": "second run, no fixed answer earns much"}

    def end():
        summary["hours of this session"] = round((time.time() - t0) / 3600, 2)
        (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
        print("\n" + json.dumps(summary, indent=1, ensure_ascii=False))

    if not tries.exists():
        finish([start(i, "train", qdir / "train.json", Path(f"/tmp/one-step-{i}"), STYLE, 0, 1) for i in (0, 1)])
        halves = [out / f"before-{i}.json" for i in (0, 1)]
        for i, h in enumerate(halves):
            h.write_text(json.dumps(test[i::2]))
        finish([start(i, "try", h, h.with_suffix(".jsonl"), STYLE) for i, h in enumerate(halves) if not h.with_suffix(".jsonl").exists()])
        place = {c["id"]: i for i, c in enumerate(test)}
        save(sorted((r for h in halves for r in jsonl(h.with_suffix(".jsonl"))), key=lambda r: place[r["id"]]), tries)
    summary["before"] = describe(jsonl(tries), test)
    if summary["before"]["settled in 8 tries, percent"] < 10:
        summary["result"] = "STOP before any training: the untrained model settles under 10%"
        return end()

    runs = {s: out / f"training-{s}" for s in SEEDS}
    left = SESSION - AFTER - (time.time() - t0) / 3600
    finish([start(i, "train", qdir / "train.json", r, STYLE, s, STEPS, left, STOP_AT) for i, (s, r) in enumerate(runs.items())
            if not (r / "done.json").exists()])
    finish([start(i, "try", qdir / "test.json", r / "after.jsonl", STYLE, r / "adapter") for i, r in enumerate(runs.values())
            if not (r / "after.jsonl").exists()])

    ids = [c["id"] for c in test]
    mean = lambda p: [sum(r["reward"] for r in v) / len(v) for v in per_challenge(p, ids)]
    best, lo, hi = best_constant(test)
    fixed = [(lo + 1) / hi if lo < change(c) <= hi else 0.0 for c in test]
    after = [mean(r / "after.jsonl") for r in runs.values()]
    summary["after against before"] = compare(after, mean(tries))
    summary["best fixed answer"] = {"claim": f"Between {lo} {hi}", "average reward": best}
    summary["after against the best fixed answer"] = compare(after, fixed)
    summary["result"] = "SUCCESS" if summary["after against before"]["better"] and summary["after against the best fixed answer"]["better"] else "NO SUCCESS"
    for s, r in runs.items():
        d, log = json.loads((r / "done.json").read_text()), jsonl(r / "tries.jsonl")
        tens = range(0, d["steps"], 10)
        summary[f"training {s}"] = {
            "steps": d["steps"], "ended": d["ended"], "hours": round(d["seconds"] / 3600, 2), "model version": d["model_version"],
            "average reward per 10 steps": [round(average(log, i, i + 10), 3) for i in tens],
            "tries accepted per 10 steps, percent": [round(100 * share(log, i, i + 10), 1) for i in tens],
            "after": describe(jsonl(r / "after.jsonl"), test)}
    end()
    for r in runs.values():
        shutil.rmtree(r / "trainer", ignore_errors=True)


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

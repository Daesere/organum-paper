"""A first, exploratory training, after the check said STOP (see FIRST-RUN.md, written before it was run). Two T4 cards.

    python first.py CHALLENGES_DIR OUT_DIR [EARLIER_OUT_DIR]

1. One training step on each card, to see whether the memory is enough, before anything long starts.
2. The untrained model's tries on the test challenges, half on each card.
3. Two trainings with seeds 1 and 2, one per card, each followed by its tries on the same test challenges.
4. The score, in summary.json: the only file that has to be sent back.
Finished parts are skipped when it is started again, and a training continues from its last checkpoint.
"""
import collections, json, shutil, subprocess, sys, time
from pathlib import Path

import score
from check import HERE, S, finish, start
from lean_check import parse
from train import save, share

STYLE, STEPS, STOP_AT, SEEDS = "plain", 100, 50, (1, 2)
SESSION, AFTER = 11.0, 1.5                          # hours: Kaggle ends a session at 12; time kept for the last tries and the score
ENOUGH = 3                                          # settled pair challenges needed to train on pairs only


def jsonl(path):
    return [json.loads(x) for x in Path(path).read_text().splitlines()]


def kind_to_train(before):
    pairs = {r["id"] for r in before if r["kind"] == "pair" and r["proved"] is not None}
    return ("pair" if len(pairs) >= ENOUGH else "mixed"), len(pairs)


def fate(r):
    if r["proved"] is not None:
        return "accepted: Never" if r["proved"] == "never" else f"accepted: From {r['proved']}"
    return "refused by Lean" if parse(r["reply"]) else "unreadable, or a forbidden word"


def examples(rows, n=4):
    good, bad = [r for r in rows if r["proved"] is not None], [r for r in rows if r["proved"] is None]
    pick = lambda v: [{"challenge": r["id"], "claim and proof": r["reply"].split("```")[0][:700]} for r in v[::max(1, len(v) // n)][:n]]
    return {"accepted": pick(good), "refused": pick(bad)}


def main(qdir, out, earlier=None):
    t0 = time.time()
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "started.json").write_text(json.dumps({"settings": S, "prompt": STYLE, "steps": STEPS, "stop at": STOP_AT}))
    test, tries = json.loads((qdir / "test.json").read_text()), out / "before.jsonl"

    if not tries.exists():
        finish([start(i, "train", qdir / "train-mixed.json", Path(f"/tmp/one-step-{i}"), STYLE, 0, 1) for i in (0, 1)])
        print("One training step fits in memory:", json.loads(Path("/tmp/one-step-0/done.json").read_text())["peak_gib"], "GiB", flush=True)
        halves = [out / f"before-{i}.json" for i in (0, 1)]
        for i, h in enumerate(halves):
            h.write_text(json.dumps(test[i::2]))
        finish([start(i, "try", h, h.with_suffix(".jsonl"), STYLE) for i, h in enumerate(halves) if not h.with_suffix(".jsonl").exists()])
        place = {c["id"]: i for i, c in enumerate(test)}
        save(sorted((r for h in halves for r in jsonl(h.with_suffix(".jsonl"))), key=lambda r: place[r["id"]]), tries)

    kind, settled = kind_to_train(jsonl(tries))
    print(f"The untrained model settled {settled} pair challenges. Training on: {kind}", flush=True)
    runs = {s: out / f"training-{s}" for s in SEEDS}
    todo = {s: r for s, r in runs.items() if not (r / "done.json").exists()}
    left = SESSION - AFTER - (time.time() - t0) / 3600
    finish([start(i, "train", qdir / f"train-{kind}.json", r, STYLE, s, STEPS, left, STOP_AT) for i, (s, r) in enumerate(todo.items())])
    finish([start(i, "try", qdir / "test.json", r / "after.jsonl", STYLE, r / "adapter") for i, r in enumerate(runs.values())
            if not (r / "after.jsonl").exists()])

    # The main result is on the kind that was trained; the other kinds are shown beside it.
    main_test = [c for c in test if kind == "mixed" or c["kind"] == kind]
    ids, sub = {c["id"] for c in main_test}, Path("/tmp/scored")
    for p in [tries] + [r / "after.jsonl" for r in runs.values()]:
        q = sub / p.relative_to(out)
        q.parent.mkdir(parents=True, exist_ok=True)
        save([r for r in jsonl(p) if r["id"] in ids], q)
    summary = {"exploratory": "run after a check that said STOP (7 of 100, 10 needed)", "trained on": kind,
               "pair challenges settled before training": settled, "score": score.main(main_test, sub, SEEDS), "trainings": {}}
    for s, r in runs.items():
        d, log = json.loads((r / "done.json").read_text()), jsonl(r / "tries.jsonl")
        n = d["steps"]
        summary["trainings"][s] = {
            "steps": n, "ended": d["ended"], "hours": round(d["seconds"] / 3600, 2), "peak GiB": d["peak_gib"], "model version": d["model_version"],
            "tries accepted during training, percent, per 10 steps": [round(100 * share(log, i, i + 10), 1) for i in range(0, n, 10)]}
    for name, p in {"before": tries, **{f"after training {s}": r / "after.jsonl" for s, r in runs.items()}}.items():
        rows = jsonl(p)
        summary[name] = {
            "tries accepted, percent, by kind": {k: round(100 * sum(r["proved"] is not None for r in v) / len(v), 1)
                                                 for k in ("pair", "named", "best") for v in [[r for r in rows if r["kind"] == k]]},
            "what the tries were": dict(collections.Counter(map(fate, rows)).most_common(12)), "examples": examples(rows)}
    summary["hours of this session"] = round((time.time() - t0) / 3600, 2)
    (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
    print("\n" + json.dumps(summary, indent=1, ensure_ascii=False))
    for r in runs.values():
        shutil.rmtree(r / "trainer", ignore_errors=True)          # the checkpoints are only needed until here


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

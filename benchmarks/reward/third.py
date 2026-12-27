"""A third exploratory training that decides for itself (see THIRD-RUN.md, written before it was run). Two T4 cards.

    python third.py CHALLENGES_DIR OUT_DIR [EARLIER_OUT_DIR]

1. One training step, to test the memory. 2. The untrained model on 48 practice challenges, asked in three ways. 3. If the rule
is met, two trainings with the way of asking that helps least and passes; else it stops. 4. The tries on unused test challenges, and
summary.json, the only file that has to be sent back. Finished parts are skipped when it is started again.
"""
import json, os, shutil, sys, threading, time
from pathlib import Path

from check import finish, start
from first import jsonl
from posthoc import own_against_shuffled
from score import compare, per_challenge
from second import describe
from solve import best_constant, change
from train import average, save, share, submitted

MODEL, POWER, SEEDS, STEPS = "Qwen/Qwen3-1.7B", 4, (1, 2), 200
STYLES = {"work": 1000, "worked": 1000, "started": 400}      # from the least help to the most, with the length limit in tokens
SESSION, AFTER = 9.0, 1.3                                    # hours in all, and the part kept for the last tries and the score
LEAST, MOST = 0.10, 0.80                                     # the rule: the average reward before training must lie between


def choose(res):
    for style in STYLES:
        if LEAST <= res[style]["average reward of a try"] <= MOST:
            return style


def look(rows, C, style):
    d = describe(rows, C)
    del d["settled in 8 tries, percent"]
    good, bad = [r for r in rows if r["proved"] is not None], [r for r in rows if r["proved"] is None]
    d["replies without a complete theorem, percent"] = 100 * sum(not submitted(r["reply"], style) for r in rows) / len(rows)
    d["average length of a reply, characters"] = sum(len(r["reply"]) for r in rows) // len(rows)
    d["examples"] = {k: [{"challenge": r["id"], "reply": r["reply"][:700] + (" [...] " + r["reply"][-400:] if len(r["reply"]) > 1100 else r["reply"][700:])}
                         for r in v[::max(1, len(v) // 3)][:3]] for k, v in (("accepted", good), ("refused", bad))}
    return d


def main(qdir, out, earlier=None):
    t0 = time.time()
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "started.json").write_text(json.dumps({"model": MODEL, "power": POWER, "styles": STYLES}))
    load = lambda n: json.loads((qdir / n).read_text())
    model = os.environ.get("MODEL", MODEL)
    env = lambda style, **k: {"MODEL": model, "SETTINGS": json.dumps({"power": POWER, "max_proof_tokens": STYLES[style], "tries": 4, **k})}
    summary = {"exploratory": "third run: levels, a matchmaker, steep partial rewards"}

    def end(result):
        summary.update({"result": result, "hours of this session": round((time.time() - t0) / 3600, 2)})
        (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
        print("\n" + json.dumps(summary, indent=1, ensure_ascii=False))

    # 1 and 2: the memory, and the three ways of asking
    asked = {s: out / f"asked-{s}.jsonl" for s in STYLES}
    if not all(p.exists() for p in asked.values()):
        finish([start(0, "train", qdir / "levels.json", Path("/tmp/one-step"), "work", 0, 1, **env("work", tries=8))])
        print("One training step fits in memory:", json.loads(Path("/tmp/one-step/done.json").read_text())["peak_gib"], "GiB", flush=True)
        codes = []

        def card(i, styles):
            for s in styles:
                if not asked[s].exists():
                    codes.append(start(i, "try", qdir / "practice.json", asked[s], s, **env(s)).wait())
        threads = [threading.Thread(target=card, args=a) for a in ((0, ["work"]), (1, ["worked", "started"]))]
        [t.start() for t in threads]
        [t.join() for t in threads]
        if any(codes):
            sys.exit(f"a part failed (exit codes {codes}); the message is above. Starting again continues from here.")
    practice = load("practice.json")
    summary["ways of asking, before training"] = {s: look(jsonl(p), practice, s) for s, p in asked.items()}
    style = choose(summary["ways of asking, before training"])
    summary["way of asking"] = style
    if not style:
        return end(f"STOP before any training: no way of asking earns between {LEAST} and {MOST}")
    print("Training with:", style, flush=True)

    # 3: the untrained model on the test, half on each card, then the trainings
    test, before = load("test.json"), out / "before.jsonl"
    if not before.exists():
        halves = [out / f"before-{i}.json" for i in (0, 1)]
        for i, h in enumerate(halves):
            h.write_text(json.dumps(test[i::2]))
        finish([start(i, "try", h, h.with_suffix(".jsonl"), style, **env(style)) for i, h in enumerate(halves) if not h.with_suffix(".jsonl").exists()])
        place = {c["id"]: i for i, c in enumerate(test)}
        save(sorted((r for h in halves for r in jsonl(h.with_suffix(".jsonl"))), key=lambda r: place[r["id"]]), before)
    runs = {s: out / f"training-{s}" for s in SEEDS}
    left = SESSION - AFTER - (time.time() - t0) / 3600
    finish([start(i, "train", qdir / "levels.json", r, style, s, STEPS, left, 0, **env(style, tries=8)) for i, (s, r) in enumerate(runs.items())
            if not (r / "done.json").exists()])
    finish([start(i, "try", qdir / "test.json", r / "after.jsonl", style, r / "adapter", **env(style)) for i, r in enumerate(runs.values())
            if not (r / "after.jsonl").exists()])

    # 4: the score
    ids = [c["id"] for c in test]
    mean = lambda p: [sum(r["reward"] for r in v) / len(v) for v in per_challenge(p, ids)]
    best, lo, hi = best_constant(test, POWER)
    fixed = [((lo + 1) / hi) ** POWER if lo < change(c) <= hi else 0.0 for c in test]
    after = [mean(r / "after.jsonl") for r in runs.values()]
    summary["before"] = look(jsonl(before), test, style)
    summary["after against before"] = compare(after, mean(before))
    summary["best fixed answer"] = {"claim": f"Between {lo} {hi}", "average reward": best}
    summary["after against the best fixed answer"] = compare(after, fixed)
    for s, r in runs.items():
        d, log = json.loads((r / "done.json").read_text()), jsonl(r / "tries.jsonl")
        tens, rows = range(0, d["steps"], 10), jsonl(r / "after.jsonl")
        level = lambda i: [x["id"].split("-")[1] for x in log if i <= x["step"] < i + 10]
        summary[f"training {s}"] = {
            "steps": d["steps"], "ended": d["ended"], "hours": round(d["seconds"] / 3600, 2), "model version": d["model_version"],
            "average reward per 10 steps": [round(average(log, i, i + 10), 3) for i in tens],
            "tries accepted per 10 steps, percent": [round(100 * share(log, i, i + 10), 1) for i in tens],
            "tries per level, per 10 steps": [[level(i).count(k) for k in "123"] for i in tens],
            "after": look(rows, test, style),
            "numbers on their own table and on others": own_against_shuffled(test, [{**x, "reply": submitted(x["reply"], style)} for x in rows], 2000)}
    end("SUCCESS" if summary["after against before"]["better"] and summary["after against the best fixed answer"]["better"] else "NO SUCCESS")
    for r in runs.values():
        shutil.rmtree(r / "trainer", ignore_errors=True)


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

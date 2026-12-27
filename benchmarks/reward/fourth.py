"""A fourth training: several kinds of question about trial records, tested on kinds it never practised (see FOURTH-RUN.md, written
before it was run). Two T4 cards.

    python fourth.py QUESTIONS_DIR OUT_DIR [EARLIER_OUT_DIR]

1. One training step on the longest questions, to test the memory. 2. The untrained model on 64 practice questions, asked in two ways.
3. If the rule is met, its tries on the test, and two trainings; else it stops. 4. The tries on the test, and summary.json, the only file that has to
be sent back. Finished parts are skipped when it is started again, and a training goes on from its last checkpoint.
"""
import collections, json, os, shutil, sys, time
from pathlib import Path

from answers import answers, best_fixed, pay, rules, truth
from asking import text
from check import start
from first import jsonl
from lean_check import parse
from questions import NEW, PRACTISED
from score import compare, per_challenge
from train import average, save, submitted

MODEL, SEEDS, STEPS, STYLES, LENGTH = "Qwen/Qwen3-1.7B", (1, 2), 200, ("work", "worked"), 1000
SESSION, AFTER = float(os.environ.get("HOURS", 11.0)), 2.0   # hours in all (Kaggle ends a session at 12), and the part kept for the last tries
LEAST, MOST = 0.10, 0.80                                     # the rule: the average reward before training must lie between


def wait(procs):
    codes = [p.wait() for p in procs]
    if any(codes):
        sys.exit(f"a part failed (exit codes {codes}); the message is above. Starting again continues from here.")


def look(rows, C):
    """By kind of question: the average reward, the accepted tries, and whether the claims were right, also where the proof failed."""
    by, out = {c["id"]: c for c in C}, {}
    for k in dict.fromkeys(c["kind"] for c in C):
        v = [r for r in rows if r["kind"] == k]
        said = [(by[r["id"]], p[0]) for r in v if (p := parse(submitted(r["reply"], "work", by[r["id"]]["claims"]), by[r["id"]]["claims"]))]
        exact = lambda c, x: x in answers(c)
        out[k] = {"average reward": sum(r["reward"] for r in v) / len(v), "accepted, percent": 100 * sum(r["proved"] is not None for r in v) / len(v),
                  "exact and proved, percent": 100 * sum(r["proved"] is not None and exact(by[r["id"]], r["proved"]) for r in v) / len(v),
                  "replies with a complete theorem, percent": 100 * len(said) / len(v),
                  "of these, exact answer, percent": 100 * sum(exact(c, x) for c, x in said) / max(1, len(said)),
                  "most frequent claims": [[" ".join(map(str, x)), n] for x, n in collections.Counter(tuple(x) for _, x in said).most_common(4)]}
    return out


def shown(rows, C):
    """One accepted and one refused reply per kind, to read."""
    out = {}
    for k in dict.fromkeys(c["kind"] for c in C):
        for name, ok in (("accepted", True), ("refused", False)):
            r = next((r for r in rows if r["kind"] == k and (r["proved"] is not None) == ok), None)
            if r:
                out[f"{k}, {name}"] = {"question": r["id"], "reply": r["reply"][:600] + (" [...] " + r["reply"][-500:] if len(r["reply"]) > 1100 else r["reply"][600:])}
    return out


def group(rows_after, rows_before, C, kinds):
    """The comparison for some kinds: against the untrained model, and against the best fixed answer of each kind."""
    ids = [c["id"] for c in C]
    pick = [i for i, c in enumerate(C) if c["kind"] in kinds]
    mean = lambda p: [sum(r["reward"] for r in v) / len(v) for v in per_challenge(p, ids)]
    best = {k: best_fixed([c for c in C if c["kind"] == k]) for k in kinds}
    fixed = [pay(C[i]["pay"], best[C[i]["kind"]][1]) if truth(C[i], best[C[i]["kind"]][1]) else 0.0 for i in pick]
    before, after = [mean(rows_before)[i] for i in pick], [[mean(p)[i] for i in pick] for p in rows_after]
    a, b = compare(after, before), compare(after, fixed)
    return {"average reward before": sum(before) / len(pick), "after": [sum(v) / len(pick) for v in after], "best fixed answers": sum(fixed) / len(pick),
            "after against before": a, "after against the best fixed answers": b, "holds": a["better"] and b["better"],
            "fixed answers": {k: [" ".join(map(str, c)), round(x, 3)] for k, (x, c) in best.items()}}


def simple(C):
    """What rules that read only part of a question would earn."""
    out = {}
    for k in dict.fromkeys(c["kind"] for c in C):
        D = [c for c in C if c["kind"] == k]
        out[k] = {n: round(sum(pay(c["pay"], a) for c in D if truth(c, a := rules(c)[n])) / len(D), 3) for n in rules(D[0])}
    return out


def main(qdir, out, earlier=None):
    t0 = time.time()
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "started.json").write_text(json.dumps({"model": MODEL, "styles": STYLES}))
    load = lambda n: json.loads((qdir / n).read_text())
    model, summary = os.environ.get("MODEL", MODEL), {"exploratory": "fourth run: several kinds of question, tested on kinds it never practised"}
    fits = out / "fits.json"
    more = json.loads(os.environ.get("SMALLER", "{}"))       # only for the test on a CPU
    env = lambda **k: {"MODEL": model, "PYTORCH_ALLOC_CONF": "expandable_segments:True", "SETTINGS": json.dumps(
        {"max_proof_tokens": LENGTH, "tries": 4, "challenges_at_once": 4, **(json.loads(fits.read_text()) if fits.exists() else {}), **k, **more})}

    def end(result):
        summary.update({"result": result, "hours of this session": round((time.time() - t0) / 3600, 2)})
        (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
        print("\n" + json.dumps(summary, indent=1, ensure_ascii=False), flush=True)

    # 1: the memory, with the longest questions
    practice = load("practice.json")
    if not fits.exists():
        longest = {k: {"1": [{**c, "id": f"longest-{k}-1-{i:04d}"} for i, c in enumerate(sorted(v["3"], key=lambda c: -len(text(c, "worked")))[:16])]} for k, v in practice.items()}
        k = max(longest, key=lambda k: len(text(longest[k]["1"][0], "worked")))
        (out / "longest.json").write_text(json.dumps({k: longest[k]}))
        for size, at_once in ((2, 32), (2, 16), (1, 16)):
            one = Path(f"/tmp/one-step-{size}-{at_once}")
            shutil.rmtree(one, ignore_errors=True)
            if start(0, "train", out / "longest.json", one, "worked", 0, 1, **env(tries=8, micro_batch=size, at_once=at_once)).wait() == 0:
                print("One training step fits in memory:", json.loads((one / "done.json").read_text())["peak_gib"], "GiB,", size, "and", at_once, "replies at once", flush=True)
                fits.write_text(json.dumps({"micro_batch": size, "at_once": at_once}))
                break
        else:
            sys.exit("one training step doesn't fit in the memory; the message is above")

    # 2: two ways of asking
    entry, asked = load("entry.json"), {s: out / f"asked-{s}.jsonl" for s in STYLES}
    wait([start(i, "try", qdir / "entry.json", p, s, **env()) for i, (s, p) in enumerate(asked.items()) if not p.exists()])
    earned = {s: sum(r["reward"] for r in jsonl(p)) / len(jsonl(p)) for s, p in asked.items()}
    summary["before training, on practice questions"] = {s: {"average reward": earned[s], "by kind": look(jsonl(p), entry)} for s, p in asked.items()}
    style = next((s for s in STYLES if LEAST <= earned[s] <= MOST), None)
    summary["way of asking"] = style
    if not style:
        summary["examples"] = {s: shown(jsonl(p), entry) for s, p in asked.items()}
        return end(f"STOP before any training: no way of asking earns between {LEAST} and {MOST}")
    print("Training with:", style, flush=True)

    # 3: the untrained model on the test, half on each card, then the trainings
    test, before = load("test.json"), out / "before.jsonl"
    if not before.exists():
        halves = [out / f"before-{i}.json" for i in (0, 1)]
        for i, h in enumerate(halves):
            h.write_text(json.dumps(test[i::2]))
        wait([start(i, "try", h, h.with_suffix(".jsonl"), style, **env()) for i, h in enumerate(halves) if not h.with_suffix(".jsonl").exists()])
        place = {c["id"]: i for i, c in enumerate(test)}
        save(sorted((r for h in halves for r in jsonl(h.with_suffix(".jsonl"))), key=lambda r: place[r["id"]]), before)
    runs = {s: out / f"training-{s}" for s in SEEDS}
    left = SESSION - AFTER - (time.time() - t0) / 3600
    wait([start(i, "train", qdir / "practice.json", r, style, s, STEPS, left, 0, **env(tries=8)) for i, (s, r) in enumerate(runs.items())
          if not (r / "done.json").exists()])
    wait([start(i, "try", qdir / "test.json", r / "after.jsonl", style, r / "adapter", **env()) for i, r in enumerate(runs.values())
          if not (r / "after.jsonl").exists()])

    # 4: the score
    after = [r / "after.jsonl" for r in runs.values()]
    summary["new questions of practised kinds"] = group(after, before, test, PRACTISED)
    summary["kinds it never practised"] = group(after, before, test, NEW)
    summary["simple rules, average reward"] = simple(test)
    summary["before"] = look(jsonl(before), test)
    for s, r in runs.items():
        d, log = json.loads((r / "done.json").read_text()), jsonl(r / "tries.jsonl")
        tens = range(0, d["steps"], 10)
        summary[f"training {s}"] = {
            "steps": d["steps"], "ended": d["ended"], "hours": round(d["seconds"] / 3600, 2), "model version": d["model_version"], "peak GiB": d["peak_gib"],
            "average reward per 10 steps": {k: [round(average([x for x in log if x["kind"] == k], i, i + 10), 3) for i in tens] for k in PRACTISED},
            "tries per level, last 10 steps": {k: [sum(x["kind"] == k and x["id"].split("-")[2] == n for x in log if x["step"] >= d["steps"] - 10) for n in "123"] for k in PRACTISED},
            "after": look(jsonl(r / "after.jsonl"), test)}
    summary["examples"] = {"before": shown(jsonl(before), test), "training 1": shown(jsonl(after[0]), test)}
    old, new = summary["new questions of practised kinds"]["holds"], summary["kinds it never practised"]["holds"]
    end("SUCCESS, also on kinds it never practised" if new and old else "PRACTISED KINDS ONLY" if old else "NEW KINDS ONLY" if new else "NO SUCCESS")
    for r in runs.values():
        shutil.rmtree(r / "trainer", ignore_errors=True)


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

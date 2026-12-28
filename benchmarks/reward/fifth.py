"""The last training: 20 kinds of question practised, 11 kinds only in the test (see FIFTH-RUN.md, written before it was run). One card.

    python fifth.py QUESTIONS_DIR OUT_DIR DOLLARS          (modal_run.py starts it on Modal)

1. A few training steps on the longest questions: which settings fit the card, and how long a step takes. The number of steps follows from that.
2. The untrained model on practice questions. If it earns almost nothing, or almost everything, the run stops here.
3. The untrained model on the test, training 1, training 2, and both trained models on the test.
4. The score, in summary.json.

It pauses when DOLLARS are used up, and goes on from there when it is started again with a higher amount. Until the end it
prints how far it is and what it cost, but no score.
"""
import json, os, shutil, subprocess, sys, threading, time
from pathlib import Path

from answers import answers, best_fixed, pay, rules, truth
from asking import text
from first import jsonl
from fourth import look, shown
from kinds import FAR, NEAR, NEW, PRACTISED
from score import compare, per_challenge
from train import PAUSED

HERE = Path(__file__).resolve().parent
MODEL, SEEDS, STYLE, LENGTH = "Qwen/Qwen3-4B", (1, 2), "work", 2000
MOST_DOLLARS, PLANNED = 80, 58                       # Thomas's limit for the whole run, and what the plan uses: two months of Modal's free credit, less a little
PER_SECOND = float(os.environ.get("DOLLARS_PER_SECOND", 0.00087))      # an A100 with 80 GB, 4 processor cores and 32 GiB (modal.com/pricing, December 28)
STEPS = range(600, 140, -50)                         # the first of these that fits is used
LEAST, MOST = 0.05, 0.80                             # the average reward before training must lie between
SESSION = float(os.environ.get("HOURS", 23))         # Modal ends a run after 24 hours
TRIES_BATCH = 16                                     # questions at once, with 4 tries each
VLLM = {"use_vllm": True, "vllm_mode": "colocate", "vllm_gpu_memory_utilization": 0.35, "vllm_max_model_length": 6000}
SETTINGS = ([{"micro_batch": m, "at_once": 64, "vllm": VLLM} for m in (4, 2)] + [{"micro_batch": m, "at_once": n} for m, n in ((4, 64), (2, 64), (2, 32))])


class Meter:
    """Counts the seconds of all sessions, and asks for a pause when the money or the time of a session is used up."""

    def __init__(self, out, dollars):
        self.dir, self.flag, self.limit, self.start = out / "meter", out / "pause", min(dollars, MOST_DOLLARS), time.time()
        self.dir.mkdir(exist_ok=True)
        self.flag.unlink(missing_ok=True)
        self.mine, self.why = self.dir / f"{int(self.start)}.txt", None
        self.write()
        threading.Thread(target=self.watch, daemon=True).start()

    def write(self):
        part = self.mine.with_suffix(".part")
        part.write_text(str(time.time() - self.start + 120))      # two minutes for starting and stopping
        part.rename(self.mine)

    def spent(self):
        return sum(float(p.read_text()) for p in self.dir.glob("*.txt")) * PER_SECOND

    def watch(self):
        while True:
            self.write()
            if self.why is None and self.spent() > self.limit - 0.75:                # what a last step and its saving can cost
                self.why = "money"
            elif self.why is None and time.time() - self.start > SESSION * 3600:
                self.why = "time"
            if self.why:
                self.flag.write_text(self.why)
            time.sleep(10)


class Paused(Exception):
    pass


def group(after, before, C, kinds):
    """Against the untrained model, and per kind against the best of all fixed answers and shortcuts, picked with the answers known."""
    ids, pick = [c["id"] for c in C], [i for i, c in enumerate(C) if c["kind"] in kinds]
    mean = lambda p: [sum(r["reward"] for r in v) / len(v) for v in per_challenge(p, ids)]
    easy, best = {}, {}
    for k in kinds:
        D = [c for c in C if c["kind"] == k]
        fixed = best_fixed(D)[1]
        ways = {"always " + " ".join(map(str, fixed)): lambda c: fixed, **{n: (lambda c, n=n: rules(c).get(n)) for n in rules(D[0])}}
        earned = {n: [pay(c["pay"], a) if (a := f(c)) and truth(c, a) else 0.0 for c in D] for n, f in ways.items()}
        top = max(earned, key=lambda n: sum(earned[n]))
        best[k] = [top, round(sum(earned[top]) / len(D), 3)]
        easy.update(zip((c["id"] for c in D), earned[top]))
    b, a = [mean(before)[i] for i in pick], [[m[i] for i in pick] for m in map(mean, after)]
    s = [easy[ids[i]] for i in pick]
    x, y = compare(a, b), compare(a, s)
    return {"questions": len(pick), "average reward before": sum(b) / len(b), "after": [sum(v) / len(v) for v in a], "best shortcuts": sum(s) / len(s), "after against before": x,
            "after against the best shortcuts": y, "holds": x["better"] and y["better"], "best shortcut per kind": best}


def verdict(old, new):
    return "SUCCESS: also on kinds it never practised" if old and new else "PRACTISED KINDS ONLY" if old else "NEW KINDS ONLY" if new else "NO SUCCESS"


def main(qdir, out, dollars):
    out.mkdir(parents=True, exist_ok=True)
    if (out / "summary.json").exists():
        print("already finished: summary.json is there", flush=True)
        return "done"
    meter, load = Meter(out, dollars), lambda n: json.loads((qdir / n).read_text())
    more = json.loads(os.environ.get("SMALLER", "{}"))           # only for the free test on a processor
    model, plan_file = os.environ.get("MODEL", MODEL), out / "plan.json"
    print(f"Used so far: ${meter.spent():.2f}. It pauses at ${meter.limit}.", flush=True)

    def run(part, *a, may_fail=False, **k):
        """One part of the run, in its own process, so that its memory is free afterwards."""
        plan = json.loads(plan_file.read_text())["settings"] if plan_file.exists() else {}
        s = {"max_proof_tokens": LENGTH, "tries": 4, "challenges_at_once": TRIES_BATCH, "bf16": True, "lean_jobs": 8, "pause": str(meter.flag), **plan, **k, **more}
        print(f"{part} (${meter.spent():.2f} so far)", flush=True)
        code = subprocess.run([sys.executable, str(HERE / "train.py"), *map(str, a)],
                              env={**os.environ, "MODEL": model, "SETTINGS": json.dumps(s), "PYTORCH_ALLOC_CONF": "expandable_segments:True"}).returncode
        if meter.flag.exists() and code:
            raise Paused
        if code and not may_fail:
            sys.exit(f"{part} failed (exit code {code}); the message is above. Starting it again continues from here.")
        return code == 0

    def finish(result, summary):
        summary = {"result": result, "dollars": round(meter.spent(), 2), "plan": json.loads(plan_file.read_text()), **summary}
        (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
        print("\n" + json.dumps({k: v for k, v in summary.items() if k != "examples"}, indent=1, ensure_ascii=False), flush=True)
        return "done"

    try:
        # 1: what fits, and how fast it is
        practice, test = load("practice.json"), load("test.json")
        if not plan_file.exists():
            longest = sorted((c for v in practice.values() for c in v["3"]), key=lambda c: -len(text(c, STYLE)))[:48]
            (out / "longest.json").write_text(json.dumps({"mixed": {"1": [{**c, "id": f"longest-mixed-1-{i:04d}"} for i, c in enumerate(longest)]}}))
            for s in SETTINGS:
                where = Path("/tmp/speed")
                shutil.rmtree(where, ignore_errors=True)
                if run("Testing " + json.dumps(s)[:60], "train", out / "longest.json", where, STYLE, 0, 4, tries=8, always=True, may_fail=True, **s):
                    break
            else:
                sys.exit("no settings fit the card; the messages are above")
            done = json.loads((where / "done.json").read_text())
            step = max(done["step_seconds"])
            tests = 3 * -(-len(test) // TRIES_BATCH) * LENGTH * 0.04 + 1800                # seconds for all tries on the test, at 0.04 s a token
            left = PLANNED / PER_SECOND - meter.spent() / PER_SECOND - tests
            steps = next((n for n in STEPS if 2 * n * step <= left), None)
            plan = {"settings": s, "seconds per step": round(step, 1), "peak GiB": done["peak_gib"], "steps": steps, "hours per training, at most": round(left / 2 / 3600, 2)}
            plan_file.write_text(json.dumps(plan, indent=1))
            print("The plan:", json.dumps(plan), flush=True)
        plan = json.loads(plan_file.read_text())
        if not plan["steps"]:
            return finish("STOP: fewer than 150 steps would fit into the money", {})

        # 2: is there something to learn from?
        asked = out / "asked.jsonl"
        if not asked.exists():
            run("Untrained model, practice questions", "try", qdir / "entry.json", asked, STYLE)
        earned = sum(r["reward"] for r in jsonl(asked)) / len(jsonl(asked))
        if not LEAST <= earned <= MOST:
            return finish(f"STOP before any training: the untrained model earns {earned:.3f}, not between {LEAST} and {MOST}",
                          {"before training": look(jsonl(asked), load("entry.json")), "examples": shown(jsonl(asked), load("entry.json"))})
        print("The untrained model earns enough, and not too much, to train it.", flush=True)

        # 3: tries and trainings
        before, runs = out / "before.jsonl", {s: out / f"training-{s}" for s in SEEDS}
        if not before.exists():
            run("Untrained model, test questions", "try", qdir / "test.json", before, STYLE)
        for s, r in runs.items():
            if not (r / "done.json").exists():
                run(f"Training {s}", "train", qdir / "practice.json", r, STYLE, s, plan["steps"], plan["hours per training, at most"], 0, tries=8)
        for s, r in runs.items():
            if not (r / "after.jsonl").exists():
                run(f"Trained model {s}, test questions", "try", qdir / "test.json", r / "after.jsonl", STYLE, r / "adapter")
    except Paused:
        why = "the money for now is used up" if meter.why == "money" else "Modal's time limit for one run is near"
        print(f"\nPAUSED: {why}. Used so far: ${meter.spent():.2f}. Everything is saved, and no score was worked out.", flush=True)
        return meter.why

    # 4: the score
    after = [r / "after.jsonl" for r in runs.values()]
    old, new = group(after, before, test, PRACTISED), group(after, before, test, NEW)
    summary = {"kinds it never practised": new, "new questions of practised kinds": old, "never practised, with a practised relative": group(after, before, test, NEAR),
               "never practised, with a new step": group(after, before, test, FAR), "before": look(jsonl(before), test)}
    for s, r in runs.items():
        d, log = json.loads((r / "done.json").read_text()), jsonl(r / "tries.jsonl")
        part = lambda i: [x["reward"] for x in log if i <= x["step"] < i + 50]
        summary[f"training {s}"] = {"steps": d["steps"], "ended": d["ended"], "hours": round(d["seconds"] / 3600, 2), "model version": d["model_version"], "peak GiB": d["peak_gib"],
                                    "average reward per 50 steps": [round(sum(part(i)) / max(1, len(part(i))), 3) for i in range(0, d["steps"], 50)], "after": look(jsonl(r / "after.jsonl"), test)}
    summary["examples"] = {"before": shown(jsonl(before), test), "training 1": shown(jsonl(after[0]), test)}
    return finish(verdict(old["holds"], new["holds"]), summary)


if __name__ == "__main__":
    result = main(Path(sys.argv[1]), Path(sys.argv[2]), float(sys.argv[3]))
    sys.exit({"done": 0, "money": PAUSED, "time": PAUSED + 1}[result])

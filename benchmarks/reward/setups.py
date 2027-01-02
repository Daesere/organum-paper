"""Which setup can use the table at all? Tries without any training, on practice challenges. Two T4 cards. See SETUPS.md.

    python setups.py CHALLENGES_DIR OUT_DIR [EARLIER_OUT_DIR]

Each setup is a model and a way of asking. A finished setup is skipped when it is started again.
"""
import json, os, shutil, subprocess, sys, threading, time
from pathlib import Path

from check import HERE
from first import jsonl
from second import describe
from solve import best_constant

KIMINA, QWEN = "AI-MO/Kimina-Prover-Distill-1.7B", "Qwen/Qwen3-1.7B"
SETUPS = {"kimina, numbers first": (KIMINA, "plain"), "kimina, works first": (KIMINA, "work"), "kimina, works first, shown how": (KIMINA, "worked"),
          "qwen, works first": (QWEN, "work"), "qwen, works first, shown how": (QWEN, "worked")}
CARDS = [["kimina, works first", "kimina, works first, shown how"], ["qwen, works first", "qwen, works first, shown how", "kimina, numbers first"]]


def verdict(res, fixed):
    """The rule of SETUPS.md. Only setups that work the numbers out first can be chosen."""
    good = [n for n, r in res.items() if SETUPS[n][1] != "plain" and "average reward of a try" in r
            and (r["average reward of a try"] > fixed or r["tries that prove the exact change, percent"] >= 5)]
    if not good:
        return "STOP: no setup beats the best fixed answer or finds the exact change in 5% of its tries"
    best = max(good, key=lambda n: res[n]["average reward of a try"])
    return f"TRAIN: {best}" if res[best]["average reward of a try"] <= 0.8 else f"TOO EASY: {best}"


def main(qdir, out, earlier=None):
    t0 = time.time()
    if earlier and not out.exists():
        shutil.copytree(earlier, out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "started.json").write_text(json.dumps(SETUPS))
    file = lambda n: out / (n.replace(", ", "-").replace(" ", "-") + ".jsonl")
    hours = {}

    def card(i):
        for n in CARDS[i]:
            if not file(n).exists():
                t, (model, style) = time.time(), SETUPS[n]
                env = {**os.environ, "CUDA_VISIBLE_DEVICES": str(i), "TOKENIZERS_PARALLELISM": "false", "MODEL": os.environ.get("MODEL", model)}
                subprocess.run([sys.executable, str(HERE / "train.py"), "try", str(qdir / "practice.json"), str(file(n)), style], env=env)
                hours[n] = round((time.time() - t) / 3600, 2)

    threads = [threading.Thread(target=card, args=(i,)) for i in (0, 1)]
    [t.start() for t in threads]
    [t.join() for t in threads]

    C = json.loads((qdir / "practice.json").read_text())
    fixed, lo, hi = best_constant(C)
    res = {}
    for n in SETUPS:
        if not file(n).exists():
            res[n] = {"failed": "the message is above"}
            continue
        rows = jsonl(file(n))
        res[n] = {**describe(rows, C), "hours": hours.get(n), "average length of a reply, characters": sum(len(r["reply"]) for r in rows) // len(rows)}
        good, bad = [r for r in rows if r["proved"] is not None], [r for r in rows if r["proved"] is None]
        res[n]["examples"] = {k: [{"challenge": r["id"], "reply": r["reply"][:1200]} for r in v[::max(1, len(v) // 3)][:3]]
                              for k, v in (("accepted", good), ("refused", bad))}
    summary = {"best fixed answer": {"claim": f"Between {lo} {hi}", "average reward": fixed}, "setups": res, "result": verdict(res, fixed),
               "hours of this session": round((time.time() - t0) / 3600, 2)}
    (out / "summary.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
    print("\n" + json.dumps(summary, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

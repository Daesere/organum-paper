"""MAT-READ-5d step 1: 5c's A3 and A5 under 5c's scorer and sets (`before`, read from commit 868ba45) and under 5d's. No model call."""
import json
import subprocess
import types
from pathlib import Path

import score5a
from words5a import SLOTS

HERE = Path(__file__).resolve().parent


def at_5c(name):
    return subprocess.run(["git", "show", f"868ba45:./{name}"], cwd=HERE, capture_output=True, text=True, check=True).stdout


def parts(bench):
    nums = bench["numbers"]
    return {"60 old": dict(bench, numbers=[n for n in nums if n["set"] == "old"]),
            "20 new": dict(bench, numbers=[n for n in nums if n["set"] == "new"]), "all 80": bench}


def main():
    old = types.ModuleType("score5c")
    old.__file__ = str(HERE / "score5a.py")
    exec(compile(at_5c("score5a.py"), "score5c", "exec"), old.__dict__)
    before = parts(json.loads(at_5c("bench5c.json")))
    after = parts(json.loads((HERE / "bench5c.json").read_text()))
    answers = json.loads((HERE / "answers5c.json").read_text())
    print("| Numbers | Arm | " + " | ".join(SLOTS) + " | mean |\n|---|---|" + "---|" * (len(SLOTS) + 1))
    for p in after:
        for arm, samples in answers.items():
            a, b = old.score(before[p], samples), score5a.score(after[p], samples)
            ma, mb = (sum(x[s]["acceptable"] for s in SLOTS) / 4 for x in (a, b))
            print(f"| {p} | {arm} | " + " | ".join(f"{a[s]['acceptable']:.0%} → {b[s]['acceptable']:.0%}" for s in SLOTS) + f" | {ma:.1%} → {mb:.1%} |")
    print("\nagreement / none-rate, after")
    for p in after:
        for arm, samples in answers.items():
            b = score5a.score(after[p], samples)
            print(p, arm, {s: f"{b[s]['agreement']:.0%}/{b[s]['none']:.0%}" for s in SLOTS})


if __name__ == "__main__":
    main()

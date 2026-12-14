"""MAT-READ-5e step 1, no model call: 5c's A3 and 5d's trimmed A3T under the acceptable sets before (commit 9ed9220) and after."""
import json
import subprocess
from pathlib import Path

import score5a
from words5a import SLOTS

HERE = Path(__file__).resolve().parent


def main():
    was = json.loads(subprocess.run(["git", "show", "9ed9220:./bench5c.json"], cwd=HERE, capture_output=True, text=True, check=True).stdout)
    now = json.loads((HERE / "bench5c.json").read_text())
    arms = {"A3 (5c)": json.loads((HERE / "answers5c.json").read_text())["A3"], "A3T (5d)": json.loads((HERE / "answers5d.json").read_text())["A3T"]}
    print("| Arm | " + " | ".join(SLOTS) + " | mean |\n|---|" + "---|" * (len(SLOTS) + 1))
    for arm, samples in arms.items():
        a, b = score5a.score(was, samples), score5a.score(now, samples)
        mean = lambda x: sum(x[s]["acceptable"] for s in SLOTS) / len(SLOTS)
        print(f"| {arm} | " + " | ".join(f"{a[s]['acceptable']:.0%} → {b[s]['acceptable']:.0%}" for s in SLOTS) + f" | {mean(a):.1%} → {mean(b):.1%} |")


if __name__ == "__main__":
    main()

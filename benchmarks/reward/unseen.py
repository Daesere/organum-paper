"""After the fact, not planned before the run: could the third run's model have looked its answers up?

    python unseen.py CHALLENGES_DIR SUMMARY.json

From the summary alone. The challenges a training can have been given are the first ones of each level's shuffled list, as many as
the summary counts, and a few to spare. Test challenges whose numbers, differences or answer are not among them could not be
looked up. The summary doesn't say which tries failed, so all failures are counted against these: the shares are lower bounds.
"""
import json, sys
from pathlib import Path

from levels import Matchmaker
from solve import change

SPARE = 16
numbers = lambda c: tuple(tuple(a[:2]) for a in c["arms"])


def differences(c):
    (side, serious), (side2, serious2) = numbers(c)
    return side - side2, serious2 - serious


def rounds(c):
    side, serious = differences(c)
    return 10 * side % serious != 0


def main(d, summary):
    test, levels, s = json.loads((d / "test.json").read_text()), json.loads((d / "levels.json").read_text()), json.loads(summary.read_text())
    for seed in (1, 2):
        t = s[f"training {seed}"]
        given = [sum(x) // 8 for x in zip(*t["tries per level, per 10 steps"])]
        pool = Matchmaker(levels, seed).pool
        seen = [c for k, n in zip("123", given) for c in pool[k][::-1][:n + SPARE]]
        per = 4
        missed = round(per * len(test) * (1 - t["after"]["tries that prove the exact change, percent"] / 100))
        print(f"training {seed}: at most {sum(given)} different challenges given; {missed} of {per * len(test)} tries on the test not exact")
        kinds = {f"{name} not in the training": [c for c in test if f(c) not in {f(x) for x in seen}]
                 for name, f in (("the four numbers", numbers), ("the two differences", differences), ("the answer", change))}
        for name, new in {**kinds, "the division has a remainder": [c for c in test if rounds(c)]}.items():
            n = per * len(new)
            print(f"  {name}: {len(new)} challenges, exact in at least {n - missed} of {n} tries ({100 * (n - missed) / n:.1f}%)")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))

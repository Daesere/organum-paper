"""Practice challenges in three levels, and the matchmaker that chooses the next one, after AlphaProof's.

    python levels.py SEED OUT.json

All are variants: a pair of recorded arms with each number moved by up to 5. They are made up, and only used for training; the
test uses recorded arms only. The level is the difference in serious problems, which can be seen in the table: it is what the
model has to divide by.
"""
import json, random, sys
from pathlib import Path

from challenges import change_challenge, pools

LEVELS, UNLOCK, WINDOW = {"1": (1, 2), "2": (1, 5), "3": (1, 100)}, 0.5, 8


def draw_levels(seed, n=1000):
    g, P, out, seen = random.Random(f"{seed}-levels"), pools("train"), {k: [] for k in LEVELS}, set()
    move = lambda x: min(100, max(0, x + g.randint(-5, 5)))
    for name, (least, most) in LEVELS.items():
        while len(out[name]) < n:
            fam = g.choice(sorted(P))
            a, b = sorted(((move(x[0]), move(x[1]), x[2]) for x in g.sample(P[fam], 2)), key=lambda x: x[1])
            if not least <= b[1] - a[1] <= most or a[0] <= b[0] or (a[:2], b[:2]) in seen:
                continue
            seen.add((a[:2], b[:2]))
            out[name].append(change_challenge(f"level-{name}-{len(out[name]):04d}", fam, a, b))
    return out


class Matchmaker:
    """Starts with level 1. A level is opened when the last 8 challenges of the one below earned 0.5 on average. Of the challenges given,
    a quarter are ones whose tries had mixed results, since they teach the most; of the rest, 70% come from the highest open level."""

    def __init__(self, levels, seed):
        self.pool, self.g = {k: list(v) for k, v in levels.items()}, random.Random(f"matchmaker-{seed}")
        for v in self.pool.values():
            self.g.shuffle(v)
        self.by_id, self.recent, self.mixed, self.open = {c["id"]: c for v in levels.values() for c in v}, {k: [] for k in levels}, [], 1

    def next(self):
        if self.mixed and self.g.random() < 0.25:
            return self.mixed.pop(self.g.randrange(len(self.mixed)))
        k = str(self.open if self.open == 1 or self.g.random() < 0.7 else self.g.randint(1, self.open - 1))
        c = self.pool[k].pop()
        self.pool[k].insert(0, c)                        # used again only after all others
        return c["id"]

    def result(self, i, rewards):
        k = i.split("-")[-2]
        self.recent[k] = (self.recent[k] + [sum(rewards) / len(rewards)])[-WINDOW:]
        if len(set(rewards)) > 1:
            self.mixed = (self.mixed + [i])[-50:]
        r = self.recent[str(self.open)]
        if self.open < len(self.pool) and len(r) == WINDOW and sum(r) / WINDOW >= UNLOCK:
            self.open += 1


class ByKind:
    """The fourth run: a matchmaker for each kind of question, and the kinds take turns."""

    def __init__(self, kinds, seed):
        self.of, self.turn = {k: Matchmaker(v, f"{seed}-{k}") for k, v in kinds.items()}, 0

    def next(self):
        k = list(self.of)[self.turn % len(self.of)]
        self.turn += 1
        return self.of[k].next()

    def result(self, i, rewards):
        self.of[i.split("-")[1]].result(i, rewards)


if __name__ == "__main__":
    Path(sys.argv[2]).write_text(json.dumps(draw_levels(sys.argv[1]), ensure_ascii=False))

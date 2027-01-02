"""Tests of the fifth run's questions: python test_kinds.py (needs Lean, no GPU, about a minute)."""
import json
from pathlib import Path

from answers import answers, pay, proof, rules
from asking import text
from kinds import KINDS, NEW, PRACTISED, SEED, main
from lean_check import check_all
from sources import half

D = Path(__file__).resolve().parent / "fifth-questions"
if not (D / "practice.json").exists():               # too large to keep here; the same seed gives the same file
    main(D)
T, P, E = (json.loads((D / f"{n}.json").read_text()) for n in ("test", "practice", "examples"))
Q = T + [{"kind": k, **c} for k, c in E.items()] + [c for v in P.values() for w in v.values() for c in w[:3]]
got = check_all([(c, proof(c, answers(c)[0])) for c in Q], 4)
assert all(g == answers(c)[0] and pay(c["pay"], g) == 1 for c, g in zip(Q, got))

# wrong claims: what a shortcut says, and the right answer with one number off by one. The seven older kinds are in test_questions.py
wrong = []
for k in KINDS:
    for c in [c for c in T if c["kind"] == k][:8]:
        A = answers(c)
        W = [r for r in rules(c).values() if r not in A] + [[n] for n, m in c["claims"].items() if not m and [n] not in A]
        W += [b for j in range(1, len(A[0])) for d in (1, -1) if (b := [x + d * (i == j) if i else x for i, x in enumerate(A[0])]) not in A and b[j] >= 0]
        wrong += [(c, w) for w in W]
assert not any(g is not None for g in check_all([(c, proof(c, w)) for c, w in wrong], 4))

# the practice has no question of the test, and none of a kind that is never practised; a prompt doesn't name its source
numbers = lambda c: json.dumps([c["kind"], c["data"]])
assert not {numbers(c) for c in T} & {numbers(c) for v in P.values() for w in v.values() for c in w}
assert set(P) == set(PRACTISED) and not set(PRACTISED) & set(NEW) and {c["kind"] for c in T} == set(PRACTISED + NEW)
assert not any("NCT0" in text(c, "work") for c in Q)
print("all tests passed:", len(Q), "questions settled,", len(wrong), "wrong claims refused")

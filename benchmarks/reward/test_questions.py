"""Tests of the fourth run's questions: python test_questions.py (needs Lean, no GPU)."""
import json
from pathlib import Path

from answers import answers, pay, proof, truth
from asking import example, text
from lean_check import check_all, parse
from questions import NEW, PRACTISED, main, recorded
from test_check import cheats

D = Path(__file__).resolve().parent / "fourth-questions"
if not (D / "practice.json").exists():               # too large to keep here; the same seed gives the same file
    main("fourth-2026-12-27", D)
T, P = json.loads((D / "test.json").read_text()), json.loads((D / "practice.json").read_text())
E = [example(k) for k in PRACTISED + NEW]
Q = T + E + [c for v in P.values() for w in v.values() for c in w[:5]]
assert all(g == answers(c)[0] and pay(c["pay"], g) == 1 for c, g in zip(Q, check_all([(c, proof(c, answers(c)[0])) for c in Q], 4)))

# Lean and the program agree on right and wrong claims
claims = []
for c in [c for i, c in enumerate(T) if i % 40 < 8]:
    a = answers(c)[0]
    if c["pay"] == "exact":
        most = max(c["data"], key=lambda r: r[0])[0] if c["kind"] == "full" else len(c["data"])
        claims += [(c, [n, i] if m else [n]) for n, m in c["claims"].items() for i in (range(1, most + 1) if m else [0])]
    else:
        claims += [(c, [a[0], a[1] + x, a[2] + y]) for x, y in ((1, 1), (-1, -1), (0, 0), (-1, 2), (3, 3)) if a[1] + x >= 0]
got = check_all([(c, proof(c, x)) for c, x in claims], 4)
assert [g is not None for g in got] == [truth(c, x) for c, x in claims]

# cheats, on the test questions of each kind, with a claim that is false
false = {c["kind"]: (c, x) for c, x in claims if not truth(c, x)}
tried = [(c, x.replace("From 0", " ".join(map(str, y))).replace("Never", " ".join(map(str, y)))) for c, y in false.values() for x in cheats]
assert not any(g is not None for g in check_all(tried, 4))
assert parse("Best 3 := by decide\n```", {"Best": 1}) == (["Best", 3], " decide") and not parse("Best := by decide\n```", {"Best": 1}) and not parse("Table 3 := by decide", {"Best": 1})

# nothing in a prompt gives the answer: it has no field of the program, and practice and test share no trial
trials = lambda h: {r[5].split("|")[0] for v in recorded(h).values() for r in v}
assert not trials("train") & trials("test")
assert not any("NCT" in text(c, s) for c in Q for s in ("work", "worked"))
print("all tests passed:", len(Q), "questions settled,", len(claims), "claims judged alike,", len(tried), "cheats refused")

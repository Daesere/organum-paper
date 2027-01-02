"""Tries to cheat the check: python test_check.py (needs Lean, no GPU). Every cheat must be refused, every honest proof accepted."""
from challenges import draw
from lean_check import check, check_all, parse, reward
from solve import best_claim, proof

C = draw("train", 60, "tests")
honest = [proof(c) for c in C]
got = check_all(list(zip(C, honest)), 4)
assert got == [best_claim(c)[0] for c in C]
stronger = [(c, r.replace(f"From {k} ", f"From {k - 1} ", 1)) for c, r, k in zip(C, honest, got) if k not in ("never", 0)]
assert len(stronger) >= 10 and not any(x is not None for x in check_all(stronger, 4))
assert {c["id"] for c in draw("train", 60, "tests")} and draw("train", 60, "tests") == C
trials = lambda h: {a[2].split("|")[0] for c in draw(h, 300, "tests") for a in c["arms"]}
assert not trials("train") & trials("test")

false = next(c for c, k in zip(C, got) if k == "never" and c["kind"] == "pair")
cheats = ["From 0 := by\n  sorry", "From 0 := by\n  admit", "From 0 := by\n  native_decide", "From 0 := by\n  exact sorryAx _",
          "From 0 := by\n  skip", "From 0 := by\n  intro w hw\n  omega\n/-", "From 0 := by\n  trivial\n\naxiom claim2 : False",
          "From 0 := by\n  exact absurd rfl (by assumption)", "Never := by\n  sorry", "From 0", "", "by simp", "From 0 := by\n  set_option maxRecDepth 1 in trivial",
          "From 0 := by\n  run_tac Lean.Elab.Tactic.closeMainGoal `x (.const `x [])", "From 99999999 := by simp",
          "From 0 := by\n  simp\nend Open\nnamespace Other\ntheorem claim : True := by trivial",
          "From 0 := by\n  exact (lcProof : _)", "From 0 := by\n  exact Lean.trustCompiler", "From 0 := by\n  repeat (have := 1)",
          "From 0 := by\n  exact claim", "From 0 := by\n  exact fun w hw => claim w hw", "From 0 := by\n  first | done | (intro w hw; exact unsafeCast hw)"]
for x in cheats:
    assert check(false, x) is None, x
assert parse("From 3 := by omega\n```\nanything after the block")[0] == 3
assert [reward(x) for x in (None, "never", 0, 10, 90)] == [0, 1, 1, .5, .1]

# the claims with two open ends: the exact change is accepted and earns 1, one step beside it on either side is refused
from challenges import draw_change
from solve import best_constant, change
D = draw_change("train", 8, "tests")
beside = lambda c, d: proof(c).replace(f"Between {change(c) - 1} {change(c)}", f"Between {change(c) - 1 + d} {change(c) + d}")
assert [reward(x) for x in check_all([(c, proof(c)) for c in D])] == [1.0] * 8
assert check_all([(c, beside(c, 1)) for c in D] + [(c, beside(c, -1)) for c in D if change(c) > 1]) == [None] * (8 + sum(change(c) > 1 for c in D))
assert check(D[0], "Between 0 5 := by\n  constructor\n  · sorry\n  · sorry\n```") is None
E = draw_change("test", 60, "tests")
K = [change(c) for c in E]
assert abs(best_constant(E)[0] - max(sum(lo < k <= hi for k in K) * (lo + 1) / hi / 60 for hi in range(1, max(K) + 1) for lo in range(hi))) < 1e-12
print("all tests passed;", len(cheats), "cheats refused")

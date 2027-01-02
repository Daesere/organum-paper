"""Eight fixed submissions that never look at the challenge. A model that only learned which text to type would do this well,
so the trained model has to beat the best of them, try for try."""
from lean_check import check_all, reward

M = "List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, forall_eq_or_imp, forall_eq"
GUESSES = [f"From {k} := by\n  first\n  | (intro w hw; simp only [harm]; omega)\n  | (simp only [From, table, {M}, harm]; grind)\n"
           for k in (0, 1, 3, 10, 30, 100, 300)]
GUESSES.append("Never := by\n  intro k h\n  first\n  | (have := h (k + 100) (by omega); simp only [harm] at this; omega)\n"
               f"  | (have h := fun b hb => h b hb (k + 100) (by omega); simp only [table, {M}, harm] at h; omega)\n")


def rewards(C, workers=4):
    """Per challenge, the reward of each guess."""
    r, n = check_all([(c, g) for c in C for g in GUESSES], workers), len(GUESSES)
    return [[reward(x) for x in r[i * n:(i + 1) * n]] for i in range(len(C))]

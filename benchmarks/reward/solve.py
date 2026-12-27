"""A special program for this one family. NEVER used for training or for the reward: it is only used after the test, to say
how strong the proved claims are, and in the tests, to know that challenges can be settled."""


def best_claim(c):
    """The strongest true claim: the smallest k, or "never"."""
    A = [a[:2] for a in c["arms"]]

    def start(a):                       # the smallest k from which a is at most every b, or None
        k = 0
        for b in A:
            if a[1] > b[1] or (a[1] == b[1] and a[0] > b[0]):
                return None
            if a[0] > b[0]:
                k = max(k, (a[0] - b[0] + b[1] - a[1] - 1) // (b[1] - a[1]))
        return k
    ks = [start(a) for a in (A if c["kind"] == "best" else A[:1])]
    ks = [(k, i) for i, k in enumerate(ks) if k is not None]
    return min(ks) if ks else ("never", None)


def change(c):
    """For the pairs with a trade-off: the smallest weight, in tenths, from which R01 does no more harm."""
    a, b = c["arms"]
    return -(-10 * (a[0] - b[0]) // (b[1] - a[1]))


def best_constant(C, power=1):
    """The best average reward of any fixed claim "Between lo hi", over all lo and hi, and that claim. Only ends next to a
    change can be best: raising lo to just below the next change, or lowering hi to the last one, keeps the same claims true."""
    K = [change(c) for c in C]
    V = sorted(set(K))
    return max((sum(lo < k <= hi for k in K) * ((lo + 1) / hi) ** power / len(K), lo, hi) for hi in V for lo in [v - 1 for v in V if v <= hi])


def proof(c):
    if c["kind"] == "change":
        k = change(c)
        return f"Between {k - 1} {k} := by\n  constructor\n  · simp [harm]\n  · intro w hw\n    simp only [harm]\n    omega\n```"
    k, i = best_claim(c)
    A = c["arms"]
    t = [f'⟨"R{j:02d}", {a[0]}, {a[1]}⟩' for j, a in enumerate(A, 1)]
    rows = " | ".join(["rfl"] * len(A))
    split = f"  simp only [table, List.mem_cons, List.not_mem_nil, or_false] at hb\n  rcases hb with {rows} <;> simp only [harm] <;> omega\n"
    if k == "never":
        j = next(j for j, b in enumerate(A) if (b[1], b[0]) < (A[0][1], A[0][0]))
        use = "h (k + 100) (by omega)" if c["kind"] == "pair" else f"h {t[j]} (by simp [table]) (k + 100) (by omega)"
        return f"Never := by\n  intro k h\n  have := {use}\n  simp only [harm] at this\n  omega\n```"
    body = {"pair": "  intro w hw\n  simp only [harm]\n  omega\n", "named": "  intro b hb w hw\n" + split,
            "best": f"  refine ⟨{t[i]}, by simp [table], ?_⟩\n  intro b hb w hw\n" + split}[c["kind"]]
    return f"From {k} := by\n{body}```"

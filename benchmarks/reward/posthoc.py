"""After the fact, not planned before the run: do a model's numbers fit their own table better than another one?

    python posthoc.py TEST.json TRIES.jsonl

The 8 tries of each challenge are given to another challenge at random, 10,000 times. If the model reads the table, its claims
earn more on their own challenge than on a random one. A claim counts as true if lo < change <= hi, by the arithmetic of
solve.py, whether or not the proof was accepted; so this looks at the numbers alone, and not at the proofs.
"""
import json, random, sys

from lean_check import parse
from solve import change

DRAWS = 10000


def own_against_shuffled(C, rows, draws=DRAWS):
    K, by = [change(c) for c in C], {c["id"]: [] for c in C}
    for r in rows:
        p = parse(r["reply"])
        by[r["id"]].append(p[0] if p and isinstance(p[0], list) else None)
    G, n = [by[c["id"]] for c in C], len(C)
    pays = lambda claims, k: sum((x[0] + 1) / x[1] for x in claims if x and x[0] < k <= x[1]) / len(claims)
    table = [[pays(g, k) for k in K] for g in G]                       # table[i][j]: the tries of challenge i on challenge j
    own, g, m = sum(table[i][i] for i in range(n)) / n, random.Random(0), []
    for _ in range(draws):
        s = g.sample(range(n), n)
        m.append(sum(table[i][s[i]] for i in range(n)) / n)
    return {"readable claims": sum(x is not None for v in G for x in v), "own table": own, "another table, average": sum(m) / draws,
            "share of the shuffles that reach the own table": sum(x >= own - 1e-12 for x in m) / draws}


if __name__ == "__main__":
    print(json.dumps(own_against_shuffled(json.load(open(sys.argv[1])), [json.loads(x) for x in open(sys.argv[2])]), indent=1))

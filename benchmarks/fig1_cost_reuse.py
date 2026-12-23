"""Fig 1 cost against library reuse, COSTS ONLY. Reads each paper's result.json from runs/fig1 and uses
only the reader-side calls (lookup, reader1, reader2): the judge's calls and every verdict, pass or join flag
are left out on purpose (the author audit of the judge is still blind). Predictors: the paper's position in
the run (the library could only grow along it) and the number of library words the reader reused.

    python fig1_cost_reuse.py runs/fig1 OUT.json
"""
import json, math, sys
from pathlib import Path

READER_CALLS = {"lookup", "reader1", "reader2"}


def spearman(x, y):
    def rk(v):
        o = sorted(range(len(v)), key=lambda i: v[i]); r = [0.0] * len(v); i = 0
        while i < len(o):
            j = i
            while j + 1 < len(o) and v[o[j + 1]] == v[o[i]]:
                j += 1
            for k in range(i, j + 1):
                r[o[k]] = (i + j) / 2
            i = j + 1
        return r
    a, b = rk(x), rk(y); n = len(a); ma, mb = sum(a) / n, sum(b) / n
    c = sum((p - ma) * (q - mb) for p, q in zip(a, b))
    return c / math.sqrt(sum((p - ma) ** 2 for p in a) * sum((q - mb) ** 2 for q in b))


def perm_p(x, y, n=20000, seed=1):
    import random
    r0, rng, y2, k = abs(spearman(x, y)), random.Random(seed), list(y), 0
    for _ in range(n):
        rng.shuffle(y2); k += abs(spearman(x, y2)) >= r0 - 1e-12
    return (k + 1) / (n + 1)


def main(run, out):
    run = Path(run)
    order = [p["id"] if isinstance(p, dict) else p for p in json.loads((run.parent.parent / "test.json").read_text())["papers"]]
    rows = []
    for pos, pid in enumerate(order, 1):
        f = run / "papers" / pid / "result.json"
        if not f.exists():
            continue
        d = json.loads(f.read_text())
        if "claims_all" not in d:      # outside the frame: no read was made
            continue
        calls = [c for c in d["calls"] if c["name"] in READER_CALLS]
        usd = sum(c["usd"] for c in calls)
        n = len(d["claims_all"]) or None
        rows.append({"paper": pid, "position": pos, "claims": len(d["claims_all"]), "reader_usd": round(usd, 4),
                     "usd_per_claim": round(usd / n, 4) if n else None, "reused_words": len(d.get("reused_words") or []),
                     "lookup_files": len(d.get("lookup") or []), "words_defined": (d.get("kinds") or {}).get("word", 0),
                     "reader_tries": sum(c["name"].startswith("reader") for c in calls),
                     "output_tokens": sum(c["usage"].get("output_tokens", 0) for c in calls)})
    R = [r for r in rows if r["usd_per_claim"] is not None]
    half = len(R) // 2
    first, second = R[:half], R[half:]
    med = lambda v: sorted(v)[len(v) // 2] if len(v) % 2 else sum(sorted(v)[len(v) // 2 - 1:len(v) // 2 + 1]) / 2
    tot = lambda g: sum(r["reader_usd"] for r in g) / sum(r["claims"] for r in g)
    S = {"papers": len(R), "note": "reader-side calls only (lookup + reader tries); no judge call, verdict or library-join flag used",
         "usd_per_claim_overall": round(tot(R), 3),
         "first_half": {"papers": len(first), "usd_per_claim": round(tot(first), 3), "median_paper_usd_per_claim": round(med([r["usd_per_claim"] for r in first]), 3),
                        "mean_reused_words": round(sum(r["reused_words"] for r in first) / len(first), 2)},
         "second_half": {"papers": len(second), "usd_per_claim": round(tot(second), 3), "median_paper_usd_per_claim": round(med([r["usd_per_claim"] for r in second]), 3),
                         "mean_reused_words": round(sum(r["reused_words"] for r in second) / len(second), 2)},
         "spearman": {}}
    for a, b in [("position", "reused_words"), ("position", "usd_per_claim"), ("reused_words", "usd_per_claim"),
                 ("reused_words", "words_defined"), ("position", "words_defined")]:
        x, y = [r[a] for r in R], [r[b] for r in R]
        S["spearman"][f"{a} vs {b}"] = {"rho": round(spearman(x, y), 3), "perm_p": round(perm_p(x, y), 4)}
    # words defined per claim (new definitions written) vs reuse
    Path(out).write_text(json.dumps({"summary": S, "papers": rows}, indent=1))
    print(json.dumps(S, indent=1))


if __name__ == "__main__":
    main(*sys.argv[1:])

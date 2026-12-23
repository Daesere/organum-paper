"""Score the Fig. 1b audit as fixed in protocol.md ("What is reported").

  python3 score.py --run ~/organum-data/reader/fig1b answers.json [--second answers2.json] [--out report.md]

answers.json is what the audit page exports: {"answers": {"<paper>:<pos>": {"verdict": "faithful" | "not faithful" |
"cant tell", ...}}}. Do not run this before every answer is in: it opens the pipeline's decisions.
"""
import argparse
import collections
import json
from math import comb
from pathlib import Path

import build

VERDICTS = ("faithful", "not faithful", "cant tell")


def clopper_pearson(k, n, alpha=0.05):
    """Exact two-sided interval for a binomial proportion, k of n."""
    if n == 0:
        return 0.0, 1.0
    cdf = lambda x, p: sum(comb(n, i) * p ** i * (1 - p) ** (n - i) for i in range(x + 1))

    def root(f):                # f is True below the root, False above
        lo, hi = 0.0, 1.0
        for _ in range(60):
            m = (lo + hi) / 2
            lo, hi = (m, hi) if f(m) else (lo, m)
        return lo
    lo = 0.0 if k == 0 else root(lambda p: 1 - cdf(k - 1, p) < alpha / 2)
    hi = 1.0 if k == n else root(lambda p: cdf(k, p) > alpha / 2)
    return lo, hi


def kappa(a, b):
    """Cohen's kappa over paired labels."""
    n = len(a)
    if not n:
        return None
    po = sum(x == y for x, y in zip(a, b)) / n
    ca, cb = collections.Counter(a), collections.Counter(b)
    pe = sum(ca[k] * cb[k] for k in set(a) | set(b)) / n / n
    return None if pe == 1 else (po - pe) / (1 - pe)


def score(cs, items, answers, second=None):
    acc = [x for x in cs if x["outcome"] == "accepted"]
    out = collections.Counter(x["outcome"] for x in cs)
    rows = []
    for x in items:
        key = f"{x['paper']}:{x['pos']}"
        v = (answers.get(key) or {}).get("verdict")
        if v not in VERDICTS:
            raise SystemExit(f"{key}: no answer or an unknown verdict ({v!r}): score only once every answer is in")
        rows.append({"key": key, "accepted": x["outcome"] == "accepted", "verdict": v})
    a_rows = [r for r in rows if r["accepted"]]
    k = sum(r["verdict"] == "faithful" for r in a_rows)
    lo, hi = clopper_pearson(k, len(a_rows))
    rej = [r for r in rows if not r["accepted"]]
    res = {"precision": k / len(a_rows) if a_rows else None, "precision_k": k, "precision_n": len(a_rows),
           "precision_interval_95": [lo, hi], "cant_tell_accepted": sum(r["verdict"] == "cant tell" for r in a_rows),
           "coverage": len(acc) / len(cs) if cs else None, "accepted": len(acc), "scored_claims": len(cs),
           "outcomes": dict(out.most_common()),
           "rejected_audited": len(rej), "rejected_found_faithful": sum(r["verdict"] == "faithful" for r in rej)}
    if second:
        keys = [r["key"] for r in rows if r["key"] in second]
        a = [next(r["verdict"] for r in rows if r["key"] == key) for key in keys]
        b = [(second.get(key) or {}).get("verdict") for key in keys]
        res["second"] = {"items": len(keys), "agreement": sum(x == y for x, y in zip(a, b)) / len(keys) if keys else None,
                         "kappa": kappa(a, b)}
    return res


def report(res):
    lo, hi = res["precision_interval_95"]
    lines = ["# Fig. 1b audit", "",
             f"**Precision of accepted claims: {res['precision_k']} of {res['precision_n']} found faithful"
             + (f" ({res['precision']:.3f}), exact 95% interval {lo:.3f} to {hi:.3f}**" if res["precision_n"] else "**")
             + f" (\"can't tell\", counted as not faithful: {res['cant_tell_accepted']}).", "",
             f"**Coverage: {res['accepted']} of {res['scored_claims']} scored claims accepted"
             + (f" ({res['coverage']:.3f})**." if res["scored_claims"] else "**."), "",
             "| Pipeline outcome | Claims |", "|---|---|"]
    lines += [f"| {k} | {v} |" for k, v in res["outcomes"].items()]
    lines += ["", f"Mixed-in rejected claims found faithful by the auditor: {res['rejected_found_faithful']} of {res['rejected_audited']}."]
    if "second" in res:
        s = res["second"]
        lines += [f"Second auditor: {s['items']} shared items, raw agreement {s['agreement']:.3f}, Cohen's kappa "
                  + ("undefined" if s["kappa"] is None else f"{s['kappa']:.3f}") + "."]
    return "\n".join(lines) + "\n"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("answers")
    ap.add_argument("--second")
    ap.add_argument("--out", default=str(build.HERE / "report.md"))
    a = ap.parse_args()
    run = Path(a.run).expanduser()
    cs = build.claims(run)
    answers = json.loads(Path(a.answers).read_text())["answers"]
    second = json.loads(Path(a.second).read_text())["answers"] if a.second else None
    res = score(cs, build.draw(cs), answers, second)
    text = report(res)
    Path(a.out).write_text(text)
    Path(a.out).with_suffix(".json").write_text(json.dumps(res, indent=1))
    print(text)


if __name__ == "__main__":
    main()

"""Records for the Fig. 2(b) tasks that use Fig. 2(a)'s predictions: the 185 Fig. 2(a) test trials,
each with Organum's kernel-certified prediction (benchmarks/runs/fig2a-retest/Fig2aRetest.lean:
shrunkRate, similarCount, WidthWithin) and the registry fields it was made from. The trial's result
(whether its primary 95% interval excluded the null) is kept for scoring and never shown, and each
trial is shown under an opaque id (TR- and 6 hex digits of the NCT id's SHA-256), not its NCT id.

    python predicted.py OUT.jsonl
"""
import hashlib, json, re, sys
from fractions import Fraction
from pathlib import Path

B = Path(__file__).resolve().parent.parent
CERT = re.compile(r'theorem r_(NCT\d+) : shrunkRate earlier ⟨"([^"]*)", "([^"]*)", "([^"]*)"⟩ 50 = (\d+)/(\d+) ∧ '
                  r'similarCount earlier ⟨[^⟩]*⟩ = (\d+) ∧ WidthWithin \((\d+)/(\d+)\) (\d+) \((\d+)/(\d+)\)')


def main(out):
    rows = {r["nct"]: r for r in map(json.loads, open(B / "fig2a" / "rows.jsonl"))}
    recs = []
    for m in CERT.finditer((B / "runs" / "fig2a-retest" / "Fig2aRetest.lean").read_text()):
        nct, ph, cond, iv, pn, pd, n, _, _, _, hn, hd = m.groups()
        r = rows[nct]
        recs.append({"id": "TR-" + hashlib.sha256(nct.encode()).hexdigest()[:6], "nct": nct, "phase": ph, "condition": cond, "intervention": iv, "p": str(Fraction(int(pn), int(pd))),
                     "similar": int(n), "half": str(Fraction(int(hn), int(hd))), "enrolment": r.get("enrolment"),
                     "masking": r.get("masking"), "allocation": r.get("allocation"), "outcome_title": r.get("outcome_title"),
                     "excludes_null": r["excludes_null"]})
    assert len(recs) == 185, len(recs)
    Path(out).write_text("".join(json.dumps(x) + "\n" for x in recs))
    print(len(recs), "trials;", sum(x["excludes_null"] for x in recs), "excluded the null")


if __name__ == "__main__":
    main(sys.argv[1])

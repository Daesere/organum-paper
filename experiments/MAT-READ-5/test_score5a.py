"""MAT-READ-5a: the scorer on a made-up bench of one number."""
from score5a import score

BENCH = {"words": ["W3b.A", "W3b.B", "W3b.Old"], "retired": {"W3b.Old": "W3b.A"},
         "numbers": [{"paper": "p", "id": "x", "stratum": "prose", "acceptable": {"method": ["W3b.A", "new"]}}]}


def test_shares_agreement_and_none():
    samples = [{"p/x": {"method": w}} for w in ("W3b.A.ctor", "W3b.Old", "new:Thing", "PUnit")] + [{}]
    got = score(BENCH, samples, slots=("method",))["method"]
    assert got == {"acceptable": 0.75, "agreement": 1 / 6, "none": 0.25, "answers": 4, "missing": 1}


def test_module_before_the_word_is_cut():
    bench = dict(BENCH, index="Reading.W3bC1 | W3b.A | structure")
    samples = [{"p/x": {"method": w}} for w in ("Reading.W3bC1.W3b.A", "W3bC1.W3b.A", "new:Reading.W3bC1.W3b.A.ctor", "Reading.W3bC9.W3b.A")]
    got = score(bench, samples, slots=("method",))["method"]
    assert got["acceptable"] == 1.0 and got["agreement"] == 0.5        # an unlisted module still reads as a new word

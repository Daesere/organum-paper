"""Tests of the draw, the blinding and the scoring, on made-up answers.  python3 test_audit.py

Nothing here prints a verdict or a stratum of an item."""
import json
import random
import re

import build
import score

CLAIMS = build.judged()
DRAWN = build.draw(CLAIMS)
KEY = {f"{x['paper']}:{x['pos']}": build.stratum(x) for x in DRAWN}


def close(a, b):
    assert abs(a - b) < 1e-9, (a, b)


def scored(rule):
    rows, sizes, papers = score.rows_for({k: {"verdict": v} for k, v in ((k, rule(k, s)) for k, s in KEY.items()) if v})
    return rows, sizes, score.estimate(rows, sizes, papers)


def test_draw():
    sizes = {s: sum(build.stratum(x) == s for x in CLAIMS) for s in ("gate only", "headline only", "both pass", "neither passes", "no file")}
    assert sizes == {"gate only": 28, "headline only": 3, "both pass": 28, "neither passes": 51, "no file": 4}
    got = {s: list(KEY.values()).count(s) for s in sizes}
    assert got == {"gate only": 28, "headline only": 3, "both pass": 5, "neither passes": 9, "no file": 0}
    assert [x["claim"] for x in build.draw(build.judged())] == [x["claim"] for x in DRAWN]


def test_the_set_is_blind():
    items = json.loads((build.HERE / "set" / "items.json").read_text())
    assert [i["key"] for i in items] == list(KEY)
    text = json.dumps(items).lower()
    for word in ("judge-headline", "\"gate", "\"headline", "stratum", "\"passes", "\"joined", "\"faithful"):
        assert word not in text, word
    reasons = {build.norm(r["why"]) for x in DRAWN for j in (x["gate"], x["headline"])
               for r in j["verdict"]["records"] + [j["verdict"]["theorem"]] if len(r.get("why") or "") > 30}
    whole = build.norm(json.dumps(items, ensure_ascii=False))
    assert not any(r in whole for r in reasons)
    for i in items:                         # another paper's id would show that its file passed the gate
        assert set(re.findall(r"W\d{6,}", json.dumps({k: v for k, v in i.items() if k not in ("pdf", "doi")}))) <= {i["key"].split(":")[0]}, i["n"]


def test_records_shown_are_the_ones_lean_lists():
    for x in DRAWN:
        cert = (x["result"]["certificates"].get(x["entry"].get("theorem")) or {}).get("records", [])
        assert {d["name"] for d in build.lean_for(x)[1] if build.is_record(d)} == {n.split(".")[-1] for n in cert}


def test_estimates():
    # the author agrees with the locked rule everywhere: the estimate is the locked rate
    _, _, e = scored(lambda k, s: "faithful" if s == "both pass" else "not faithful")
    close(e["low"]["rate"], 28 / 114)
    close(e["high"]["rate"], 28 / 114)
    # with the gate judge everywhere
    rows, sizes, e = scored(lambda k, s: "faithful" if s in ("both pass", "gate only") else "not faithful")
    close(e["low"]["rate"], 56 / 114)
    assert score.sides(rows) == {"gate": 31}
    close(score.against_author(rows, sizes, lambda r: r["gate"])["agree"], 1)
    g = score.against_author(rows, sizes, lambda r: r["headline"])
    close(g["agree"], 79 / 110)
    close(g["passed_unfaithful"], 3 / 31)
    close(g["failed_faithful"], 28 / 79)
    # everything faithful, or everything can't tell
    _, _, e = scored(lambda k, s: "faithful")
    close(e["low"]["rate"], 110 / 114)
    _, _, e = scored(lambda k, s: "cant tell")
    close(e["low"]["rate"], 0)
    close(e["high"]["rate"], 110 / 114)
    close(e["interval"][0], 0)
    close(e["interval"][1], 110 / 114)


def test_weights():
    """One faithful answer among the 9 stands for 51/9 claims, not for one."""
    one = next(k for k, s in KEY.items() if s == "neither passes")
    _, _, e = scored(lambda k, s: "faithful" if k == one else "not faithful")
    close(e["low"]["rate"], 51 / 9 / 114)
    assert e["interval"][0] < e["low"]["rate"] < e["interval"][1]


def test_incomplete():
    _, _, e = scored(lambda k, s: "faithful" if s == "both pass" else None)
    close(e["low"]["rate"], 28 / 114)                       # 31 unanswered can't tell, 51 with no answer at all: 0 at the low end
    close(e["high"]["rate"], (28 + 31 + 51) / 114)
    assert e["low"]["paper_scale"] is None
    rows, sizes, papers = score.rows_for({})
    assert "INCOMPLETE: 0 of 45" in score.report(rows, sizes, papers)


def test_interval_covers():
    """Drawn again and again from a stratum with a known number of faithful claims, the interval misses at most 2.5%."""
    rng = random.Random(1)
    for N, n in ((28, 5), (51, 9)):
        for K in (0, 3, N // 2, N - 2, N):
            miss = 0
            for _ in range(4000):
                k = sum(i < K for i in rng.sample(range(N), n))
                lo, hi = score.hyper_interval(k, n, N, 0.025)
                miss += not lo <= K <= hi
            assert miss / 4000 <= 0.032, (N, K, miss)
    assert score.hyper_interval(5, 5, 5, 0.025) == (5, 5)


def test_report_and_bad_answers():
    rng = random.Random(2)
    ans = {k: {"verdict": rng.choice(score.VERDICTS), "reasons": ["theorem weaker"], "obstacle": "the field", "seen": rng.random() < 0.1} for k in KEY}
    text = score.report(*score.rows_for(ans))
    assert "INCOMPLETE" not in text and "theorem weaker" in text and "because of the field" in text
    for bad in ({"W1:0": {"verdict": "faithful"}}, {next(iter(KEY)): {"verdict": "yes"}}):
        try:
            score.rows_for(bad)
        except SystemExit:
            continue
        raise AssertionError("a bad answer was accepted")


if __name__ == "__main__":
    for name, f in list(globals().items()):
        if name.startswith("test_"):
            f()
            print("ok", name)

"""MAT-READ-5c step 1, code only: writes bench5c.json, bench5a's 60 numbers plus 20 whose text states a condition.

The pool: numbers 4d called an observation and answered in both reads, not among bench5a's 60, whose context or caption matches a
condition word (COND, UNIT below), shuffled per paper with seed 2. Taken by hand, in that order, when the text states a temperature,
pressure, phase, composition, size or field for that number. Passed over: a number that is itself the field, width or density; a
monolayer, bulk or polytype alone (bench5a's rules read these as the subject).
2103.17110: the first 14 that qualify. 2104.10991: the first 6 of table T4's MGGAC and rMGGAC cells ("SCAN temperature corrections are
added"); that paper states no other condition of these kinds, so it gives 6 and not 10.

The acceptable words follow bench5a.py's rules, written before any 5c model call and without reading 4d's answers for these numbers.
As they fall out for a stated condition:
 - "none" is not accepted, except for the temperature-corrected table values (5d);
 - a field's size is recorded by no conditions word, so "new" is accepted beside ExperimentalConditions;
 - ExperimentalConditions2 has no field, so it records no stated field or temperature and is not accepted;
 - for a temperature-corrected table value, Jana2021.Conditions2021 is accepted as in bench5a's rows (it names the functional, which is
   true, though it records no temperature)."""
import json
import random
import re

import bench5a
from bench5a import COMPOUND, COPY, HERE, MGGAC, P1, P2, PT, RMGGAC, STATE, TECH, row, stratum, w
from words5a import answers, load, resolver

COND = re.compile(r"(?i)temperature|cryogenic|\bpressure|\bphase\b|composition|doping|doped|thickness|layers?\b|\bsize\b|magnetic field|\bfield of\b")
UNIT = re.compile(r"\d\s?~?(K|T|GPa|kbar)\b|\\,\{?\\rm K|x\s?=\s?0\.")

EC, FIELD = "b.ExperimentalConditions", "b.ExperimentalConditions new"
WIDTH = "b.Thickness"
TCOND = "none Capelle2006.Temperature Jana2021.Conditions2021 new"
HBN = f"c.HBNEncapsulatedHost {STATE}"
GAASE = "c.GaAsWellElectronGFactor b.CarrierState new"
MONOWS = f"b.MonolayerCompound {COMPOUND} c.AExciton b.CarrierState"
FIT = f"{TECH} b.ModelEstimate"
HH = "c.HeavyHoleExcitonGFactor b.GFactor"

NEW = {
    (P2, "S359.v1"): row("b.CarrierState b.MonolayerClass c.AExciton new", "c.ExcitonicValleyCoherenceDecayTime b.PolarizationLifetime", EC, COPY),
    (P2, "S464.v2"): row("b.CarrierState new", "b.DiamagneticShift", FIELD, COPY),
    (P2, "S402.v4"): row(f"b.MonolayerCompound {HBN} c.AExciton new", "new", FIELD, f"{COPY} b.ModelEstimate new"),
    (P2, "S465.v2"): row(MONOWS, "b.DiamagneticShift", FIELD, COPY),
    (P2, "S315.v5"): row(f"c.MonolayerCompoundExtension {COMPOUND} b.CarrierState", "c.LowerConductionBandGFactor b.GFactor", f"{EC} new", FIT),
    (P2, "S136.v1"): row(f"{STATE} new", "b.DarkBrightSplitting", FIELD, TECH),
    (P2, "S96.v1"): row("b.CarrierState new", HH, WIDTH, TECH),
    (P2, "S425.v3"): row(f"{HBN} c.AExciton new", "new", FIELD, FIT),
    (P2, "S161.v1"): row(GAASE, "b.GFactor", EC, COPY),
    (P2, "S98.v2"): row(GAASE, "b.GFactor", WIDTH, TECH),
    (P2, "S427.v4"): row(f"{HBN} new", "new", FIELD, FIT),
    (P2, "S189.v1"): row(f"b.MonolayerCompound {COMPOUND} b.CarrierState b.MonolayerClass", "b.GFactor", EC, TECH),
    (P2, "S96.v4"): row("b.CarrierState new", HH, WIDTH, TECH),
    (P2, "S161.v2"): row(GAASE, "b.GFactor", EC, COPY),
    (P1, "T4r2c5.v1"): row(COMPOUND, PT, TCOND, RMGGAC),
    (P1, "T4r4c5.v1"): row(COMPOUND, PT, TCOND, RMGGAC),
    (P1, "T4r5c4.v1"): row(COMPOUND, PT, TCOND, MGGAC),
    (P1, "T4r7c5.v1"): row(COMPOUND, PT, TCOND, RMGGAC),
    (P1, "T4r2c4.v1"): row(COMPOUND, PT, TCOND, MGGAC),
    (P1, "T4r9c5.v1"): row(COMPOUND, PT, TCOND, RMGGAC),
}


# MAT-READ-5e: accepted on Thomas's brief after 5d's reading (cond5d.md): the 7 "key wrong" answers, and both answers for
# SpectralConditions and Arcudia2020.Conditions, on every band-gap table number
FIELD = "W3c.RydbergStateEnergyVsField.FieldSpec"
ALSO = {**{(P1, n): ["new"] for n in ("T4r8c5.v1", "T4r9c4.v1", "T4r6c5.v1", "T4r6c4.v1")},
        **{(P2, n): [FIELD] for n in ("S464.v2", "S402.v4", "S465.v2")}}
BAND_GAP = ["W3b.SpectralConditions", "Arcudia2020.Conditions"]


def accept_5e(n: dict) -> dict:
    more = ALSO.get((n["paper"], n["id"]), []) + (BAND_GAP if n["stratum"] == "band-gap table" else [])
    acc = n["acceptable"]
    return dict(n, acceptable=dict(acc, conditions=acc["conditions"] + [x for x in more if x not in acc["conditions"]]))


def drawn() -> dict:
    """The pool in its seed-2 order, per paper."""
    pool: dict[str, list] = {}
    for key, a in answers(load()).items():
        it = a["reads"].get("r1")
        if "observation" not in a["roles"] or len(a["reads"]) < 2 or key in bench5a.BENCH:
            continue
        text = it["context"] + " " + it["caption"]
        if COND.search(text) or UNIT.search(text):
            pool.setdefault(key[0], []).append(key)
    rng = random.Random(2)
    return {k: rng.sample(sorted(v), len(v)) for k, v in sorted(pool.items())}


def main():
    data = load()
    old = json.loads((HERE / "bench5a.json").read_text())
    index_words = {ln.split(" | ")[1] for ln in data["index"].splitlines()}
    order = drawn()
    for key, slots in NEW.items():
        assert key in order[key[0]] and key not in bench5a.BENCH, key
        assert ("none" in slots["conditions"]) == (slots["conditions"] == w(TCOND)), key
        for s, acc in slots.items():
            bad = [x for x in acc if x not in index_words and x not in ("none", "new")]
            assert not bad, (key, s, bad)
    want = set(bench5a.BENCH) | set(NEW)
    sent = json.loads((bench5a.DATA / "prompts.json").read_text()).values()
    papers = {}
    for k in (P1, P2):
        items = data["reads"][f"{k}/r1"]["items"]
        wanted = [items[n]["block"] for p, n in want if p == k]
        blocks = []
        for b in dict.fromkeys(it["block"] for it in items.values() if it["block"] in wanted):
            blocks.append({"block": b, "numbers": [{"id": n, "bench": (k, n) in want, **{f: it[f] for f in ("unit", "value", "context", "caption", "number_line")}}
                                                   for n, it in items.items() if it["block"] == b]})
            whole = bench5a.block_text(blocks[-1], [n["id"] for n in blocks[-1]["numbers"]])
            assert any(whole in p for p in sent), (k, b, "this block's text is not what 4d sent")
        papers[k] = dict(old["papers"][k], blocks=blocks)
    numbers = [dict(n, set="old") for n in old["numbers"]]
    numbers += [{"paper": k, "id": n, "stratum": stratum(k, n), "set": "new", "acceptable": s} for (k, n), s in NEW.items()]
    numbers = [accept_5e(n) for n in numbers]
    bench = dict(old, about="MAT-READ-5c: bench5a's 60 numbers and 20 with a stated condition. See bench5c.py.", numbers=numbers, papers=papers)
    res = resolver(data["words"], data["retired"])
    assert all(res(x) == x or x == "new" for n in numbers[60:] for s in n["acceptable"].values() for x in s)
    (HERE / "bench5c.json").write_text(json.dumps(bench, indent=1, ensure_ascii=False) + "\n")
    share = lambda ns: f"{sum('none' in n['acceptable']['conditions'] for n in ns)} of {len(ns)}"
    print("none acceptable for conditions: old", share(numbers[:60]), "; new", share(numbers[60:]), "; all", share(numbers))
    print("blocks", {k: len(v["blocks"]) for k, v in papers.items()}, "; bench numbers", {k: sum(n["paper"] == k for n in numbers) for k in papers})


if __name__ == "__main__":
    main()

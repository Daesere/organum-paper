"""MAT-READ-3n step 2: 30 of 3l's judged-"different" records at seed 0, read against the sentence (verdicts by hand, below).
Writes judge3n.md."""
import collections
import random
from pathlib import Path

import step1_3n as s

R, W = "judge right", "judge wrong"
V = [
    (W, "Reference 80 is the source of the copied value and the record stores it as such; the restatement turned it into a comparison reference."),
    (R, "4.3 is a fitted average dielectric constant of the surrounding layers, not WSe2's."),
    (W, "The record's property word is the mean absolute error over COH41, which is what the sentence gives; the restatement dropped the error measure."),
    (R, "7.5 is in the experimental column, yet the record attributes it to Ref. 132."),
    (R, "The row lists exciton radii; the record says screening length."),
    (R, "EA13 is a molecular electron-affinity set; the record says a solid set and reaction energies."),
    (R, "AE6 is a molecular atomization set; the record says a solid set and reaction energies."),
    (W, "Ref. 109 is the source of the SCAN values and the record stores it as such; the restatement made it a comparison reference."),
    (R, "2.0 is a length in nm; the record says a binding energy in eV."),
    (R, "129 is a citation number recorded as a radius."),
    (R, "7.5 is experimental; the record attributes it to Ref. 132."),
    (R, "The table gives error per electron; the record says system correlation energy."),
    (R, "HTBH38 is a molecular barrier set; the record's subject word is a solid benchmark set."),
    (R, "The row lists exciton radii; the record says screening length."),
    (R, "EA13 is molecular, not a solid set of reaction energies."),
    (R, "30.4 is a garbled 0.4; a g factor of 30.4 is not in the paper."),
    (R, "129 is a citation number recorded as a radius."),
    (R, "The sentence gives 0.04 to 0.08; the record states 0.04 as the value."),
    (W, "Ref. 80 is the source citation and is stored as such; WATER27 and the MGGAC value are right. The restatement misread the reference."),
    (R, "DI6 is a non-covalent molecular set; the record says a solid set."),
    (R, "The row lists exciton radii; the record says screening length."),
    (R, "PA8 is molecular, not a solid benchmark."),
    (R, "-13 (the sentence has -4 to -13 over many lines) is recorded as one g factor."),
    (R, "HB6 is molecular, not a solid benchmark."),
    (R, "500 meV is the upper end of 150 to 500 meV, recorded as the splitting."),
    (R, "131 is a citation number recorded as a radius."),
    (R, "TMAE is a total error over sets; the record makes it a set, with the quantity 'interaction energy'."),
    (W, "Ref. 80 is the source citation and is stored as such; PPS5 and 0.67 are right. The restatement misread the reference."),
    (R, "500 meV is the upper end of 150 to 500 meV, recorded as the splitting."),
    (R, "143 is a citation number recorded as a binding energy."),
]


def sample():
    rows = s.load()
    return [(i + 1, rows[i]) for i in random.Random(0).sample(range(len(rows)), 30)]


def main():
    picked = sample()
    assert len(V) == len(picked)
    n = collections.Counter(v for v, _ in V)
    out = ["# MAT-READ-3n step 2: 30 judged-\"different\" records of 3l (seed 0), read against the sentence", "",
           "The question for each: is the record really different from what the paper says? \"Judge wrong\" means the record is right.",
           f"Read by Claude (Sonnet 5.5) against the sentence, table row and paragraph the judge saw; no other model call.", "",
           f"**Judge right {n[R]}, judge wrong {n[W]}, unclear {n['unclear']}.** The numbers in brackets are those of `judge3n_list.md`.", ""]
    for k, ((num, x), (v, why)) in enumerate(zip(picked, V), 1):
        r = x["rec"]
        out += [f"{k}. [{num}] **{x['key']}**: **{v}**. {why}", f"   - sentence or row: {r['quote'][:400]}",
                f"   - restatement: {r.get('says')}", f"   - judge: {r.get('why')}"]
    (Path(__file__).resolve().parent / "judge3n.md").write_text("\n".join(out) + "\n")
    print(n)


if __name__ == "__main__":
    main()

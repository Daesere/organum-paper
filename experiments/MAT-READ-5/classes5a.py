"""MAT-READ-5a step 2: my reading of the 40 drawn numbers. Per number, per split slot: (class, why).
Writes classes5a.json, diag5a_cases.md (all 40: text seen, competing words, class) and diag5a.md (counts, 3 examples per class).

a both valid (same thing, or general against specific); b one wrong and the text it saw settles it; c one wrong and the text does not
settle it; d a word against none. Precedence for a slot with several competitors: a wrong word (b or c), then d, then a."""
import collections
import json
from pathlib import Path

from words5a import DATA, SLOTS, answers, load, split_slots

HERE = Path(__file__).resolve().parent
A, B, D = "a", "b", "d"
# recurring judgements
ENC = (A, "two new names for the same sample; neither used W3c.HBNEncapsulatedHost, which fits")
EBE = (A, "two library words for the exciton binding energy, both fit")
MASS = (B, "the header says reduced mass; Hong2021.EffectiveMass is the exciton effective mass")
TC = (D, "the row label states encapsulation or substrate; some samples put it in conditions, some leave them empty")
TM = (D, "a value cited from another work: copy word in 5 samples, empty in 1")
NOSET = (D, "the text names the test set; one read makes a subject of it, the other leaves it empty")
NOFIT = (D, "nothing states how the radius was obtained; fit words against empty")
DFTC = (D, "DFT condition words of different detail against empty; the paragraph states no conditions beyond the functional")
EXPM = (B, "column header names the functional; one sample calls the value an experimental measurement")
C = {
 1: {"subject": (A, "library host word against a new sample word, same thing"), "method": NOFIT},
 2: {"subject": (A, "the compound alone against compound on a substrate"), "method": NOFIT},
 3: {"subject": (D, "a carrier state or nothing"), "conditions": (D, "magnetic-field conditions or nothing"),
     "method": (D, "measured, copied or empty; all defensible for a cited magneto-PL value")},
 4: {"subject": (B, "MonolayerClass is a family with no formula; the number is for MoSe2"),
     "conditions": (D, "two experimental-conditions words and none"), "method": (A, "copied from ref 146, which measured it: both true")},
 5: {"subject": (D, "a carrier state or nothing"), "property": (A, "GFactor against a narrower new light-hole g factor"),
     "conditions": (D, "well width, experimental conditions or nothing"), "method": (D, "copy, measurement or nothing")},
 6: {"subject": (A, "library host word against a new sample word, same thing"), "method": NOFIT},
 7: {"property": (B, "the sentence says reduced mass; Hong2021.EffectiveMass is another quantity"),
     "conditions": (D, "five names for a high-field condition, and none"), "method": (A, "copied, magneto-optical, fan fit: all true")},
 8: {"property": (D, "the 6 is the well width where g changes sign; a property is left empty in one read"),
     "conditions": (B, "Thickness as a condition is wrong: the number is itself the width"), "method": (D, "copy, measurement or nothing")},
 9: {"subject": (A, "CarrierState covers a named quantum well; the new word is the same thing"), "property": MASS,
     "conditions": (D, "experimental conditions in one sample, else empty"), "method": (B, "a cited value; ModelEstimate has no support")},
 10: {"conditions": (D, "magnetic-field conditions or nothing"), "method": (D, "measured, magneto-optical, copied or empty")},
 11: {"subject": ENC, "property": EBE, "conditions": TC, "method": TM},
 12: {"subject": ENC, "property": MASS, "conditions": TC, "method": TM},
 13: {"subject": ENC, "property": EBE, "conditions": TC, "method": TM},
 14: {"subject": ENC, "property": EBE, "conditions": TC, "method": TM},
 15: {"subject": ENC, "property": EBE, "conditions": TC, "method": TM},
 16: {"subject": ENC, "property": MASS, "conditions": TC, "method": TM},
 17: {"subject": (B, "the row is WS2 on SiO2; one new word calls it encapsulated"), "property": EBE, "conditions": TC, "method": TM},
 18: {"subject": ENC, "property": EBE, "conditions": TC, "method": TM},
 19: {"subject": ENC, "property": MASS, "conditions": TC, "method": TM},
 20: {"subject": ENC, "property": MASS, "conditions": TC, "method": TM},
 21: {"subject": NOSET, "conditions": (B, "Conditions2021 names a meta-GGA of this paper; the value is BLOC's"),
      "method": (B, "the value is BLOC's; one sample gives rMGGAC")},
 22: {"subject": (D, "the functional as subject, or none"), "method": (A, "MGGAC functional against DFT: specific against general")},
 23: {"conditions": (B, "DFT conditions on an experimental value"), "method": (B, "a meta-GGA functional on an experimental value")},
 24: {"subject": NOSET, "property": (A, "BulkModulusMAE against a new word for the same on BM41"), "conditions": DFTC,
      "method": (B, "the sentence says SCAN; two samples give rMGGAC")},
 25: {"subject": NOSET, "conditions": DFTC, "method": (A, "rMGGAC is right; the others are more general")},
 26: {"subject": NOSET, "conditions": DFTC, "method": (B, "the sentence says SCAN; two samples give rMGGAC")},
 27: {"subject": NOSET, "conditions": DFTC, "method": (B, "the sentence says SCAN; one sample gives rMGGAC")},
 28: {"subject": NOSET, "conditions": DFTC, "method": (A, "rMGGAC is right; the others are more general")},
 29: {"subject": NOSET, "conditions": DFTC, "method": (B, "a revTPSS value cited from R142; one sample gives MGGAC")},
 30: {"method": (D, "DFT in one sample, else empty; the sentence gives no method")},
 31: {"subject": (A, "the benchmark sets in general against the HB6 set"), "property": (A, "MAE against a new energy MAE")},
 32: {"subject": (A, "new set word against W3c.PPS5Benchmark"), "property": (A, "MAE against a new energy MAE")},
 33: {"subject": NOSET, "property": (A, "MARE word against the general ErrorStatistic")},
 34: {"method": EXPM},
 35: {"subject": (A, "bulk TMDC compound against compound"), "conditions": (D, "band-gap or DFT conditions, or none"), "method": EXPM},
 36: {"subject": (A, "bulk TMDC compound against compound"), "conditions": (B, "DFT conditions on the Exp. column"),
      "method": (B, "a DFT method on the Exp. column")},
 37: {"method": EXPM},
 38: {"subject": (A, "two new names for a monolayer compound"), "conditions": (B, "DFT conditions on the Exp. column"),
      "method": (B, "a DFT method on the Exp. column")},
 39: {"subject": (D, "a set subject or none; W3b.BandGapDataset fits and neither used it"), "property": (A, "MARE word against ErrorStatistic")},
 40: {"method": EXPM},
}
NAMES = {"a": "a. both valid", "b": "b. one wrong, the text settles it", "c": "c. one wrong, the text does not settle it", "d": "d. word against none"}
EXAMPLES = {"a": [(32, "subject"), (11, "property"), (22, "method")], "b": [(36, "method"), (12, "property"), (26, "method")],
            "c": [], "d": [(11, "conditions"), (24, "subject"), (25, "conditions")]}


def main():
    data = load()
    ans = answers(data)
    drawn = [tuple(x) for x in json.loads((DATA / "draw5a.json").read_text())]
    lines = {ln.split(" | ")[1]: ln.split(" | ") for ln in data["index"].splitlines()}

    def word(w):
        if w not in lines:
            return f"`{w}`: " + ("empty slot" if w == "none" else "not in the library (a word the sample proposed)")
        p = lines[w]
        return f"`{w}` ({p[2]}): {p[4][:300]}" + (f" | {p[5][:250]}" if len(p) > 5 else "")

    def block(i, slot=None):
        key = drawn[i - 1]
        a = ans[key]
        it = a["reads"].get("r1") or a["reads"]["r2"]
        out = [f"**{i}. {key[0]} {key[1]}** ({'table' if a['table'] else 'prose'}), number \"{it['value']}\"", "",
               "Text seen (with the methods section and the whole index):", "", "> " + it["context"][:1500].replace("\n", "\n> "), ""]
        for s in [slot] if slot else split_slots(a):
            cnt = collections.Counter(a[s])
            cls, why = C[i][s]
            out += [f"- **{s}**, class {cls}: {why}. Samples: " + "; ".join(f"`{w}` x{n}" for w, n in cnt.most_common())
                    + f". Final answers r1 / r2: {' / '.join(a['final'][s])}."]
            out += [f"    - {word(w)}" for w in cnt]
        return out + [""]

    counts = collections.defaultdict(collections.Counter)
    record = {}
    for i, key in enumerate(drawn, 1):
        want = set(split_slots(ans[key]))
        assert set(C[i]) == want, (i, key, sorted(want), sorted(C[i]))
        record["/".join(key)] = {s: {"class": c, "why": w} for s, (c, w) in C[i].items()}
        for s, (c, _) in C[i].items():
            counts[c][s] += 1
    plus = collections.Counter()
    for i, key in enumerate(drawn, 1):
        for s, (c, _) in C[i].items():
            if c == "d" and len(set(ans[key][s]) - {"none"}) > 1:
                plus[s] += 1
    (HERE / "classes5a.json").write_text(json.dumps(record, indent=1) + "\n")
    head = ["| Class | " + " | ".join(SLOTS) + " | all |", "|---|" + "---|" * 5]
    head += [f"| {NAMES[c]} | " + " | ".join(str(counts[c][s]) for s in SLOTS) + f" | {sum(counts[c].values())} |" for c in "abcd"]
    head += ["| split slots | " + " | ".join(str(sum(counts[c][s] for c in "abcd")) for s in SLOTS) + f" | {sum(sum(x.values()) for x in counts.values())} |",
             "", f"Of the d cases, {sum(plus.values())} also have two or more different words besides none ("
             + ", ".join(f"{s} {plus[s]}" for s in SLOTS) + ")."]
    (HERE / "diag5a_cases.md").write_text("\n".join(["# MAT-READ-5a step 2: the 40 drawn numbers (generated by classes5a.py)", ""]
                                                    + [ln for i in range(1, 41) for ln in block(i)]) + "\n")
    text = (HERE / "diag5a_notes.md").read_text()
    examples = [ln for c in "abcd" for ln in [f"### {NAMES[c]}", ""] + ([ln for i, s in EXAMPLES[c] for ln in block(i, s)] or ["None in the 40.", ""])]
    (HERE / "diag5a.md").write_text(text.replace("<!--counts-->", "\n".join(head)).replace("<!--examples-->", "\n".join(examples)))
    print("\n".join(head))


if __name__ == "__main__":
    main()

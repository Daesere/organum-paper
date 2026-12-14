"""MAT-READ-5d step 2, code only: writes cond5d.md, every A3 and A5 conditions answer outside its acceptable set (5d's scorer and
sets), with the text, the answer, the set and a class. The classes are my reading, in CLASS below; code checks that each miss has
one."""
import collections
import json
import re
from pathlib import Path

from score5a import unqualified
from words5a import resolver

HERE = Path(__file__).resolve().parent
NEW = "new:ScanTemperatureCorrected"
FIELD = "W3c.RydbergStateEnergyVsField.FieldSpec"
BOTH, KEY, WRONG = "both valid", "key wrong", "answer wrong"
CLASS = {
    "Arcudia2020.Conditions": (BOTH, "Records a functional and spin-orbit coupling, both stated by the caption (its `mbd` is false for these). "
                               "`Jana2021.Conditions2021`, the same kind of word, is in the set."),
    "W3b.SpectralConditions": (WRONG, "Its documentation is for spectral or exciton values (momentum transfer); a band gap in this table is "
                               "neither. Its spin-orbit field would be true, so this is the closest call in the file."),
    NEW: (KEY, "The caption states a temperature correction that no library word records. The six new rows of the same table accept "
          "`new`; these old rows do not."),
    FIELD: (KEY, "It records a field size in tesla (`at (tesla : Rat)`), and the text states one. The key was built on \"a field's size "
            "is recorded by no conditions word\", which is wrong."),
    "W3c.MagneticFieldStrength": (WRONG, "A property word: the field in tesla is the value of the observation, not a condition of it."),
    "W3c.HighFieldLimitCrossover": (WRONG, "A regime label for how a state shifts with field; it asks for a dependence, direction and lower "
                                    "field the sentence does not give."),
    ("S315.v5", "none"): (BOTH, "A g factor. The doping regime stated is an assumption of the analysis, and `ExperimentalConditions` has "
                          "no doping field."),
    ("S136.v1", "none"): (BOTH, "An exchange splitting, a property of the material. A field is needed to see it, and no size is given."),
    ("S425.v3", "none"): (BOTH, "A reduced mass, a property of the material. The high-field fit is how it was obtained; no size is given."),
    ("S427.v4", "none"): (BOTH, "A reduced mass, as S425.v3. The hBN encapsulation is already carried by the accepted subject words."),
}


def text_of(it):
    s = re.search(r'sentence: "(.*)"', it["context"])
    if s:
        return s[1]
    row = re.search(r"header: (.*)", it["context"])
    return f"table caption: {it['caption'].strip().removeprefix('(table caption: ').removesuffix(')')} / header: {row[1].split(chr(10))[0]}"


def main():
    bench = json.loads((HERE / "bench5c.json").read_text())
    answers = json.loads((HERE / "answers5c.json").read_text())
    res, bare = resolver({q: {} for q in bench["words"]}, bench["retired"]), unqualified(bench["index"])
    items = {(k, n["id"]): n for k, p in bench["papers"].items() for b in p["blocks"] for n in b["numbers"]}
    body, count = [], collections.Counter()
    for n in bench["numbers"]:
        key, acc = f"{n['paper']}/{n['id']}", n["acceptable"]["conditions"]
        got = collections.Counter()
        for arm, samples in answers.items():
            for a in samples:
                if key in a:
                    g = res(bare(a[key].get("conditions")))
                    if ("new" if g.startswith("new:") else g) not in acc:
                        got[g, arm] += 1
        if not got:
            continue
        it = items[n["paper"], n["id"]]
        body += [f"## {n['paper']} {n['id']} ({n['set']}): \"{it['value']}\"", "", "> " + text_of(it).replace("\n", " "), "",
                 "Acceptable: " + ", ".join(f"`{x}`" for x in acc), "", "| Answer | A3 | A5 | Class |", "|---|---|---|---|"]
        for g in dict.fromkeys(g for g, _ in got):
            cls, _ = CLASS.get((n["id"], g)) or CLASS[g]
            body.append(f"| `{g}` | {got[g, 'A3']} | {got[g, 'A5']} | {cls} |")
            for arm in answers:
                count[cls, arm] += got[g, arm]
        body.append("")
    head = ["# MAT-READ-5d: conditions answers outside the acceptable set (5c's A3 and A5, 5d's scorer and sets)", "",
            "Classes: **key wrong**, the set leaves out an answer it should have by its own rules; **answer wrong**, the answer records "
            "something else or something not true; **both valid**, the set is reasonable and so is the answer. They are one reading, "
            "not checked by a second reader. No set was changed for them.", "", "| Class | A3 | A5 | all |", "|---|---|---|---|"]
    for c in (KEY, WRONG, BOTH):
        head.append(f"| {c} | {count[c, 'A3']} | {count[c, 'A5']} | {count[c, 'A3'] + count[c, 'A5']} |")
    total = {a: sum(v for (_, x), v in count.items() if x == a) for a in answers}
    head += [f"| all | {total['A3']} | {total['A5']} | {sum(total.values())} |", "", "## Why each answer is classed so", ""]
    head += [f"- `{k[1]}` on {k[0]}: {v[1]}" if isinstance(k, tuple) else f"- `{k}` ({v[0]}): {v[1]}" for k, v in CLASS.items()]
    (HERE / "cond5d.md").write_text("\n".join(head + [""] + body))
    print("\n".join(head[:11]))


if __name__ == "__main__":
    main()

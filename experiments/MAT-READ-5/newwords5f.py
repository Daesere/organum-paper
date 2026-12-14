"""MAT-READ-5f step 1, code only: writes newwords5f.md. The word requests of 4d and 5e by slot and paper, how many fill a slot 4d
left empty, and 40 random 5e requests (seed 0) with the library words nearest them as the definer would be shown them. The calls
(CALLS) are my reading."""
import collections
import json
import os
import random
import re
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
os.environ["ORG3D_D"] = tempfile.mkdtemp(prefix="newwords5f-")
sys.path.insert(0, str(HERE.parent / "MAT-READ-4"))
import run4d  # noqa: E402, F401  (retired words; puts the harness on sys.path)
from run4c import run3d  # noqa: E402
from organum_harness import duplicates, staged_new  # noqa: E402

D = {"4d": Path.home() / "organum-data" / "mat-read-4" / "4d", "5e": Path.home() / "organum-data" / "mat-read-5" / "5e"}
DUP, SPEC, NEW = "duplicate", "more specific", "genuinely new"
NONE = "no condition stated: the empty slot"
# draw number -> (call, the library word it duplicates or refines, note)
CALLS = {1: (DUP, "W3c.BandGapConditions", "a cited value; " + NONE), 2: (DUP, "W3c.BenchmarkConditions", NONE),
         3: (DUP, "W3b.ExperimentalConditions", NONE), 4: (DUP, "W3c.BenchmarkConditions", NONE),
         5: (NEW, "-", "the caption's temperature correction; no conditions word records it"), 6: (DUP, "W3c.BenchmarkConditions", NONE),
         7: (DUP, "W3c.ExperimentalConditions2", NONE), 8: (NEW, "-", "temperature correction, as 5"), 9: (DUP, "W3c.BenchmarkConditions", NONE),
         10: (DUP, "W3b.Thickness.layers", "an existing constructor, asked for as a new word"),
         11: (SPEC, "Rademaker2020.Conditions", "spin-orbit correction, with its functional and source"),
         12: (DUP, "W3b.Thickness", NONE + " (the well is the subject)"), 13: (DUP, "W3c.BenchmarkConditions", NONE),
         14: (DUP, "W3b.ExperimentalConditions", NONE + " (out-of-plane is part of the property)"),
         15: (DUP, "W3b.MonolayerCompound.WSe2", "an existing constructor"), 16: (DUP, "W3c.BenchmarkConditions", NONE),
         17: (DUP, "W3b.ExperimentalConditions", NONE + " (encapsulation is in the subject)"),
         18: (NEW, "-", "temperature correction, as 5"), 19: (DUP, "W3b.Thickness.bulk", "an existing constructor"),
         20: (DUP, "W3b.LayeredMagnet.CrI3", "an existing constructor"), 21: (DUP, "W3c.BenchmarkConditions", NONE),
         22: (NEW, "-", "temperature correction, as 5"), 23: (DUP, "W3b.Thickness.layers", "an existing constructor"),
         24: (DUP, "W3c.BenchmarkConditions", NONE), 25: (DUP, "W3c.BenchmarkConditions", NONE), 26: (NEW, "-", "temperature correction, as 5"),
         27: (DUP, "W3c.PercentDeviation", "the word itself"), 28: (DUP, "W3c.BandGapConditions", "monolayer is in the subject"),
         29: (DUP, "W3c.BenchmarkConditions", NONE), 30: (DUP, "W3b.ExperimentalConditions", "its environment field has hBN-encapsulated"),
         31: (DUP, "W3b.ExperimentalConditions", "its field-direction field has in-plane"),
         32: (SPEC, "W3b.GFactor", "the valley term of a g factor"), 33: (DUP, "W3c.BenchmarkConditions", NONE),
         34: (NEW, "-", "a field strength in tesla as a condition; ExperimentalConditions records only a direction"),
         35: (NEW, "-", "temperature correction, as 5"), 36: (DUP, "W3c.BenchmarkConditions", NONE),
         37: (DUP, "W3c.BenchmarkConditions", NONE), 38: (DUP, "W3c.BenchmarkConditions", NONE),
         39: (DUP, "W3b.ExperimentalConditions", "its environment field has hBN-encapsulated"), 40: (DUP, "W3c.ExcitonRadiusState", "the word itself")}


def from_empty(p) -> bool:
    """propose() makes these itself, one per number, for a slot the model left without a word."""
    return bool(re.match(r"(Subject|Property|Conditions|Method)ForT?S?\d", p["name"]))


def empty(w) -> bool:
    return w is None or str(w).strip().lower() in ("", "none", "punit")


def main():
    reads = {(a, r, k): json.loads((d / f"read_{r}" / f"{k}.json").read_text()) for a, d in D.items() for r in ("r1", "r2") for k in run3d.PAPERS}
    props = {a: {pid: p for (b, _, _), x in reads.items() if b == a for pid, p in x["word_proposals"].items()} for a in D}
    out = ["# MAT-READ-5f step 1: the word requests of 4d and 5e", "",
           "A *request* is an entry in the definition pass's input. **From empty** ones are made by code (`propose()`): the model gave "
           "no word for the slot, and each such number gets its own request to define one. **Named** ones carry a name the model gave.", "",
           "| slot | paper | 4d named | 4d from empty | 5e named | 5e from empty |", "|---|---|---|---|---|---|"]
    count = {a: collections.Counter((p["slot"], p["paper"].split("/")[0], from_empty(p)) for p in props[a].values()) for a in D}
    for slot in ("subject", "property", "conditions", "method"):
        for k in run3d.PAPERS:
            out.append(f"| {slot} | {k} | " + " | ".join(str(count[a][slot, k, e]) for a in D for e in (False, True)) + " |")
    out.append("| all | both | " + " | ".join(str(sum(v for (_, _, e), v in count[a].items() if e == x)) for a in D for x in (False, True)) + " |")

    # the same slot of the same number in 4d
    old = {(f"{k}/{r}", i["id"]): i for (a, r, k), x in reads.items() if a == "4d" for i in x["items"]}
    had = collections.Counter()
    for p in props["5e"].values():
        ws = [((old.get((p["paper"], s)) or {}).get("s2") or {}).get("words") for s in p["sites"]]
        had[p["slot"], "had a word" if any(w and not empty(w.get(p["slot"])) for w in ws) else "left it empty"] += 1
    out += ["", "## Does a 5e request fill a slot that 4d left empty?", "", "| slot | 4d left it empty | 4d had a word |", "|---|---|---|"]
    out += [f"| {s} | {had[s, 'left it empty']} | {had[s, 'had a word']} |" for s in ("subject", "property", "conditions", "method")]
    out.append(f"| all | {sum(v for (_, x), v in had.items() if x == 'left it empty')} | {sum(v for (_, x), v in had.items() if x == 'had a word')} |")

    words = json.loads((D["5e"] / "words.json").read_text())
    of = {m: c for c in words["concepts"] for m in c["members"]}
    got = collections.Counter()
    for c in words["concepts"]:
        n = sum(from_empty(props["5e"][m]) for m in c["members"])
        got["reused" if c.get("reuse") else "defined" if c["ok"] else "failed",
            "from empty only" if n == len(c["members"]) else "named only" if n == 0 else "both"] += 1
    out += ["", "## What the definition pass did with them (5e)", "", "| concept's requests | new word defined | library word reused |", "|---|---|---|"]
    out += [f"| {s} | {got['defined', s]} | {got['reused', s]} |" for s in ("from empty only", "named only", "both")]

    L, _ = run3d.layer()
    lib = duplicates.Index([(x, L.text(x)) for x in L.modules()])            # the library before 5e's definitions
    items = {(f"{k}/{r}", i["id"]): i for (a, r, k), x in reads.items() if a == "5e" for i in x["items"]}
    draw = random.Random(0).sample(sorted(props["5e"]), 40)
    tally = collections.Counter((CALLS[n][0], from_empty(props["5e"][pid])) for n, pid in enumerate(draw, 1))
    out += ["", "## 40 random 5e requests (seed 0)", "", "My calls, one reader. *Duplicate*: a library word, one of its constructors, or "
            "leaving the slot empty, already says it. *More specific*: a narrower version of a library word. *Genuinely new*: none does.", "",
            "| call | from empty | named | all |", "|---|---|---|---|"]
    out += [f"| {c} | {tally[c, True]} | {tally[c, False]} | {tally[c, True] + tally[c, False]} |" for c in (DUP, SPEC, NEW)]
    for n, pid in enumerate(draw, 1):
        p = props["5e"][pid]
        it, c = items[p["paper"], p["sites"][0]], of[pid]
        call, word, note = CALLS[n]
        near = staged_new.nearest_words(lib, p["slot"], p["name"] + " " + str(p["description"]))[:3]
        did = f"reused `{c['reuse']}`" if c.get("reuse") else f"defined `{c['qname']}`" if c["ok"] else "failed"
        out += ["", f"### {n}. `{pid.split('|')[1]}` ({p['paper']}, {p['slot']}, {'from empty' if from_empty(p) else 'named'}): **{call}**" +
                (f" of `{word}`" if word != "-" else ""), "", f"- {note}", f"- asked: {str(p['description'])[:200]}",
                f"- text: {it['quote'][:200]}", f"- nearest by the definer's search: " + ", ".join(f"`{x}`" for x in near), f"- the pass {did}"]
    (HERE / "newwords5f.md").write_text("\n".join(out) + "\n")
    print("\n".join(out[:out.index("## 40 random 5e requests (seed 0)") + 8]))


if __name__ == "__main__":
    main()

"""How a question of the fourth run is asked. Every kind, practised or not, gets one finished example about made-up numbers, so that the
form of a claim and its proof is known. The way "worked" also shows the arithmetic of the example, for the practised kinds only."""
import json, random, re
from pathlib import Path

import questions as Q
from answers import answers, proof
from kinds import KINDS

HERE = Path(__file__).resolve().parent
A = [("x", 120, 6, 90, 40, ""), ("x", 80, 2, 70, 30, ""), ("x", 40, 1, 60, 20, ""), ("y", 200, 7, 80, 25, "")]
FORMS = {"choose": ("Best i := by decide", "Nobody := by decide"), "change": ("Between lo hi := by ...",), "combine": ("Share lo hi := by decide",),
         "unreported": ("Between lo hi := by ...",), "full": ("BestDrug d := by decide", "NoDrug := by decide"),
         "correction": ("Stands := by decide", "Now i := by decide"), "entry": ("LeastOfAll i := by ...", "NotSettled := by decide")}
WORTH = {"exact": "The claim must be true.", "ratio": "The claim must be true, and the closer lo and hi are, the more it is worth. The most is earned if hi = lo + 1."}
WORTH["width"] = WORTH["ratio"]


def example(kind):
    return {"kind": kind, **_example(kind)}


def _example(kind):
    if kind in KINDS:                                # drawn once from a practice table, and left out of the practice (kinds.py)
        return json.loads((HERE / "fifth-questions/examples.json").read_text())[kind]
    g, fam = random.Random(0), "t2d_hba1c"
    if kind == "choose":
        return Q.choose(g, fam, A, (50, 80))
    if kind == "change":
        return Q.change(g, fam, [("x", 100, 4, 90, 50, ""), ("y", 100, 9, 90, 20, "")])
    if kind == "combine":
        return Q.combine(g, fam, A[:2])
    if kind == "unreported":
        return Q.unreported(g, fam, [("x", 120, 3, 90, 40, ""), ("y", 80, 7, 70, 30, "")])
    if kind == "entry":
        return next(c for s in range(1000) if (c := Q.entry(random.Random(s), fam, A[:3])) and c["bound"] > 25)
    if kind == "correction":
        return next(c for s in range(1000) if (c := Q.correction(random.Random(s), fam, A)) and c["old"] == 2 and c["meets"] == [50, 70] and answers({"kind": kind, **c})[0][0] == "Now")
    return next(c for s in range(1000) if (c := Q.full(random.Random(s), fam, [A[:2], [A[3], ("y", 50, 1, 85, 0, "")]])) and c["least"] == 80)


WORKING = {
    "choose": "Working: at least 50 patients and a benefit of at least 80: treatments 1 and 4. Their shares are 6/120 = 0.050 and 7/200 = 0.035. The smallest is 4.\n",
    "change": "Working: at weight 0, R01 is worse by 10 * (50 - 20) = 300. Each step of the weight makes up 9 - 4 = 5. 300 / 5 = 60. So R01 is still worse at 59, and no worse from 60 up.\n",
    "combine": "Working: 6 + 2 = 8 problems among 120 + 80 = 200 patients. 1000 * 8 / 200 = 40. So it is at least 40 and fewer than 41.\n",
    "unreported": "Working: R1 is no worse while (3 + m) * 80 <= 7 * 120 = 840. 840 / 80 = 10.5, so 3 + m can be at most 10, and m at most 7.\n"}
_cache = {}


def forms_of(c):
    """The claims of a question of the fifth run, with the names of their numbers."""
    return tuple(f"{n} {re.search(rf'abbrev {n} .(.*?) : Nat', c['lean'])[1]} := by decide" if m else f"{n} := by decide" for n, m in c["claims"].items())


def text(c, style):
    k = c["kind"]
    if k not in _cache:
        _cache[k] = example(k)
    e, forms = _cache[k], forms_of(c) if k in KINDS else FORMS[k]
    fill = {"ENGLISH": c["english"], "WORDS": c["words"], "LEAN": c["lean"], "WHICH": "this theorem" if len(forms) == 1 else "one of these two theorems",
            "WORTH": WORTH[c["pay"]], "FORMS": "\n".join("theorem claim : " + f for f in forms), "EXAMPLE": e["lean"],
            "WORKING": WORKING.get(k, "") if style == "worked" else "", "PROOF": proof(e, answers(e)[0]).removesuffix("```")}
    out = (HERE / "prompt-question.md").read_text()
    if k in KINDS:
        out = out.replace("about recorded trials", "about recorded results")
    for a, b in fill.items():
        out = out.replace("{" + a + "}", b)
    return out.strip()

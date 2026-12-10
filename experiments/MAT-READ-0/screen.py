"""MAT-READ-0 step 3: drop any paper that could leak a hidden case.

The cases screened against are all withheld cases of the three seed-0 splits (a superset of the one
hidden case per group), from `experiments/MAT-DRAW-1/split_*.json`. A paper is dropped when
 (1) it mentions the MP ID of a withheld case ("mp-<number>", the legacy number the store uses), or
 (2) one sentence holds the case's formula (written as the MP reduced formula) and a number that
     equals the case's value for that property when rounded to the number's own decimals (at least
     one decimal; signs ignored).
Sentences are cut at ". " / "; " and blank lines after joining line breaks; text is normalised for
LaTeX subscripts (`_`, braces, `$`) and Unicode subscripts. A formula split by the PDF into pieces
("Fe 2 O 3") is not found: a known gap, reported in the table.

Usage: python3 -I screen.py MP_SUMMARY_JSON TEXT_DIR [TEXT_DIR ...]  > writes screen.json to cwd.
Records only the kind of reason, never the matched ID, formula or value.
"""
import json, re, sys
from collections import defaultdict
from decimal import Decimal, ROUND_HALF_EVEN
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from textrules import formulas  # noqa: E402

SPLITS = HERE.parent / "MAT-DRAW-1"
VALUE = {"band_gap": "band_gap", "formation_energy": "formation_energy_per_atom",
         "magnetic_moment": "total_magnetization_normalized_formula_units"}
SUB = str.maketrans("₀₁₂₃₄₅₆₇₈₉", "0123456789")


def mp_number(alpha):
    n = 0
    for ch in alpha.split("-", 1)[1]:
        n = n * 26 + (ord(ch) - ord("a"))
    return n


def normalise(t):
    t = t.translate(SUB).replace("−", "-").replace("\u2212", "-")
    t = re.sub(r"\\(?:mathrm|text|rm)\{([^}]*)\}", r"\1", t)
    t = re.sub(r"_\{?([0-9.]+)\}?", r"\1", t)
    return re.sub(r"[$]", "", t)


def sentences(t):
    t = re.sub(r"-\n(?=[a-z])", "", t)
    t = re.sub(r"(?<!\n)\n(?!\n)", " ", t)
    return [s for s in re.split(r"(?<=[A-Za-z\)\]%])[.;]\s+|\n\s*\n", normalise(t)) if s.strip()]


def cases(summary):
    byn = {mp_number(r["material_id"]): r for r in summary}
    idx = defaultdict(list)       # formula -> [(property, value, hidden?)]
    ids, hidden_ids = set(), set()
    for p, key in VALUE.items():
        d = json.loads((SPLITS / f"split_{p}.json").read_text())
        hid = set(d["hidden"].values()) if isinstance(next(iter(d["hidden"].values())), int) else \
            {i for v in d["hidden"].values() for i in (v if isinstance(v, list) else [v])}
        for ws in d["withheld"].values():
            for i in ws:
                r = byn[i]; ids.add(i)
                if i in hid: hidden_ids.add(i)
                idx[r["formula_pretty"]].append((p, r[key], i in hid))
    return ids, hidden_ids, idx


NAMED = {"band_gap": re.compile(r"gap", re.I), "formation_energy": re.compile(r"formation", re.I),
         "magnetic_moment": re.compile(r"moment|magnetiz|magnetis|μ\s?B|µ\s?B", re.I)}


def matches(token, v):
    m = re.fullmatch(r"[-+]?(\d*)\.(\d+)", token)
    if not m: return False
    d = len(m.group(2))
    return Decimal(repr(abs(v))).quantize(Decimal(1).scaleb(-d), ROUND_HALF_EVEN) == Decimal(token.lstrip("+-"))


def screen_text(text, ids, idx):
    found = {int(x) for x in re.findall(r"\bmp-(\d+)\b", text)} & ids
    reasons = {}
    if found: reasons["mp id"] = {"hidden": any(i in HIDDEN for i in found)}
    for s in sentences(text):
        fs = formulas(s) & idx.keys()
        if not fs: continue
        nums = re.findall(r"(?<![\w.])[-+]?\d*\.\d+", s)
        for f in fs:
            for p, v, h in idx[f]:
                ms = [n for n in nums if matches(n, v)]
                if ms:
                    cur = reasons.setdefault("formula and value", {"hidden": False, "two_decimals": False, "property_named": False})
                    cur["hidden"] |= h
                    cur["two_decimals"] |= any(len(n.split(".")[1]) >= 2 for n in ms)
                    cur["property_named"] |= bool(NAMED[p].search(s))
                    cur["both"] = cur.get("both", False) or (cur["two_decimals"] and cur["property_named"])
    return reasons


if __name__ == "__main__":
    ids, HIDDEN, idx = cases(json.load(open(sys.argv[1])))
    out = {}
    for d in sys.argv[2:]:
        for f in sorted(Path(d).glob("*.txt")):
            out[f"{Path(d).name}/{f.stem}"] = screen_text(f.read_text(), ids, idx)
    Path("screen.json").write_text(json.dumps(out, indent=1) + "\n")
    drop = {k: v for k, v in out.items() if v}
    print("screened", len(out), "dropped", len(drop), "kept", len(out) - len(drop))
    print("by reason:", {r: sum(r in v for v in drop.values()) for r in ("mp id", "formula and value")})
    fv = [v["formula and value"] for v in drop.values() if "formula and value" in v]
    print("formula-and-value drops: with a 2+ decimal match", sum(x["two_decimals"] for x in fv),
          "| sentence also names the property", sum(x["property_named"] for x in fv),
          "| both", sum(x.get("both", False) for x in fv))
    print("dropped involving a hidden case (not only a withheld one):", sum(any(x["hidden"] for x in v.values()) for v in drop.values()))

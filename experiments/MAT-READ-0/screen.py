"""MAT-READ-0 step 3: drop any paper that could leak a hidden case.

The cases screened against are all withheld cases of the three seed-0 splits (a superset of the one
hidden case per group), from `experiments/MAT-DRAW-1/split_*.json`. A paper is dropped when
 (1) it mentions the MP ID of a withheld case ("mp-<number>", the legacy number the store uses), or
 (2) one sentence holds the case's formula (written as the MP reduced formula), a number that equals
     the case's value for that property when rounded to the number's own decimals (at least two
     decimals; signs ignored), and a word naming the property.
Sentences are cut at ". " / "; " and blank lines after joining line breaks; text is normalised for
LaTeX subscripts (`_`, braces, `$`) and Unicode subscripts. A formula split by the PDF into pieces
("Fe 2 O 3") is not found: a known gap, reported in the table.

Usage: python3 -I screen.py MP_SUMMARY_JSON OUT_DIR TEXT_DIR [TEXT_DIR ...]  (dirs named papers, sources).
Writes OUT_DIR/screen.json, OUT_DIR/redactions.json and OUT_DIR/sources_redacted/. Records only the kind of
reason, never the matched ID, formula or value. Papers with a flagged sentence are dropped; a source with
flagged sentences is kept with those sentences redacted.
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


def flagged(text, ids, idx):
    """The strict rule. Returns (sentences, flags) where flags maps a sentence index to a kind:
    "mp id" (the sentence names a withheld case's MP ID) or "formula and value" (the sentence holds
    a withheld case's formula, a number equal to that case's value for a property when rounded to
    the number's own decimals with at least 2 decimals, and a word naming that property)."""
    sents = sentences(text)
    flags = {}
    for i, s in enumerate(sents):
        if {int(x) for x in re.findall(r"\bmp-(\d+)\b", s)} & ids:
            flags[i] = ("mp id", any(int(x) in HIDDEN for x in re.findall(r"\bmp-(\d+)\b", s)))
            continue
        fs = formulas(s) & idx.keys()
        if not fs: continue
        nums = [n for n in re.findall(r"(?<![\w.])[-+]?\d*\.\d+", s) if len(n.split(".")[1]) >= 2]
        for f in fs:
            for p, v, h in idx[f]:
                if NAMED[p].search(s) and any(matches(n, v) for n in nums):
                    flags[i] = ("formula and value", flags.get(i, (0, False))[1] or h)
    return sents, flags


if __name__ == "__main__":
    import hashlib
    ids, HIDDEN, idx = cases(json.load(open(sys.argv[1])))
    outdir = Path(sys.argv[2]); outdir.mkdir(parents=True, exist_ok=True)
    out, redactions = {}, []
    for d in sys.argv[3:]:
        kind = Path(d).name
        for f in sorted(Path(d).glob("*.txt")):
            sents, fl = flagged(f.read_text(), ids, idx)
            out[f"{kind}/{f.stem}"] = {"strict reasons": sorted({k for k, _ in fl.values()}),
                                       "involves a hidden case": any(h for _, h in fl.values())} if fl else {}
            if fl and kind == "sources":
                (outdir / "sources_redacted").mkdir(exist_ok=True)
                red = [("[REDACTED by the screen]" if i in fl else s) for i, s in enumerate(sents)]
                (outdir / "sources_redacted" / f"{f.stem}.txt").write_text("\n".join(red))
                redactions.append({"source": f.stem, "sentences redacted": len(fl), "of": len(sents),
                                   "reasons": sorted({k for k, _ in fl.values()}),
                                   "sha256 of each redacted sentence": [hashlib.sha256(sents[i].encode()).hexdigest() for i in sorted(fl)]})
            elif kind == "sources":
                (outdir / "sources_redacted").mkdir(exist_ok=True)
                (outdir / "sources_redacted" / f"{f.stem}.txt").write_text(f.read_text())
    (outdir / "screen.json").write_text(json.dumps(out, indent=1) + "\n")
    (outdir / "redactions.json").write_text(json.dumps(redactions, indent=1) + "\n")
    drop = {k: v for k, v in out.items() if v and k.startswith("papers/")}
    n = sum(k.startswith("papers/") for k in out)
    print("papers screened", n, "dropped", len(drop), "kept", n - len(drop))
    print("by reason:", {r: sum(r in v["strict reasons"] for v in drop.values()) for r in ("mp id", "formula and value")})
    print("dropped involving a hidden case:", sum(v["involves a hidden case"] for v in drop.values()))
    print("sources redacted:", [(r["source"], r["sentences redacted"]) for r in redactions])

"""MAT-READ-1 data check: compare model-written observation records with the loaded Materials Project rows.

A record is *named* when (a) its unit is one the Materials Project properties are stored in
(`Materials.U.eV` = band gap, `eVPerAtom` = formation energy per atom, `bohrPerFormulaUnit` = total
moment per formula unit; read from the unit's mantissa) whose doc comment or name also says so (the
words "gap", "formation", "moment"/"magnetis(z)ation"), and (b) its conditions or its doc comment give
a compound: an `mp-` ID, or a chemical formula that is the formula of at least one Materials Project
material. It is *checkable* when the loaded rows (MAT-LOAD-1c, the chemical systems with 25 or more
entries, minus the one hidden case per group of the MAT-DRAW-1 split) hold a value of that property for
that compound. It *matches* when some such row, converted to the record's unit, lies within half a stored
unit of the record's value (the Materials Project value rounds to the paper's number). An *altered copy*
is the record with its value moved by 3 stored units up, or down; it is caught when it matches no row.
"""
from __future__ import annotations

import json
import math
import re
from collections import defaultdict
from functools import reduce
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LOAD = ROOT / "experiments" / "MAT-LOAD-1c" / "data"
DRAW = ROOT / "experiments" / "MAT-DRAW-1"
SUMMARY = Path.home() / "organum-data" / "mp-2026.09.28" / "summary.json"
# (mantissa) -> (property, 10^shift to turn a record's v * 10^exp into the MP unit)
UNITS = {1602176634: ("band_gap", 28), 964853321233100184: ("formation_energy", 13),
         92740100657 * 602214076: ("magnetic_moment", 19)}
ELEMENTS = set("""H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar K Ca Sc Ti V Cr Mn Fe Co Ni Cu Zn Ga Ge As Se Br Kr
Rb Sr Y Zr Nb Mo Tc Ru Rh Pd Ag Cd In Sn Sb Te I Xe Cs Ba La Ce Pr Nd Pm Sm Eu Gd Tb Dy Ho Er Tm Yb Lu Hf Ta W Re
Os Ir Pt Au Hg Tl Pb Bi Po At Rn Fr Ra Ac Th Pa U Np Pu Am Cm Bk Cf Es Fm Md No Lr""".split())
ENGLISH = {"In", "As", "At", "He", "No", "Be", "Ne", "Re", "Pa", "Am", "Os", "Ho", "Co", "Er"}
KEYWORDS = {"band_gap": r"gap", "formation_energy": r"formation", "magnetic_moment": r"moment|magnetis|magnetiz"}
_SUB = str.maketrans("₀₁₂₃₄₅₆₇₈₉", "0123456789")
_TOK = re.compile(r"(?<![A-Za-z0-9])((?:[A-Z][a-z]?\d*(?:\.\d+)?){1,12})(?![A-Za-z0-9])")
_EL = re.compile(r"([A-Z][a-z]?)(\d+(?:\.\d+)?)?")
_MPID = re.compile(r"\bmp-(?:\d+|[a-z]{8})\b")


def mp_number(alpha: str) -> int:
    n = 0
    for ch in alpha.split("-", 1)[1]:
        n = n * 26 + (ord(ch) - ord("a"))
    return n


def _key(counts: dict) -> tuple | None:
    """Reduced formula key: elements with counts divided by their gcd (counts must be whole)."""
    if not counts or any(abs(c - round(c)) > 1e-9 for c in counts.values()):
        return None
    ints = {e: int(round(c)) for e, c in counts.items()}
    g = reduce(math.gcd, ints.values())
    return tuple(sorted((e, c // g) for e, c in ints.items()))


def parse_formula(tok: str) -> dict | None:
    out, pos = defaultdict(float), 0
    for m in _EL.finditer(tok):
        if m.start() != pos or m.group(1) not in ELEMENTS:
            return None
        out[m.group(1)] += float(m.group(2) or 1); pos = m.end()
    return dict(out) if pos == len(tok) and out else None


def parse_lower(word: str) -> list[dict]:
    """All readings of a lower-case identifier such as `nd2fe14b` as element symbols with counts."""
    syms = {e.lower(): e for e in ELEMENTS}
    res = []

    def go(i, cur):
        if i == len(word):
            res.append(dict(cur)); return
        for L in (2, 1):
            s = word[i:i + L]
            if s in syms:
                m = re.match(r"\d+", word[i + L:])
                n = int(m.group()) if m else 1
                c2 = dict(cur); c2[syms[s]] = c2.get(syms[s], 0) + n
                go(i + L + (len(m.group()) if m else 0), c2)
    go(0, {})
    return res


class Store:
    """Materials Project formulas and the loaded, non-hidden rows."""

    def __init__(self):
        mp = json.loads(SUMMARY.read_text())
        self.by_key = defaultdict(set)      # reduced formula key -> numeric MP ids
        self.by_id = {}
        for m in mp:
            n = mp_number(m["material_id"])
            self.by_id[n] = m["formula_pretty"]
            c = parse_formula(m["formula_pretty"])
            k = _key(c) if c else None
            if k:
                self.by_key[k].add(n)
        summ = json.loads((LOAD / "summary.json").read_text())["properties"]
        self.rows = {}                      # property -> {id: value in the MP unit (float)}
        self.hidden = {}
        for p, info in summ.items():
            hid = set(json.loads((DRAW / f"split_{p}.json").read_text())["hidden"].values())
            kk = info["exponent k (unit 10^k)"]
            self.hidden[p] = hid
            self.rows[p] = {r["id"]: r["value"] * 10.0 ** kk for r in json.loads((LOAD / f"rows_{p}.json").read_text())
                            if r["id"] not in hid}

    def compounds(self, text: str, feat: str) -> tuple[set, str]:
        """Numeric MP ids the record names, and how (empty set when it names no compound)."""
        ids = set()
        for m in _MPID.findall(feat + " " + text):
            ids.add(int(m.split("-")[1]) if m.split("-")[1].isdigit() else mp_number(m))
        if ids:
            return ids, "mp-id"
        # a field value of the conditions that is a lower-case formula, e.g. `Material.nd2fe14b`
        for w in re.findall(r":=\s*(?:[A-Za-z0-9_.]*\.)?([a-z][a-z0-9]*)\b", feat):
            hits = {k for k in (_key(c) for c in parse_lower(w)) if k in self.by_key}
            if len(hits) == 1 and (re.search(r"\d", w) or len(next(iter(hits))) >= 2):
                return set(self.by_key[hits.pop()]), "conditions"
        for w in re.findall(r'"([^"]{1,40})"', feat) + [feat]:
            ks = self._formulas(w)
            if len(ks) == 1:
                return set(self.by_key[ks.pop()]), "conditions"
        ks = self._formulas(text)
        if len(ks) == 1:
            return set(self.by_key[ks.pop()]), "doc"
        return set(), "ambiguous" if ks else "none"

    def _formulas(self, text: str) -> set:
        found = set()
        for tok in _TOK.findall(text.translate(_SUB)):
            if tok in ENGLISH:
                continue
            c = parse_formula(tok)
            k = _key(c) if c else None
            if k and k in self.by_key and (len(c) >= 2 or re.search(r"\d", tok) or len(tok) == 2):
                found.add(k)
        return found


def check_record(store: Store, o: dict) -> dict:
    """Named / checkable / matched / altered-caught for one record dict from `records.extract`."""
    out = {"name": o["name"], "value_v": o["v"], "prop": None, "named": False, "checkable": False,
           "matched": None, "altered_caught": None, "how": None, "nearest_diff": None, "unit_steps": None}
    pu = UNITS.get(o["mant"])
    if not pu:
        return out
    prop, shift = pu
    words = (o.get("doc", "") + " " + o["name"]).lower()
    if not re.search(KEYWORDS[prop], words):          # the unit fits, but the record does not say this property
        return out
    out["prop"] = prop
    ids, how = store.compounds(o.get("doc", ""), o["feat"])
    out["how"] = how
    if not ids:
        return out
    out["named"] = True
    rows = [store.rows[prop][i] for i in ids if i in store.rows[prop]]
    if not rows:
        return out
    out["checkable"] = True
    step = 10.0 ** (o["exp"] + shift)                # one stored unit, in the MP unit
    val = o["v"] * step
    tol = 0.5 * step * (1 + 1e-9)
    out["matched"] = any(abs(r - val) <= tol for r in rows)
    out["nearest_diff"] = min(abs(r - val) for r in rows)
    out["unit_steps"] = step
    out["altered_caught"] = all(not any(abs(r - (val + s * 3 * step)) <= tol for r in rows) for s in (1, -1))
    return out


def check_paper(store: Store, obs: list[dict]) -> dict:
    rs = [check_record(store, o) for o in obs]
    return {"records": len(rs), "named": sum(r["named"] for r in rs), "checkable": sum(r["checkable"] for r in rs),
            "matched": sum(bool(r["matched"]) for r in rs),
            "altered_tested": sum(r["checkable"] and bool(r["matched"]) for r in rs),
            "altered_caught": sum(bool(r["altered_caught"]) for r in rs if r["matched"]),
            "altered_caught_all_checkable": sum(bool(r["altered_caught"]) for r in rs if r["checkable"]),
            "detail": rs}

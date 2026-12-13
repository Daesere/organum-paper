"""MAT-READ-3c: the S-new reader of 3b with four changes.

 2  units are library words (functions of a power of ten, `Name (k) : Organum.U`), created in a definition pass like any concept;
    code checks each factor and dimension against pint's standard units table and rejects a mismatch (reason logged); stage 6
    checks that the written unit is the unit of the source span, as it checks the digits
 3  stages 4 and 5 name the words they miss; a second definition pass defines each once with all its use sites; stages 4-6 rerun
    on the affected items only
 4  each record the judge calls "different" goes back to stage 4 once with the judge's reason; then the judge runs again
Models see text built here only.
"""
from __future__ import annotations

import re
from decimal import Decimal, InvalidOperation

from . import duplicates, libindex, llm, paperparse, staged, staged_new
from .llm import HAIKU, SONNET
from .staged import lean_name, num_parts, value_sig

DIMS = ("length", "mass", "time", "current", "temperature", "amount", "luminosity")
PINT_DIM = {"[length]": "length", "[mass]": "mass", "[time]": "time", "[current]": "current", "[temperature]": "temperature",
            "[substance]": "amount", "[luminosity]": "luminosity"}
LIB_UNITS = {   # words of the library at 7f3e2c8 (Organum/Materials/Units.lean): symbols as papers write them
    "Organum.Materials.U.eV": {"symbols": ["eV"], "dim": {"length": 2, "mass": 1, "time": -2}, "mant": 1602176634, "exp": -28, "lib": True},
    "Organum.Materials.U.eVPerAtom": {"symbols": ["eV/atom", "eV atom-1", "eV per atom", "eV/at", "eV/f.u.", "eV per formula unit"],
                                      "dim": {"length": 2, "mass": 1, "time": -2, "amount": -1}, "mant": 964853321233100184, "exp": -13, "lib": True},
    "Organum.Materials.U.bohrPerFormulaUnit": {"symbols": ["μB/f.u.", "µB/f.u.", "μB per formula unit", "µB per f.u.", "μB/atom", "µB/atom", "μB", "µB", "mu_B"],
                                               "dim": {"current": 1, "length": 2, "amount": -1}, "mant": 92740100657 * 602214076, "exp": -19, "lib": True},
}

# ----------------------------------------------------------------------------------------------- prompts
P2U = """You are choosing the unit of each item's value, before it is written as a Lean observation. A unit is a library word: a
function of a power of ten whose value is a unit. The unit words available are below (name | the symbols papers write for it).
Use an available word only when it is exactly the unit the text states (a unit per mole is not a unit per atom; a milli-unit is not the
unit). Otherwise propose a new word: "new:<CamelCaseName>" with a symbol and a one-sentence description. A value with no unit (a pure
number, a count, a ratio) takes "new:Dimensionless" unless a listed word fits. If the unit is written in the table header or caption of the
item's table, use that.

Reply with one JSON list in a single ```json block, one object per item:
{"item": "S12.1", "unit": "<available name>" or "new:<CamelCaseName>", "symbol": "<the unit as the paper writes it, empty for a pure number>", "description": "<one sentence>"}

<unit words>
%s
</unit words>

<items>
%s
</items>"""

P3GU = staged_new.P3G.replace("new words of a library of observations", "new unit words of a library of observations").replace(
    "the slot it fills (subject, property, conditions, method or other)", "its symbol").replace(
    "Do not group a proposal for one slot with a proposal for another\nslot. ", "Two units with different scale or dimension (meV and eV, kcal/mol and kJ/mol, eV and eV/atom) are different concepts. ")

P3UD = """You are defining ONE unit word for a library of observations. Papers write the unit with these symbols and descriptions:
%(descs)s

Use sites (paper, item, text, what the item states):
%(sites)s

Reply with one JSON object in a single ```json block:
{"name": "%(name)s", "symbols": ["<each way the papers write it>"], "pint": "<an expression the Python library pint parses to this unit, for example kcal/mol or meV>",
 "dim": {"length": 0, "mass": 0, "time": 0, "current": 0, "temperature": 0, "amount": 0, "luminosity": 0},
 "factor": "<a decimal number: how many coherent SI units (kg, m, s, A, K, mol, cd) one of this unit equals>"}
`dim` holds the exponents of the seven SI base dimensions of the unit. The factor is checked against pint's standard units table and a mismatch is rejected."""

_P4 = staged_new.P4N
_i = _P4.index("`unit`: {")
_j = _P4.index("and\n`obs_kind`")
P4C = _P4[:_i] + '`unit`: {"word": "<a unit word: the one listed with the item, or another from the unit words below>"}; ' + _P4[_j:]
P4C = P4C.replace('If an item cannot be written give it "status": one of',
                  'A slot whose word is "none" has no library word: give that item "status": "word not definable" and name each missing word in '
                  '`"missing": [{"slot": "subject|property|conditions|method", "name": "<CamelCaseName>", "description": "<one sentence, and the fields it needs>"}]`. '
                  'If an item cannot be written give it "status": one of', 1)
P4C = P4C.replace('"property": "⟨⟩", "conditions": "...", "method": "...", "number": "6.42", "cell": null, "unit": {"kind": "eV"}',
                  '"property": "⟨⟩", "conditions": "...", "method": "...", "number": "6.42", "cell": null, "unit": {"word": "Organum.Materials.U.eV"}')
P4C = P4C.replace("Definitions of the words in use (Lean):", "Unit words (name | symbols):\n%s\n\nDefinitions of the words in use (Lean):", 1)
assert P4C.count("%s") == 3, P4C.count("%s")

P4R = """A reviewer compared the records you wrote for these items with the text and found them different from it. For each item below you
see the text, what you wrote, and the reviewer's reason. Write the records again, correcting what is wrong, in the same JSON format
and only for these items. If the text does not support any record, give the item "status": "failed check".

%s"""

S5_EXTRA = """

If the reason is `word not definable`, also give on its own lines one `-- MISSING: <slot or role> | <CamelCaseName> | <one sentence, and the fields it needs>` for each word the library lacks."""


# ----------------------------------------------------------------------------------------------- units
def canon(s: str) -> str:
    """A unit string in one spelling, for comparing a symbol with the text: case kept, letters of micro and angstrom unified,
    exponents and `/` written the same way (kcal/mol, kcal mol-1, kcal·mol⁻¹ all become kcalmol-1)."""
    s = s.replace("μ", "u").replace("µ", "u").replace("Å", "A°").replace("å", "A°").replace("˚A", "A°").replace("Ang", "A°")
    sup = str.maketrans("⁻⁰¹²³⁴⁵⁶⁷⁸⁹−–", "-0123456789--")
    s = s.translate(sup)
    s = re.sub(r"\s*per\s*", "/", s)
    s = re.sub(r"[·*\^_\s]", "", s)
    m = re.match(r"^(.*?)/(.*)$", s)
    if m and "/" not in m.group(2):
        den = m.group(2).strip("()")
        s = m.group(1) + "".join(f"{t}-1" if not re.search(r"-?\d$", t) else t for t in re.findall(r"[A-Za-z°%]+-?\d*", den))
    return s


def _norm_span(s: str) -> str:
    s = s.replace("μ", "u").replace("µ", "u").replace("Å", "A°").replace("å", "A°").replace("˚A", "A°")
    return s.translate(str.maketrans("⁻⁰¹²³⁴⁵⁶⁷⁸⁹−–·", "-0123456789--*"))


def _variants(sy: str) -> list[str]:
    sy = _norm_span(sy.strip())
    out = {sy}
    m = re.match(r"^([^/]+)/([^/]+)$", sy)
    if m:
        den = m.group(2).strip()
        for t in (den,):
            out |= {f"{m.group(1).strip()} {t}-1", f"{m.group(1).strip()}*{t}-1", f"{m.group(1).strip()} {t}^-1", f"{m.group(1).strip()}*{t}^-1"}
    return sorted(out)


def unit_in_span(symbols: list[str], span: str) -> bool:
    """True when one of the symbols (in any usual spelling) stands in the text as a word of its own. A unit with no symbol (a pure number) passes."""
    if not symbols:
        return True
    sp = _norm_span(span)
    for sy in symbols:
        for v in _variants(sy):
            rx = "".join(r"\s*/\s*" if ch == "/" else r"\s*" if ch in " *" else re.escape(ch) for ch in v)
            if re.search(r"(?<![A-Za-z°])" + rx + r"(?![A-Za-z°])", sp):
                return True
    return False


_pint = None


def ureg():
    global _pint
    if _pint is None:
        import pint
        _pint = pint.UnitRegistry()
    return _pint


def pint_si(expr: str):
    """(dims dict, factor Decimal) of a pint expression in coherent SI units, or raises."""
    q = ureg()(expr)
    if not hasattr(q, "to_base_units"):
        q = ureg().Quantity(q)
    b = q.to_base_units()
    dims = {PINT_DIM[k]: int(v) for k, v in b.dimensionality.items() if k in PINT_DIM and int(v)}
    for k in b.dimensionality:
        if k not in PINT_DIM:
            raise ValueError(f"dimension {k} is not an SI base dimension")
    return dims, Decimal(repr(float(b.magnitude)))


def check_unit(spec: dict) -> tuple[bool, str, dict]:
    """Check the model's factor and dimension against pint. Returns (ok, reason, parsed spec)."""
    expr = str(spec.get("pint") or "").strip()
    if not expr:
        return False, "no pint expression", {}
    try:
        dims, std = pint_si(expr)
    except Exception as e:
        return False, f"pint cannot parse {expr!r}: {str(e)[:80]}", {}
    try:
        f = Decimal(str(spec.get("factor")).strip())
    except InvalidOperation:
        return False, f"factor {spec.get('factor')!r} is not a decimal", {}
    if f <= 0:
        return False, "factor must be positive", {}
    given = {k: int(v) for k, v in (spec.get("dim") or {}).items() if k in DIMS and v}
    if given != dims:
        return False, f"dimension {given} differs from the standard table's dimension of {expr!r}", {}
    if abs(f - std) > Decimal("1e-6") * abs(std):
        return False, f"factor {f} differs from the standard table's value for {expr!r} by a relative {float(abs(f - std) / std):.2e}", {}
    t = f.as_tuple()
    mant = int("".join(map(str, t.digits)))
    exp = int(t.exponent)
    while mant % 10 == 0 and mant:
        mant //= 10; exp += 1
    return True, "", {"dim": dims, "mant": mant, "exp": exp, "factor": str(f), "pint": expr}


def unit_lean(name: str, lns: str, desc: str, symbols: list[str], p: dict) -> str:
    dim = ", ".join(f"{a} := {b}" for a, b in p["dim"].items())
    d = "{ " + dim + " }" if dim else "Organum.Dimension.one"
    e = f"({p['exp']})" if p["exp"] < 0 else str(p["exp"])
    doc = f"{desc} Symbols: {', '.join(symbols)}. One unit is {p['factor']} coherent SI units (checked against pint: {p['pint']})."
    return (f"import Organum\n\nnamespace {lns}\n\n/-- {doc.replace('-/', '- /')} The decimal unit `10 ^ k` of it, for stating values as whole numbers. -/\n"
            f"def {name} (k : Int) : Organum.U := ⟨{d}, {p['mant']}, {e} + k⟩\n\nend {lns}\n")


def define_units(proposals: list[dict], sites_of, m: llm.LLM, layer: libindex.Work, lns: str, taken: set, workers: int = 6) -> dict:
    """Group the unit proposals (one Sonnet call), then one Sonnet call per concept; the JSON it gives is checked against pint, with up to
    3 repair rounds that give only the reason; the Lean word is written by code from the checked JSON and compiled."""
    from concurrent.futures import ThreadPoolExecutor
    log = {"proposals": len(proposals), "concepts": []}
    if not proposals:
        return log
    byid = {p["pid"]: p for p in proposals}
    listing = "\n".join(f"{p['pid']} | symbol {p['symbol']!r} | {p['name']} | {str(p['description'])[:200]} | uses {len(p['sites'])}" for p in proposals)
    out = m.json("s3g", SONNET, P3GU % listing)
    groups, seen = [], set()
    for g in (out if isinstance(out, list) else []):
        mem = [x for x in (g.get("members") or []) if x in byid and x not in seen] if isinstance(g, dict) else []
        if mem:
            seen.update(mem); groups.append({"name": lean_name(str(g.get("concept") or byid[mem[0]]["name"])), "members": mem})
    for pid in byid:
        if pid not in seen:
            groups.append({"name": byid[pid]["name"], "members": [pid]}); log.setdefault("grouping_fixes", []).append(pid)
    taken = set(taken)
    for g in groups:
        base, k = g["name"], 1
        while g["name"] in taken:
            k += 1; g["name"] = f"{base}{k}"
        taken.add(g["name"])

    def define(arg):
        g, k = arg
        qn = f"{lns}.{g['name']}"
        sites = [s for pid in g["members"] for s in sites_of(pid)]
        descs = "\n".join(f"- ({byid[p]['paper']}) symbol {byid[p]['symbol']!r}: {byid[p]['description']}" for p in g["members"])
        stext = "\n".join(f"- [{s[0]} {s[1]}] \"{s[2][:300]}\" -- {s[3]}" for s in sites[:60])
        msgs = [{"role": "user", "content": P3UD % {"descs": descs, "sites": stext, "name": g["name"]}}]
        res = {"concept": g["name"], "qname": qn, "members": g["members"], "sites": len(sites), "ok": False, "attempts": []}
        for rnd in range(staged.MAX_ROUNDS + 1):
            text = m.call("s3d", SONNET, None, msgs=msgs)
            try:
                spec = llm.parse_json(text)
                if not isinstance(spec, dict):
                    raise ValueError("not an object")
            except ValueError as e:
                reason = f"no JSON object ({e})"
                res["attempts"].append({"reason": reason}); msgs += [{"role": "assistant", "content": text}, {"role": "user", "content": reason + ". Reply with the JSON object only."}]
                continue
            ok, reason, p = check_unit(spec)
            res["attempts"].append({"spec": {k2: spec.get(k2) for k2 in ("pint", "factor", "dim", "symbols")}, "ok": ok, "reason": reason})
            if ok:
                syms = [str(x) for x in (spec.get("symbols") or []) if str(x).strip()] or [byid[g["members"][0]]["symbol"]]
                desc = byid[g["members"][0]]["description"]
                mod = f"{lns}U{k}"
                good, outp = layer.build(mod, unit_lean(g["name"], lns, desc, syms, p))
                if good:
                    res.update(ok=True, module=mod, symbols=syms, lean=unit_lean(g["name"], lns, desc, syms, p), **p)
                    return res
                reason = "the written Lean file did not compile: " + outp[:300]
                res["attempts"][-1]["reason"] = reason
            msgs += [{"role": "assistant", "content": text}, {"role": "user", "content": "Rejected: " + reason + ". Give the corrected JSON object."}]
        return res

    jobs = [(g, k) for k, g in enumerate(groups, 1)]
    with ThreadPoolExecutor(workers) as ex:
        log["concepts"] = list(ex.map(define, jobs))
    pending = {c["module"] for c in log["concepts"] if c.get("ok")}
    for c in log["concepts"]:                                # a unit word that reads the same as an earlier one is logged
        if c.get("ok"):
            duplicates.record_duplicate(layer, c, pending)
            pending.discard(c["module"])
    log["duplicates"] = [{"new": c["qname"], "of": c["duplicate_of"]} for c in log["concepts"] if c.get("duplicate_of")]
    log["defined"] = sum(c["ok"] for c in log["concepts"])
    log["rejections"] = [{"concept": c["concept"], "reason": a["reason"]} for c in log["concepts"] for a in c["attempts"] if a.get("reason")]
    return log


def is_dimless_one(k: dict) -> bool:
    return not any(k["dim"].values()) and int(k["mant"]) == 1 and int(k["exp"]) == 0


def known_units(unit_logs: list[dict]) -> dict:
    out = {k: dict(v) for k, v in LIB_UNITS.items()}
    for lg in unit_logs:
        for c in lg.get("concepts", []):
            if c.get("ok"):
                out[c["qname"]] = {"symbols": c["symbols"], "dim": c["dim"], "mant": c["mant"], "exp": c["exp"], "lib": False}
    return out


# ----------------------------------------------------------------------------------------------- unit errors (code measure)
_SUB = [("Å", "angstrom"), ("˚A", "angstrom"), ("μ", "u"), ("µ", "u"), ("−", "-"), ("–", "-"), ("·", "*"), ("%", "percent"),
        ("mHa", "millihartree"), ("Ha", "hartree"), ("Ry", "rydberg"), ("cm-1", "1/cm"), ("cm^-1", "1/cm"), ("Å", "angstrom")]


def to_pint(sym: str) -> str | None:
    s = sym.strip().strip("()[]")
    s = re.sub(r"\s*(?:/|per)\s*(?:atom|at\.?|f\.?u\.?|formula unit|unit cell|u\.c\.)\b", "", s)      # per atom: a count, as the library's words treat it
    s = re.sub(r"^W\s*/\s*\(?\s*m\s*[·*]?\s*K\s*\)?$", "W/(m*K)", s)      # W/mK is watt per metre kelvin, not per millikelvin
    for a, b in _SUB:
        s = s.replace(a, b)
    s = re.sub(r"(?<=[A-Za-z])\s+(?=[A-Za-z])", "*", s)
    s = re.sub(r"\^\s*(-?\d)", r"**\1", s)
    s = re.sub(r"([A-Za-z])(-\d)\b", r"\1**\2", s)
    s = re.sub(r"\b(angstrom|cm|nm|m)(\d)\b", r"\1**\2", s)
    return s if s and not re.search(r"[°]", s) else None


_EXT = re.compile(r"(?:[/·⋅*]\s?[A-Za-zÅ˚μµ]+(?:\^?[-−]?\d+)?)+")


def label_unit(label: str):
    """The unit a row label, column header or caption writes, in parentheses or brackets ("(eV)", "(in GPa)", "(Ec/N in mHa)"), else None.
    A bare number in parentheses is not a unit."""
    found = (re.findall(r"\(\s*in\s+([^()]{1,25})\)", label) + re.findall(r"\(([^()]{1,25})\)", label)
             + re.findall(r"[\[,]\s*([A-Za-zμµÅ%][^\],;]{0,20})\]", label))
    for cand in found:
        cand = re.split(r"(?:^|\s)in\s+", cand)[-1].strip()
        if re.fullmatch(r"[\d\s.,+-]*", cand) or not to_pint(cand):
            continue
        try:
            pint_si(to_pint(cand))
            return cand
        except Exception:
            continue
    return None


def cell_label_unit(cell: dict, caption: str) -> str | None:
    """The unit of a named table cell (LaTeX input): its row label's, else its column header's, else the caption's."""
    return label_unit(cell["row"]) or label_unit(cell["column"]) or label_unit(caption)


def source_unit(span: str, header: str, number: str):
    """The unit the text writes for `number`: the unit right after the number in the span, else a parenthesised or bare unit in the header/caption."""
    from . import candidates
    sg = candidates._sig(number)
    ms = list(candidates.VALUE.finditer(span))
    # exact text of the number first (so 3 does not match 300), then the same significant digits
    for test in (lambda g: g.replace(",", "") == number.replace(",", "").lstrip("-−"), lambda g: candidates._sig(g) == sg):
        for mm in ms:
            if test(mm.group(1).lstrip("-−")):
                u = mm.group(0)[len(mm.group(1)):].strip()
                if u:
                    ext = _EXT.match(span, mm.end())          # the unit continues: eV/˚A2, meV/atom, W/m/K
                    return u + (ext.group(0) if ext else "")
    cands = re.findall(r"\(\s*in\s+([^()]{1,25})\)", header) + re.findall(r"\(([^()]{1,25})\)", header) + re.findall(r"[\[,]\s*([A-Za-zμµÅ%][^\],;]{0,20})\]", header)
    for cand in cands:
        if to_pint(cand):
            try:
                pint_si(to_pint(cand))
                return cand
            except Exception:
                continue
    return None


PER_ATOM = re.compile(r"(?:/|per)\s*(?:atom|at\b|f\.?u\.?|formula unit)")
AVOGADRO = Decimal("6.02214076e23")


def record_physical(rec: dict, known: dict):
    """(dims, physical value of the record as Decimal) from the unit expression: `(Word (k))`, or the 3b forms."""
    ue = rec.get("unit_expr") or ""
    m = re.match(r"^\((\S+) \((-?\d+)\)\)$", ue)
    if m and m.group(1) in known:
        k = known[m.group(1)]
        return k["dim"], Decimal(rec["v"]) * Decimal(k["mant"]) * Decimal(10) ** (k["exp"] + int(m.group(2)))
    m = re.match(r"^\(Organum\.Materials\.U\.(\w+) \((-?\d+)\)\)$", ue)
    if m and f"Organum.Materials.U.{m.group(1)}" in known:
        k = known[f"Organum.Materials.U.{m.group(1)}"]
        return k["dim"], Decimal(rec["v"]) * Decimal(k["mant"]) * Decimal(10) ** (k["exp"] + int(m.group(2)))
    m = re.match(r"^\(⟨\{\s*(.*?)\s*\},\s*1,\s*(-?\d+)⟩ : Organum\.U\)$", ue)
    if m:
        dims = {a: int(b) for a, b in re.findall(r"(\w+) := (-?\d+)", m.group(1)) if int(b)}
        return dims, Decimal(rec["v"]) * Decimal(10) ** int(m.group(2))
    return None, None


def unit_error(rec: dict, span: str, header: str, known: dict, cell: tuple[dict, str] | None = None) -> str:
    """'ok', 'wrong' or 'unchecked' for one record: its physical value against the number as written times the unit the text writes."""
    dims, phys = record_physical(rec, known)
    if dims is None:
        return "unchecked"
    if cell:                              # (named cell, caption): the unit after the number in the cell, else row, column, caption
        su = source_unit(cell[0]["text"], "", rec["number"]) or cell_label_unit(*cell)
    else:
        su = source_unit(span, header, rec["number"])
    if su is None:
        return "unchecked"
    expr = to_pint(su)
    try:
        sd, sf = pint_si(expr)
    except Exception:
        return "unchecked"
    num = num_parts(rec["number"])
    if num is None:
        return "unchecked"
    if dims.get("amount") == -1 and "amount" not in sd and PER_ATOM.search(su):     # the library's eV/atom is per mole (times N_A)
        dims = {k: v for k, v in dims.items() if k != "amount"}
        phys /= AVOGADRO
    want = Decimal(rec["number"].replace(",", "").replace("−", "-").rstrip("*†‡abcdefghijklmnopqrstuvwxyz")) * sf
    if {k: v for k, v in dims.items() if v} != sd:
        return "wrong"
    return "ok" if abs(phys - want) <= Decimal("1e-4") * abs(want) else "wrong"


# ----------------------------------------------------------------------------------------------- the reader
class Reader3c(staged_new.ReaderNew):
    FIX_WND_REASON = "no compile after repair"   # a repair answer of "word not definable" is a compile failure, not a missing word
    def __init__(self, key, text, model, work, *, tag, run, known: dict):
        super().__init__(key, text, model, work, tag=tag, lns="W3b", broad=True, frozen=True)
        self.run, self.known = run, known
        self.parsed, self.recovery = paperparse.recover(text, self.parsed)
        self.units = {u["id"]: u for u in self.parsed["units"]}
        from . import candidates
        self.cands = candidates.candidates_broad(self.parsed)
        self.unit_proposals: dict[str, dict] = {}
        self.missing: dict[str, list] = {}          # item id -> [(slot, name, description)]
        self.verdicts: dict = {}
        self.hist: dict = {}
        self.claims_missing: dict = {}
        orig = self.m.call

        def call(stage, model, content, *, msgs=None, max_tokens=None):
            if stage == "s5" and msgs and "-- REASON:" in msgs[0]["content"] and S5_EXTRA not in msgs[0]["content"]:
                msgs = [dict(msgs[0], content=msgs[0]["content"] + S5_EXTRA)] + list(msgs[1:])
            text = orig(stage, model, content, msgs=msgs, max_tokens=max_tokens)
            if stage == "s5" and msgs:
                mi = re.search(r"Claim \(item (\S+),", msgs[0]["content"])
                ms = re.findall(r"--\s*MISSING:\s*([^|\n]+)\|\s*([A-Za-z_]\w*)\s*\|\s*([^\n]+)", text)
                if mi and ms:
                    self.claims_missing[mi.group(1)] = [(a.strip(), b, c.strip()) for a, b, c in ms]
            return text

        self.m.call = call

    # -- loading the cached stage 1-2 results of 3b and reading only what is new
    def load_pre(self, pre: dict):
        ids = {c["id"] for c in self.cands}
        self.items = [it for it in pre["items"] if it["cand"] in ids]
        self.new_words = pre["new_words"]
        have = {c["id"]: c for c in pre["cands"]}
        for c in self.cands:
            if c["id"] in have:
                c["votes"], c["label"] = have[c["id"]]["votes"], have[c["id"]]["label"]
        self.old_cands = {c["id"] for c in self.cands if c["id"] in have}
        self.log = pre["log"]
        self.cached_tokens = pre["tokens"]

    def read_new(self):
        """Stage 1 (3 votes) and stage 2 (frozen words) for the candidates the cached 3b results do not have (recovered tables)."""
        new = [c for c in self.cands if c["id"] not in self.old_cands]
        self.new_cands = [c["id"] for c in new]
        if not new:
            return
        full, self.cands = self.cands, new
        labels = self.log.get("labels")
        self.stage1()
        self.cands = full
        self.stage2()
        self.log["labels_new"] = self.log.get("labels")
        self.log["labels"] = labels

    # -- units
    def unit_block(self):
        return "\n".join(f"{w} | {' ; '.join(i['symbols'])}" for w, i in self.known.items() if w not in libindex.RETIRED)

    def stage2_units(self):
        todo = [it for it in self.items if it["kind"] == "data" and it["status"] is None and (it.get("s2") or {}).get("status") == "ok"]
        for i in range(0, len(todo), 40):
            b = todo[i:i + 40]
            blk = "\n".join(self.item_block([it]) + self._table_header(it) + self._caption(it) for it in b)
            out = self.m.json("s2", HAIKU, P2U % (self.unit_block(), blk))
            by = {it["id"]: it for it in b}
            for o in (out if isinstance(out, list) else []):
                if not isinstance(o, dict) or o.get("item") not in by:
                    continue
                it, u = by[o["item"]], str(o.get("unit") or "")
                if u.startswith("new:"):
                    nm = lean_name(u[4:])
                    pid = f"{self.key}/{self.run}|u:{nm}"
                    p = self.unit_proposals.setdefault(pid, {"pid": pid, "paper": f"{self.key}/{self.run}", "name": nm, "slot": "unit",
                                                             "symbol": str(o.get("symbol") or ""), "description": str(o.get("description") or "")[:240],
                                                             "depends_on": [], "sites": []})
                    p["sites"].append(it["id"])
                    it["unit_word"] = "@" + pid
                elif u in self.known:
                    it["unit_word"] = u
                else:
                    it["unit_word"] = None

    def _caption(self, it):
        u = self.units.get(it["unit"] or "")
        if not u or u["kind"] != "row":
            return ""
        t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
        return f"\n  (table caption: {t['caption'][:250]})" if t.get("caption") else ""

    def site_has_unit(self, it) -> bool:
        u = self.units.get(it["unit"] or "")
        if u and u["kind"] == "row":
            tb = next(x for x in self.parsed["tables"] if x["id"] == u["table"])
            hdr = ("" if tb.get("noheader") else self.units[tb["rows"][0]]["text"]) + " " + (tb.get("caption") or "")
        else:
            hdr = ""
        span = u["text"] if u else it["quote"]
        nums = [v["text"] for v in (it.get("values") or [])] or [""]
        return any(source_unit(span, hdr, n) for n in nums)

    def reject_dimless(self) -> list:
        """The pint rule for a dimensionless factor-1 word: it passes only for an item whose source span has no unit."""
        out = []
        for it in self.items:
            w = it.get("unit_word")
            if isinstance(w, str) and w in self.known and is_dimless_one(self.known[w]) and self.site_has_unit(it):
                it["unit_word"] = None
                out.append({"item": it["id"], "word": w, "reason": "a dimensionless factor-1 word, but the source span writes a unit"})
        self.dimless_rejected = getattr(self, "dimless_rejected", []) + out
        return out

    def apply_units(self, cmap: dict):
        for it in self.items:
            w = it.get("unit_word")
            if isinstance(w, str) and w.startswith("@"):
                it["unit_word"] = cmap.get(w[1:])

    def item_block(self, items, with_unit=True):
        base = super().item_block(items, with_unit)
        if not any(it.get("unit_word") for it in items):
            return base
        rows = base.split("\n")
        return "\n".join(r + (f" unit word: {it['unit_word']}" if it.get("unit_word") else "") for r, it in zip(rows, items))

    # -- stage 4 with unit words and missing words
    def stage4(self, only=None, reasons=None):
        cand = [it for it in self.items if it["kind"] == "data" and it["status"] is None and (it.get("s2") or {}).get("status") == "ok"
                and (only is None or it["id"] in only)]
        used = sorted({w for it in cand for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str)})
        slotmap = self.work.slot_map()
        slotnote = "\n".join(f"-- {w} fills the {slotmap[w]} slot" for w in used if w in slotmap)
        defs = self.work.definitions(used) + "\n\n" + slotnote
        for i in range(0, len(cand), 30):
            b = cand[i:i + 30]
            blk = "\n".join(self.item_block([it]) + self._table_header(it) + self._caption(it) for it in b)
            if reasons:
                blk = P4R % "\n\n".join(f"{self.item_block([it])}\nyou wrote: {it['s4']}\nreviewer: {reasons[it['id']]}" for it in b)
            out = self.m.json("s4", HAIKU, P4C % (self.unit_block(), defs + "\n\n-- words by name in this paper: " + ", ".join(used), blk))
            by = {it["id"]: it for it in b}
            for o in (out if isinstance(out, list) else []):
                if isinstance(o, dict) and o.get("item") in by:
                    by[o["item"]]["s4"] = o
                    by[o["item"]].setdefault("s4_rounds", []).append({"round": "main", "answer": o})
                    ms = o.get("missing") if o.get("status") == "word not definable" else None
                    if isinstance(ms, list):
                        self.missing[o["item"]] = [(str(x.get("slot", "")), lean_name(str(x.get("name", ""))), str(x.get("description", ""))[:240])
                                                   for x in ms if isinstance(x, dict) and x.get("name")]
        for it in cand:
            if "s4" not in it:
                it["omitted"] = "stage 4"
        if only is None:
            self.items4 = cand
        self.build_records()

    def make_record(self, it, r, n):
        if not isinstance(r, dict) or not isinstance(r.get("types"), dict):
            return None
        raw = r.get("number")
        if r.get("cell"):
            raw = self._cell_text(str(r["cell"]))
        parts = num_parts(str(raw)) if raw is not None else None
        if not parts:
            return None
        v, dec = parts
        u = r.get("unit")
        word = u.get("word") if isinstance(u, dict) else (u if isinstance(u, str) else None)
        if word not in self.known:
            word = it.get("unit_word") if it.get("unit_word") in self.known else None
        if not word or not all(isinstance(r["types"].get(s), str) for s in "SPCM"):
            return None
        kind = r.get("obs_kind") if r.get("obs_kind") in ("measurement", "simulation", "summary", "copy") else "simulation"
        name = f"r{n}_{lean_name(it['id'])}"
        return {"name": name, "item": it["id"], "unit": it["unit"], "quote": it["quote"], "number": str(raw).strip(), "v": v,
                "types": r["types"], "exprs": {k: str(r.get(k) or "⟨⟩") for k in ("subject", "property", "conditions", "method")},
                "unit_expr": f"({word} ({-dec}))", "unit_word": word, "unit_h": f"{self.known[word]['symbols'][0]}" if self.known[word]["symbols"] else "(a pure number)",
                "obs_kind": kind, "id": n, "cand": it["cand"]}

    def records_lean(self):
        # unit words of the layer are imported through their namespace like any word
        return super().records_lean()

    # -- stage 6: digits, unit, judge
    def span_of(self, rec):
        u = self.units.get(rec["unit"] or "")
        if u and u["kind"] == "row":
            t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
            hdr = "" if t.get("noheader") else self.units[t["rows"][0]]["text"]
            return u["text"], hdr + " " + (t.get("caption") or "")
        return (u["text"] if u else rec["quote"]), ""

    @staticmethod
    def spec(rec):
        return (rec["item"], rec["number"], rec["unit_word"], rec["exprs"]["subject"], rec["exprs"]["property"], rec["types"]["P"])

    def stage6(self):
        for r in self.records:
            sp = self.spec(r)
            span, hdr = self.span_of(r)
            r["digits_ok"] = value_sig(r["v"]) in staged.digits_in(span)
            sy = self.known[r["unit_word"]]["symbols"]
            r["unit_ok"] = unit_in_span(sy, span + " " + hdr)
            r.pop("unit_reason", None)
            if is_dimless_one(self.known[r["unit_word"]]):
                su = source_unit(span, hdr, r["number"])
                if su:
                    r["unit_ok"] = False
                    r["unit_reason"] = f"a dimensionless factor-1 word, but the source span writes the unit {su!r}"
            r["fields"] = (f"subject {r['exprs']['subject']} : {r['types']['S']}; property {r['exprs']['property']} : {r['types']['P']}; "
                           f"conditions {r['exprs']['conditions']}; method {r['exprs']['method']}; value {r['number']} {r['unit_h']}")
            if sp in self.verdicts:
                r.update(self.verdicts[sp])
        todo = [r for r in self.records if "verdict" not in r]
        self.judge(todo, lambda r: r["fields"], lambda r: self.quote_of(r["unit"], r["quote"]))
        for r in todo:
            self.verdicts[self.spec(r)] = {k: r[k] for k in ("says", "verdict", "vacuous", "why")}
        by = {it["id"]: it for it in self.items}
        solid = [c for c in self.claims if c.get("outcome")]
        for c in solid:
            c["quote"], c["unit"] = by[c["item"]]["quote"], by[c["item"]]["unit"]
            c["vacuous_code"] = not re.search(r"\br\d+_", c["stmt"] or "")
        todo = [c for c in solid if "verdict" not in c]
        self.judge(todo, lambda c: "Lean statement: " + (c["stmt"] or ""), lambda c: self.quote_of(c["unit"], c["quote"]))

    def flagged(self, o) -> bool:
        return super().flagged(o) or o.get("unit_ok") is False

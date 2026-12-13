"""MAT-READ-3 step a (code only): the candidates of a paper, the reference for coverage.

A candidate is a sentence (figure captions included) that holds a number with a unit, or a table cell that holds a number
and a unit (the unit is in the cell, in its column's header cell, or in the table's caption; the first column of a table is
taken as row labels unless the cell or its header carries a unit). Each candidate has an id (the unit id `S12`, or the cell id
`T2r3c2`) and the list of its values (the number as written, its digit signature). No model is called.
"""
from __future__ import annotations

import re

from . import paperparse, staged

_UNITS = (r"meV|keV|MeV|GeV|eV|Å|Angstroms?|ångström|nm|pm|[μµ]m|mm|cm|km|bohr|a\.u\.|Ry|Ha|Hartrees?|Rydbergs?|"
          r"°\s?C|℃|°|K|GPa|MPa|kPa|Pa|kbar|bar|atm|kJ|kcal|J|mol|[μµ]B|mu_B|Bohr magnetons?|%|wt\.?%|at\.?%|mol%|"
          r"THz|GHz|MHz|kHz|Hz|cm\s?[-−–]\s?1|cm\^\s?[-−–]?\s?1|S/m|S/cm|Ω|ohms?|W|mW|V|mV|kV|mA|A|Oe|T|"
          r"fs|ps|ns|[μµ]s|ms|s|min|ppm|dB|g/cm|g\s?cm|Å\s?[23³]|Å\^\s?[23]|nm\s?[23³]|f\.u\.|atoms?|u\.c\.|GW|kW|"
          r"kg|mg|g|u|amu|Da|rpm|sccm|mbar|Torr|mTorr|L|mL|[μµ]L")
_NUM = r"[-−–+]?(?:\d[\d,]*\.\d+|\d[\d,]*|\.\d+)(?:\s?[×x*·]\s?10\s?\^?\s?[-−–+]?\d+)?"
VALUE = re.compile(r"(?<![\w.\-])(" + _NUM + r")\s?(?:(?:" + _UNITS + r")(?![A-Za-z]))")
UNITWORD = re.compile(r"(?<![A-Za-z])(?:" + _UNITS + r")(?![A-Za-z])")
_NUMTOK = re.compile(r"^[-−–+]?\d[\d,]*\.?\d*(?:[eE][-−+]?\d+)?[*†‡a-z]?$")


def _sig(num: str) -> str | None:
    base = re.split(r"\s?[×x*·]\s?10", num)[0]
    p = staged.num_parts(base)
    return staged.value_sig(p[0]) if p else None


def values_in(text: str) -> list[dict]:
    out = []
    for m in VALUE.finditer(text):
        sg = _sig(m.group(1))
        if sg is not None:
            out.append({"text": m.group(0).strip(), "num": m.group(1).strip(), "sig": sg})
    return out


def candidates(parsed: dict) -> list[dict]:
    """[{'id','unit','kind': 'sentence'|'cell','values': [{'text','num','sig'}]}] in reading order."""
    out = []
    tables = {t["id"]: t for t in parsed["tables"]}
    for u in parsed["units"]:
        if u["kind"] == "sentence":
            v = values_in(u["text"])
            if v:
                out.append({"id": u["id"], "unit": u["id"], "kind": "sentence", "values": v})
            continue
        t = tables[u["table"]]
        header = parsed_unit(parsed, t["rows"][0])
        cap_unit = bool(UNITWORD.search(t["caption"] or ""))
        for ci, c in enumerate(u["cells"], 1):
            if u["id"] == t["rows"][0] or not c["numeric"]:
                continue
            own = bool(values_in(c["text"]))
            hdr = header["cells"][ci - 1]["text"] if len(header["cells"]) == len(u["cells"]) and ci <= len(header["cells"]) else ""
            hdr_unit = bool(UNITWORD.search(hdr))
            if ci == 1 and len(u["cells"]) > 2 and not (own or hdr_unit):
                continue
            if own or hdr_unit or cap_unit:
                sg = _sig(c["text"])
                if sg is not None:
                    out.append({"id": c["id"], "unit": u["id"], "kind": "cell", "values": [{"text": c["text"], "num": c["text"], "sig": sg}]})
    return out


def parsed_unit(parsed, uid):
    return next(u for u in parsed["units"] if u["id"] == uid)


# ---------------------------------------------------------------------------------------------- MAT-READ-3b: broad rule
COMPARE = re.compile(r"(?<![A-Za-z])(?:larger|smaller|higher|lower|greater|less|fewer|exceed\w*|outperform\w*|better|worse|than|versus|vs\.?|"
                     r"similar to|same as|comparable|ordering|order of|ranks?)(?![A-Za-z])|[<>≤≥]", re.I)
ANYNUM = re.compile(r"(?<![\w.\-])[-−–+]?(?:\d[\d,]*\.\d+|\d[\d,]*|\.\d+)(?![\w])")


def numbers_in(text: str) -> list[dict]:
    out = []
    for m in ANYNUM.finditer(text):
        sg = _sig(m.group(0))
        if sg is not None:
            out.append({"text": m.group(0).strip(), "num": m.group(0).strip(), "sig": sg})
    return out


def candidates_broad(parsed: dict) -> list[dict]:
    """Any sentence holding a number (unit or not) or a comparison, and every numeric table cell outside the header row.
    `values` are the numbers found; a comparison sentence with no number has an empty list."""
    out = []
    for u in parsed["units"]:
        if u["kind"] == "sentence":
            v = numbers_in(u["text"])
            if v or COMPARE.search(u["text"]):
                out.append({"id": u["id"], "unit": u["id"], "kind": "sentence", "values": v})
            continue
        t = next(t for t in parsed["tables"] if t["id"] == u["table"])
        if u["id"] == t["rows"][0] and not t.get("noheader"):
            continue
        for c in u["cells"]:
            if "values" in c:                  # latexparse: every number of a data cell, none of its source markers
                if c["values"]:
                    out.append({"id": c["id"], "unit": u["id"], "kind": "cell", "values": [dict(v) for v in c["values"]]})
                continue
            if c["numeric"]:
                sg = _sig(c["text"])
                if sg is not None:
                    out.append({"id": c["id"], "unit": u["id"], "kind": "cell", "values": [{"text": c["text"], "num": c["text"], "sig": sg}]})
    return out


def missed_tables(text: str, parsed: dict) -> dict:
    """What the parser does not turn into tables: table captions in the raw text with no parsed table, and sentence units that
    look like table rows (6 or more numbers, at least half of their tokens numeric)."""
    raw = paperparse.clean(text)
    caps = []
    for line in raw.split("\n"):
        c = paperparse._CAP.match(line)
        if c and c.group(1).upper().startswith("TAB") and len(line.strip()) < 400:
            caps.append(c.group(2))
    parsed_labels = {t["label"] for t in parsed["tables"]}
    rows = []
    for u in parsed["units"]:
        if u["kind"] == "sentence":
            toks = u["text"].split()
            nums = [x for x in toks if paperparse._NUMTOK.match(x)]
            if len(nums) >= 6 and len(nums) * 2 >= len(toks):
                rows.append(u["id"])
    return {"captions": caps, "captions_without_table": [c for c in caps if c not in parsed_labels], "table_like_sentences": rows}

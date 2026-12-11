"""Stage 0 of the staged reader (code only): a paper's text into numbered sentences, tables parsed to cells and a
list of figures. Nothing here calls a model.

Units are what the later stages cite: a sentence `S<n>` or a table row `T<k>r<j>` (cells `T<k>r<j>c<i>`).
The text after the reference list is dropped. Sections are the runs of units between headings.
"""
from __future__ import annotations

import re

_ABBR = r"(?:Fig|Figs|Eq|Eqs|Ref|Refs|Sec|Secs|Tab|et al|vs|cf|approx|ca|e\.g|i\.e|No|Nos|Ph|Phys|Rev|Lett|Mater|Chem|Appl|Comput|Mol|Sci|Nat|J|Proc|Natl|Acad|Vol|resp|Dr|St|Eng|Opt)"
_END = re.compile(r"(?<=[.!?])\s+(?=[A-Z(\[“\"])")
_HEAD = re.compile(r"^\s*(?:(?:[IVX]+|[A-Z]|\d+(?:\.\d+)*)\.?\s+[A-Z][A-Za-z ,:&\-/]{2,70})\s*$")
_CAP = re.compile(r"^\s*(TABLE|Table|FIG\.?|Fig\.?|FIGURE|Figure)\s*([IVX]+|[A-Z]?\d+[A-Za-z]?)\s*[.:|]?\s*(.*)$")
_CAPS = re.compile(r"^\s*(?:[IVX]+\.|[A-Z]\.|\d+\.?)?\s*[A-Z][A-Z ,:&\-/]{5,60}\s*$")
_REFS = re.compile(r"^\s*(?:REFERENCES|References|Bibliography|\[1\]\s)", re.M)
_NUMTOK = re.compile(r"^[-−–+]?\d[\d,]*\.?\d*(?:[eE][-−+]?\d+)?[*†‡a-z]?$")


def clean(t: str) -> str:
    t = t.replace("ﬁ", "fi").replace("ﬂ", "fl").replace("ﬀ", "ff").replace("ﬃ", "ffi")
    return t.replace("­", "").replace("\r", "")


def _tablelike(line: str) -> bool:
    s = line.strip()
    if not s or len(s) > 110:
        return False
    toks = s.split()
    if len(toks) < 2:
        return False
    if re.search(r"[a-z]{4,} [a-z]{3,} [a-z]{3,} [a-z]{2,}", s):   # running prose
        return False
    return any(_NUMTOK.match(t) for t in toks) or len(toks) <= 6


def _cells(line: str) -> list[str]:
    parts = [p for p in re.split(r"\s{2,}|\t", line.strip()) if p]
    return parts if len(parts) >= 2 else line.split()


def split_sentences(par: str) -> list[str]:
    par = re.sub(r"\s+", " ", par).strip()
    protected = re.sub(r"\b(" + _ABBR + r")\.\s+(?=[A-Z0-9(])", lambda m: m.group(1) + ".\u0001", par)
    protected = re.sub(r"\b([A-Z])\.\s+(?=[A-Z])", lambda m: m.group(1) + ".\u0001", protected)   # initials
    return [s.replace("\u0001", " ").strip() for s in _END.split(protected) if len(s.strip()) > 1]


def parse(text: str) -> dict:
    """{'units': [...], 'sections': [[unit ids]], 'tables': [...], 'figures': [...]}.
    Each unit: {'id', 'kind': 'sentence'|'row', 'text', 'section', and for rows 'table', 'cells': [{'id','text','numeric'}]}."""
    text = clean(text)
    m = None
    for m in _REFS.finditer(text):
        if m.start() > len(text) * 0.4:
            text = text[:m.start()]
            break
    lines = text.split("\n")
    units, tables, figures, sections = [], [], [], [[]]
    sid, par, parn = 0, [], 0

    def flush():
        nonlocal sid, par, parn
        if par:
            parn += 1
            for s in split_sentences(" ".join(par)):
                sid += 1
                u = {"id": f"S{sid}", "kind": "sentence", "text": s, "section": len(sections) - 1, "par": parn}
                units.append(u); sections[-1].append(u["id"])
        par = []

    i = 0
    while i < len(lines):
        line = lines[i]
        c = _CAP.match(line)
        if c and c.group(1).upper().startswith("TAB") and len(line.strip()) < 400:
            flush()
            k = len(tables) + 1
            cap, j = c.group(3).strip(), i + 1
            while j < len(lines) and lines[j].strip() and not _tablelike(lines[j]) and len(cap) < 400 and not _CAP.match(lines[j]):
                cap += " " + lines[j].strip(); j += 1
            rows = []
            while j < len(lines) and lines[j].strip() and _tablelike(lines[j]) and len(rows) < 120 and not _CAP.match(lines[j]):
                rows.append(_cells(lines[j])); j += 1
            if len(rows) >= 2:
                sections.append([])
                t = {"id": f"T{k}", "label": c.group(2), "caption": cap, "rows": []}
                for r, cells in enumerate(rows, 1):
                    uid = f"T{k}r{r}"
                    cs = [{"id": f"{uid}c{ci}", "text": x, "numeric": bool(_NUMTOK.match(x))} for ci, x in enumerate(cells, 1)]
                    u = {"id": uid, "kind": "row", "text": " | ".join(x["text"] for x in cs), "section": len(sections) - 1,
                         "table": f"T{k}", "cells": cs}
                    units.append(u); sections[-1].append(uid); t["rows"].append(uid)
                tables.append(t)
                sections.append([])
                i = j
                continue
            # a caption with no parseable body: its sentence is an ordinary sentence
            par.append(line.strip()); i += 1
            continue
        if c and c.group(1).upper().startswith("FIG") and len(line.strip()) < 600:
            flush()
            cap, j = c.group(3).strip(), i + 1
            while j < len(lines) and lines[j].strip() and len(cap) < 500 and not _HEAD.match(lines[j]):
                cap += " " + lines[j].strip(); j += 1
            figures.append({"id": f"F{len(figures) + 1}", "label": c.group(2), "caption": cap})
            sid += 1
            u = {"id": f"S{sid}", "kind": "sentence", "text": f"[{c.group(1)} {c.group(2)}] {cap}", "section": len(sections) - 1, "figure": True}
            units.append(u); sections[-1].append(u["id"])
            i = j
            continue
        if (_HEAD.match(line) and len(line.strip()) < 80 and not par) or _CAPS.match(line):
            flush(); sections.append([]); i += 1
            continue
        if not line.strip():
            flush()
        else:
            par.append(line.strip())
        i += 1
    flush()
    sections = [s for s in sections if s]
    for n, s in enumerate(sections):
        for uid in s:
            next(u for u in units if u["id"] == uid)["section"] = n
    return {"units": units, "sections": sections, "tables": tables, "figures": figures}


def chunks(parsed: dict, max_units: int = 120) -> list[list[dict]]:
    """Sections as lists of units, split when a section has more than max_units units (one call per chunk)."""
    by = {u["id"]: u for u in parsed["units"]}
    out = []
    for s in parsed["sections"]:
        for k in range(0, len(s), max_units):
            out.append([by[x] for x in s[k:k + max_units]])
    return out


def numbered(units: list[dict]) -> str:
    return "\n".join(f"[{u['id']}] {u['text']}" for u in units)

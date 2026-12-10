"""MAT-READ-1 text-grounding check (code only; no database, no model).

For a record: its *value as written* must appear among the numbers of the paper text, and the compound it
names (a formula in its conditions or doc comment) must appear in the text, both inside the part of the
text the record's source locator points to when the locator can be found, otherwise anywhere.

Value: the digits of the stored integer with trailing zeros dropped (`-57` -> `57`, `12640` -> `1264`) must
equal the significant digits of some number token of the text (sign, decimal point, thousands commas,
leading and trailing zeros and the `x10^n` part ignored), so `0.057`, `57 meV` and `5.7e-2` all ground `-57`.
Zero is grounded by any zero token. Compound: formula tokens of 2 or more elements (`Nd2Fe14B`) in the record's conditions (quoted strings) or doc
comment, compared with the text with spaces removed and subscripts turned to digits, case-insensitively.
A record that names no compound is grounded on its value alone and is counted as such.

Locator region: for each Table/Figure/Equation named by the source's locator, +-2500 chars around every
occurrence of the label; for each Section, from its heading line to the next heading of any level; the
union. No region found -> the whole text (`span == "whole"`).

Altered copy: the value moved by 3 in its last significant digit, up and down; caught when neither
grounds (checked against the same region).
"""
from __future__ import annotations

import re

import datacheck as D

_NUM = re.compile(r"(?<![\w.])[-−–+]?(?:\d[\d,]*\.?\d*|\.\d+)")
_HEAD = re.compile(r"(?m)^\s*(?:[A-Z]\.|(?:\d+(?:\.\d+)*\.?)|[IVX]+\.)\s+[A-Z][^\n]{2,80}$")
_LOCS = re.compile(r"\b((?i:tables?|figs?\.?|figures?|eqs?\.?|equations?|sec(?:tion|s)?\.?|appendix)|§)\s*"
                   r"([A-Z]?[0-9]+(?:\.[0-9]+)*[a-z]?|[IVXLC]+\b|[A-Z]\b)")


def sig(digits: str) -> str:
    d = digits.lstrip("0").rstrip("0")
    return d or "0"


def number_sigs(text: str) -> set[str]:
    out = set()
    for m in _NUM.findall(text):
        d = re.sub(r"\D", "", m)
        if d:
            out.add(sig(d))
    return out


def value_sig(v: int) -> str:
    return sig(str(abs(v)))


def altered(v: int) -> list[int]:
    z = len(str(abs(v))) - len(str(abs(v)).rstrip("0")) if v else 0
    return [v + 3 * 10 ** z, v - 3 * 10 ** z]


def _norm(t: str) -> str:
    return re.sub(r"\s+", "", t.translate(D._SUB)).lower().replace("ﬁ", "fi")


def region(text: str, locator: str) -> tuple[str, str]:
    """(region text, "locator" or "whole")."""
    parts = []
    for kind, num in _LOCS.findall(locator):
        k = kind.lower().rstrip(".")
        if k.startswith("sec") or k in ("§", "appendix"):
            for m in re.finditer(r"(?m)^\s*(?:appendix\s+)?" + re.escape(num) + r"\.?\s+\S", text, re.I):
                nxt = _HEAD.search(text, m.end())
                parts.append(text[m.start(): nxt.start() if nxt else m.start() + 8000])
        else:
            pat = {"t": r"tables?", "f": r"fig(?:ure|s)?\.?", "e": r"(?:eqs?\.?|equations?)"}[k[0]]
            for m in re.finditer(pat + r"\s*" + re.escape(num) + r"\b", text, re.I):
                parts.append(text[max(0, m.start() - 2500): m.end() + 2500])
    return ("\n".join(parts), "locator") if parts else (text, "whole")


def formulas_named(doc: str, feat: str) -> list[str]:
    """Formula strings a record names: quoted strings of its conditions, then its doc comment."""
    out = []
    for w in re.findall(r'"([^"]{1,40})"', feat) + [doc]:
        for tok in D._TOK.findall(w.translate(D._SUB)):
            c = D.parse_formula(tok)
            if tok not in D.ENGLISH and c and len(c) >= 2:
                out.append(tok)
    return list(dict.fromkeys(out))


def check_record(text: str, sources: list[dict], o: dict) -> dict:
    loc = next((s["locator"] for s in sources if s["id"] == o["source"]), "")
    reg, span = region(text, loc)
    sigs = number_sigs(reg)
    flat = _norm(reg)
    forms = formulas_named(o.get("doc", ""), o["feat"])
    comp_ok = (any(_norm(f) in flat for f in forms) if forms else None)
    val_ok = value_sig(o["v"]) in sigs
    return {"name": o["name"], "span": span, "value": val_ok, "compound_named": bool(forms), "compound": comp_ok,
            "grounded": val_ok and comp_ok is not False,
            "altered_caught": all(value_sig(a) not in sigs for a in altered(o["v"])) if val_ok else None}


def check_paper(text: str, sources: list[dict], obs: list[dict]) -> dict:
    rs = [check_record(text, sources, o) for o in obs]
    g = [r for r in rs if r["grounded"]]
    return {"records": len(rs), "grounded": len(g), "value_grounded": sum(r["value"] for r in rs),
            "no_compound_named": sum(not r["compound_named"] for r in rs),
            "grounded_in_locator": sum(r["span"] == "locator" for r in g),
            "altered_tested": len(g), "altered_caught": sum(bool(r["altered_caught"]) for r in g), "detail": rs}

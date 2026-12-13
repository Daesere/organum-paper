"""MAT-READ-3p: a paper's arXiv LaTeX source into the units paperparse.parse returns (code only, no model call).

Sentences come from the running text, tables from the tabular environments as rows x columns: `\\multicolumn` and `\\multirow`
text is spread to the cells it covers, the header rows are joined into one label per column, a row that only titles a group is
prefixed to the labels of the rows under it, and each data cell carries its name (`row`, `column`). `\\cite` and `\\ref` become
source markers ("[cite R12]", "[ref]") that the number finder cannot read as numbers: the reference number follows a letter.
"""
from __future__ import annotations

import re
import unicodedata
from pathlib import Path

from . import candidates, paperparse

# ------------------------------------------------------------------------------------------------ source
_COMMENT = re.compile(r"(?<!\\)((?:\\\\)*)%.*")


def strip_comments(tex: str) -> str:
    tex = re.sub(r"\\begin\{comment\}.*?\\end\{comment\}", "", tex, flags=re.S)
    out = []
    for line in tex.split("\n"):
        new = _COMMENT.sub(r"\1", line)
        if line.strip() and not new.strip():          # a whole-line comment is not a paragraph break
            continue
        out.append(new)
    return re.sub(r"\\iffalse\b.*?\\fi\b", "", "\n".join(out), flags=re.S)


def group(s: str, i: int, open_: str = "{", close: str = "}") -> tuple[str | None, int]:
    """The bracketed group that starts at s[i] (spaces skipped): (its inside, the index after it), or (None, i)."""
    j = i
    while j < len(s) and s[j] in " \t\n":
        j += 1
    if j >= len(s) or s[j] != open_:
        return None, i
    depth, k = 0, j
    while k < len(s):
        if s[k] == "\\":
            k += 2
            continue
        if s[k] == "{":
            depth += 1
        elif s[k] == "}":
            depth -= 1
        if s[k] == close and (depth == 0 if close == "}" else depth <= 0) and k > j:
            return s[j + 1:k], k + 1
        k += 1
    return None, i


_DEF = re.compile(r"\\(?:(?:re)?newcommand|providecommand)\*?\s*|\\def\s*(?=\\)")


def take_macros(tex: str) -> tuple[str, dict[str, tuple[int, str]]]:
    """(the text without the definitions, {name: (number of arguments, body)})."""
    macros, out, pos = {}, [], 0
    for m in _DEF.finditer(tex):
        if m.start() < pos:
            continue
        i = m.end()
        name, i2 = group(tex, i)
        if name is None:
            n = re.compile(r"\s*\\([A-Za-z]+)").match(tex, i)
            if not n:
                continue
            name, i2 = "\\" + n.group(1), n.end()
        name = name.strip().lstrip("\\")
        nargs = 0
        a, i3 = group(tex, i2, "[", "]")
        if a is not None and a.strip().isdigit():
            nargs, i2 = int(a), i3
            d, i3 = group(tex, i2, "[", "]")               # a default for the first argument
            if d is not None:
                i2 = i3
        else:
            p = re.compile(r"\s*((?:#\d)+)").match(tex, i2)      # \def\x#1#2{...}
            if p:
                nargs, i2 = len(p.group(1)) // 2, p.end()
        body, i4 = group(tex, i2)
        if body is None or not re.fullmatch(r"[A-Za-z]+", name):
            continue
        macros[name] = (nargs, body)
        out.append(tex[pos:m.start()])
        pos = i4
    out.append(tex[pos:])
    return "".join(out), macros


def expand_macros(tex: str, macros: dict, rounds: int = 5) -> str:
    if not macros:
        return tex
    pat = re.compile(r"\\(" + "|".join(sorted(map(re.escape, macros), key=len, reverse=True)) + r")(?![A-Za-z])")
    for _ in range(rounds):
        out, pos, hit = [], 0, False
        for m in pat.finditer(tex):
            if m.start() < pos:
                continue
            nargs, body = macros[m.group(1)]
            i, args = m.end(), []
            for _a in range(nargs):
                a, i = group(tex, i)
                args.append(a or "")
            for k, a in enumerate(args, 1):
                body = body.replace(f"#{k}", a)
            out += [tex[pos:m.start()], body]
            pos, hit = i, True
        out.append(tex[pos:])
        tex = "".join(out)
        if not hit:
            break
    return tex


def source_files(folder: Path) -> tuple[Path | None, list[Path]]:
    """The main .tex (the one with a \\documentclass and a \\begin{document}; the longest of them) and every file of the source."""
    files = sorted(p for p in Path(folder).rglob("*") if p.is_file())
    mains = []
    for p in files:
        if p.suffix.lower() == ".tex":
            t = strip_comments(p.read_text(errors="replace"))
            if r"\documentclass" in t and r"\begin{document}" in t:
                mains.append((len(t), p))
    return (max(mains)[1] if mains else None), files


def inline_inputs(tex: str, folder: Path, depth: int = 0) -> str:
    def sub(m):
        name = m.group(1).strip()
        for p in (folder / name, folder / (name + ".tex")):
            if p.is_file() and p.resolve().is_relative_to(folder.resolve()) and depth < 4:
                return inline_inputs(strip_comments(p.read_text(errors="replace")), folder, depth + 1)
        return ""
    return re.sub(r"\\(?:input|include)\s*\{([^}]*)\}", sub, tex)


def reference_numbers(body: str, bbl: str) -> dict[str, int]:
    """Citation key -> its number: the order of the \\bibitem entries of the .bbl, else the order of first citation."""
    out: dict[str, int] = {}
    for m in re.finditer(r"\\bibitem\s*", bbl):
        _, i = group(bbl, m.end(), "[", "]")
        key, _ = group(bbl, i)
        if key is not None:
            out.setdefault(key.strip(), len(out) + 1)
    for m in _CITE.finditer(body):
        for k in m.group(1).split(","):
            out.setdefault(k.strip(), len(out) + 1)
    return out


# ------------------------------------------------------------------------------------------------ inline text
_CITE = re.compile(r"\\(?:cite[a-zA-Z]*|onlinecite)\*?\s*(?:\[[^\]]*\]\s*)*\{([^}]*)\}")
_REF = re.compile(r"\\(?:ref|eqref|pageref|autoref|cref|Cref)\*?\s*\{[^}]*\}")
SYMBOLS = {
    "alpha": "α", "beta": "β", "gamma": "γ", "delta": "δ", "epsilon": "ε", "varepsilon": "ε", "zeta": "ζ", "eta": "η", "theta": "θ",
    "kappa": "κ", "lambda": "λ", "mu": "μ", "nu": "ν", "xi": "ξ", "pi": "π", "rho": "ρ", "sigma": "σ", "tau": "τ", "phi": "φ",
    "varphi": "φ", "chi": "χ", "psi": "ψ", "omega": "ω", "Gamma": "Γ", "Delta": "Δ", "Theta": "Θ", "Lambda": "Λ", "Sigma": "Σ",
    "Phi": "Φ", "Psi": "Ψ", "Omega": "Ω", "Pi": "Π", "pm": "±", "mp": "∓", "times": "×", "cdot": "·", "leq": "≤", "le": "≤",
    "geq": "≥", "ge": "≥", "ll": "≪", "gg": "≫", "neq": "≠", "approx": "≈", "simeq": "≃", "sim": "~", "equiv": "≡",
    "propto": "∝", "to": "→", "rightarrow": "→", "longrightarrow": "→", "leftarrow": "←", "infty": "∞", "nabla": "∇",
    "partial": "∂", "int": "∫", "sum": "Σ", "prod": "Π", "uparrow": "↑", "downarrow": "↓", "AA": "Å", "angstrom": "Å",
    "degree": "°", "circ": "°", "langle": "⟨", "rangle": "⟩", "prime": "′", "hbar": "ħ", "ell": "l", "ldots": "...",
    "dots": "...", "cdots": "...", "textpm": "±", "textmu": "μ", "textdegree": "°", "lesssim": "≲", "gtrsim": "≳",
    "S": "§", "ss": "ß", "o": "ø", "O": "Ø", "l": "ł", "L": "Ł", "ae": "æ", "quad": " ", "qquad": " ",
}
ACCENTS = {"'": "\u0301", "`": "\u0300", '"': "\u0308", "^": "\u0302", "~": "\u0303", "=": "\u0304", ".": "\u0307",
           "v": "\u030c", "c": "\u0327", "H": "\u030b", "u": "\u0306"}
# commands dropped with their arguments: how many brace arguments each takes
DROP = {"label": 1, "index": 1, "includegraphics": 1, "vspace": 1, "hspace": 1, "vskip": 0, "color": 1, "definecolor": 3,
        "setlength": 2, "addtolength": 2, "setcounter": 2, "addtocounter": 2, "pagestyle": 1, "thispagestyle": 1, "vphantom": 1,
        "phantom": 1, "hphantom": 1, "footnotemark": 0, "cline": 1, "cmidrule": 1, "rule": 2, "arraystretch": 0}
SKIP_FIRST = {"textcolor": 1, "colorbox": 1, "raisebox": 1, "scalebox": 1, "resizebox": 2, "href": 1, "parbox": 1}
_SUP = str.maketrans("0123456789+-−", "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁻")


def _script(s: str, i: int) -> tuple[str, int]:
    """The argument of a ^ or _ at s[i]: a group, a command, or one character."""
    a, j = group(s, i)
    if a is not None:
        return a, j
    m = re.compile(r"\s*(\\[A-Za-z]+|.)", re.S).match(s, i)
    return (m.group(1), m.end()) if m else ("", i)


def _plain_super(arg: str) -> str:
    return re.sub(r"\\(?:text|mathrm|mathit|rm|it)\b|[{}\s$]", "", arg)


def detex(s: str, refs: dict | None = None, notes: bool = False) -> str:
    """LaTeX to plain text. `notes`: a superscript letter is a table footnote mark, written "[note a]"."""
    refs = refs or {}

    def cite(m):
        return " [cite " + ",".join(f"R{refs.get(k.strip(), 0)}" for k in m.group(1).split(",")) + "]"
    s = _CITE.sub(cite, s)
    s = _REF.sub("[ref]", s)
    s = re.sub(r"\\url\s*\{[^}]*\}", "[url]", s)
    s = s.replace("\\\\", " \n ").replace(r"\$", "\x01").replace("$$", " ").replace("$", "")
    s = re.sub(r"(?<!\\)&", " ", s)                                          # an alignment mark of a display equation
    for c, r in ((r"\%", "%"), (r"\&", "&"), (r"\#", "#"), (r"\_", "\x02"), (r"\{", "\x03"), (r"\}", "\x04"), (r"\,", " "),
                 (r"\;", " "), (r"\:", " "), (r"\!", ""), (r"\ ", " "), (r"\-", ""), (r"\/", "")):
        s = s.replace(c, r)
    s = s.replace("~\x00", "\x00")
    s = re.sub(r"(?<!\\)~", " ", s)
    s = re.sub(r"\\([\'`\"^~=.])\s*(?:\{\\?([A-Za-z])\}|\\?([A-Za-z]))",
               lambda m: unicodedata.normalize("NFC", (m.group(2) or m.group(3)) + ACCENTS[m.group(1)]), s)
    s = re.sub(r"\\([vcHu])\s*\{([A-Za-z])\}", lambda m: unicodedata.normalize("NFC", m.group(2) + ACCENTS[m.group(1)]), s)
    s = re.sub(r"\\overline\s*\{\s*(\d)\s*\}", r"-\1", s)
    out, i, n = [], 0, len(s)
    while i < n:
        c = s[i]
        if c == "\\":
            m = re.compile(r"\\([A-Za-z]+)\*?").match(s, i)
            if not m:
                i += 2
                continue
            name, i = m.group(1), m.end()
            if name in DROP:
                _, i = group(s, i, "[", "]")
                for _k in range(DROP[name]):
                    _, i = group(s, i)
                if name == "rule":
                    _, i = group(s, i)
            elif name in SKIP_FIRST:
                _, i = group(s, i, "[", "]")
                for _k in range(SKIP_FIRST[name]):
                    _, i = group(s, i)
            elif name in ("frac", "dfrac", "tfrac"):
                a, i = _script(s, i)
                b, i = _script(s, i)
                a, b = detex(a, refs).strip(), detex(b, refs).strip()
                out.append(" " + (a if len(a) <= 2 else f"({a})") + "/" + (b if len(b) <= 2 else f"({b})"))
            elif name == "sqrt":
                _, i = group(s, i, "[", "]")
                a, i = _script(s, i)
                out.append(f"√({detex(a, refs).strip()})")
            elif name in ("item",):
                o, i = group(s, i, "[", "]")
                out.append(" " + detex(o, refs) + " " if o else " ")
            elif name in ("footnote", "footnotetext", "tnote"):
                _, i = group(s, i, "[", "]")
                a, i = _script(s, i)
                a = detex(a, refs).strip()
                out.append(f" [note {a}]" if name == "tnote" or len(a) <= 2 else f" (footnote: {a})")
            elif name in SYMBOLS:
                out.append(SYMBOLS[name])
                if re.compile(r"\{\}").match(s, i):
                    i += 2
                elif i < n and s[i] == " " and name not in ("pm", "mp", "times", "cdot", "leq", "le", "geq", "ge", "approx", "sim",
                                                            "to", "rightarrow", "ll", "gg", "equiv", "simeq", "neq", "propto"):
                    i += 1
            # any other command is dropped and its arguments stay
        elif c == "^":
            a, i = _script(s, i + 1)
            p = _plain_super(a)
            prev = "".join(out).rstrip()
            if (p == r"\circ" or (p == "o" and not notes)) and prev[-1:].isdigit():
                out.append("°")
            elif notes and re.fullmatch(r"[a-z](?:,[a-z])*|\*+|†|‡|\\dagger", p):
                out.append(f" [note {p.replace(chr(92) + 'dagger', '†')}]")
            elif re.fullmatch(r"[+\-−]?\d+", p) and prev and (prev[-1].isalnum() or prev[-1] in ")]Å"):
                out.append(p.translate(_SUP))              # an exponent ("cm⁻¹", "10¹²"): not a number of its own
            else:
                t = detex(a, refs).strip()
                out.append(("" if t in ("°", "′", "*") else "^") + t)
        elif c == "_":
            a, i = _script(s, i + 1)
            out.append(detex(a, refs).strip())
        elif c in "{}":
            i += 1
        else:
            out.append(c)
            i += 1
    t = "".join(out).replace("\x01", "$").replace("\x02", "_").replace("\x03", "{").replace("\x04", "}")
    t = t.replace("---", "—").replace("--", "–").replace("``", "“").replace("''", "”")
    t = re.sub(r"(^|[=≈~(\[≤≥<>±,:]\s*)[-−]\s+(?=\d)", r"\1-", t)          # "= - 4" is a signed value, not a subtraction
    t = re.sub(r"[ \t\n]+", " ", t)
    return re.sub(r" (?=[,.;:)])", "", t).strip()


# ------------------------------------------------------------------------------------------------ tables
_RULE = re.compile(r"\\(?:hline|toprule|midrule|bottomrule|colrule|botrule|tableline)\b|\\hhline\s*\{[^}]*\}|"
                   r"\\(?:cline|cmidrule)\s*(?:\([^)]*\))?\s*\{[^}]*\}")


def split_top(s: str, sep: str) -> list[str]:
    """`s` cut at `sep` ("&" or "\\\\") outside braces and inner environments."""
    parts, depth, env, last, i = [], 0, 0, 0, 0
    while i < len(s):
        if s.startswith("\\begin{", i):
            env += 1
        elif s.startswith("\\end{", i):
            env -= 1
        if s.startswith(sep, i) and depth == 0 and env == 0:
            parts.append(s[last:i])
            i += len(sep)
            last = i
            if sep == "\\\\":                                # "\\*" and "\\[0.2 cm]"
                m = re.compile(r"\*?\s*(?:\[[^\]\n]{0,20}\])?").match(s, i)
                i = last = m.end()
            continue
        if s[i] == "\\":
            i += 2
            continue
        depth += (s[i] == "{") - (s[i] == "}")
        i += 1
    parts.append(s[last:])
    return parts


def grid_of(tabular: str, refs: dict) -> list[list[dict]]:
    """Rows of {'text', 'origin'}: `origin` tells the cells that one \\multicolumn or \\multirow filled."""
    body = _RULE.sub(" ", tabular)
    grid: list[list[dict]] = []
    down: dict[int, tuple[int, dict]] = {}          # column -> (rows still to cover, the cell)
    for r, row in enumerate(split_top(body, "\\\\")):
        if not row.strip():
            continue
        cells, col = [], 0
        for raw in split_top(row, "&"):
            span, rows, raw = 1, 1, raw.strip()
            m = re.match(r"\s*\\multicolumn\s*", raw)
            if m:
                a, i = group(raw, m.end())
                _, i = group(raw, i)
                b, i = group(raw, i)
                if a and b is not None:
                    span, raw = int(a), b + raw[i:]
            m = re.search(r"\\multirow\s*", raw)
            if m:
                a, i = group(raw, m.end())
                _, i = group(raw, i, "[", "]")
                _, i2 = group(raw, i)                    # width
                if i2 == i:
                    w = re.compile(r"\s*\*").match(raw, i)
                    i2 = w.end() if w else i
                b, i = group(raw, i2)
                if a and b is not None:
                    rows, raw = int(float(a)), raw[:m.start()] + b + raw[i:]
            origin = (r, col)
            cell = {"text": detex(raw, refs, notes=True), "origin": origin, "span": span}
            if not cell["text"] and col in down:
                cell = down[col][1]
            for k in range(span):
                cells.append(cell)
                if rows > 1:
                    down[col + k] = (rows, cell)
            col += span
        for c, (left, cell) in list(down.items()):
            if left <= 1:
                del down[c]
            else:
                down[c] = (left - 1, cell)
        grid.append(cells)
    if not grid:
        return []
    width = max(len(r) for r in grid)
    for r, row in enumerate(grid):
        row += [{"text": "", "origin": (r, k), "span": 1} for k in range(len(row), width)]
    keep = [k for k in range(width) if any(row[k]["text"] and (row[k]["origin"][1] == k or row[k]["span"] < width) for row in grid)
            and any(row[k]["text"] and row[k]["origin"][1] == k for row in grid)]
    return [[row[k] for k in keep] for row in grid if any(row[k]["text"] for k in keep)]


_NUMONLY = re.compile(r"^[-−–+]?(?:\d[\d,]*\.?\d*|\.\d+)$")


def cell_values(text: str, label_column: bool) -> list[dict]:
    """The numbers of a cell; a row label counts only when it is a number and nothing else."""
    bare = re.sub(r"\[(?:cite|note|ref)[^\]]*\]", " ", text).strip()
    if label_column and not _NUMONLY.match(bare):
        return []
    return candidates.numbers_in(re.sub(r"(?<=\d)\s*[–—]\s*(?=\d)", " – ", bare))


def _is_group(row: list[dict]) -> bool:
    """A row whose only text is one cell spanning several columns: a title for the rows under it."""
    filled = {c["origin"]: c for c in row if c["text"]}
    return len(filled) == 1 and next(iter(filled.values()))["span"] > 1 and len(row) > 1


def table_of(grid: list[list[dict]]) -> tuple[list[str], list[dict], bool]:
    """(column headers, data rows as {'group', 'cells'}, whether a header was found). Header rows are the leading rows with no
    number outside the first column; a row of numbers at the top means there is no header."""
    n = 0
    while n < len(grid) - 1:
        row = grid[n]
        if any(cell_values(c["text"], False) for c in row[1:]) or (n and _is_group(row) and row[0]["origin"][1] == 0 and row[0]["span"] >= len(row)):
            break
        n += 1
    head = []
    for k in range(len(grid[0])):
        labels = []
        for row in grid[:n]:
            if row[k]["text"] and row[k]["text"] not in labels:
                labels.append(row[k]["text"])
        head.append(" ".join(labels))
    data, grp = [], ""
    for row in grid[n:]:
        if _is_group(row):
            grp = next(c["text"] for c in row if c["text"])
            continue
        data.append({"group": grp, "cells": [c["text"] for c in row]})
    return head, data, n > 0


_OPEN_ABBR = re.compile(r"\b" + paperparse._ABBR + r"\.$")


def sentences(text: str) -> list[str]:
    """paperparse's splitter, joining back a cut before a marker ("Ref. [cite R1]", "Fig. [ref]")."""
    out: list[str] = []
    for s in paperparse.split_sentences(text):
        if out and s.startswith("[") and _OPEN_ABBR.search(out[-1]):
            out[-1] += " " + s
        else:
            out.append(s)
    return out


# ------------------------------------------------------------------------------------------------ document
_FLOAT = re.compile(r"\\begin\{(table\*?|figure\*?|longtable|sidewaystable\*?)\}(.*?)\\end\{\1\}", re.S)
_TABULAR = re.compile(r"\\begin\{(tabular\*?|tabularx|longtable)\}")
_MATHENV = r"(?:equation|eqnarray|align|gather|multline|displaymath|split|aligned|cases)\*?"
_SECTION = re.compile(r"\\(section|subsection|subsubsection|paragraph)\*?\s*(?=[\[{])|\\(appendix)\b")


def _tabulars(body: str) -> list[tuple[int, int, str]]:
    """(start, end, rows) of every outermost tabular of `body`."""
    out, pos = [], 0
    for m in _TABULAR.finditer(body):
        if m.start() < pos:
            continue
        name, depth, i = m.group(1), 1, m.end()
        for e in re.compile(r"\\(begin|end)\{" + re.escape(name) + r"\}").finditer(body, m.end()):
            depth += 1 if e.group(1) == "begin" else -1
            if depth == 0:
                i = m.end()
                if name in ("tabular*", "tabularx"):
                    _, i = group(body, i)                       # the width
                _, i = group(body, i, "[", "]")
                _, i = group(body, i)                           # the column spec
                out.append((m.start(), e.end(), body[i:e.start()]))
                pos = e.end()
                break
    return out


def _caption(body: str) -> tuple[str, str]:
    """(the caption's LaTeX, the body without the caption)."""
    m = re.search(r"\\caption\*?\s*", body)
    if not m:
        return "", body
    _, i = group(body, m.end(), "[", "]")
    cap, j = group(body, i)
    return (cap or ""), body[:m.start()] + body[j:]


def _roman(n: int) -> str:
    out = ""
    for v, s in ((10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")):
        while n >= v:
            out, n = out + s, n - v
    return out


def parse(tex: str, bbl: str = "") -> dict:
    """The parsed paper of LaTeX source (comments stripped, inputs inlined): paperparse's keys plus 'methods' and 'log'."""
    tex = strip_comments(tex)
    tex, macros = take_macros(tex)
    tex = expand_macros(tex, macros)
    a = tex.find(r"\begin{document}")
    pre, body = (tex[:a], tex[a + len(r"\begin{document}"):]) if a >= 0 else ("", tex)
    body = body.split(r"\end{document}")[0]
    body = re.split(r"\\bibliography\s*\{|\\begin\{thebibliography\}", body)[0]
    refs = reference_numbers(body, bbl)
    units, tables, figures, sections = [], [], [], [[]]
    log = {"tables": 0, "figures": 0, "listings": 0, "macros": len(macros), "references": len(refs), "columns": {}}
    state = {"sid": 0, "par": 0}

    def sentence(text, **extra):
        state["sid"] += 1
        u = {"id": f"S{state['sid']}", "kind": "sentence", "text": text, "section": len(sections) - 1, **extra}
        units.append(u)
        sections[-1].append(u["id"])

    def paragraph(latex):
        text = detex(latex, refs)
        if text:
            state["par"] += 1
            for s in sentences(text):
                sentence(s, par=state["par"])

    floats: list[tuple[str, str]] = []

    def hold(m):
        floats.append((m.group(1), m.group(2)))
        return f" \x00{len(floats) - 1}\x00 "
    body = _FLOAT.sub(hold, body)
    for start, end, _rows in reversed(_tabulars(body)):             # a tabular outside a table environment
        floats.append(("table", body[start:end]))
        body = body[:start] + f" \x00{len(floats) - 1}\x00 " + body[end:]

    def add_table(caption, rows_latex, notes):
        grid = grid_of(rows_latex, refs)
        if not grid:
            return False
        if len(grid[0]) < 2:                                        # a list set in one column: ordinary text
            log["listings"] += 1
            for row in grid:
                paragraph_text = row[0]["text"]
                if paragraph_text:
                    state["par"] += 1
                    sentence(paragraph_text, par=state["par"])
            return False
        head, data, has_head = table_of(grid)
        if not data:
            return False
        k = len(tables) + 1
        sections.append([])
        t = {"id": f"T{k}", "label": _roman(k), "caption": caption, "rows": [], "latex": True, "noheader": not has_head}
        rows = ([{"group": "", "cells": head, "head": True}] if has_head else []) + data
        for r, row in enumerate(rows, 1):
            uid = f"T{k}r{r}"
            cells = list(row["cells"])
            rowlabel = "" if cell_values(cells[0], True) else cells[0]
            if row["group"]:
                rowlabel = f"{row['group']}: {rowlabel}" if rowlabel else row["group"]
                if not cell_values(cells[0], True):
                    cells[0] = rowlabel
            cs = []
            for ci, x in enumerate(cells, 1):
                c = {"id": f"{uid}c{ci}", "text": x, "numeric": False}
                if not row.get("head"):
                    c["values"] = cell_values(x, ci == 1)
                    c["numeric"] = bool(c["values"])
                    c["row"], c["column"] = rowlabel or "(no label)", (head[ci - 1] or "(no header)")
                cs.append(c)
            units.append({"id": uid, "kind": "row", "text": " | ".join(x["text"] for x in cs), "section": len(sections) - 1,
                          "table": t["id"], "cells": cs})
            sections[-1].append(uid)
            t["rows"].append(uid)
        tables.append(t)
        log["columns"][t["id"]] = head
        sections.append([])
        return True

    def emit_float(i):
        kind, inner = floats[i]
        cap, rest = _caption(inner)
        if kind.startswith("figure"):
            label = str(len(figures) + 1)
            text = detex(cap, refs)
            figures.append({"id": f"F{label}", "label": label, "caption": text})
            sentence(f"[FIG. {label}] {text}", figure=True)
            return
        spans = _tabulars(rest if kind != "longtable" else r"\begin{longtable}" + rest + r"\end{longtable}")
        source = rest if kind != "longtable" else r"\begin{longtable}" + rest + r"\end{longtable}"
        if not spans:
            paragraph(cap)
            return
        notes = source
        for start, end, _r in reversed(spans):
            notes = notes[:start] + " " + notes[end:]
        caption = detex(cap, refs)
        made = [add_table(caption, rows, notes) for _s, _e, rows in spans]
        notes = re.sub(r"\\(?:begin|end)\s*\{[^}]*\}(?:\[[^\]]*\])?|\\(?:centering|scriptsize|footnotesize|small|tiny|normalsize)\b|\[htbp!?\]", " ", notes)
        if not any(made) and caption:
            paragraph(cap)
        paragraph(notes)

    def text_block(latex, pending):
        """Paragraphs of `latex`; a float inside a paragraph follows it."""
        for par in re.split(r"\n\s*\n|\\par\b", latex):
            held = [int(x) for x in re.findall("\x00(\\d+)\x00", par)]
            paragraph(re.sub("\x00\\d+\x00", " ", par))
            for i in held:
                emit_float(i)

    title = ""
    m = re.search(r"\\title\s*(?=[\[{])", pre + body)
    if m:
        _, i = group(pre + body, m.end(), "[", "]")
        title = detex(group(pre + body, i)[0] or "", refs)
    if title:
        state["par"] += 1
        sentence(f"Title: {title}", par=state["par"])
    ab = re.search(r"\\begin\{abstract\}(.*?)\\end\{abstract\}", body, re.S)
    if ab:
        sections.append([])
        text_block(ab.group(1), [])
        body = body[ab.end():]
    else:
        ab2 = re.search(r"\\abstract\s*(?=\{)", body)
        if ab2:
            inner, j = group(body, ab2.end())
            sections.append([])
            text_block(inner or "", [])
            body = body[j:]
    body = re.sub(r"\\(?:title|author|affiliation|email|altaffiliation|date|pacs|keywords|thanks|address)\*?\s*(?:\[[^\]]*\])?(\{(?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*\})", " ", body)
    body = re.sub(r"\\maketitle\b", " ", body)
    body = re.sub(r"\\(?:begin|end)\{" + _MATHENV + r"\}|\\\[|\\\]", " ", body)
    body = re.sub(r"\\(begin|end)\{[^}]*\}(?:\[[^\]]*\])?", " \n\n ", body) if False else \
        re.sub(r"\\(?:begin|end)\{(?:itemize|enumerate|description|acknowledgments?|center|widetext|quote|flushleft|flushright|appendix|appendices|subequations|small|framed)\}(?:\[[^\]]*\])?", "\n\n", body)
    pieces, pos, heads = [], 0, []
    for m in _SECTION.finditer(body):
        if m.start() < pos:
            continue
        pieces.append(body[pos:m.start()])
        if m.group(2):
            heads.append("Appendix")
            pos = m.end()
        else:
            _, i = group(body, m.end(), "[", "]")
            h, pos = group(body, i)
            heads.append(detex(h or "", refs))
            pos = max(pos, m.end())
    pieces.append(body[pos:])
    methods = ""
    for k, piece in enumerate(pieces):
        if k:
            sections.append([])
        first = len(units)
        text_block(piece, [])
        if k and not methods and _METHODS.search(heads[k - 1]):
            methods = " ".join(u["text"] for u in units[first:] if u["kind"] == "sentence")[:1500]
    sections = [s for s in sections if s]
    by = {u["id"]: u for u in units}
    for n, s in enumerate(sections):
        for uid in s:
            by[uid]["section"] = n
    log.update(tables=len(tables), figures=len(figures), sections=heads)
    return {"units": units, "sections": sections, "tables": tables, "figures": figures, "methods": methods, "log": log}


_METHODS = re.compile(r"method|computational|calculation|experimental|simulation|theory|details", re.I)


def load(folder: Path) -> dict | None:
    """The parsed paper of an unpacked arXiv source folder, or None when it holds no LaTeX document (the PDF path is used)."""
    main, files = source_files(folder)
    if main is None:
        return None
    tex = inline_inputs(strip_comments(main.read_text(errors="replace")), main.parent)
    bbls = [p for p in files if p.suffix.lower() == ".bbl"]
    own = [p for p in bbls if p.stem == main.stem] or bbls
    parsed = parse(tex, "\n".join(p.read_text(errors="replace") for p in own[:1]))
    parsed["log"]["main"] = str(main.relative_to(folder))
    parsed["log"]["files"] = [str(p.relative_to(folder)) for p in files]
    return parsed

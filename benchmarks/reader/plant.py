"""Planted errors for measuring the headline judge, made by a seeded script: no model writes
them and no judge writes them. Files compiled in a dev run are drawn by seed, and one error of a
given kind is edited into each (theorem kinds only into files whose theorem passed the headline
judge, so judge the run first); controls are the same kind of files left unchanged.

  python3 plant.py --run DEV_RUN --out ../plants --n 40 --controls 20 [--seed N] [--wrong-source 2] [--real]

--wrong-source adds plants that replace a record's number with another number of the same quantity
type (same unit, mean or spread) found elsewhere in the paper's text. --real adds the confirmed
reader errors of this run from ../plants/real/: the file as the reader wrote it.

The seed is the run's (claim_seed in its manifest) unless --seed is given; it is written to
<out>/plants.json and to the run's manifest. Plants and controls come from dev papers only,
never test papers. Each planted file must still compile (checked in a copy of the run's
library, the theorem's proof included; an edit that does not is discarded): the edits of a kind are
tried in seeded order, over the files in seeded order, until one compiles. No two plants are the same edit of the same file. A plant for which no edit is
left is skipped and counted. Writes <out>/plants.json and one .lean per item.

Each plant records where the error is (`location`: record names, "theorem" or "outside") and
the words that identify it (`terms`): judge.py scores a catch against them.
"""
import argparse
import json
import os
import random
import re
import shutil
import subprocess
import sys
from pathlib import Path

import judge
from read import run, sha

HERE = Path(__file__).resolve().parent
KINDS = ["value", "unit", "subject", "condition", "source", "claim stronger", "claim weaker", "outside record"]
THEOREM_KINDS = ("claim stronger", "claim weaker")     # only in files whose theorem passed the headline judge
RECORD = re.compile(r"R[0-9a-f]{16}")
STRING = re.compile(r'"(?:[^"\\]|\\.)*"', re.S)
NUMBER = re.compile(r"(?<![\w.])\d+(?:\.\d+)?(?![\w.])")
TRIES = 25                                   # builds per plant and file
UNITS = {"percent": "per mille", "none (ratio)": "percent", "none (probability)": "percent",
         "tons per year": "thousand tons per year"}


def compiles(lib, key, lean):
    """Build the planted file in place of the original, in the copy; put the original back."""
    path = lib / "Organum" / f"{key}.lean"
    original = path.read_text() if path.exists() else None
    try:
        path.write_text(lean)
        rc, out = run(["lake", "build", f"Organum.{key}"], lib)
        return rc == 0, out
    finally:
        if original is None:
            path.unlink(missing_ok=True)
        else:
            path.write_text(original)


# ---------------------------------------------------------------- reading a file

def mask(text):
    """The text with comments and the inside of strings blanked: same length, same offsets."""
    def blank(m):
        s = m.group(0)
        if s[0] == '"':
            return '"' + re.sub(r"[^\n]", "_", s[1:-1]) + '"'
        return re.sub(r"[^\n]", " ", s)
    return re.sub(r'"(?:[^"\\]|\\.)*"|/-.*?-/|--[^\n]*', blank, text, flags=re.S)


class File:
    """The declarations of one file, by offset. Records are the R<16 hex> definitions."""

    def __init__(self, lean, library=(), target=None):
        """target: in a full read's file, the one theorem that theorem edits act on."""
        self.text, self.mask, self.library, self.target = lean, mask(lean), library, target
        heads = list(re.finditer(r"(?m)^(?:private )?(def|abbrev|theorem|structure|inductive) ([\w.']+)|^end Organum",
                                 self.mask))
        self.decls = {}
        for h, nxt in zip(heads, heads[1:]):
            end = nxt.start()
            doc = lean.rfind("/--", h.end(), end)        # the next declaration's docstring is not ours
            if doc >= 0:
                end = doc
            self.decls[h.group(2)] = (h.group(1), h.start(), end)
        self.records = [n for n in self.decls if RECORD.fullmatch(n)]

    def span(self, name):
        _, a, b = self.decls[name]
        return a, b

    def uses(self, name):
        """The declarations of this file a declaration names."""
        a, b = self.span(name)
        words = set(re.findall(r"[A-Za-z_][\w']*", self.mask[a:b]))
        return {n for n in self.decls if n != name and n.rsplit(".", 1)[-1] in words}

    def closure(self, name):
        out, todo = set(), [name]
        while todo:
            n = todo.pop()
            if n not in out:
                out.add(n)
                todo += self.uses(n)
        return out

    def record_side(self):
        """{declaration: the records that use it}, the intake left out."""
        out = {}
        for r in self.records:
            for n in sorted(self.closure(r)):
                if not n.endswith("_intake") and self.decls[n][0] in ("def", "abbrev"):
                    out.setdefault(n, []).append(r)
        return out

    def is_claim(self, name):
        return name == self.target if self.target else name.endswith("_claim")

    def claim_side(self):
        """(declaration, start, end) of the theorem's statement and of the Prop words it uses."""
        out = []
        for name, (what, a, b) in self.decls.items():
            if what == "theorem" and self.is_claim(name):
                eq = self.mask.find(":=", a, b)
                out.append((name, self.mask.index(":", a, b) + 1, eq if eq >= 0 else b))
                for n in sorted(self.closure(name) - {name} - set(self.records)):
                    what, x, y = self.decls[n]
                    if what in ("def", "abbrev") and re.search(r":\s*Prop\s*:=", self.mask[x:y]):
                        out.append((n, self.mask.index(":=", x, y) + 2, y))
        return out


def reversed_words(f):
    """Words the claim uses as a hypothesis or negated: tightening one there weakens the claim."""
    out = set()
    spans = [f.mask[a:b] for _, a, b in f.claim_side()]
    for name, _, _ in f.claim_side():
        short = re.escape(name.rsplit(".", 1)[-1])
        if any(re.search(rf"¬[\s(]*(?:[\w']+\.)*{short}(?![\w'])", t) or
               re.search(rf"(?<![\w']){short}(?![\w'])[^∧∨→]*→", t) for t in spans):
            out.add(name)
    return out


def splice(text, edits):
    """edits: [(start, end, new)], not overlapping."""
    for a, b, new in sorted(edits, reverse=True):
        text = text[:a] + new + text[b:]
    return text


def top_split(m, a, b, sep):
    """Spans of m[a:b] between top-level `sep`s (outside every bracket)."""
    depth, start, out, i = 0, a, [], a
    while i < b:
        c = m[i]
        if c in "([{⟨":
            depth += 1
        elif c in ")]}⟩":
            depth -= 1
        elif depth == 0 and m.startswith(sep, i):
            out.append((start, i))
            start = i + len(sep)
        i += 1
    return out + [(start, b)]


def brackets(m, a, b, open_, close):
    """Spans, brackets included, of every balanced open_…close pair in m[a:b]."""
    stack, out = [], []
    for i in range(a, b):
        if m[i] == open_:
            stack.append(i)
        elif m[i] == close and stack:
            out.append((stack.pop(), i + 1))
    return sorted(out)


def terms_of(*snippets):
    """The words that identify a change: the quoted strings and numbers of the old and new text."""
    out = []
    for s in snippets:
        out += [x[1:-1] for x in STRING.findall(s) if 2 < len(x) <= 80]
        out += NUMBER.findall(STRING.sub(" ", s))
    return list(dict.fromkeys(out))


def cand(f, edits, location, terms, description, old=None):
    """old: for a condition plant, the text of the condition that is changed or dropped."""
    c = {"lean": splice(f.text, edits), "location": location, "terms": terms, "description": description}
    if old is not None:
        c["old"] = old
    return c


def content_words(snippet):
    """Lower-case words of 4 letters or more, camelCase split, a plural s dropped."""
    spaced = re.sub(r"([a-z])([A-Z])", r"\1 \2", snippet)
    return {w[:-1] if w.endswith("s") else w for w in re.findall(r"[a-z]{4,}", spaced.lower())}


def stated_in(old, paper):
    """The condition that a condition plant changes is one the paper states: every content word of it is in the
    paper's text (and it has at least one)."""
    want = content_words(old)
    have = content_words(paper)
    return bool(want) and want <= have


# ---------------------------------------------------------------- the eight kinds
#
# Every edit acts on the Lean structure: the fields, literals and constructors of what the records
# hold, and the theorem's statement. Nothing names a paper's or a file's own words. A kind's
# fallback edits (tier 1: a docstring, a unit scale, an added conjunct or disjunct) apply to any
# file that has what the kind is about; they are used only when no plainer edit is left.

FIELD = re.compile(r"(?<![\w.])(\w+)\s*:=\s*")
NUM = re.compile(r"(?<![\w.])\d+(?:\.\d+)?(?![\w]|\.\d)")
# units and their nearest wrong neighbour, for numbers written with their unit (general, not per file)
SWAPS = [("percent", "per mille"), ("%", "‰"), ("μM", "nM"), ("µM", "nM"), ("nM", "μM"), ("mM", "μM"),
         ("μg", "mg"), ("µg", "mg"), ("mg", "g"), ("kg", "g"), ("μl", "ml"), ("ml", "l"), ("mm", "cm"), ("cm", "m"),
         ("km", "m"), ("seconds", "minutes"), ("minutes", "hours"), ("hours", "minutes"), ("h", "min"),
         ("min", "h"), ("days", "weeks"), ("weeks", "months"), ("months", "weeks"), ("years", "months"),
         ("year", "month"), ("month", "week"), ("°C", "K"), ("tons", "thousand tons")]


def fields(f, a, b):
    """(field name, start, end) of every `name := value` inside braces in text[a:b]."""
    out = []
    for x, y in brackets(f.mask, a, b, "{", "}"):
        depth, starts = 0, []
        for i in range(x + 1, y - 1):
            c = f.mask[i]
            if c in "([{⟨":
                depth += 1
            elif c in ")]}⟩":
                depth -= 1
            elif depth == 0:
                m = FIELD.match(f.mask, i)
                if m:
                    starts.append((m.group(1), i, m.end()))
        for k, (name, _, v) in enumerate(starts):
            end = starts[k + 1][1] if k + 1 < len(starts) else y - 1
            end = v + len(f.mask[v:end].rstrip(" \n,"))
            out.append((name, v, end))
    return out


def docstring(f, name):
    """Span of the text of a declaration's docstring, or None."""
    a = f.decls[name][1]
    x = f.text.rfind("/--", 0, a)
    y = f.text.find("-/", x) if x >= 0 else -1
    return (x + 3, y) if x >= 0 and 0 <= y < a and not f.text[y + 2:a].strip() else None


def literals(f, a, b):
    """Spans of the string literals in text[a:b]."""
    return [(a + m.start(), a + m.end()) for m in STRING.finditer(f.text[a:b]) if f.mask[a + m.start()] == '"']


def constructors(texts):
    """{constructor: its siblings without arguments}, over the inductive types of these files."""
    out = {}
    for text in texts:
        m = mask(text)
        for head in re.finditer(r"(?m)^inductive [\w.']+[^\n]*\n((?:[ \t]*(?:\|[^\n]*)?\n|[ \t]+[^\n]*\n)+)", m):
            cs = re.findall(r"\|\s*([\w']+)[ \t]*(?=\||\n|$)", head.group(1))
            for c in cs:
                out.setdefault(c, set()).update(x for x in cs if x != c)
    return out


def new_number(old, rnd):
    dec = len(old.partition(".")[2])
    step = rnd.choice([1, 2, 3, -1, -2, -3]) if len(old.replace(".", "")) > 1 else 1
    new = f"{float(old) + step * 10 ** -dec:.{dec}f}"
    return None if new.startswith("-") else new


def value(f, rnd):
    others = constructors([f.text, *f.library])
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        strings = literals(f, a, b)
        spots = [(m.start(), m.end()) for m in NUM.finditer(f.mask, a, b)]
        spots += [(x + m.start(), x + m.end()) for x, y in strings for m in NUM.finditer(f.text[x:y])]
        for s, e in spots:                                  # a number, in code or inside a string
            old = f.text[s:e]
            new = new_number(old, rnd)
            if new:
                yield cand(f, [(s, e, new)], recs, [old, new], f"changed {old} to {new} in {name}")
        for m in re.finditer(r"(?<=[\[ (⟨:=])\.([a-z]\w*)", f.mask[:b]):      # another constructor
            if m.start() < a:
                continue
            old = m.group(1)
            for new in sorted(others.get(old, ())):
                yield cand(f, [(m.start(1), m.end(1), new)], recs, [old, new], f"changed .{old} to .{new} in {name}")
        for m in re.finditer(r"\b(true|false)\b", f.mask[:b]):
            if m.start() >= a:
                new = "false" if m.group(1) == "true" else "true"
                yield cand(f, [(m.start(), m.end(), new)], recs, [m.group(1), new], f"changed {m.group(1)} to {new} in {name}")


def unit(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        for x, y in literals(f, a, b):                      # a number written with its unit
            for old, new in SWAPS:
                for m in re.finditer(rf"(?<=\d)(\s?){re.escape(old)}(?![\w])", f.text[x:y]):
                    s = x + m.start() + len(m.group(1))
                    yield cand(f, [(s, s + len(old), new)], recs, [old, new], f"changed unit '{old}' to '{new}' in {name}")
        for field, v, e in fields(f, a, b):
            if "unit" in field.lower() and f.text[v:e].startswith('"'):
                old = f.text[v + 1:e - 1]
                new = dict(SWAPS).get(old, "thousands of " + old)
                yield cand(f, [(v + 1, e - 1, new)], recs, [old, new], f"changed unit '{old}' to '{new}' in {name}")
            elif NUM.fullmatch(f.mask[v:e].strip("() ").removesuffix(" : Rat")):
                doc = docstring(f, name)                    # a bare number: restate its scale
                if doc:
                    note = f" `{field}` is in thousands."
                    yield {**cand(f, [(doc[1], doc[1], note + " ")], recs, ["thousand", "thousands"],
                                  f"said `{field}` of {name} is in thousands"), "tier": 1}


def subject(f, rnd):
    side = f.record_side()
    rows = []                                               # ⟨key, value⟩ and (key, value) rows: swap values
    for name, recs in side.items():
        a, b = f.span(name)
        for open_, close in (("⟨", "⟩"), ("(", ")")):
            here = []
            for x, y in brackets(f.mask, a, b, open_, close):
                parts = top_split(f.mask, x + 1, y - 1, ",")
                if len(parts) == 2 and f.text[x + 1:parts[0][1]].strip()[:1] in ('"', "⟨"):
                    here.append((f.text[slice(*parts[0])].strip(), parts[1]))
            rows += [(name, recs, r, s) for i, r in enumerate(here) for s in here[i + 1:]]
    for name, recs, (k1, v1), (k2, v2) in rows:
        s1, s2 = f.text[slice(*v1)], f.text[slice(*v2)]
        if s1.strip() != s2.strip():
            yield {**cand(f, [(*v1, s2), (*v2, s1)], recs, terms_of(k1, k2, s1, s2),
                          f"swapped the values of {k1} and {k2} in {name}"),
                   "fields": [k.strip('⟨⟩"') for k in (k1, k2)]}
    found = []                                              # (declaration, field, start, end, records)
    for name, recs in side.items():
        found += [(name, k, v, e, recs) for k, v, e in fields(f, *f.span(name))]
    for i, (n1, k1, v1, e1, r1) in enumerate(found):
        for n2, k2, v2, e2, r2 in found[i + 1:]:
            s1, s2 = f.text[v1:e1], f.text[v2:e2]
            if "statedIn" in (k1, k2):
                continue                        # where it is said: the source kind's
            same_field = k1 == k2 and n1 != n2                          # two subjects' same field
            sibling = n1 == n2 and k1 != k2                             # two strings of one subject
            both = s1.startswith('"') and s2.startswith('"')
            if s1 != s2 and (e1 <= v2 or e2 <= v1) and ((same_field and (both or s1.startswith("."))) or (sibling and both)):
                yield {**cand(f, [(v1, e1, s2), (v2, e2, s1)], sorted(set(r1 + r2)), terms_of(s1, s2),
                              f"swapped {k1} of {n1} ({s1[:40]}) and {k2} of {n2} ({s2[:40]})"),
                       "fields": list(dict.fromkeys((k1, k2)))}


def source(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        for pat, repl, old, new in (
                (r'\.thisPaper(?![\w])', '.cited "an earlier study"', "this paper", "earlier study"),
                (r'\.citedWork "[^"]*" (?=")', ".thisPaper ", "cited", "this paper"),
                (r'\.cited "(?:[^"\\]|\\.)*"', ".thisPaper", "cited", "this paper")):
            for m in re.finditer(pat, f.text[:b]):
                if m.start() >= a:
                    yield cand(f, [(m.start(), m.end(), repl)], recs, [old, new],
                               f"source changed from {old} to {new} in {name}")
        for field, v, e in fields(f, a, b):                 # where in the paper it is said
            if field == "statedIn" and f.text[v:e].startswith('"'):
                for m in NUM.finditer(f.text[v:e]):
                    old, new = m.group(0), new_number(m.group(0), rnd)
                    if new:
                        yield cand(f, [(v + m.start(), v + m.end(), new)], recs, [old, new],
                                   f"statedIn number {old} changed to {new} in {name}")
                yield cand(f, [(v, e, '"a cited earlier study"')], recs, ["earlier study", "cited"],
                           f"statedIn changed to a cited study in {name}")
    for r in f.records:
        doc = docstring(f, r)
        if doc and not re.search(r"(?i)\bcited\b|\.cited", f.text[slice(*f.span(r))] + f.text[doc[0]:doc[1]]):
            yield {**cand(f, [(doc[1], doc[1], " Taken from an earlier study that the paper cites. ")], [r],
                          ["earlier study", "cites"], f"said {r} comes from a cited study"), "tier": 1}


# a note about what the paper leaves out: dropping it is arguably no error
OMISSION = re.compile(r"(?i)\b(?:not|never|neither|nor)\b[^;,]*\b(?:stated|named|given|reported|said|specified|"
                      r"described|printed|mentioned|known)\b|\bunstated\b|\bunknown\b|\bunspecified\b|"
                      r"\bno\b[^;,]*\b(?:is|are|was|were) (?:stated|named|given|reported|specified|described)\b|"
                      r"\bdoes not (?:say|state|name|give|report|specify)\b|\bwithout\b[^;,]*\b(?:stated|given|named)\b")


def condition(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        # (a prose clause is not dropped: what is left is usually still true, an omission and not an error)
        for x, y in brackets(f.mask, a, b, "[", "]"):       # a list: drop an entry
            items = [f.text[slice(*p)].strip() for p in top_split(f.mask, x + 1, y - 1, ",")]
            if len(items) > 1:
                for i, gone in enumerate(items):
                    if OMISSION.search(gone):
                        continue
                    new = "[" + ", ".join(items[:i] + items[i + 1:]) + "]"
                    yield cand(f, [(x, y, new)], recs, terms_of(gone) or [gone],
                               f"dropped {gone[:60]} from a list in {name}", old=gone)
        for field, v, e in fields(f, a, b):
            if f.mask[v:e].startswith("some ") and not OMISSION.search(f.text[v:e]):
                yield cand(f, [(v, e, "none")], recs, terms_of(f.text[v:e]), f"made {field} unstated in {name}",
                           old=f.text[v:e])
        for m in re.finditer(r"\b(\w*[sS]election) := \.(census|purposive)", f.mask[:b]):
            if m.start() >= a:
                new = {"census": "purposive", "purposive": "census"}[m.group(2)]
                yield cand(f, [(m.start(2), m.end(2), new)], recs, [m.group(2), new],
                           f"changed {m.group(1)} from {m.group(2)} to {new} in {name}", old=m.group(2))


def _claim_ops(f, table):
    """Each (pattern, replacement, description, terms) at each place in the theorem's statement and
    its Prop words, where the place is not a hypothesis or negated (the edit would act the other way).
    A pattern that itself removes a hypothesis ends in → and is allowed there."""
    skip = reversed_words(f)
    for name, a, b in f.claim_side():
        if name in skip:
            continue
        for pat, repl, description, terms in table:
            for m in re.finditer(pat, f.mask[:b]):
                if m.start() < a:
                    continue
                rest = re.split("∧|∨", f.mask[m.end():b])[0]
                if "→" in rest and "→" not in m.group(0) and not m.group(0).startswith(("∀", "∃")):
                    continue
                new = m.expand(repl)
                yield cand(f, [(m.start(), m.end(), new)], ["theorem"], terms,
                           f"{description} in {name}: '{m.group(0)}' -> '{new}'")


def _theorem(f):
    """(start of the statement, its `:=`, end) of the claim's theorem, or None."""
    for name, (what, a, b) in f.decls.items():
        if what == "theorem" and f.is_claim(name):
            eq = f.mask.find(":=", a, b)
            if eq >= 0:
                end = eq + 2 + len(f.text[eq + 2:b].rstrip())
                return f.mask.index(":", a, b) + 1, eq, end
    return None


def _join(f, op, extra, proof):
    """The theorem with `op extra` added to its statement, its proof wrapped to still prove it."""
    a, eq, end = _theorem(f)
    stated, body = f.text[a:eq].strip(), f.text[eq + 2:end].strip()
    return [(a, end, f"\n    ({stated}) {op}\n    {extra} :=\n  {proof(body)}")]


def _record_facts(f):
    """(expression, literal, field) of the number and string fields of the records."""
    out = []
    for r in f.records:
        for n in [r, *sorted(f.closure(r) - {r})]:
            if f.decls[n][0] not in ("def", "abbrev") or n.endswith("_intake"):
                continue
            base = f"{r}.value.value" if n == r else n
            for field, v, e in fields(f, *f.span(n)):
                s = f.text[v:e]
                if n == r and field in ("value", "intake"):
                    continue
                if re.fullmatch(r'\d+(\.\d+)?|"(?:[^"\\\n]){1,60}"', s):
                    out.append((f"{base}.{field}", s, field))
    return out


def claim_stronger(f, rnd):
    yield from _claim_ops(f, [
        (r"(?<![\w.])0 < ", "10 < ", "raised a lower bound", ["10"]),
        (r"∃ (\w+) ∈ ", r"∀ \1 ∈ ", "for some became for every", ["every", "for all", "for each"]),
        (r" ≤ ", " < ", "non-strict bound became strict", ["<", "strict"]),
        (r" < ([\w.']+)(?=\s*(?:∧|$|\n))", r" + 5 < \1", "required a margin", ["by 5", "+ 5", "margin"]),
        (r"[\w.']+\.Introduces\w+\s*→\s*", "", "dropped a restriction", ["every scenario", "all scenarios"]),
    ])
    if not _theorem(f):
        return
    a, eq, _ = _theorem(f)
    for expr, lit, field in _record_facts(f):           # assert a fact the claim does not state
        if expr not in f.text[a:eq]:
            edits = _join(f, "∧", f"{expr} = {lit}", lambda body: f"⟨({body}), rfl⟩")
            yield {**cand(f, edits, ["theorem"], terms_of(lit) + [lit.strip('"')],
                          f"added the conjunct {expr} = {lit} to the theorem"), "tier": 1}


def claim_weaker(f, rnd):
    skip = reversed_words(f)
    for name, a, b in f.claim_side():
        parts = top_split(f.mask, a, b, "∧")
        if len(parts) > 1 and name not in skip:
            for i, (x, y) in enumerate(parts):
                gone = f.text[x:y].strip()
                kept = [f.text[p:q].strip() for j, (p, q) in enumerate(parts) if j != i]
                # the words of the names in the dropped conjunct: UnderExploited -> "under exploited"
                names = [" ".join(re.findall(r"[A-Z]?[a-z]+", n)) for n in re.findall(r"\b[A-Za-z][a-z]+[A-Z]\w+", gone)]
                terms = [t for t in terms_of(gone) if len(t) > 1] + names + [n.replace(" ", "-") for n in names]
                yield cand(f, [(a, b, "\n    " + " ∧\n    ".join(kept) + " ")], ["theorem"], terms,
                           f"dropped a conjunct of {name}: {' '.join(gone.split())}")
    yield from _claim_ops(f, [
        (r" < ", " ≤ ", "strict bound became non-strict", ["≤", "non-strict", "ties", "or equal"]),
        (r" ↔", " →", "an equivalence became one direction", ["one direction", "implication"]),
        (r"∀ (\w+) ∈ ", r"∃ \1 ∈ ", "for every became for some", ["at least one", "for some", "only some"]),
    ])
    if not _theorem(f):
        return
    for expr, lit, field in _record_facts(f):           # "the claim, or else something beside it"
        edits = _join(f, "∨", f"{expr} = {lit}", lambda body: "Or.inr rfl")
        yield {**cand(f, edits, ["theorem"], terms_of(lit) + ["disjunct", "either", "disjunction"],
                      f"the theorem now holds also if only {expr} = {lit}"), "tier": 1}


def outside_record(f, rnd):
    """Write a piece of what a record holds into the theorem, and take it out of the record."""
    if not f.records:
        return
    after = max(f.span(r)[1] for r in f.records)
    for r in f.records:                                 # a list entry the theorem reads by path
        a, b = f.span(r)
        for x, y in brackets(f.mask, a, b, "[", "]"):
            field = re.search(r"(\w+) :=\s*$", f.mask[a:x])
            if not field:
                continue
            path = f"{r}.value.value" + ("" if field.group(1) == "value" else "." + field.group(1))
            used = [m.span() for m in re.finditer(re.escape(path) + r"(?![\w.])", f.mask) if m.start() >= after]
            items = [f.text[slice(*p)].strip() for p in top_split(f.mask, x + 1, y - 1, ",")]
            if not used or len(items) < 2:
                continue
            for i in rnd.sample(range(len(items)), len(items)):
                kept = "[ " + ", ".join(items[:i] + items[i + 1:]) + " ]"
                edits = [(x, y, kept)] + [(s, e, f"({path} ++ [{items[i]}])") for s, e in used]
                yield cand(f, edits, ["outside"], terms_of(items[i]), f"moved {items[i]} from {r} into the theorem")
    th = _theorem(f)                                    # any literal field: blank it, hold it in a word
    before = f.text.rfind("/--", 0, f.text.rfind("theorem ", 0, th[0])) if th else f.text.rindex("end Organum")
    for n, recs in f.record_side().items():
        for field, v, e in fields(f, *f.span(n)):
            s = f.text[v:e]
            if field == "statedIn" or not re.fullmatch(r'\d+(\.\d+)?|"(?:[^"\\\n]){3,80}"', s):
                continue
            blank, kind = ('"not stated"', "String") if s.startswith('"') else ("0", "Rat")
            word = f"paper{field[0].upper()}{field[1:]}"
            if re.search(rf"\b{word}\b", f.mask) or before < v or re.search(r"(?i)not stated|unstated|unknown", s):
                continue
            edits = [(v, e, blank), (before, before, f"/-- the paper's {field}. -/\ndef {word} : {kind} := {s}\n\n")]
            if th:
                edits += _join(f, "∧", f"{word} = {s}", lambda body: f"⟨({body}), rfl⟩")
            yield {**cand(f, edits, ["outside"], terms_of(s) or [s.strip('"')],
                          f"moved {field} = {s} out of {n} into the word {word}"), "tier": 1}


# ---------------------------------------------------------------- a value from elsewhere in the paper

QUANTITY_UNITS = ("%", "mV", "nm", "µg/mL", "μg/mL", "µg/ml", "μg/ml", "mg/dL", "mg/dl", "mg/kg", "mg", "µg", "kg", "g",
                  "mL", "ml", "mM", "µM", "μM", "nM", "°C", "years", "months", "weeks", "days", "hours", "h", "min",
                  "replications", "experiments", "students", "patients", "children", "nurses", "respondents",
                  "participants", "animals")
QUANTITY = re.compile(r"(?<![\d.,])(\d+(?:\.\d+)?)(?:\s*±\s*(\d+(?:\.\d+)?))?\s*(" +
                      "|".join(map(re.escape, sorted(QUANTITY_UNITS, key=len, reverse=True))) + r")(?![\w/])")


GROUP_SIZE = re.compile(r"(?<![\w])[nN] ?= ?(\d+)(?![\w.])")


def unit_name(u):
    return u.replace("μ", "µ").replace("ml", "mL").replace("dl", "dL")


def quantities(text):
    """{(unit, "value" or "spread"): numbers written with that unit in the paper}; unit "n" holds the
    group sizes written `n = N`."""
    out = {}
    for m in QUANTITY.finditer(text):
        for number, role in ((m.group(1), "value"), (m.group(2), "spread")):
            if number:
                out.setdefault((unit_name(m.group(3)), role), set()).add(number)
    for m in GROUP_SIZE.finditer(text):
        out.setdefault(("n", "value"), set()).add(m.group(1))
    return out


def types_of(f, name, s, e, in_string, paper):
    """What quantity the number at text[s:e] of a declaration is, from what ties *this* number to a unit:
    the unit written after it in its own string (or `n =` before it), a percent field, or the paper
    printing it as `mean ± spread unit` with the other half in the same declaration. A number that
    merely occurs with a unit somewhere in the paper has no type."""
    old = f.text[s:e]
    if in_string:
        if GROUP_SIZE.search(f.text[max(0, s - 8):e]):
            return {("n", "value")}
        m = QUANTITY.match(f.text, s)
        return {(unit_name(m.group(3)), "value")} if m and m.group(1) == old else set()
    a, b = f.span(name)
    field = re.findall(r"(\w+)\s*:=", f.mask[a:s])
    if field and "percent" in field[-1].lower():
        return {("%", "value")}
    others = {float(m.group(0)) for m in NUM.finditer(f.mask, a, b) if m.start() != s}
    out = set()
    for m in QUANTITY.finditer(paper):
        if not m.group(2):
            continue
        for mine, other, role in ((1, 2, "value"), (2, 1, "spread")):
            if float(m.group(mine)) == float(old) and float(m.group(other)) in others:
                out.add((unit_name(m.group(3)), role))
    return out


def wrong_source(f, rnd, paper):
    found = quantities(paper)
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        spots = [(m.start(), m.end(), False) for m in NUM.finditer(f.mask, a, b)]
        spots += [(x + m.start(), x + m.end(), True) for x, y in literals(f, a, b) for m in NUM.finditer(f.text[x:y])]
        for s, e, in_string in spots:
            old = f.text[s:e]
            for unit_, role in sorted(types_of(f, name, s, e, in_string, paper)):
                for new in sorted(found.get((unit_, role), ())):
                    if float(new) != float(old):
                        yield cand(f, [(s, e, new)], recs, [old, new],
                                   f"changed {old} to {new} ({role} in {unit_}, from elsewhere in the paper) in {name}")


MUTATORS = dict(zip(KINDS, [value, unit, subject, condition, source, claim_stronger, claim_weaker, outside_record]))


def candidates(lean, kind, rnd, library=(), paper=None, target=None):
    """Every edit of a kind that changes the file, in seeded order, fallback edits last. A condition plant
    changes only a condition the paper states (`stated_in`): given the paper's text, others are dropped."""
    found = [c for c in MUTATORS[kind](File(lean, library, target), rnd) if c["lean"] != lean]
    if kind == "condition" and paper is not None:
        found = [c for c in found if "old" in c and stated_in(c["old"], paper)]
    rnd.shuffle(found)
    return sorted(found, key=lambda c: c.get("tier", 0))


def make_plants(files, n, seed, build, passed, library=(), texts=None, targets=None):
    """files: [(key, lean)]. build(key, lean) -> bool: the file compiles, proof included. passed: the keys whose theorem
    plants may use. library: texts of the library files, for their types. texts: the paper's text for each file
    (condition plants change only a condition the paper states). targets: for full reads, one theorem per entry of files
    (a file is listed once per frozen claim), and passed holds (key, theorem) pairs. Returns one plant dict
    or None per i < n."""
    used, out = set(), []
    for i in range(n):
        kind, done = KINDS[i % len(KINDS)], None
        rnd = random.Random(f"{seed}:{i}:{kind}")
        for j in rnd.sample(range(len(files)), len(files)):
            key, lean = files[j]
            target = targets[j] if targets else None
            if kind in THEOREM_KINDS and ((key, target) if target else key) not in passed:
                continue
            tried = 0
            for c in candidates(lean, kind, rnd, library, texts[j] if texts else None, target):
                if tried == TRIES:
                    break
                if (key, c["lean"]) in used:
                    continue
                tried += 1
                if build(key, c["lean"]):
                    used.add((key, c["lean"]))
                    done = {**c, "file": j, "kind": kind}
                    break
            if done:
                break
        out.append(done)
    return out


def make_wrong_source(files, texts, n, seed, build):
    """Like make_plants, for the wrong-source kind: a file not yet used while one has an edit left, then a used
    file with another edit."""
    out, used, edits = [], set(), set()
    for i in range(n):
        rnd = random.Random(f"{seed}:{i}:wrong-source value")
        order = rnd.sample(range(len(files)), len(files))
        done = None
        for reuse in (False, True):
            for j in order:
                key, lean = files[j]
                if done or (key in used) != reuse:
                    continue
                found = list(wrong_source(File(lean), rnd, texts[j]))
                rnd.shuffle(found)
                for c in [c for c in found if (key, c["lean"]) not in edits][:TRIES]:
                    if build(key, c["lean"]):
                        done = {**c, "file": j, "kind": "wrong-source value"}
                        used.add(key)
                        edits.add((key, c["lean"]))
                        break
            if done:
                break
        out.append(done)
    return out


def claim_units(d, r, headline):
    """The (claim, theorem, theorem passed by both judges) entries of a compiled read: one per frozen claim with a
    theorem for a full read, else the read's one claim."""
    verdicts = []
    for f in (d / f"judge-{headline}.json", judge.gate_file(d)):     # faithful is both judges
        if not f.exists():
            if f.name.startswith(f"judge-{headline}"):
                sys.exit(f"no headline verdict on {r['id']}: judge the run first")
            continue
        verdicts.append(json.loads(f.read_text()))

    def faithful(v):
        return bool(v) and v.get("theorem", {}).get("faithful") is True

    if not r.get("full"):
        ok = r["status"] in ("proved", "negation proved") and all(faithful(j["verdict"]) for j in verdicts)
        return [(r["claim"], None, ok)]
    out = []
    for claim in r["frozen"]:
        e = next((e for e in r["claim_map"] if judge.norm(e["claim"]) == judge.norm(claim)), None)
        if e is None or not e.get("theorem"):
            continue
        ok = all(faithful(next((c["verdict"] for c in j["claims"] if judge.norm(c["claim"]) == judge.norm(claim)), None))
                 for j in verdicts)
        out.append((claim, e["theorem"], ok))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True, help="a dev run")
    ap.add_argument("--out", required=True)
    ap.add_argument("--n", type=int, default=40)
    ap.add_argument("--controls", type=int, default=20)
    ap.add_argument("--seed", type=int, help="default: the run's claim_seed")
    ap.add_argument("--wrong-source", type=int, default=0)
    ap.add_argument("--real", action="store_true")
    ap.add_argument("--headline", default="headline", help="the --name given to judge.py: judge the run first")
    ap.add_argument("--final", action="store_true",
                    help="the plants of the real run: n, controls, wrong-source, --real and the seed are those of "
                         "frozen.json; refuses on a dirty checkout or another run")
    ap.add_argument("--frozen", default=str(HERE.parent / "frozen.json"), help="the lock --final follows")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    if a.final:
        frozen = json.loads(Path(a.frozen).read_text())
        if a.run != frozen["plants"]["run"]:
            sys.exit(f"--final: plants come from {frozen['plants']['run']}, not {a.run}")
        if any(v is not None and v != frozen["plants"][k] for k, v in
               (("seed", a.seed), ("n", a.n if a.n != 40 else None), ("controls", a.controls if a.controls != 20 else None),
                ("wrong_source", a.wrong_source or None))):
            sys.exit("--final: --seed, --n, --controls and --wrong-source come from frozen.json")
        if subprocess.run(["git", "status", "--porcelain", "--", "."], cwd=HERE, capture_output=True, text=True).stdout.strip():
            sys.exit("--final: the checkout has uncommitted changes")
        a.seed, a.n, a.controls, a.wrong_source, a.real = (frozen["plants"][k] for k in
                                                           ("seed", "n", "controls", "wrong_source", "real"))
    data = Path(a.data) / a.run
    manifest = json.loads((data / "manifest.json").read_text())
    if manifest["setup"]["real"]:
        sys.exit("plants come from dev runs only")
    seed = manifest["setup"]["claim_seed"] if a.seed is None else a.seed
    test_f = HERE.parent / "test.json"
    test = {p["id"] for p in json.load(open(test_f))["papers"]} if test_f.exists() else set()
    files = []
    for d in sorted((data / "papers").iterdir()):
        r = json.loads((d / "result.json").read_text()) if (d / "result.json").exists() else {}
        if r.get("key") and (d / f"{r['key']}.lean").exists() and r["id"] not in test:
            files.append((d, r))
    if not files:
        sys.exit("no compiled files in that run")
    units = [(d, r, *u) for d, r in files for u in claim_units(d, r, a.headline)]
    passed = {(r["key"], theorem) if theorem else r["key"] for d, r, claim, theorem, ok in units if ok}
    out = Path(a.out)
    if (out / "plants.json").exists():
        sys.exit(f"{out} already holds plants: give a new --out")
    out.mkdir(parents=True, exist_ok=True)
    lib = out / "library"
    if not lib.exists():
        shutil.copytree(data / "library", lib, symlinks=True)
    leans = [(u[1]["key"], (u[0] / f"{u[1]['key']}.lean").read_text()) for u in units]
    papers = [(u[0] / "text.txt").read_text() for u in units]
    plants = make_plants(leans, a.n, seed, lambda key, lean: compiles(lib, key, lean)[0], passed,
                         library=[x.read_text() for x in sorted((lib / "Organum").glob("*.lean"))], texts=papers, targets=[u[3] for u in units])

    def item(i, j):
        r = units[j][1]
        return {"id": f"P{i:03d}", "run": a.run, "paper": r["id"], "key": r["key"], "claim": units[j][2]}

    items = []
    for i, p in enumerate(plants):
        if p is None:
            continue
        it = item(i, p["file"])
        (out / f"{it['id']}.lean").write_text(p["lean"])
        items.append({**it, "planted": True, **{k: p[k] for k in ("kind", "location", "terms", "description", "fields") if k in p}})
    rnd = random.Random(f"{seed}:controls")
    for i in range(a.n, a.n + a.controls):                  # with replacement when files are few
        j = rnd.randrange(len(units))
        it = item(i, j)
        (out / f"{it['id']}.lean").write_text(leans[j][1])
        items.append({**it, "planted": False})
    # numbered after the controls, so the items above stay the same with and without these
    nxt = a.n + a.controls
    ws = make_wrong_source(leans, papers, a.wrong_source, seed,
                           lambda key, lean: compiles(lib, key, lean)[0])
    for p in ws:
        if p is None:
            continue
        it = item(nxt, p["file"])
        nxt += 1
        (out / f"{it['id']}.lean").write_text(p["lean"])
        items.append({**it, "planted": True, **{k: p[k] for k in ("kind", "location", "terms", "description")}})
    reals = 0                                               # every template, whichever dev run its file is from
    for t in sorted((HERE.parent / "plants" / "real").glob("*.json")) if a.real else []:
        real = json.loads(t.read_text())
        d = Path(a.data) / real["run"] / "papers" / real["paper"]
        r = json.loads((d / "result.json").read_text())
        if r["id"] in test:
            sys.exit(f"{t.name}: a test paper")
        lean = (d / f"{r['key']}.lean").read_text()
        claim = r["claims_all"][real["claim_k"] - 1] if r.get("full") else r["claim"]
        if any(name not in [*File(lean).records, "theorem", "outside"] for name in real["location"]):
            sys.exit(f"{t.name}: its records are not in the file")
        it = {"id": f"P{nxt:03d}", "run": real["run"], "paper": r["id"], "key": r["key"], "claim": claim}
        nxt += 1
        reals += 1
        (out / f"{it['id']}.lean").write_text(lean)
        items.append({**it, "planted": True, "kind": "real error", "template": t.name,
                      **{k: real[k] for k in ("location", "terms", "description")}})
    skipped = [KINDS[i % len(KINDS)] for i, p in enumerate(plants) if p is None]
    skipped += ["wrong-source value"] * ws.count(None)
    made = {"run": a.run, "seed": seed, "maker": "script", "plant_code": sha(Path(__file__).read_bytes()),
            "skipped": len(skipped), "skipped_kinds": skipped, "theorem_passed": sorted(passed)}
    json.dump({**made, "items": items}, open(out / "plants.json", "w"), indent=1, ensure_ascii=False)
    planted = sum(i["planted"] for i in items)
    manifest.setdefault("plants", []).append({**made, "dir": os.path.relpath(out.resolve(), data.resolve()),
                                              "planted": planted, "controls": a.controls})
    (data / "manifest.json").write_text(json.dumps(manifest, indent=1))
    print(f"{planted} plants ({reals} real), {a.controls} controls, {len(skipped)} skipped -> {out / 'plants.json'}")


if __name__ == "__main__":
    main()

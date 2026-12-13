"""MAT-READ-3: the staged reader S-new. S as built in MAT-READ-2 (staged.py), with these changes:

 a  candidates by code (candidates.py): every sentence and table cell holding a number with a unit; coverage per value
 b  stage 1 only labels each candidate (claim | data | both | out of scope | neither), 3 independent Haiku runs, label =
    at least 2 of 3, else the reason "no majority"; out of scope (and neither) end there but stay in the ledger
 c  definitions per layer: stage 2 on all papers; then one Sonnet call groups the layer's missing-word proposals into
    concepts (grouping only); then one Sonnet call per concept defines it, seeing every use site; stages 4 and 5 start
    after the layer's definitions compile. No merge step.
 d  the stage 6 judge runs on Sonnet and sees the paragraph (or the table) around the sentence

Models see text built here only. Never the repository.
"""
from __future__ import annotations

import collections
import json
import re
import shutil
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import candidates as cand_mod
from . import duplicates, libindex, llm, paperparse, staged
from .llm import HAIKU, SONNET
from .staged import MAX_ROUNDS, extract_lean, lean_name, value_sig

LABELS = ("data", "claim", "both", "out of scope", "neither")
N_VOTES = 3

P1N = """You are labelling the candidates in one part of a materials-science paper. The units below begin with their number: a
sentence as [S12], or a table row as [T2r3] whose cells are shown as c1=..., c2=... (the first row of a table is its header).
A candidate is a sentence, or a table cell, that holds a number with a unit; the candidates of this part are listed after
the units, each with its id and the value(s) found in it.

For EVERY candidate give one label:
- data: it states a value (a number with a unit) for a specific material or system, as a result of the paper or of work it
  cites: a measured or computed property, a structure parameter, a band gap, an energy;
- claim: it asserts a relation, comparison, ordering, trend or inequality between quantities of the paper that could be checked
  against the paper's values (for example "A has a larger gap than B", "the error is below 0.1 eV");
- both: it does both;
- out of scope: the number is not a result about a material: a calculation setting (cutoff, k-point mesh, smearing, tolerance),
  an experimental condition, a software, hardware or timing figure, a date, a citation, or a general fact about no specific material;
- neither: it holds a number with a unit but states neither a value for a material nor a claim (background, method description,
  caption, header).

Reply with one JSON list in a single ```json block, one object per candidate, every candidate exactly once:
{"id": "S12", "label": "data|claim|both|out of scope|neither"}

<units>
%s
</units>

<candidates>
%s
</candidates>"""

# stage 2 is P2 of staged.py, and the reply also carries a short description of each item
P2N = staged.P2.replace('{"item": "S12.1", "status": "ok", "words"', '{"item": "S12.1", "what": "<short plain description of what the item states>", "status": "ok", "words"')
P2N = P2N.replace("For each item below, reply with an object.", "Each item is a sentence or a table cell that holds a number with a unit, with the values code found in it. For each item below, reply with an object.", 1)

P4N = staged.P4.replace("For each item below, reply with the records it yields.",
                        "For each item below, reply with the records it yields. An item lists the values code found in it (`values:`); "
                        "write one record per listed value that is a result about the item's subject, and skip a value that is only a "
                        "setting or parameter; `number` is the digits of the listed value as written.", 1)

P1B = (P1N.replace("A candidate is a sentence, or a table cell, that holds a number with a unit;",
                   "A candidate is a sentence that holds a number (with a unit or without) or a comparison, or a numeric table cell;")
       .replace("states a value (a number with a unit) for a specific material", "states a value (a number, with or without a unit) for a specific material")
       .replace("- out of scope: the number is not a result about a material:",
                "- out of scope: the number or comparison is not a result about a material: a section, figure, equation, table or reference number, a year, a count of papers or authors,")
       .replace("it holds a number with a unit but states neither", "it holds a number or comparison but states neither")
       .replace("each with its id and the value(s) found in it", "each with its id and the number(s) found in it"))

_ST = staged.P2.index('`status` is "ok" when')
_EN = staged.P2.index("For a claim item give the words")
P2B = (staged.P2[:_ST] + '`status` is always "ok": this stage only chooses words, and a later stage decides whether the item can be written. '
       + staged.P2[_EN:])
P2B = P2B.replace('{"item": "S12.1", "status": "ok", "words"', '{"item": "S12.1", "what": "<short plain description of what the item states>", "status": "ok", "words"')
P2B = P2B.replace("For each item below, reply with an object.", "Each item is a sentence with a number or a comparison, or a numeric table cell, with the numbers code found in it. For each item below, reply with an object.", 1)
# frozen library: no new words
P2F = P2B.replace("REUSE FIRST: use an index word that means the same thing, whatever its name; propose a new word only when none fits.",
                  'Use an index word that means the same thing, whatever its name. NO new word can be added to the library now: when no index word fits a slot, give that slot the word "none".')
P2F = P2F.replace("or `custom` (state its SI dimension and power of ten).", "or `custom` (state its SI dimension and power of ten; a number with no unit is `custom` with no dimension and power of ten 0).")
_i = P2F.index("`words` gives, per slot")
_j = P2F.index("%s", _i)
P2F = P2F[:_i] + '`words` gives, per slot, a qualified index name (for example "Hasnip2014.Crystal"), "PUnit" only if the paper says nothing about the slot, or "none". Give `new` as an empty list. ' + P2F[_j:]

P3G = """You are grouping proposals for new words of a library of observations. Each proposal comes from one paper: it names a word
the paper's items need that the library does not have, with the slot it fills (subject, property, conditions, method or other)
and a description. Several papers may propose the same idea under different names, and one paper may propose the same idea twice.

Group the proposals into concepts: proposals belong to one concept when ONE word could serve all of them. Keep different
quantities, materials, methods and conditions apart even when related. Do not group a proposal for one slot with a proposal for another
slot. Do not define anything and do not describe the concepts: give each concept a CamelCase name and its member ids.

Reply with one JSON list in a single ```json block, every proposal id in exactly one concept:
{"concept": "<CamelCaseName>", "members": ["<proposal id>", "..."]}

<proposals>
%s
</proposals>"""

P3C = """You are defining ONE new word for a library of observations, in Lean 4.

An observation `Organum.Obs σ π γ μ u` has five slots: subject, property, conditions, method and source. The first four
are typed by library classes: a type fills a slot because it has an instance (`instance : Organum.Subject T := ⟨⟩`, and
likewise `Organum.Property`, `Organum.Conditions`, `Organum.ObsMethod`). A word is such a type, or a named value of one.

The core file that defines the observation record and the slot classes:
<core>
%(core)s
</core>

""" + llm.CUT + """Write ONE Lean file in a single ```lean code block that starts with `import Organum`, then `import Reading.<module>` for each
library module whose words you use and for each earlier new word it is built from (their modules are given below), and then
defines exactly the word `%(name)s` inside `namespace %(ns)s` (any helper type or definition it needs goes inside `namespace %(ns)s.%(name)s`, so that no other name is declared in `%(ns)s`; other files declare words of the same namespace and all are imported together): a `structure` or `inductive` with `deriving DecidableEq, Repr`,
fields or constructors as the descriptions say, its slot instance (slot: %(slot)s), and a doc comment saying in plain language what
it is. Where the word is made of library words, use them (extend or wrap), do not redefine them. Write no observation records and
no values for specific materials. Do not use `sorry`, `axiom` or `native_decide`.
Other papers will reuse this word. Give it open fields (a name, formula or number) unless the concept is a closed set; list constructors only for a closed set.

The word must serve ALL the use sites below. Papers described it differently; the descriptions are:
%(descs)s

The use sites (paper, item, sentence or row, what the item states) where a paper's item uses this word:
%(sites)s

The library index below has one line per word: module | name | kind [fills slot] | type | documentation.
<index>
%(index)s
</index>

Library words these use sites mention (full Lean text; import their modules if you use them):
<words>
%(words)s
</words>

Earlier new words this word may be built from (full Lean text, with their modules):
<earlier>
%(earlier)s
</earlier>

%(nearest)sReply with the code block only%(or_reuse)s."""

COLLIDE = """A word of the name you are asked for already exists:
<same_name>
%s
</same_name>
Reply `REUSE <its full name>` unless your new word differs from it; then your new word's doc comment must name it in full and say how it differs.

"""

# MAT-READ-3j: the definer sees the library words nearest to the one it is asked for, and may answer with one of them
NEAREST = 8
NEAR = """The library words of the same slot nearest to this one (name: documentation):
<nearest>
%s
</nearest>
If one of these means the same thing and can serve all the use sites, do not write a file: reply with the single line
`REUSE <full name of that word>`. Otherwise define the new word, and say in its doc comment how it differs from the nearest of these.

"""
SLOT_CLASS = {"subject": "Subject", "property": "Property", "conditions": "Conditions", "method": "ObsMethod"}


def site_lines(sites, limit: int = 80) -> str:
    """The use sites as the definer sees them. A site is (paper, item, quote, what, library words[, paragraph or table]); a paragraph
    or table already shown under an earlier site is named, not repeated."""
    out, shown = [], {}
    for s in sites[:limit]:
        line = f"- [{s[0]} {s[1]}] \"{s[2][:350]}\" -- {s[3]}"
        ctx = s[5] if len(s) > 5 else ""
        if ctx:
            first = shown.setdefault(ctx, f"[{s[0]} {s[1]}]")
            line += "\n  " + (ctx.replace("\n", "\n  ") if first == f"[{s[0]} {s[1]}]" else f"(paragraph or table as under {first})")
        out.append(line)
    text = "\n".join(out)
    return text + (f"\n(and {len(sites) - limit} more use sites)" if len(sites) > limit else "")


def doc_of(src: str, name: str) -> str:
    """The doc comment on the declaration of `name` in a Lean file, else ""."""
    hit = re.search(r"/--((?:(?!-/).)*)-/\s*(?:@\[[^\]]*\]\s*)?(?:structure|inductive|def|abbrev)\s+" + re.escape(name) + r"(?![\w.'])", src, re.S)
    return " ".join(hit.group(1).split()) if hit else ""


def define_word(m: llm.LLM, layer: libindex.Work, mod: str, lns: str, name: str, prompt: str, near=(), library=None, differs=()) -> dict:
    """One Sonnet definition call for the word `lns.name`, compiled as module `mod`, with <= MAX_ROUNDS repairs.
    -> {ok, repairs, src | error}; with `near`, the reply may be `REUSE <word>` ({reuse, qname, module, src}); with `differs`
    (words of the same name), a new word's doc comment must name one of them in full."""
    qn = f"{lns}.{name}"
    res = {"ok": False, "repairs": 0}
    msgs = [{"role": "user", "content": prompt}]

    def drop():                                   # a file that compiled but was not accepted leaves the layer
        if mod in getattr(layer, "own", []) and not res["ok"]:
            layer.own.remove(mod)
            for ext in (".lean", ".olean"):
                (layer.work / "Reading" / f"{mod}{ext}").unlink(missing_ok=True)

    for rnd in range(MAX_ROUNDS + 1):
        text = m.call("s3d", SONNET, None, msgs=msgs)
        src = extract_lean(text)
        word = reuse_answer(text) if near else None
        if word in near:                          # the concept's proposals use the library word; no file is written
            w = library.words[word]
            drop()
            res.update(ok=True, reuse=word, qname=word, module=w["module"], src=w["text"], repairs=rnd)
            return res
        if word:
            msg = f"`{word}` is not one of the listed nearest words. Reply `REUSE <name>` with one of them, or write the file."
        elif src is None:
            msg = "no ```lean block in the reply"
        elif re.search(r"\b(sorry|axiom|native_decide)\b", src):
            msg = "forbidden word (sorry, axiom or native_decide)"
        else:
            res["src"] = src
            ok, outp = layer.build(mod, src)
            declared = {n for n, _ in libindex.merge.decls(src)}
            stray = sorted(n for n in declared if n != qn and not n.startswith(qn + "."))
            if ok and qn not in declared:
                ok, outp = False, f"the file compiles but does not define `{qn}` (the word must be `{name}` inside `namespace {lns}`)"
            elif ok and stray:
                ok, outp = False, f"the file declares {stray[:6]} outside `{qn}`; helpers must be inside `namespace {qn}` (other files of `{lns}` are imported together with this one)"
            elif ok and differs and not any(q in doc_of(src, name) for q in differs):
                ok, outp = False, (f"the doc comment of `{name}` does not say how it differs from {', '.join(f'`{q}`' for q in differs)}: "
                                   "name that word in full and state the difference, or reply `REUSE <name>`")
            if ok:
                res.update(ok=True, repairs=rnd)
                return res
            msg = "The compiler reported:\n\n" + outp[:6000]
        res["repairs"] = rnd
        msgs = msgs + [{"role": "assistant", "content": text}, {"role": "user", "content": msg + "\n\nFix the file. Reply with the whole corrected file in one ```lean code block."}]
    drop()
    res["error"] = msg[:800]
    return res


def nearest_words(index, slot: str, query: str, n: int = NEAREST) -> list[str]:
    """The `n` words of `index` that fill `slot` whose name and documentation share the most words with `query`."""
    pool = [q for q, w in index.words.items() if SLOT_CLASS.get(slot) in w["slots"] and w["kind"] != "def" and q not in libindex.RETIRED]
    return sorted(pool, key=lambda q: (-staged.similar(query, q.split(".")[-1] + " " + index.words[q]["doc"]), q))[:n]


# MAT-READ-3m: the definer sees the index lines nearest to the word it is asked for, not the whole index
INDEX_LINES = 40


def nearest_index(lines: str, library, slot: str, query: str, n: int = INDEX_LINES) -> str:
    """At most `n` lines of the index `lines`: the words that fill `slot` (constants by their type's slots), nearest first by the
    3j similarity, each bringing the helper types (words that fill no slot) its definition mentions; a word whose line and helpers
    no longer fit is passed over. The slot's words are listed first, then the helper types, each part nearest first."""
    line = {x.split(" | ")[1]: x for x in lines.splitlines()}
    words, cls = library.words, SLOT_CLASS.get(slot)
    score = lambda q: (-staged.similar(query, q.split(".")[-1] + " " + words[q]["doc"]), q)

    def mentioned(q):
        found = (duplicates.resolve(q, t, words) for t in duplicates._IDENT.findall(words[q]["body"]))
        return [x for x in dict.fromkeys(found) if x and x != q]

    def fills(q):
        if words[q]["slots"]:
            return words[q]["slots"]
        if words[q]["kind"] in ("def", "abbrev"):                   # a constant (`def gapP : T := ...`) fills its type's slots
            t = re.search(r":\s*([\w.']+)\s*:=", words[q]["body"])
            x = t and duplicates.resolve(q, t.group(1), words)
            return words[x]["slots"] if x else set()
        return set()

    def helpers(q):
        out, todo = [], [q]
        while todo:
            for x in mentioned(todo.pop(0)):
                if x != q and x not in out and not words[x]["slots"] and words[x]["kind"] in ("structure", "inductive", "class", "abbrev"):
                    out.append(x); todo.append(x)
        return out

    own, extra = [], []
    for q in sorted((q for q in words if q in line and cls in fills(q)), key=score):
        need = [x for x in helpers(q) if x in line and x not in extra]
        if len(own) + len(extra) + 1 + len(need) > n:
            continue
        own.append(q)
        extra += need
        if len(own) + len(extra) == n:
            break
    return "\n".join(line[q] for q in own + sorted(extra, key=score))


def reuse_answer(text: str):
    """The word of a `REUSE <word>` reply (a line of its own, no Lean block), else None."""
    if "```lean" in text:
        return None
    m = re.search(r"^[\s`*]*REUSE\s+`?([\w.']+?)`?[.\s`*]*$", text, re.M)
    return m.group(1) if m else None


P6B_N = """Below, for each id, is a sentence (or a table row) from a paper, the paragraph or table around it, and a restatement of a
record written from the sentence. Judge whether the restatement says what the sentence says. The surrounding text may settle what the
sentence leaves open (the conditions, the method, what a symbol or a name stands for): a condition or method in the restatement that
the surrounding text supports is not a difference. verdict: "same" (same subject, quantity, value and unit, no extra claim), "different"
(a value, subject, quantity, direction of comparison or constant conflicts with the sentence or its surroundings, the value is not in
the sentence, or the restatement adds something the surroundings do not support), or "unclear".
Also set "vacuous" to true if the restatement is true by construction or says nothing about the paper's values. Reply with a JSON
list in a single ```json block: {"id": "...", "verdict": "same|different|unclear", "vacuous": false, "why": "<one line>"}.

%s"""


def unit_words(u: dict) -> str:
    """The unit as the paper writes it, in words, for the restatement of a record. (MAT-READ-2's S showed the scaled Lean expression,
    for example `U.eV (-2)` for a value written with two decimals, which the restating model read as 'eV^-2' or '10^-12 m'.)"""
    k = u.get("kind")
    if k == "eV":
        return "eV"
    if k == "eVPerAtom":
        return "eV per atom"
    if k == "bohrPerFormulaUnit":
        return "Bohr magneton per formula unit"
    dim = {a: b for a, b in (u.get("dim") or {}).items() if b}
    return f"in a unit of SI dimension {dim or 'none (dimensionless)'} equal to 10^{u.get('si_exp10', 0)} of the coherent SI unit"


def norm_label(x) -> str | None:
    s = re.sub(r"[\s_\-]+", " ", str(x or "").strip().lower())
    return s if s in LABELS else None


class ReaderNew(staged.Reader):
    def __init__(self, key, text, model, work, *, tag, lns, broad=False, frozen=False):
        """broad: MAT-READ-3b candidates (any number or comparison) and a stage 2 that does not end items;
        frozen (with broad): the layer is built, stage 2 may not add words."""
        super().__init__(key, text, model, work, tag=tag, numbered=True, verify=True)
        self.lns, self.broad, self.frozen = lns, broad, frozen
        self.cands = cand_mod.candidates_broad(self.parsed) if broad else cand_mod.candidates(self.parsed)
        self.p1 = P1B if broad else P1N
        self.p2 = (P2F if frozen else P2B) if broad else P2N
        self.proposals: dict[str, dict] = {}
        self.defined: set[str] = set()

    # ------------------------------------------------------------------------------------------------ cell names (MAT-READ-3p)
    def named_cell(self, cid: str) -> tuple[dict, str] | None:
        """(cell, table caption) for a cell of a LaTeX table, else None."""
        u = self.units.get(cid.rsplit("c", 1)[0])
        c = next((c for c in (u or {}).get("cells", []) if c["id"] == cid and "row" in c), None)
        if c is None:
            return None
        return c, next(t for t in self.parsed["tables"] if t["id"] == u["table"])["caption"]

    def cell_name(self, cid: str, caption: bool = False) -> str:
        """For a cell of a LaTeX table: `row: ... | column: ... | cell: "..."`, after the caption when asked; "" otherwise."""
        found = self.named_cell(cid)
        if found is None:
            return ""
        c, table_caption = found
        name = f"row: {c['row']} | column: {c['column']} | cell: \"{c['text']}\""
        if caption:
            name = f"caption: {table_caption[:300] or '(none)'}; {name}"
        return name

    # ------------------------------------------------------------------------------------------------ stage 1
    def _chunk_text(self, chunk, cmap):
        lines, cl = [], []
        for u in chunk:
            if u["kind"] == "row":
                lines.append(f"[{u['id']}] " + " | ".join(f"c{i}={c['text']}" for i, c in enumerate(u["cells"], 1)))
            else:
                lines.append(f"[{u['id']}] {u['text']}")
        for u in chunk:
            for c in cmap.get(u["id"], []):
                name = self.cell_name(c["id"], caption=True) if c["kind"] == "cell" else ""
                cl.append(f"{c['id']}: " + ("; ".join(v["text"] for v in c["values"]) or "(a comparison, no number)")
                          + (f" -- {name}" if name else ""))
        return "\n".join(lines), "\n".join(cl)

    def stage1(self):
        byunit = collections.defaultdict(list)
        for c in self.cands:
            byunit[c["unit"]].append(c)
        chunks = [ch for ch in paperparse.chunks(self.parsed) if any(u["id"] in byunit for u in ch)]
        jobs = [(ch, r) for ch in chunks for r in range(N_VOTES)]

        def one(job):
            ch, r = job
            units, cl = self._chunk_text(ch, byunit)
            return ch, r, self.m.json("s1", HAIKU, self.p1 % (units, cl))

        with ThreadPoolExecutor(4) as ex:
            res = list(ex.map(one, jobs))
        votes = {c["id"]: [None] * N_VOTES for c in self.cands}
        self.log["notes"] = []
        for ch, r, out in res:
            ids = {c["id"] for u in ch for c in byunit.get(u["id"], [])}
            if not isinstance(out, list):
                self.log["notes"].append("stage 1: unparseable reply for a chunk")
                continue
            for o in out:
                if isinstance(o, dict) and o.get("id") in ids and votes[o["id"]][r] is None:
                    votes[o["id"]][r] = norm_label(o.get("label"))
        self.votes = votes
        n = 0
        agree = [0, 0]
        stats = {"unanimous": 0, "majority": 0, "no majority": 0, "pairs_agree": 0, "pairs": 0, "votes_missing": 0}
        for c in self.cands:
            v = votes[c["id"]]
            stats["votes_missing"] += sum(x is None for x in v)
            got = [x for x in v if x]
            for i in range(N_VOTES):
                for j in range(i + 1, N_VOTES):
                    if v[i] and v[j]:
                        stats["pairs"] += 1; stats["pairs_agree"] += v[i] == v[j]
            top = collections.Counter(got).most_common(1)
            label = top[0][0] if top and top[0][1] >= 2 else None
            c["votes"], c["label"] = v, label
            stats["unanimous" if label and top[0][1] == 3 else "majority" if label else "no majority"] += 1
        self.log["stage1"] = stats
        self.log["labels"] = dict(collections.Counter(c["label"] or "no majority" for c in self.cands))
        for c in self.cands:
            base = {"unit": c["unit"], "quote": self.units[c["unit"]]["text"], "cand": c["id"], "values": c["values"],
                    "cells": [c["id"]] if c["kind"] == "cell" else [], "what": "", "status": None, "label": c["label"]}
            if c["label"] in ("data", "claim", "both"):
                kinds = ["data", "claim"] if c["label"] == "both" else [c["label"]]
                for k, kind in enumerate(kinds, 1):
                    self.items.append({**base, "id": f"{c['id']}.{k}", "kind": kind})
            else:
                reason = "no majority" if c["label"] is None else "out of scope"
                self.items.append({**base, "id": f"{c['id']}.1", "kind": "none", "status": reason,
                                   "notes": ["label " + (c["label"] or f"votes {c['votes']}")]})
        self.log["counts"]["candidates"] = len(self.cands)
        self.log["counts"]["values"] = sum(len(c["values"]) for c in self.cands)
        self.log["counts"]["items_stage1"] = len(self.items)

    # ------------------------------------------------------------------------------------------------ stage 2
    def item_block(self, items, with_unit=True):
        rows = []
        for it in items:
            cells = ""
            if it["cells"]:
                named = [self.cell_name(c, caption=True) for c in it["cells"]]
                cells = (" table cell " + "; ".join(named)) if all(named) else \
                    " cells: " + ", ".join(f"{c}={self._cell_text(c)!r}" for c in it["cells"])
            vals = " values: " + "; ".join(v["text"] for v in it["values"]) if it.get("values") else ""
            what = f" -- {it['what']}" if it.get("what") else ""
            rows.append(f"{it['id']} ({it['kind']}) [{it['unit']}] \"{it['quote'][:600]}\"{vals}{what}{cells}")
        return "\n".join(rows)

    def stage2(self):
        idx = self.work.index_lines()
        live = [it for it in self.items if it["status"] is None and "s2" not in it]
        pending = list(live)
        seen_new = {n["name"]: n for n in self.new_words}
        for rnd in range(2):
            for i in range(0, len(pending), 40):
                b = pending[i:i + 40]
                extra = ("\nNew words proposed so far for this paper (reuse these names instead of proposing the same thing again): "
                         + "; ".join(f"{n['name']} ({n['slot']}): {n['description']}"[:160] for n in seen_new.values())) if seen_new else ""
                blk = "\n".join(self.item_block([it]) + self._table_header(it) for it in b)
                out = self.m.json("s2", HAIKU, self.p2 % (extra, idx, blk))
                if not isinstance(out, list):
                    continue
                by = {it["id"]: it for it in b}
                for o in out:
                    if not isinstance(o, dict) or o.get("item") not in by:
                        continue
                    it = by[o["item"]]
                    if self.broad:       # stage 2 does not end items: its status is kept in a note, the words go on
                        if o.get("status") != "ok":
                            it.setdefault("notes", []).append(f"stage 2 said {str(o.get('status'))[:60]!r}, not applied")
                        o["status"] = "ok"
                    it["s2"] = o
                    it["what"] = str(o.get("what") or "")[:300]
                    for n in o.get("new") or []:
                        if isinstance(n, dict) and n.get("name") and lean_name(str(n["name"])) not in seen_new:
                            n = {k: n.get(k) for k in ("name", "slot", "description", "depends_on")}
                            n["name"] = lean_name(str(n["name"]))
                            n["depends_on"] = [lean_name(str(x)) for x in (n.get("depends_on") or [])]
                            seen_new[n["name"]] = n; self.new_words.append(n)
            pending = [it for it in live if "s2" not in it]
            if not pending:
                break
        for it in live:
            if "s2" not in it:
                it["omitted"] = "stage 2"
        self.log["counts"]["stage2_omitted"] = sum(1 for it in live if "s2" not in it)

    # ------------------------------------------------------------------------------------------------ stage 3 (layer)
    def propose(self):
        """Code: library names resolved, code search for new words, the rest become proposals for the layer."""
        words = self.work.words()
        names = set(words)
        short = {}
        for q in words:
            short.setdefault(q.split(".")[-1], []).append(q)

        def resolve(w):
            if not isinstance(w, str):
                return None
            if w == "PUnit" or w in names:
                return w
            return short[w][0] if len(short.get(w, [])) == 1 else None

        meta = {n["name"]: n for n in self.new_words}
        rename, search = {}, {"hits": 0, "unknown_names": 0}
        for n in meta.values():
            best, bs = None, 0.0
            for q, d in words.items():
                s = staged.similar(n["name"] + " " + (n["description"] or ""), q.split(".")[-1] + " " + d["doc"])
                if s > bs:
                    best, bs = q, s
            if best and bs >= 0.55:
                rename[n["name"]] = best; search["hits"] += 1

        def need(nm, slot, desc, it):
            pid = f"{self.key}|{nm}"
            p = self.proposals.setdefault(pid, {"pid": pid, "paper": self.key, "name": nm, "slot": slot, "description": desc, "depends_on": [], "sites": []})
            if it["id"] not in p["sites"]:
                p["sites"].append(it["id"])
            return "@" + pid

        for it in self.items:
            o = it.get("s2")
            if it["status"] is not None or not o or o.get("status") != "ok":
                continue
            w = o.get("words")
            if not isinstance(w, dict):
                o["words"] = w = {}
            for slot, x in list(w.items()):
                if self.frozen:
                    r = resolve(x)
                    if r is None:
                        search["unresolved"] = search.get("unresolved", 0) + 1
                    w[slot] = r or "none"
                    continue
                if isinstance(x, str) and x.startswith("new:"):
                    nm = lean_name(x[4:])
                    if nm in rename:
                        w[slot] = rename[nm]
                    else:
                        m = meta.get(nm, {})
                        w[slot] = need(nm, m.get("slot") or slot, m.get("description") or it["what"], it)
                        self.proposals[f"{self.key}|{nm}"]["depends_on"] = list(m.get("depends_on") or [])
                else:
                    r = resolve(x)
                    if r is None and x not in (None, ""):
                        search["unknown_names"] += 1
                        nm = lean_name(str(x).split(".")[-1])
                        w[slot] = need(nm, slot, f"{x}: " + it["what"], it)
                    elif r:
                        w[slot] = r
        self.log["search"] = search
        self.log["counts"]["words_missing"] = len(self.proposals)

    def apply_concepts(self, cmap: dict[str, str | None]):
        """cmap: proposal id -> qualified word of its concept, or None when the concept did not compile."""
        for it in self.items:
            o = it.get("s2")
            if it["status"] is not None or not o or o.get("status") != "ok":
                continue
            bad = False
            for slot, x in list((o.get("words") or {}).items()):
                if isinstance(x, str) and x.startswith("@"):
                    q = cmap.get(x[1:])
                    if q:
                        o["words"][slot] = q
                    else:
                        bad = True
            if bad:
                it["status"] = "word not definable"

    def adopt(self, layer: libindex.Work, lns: str):
        for f in sorted((layer.work / "Reading").iterdir()):
            if f.name.startswith(lns):
                link = self.work.work / "Reading" / f.name
                if not link.exists() and not link.is_symlink():
                    link.symlink_to(f)
        self.work.own = list(layer.own)

    # ------------------------------------------------------------------------------------------------ stage 4: records
    def stage4(self):
        """As staged.Reader.stage4, with the prompt P4N (an item lists its values)."""
        cand = [it for it in self.items if it["kind"] == "data" and it["status"] is None and (it.get("s2") or {}).get("status") == "ok"]
        for it in self.items:
            o = it.get("s2") or {}
            if it["status"] is None and o.get("status") not in (None, "ok"):
                it["status"] = str(o["status"])
        used = sorted({w for it in cand for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str)})
        slotmap = self.work.slot_map()
        slotnote = "\n".join(f"-- {w} fills the {slotmap[w]} slot" for w in used if w in slotmap)
        defs = self.work.definitions(used) + "\n\n" + slotnote
        for i in range(0, len(cand), 30):
            b = cand[i:i + 30]
            blk = "\n".join(self.item_block([it]) + self._table_header(it) for it in b)
            out = self.m.json("s4", self.model45, P4N % (defs + "\n\n-- words by name in this paper: " + ", ".join(used), blk))
            by = {it["id"]: it for it in b}
            for o in (out if isinstance(out, list) else []):
                if isinstance(o, dict) and o.get("item") in by:
                    by[o["item"]]["s4"] = o
        for it in cand:
            if "s4" not in it:
                it["omitted"] = "stage 4"
        self.items4 = cand
        self.build_records()

    def make_record(self, it, r, n):
        if isinstance(r, dict) and not isinstance(r.get("unit"), dict):      # a unit given as a bare word ("eV", "custom", "dimensionless")
            u = r.get("unit")
            r = {**r, "unit": {"kind": u.strip()} if isinstance(u, str) and u.strip() in ("eV", "eVPerAtom", "bohrPerFormulaUnit", "custom") else (
                {"kind": "custom", "dim": {}, "si_exp10": 0} if isinstance(u, str) and "less" in u.lower() else {})}
        rec = super().make_record(it, r, n)
        if rec:
            rec["cand"] = it["cand"]
            rec["unit_h"] = unit_words(r.get("unit") or {})
        return rec

    # ------------------------------------------------------------------------------------------------ stage 6
    def context(self, unit_id: str, quote: str) -> str:
        """What the judge is shown: the sentence with the paragraph around it, or the table around the row."""
        u = self.units.get(unit_id or "")
        if u and u["kind"] == "row":
            t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
            k = t["rows"].index(u["id"])
            rows = t["rows"][max(1, k - 6): k + 7]
            return (f"table row: [Table {t['label']}: {t['caption'][:300]}] header: {self.units[t['rows'][0]]['text']} ; row: {u['text']}\n"
                    f"    around it: rows " + " ; ".join(self.units[r]["text"] for r in rows)[:2500])
        if u and u.get("par"):
            sib = [x for x in self.parsed["units"] if x["kind"] == "sentence" and x.get("par") == u["par"]]
            k = next(i for i, x in enumerate(sib) if x["id"] == u["id"])
            around = " ".join(x["text"] for x in sib[max(0, k - 5): k + 6])
            return f"sentence: \"{u['text']}\"\n    paragraph around it: \"{around[:2500]}\""
        return f"sentence: \"{quote}\""

    def quote_of(self, unit_id, quote):
        return self.context(unit_id, quote)

    def judge(self, objs, show, quote, size=25):
        for i in range(0, len(objs), size):
            b = objs[i:i + size]
            ids = {f"X{k}": o for k, o in enumerate(b)}
            a = self.m.json("s6", HAIKU, staged.P6A % "\n".join(f"{k}: {show(o)}" for k, o in ids.items()))
            says = {x.get("id"): x.get("says", "") for x in (a if isinstance(a, list) else []) if isinstance(x, dict)}
            j = self.m.json("s6", SONNET, P6B_N % "\n".join(f"{k}: {quote(o)}\n    restatement: \"{says.get(k, '')}\"" for k, o in ids.items()))
            ver = {x.get("id"): x for x in (j if isinstance(j, list) else []) if isinstance(x, dict)}
            for k, o in ids.items():
                v = ver.get(k, {})
                o["says"], o["verdict"], o["vacuous"] = says.get(k, ""), v.get("verdict", "unclear"), bool(v.get("vacuous"))
                o["why"] = v.get("why", "")

    def stage6(self):
        for r in self.records:
            r["digits_ok"] = value_sig(r["v"]) in staged.digits_in(self.units[r["unit"]]["text"]) if r["unit"] in self.units else value_sig(r["v"]) in staged.digits_in(r["quote"])
            r["fields"] = (f"subject {r['exprs']['subject']} : {r['types']['S']}; property {r['exprs']['property']} : {r['types']['P']}; "
                           f"conditions {r['exprs']['conditions']}; method {r['exprs']['method']}; value {r['number']} {r['unit_h']}")
        self.judge(self.records, lambda r: r["fields"], lambda r: self.quote_of(r["unit"], r["quote"]))
        by = {it["id"]: it for it in self.items}
        solid = [c for c in self.claims if c.get("outcome")]
        for c in solid:
            c["quote"], c["unit"] = by[c["item"]]["quote"], by[c["item"]]["unit"]
            c["vacuous_code"] = not re.search(r"\br\d+_", c["stmt"] or "")
        self.judge(solid, lambda c: "Lean statement: " + (c["stmt"] or ""), lambda c: self.quote_of(c["unit"], c["quote"]))

    def ledger(self):
        """As staged.Reader.ledger; a status the model invented in stage 2 or 4 (not in the list) is a "failed check" with a note,
        so that the ledger closes (MAT-READ-2's S raised LedgerError on it)."""
        for it in self.items:
            s = it["status"]
            if s and not (s in ("record", "claim proved", "claim disproved", "claim open") or s in staged.REASONS or s.startswith("duplicate of")):
                it["status"] = "failed check"; it.setdefault("notes", []).append(f"invalid status {s!r} from the model")
        return super().ledger()

    def result(self) -> dict:
        r = super().result()
        r["cands"] = [{k: c[k] for k in ("id", "unit", "kind", "values", "votes", "label")} for c in self.cands]
        r["proposals"] = self.proposals
        return r


# ---------------------------------------------------------------------------------------------------- the layer
def group_and_define(proposals: list[dict], sites_of, m: llm.LLM, layer: libindex.Work, lns: str, core: str, workers: int = 6,
                     state=None, project=None) -> dict:
    """One Sonnet call groups the proposals into concepts; one Sonnet call per concept defines it (compiled, <= 3 repairs).
    `sites_of(pid)` -> [(paper, item id, quote, what, library words of the item)]. Returns the layer log."""
    log = {"proposals": len(proposals), "concepts": [], "grouping_fixes": []}
    if not proposals:
        return log
    byid = {p["pid"]: p for p in proposals}
    saved = json.loads(state.read_text()) if state is not None and state.exists() else {}   # resume: groups and the concepts already defined
    listing = "\n".join(f"{p['pid']} | slot {p['slot']} | {p['name']} | {str(p['description'])[:240]} | uses {len(p['sites'])}"
                        for p in proposals)
    out = saved["grouping"] if "grouping" in saved else m.json("s3g", SONNET, P3G % listing)
    saved["grouping"] = out
    groups, seen = [], set()
    for g in (out if isinstance(out, list) else []):
        mem = [x for x in (g.get("members") or []) if x in byid and x not in seen] if isinstance(g, dict) else []
        if mem:
            seen.update(mem)
            groups.append({"name": lean_name(str(g.get("concept") or byid[mem[0]]["name"])), "members": mem})
    for pid in byid:
        if pid not in seen:
            groups.append({"name": byid[pid]["name"], "members": [pid]})
            log["grouping_fixes"].append(pid)
    have = layer.words()
    taken = {q.split(".")[-1] for q in have}
    for g in groups:                                  # unique names, never a library word's
        g["same_name"] = [q for q in have if libindex.stem(q) == libindex.stem(g["name"]) and q not in libindex.RETIRED]
        base, k = g["name"], 1
        while g["name"] in taken:
            k += 1; g["name"] = f"{base}{k}"
        taken.add(g["name"])
        g["slot"] = collections.Counter(byid[p]["slot"] for p in g["members"]).most_common(1)[0][0]
    of = {p: g for g in groups for p in g["members"]}
    for g in groups:                                  # dependencies between concepts, from the papers' own depends_on
        deps = set()
        for pid in g["members"]:
            p = byid[pid]
            for d in p["depends_on"]:
                dp = f"{p['paper']}|{d}"
                if dp in of and of[dp] is not g:
                    deps.add(of[dp]["name"])
        g["deps"] = sorted(deps)
    by_name = {g["name"]: g for g in groups}
    done, levels, left = set(), [], list(groups)
    while left:
        ready = [g for g in left if all(d in done or d not in by_name for d in g["deps"])]
        if not ready:                                 # a cycle: break it by ignoring the dependencies of what is left
            ready = left
            for g in left:
                g["deps"] = [d for d in g["deps"] if d in done]
        levels.append(ready)
        done |= {g["name"] for g in ready}
        left = [g for g in left if g not in ready]
    mods = {}
    index = layer.index_lines(members=True)                                           # as it stands before this pass defines anything
    library = duplicates.Index([(x, layer.text(x)) for x in layer.modules()])          # as it stands before this pass defines anything
    saved.setdefault("done", {})
    if project is not None:
        project(len([g for g in groups if g["name"] not in saved["done"]]), len(groups))     # may raise to stop before any definition call
    import threading
    slock = threading.Lock()

    def define(g, k):
        qn = f"{lns}.{g['name']}"
        if g["name"] in saved["done"]:                    # checkpointed: rebuild the file, no model call
            res = saved["done"][g["name"]]
            if res.get("reuse"):
                return res
            if res.get("ok"):
                ok, _ = layer.build(res["module"], res["src"])
                if ok:
                    return res
            saved["done"].pop(g["name"], None)
        sites = []
        for pid in g["members"]:
            sites += sites_of(pid)
        descs = "\n".join(f"- ({byid[p]['paper']}, as {byid[p]['name']}) {byid[p]['description']}" for p in g["members"])
        stext = site_lines(sites)
        used = sorted({w for s in sites for w in s[4]})
        earlier = "\n\n".join(f"-- import Reading.{mods[d]['module']}\n{mods[d]['src']}" for d in g["deps"] if d in mods and mods[d].get("ok"))
        query = g["name"] + " " + " ".join(str(byid[p]["description"]) for p in g["members"])
        # MAT-READ-4d: an existing word of the same name (and slot) is shown, and reused unless the new word says how it differs
        same = [q for q in g.get("same_name", []) if q in library.words and SLOT_CLASS.get(g["slot"]) in library.words[q]["slots"]]
        near = list(dict.fromkeys(same + nearest_words(library, g["slot"], query)))
        listed = "\n".join(f"- {q}: {library.words[q]['doc'][:600] or '(no documentation)'}" for q in near)
        clash = COLLIDE % "\n".join(f"- {q}: {library.words[q]['doc'][:600] or '(no documentation)'}" for q in same) if same else ""
        prompt = P3C % {"nearest": (NEAR % listed if near else "") + clash, "or_reuse": ", or with the `REUSE` line only" if near else "",
                        "name": g["name"], "ns": lns, "slot": g["slot"], "descs": descs, "sites": stext, "core": core, "index": nearest_index(index, library, g["slot"], query),
                        "words": layer.definitions(used, cap=24000), "earlier": earlier or "(none)"}
        mod = f"{lns}C{k}"
        res = {"concept": g["name"], "module": mod, "qname": qn, "members": g["members"], "slot": g["slot"], "deps": g["deps"],
               "sites": len(sites), "ok": False, "repairs": 0, "nearest": near}
        res.update(define_word(m, layer, mod, lns, g["name"], prompt, near, library, differs=same))
        if g.get("same_name"):
            res["collision"] = {"with": same or g["same_name"], "shown": bool(same),
                                "outcome": "reuse" if res.get("reuse") else "not defined" if not res["ok"] else "differs" if same else "other slot: renamed",
                                "answer": res.get("reuse") or (doc_of(res.get("src") or "", g["name"]) if res["ok"] else "")}
            print("COLLISION", g["name"], "with", ", ".join(res["collision"]["with"]), "->", res["collision"]["outcome"], flush=True)
        checkpoint(g, res)
        if res.get("reuse"):
            print("REUSE", g["name"], "->", res["reuse"], flush=True)
        return res

    def checkpoint(g, res):
        if state is not None:
            with slock:
                saved["done"][g["name"]] = res
                state.write_text(json.dumps(saved, ensure_ascii=False))

    if state is not None:
        state.write_text(json.dumps(saved, ensure_ascii=False))
    k = 0
    for lv in levels:
        jobs = []
        for g in lv:
            k += 1
            jobs.append((g, k))
        with ThreadPoolExecutor(workers) as ex:
            results = list(ex.map(lambda j: define(*j), jobs))
        pending = {r["module"] for r in results if r.get("ok") and not r.get("reuse")}
        for (g, kk), r in zip(jobs, results):
            if r.get("ok") and not r.get("reuse"):      # in job order, so a word can duplicate an earlier one of this level
                duplicates.record_duplicate(layer, r, pending)
                checkpoint(g, r)
                pending.discard(r["module"])
            mods[g["name"]] = r
            log["concepts"].append(r)
    log["duplicates"] = [{"new": c["qname"], "of": c["duplicate_of"]} for c in log["concepts"] if c.get("duplicate_of")]
    log["reuses"] = [{"concept": c["concept"], "slot": c["slot"], "word": c["reuse"], "members": c["members"], "sites": c["sites"],
                      "nearest": c["nearest"]} for c in log["concepts"] if c.get("reuse")]
    log["defined"] = sum(r["ok"] and not r.get("reuse") for r in mods.values())
    log["collisions"] = [{"concept": c["concept"], **c["collision"]} for c in log["concepts"] if c.get("collision")]
    return log

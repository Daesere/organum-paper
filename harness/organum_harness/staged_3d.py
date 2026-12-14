"""MAT-READ-3d: the staged reader of 3c with the number as the unit.

 1  every number of a candidate the stage-1 majority labels data or both is its own item (one per number, not per sentence);
    3c's stage-1 labels are reused
 2  every number ends as exactly one of: a record; a condition of a record (a number that qualifies another number of the paper,
    written into that record's conditions, checked by code); out of scope with a reason; or a loss reason. No number is skipped.
    The ledger counts numbers
 3  stage 2 chooses the words of each number with the paragraph (or table) around it and the paper's methods section; where no
    word fits it proposes one (no "none"); the proposals go to one synchronised definition pass; there is no second pass
 4  stage 4 sees, per number, its own slot words and unit word, the context, the methods section and the numbers that qualify it;
    a number with a word that did not compile ends alone
 5  each record is compiled on its own; a failing record never removes another; repairs only the failing ones
 6  the stage-6 unit check flags a unit only when the text writes a different one; no unit written passes with a note
 7  table cells whose text looks like a value with citation numbers glued on are counted (not split)
Models see text built here only.
"""
from __future__ import annotations

import collections
import hashlib
import json
import os
import re
import threading
from concurrent.futures import ThreadPoolExecutor

from . import candidates, duplicates, libindex, llm, paperparse, staged, staged_3c, staged_new
from .llm import HAIKU, SONNET
from .staged import MAX_ROUNDS, lean_name, num_parts, value_sig

KEPT = ("record", "condition of record")
SITE_CAP = 1500                # characters of a use site's paragraph or table shown to the definer
# Lean processes at once, over all reads of the round (each loads Mathlib): ORG3D_JOBS, default 4
_JOBS = threading.BoundedSemaphore(int(os.environ.get("ORG3D_JOBS", "4")))


def check_one(work, src):
    with _JOBS:
        return work.check(src)
NO_UNIT = "no unit stated"                          # stage 2 gave the unit "unstated": the number is not written
STATUSES = ("record", "condition of record", "condition of lost record", "end of range of record", "end of range of lost record", "claim proved", "claim disproved", "claim open", NO_UNIT)

P2D = """You are choosing the library words for every number of a materials-science paper, before each number is written as a Lean
observation. Every number listed below must end in exactly one way; none is skipped.

An observation has four typed slots: subject (what the value is about), property (which quantity), conditions (what the value
depends on) and method (how it was obtained), plus a unit. A word is a type that fills a slot or a named value of such a type. The
library index below has one line per word: module | name | kind [fills slot] | type | documentation.

For each number give its `role`:
- "observation": the number is a value of a property of a material or system (measured, computed, a summary statistic, or copied
  from cited work). It will become a record.
- "condition": the number is a setting or condition under which ANOTHER listed number holds (a temperature, pressure, field, cutoff,
  threshold, composition or size of the system the other value is for). Give `of`: the id of the listed number it qualifies. It will be
  written into that number's conditions.
- "not a value": the number is a reference, figure, table, equation or section number, a year, a count of papers, or part of a name
  or formula (the 2 of MoS2). Give `why`.
For an observation give `words`: per slot, a qualified index name (for example "Hasnip2014.Crystal"), "PUnit" only if the paper says
nothing about the slot, or "new:<CamelCaseName>" when no index word means the same thing. REUSE FIRST: an index word that means the
same thing, whatever its name. Never give "none". For every new word give an entry in `new`: its name, slot
(subject|property|conditions|method), a one-sentence description with the fields or constructors it needs, and `depends_on`, the
names of other new words it is built from.

The property is the quantity the number is, as the paper reports it: what was measured or computed, not a quantity it is later used to estimate or compare with; how it was obtained goes in method. When several index words fit, take the most specific one whose documentation matches, and list the other fitting words in `alternatives`.

Give the unit: an available unit word below when it is exactly the unit the text states
for this number (in the sentence, or the table header or caption), else "new:<CamelCaseName>" with its `symbol` as written; a number
takes Dimensionless only when the text says it is a ratio, count or other pure number; if no unit is stated anywhere, give unit
"unstated".

Unit words (name | symbols):
%s

The paper's methods section (first part):
<methods>
%s
</methods>

Reply with one JSON list in a single ```json block, one object per number, every number exactly once:
{"item": "S12.v1", "role": "observation|condition|not a value", "of": "<id, for a condition>", "why": "<for not a value>",
 "what": "<short plain description of what the number is>", "words": {"subject": "...", "property": "...", "conditions": "...", "method": "..."},
 "unit": "<unit word or new:Name>", "symbol": "<unit as written, empty for a pure number>",
 "new": [{"name": "...", "slot": "...", "description": "...", "depends_on": []}], "alternatives": []}
""" + llm.CUT + """%s

<index>
%s
</index>

<numbers>
%s
</numbers>"""

P4D = """You are writing observations of a materials-science paper into the fixed slots of the library: one record per number below.

Each number comes with its own words (one per slot) and its unit word, chosen before. A record has: `types`, the Lean type of each
slot as a qualified name (S subject, P property, C conditions, M method), normally the number's own words; `subject`, `conditions`,
`method` and `property`, Lean expressions of those types (use `⟨⟩` for a type with no fields; a structure with fields is written
`{ field := ... }` or `⟨...⟩` as its definition shows); `unit`: {"word": "<the number's unit word, or another from the unit words
below if that one is wrong>"}; and `obs_kind`: measurement | simulation | summary | copy. Code copies the number itself. Where
numbers qualify a number ("qualified by"), write them into its conditions. The context, the table header and caption and the methods
section say what the sentence leaves open (the material, the method, the conditions). Give "status": "ok" with the record, or a
reason only when no record can be written: "figure only" (the value is only read from a figure), "word not definable" (one of the
number's words cannot express it: say why in `why`), "out of scope" (say why in `why`). Do not skip a number.

Reply with one JSON list in a single ```json block, one object per number:
{"item": "S12.v1", "status": "ok", "types": {"S": "...", "P": "...", "C": "...", "M": "..."}, "subject": "...", "property": "⟨⟩",
 "conditions": "...", "method": "...", "unit": {"word": "..."}, "obs_kind": "simulation", "why": ""}

Unit words (name | symbols):
%s

The paper's methods section (first part):
<methods>
%s
</methods>
""" + llm.CUT + """Definitions of the words in use (Lean):
<definitions>
%s
</definitions>

<numbers>
%s
</numbers>"""

P4D_FIX = """The record you wrote for each number below did not compile. For each, here is the number, what you wrote and the compiler's
messages. Use only the names the definitions below declare, written in full. Reply with the corrected objects in the same JSON format,
only for these numbers. If a record cannot be made to compile, give the number "status": "no compile" and say why in `why`.

Definitions of the words in use (Lean):
<definitions>
%s
</definitions>

%s"""

P4D_FIX_OLD = """The record you wrote for each number below did not compile. For each, here is the number, what you wrote and the compiler's
messages. Reply with the corrected objects in the same JSON format, only for these numbers. If a record cannot be made to compile,
give the number "status": "no compile" and say why in `why`.

%s"""


# ------------------------------------------------------------------------------------------------ widening (MAT-READ-3l)
_GENERIC = {"Subject", "Property", "Conditions", "Method"}


def why_word(why: str, words: dict) -> tuple | None:
    """(slot, word) of the number's own slot word that the writer's `why` names first (its full name, or its last component), else None."""
    best = None
    for slot in ("subject", "property", "conditions", "method"):
        w = words.get(slot)
        if not isinstance(w, str) or w == "PUnit" or w.startswith("@"):
            continue
        short = w.split(".")[-1]
        pat = re.escape(w) + r"(?![\w'])" + ("" if short in _GENERIC else r"|(?<![\w.'])" + re.escape(short) + r"(?![\w'])")
        m = re.search(pat, why or "")
        if m and (best is None or m.start() < best[0]):
            best = (m.start(), slot, w)
    return best[1:] if best else None


WIDEN = ("Define a widened word of `%(word)s` (the %(slot)s slot): a new name, the same slot; build it on `%(word)s` where it can be. "
         "Its records could not be written; the writer said why:\n%(whys)s")


def writer_gave_up(it) -> bool:
    return it["status"] is None and (it.get("s4") or {}).get("status") == "word not definable"


def widen(readers, m: llm.LLM, layer: libindex.Work, lns: str, core: str, adopt, workers: int = 6, state=None) -> dict:
    """Once per run, after the records are written and before they are compiled: the numbers the writer gave up as "word not
    definable" with a `why` naming one of their words are grouped by word; one definer call per word defines a widened word; those
    numbers are written once more with it. `readers`: all reads of the run; `adopt(reader, layer)` links the new files."""
    log = {"writer_gave_up": 0, "no_word_named": [], "words": []}
    groups: dict[str, dict] = {}
    for r in readers:
        for it in r.items4:
            if not writer_gave_up(it):
                continue
            log["writer_gave_up"] += 1
            why = str(it["s4"].get("why") or "")
            hit = why_word(why, it["s2"].get("words") or {})
            if not hit:
                log["no_word_named"].append({"read": f"{r.key}/{r.run}", "item": it["id"], "why": why})
                continue
            g = groups.setdefault(hit[1], {"slot": hit[0], "sites": []})
            g["sites"].append((r, it, hit[0], why))
    if not groups:
        return log
    saved = json.loads(state.read_text()) if state is not None and state.exists() else {}
    index, table = layer.index_lines(members=True), readers[0]
    for r in readers:
        adopt(r, layer)
    table._defs = None
    library = duplicates.Index([(x, layer.text(x)) for x in layer.modules()])
    taken = {q.split(".")[-1] for q in layer.words()}
    jobs = []
    for k, (word, g) in enumerate(sorted(groups.items()), 1):
        name, n = word.split(".")[-1] + "Wide", 1
        while name in taken:
            n += 1; name = word.split(".")[-1] + f"Wide{n}"
        taken.add(name)
        jobs.append((k, word, g, name, table.defs_text([word], cap=24000)))
    lock = threading.Lock()

    def one(job):
        k, word, g, name, text = job
        mod = f"{lns}W{k}"
        res = {"word": word, "slot": g["slot"], "new": f"{lns}.{name}", "module": mod, "numbers": [f"{r.key}/{r.run} {it['id']}" for r, it, _, _ in g["sites"]]}
        old = saved.get(word)
        if old and old.get("ok") and old.get("new") == res["new"] and layer.build(mod, old["src"])[0]:
            return old
        sites = [(f"{r.key}/{r.run}", it["id"], it["quote"], it["what"], [], r.site_context(it["unit"])) for r, it, _, _ in g["sites"]]
        whys = "\n".join(f"- [{r.key}/{r.run} {it['id']}] {why}" for r, it, _, why in g["sites"][:80])
        prompt = staged_new.P3C % {"nearest": "", "or_reuse": "", "name": name, "ns": lns, "slot": g["slot"], "core": core,
                                   "index": staged_new.nearest_index(index, library, g["slot"],
                                                                     word.split(".")[-1] + " " + " ".join(why for _, _, _, why in g["sites"])),
                                   "descs": WIDEN % {"word": word, "slot": g["slot"], "whys": whys}, "sites": staged_new.site_lines(sites),
                                   "words": text, "earlier": "(none)"}
        res.update(staged_new.define_word(m, layer, mod, lns, name, prompt))
        if state is not None:
            with lock:
                saved[word] = res
                state.write_text(json.dumps(saved, ensure_ascii=False))
        print("WIDEN", word, "->", res["new"] if res["ok"] else "did not compile", f"({len(g['sites'])} numbers)", flush=True)
        return res

    with ThreadPoolExecutor(workers) as ex:
        log["words"] = list(ex.map(one, jobs))
    newof = {x["word"]: x["new"] for x in log["words"] if x["ok"]}
    again = collections.defaultdict(set)
    for word, g in groups.items():
        for r, it, slot, why in g["sites"]:
            if word not in newof:
                continue
            it["s4_first"] = dict(it.pop("s4"), why=why)
            it["widened"] = {"slot": slot, "old": word, "new": newof[word]}
            it["s2"]["words"][slot] = newof[word]
            again[id(r)].add(it["id"])
    for r in readers:
        adopt(r, layer)
        r._defs = None
    with ThreadPoolExecutor(4) as ex:
        list(ex.map(lambda r: r.write_records(only=again[id(r)]), [r for r in readers if again[id(r)]]))
    for word, g in groups.items():            # a number the rewrite left out keeps the writer's first answer
        for r, it, slot, _ in g["sites"]:
            if "s4_first" in it and "s4" not in it:
                it["s4"] = it["s4_first"]
                it.pop("omitted", None)
    return log


# ORG3D_DEFS=old: the ablation arm, definitions shown as in a98e720 (the named words only, no helper types, no full-name header)
# and none in the repair prompt. The default (anything else) is the new rendering.


def old_defs() -> bool:
    return os.environ.get("ORG3D_DEFS") == "old"


_METHODS_HEAD = re.compile(r"method|computational|calculation|experimental|simulation|theory|details", re.I)
_GLUED = re.compile(r"^[-−–+]?\d+\.\d+(?:\d+,)+\d*,?$|^[-−–+]?\d+\.\d{4,},$")


def methods_text(text: str, cap: int = 1500) -> str:
    """The first `cap` characters after the first heading that names the methods (method, computational, ...), else ''."""
    lines = paperparse.clean(text).split("\n")
    for i, ln in enumerate(lines):
        if (paperparse._HEAD.match(ln) or paperparse._CAPS.match(ln)) and len(ln.strip()) < 80 and _METHODS_HEAD.search(ln):
            body = " ".join(x.strip() for x in lines[i + 1:] if x.strip())
            return body[:cap]
    return ""


def glued_cells(parsed: dict) -> list[str]:
    """Cells whose text looks like a value with citation numbers glued on (1.10159,160, or 5.80151,): counted, never split."""
    return [c["id"] for u in parsed["units"] if u["kind"] == "row" for c in u["cells"] if _GLUED.match(c["text"].strip())]


def reference_count(text: str) -> int:
    """Entries of the reference list, 0 when none is found. Entries start [n], n. or (bare, as in these papers) n and an author
    initial ("196 G. Kresse ..."). The list starts at a References heading in the last 60%; with no heading, the last 40% is scanned."""
    t = paperparse.clean(text)
    start = None
    for m in paperparse._REFS.finditer(t):
        start = m.start()
        if start > len(t) * 0.4:
            break
    if start is None or start <= len(t) * 0.4:
        start = int(len(t) * 0.6)
    tail = t[start:]
    for pat in (r"^\s*\[?(\d{1,4})[\].]\s", r"^\s*(\d{1,3})\s+[A-Z]\.\s"):
        nums = [int(x) for x in re.findall(pat, tail, re.M)]
        if len(nums) >= 10:
            return max(nums)
    return 0


def unglue(parsed: dict, cands: list[dict], nref: int) -> list[dict]:
    """Split a citation number glued to a table value where code can show it: the table's numeric cells mostly (>= 60%) share d
    decimals, the cell has 2 or 3 more digits (one extra digit is kept: 0.275 in a 2-decimal table is a value as often as a glued 5), and those digits are a reference number of the paper (1..nref). Returns the splits."""
    if nref <= 0:
        return []
    out = []
    cell_t = {c["id"]: c["text"] for u in parsed["units"] if u["kind"] == "row" for c in u["cells"]}
    by_table = collections.defaultdict(list)
    for c in cands:
        if c["kind"] == "cell":
            by_table[re.sub(r"r\d+c\d+$", "", c["id"])].append(c)
    for tid, cs in by_table.items():
        decs = collections.Counter(len(m.group(1)) for c in cs for m in [re.match(r"^[-−–+]?\d+\.(\d+)", cell_t[c["id"]].strip())] if m)
        if not decs:
            continue
        d, k = decs.most_common(1)[0]
        if k < 0.6 * sum(decs.values()):
            continue
        for c in cs:
            m = re.match(r"^([-−–+]?\d+\.\d{%d})(\d{2,3}),?$" % d, cell_t[c["id"]].strip())
            if m and 1 <= int(m.group(2)) <= nref and c["values"]:
                v = c["values"][0]
                c["values"] = [{"text": m.group(1), "num": m.group(1), "sig": candidates._sig(m.group(1)), "glued": v["text"]}]
                out.append({"cell": c["id"], "written": v["text"], "value": m.group(1), "reference": int(m.group(2))})
    return out


def shown(expr: str, word: str) -> str:
    """MAT-READ-4b2: a slot's value as the restating model reads it: the word's qualified name, then its fields where it has any.
    A field-less word's value is written `⟨⟩`, which hid the word (W3c.MGGACFunctional read as "no method")."""
    e = re.sub(r"(?<=\{)\s*[\w']+ := ⟨⟩,|,\s*[\w']+ := ⟨⟩(?=\s*[,}])", "", str(expr).strip())
    e = re.sub(r"\{\s*[\w']+ := ⟨⟩\s*\}", "{}", e).strip()
    if word == "PUnit":                      # MAT-READ-4c: no word for the slot
        return "none"
    if e in ("", "⟨⟩", "{}", "{ }", "()", "PUnit.unit"):
        return word
    if e == word or e.startswith((word + " ", word + ".")):
        return e
    return word + e if e.startswith(".") else f"{word} {e}"


def digits_of(expr: str) -> set[str]:
    return staged.digits_in(expr or "")


# MAT-READ-5b's two rules for the block reader's stage 2 (4b on), on by default since 5c; 3d's own per-number stage 2 (P2D) has neither
FILL = ("Subject is required: every value is about something; give the most specific word the text supports. Conditions: give only "
        "conditions the text states for this value; never infer defaults; if none are stated, none. Method: give how the value was "
        "obtained whenever the text or its block says it; for a value copied from cited work, the method word for 'as reported in the "
        "source'; none only if the paper says nothing about how it was obtained.")
FILL_ANCHOR = "\nThe property is the quantity the number is, as the paper reports it:"

# the method names code looks for in a paragraph: one entry per method. Generic words (DFT, ab initio, meta-GGA) are not names.
NAMED = [r"LDA|LSDA", r"PBE", r"PBEsol", r"TPSS", r"revTPSS", r"TM", r"SCAN", r"MGGAC", r"rMGGAC", r"BLOC", r"HSE(?:06)?", r"PBE0",
         r"GW", r"mBJ", r"OEPx?",
         r"(?i:(?:magneto[- ]?)?reflectance)", r"(?i:(?:magneto[- ]?)?transmi(?:ssion|ttance))",
         r"(?i:(?:magneto[- ]?)?photoluminescence)|(?:magneto[- ]?)?PL", r"(?i:Kerr)", r"(?i:Faraday rotation)", r"MCD|(?i:circular dichroism)",
         r"MOKE", r"(?i:pump[- ]probe)", r"(?i:quantum beats)", r"(?i:Raman)", r"(?i:hole burning)",
         r"(?i:perturbation theory)", r"k ?[·.⋅] ?p", r"(?i:atomic picture)", r"(?i:Wannier)"]
MEASURED = r"(?i:\b(?:experiments?|experimental|experimentally|measured)\b)"       # counts only beside a computed method's name
N_COMPUTED = 15                                                                    # the first entries of NAMED are computed methods


def methods_named(text: str) -> list[str]:
    """The distinct methods a paragraph names (the matched text of each)."""
    hits = [(i, m.group(0)) for i, p in enumerate(NAMED) for m in [re.search(r"(?<![\w-])(?:" + p + r")(?![\w])", text)] if m]
    out = [h for _, h in hits]
    measured = re.search(MEASURED, text)
    if measured and any(i < N_COMPUTED for i, _ in hits):
        out.append(measured.group(0))
    return out


class Reader3d(staged_3c.Reader3c):
    """One read of one paper. `labels`: {candidate id: {"label", "votes"}} from 3c's read of the same run."""

    members = True          # stage 2's index lines show each word's fields or constructors (False: 3k's lines, for MAT-READ-3m)
    # MAT-READ-3r: with index_n, a call shows only the union of the index_n index lines nearest each of its numbers in each slot,
    # and takes numbers while the prompt stays under batch_tokens (estimated) and batch_items; None: the whole index, 40 numbers
    index_n: int | None = None
    fill = True             # MAT-READ-5c: the block prompt carries FILL
    own_method = True       # MAT-READ-5c: a prose block whose paragraph names more than one method sets no block method
    judge_path = None           # MAT-READ-4b2: a pathlib.Path where the restatements and verdicts are saved after every call
    batch_tokens: int | None = None
    batch_items = 40
    CHARS_PER_TOKEN = 3.0
    defs_limit = 30000          # MAT-READ-5f: a stage-4 call whose definitions are longer is split; nothing is cut

    def __init__(self, key, text, model, work, *, tag, run, known: dict, labels: dict, latex: dict | None = None):
        """`latex`: latexparse's parsed paper (MAT-READ-3p), read in place of the PDF text; None keeps the PDF path."""
        super().__init__(key, text, model, work, tag=tag, run=run, known=known)
        if latex is not None:
            self.use_latex(latex)
        self.m.call = type(self.m).call.__get__(self.m)          # no missing-word line in stage 5 (3c's wrapper is not used)
        self.methods = methods_text(text) if latex is None else latex["methods"]
        self.glued = glued_cells(self.parsed)                   # cells the parser left out (a trailing comma): counted only
        self.unglued = unglue(self.parsed, self.cands, reference_count(text)) if latex is None else []
        self.word_proposals: dict[str, dict] = {}
        self.unit_proposals = {}
        miss = 0
        for c in self.cands:
            lab = labels.get(c["id"])
            if lab is None:
                miss += 1
            c["label"] = (lab or {}).get("label")
            c["votes"] = (lab or {}).get("votes")
        self.log["labels_missing"] = miss
        self.log["methods_chars"] = len(self.methods)
        self.log["glued_cells"] = self.glued
        self.log["unglued"] = self.unglued
        self.items = []
        for c in self.cands:
            base = {"unit": c["unit"], "quote": self.units[c["unit"]]["text"], "cand": c["id"], "cells": [c["id"]] if c["kind"] == "cell" else [],
                    "what": "", "status": None, "label": c["label"]}
            if c["label"] in ("data", "both"):
                for j, v in enumerate(c["values"], 1):
                    self.items.append({**base, "id": f"{c['id']}.v{j}", "kind": "data", "values": [v], "vi": j})
                if not c["values"]:
                    self.items.append({**base, "id": f"{c['id']}.v0", "kind": "data", "values": [], "vi": 0, "status": "no value stated",
                                       "notes": ["labelled data, no number in it"]})
            if c["label"] in ("claim", "both"):
                self.items.append({**base, "id": f"{c['id']}.c", "kind": "claim", "values": c["values"]})
            if c["label"] not in ("data", "both", "claim"):
                reason = "no majority" if c["label"] is None else "out of scope"
                for j, v in enumerate(c["values"] or [None], 1):
                    self.items.append({**base, "id": f"{c['id']}.v{j}", "kind": "none", "values": [v] if v else [], "vi": j, "status": reason,
                                       "notes": ["label " + str(c["label"] or f"votes {c['votes']}")]})
        self.log["counts"]["numbers"] = sum(1 for it in self.items if it["kind"] == "data")
        self.log["counts"]["claims"] = sum(1 for it in self.items if it["kind"] == "claim")

    def use_latex(self, latex: dict):
        self.parsed = latex
        self.units = {u["id"]: u for u in latex["units"]}
        self.cands = candidates.candidates_broad(latex)

    # ------------------------------------------------------------------------------------------------ helpers
    def by_id(self):
        return {it["id"]: it for it in self.items}

    def unit_context(self, uid: str) -> str:
        u = self.units[uid]
        ctx = self.context(uid, u["text"])
        if u["kind"] == "row":
            t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
            if t.get("noheader"):
                ctx += "\n    (the parser found no header row for this table)"
        return ctx

    def site_context(self, uid: str, cap: int = SITE_CAP) -> str:
        """The paragraph, or the table (caption, header, rows), of a use site, at most `cap` characters; a longer one is cut to the
        part around the site's own sentence or row."""
        u = self.units.get(uid)
        if not u:
            return ""
        if u["kind"] == "row":
            t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
            head = f"table {t['label']}: {(t.get('caption') or '')[:300]}\nheader: {self.units[t['rows'][0]]['text']}"[:cap]
            parts, own = [self.units[r]["text"] for r in t["rows"][1:]], max(0, t["rows"].index(u["id"]) - 1)
            join = "\n"
        else:
            head = "paragraph:"
            sib = [x for x in self.parsed["units"] if x["kind"] == "sentence" and u.get("par") and x.get("par") == u["par"]] or [u]
            parts, own = [x["text"] for x in sib], next(i for i, x in enumerate(sib) if x["id"] == u["id"])
            join = " "
        lo = hi = own
        size = len(head) + 1 + (len(parts[own]) if parts else 0)
        while parts and (lo > 0 or hi < len(parts) - 1):              # grow both ways while the next part fits
            grown = False
            if lo > 0 and size + len(parts[lo - 1]) + 1 <= cap:
                lo -= 1; size += len(parts[lo]) + 1; grown = True
            if hi < len(parts) - 1 and size + len(parts[hi + 1]) + 1 <= cap:
                hi += 1; size += len(parts[hi]) + 1; grown = True
            if not grown:
                break
        return (head + "\n" + join.join(parts[lo:hi + 1]))[:cap]

    def number_line(self, it) -> str:
        v = it["values"][0]
        where = f" (cell {it['cells'][0]})" if it["cells"] else ""
        name = self.table_name(it)
        return f"  {it['id']}: \"{v['text']}\"{where}" + (f" -- {name}" if name else "")

    def table_name(self, it) -> str:
        """A LaTeX table item's cell name with the unit its row label, column header or caption writes (empty if none); else ""."""
        if not it["cells"]:
            return ""
        name = self.cell_name(it["cells"][0])
        if not name:
            return ""
        return f"{name} | unit: {staged_3c.cell_label_unit(*self.named_cell(it['cells'][0])) or ''}"

    def blocks(self, items):
        """Items grouped by their sentence or row, in reading order: [(unit id, [items])]."""
        g = collections.OrderedDict()
        for it in items:
            g.setdefault(it["unit"], []).append(it)
        return list(g.items())

    def batches(self, items, size=40):
        out, cur = [], []
        for uid, its in self.blocks(items):
            for k in range(0, len(its), size):
                part = its[k:k + size]
                if cur and len(cur) + len(part) > size:
                    out.append(cur); cur = []
                cur += part
        if cur:
            out.append(cur)
        return out

    # ------------------------------------------------------------------------------------------------ the block run's two rules
    def filled(self, head: str) -> str:
        """A block prompt's constant part, with the fill rules when on."""
        if not self.fill:
            return head
        assert head.count(FILL_ANCHOR) == 1
        return head.replace(FILL_ANCHOR, "\n" + FILL + "\n" + FILL_ANCHOR)

    def paragraph(self, base: str) -> str:
        """The text of a prose block's paragraph ("" for a table). block_id is the block reader's (4a)."""
        return " ".join(u["text"] for u in self.parsed["units"] if u["kind"] != "row" and self.block_id(u["id"]) == base)

    def several_methods(self, bid: str) -> list[str]:
        """The methods a block's paragraph names, when more than one (a sub-block's id starts with its paragraph's)."""
        base = re.sub(r"(?<=\d)(\.\w+|[a-z])$", "", str(bid))
        found = methods_named(self.paragraph(base))
        return found if len(found) > 1 else []

    def without_method(self, block: dict) -> dict:
        if not self.own_method or not self.several_methods(block.get("block")):
            return block
        return {k: v for k, v in block.items() if k != "method"}

    # ------------------------------------------------------------------------------------------------ stage 2
    def slot_query(self, it, slot: str) -> str:
        """What a number's index lines are chosen by, before stage 2 has described it: its cell name, its sentence or row, the
        table caption; for the method slot the methods section too."""
        u = self.units[it["unit"]]
        parts = [self.table_name(it), it["quote"], self._caption_of(it["unit"])]
        if u["kind"] != "row" and u.get("par"):
            parts.append(self.site_context(it["unit"], cap=600))
        if slot == "method":
            parts.append(self.methods)
        return " ".join(parts)

    def index_for(self, items, idx: str) -> str:
        """The index shown to one stage-2 call: the whole of `idx`, or with index_n the union of the numbers' nearest lines, in the
        index's own order (3m's similarity; a slot's words bring the helper types their definitions use, inside the same index_n)."""
        if not self.index_n:
            return idx
        if getattr(self, "_library", None) is None:
            self._library = duplicates.Index([(x, self.work.text(x)) for x in self.work.modules()])
            self._near: dict[tuple, str] = {}
        keep = set()
        for it in items:
            for slot in ("subject", "property", "conditions", "method"):
                key = (slot, self.slot_query(it, slot))
                if key not in self._near:
                    self._near[key] = staged_new.nearest_index(idx, self._library, slot, key[1], n=self.index_n)
                keep.update(self._near[key].splitlines())
        return "\n".join(x for x in idx.splitlines() if x in keep)

    def stage2_prompt(self, extra: str, b: list, idx: str) -> str:
        blk = "\n\n".join(f"[{uid}] {self.unit_context(uid)}\n" + self._caption_of(uid) + "numbers:\n" + "\n".join(self.number_line(it) for it in its)
                          for uid, its in self.blocks(b))
        return P2D % (self.unit_block(), self.methods or "(none found)", extra, self.index_for(b, idx), blk)

    def next_batch(self, pending: list, extra: str, idx: str) -> list:
        """The next numbers for one stage-2 call, whole sentences or rows where they fit."""
        if not self.batch_tokens:
            return self.batches(pending, size=self.batch_items)[0]
        out: list = []
        for _, its in self.blocks(pending):
            for k in range(0, len(its), self.batch_items):
                part = its[k:k + self.batch_items]
                full = len(out) + len(part) > self.batch_items or len(self.stage2_prompt(extra, out + part, idx)) > self.batch_tokens * self.CHARS_PER_TOKEN
                if out and full:
                    return out
                out += part
        return out

    def stage2(self):
        idx = self.work.index_lines(members=self.members)
        live = [it for it in self.items if it["kind"] == "data" and it["status"] is None]
        seen_new: dict[str, dict] = {}
        for rnd in range(2):
            pending = [it for it in live if "s2" not in it]
            while pending:
                extra = ("\nNew words proposed so far for this paper (reuse these names instead of proposing the same thing again): "
                         + "; ".join(f"{n['name']} ({n['slot']}): {n['description']}"[:160] for n in seen_new.values())) if seen_new else ""
                b = self.next_batch(pending, extra, idx)
                taken = {id(it) for it in b}
                pending = [it for it in pending if id(it) not in taken]
                out = self.m.json("s2", HAIKU, self.stage2_prompt(extra, b, idx))
                by = {it["id"]: it for it in b}
                for o in (out if isinstance(out, list) else []):
                    if not isinstance(o, dict) or o.get("item") not in by:
                        continue
                    it = by[o["item"]]
                    it["s2"] = o
                    it["what"] = str(o.get("what") or "")[:300]
                    for n in o.get("new") or []:
                        if isinstance(n, dict) and n.get("name") and lean_name(str(n["name"])) not in seen_new:
                            n = {k: n.get(k) for k in ("name", "slot", "description", "depends_on")}
                            n["name"] = lean_name(str(n["name"]))
                            n["depends_on"] = [lean_name(str(x)) for x in (n.get("depends_on") or [])]
                            seen_new[n["name"]] = n
            if all("s2" in it for it in live):
                break
        self.new_words = list(seen_new.values())
        for it in live:
            if "s2" not in it:
                it["omitted"] = "stage 2"
        self.log["counts"]["stage2_omitted"] = sum(1 for it in live if "s2" not in it)
        self.log["counts"]["alternatives_listed"] = sum(1 for it in live if (it.get("s2") or {}).get("alternatives"))   # logged, not used
        self.apply_roles()

    def _caption_of(self, uid):
        u = self.units[uid]
        if u["kind"] != "row":
            return ""
        t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
        return f"    (table caption: {t['caption'][:300]})\n" if t.get("caption") else ""

    def load_s2(self, prev: dict):
        """Stage 2, the unit choice and the definition pass taken from an earlier read of the same paper (no model call): each number's
        words as they were resolved, its role, and the statuses decided before stage 4 (out of scope, a word that did not compile)."""
        old = {it["id"]: it for it in prev["items"]}
        n = 0
        for it in self.items:
            o = old.get(it["id"])
            if it["kind"] != "data" or it["status"] is not None or not o or "s2" not in o:
                continue
            n += 1
            for k in ("s2", "what", "condition_of", "qualified_by", "unit_word"):
                if k in o:
                    it[k] = o[k]
            notes = " ".join(o.get("notes") or [])
            if o["status"] in ("out of scope", "word not definable") and any(x in notes for x in ("not a value", "condition of", "did not compile")):
                it["status"], it["notes"] = o["status"], list(o.get("notes") or [])
        self.word_proposals, self.unit_proposals = prev.get("word_proposals") or {}, prev.get("unit_proposals") or {}
        self.log["s2_reused"] = n

    def apply_roles(self):
        by = self.by_id()
        roles = collections.Counter()
        for it in self.items:
            o = it.get("s2")
            if not o or it["status"] is not None:
                continue
            role = str(o.get("role") or "observation").strip().lower()
            roles[role] += 1
            if role == "not a value":
                it["status"] = "out of scope"; it.setdefault("notes", []).append("not a value: " + str(o.get("why") or "")[:200])
            elif role == "condition":
                tgt = str(o.get("of") or "")
                if tgt in by and by[tgt]["kind"] == "data" and tgt != it["id"]:
                    it["condition_of"] = tgt
                    by[tgt].setdefault("qualified_by", []).append(it["id"])
                else:
                    it["status"] = "out of scope"; it.setdefault("notes", []).append(f"condition of {tgt!r}, which is not a listed number")
        self.log["roles"] = dict(roles)

    def propose(self):
        """Code: library names resolved, code search for new words, the rest become proposals (pid = paper/run|name)."""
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
        rename, search = {}, {"hits": 0, "unknown_names": 0, "none_given": 0}
        for n in meta.values():
            best, bs = None, 0.0
            for q, d in words.items():
                if q in libindex.RETIRED:
                    continue
                s = staged.similar(n["name"] + " " + (n["description"] or ""), q.split(".")[-1] + " " + d["doc"])
                if s > bs:
                    best, bs = q, s
            if best and bs >= 0.55:
                rename[n["name"]] = best; search["hits"] += 1
        pap = f"{self.key}/{self.run}"

        def need(nm, slot, desc, it):
            pid = f"{pap}|{nm}"
            m = meta.get(nm, {})
            p = self.word_proposals.setdefault(pid, {"pid": pid, "paper": pap, "name": nm, "slot": m.get("slot") or slot,
                                                     "description": m.get("description") or desc, "depends_on": list(m.get("depends_on") or []), "sites": []})
            if it["id"] not in p["sites"]:
                p["sites"].append(it["id"])
            return "@" + pid

        for it in self.items:                  # no unit stated: not written, and no word of its own is defined for it
            o = it.get("s2")
            if it["status"] is None and o and not it.get("condition_of") and str(o.get("unit") or "").removeprefix("new:").strip().lower() == "unstated":
                it["status"] = NO_UNIT; it.setdefault("notes", []).append(NO_UNIT)
        for it in self.items:
            o = it.get("s2")
            if it["status"] is not None or not o or it.get("condition_of"):
                continue
            w = o.get("words") if isinstance(o.get("words"), dict) else {}
            o["words"] = w
            for slot in ("subject", "property", "conditions", "method"):
                x = w.get(slot)
                if x is None or (isinstance(x, str) and x.strip().lower() in ("none", "")):
                    search["none_given"] += 1
                    w[slot] = need(f"{slot.title()}For{lean_name(it['id'])}", slot, f"the {slot} of: {it['what'] or it['quote'][:200]}", it)
                    continue
                if isinstance(x, str) and x.startswith("new:"):
                    nm = lean_name(x[4:].strip())
                    w[slot] = rename.get(nm) or need(nm, slot, it["what"], it)
                    continue
                r = resolve(x)
                if r is None:
                    search["unknown_names"] += 1
                    nm = lean_name(str(x).split(".")[-1])
                    w[slot] = need(nm, slot, f"{x}: " + it["what"], it)
                else:
                    w[slot] = r
        self.log["search"] = search
        # units
        for it in self.items:
            o = it.get("s2")
            if it["status"] is not None or not o or it.get("condition_of"):
                continue
            u = str(o.get("unit") or "")
            if u == "Dimensionless":           # the prompt's word for a pure number, written without "new:"
                u = next((w for w in self.known if w.endswith(".Dimensionless")), "new:Dimensionless")
            if u.startswith("new:"):
                nm = lean_name(u[4:].strip())
                pid = f"{pap}|u:{nm}"
                p = self.unit_proposals.setdefault(pid, {"pid": pid, "paper": pap, "name": nm, "slot": "unit", "symbol": str(o.get("symbol") or ""),
                                                         "description": str(o.get("what") or "")[:240], "depends_on": [], "sites": []})
                p["sites"].append(it["id"])
                it["unit_word"] = "@" + pid
            elif u in self.known:
                it["unit_word"] = u
            else:
                it["unit_word"] = None
        self.reject_dimless()

    def apply_words(self, cmap: dict):
        """cmap: word proposal id -> qualified word, or None when its concept did not compile. A number whose word failed ends alone."""
        for it in self.items:
            o = it.get("s2")
            if it["status"] is not None or not o or it.get("condition_of"):
                continue
            bad = []
            for slot, x in list((o.get("words") or {}).items()):
                if isinstance(x, str) and x.startswith("@"):
                    q = cmap.get(x[1:])
                    if q:
                        o["words"][slot] = q
                    else:
                        bad.append(slot)
            if bad:
                it["status"] = "word not definable"
                it.setdefault("notes", []).append("the definition of its " + ", ".join(bad) + " word did not compile")

    # ------------------------------------------------------------------------------------------------ stage 4
    def _def_table(self):
        """qualified name -> (module, Lean text) of every declaration of the library and the layer (built once per stage 4)."""
        if getattr(self, "_defs", None) is None:
            tab = {}
            for m in self.work.modules():
                text = self.work.text(m)
                lines = text.splitlines()
                for d in libindex.merge.spans(text):
                    tab.setdefault(d["name"], (m, "\n".join(lines[d["start"]:d["end"]]).rstrip()))
            self._defs = tab
        return self._defs

    def defs_text(self, names, cap: int | None = None, depth: int = 2) -> str:
        """The Lean text of the named words AND of the words their definitions mention (helper types, field types, enumerations),
        each headed by its full name: a definition is shown without its `namespace` line, so without the header a model writes
        `MonolayerCompound.MoSe2` for `W3b.MonolayerCompound.MoSe2`. Stage 4 takes it whole (MAT-READ-5f: `by_definitions`)."""
        tab = self._def_table()
        by_short = collections.defaultdict(list)
        for q in tab:
            by_short[q.split(".")[-1]].append(q)

        def find(tok, near):
            if tok in tab:
                return [tok]
            hits = [q for q in by_short.get(tok.split(".")[-1], []) if q.endswith("." + tok)]
            close = [q for q in hits if near and q.startswith(near.rsplit(".", 1)[0] + ".")]
            return close or (hits if len(hits) <= 3 else [])

        order, seen, frontier = [], set(), [q for n in names for q in find(n, "")]
        for _ in range(depth + 1):
            nxt = []
            for q in frontier:
                if q in seen:
                    continue
                seen.add(q); order.append(q)
                for tok in set(re.findall(r"[A-Za-z_][\w']*(?:\.[A-Za-z_][\w']*)*", tab[q][1])):
                    if tok[0].isupper():
                        nxt += [x for x in find(tok, q) if x not in seen]
            frontier = nxt
        out = []
        for q in order:
            m, body = tab[q]
            out.append(f"-- {q}: write it in full as `{q}` (its constructors and fields as `{q}.<name>`, or `.<name>` where the type is known); import Reading.{m}\n{body}")
        return "\n\n".join(out)[:cap]

    def _words_line(self, it):
        w = (it.get("s2") or {}).get("words") or {}
        q = ""
        if it.get("qualified_by"):
            by = self.by_id()
            q = "\n    qualified by: " + "; ".join(f"{x} = \"{by[x]['values'][0]['text']}\"" for x in it["qualified_by"])
        name = self.table_name(it)
        cell = f"\n    {name}" if name else ""
        return (f"  {it['id']}: \"{it['values'][0]['text']}\" -- {it['what']}{cell}\n    words: subject {w.get('subject')}; property {w.get('property')}; "
                f"conditions {w.get('conditions')}; method {w.get('method')}; unit word {it.get('unit_word')}{q}")

    def stage4(self):
        self.write_records()
        self.build_records()

    def by_definitions(self, items: list, words) -> list[list]:
        """`items` in order, in as few parts as keep each part's definitions (of its own words only: `words(item)`) within
        defs_limit; a number whose definitions alone are longer is a part of its own, with all of them."""
        out, have = [], set()
        for it in items:
            more = have | words(it)
            if out and len(self.defs_text(sorted(more))) <= self.defs_limit:
                out[-1].append(it); have = more
            else:
                out.append([it]); have = words(it)
        return out

    @staticmethod
    def slot_words(it) -> set:
        return {w for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str) and w != "PUnit"}

    def write_records(self, only=None):
        """The model's records, not yet compiled. `only`: ids of numbers to write again (after widening)."""
        cand = [it for it in self.items if it["kind"] == "data" and it["status"] is None and "s2" in it and not it.get("condition_of")
                and (only is None or it["id"] in only)]
        for it in cand:
            if not it.get("unit_word"):
                it.setdefault("notes", []).append("no unit word from stage 2")
        slotmap = self.work.slot_map()
        for b in [p for batch in self.batches(cand, size=30) for p in ([batch] if old_defs() else self.by_definitions(batch, self.slot_words))]:
            used = sorted({w for it in b for w in self.slot_words(it)})
            defs = (self.work.definitions(used) if old_defs() else self.defs_text(used)) + "\n\n" + "\n".join(f"-- {w} fills the {slotmap[w]} slot" for w in used if w in slotmap)
            blk = "\n\n".join(f"[{uid}] {self.unit_context(uid)}\n" + self._caption_of(uid) + "numbers:\n" + "\n".join(self._words_line(it) for it in its)
                              for uid, its in self.blocks(b))
            out = self.m.json("s4", self.model45, P4D % (self.unit_block(), self.methods or "(none found)", defs, blk))
            by = {it["id"]: it for it in b}
            for o in (out if isinstance(out, list) else []):
                if isinstance(o, dict) and o.get("item") in by:
                    by[o["item"]]["s4"] = o
                    by[o["item"]].setdefault("s4_rounds", []).append({"round": "main", "answer": o})
        for it in cand:
            if "s4" not in it:
                it["omitted"] = "stage 4"
        if only is None:
            self.items4 = cand

    def make_record(self, it, r, n):
        if not isinstance(r, dict) or not isinstance(r.get("types"), dict) or not it["values"]:
            return None
        parts = num_parts(str(it["values"][0]["num"]))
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
        return {"name": name, "item": it["id"], "unit": it["unit"], "quote": it["quote"], "number": str(it["values"][0]["num"]).strip(), "v": v,
                "types": r["types"], "exprs": {k: str(r.get(k) or "⟨⟩") for k in ("subject", "property", "conditions", "method")},
                "unit_expr": f"({word} ({-dec}))", "unit_word": word,
                "unit_h": f"{self.known[word]['symbols'][0]}" if self.known[word]["symbols"] else "(a pure number)",
                "obs_kind": kind, "id": n, "cand": it["cand"]}

    def record_body(self, r) -> str:
        q = r["quote"].replace("-/", "- /").replace("/-", "/ -")[:300]
        t, e = r["types"], r["exprs"]
        return (f"/-- [{r['unit']}] {q} -/\ndef {r['name']} : Organum.Obs {t['S']} {t['P']} {t['C']} {t['M']} {r['unit_expr']} :=\n"
                f"  {{ id := ⟨{r['id']}⟩, subject := {e['subject']}, property := {e['property']}, conditions := {e['conditions']},\n"
                f"    method := {e['method']}, value := ⟨{r['v']}⟩, source := {self.ns}Src, kind := .{r['obs_kind']}, derivedFrom := [] }}\n")

    def record_src(self, r) -> str:
        body = self.record_body(r)
        return ("import Organum\n" + self.work.imports_for(body) + f"\n/-- the paper -/\ndef {self.ns}Src : Organum.Source := ⟨{self.src_id}⟩\n\n" + body)

    def build_records(self):
        """Each record compiled on its own (in parallel); failing ones repaired (<= 3 rounds); a failing record never removes another.
        The records that compile are then built together as the paper's records module for stage 5."""
        n = [0]
        made: dict[str, dict] = {}

        def make(it):
            o = it.get("s4") or {}
            st = str(o.get("status") or "ok")
            if st != "ok":
                if st == "no compile":
                    it["status"] = "no compile after repair"
                elif st in staged.REASONS:
                    it["status"] = st
                else:
                    it["status"] = "failed check"; it.setdefault("notes", []).append(f"stage 4 gave {st[:60]!r}")
                if o.get("why"):
                    it.setdefault("notes", []).append("stage 4: " + str(o["why"])[:200])
                return None
            n[0] += 1
            rec = self.make_record(it, o, n[0])
            if rec is None:
                it["status"] = "failed check"; it.setdefault("notes", []).append("no record could be written (number, unit word or types)")
            return rec

        todo = [it for it in self.items4 if it["status"] is None and "s4" in it]
        for rnd in range(MAX_ROUNDS + 1):
            recs = [(it, make(it)) for it in todo]
            recs = [(it, r) for it, r in recs if r]
            with ThreadPoolExecutor(6) as ex:
                res = list(ex.map(lambda ir: check_one(self.work, self.record_src(ir[1])), recs))
            failing = []
            for (it, r), (ok, out) in zip(recs, res):
                it.setdefault("compile_rounds", []).append({"round": rnd, "ok": ok, "out": "" if ok else out[-1500:]})
                if ok:
                    made[it["id"]] = r
                else:
                    failing.append((it, r, out))
            self.log.setdefault("records_rounds", []).append({"round": rnd, "checked": len(recs), "failing": len(failing)})
            if not failing:
                break
            if rnd == MAX_ROUNDS:
                for it, r, out in failing:
                    it["status"] = "no compile after 3 rounds"
                break
            by_id = {it["id"]: (it, r, out) for it, r, out in failing}
            words = lambda it: self.slot_words(it) | set(by_id[it["id"]][1]["types"].values())
            every = [it for it, _, _ in failing]
            fixed = {}
            for part in [every] if old_defs() else self.by_definitions(every, words):
                fix = "\n\n".join(f"{self._words_line(it)}\nyou wrote: {json.dumps(it['s4'], ensure_ascii=False)}\ncompiler: "
                                  + "\n".join(re.findall(r"error[^\n]*(?:\n(?!\S+\.lean:)[^\n]*){0,4}", by_id[it["id"]][2]))[:1500] for it in part)
                fused = sorted({w for it in part for w in words(it)})
                out2 = self.m.json("s4fix", self.model45, P4D_FIX_OLD % fix if old_defs() else P4D_FIX % (self.defs_text(fused), fix))
                for o in (out2 if isinstance(out2, list) else []):
                    if isinstance(o, dict) and o.get("item") in {it["id"] for it in part}:
                        fixed[o["item"]] = o
            todo = []
            for it, r, out in failing:
                o = fixed.get(it["id"])
                if o is None:
                    it["status"] = "no compile after 3 rounds" if rnd == MAX_ROUNDS else None
                    if it["status"] is None:
                        todo.append(it)          # asked again next round with the same answer
                    continue
                if o.get("status") in ("word not definable", "no compile"):
                    o = dict(o, status="no compile")
                it["s4_rounds"].append({"round": rnd + 1, "answer": o, "compiler": out[-1500:]})
                it["s4"] = o
                todo.append(it)
            self.log["record_repairs"] = self.log.get("record_repairs", 0) + 1
        self.records = [made[it["id"]] for it in self.items4 if it["id"] in made]
        for it in self.items4:
            if it["status"] is None and it["id"] not in made and "s4" in it:
                it["status"] = "no compile after 3 rounds"
        self.module_ok = True
        if self.records:
            ok, out = self.work.build(self.ns + "Records", self.records_lean())
            self.module_ok = ok
            self.log["records_module"] = {"ok": ok, "records": len(self.records), "out": "" if ok else out[:2000]}

    def vocab_text(self):
        return [w for r in self.records for w in r["types"].values()]

    # ------------------------------------------------------------------------------------------------ stage 5
    def stage5(self):
        if not self.module_ok:
            for it in self.items:
                if it["kind"] == "claim" and it["status"] is None:
                    it["status"] = "no compile after 3 rounds"; it["notes"] = ["the records module did not compile as a whole"]
            return
        for it in self.items:          # claims have no stage-2 answer in 3d; stage 5 states them over the records
            if it["kind"] == "claim" and it["status"] is None:
                it["s2"] = {"status": "ok"}
                it["what"] = it["what"] or it["quote"][:300]
        super().stage5()

    # ------------------------------------------------------------------------------------------------ stage 6
    def stage6(self):
        """Digits (code copies them, so always present), the unit check (a written unit that differs), the Sonnet judge (no retry)."""
        for r in self.records:
            span, hdr = self.span_of(r)
            r["digits_ok"] = self.digits_ok(r, span + " " + hdr + " " + r["quote"])
            try:
                verdict = staged_3c.unit_error(r, span, hdr, self.known, cell=self.named_cell(r["cand"]))
            except Exception:
                verdict = "unchecked"
            r["unit_check"] = verdict
            r["unit_ok"] = verdict != "wrong"
            r["fields"] = self.fields_of(r)
        self.judge(self.records, lambda r: r["fields"], lambda r: self.quote_of(r["unit"], r["quote"]))
        by = self.by_id()
        solid = [c for c in self.claims if c.get("outcome")]
        for c in solid:
            c["quote"], c["unit"] = by[c["item"]]["quote"], by[c["item"]]["unit"]
            c["vacuous_code"] = not re.search(r"\br\d+_", c["stmt"] or "")
        self.judge(solid, lambda c: "Lean statement: " + (c["stmt"] or ""), lambda c: self.quote_of(c["unit"], c["quote"]))

    def digits_ok(self, r: dict, span: str) -> bool:
        return value_sig(r["v"]) in staged.digits_in(span)

    def fields_of(self, r: dict) -> str:
        """The record as the restating model reads it."""
        said = [f"{slot} {shown(r['exprs'][slot], r['types'][t])}"
                for slot, t in (("subject", "S"), ("property", "P"), ("conditions", "C"), ("method", "M"))]
        return "; ".join(said) + f"; value {r['number']} {r['unit_h']}"

    def judge(self, objs, show, quote, size=25):
        """MAT-READ-4b2: staged_new's restatement and judge, with every reply saved to `judge_path` as it comes, so that a stopped
        run asks only for what is not saved. A saved entry is found by the object's own prompt text, so a changed one is asked again."""
        path = self.judge_path
        saved = json.loads(path.read_text()) if path and path.exists() else {}
        keys = [hashlib.sha256(f"{show(o)}\n{quote(o)}".encode()).hexdigest() for o in objs]

        def save():
            if path:
                path.parent.mkdir(parents=True, exist_ok=True)
                tmp = path.with_suffix(".tmp")
                tmp.write_text(json.dumps(saved, ensure_ascii=False, indent=1))
                tmp.replace(path)

        def replies(out):
            return {x.get("id"): x for x in (out if isinstance(out, list) else []) if isinstance(x, dict)}

        todo = [(k, o) for k, o in zip(keys, objs) if "verdict" not in saved.get(k, {})]
        for i in range(0, len(todo), size):
            b = {f"X{n}": x for n, x in enumerate(todo[i:i + size])}
            unsaid = {x: (k, o) for x, (k, o) in b.items() if "says" not in saved.get(k, {})}
            if unsaid:
                a = replies(self.m.json("s6", HAIKU, staged.P6A % "\n".join(f"{x}: {show(o)}" for x, (_, o) in unsaid.items())))
                for x, (k, _) in unsaid.items():
                    if x in a:
                        saved[k] = {"says": a[x].get("says", "")}
                save()
            ver = replies(self.m.json("s6", SONNET, staged_new.P6B_N % "\n".join(
                f"{x}: {quote(o)}\n    restatement: \"{saved.get(k, {}).get('says', '')}\"" for x, (k, o) in b.items())))
            for x, (k, _) in b.items():
                if x in ver:
                    saved.setdefault(k, {"says": ""}).update(verdict=ver[x].get("verdict", "unclear"), vacuous=bool(ver[x].get("vacuous")),
                                                             why=ver[x].get("why", ""))
            save()
        for k, o in zip(keys, objs):
            v = saved.get(k, {})
            o["says"], o["verdict"], o["vacuous"], o["why"] = v.get("says", ""), v.get("verdict", "unclear"), bool(v.get("vacuous")), v.get("why", "")

    # ------------------------------------------------------------------------------------------------ stage 7: ledger per number
    def ledger(self):
        by = self.by_id()
        for it in self.items:
            if it.get("omitted") and it["status"] is None:
                it["status"] = "failed check"; it.setdefault("notes", []).append("omitted by " + it["omitted"])
        rec_of = {r["item"]: r for r in self.records}
        for iid, r in rec_of.items():
            it = by[iid]
            if self.flagged(r):
                it["status"] = "failed check"
                why = [k for k, bad in (("digits", r.get("digits_ok") is False), ("unit", r.get("unit_ok") is False),
                                        ("judge", r.get("verdict") == "different"), ("vacuous", bool(r.get("vacuous")))) if bad]
                it["notes"] = (it.get("notes") or []) + ["flagged by stage 6: " + ", ".join(why)]
            else:
                it["status"] = "record"
        for c in self.claims:
            if c.get("outcome"):
                it = by[c["item"]]
                it["status"] = "failed check" if self.flagged(c) else "claim " + c["outcome"]
                if it["status"] == "failed check":
                    it["notes"] = (it.get("notes") or []) + ["claim flagged by stage 6"]
        for it in self.items:          # conditions: kept only if the target is a record and its conditions carry the digits
            tgt = it.get("condition_of")
            if not tgt or it["status"] is not None:
                continue
            t = by[tgt]
            if it.get("range_end"):
                it["status"] = "end of range of record" if t["status"] == "record" else "end of range of lost record"
                continue
            if t["status"] == "record":
                parts = num_parts(it["values"][0]["num"])
                if parts and value_sig(parts[0]) in digits_of(rec_of[tgt]["exprs"]["conditions"]):
                    it["status"] = "condition of record"
                else:
                    it["status"] = "failed check"; it.setdefault("notes", []).append(f"condition of {tgt}, not written into its conditions")
            else:
                it["status"] = "condition of lost record"; it.setdefault("notes", []).append(f"condition of {tgt}, which ended {t['status']!r}")
        for it in self.items:
            s = it["status"]
            if s and not (s in STATUSES or s in staged.REASONS or s.startswith("duplicate of")):
                it["status"] = "failed check"; it.setdefault("notes", []).append(f"invalid status {s!r}")
        out = {"items_in": len(self.items), "numbers": 0, "statuses": {}, "numbers_by_status": {}, "no_status": 0}
        for it in self.items:
            s = it["status"] or "NONE"
            out["statuses"][s] = out["statuses"].get(s, 0) + 1
            if it["kind"] == "data":
                out["numbers"] += 1
                out["numbers_by_status"][s] = out["numbers_by_status"].get(s, 0) + 1
            if it["status"] is None:
                out["no_status"] += 1
        out["closes"] = out["no_status"] == 0 and sum(out["statuses"].values()) == len(self.items)
        self.log["ledger"] = out
        if not out["closes"]:
            raise staged.LedgerError(f"{self.key}/{self.run}: a number has no status: {out}")
        return out

    def result(self) -> dict:
        r = staged.Reader.result(self)
        r["cands"] = [{k: c.get(k) for k in ("id", "unit", "kind", "values", "votes", "label")} for c in self.cands]
        r.update({"run": self.run, "word_proposals": self.word_proposals, "unit_proposals": self.unit_proposals, "methods": self.methods,
                  "glued_cells": self.glued, "unglued": self.unglued, "tokens": self.m.snapshot(), "cost_usd": self.m.cost()})
        return r

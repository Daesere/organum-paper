"""The staged reader (S) and the plain stages (A1): one paper read in separate calls instead of one.

Stages (S; A1 is stages 1 to 5 on unnumbered text, with no stage 6 and no stage 7):
 0 code    sentences numbered, tables to cells, figures listed (paperparse)
 1 Haiku   label every unit data / claim / both / neither with its items, one section per call
 2 Haiku   per item: the words and unit it needs (library name or "new"), or a reason it ends here
 3 code+Sonnet  code searches the library; Sonnet defines only the missing words, once per paper, in dependency
           order, with description and fields, compiled (repairs up to 3 rounds, in the arm's own namespace)
 4 Haiku   observations into the fixed slots; numbers of table cells copied by code; records compiled (repairs <= 3)
 5 Haiku   one claim per call, Lean over the paper's records, compile and repair up to 3 rounds
 6 code+Haiku  digits of each value appear in its quoted sentence; back-translation judged against the sentence; vacuity
 7 code    ledger: every item ends as a record, a claim (proved / disproved / open) or one reason; counts must match

Models see only text built here (instruction, library index, paper units); never the repository.
"""
from __future__ import annotations

import re
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal, InvalidOperation

from . import libindex, llm, paperparse, reader
from .llm import HAIKU, SONNET

REASONS = ("no value stated", "figure only", "word not definable", "out of scope", "duplicate of item",
           "no compile after 3 rounds", "failed check", "no majority", "no compile after repair")
SLOTS = {"S": "subject", "P": "property", "C": "conditions", "M": "method"}
MAX_ROUNDS = 3


class LedgerError(Exception):
    pass


# ----------------------------------------------------------------------------------------------- prompts
P1 = """You are listing the items of one part of a materials-science paper. Each unit below begins with its number, a
sentence as [S12] or a table row as [T2r3] (a table's first row is its header; its cells are numbered [T2r3c1] ...).

For EVERY unit give a label:
- data: the unit states a value (a number with a unit or a dimensionless number) for a specific material or system;
- claim: the unit asserts a relation, comparison, ordering, trend or inequality between quantities of the paper that
  could be checked against the paper's values (for example "A has a larger gap than B", "the error is below 0.1 eV");
- both: it does both;
- neither: background, method description without a result, citation, caption without a result, or a table header.
For each data or claim, list its items: one item per value stated (a table row with several values lists one data
item per value, with its cell numbers) and one item per claim. A figure caption or a sentence that only points at a
figure is "neither" unless it states a value or claim itself.

Reply with one JSON list in a single ```json block, one object per unit, in order, every unit exactly once:
{"unit": "S12", "label": "data|claim|both|neither", "items": [{"kind": "data|claim", "what": "<short plain description>", "cells": ["T2r3c2"]}]}
`cells` is only for table rows (the cells holding the value). Units labelled neither have "items": [].

<units>
%s
</units>"""

P1_PLAIN = """You are listing the items of one part of a materials-science paper, given below as plain text.

Go through the text sentence by sentence. For each sentence that states a value (a number with a unit or a dimensionless
number) for a specific material or system, or that asserts a relation, comparison, ordering, trend or inequality between
quantities of the paper that could be checked against its values, list its items: one item per value stated and one item per
claim. Figure captions and sentences that only point at a figure are skipped unless they state a value or claim themselves.
A table row is a line of the text; list one item per value in it.

Reply with one JSON list in a single ```json block:
{"quote": "<the sentence or table row, copied word for word from the text>", "kind": "data|claim", "what": "<short plain description>"}

<text>
%s
</text>"""

P2 = """You are choosing the library words that each item of a paper needs, before it is written as a Lean observation.

An observation has four typed slots: subject (what the value is about), property (which quantity), conditions (what the
value depends on) and method (how it was obtained), plus a unit. A word is a type that fills a slot or a named value of
such a type. The library index below has one line per word: module | name | kind [fills slot] | type | documentation.
REUSE FIRST: use an index word that means the same thing, whatever its name; propose a new word only when none fits.
The units available are eV, eVPerAtom, bohrPerFormulaUnit, or `custom` (state its SI dimension and power of ten).

For each item below, reply with an object. `status` is "ok" when the item can be written, or the single reason it cannot:
"no value stated" (a data item whose sentence states no number), "figure only" (the value is only in a figure),
"word not definable" (a slot has no word and none can be defined from the paper), "out of scope" (not a value or claim
about a material), or "duplicate of <item id>" (the same value as an earlier item). For a claim item give the words of the
quantities it compares. `words` gives, per slot, a qualified index name (for example "Hasnip2014.Crystal") or
"new:<CamelCaseName>"; give a slot the word "PUnit" only if the paper says nothing about it. For every new word give an
entry in `new`: its name, slot (subject|property|conditions|method|other), a one-sentence description (and the fields or
constructors it needs), and `depends_on`, the names of other new words it is built from. %s

Reply with one JSON list in a single ```json block:
{"item": "S12.1", "status": "ok", "words": {"subject": "...", "property": "...", "conditions": "...", "method": "..."}, "unit": "eV",
 "new": [{"name": "...", "slot": "...", "description": "...", "depends_on": []}]}

<index>
%s
</index>

<items>
%s
</items>"""

P3 = """You are defining new words for a library of observations, in Lean 4.

An observation `Organum.Obs σ π γ μ u` has five slots: subject, property, conditions, method and source. The first four
are typed by library classes: a type fills a slot because it has an instance (`instance : Organum.Subject T := ⟨⟩`, and
likewise `Organum.Property`, `Organum.Conditions`, `Organum.ObsMethod`). A word is such a type, or a named value of one.

Write ONE Lean file in a single ```lean code block that starts with `import Organum`, then `import Reading.<module>` for each
library module whose words you use (the index below gives them), and then defines exactly the new words listed, IN THE ORDER
LISTED (later words may use earlier ones), inside `namespace %s`. Each type: `structure` or `inductive` with `deriving
DecidableEq, Repr`, fields or constructors as the description says, and its slot instance. Each word has a doc comment saying
in plain language what it is. Where a word is made of library words, use them (extend or wrap), do not redefine them. Write no
observation records and no values for specific materials. Do not use `sorry`, `axiom` or `native_decide`.

The core file that defines the observation record and the slot classes:
<core>
%s
</core>

Library words this paper's items use (full Lean text; import their modules if you use them):
<words>
%s
</words>

New words to define, in order:
%s

Reply with the code block only."""

P4 = """You are writing observations of one paper into the fixed slots of the library, one record per value.

For each item below, reply with the records it yields. A record has: `types`, the Lean type of each slot as a qualified name
(S subject, P property, C conditions, M method); `subject`, `conditions`, `method` and `property`, Lean expressions of
those types built from the words given (use `⟨⟩` for a type with no fields; a structure with fields is written
`{ field := ... }` or `⟨...⟩` as its definition shows); `number`, the value copied EXACTLY as written in the sentence (digits,
sign and decimal point only, no unit, no exponent; if it is written with a power of ten, give the item no record and status
"failed check"); `cell`, the cell number holding the value if the item names cells (then leave `number` null: code copies it);
`unit`: {"kind": "eV" | "eVPerAtom" | "bohrPerFormulaUnit" | "custom", "dim": {"length": 1, "mass": 0, ...} for custom (SI
base-dimension exponents of the unit as the paper writes it), "si_exp10": the power of ten of that unit in coherent SI units
(for custom; for example a picometre is length 1, si_exp10 -12 and a GPa is length -1, mass 1, time -2, si_exp10 9)}; and
`obs_kind`: measurement | simulation | summary | copy. If an item cannot be written give it "status": one of
"no value stated", "figure only", "word not definable", "out of scope", "duplicate of <item id>"; else "status": "ok".

Reply with one JSON list in a single ```json block, one object per item:
{"item": "S12.1", "status": "ok", "records": [{"types": {"S": "...", "P": "...", "C": "...", "M": "..."}, "subject": "...",
 "property": "⟨⟩", "conditions": "...", "method": "...", "number": "6.42", "cell": null, "unit": {"kind": "eV"}, "obs_kind": "simulation"}]}

Definitions of the words in use (Lean):
<definitions>
%s
</definitions>

<items>
%s
</items>"""

P4_FIX = """Some of your records did not compile. For each item below, here is what you wrote and the compiler's messages. Reply with
the corrected objects, in the same JSON format and only for these items; if a record cannot be made to compile, give the item
"status": "word not definable".

%s"""

P5 = """You are writing one claim of a paper as a Lean statement about the paper's records, and trying to prove or disprove it.

The paper's records are `Organum.Obs` definitions in the module imported below; `r.value.v : Int` is a record's value (an
integer count of its unit, so only compare records of the same unit and property family; values written with the same number of decimals are
comparable directly). The records:
%s

Write ONE Lean file in a single ```lean code block. It starts with `import Organum` and the imports given, and contains
  `def stmt : Prop := ...`   the claim, stated with the records' values and numeric constants taken from the sentence;
and then exactly one of
  `theorem proof : stmt := by ...`        if you can prove it (tactics such as `decide`, `norm_num [stmt, <record names>]`,
                                          `simp [stmt, <record names>]`, `unfold`),
  `theorem disproof : ¬ stmt := by ...`   if the records show it false,
  nothing                                  if the statement compiles but you can do neither: it stays open.
Put on the first line a comment `-- OUTCOME: proved`, `-- OUTCOME: disproved` or `-- OUTCOME: open`. If the claim has no
records to be stated over, or is not a claim about values, instead reply with the single line
`-- REASON: word not definable` (or `out of scope`, or `no value stated`) and no code block. Do not use `sorry`, `axiom` or
`native_decide`. Open the namespace of nothing: write names in full.

Lean text of the imports' definitions you may need:
%s
""" + llm.CUT + """Claim (item %s, from the sentence "%s"): %s"""

P6A = """Below are observation records of a paper, each as Lean fields. For each, write ONE plain English sentence that says what
the record states: what it is about, which quantity, under what conditions and by what method, and the value with its unit.
Say only what the record says. Reply with a JSON list in a single ```json block: {"id": "...", "says": "..."}.

%s"""

P6B = """Below, for each id, is a sentence from a paper and a restatement of a record written from it. Judge whether the restatement
says what the sentence says. verdict: "same" (same subject, quantity, value and unit, no extra claim), "different" (a value, subject,
quantity, direction of comparison or constant conflicts with the sentence, or the value is not in it; details of conditions or
method that the sentence leaves to the rest of the paper are not a difference), or "unclear".
Also set "vacuous" to true if the restatement is true by construction or says nothing about the paper's values. Reply with a JSON
list in a single ```json block: {"id": "...", "verdict": "same|different|unclear", "vacuous": false, "why": "<one line>"}.

%s"""


# ----------------------------------------------------------------------------------------------- helpers
def _norm_words(s: str) -> set[str]:
    return {w for w in re.findall(r"[a-z]{3,}", re.sub(r"([a-z])([A-Z])", r"\1 \2", s).lower())}


def lean_name(s: str) -> str:
    return re.sub(r"\W", "_", s)


def num_parts(number: str) -> tuple[int, int] | None:
    """(integer value, decimals) of a written number: digits and sign are kept exactly."""
    s = number.strip().replace("−", "-").replace("–", "-").replace(",", "")
    s = re.sub(r"[*†‡a-zA-Z]+$", "", s)
    try:
        d = Decimal(s)
    except InvalidOperation:
        return None
    t = d.as_tuple()
    if not isinstance(t.exponent, int) or abs(t.exponent) > 12:
        return None
    dec = -t.exponent
    return int(d.scaleb(dec)) if dec > 0 else int(d), dec


def unit_expr(unit: dict, dec: int) -> str | None:
    kind = (unit or {}).get("kind")
    k = -dec
    if kind in ("eV", "eVPerAtom", "bohrPerFormulaUnit"):
        return f"(Organum.Materials.U.{kind} ({k}))"
    if kind == "custom":
        dim = {a: int(b) for a, b in (unit.get("dim") or {}).items()
               if a in ("length", "mass", "time", "current", "temperature", "amount", "luminosity") and int(b)}
        try:
            e = int(unit.get("si_exp10", 0)) + k
        except (TypeError, ValueError):
            return None
        d = ", ".join(f"{a} := {b}" for a, b in dim.items())
        return f"(⟨{{ {d} }}, 1, {e}⟩ : Organum.U)"
    return None


def digits_in(text: str) -> set[str]:
    out = set()
    for m in re.findall(r"(?<![\w.])[-−–+]?(?:\d[\d,]*\.?\d*|\.\d+)", text):
        d = re.sub(r"\D", "", m).lstrip("0").rstrip("0")
        out.add(d or "0")
    return out


def value_sig(v: int) -> str:
    return (str(abs(v)).lstrip("0").rstrip("0")) or "0"


def similar(a: str, b: str) -> float:
    x, y = _norm_words(a), _norm_words(b)
    return len(x & y) / len(x | y) if x | y else 0.0


def toposort(needs: list[dict]) -> list[dict]:
    by = {n["name"]: n for n in needs}
    out, seen, stack = [], set(), set()

    def visit(n):
        if n["name"] in seen or n["name"] in stack:
            return
        stack.add(n["name"])
        for d in n.get("depends_on") or []:
            if d in by:
                visit(by[d])
        stack.discard(n["name"]); seen.add(n["name"]); out.append(n)

    for n in needs:
        visit(n)
    return out


# ----------------------------------------------------------------------------------------------- the run
class Reader:
    """One paper through the stages. `numbered` False and `verify` False give A1."""
    FIX_WND_REASON = None     # a reason that replaces "word not definable" in a compile-repair answer (None: keep it)
    model45 = HAIKU          # the model of stages 4 and 5 (MAT-READ-3 sets Sonnet for two papers)

    def __init__(self, key, text, model: llm.LLM, work, *, tag: str, numbered=True, verify=True, public_lib: str | None = None):
        self.key, self.text, self.m, self.work = key, text, model, work
        self.tag, self.numbered, self.verify = tag, numbered, verify
        self.public = public_lib or ""
        self.parsed = paperparse.parse(text)
        self.units = {u["id"]: u for u in self.parsed["units"]}
        self.items: list[dict] = []
        self.log: dict = {"counts": {}, "notes": []}
        self.new_words: list[dict] = []
        self.vocab: dict = {}
        self.records: list[dict] = []
        self.claims: list[dict] = []
        self.ns = "W" + lean_name(tag + "P" + key)
        self.src_id = int(re.sub(r"\D", "", key)[:9] or 0)

    # -- stage 1
    def stage1(self):
        chunks = paperparse.chunks(self.parsed)

        def one(chunk):
            if self.numbered:
                return chunk, self.m.json("s1", HAIKU, P1 % paperparse.numbered(chunk))
            return chunk, self.m.json("s1", HAIKU, P1_PLAIN % "\n".join(u["text"] for u in chunk))

        with ThreadPoolExecutor(4) as ex:
            res = list(ex.map(one, chunks))
        n = 0
        self.log["labels"] = {"data": 0, "claim": 0, "both": 0, "neither": 0, "missing_units": 0}
        for chunk, out in res:
            if not isinstance(out, list):
                self.log["notes"].append("stage 1: unparseable reply for a chunk")
                continue
            if self.numbered:
                got = set()
                for o in out:
                    if not isinstance(o, dict) or o.get("unit") not in {u["id"] for u in chunk}:
                        continue
                    got.add(o["unit"])
                    self.log["labels"][o.get("label") if o.get("label") in self.log["labels"] else "neither"] += 1
                    for k, it in enumerate(o.get("items") or [], 1):
                        if not isinstance(it, dict) or it.get("kind") not in ("data", "claim"):
                            continue
                        self.items.append({"id": f"{o['unit']}.{k}", "unit": o["unit"], "quote": self.units[o["unit"]]["text"],
                                           "kind": it["kind"], "what": str(it.get("what", ""))[:300],
                                           "cells": [c for c in (it.get("cells") or []) if isinstance(c, str)], "status": None})
                self.log["labels"]["missing_units"] += len({u["id"] for u in chunk} - got)
            else:
                for it in out:
                    if not isinstance(it, dict) or it.get("kind") not in ("data", "claim") or not it.get("quote"):
                        continue
                    n += 1
                    unit = self.match_unit(str(it["quote"]))
                    self.items.append({"id": f"Q{n}", "unit": unit, "quote": str(it["quote"])[:600], "kind": it["kind"],
                                       "what": str(it.get("what", ""))[:300], "cells": [], "status": None})
        self.log["counts"]["items_stage1"] = len(self.items)

    def match_unit(self, quote: str) -> str | None:
        """The unit a verbatim quote came from (A1 has no numbers; code finds it)."""
        q = re.sub(r"\s+", " ", quote).strip().lower()
        best, bs = None, 0.0
        for u in self.parsed["units"]:
            t = re.sub(r"\s+", " ", u["text"]).lower()
            if q and (q in t or t in q):
                s = min(len(q), len(t)) / max(len(q), len(t))
                if s > bs:
                    best, bs = u["id"], s
        if best is None:
            for u in self.parsed["units"]:
                s = similar(q, u["text"])
                if s > max(bs, 0.6):
                    best, bs = u["id"], s
        return best

    def item_block(self, items, with_unit=True):
        rows = []
        for it in items:
            where = f"[{it['unit']}] " if (self.numbered and it["unit"]) else ""
            cells = ""
            if it["cells"] and self.numbered:
                cells = " cells: " + ", ".join(f"{c}={self._cell_text(c)!r}" for c in it["cells"])
            rows.append(f"{it['id']} ({it['kind']}) {where}\"{it['quote']}\" -- {it['what']}{cells}")
        return "\n".join(rows)

    def _cell_text(self, cid):
        u = self.units.get(re.sub(r"c\d+$", "", cid))
        if u:
            for c in u.get("cells", []):
                if c["id"] == cid:
                    return c["text"]
        return "?"

    def _table_header(self, it):
        u = self.units.get(it["unit"] or "")
        if not u or u["kind"] != "row":
            return ""
        return "\n  (table header row: " + self.units[u["table"] + "r1"]["text"] + ")"

    # -- stage 2
    def stage2(self):
        idx = self.work.index_lines()
        known = set(self.work.words())
        pending = list(self.items)
        for rnd in range(2):
            batches = [pending[i:i + 40] for i in range(0, len(pending), 40)]
            seen_new = {n["name"]: n for n in self.new_words}
            for b in batches:      # sequential: later batches see the new words earlier ones proposed
                extra = ("\nNew words proposed so far for this paper (reuse these names instead of proposing the same thing again): "
                         + "; ".join(f"{n['name']} ({n['slot']}): {n['description']}"[:160] for n in seen_new.values())) if seen_new else ""
                blk = "\n".join(self.item_block([it]) + self._table_header(it) for it in b)
                out = self.m.json("s2", HAIKU, P2 % (extra, idx, blk))
                if not isinstance(out, list):
                    continue
                by = {it["id"]: it for it in b}
                for o in out:
                    if not isinstance(o, dict) or o.get("item") not in by:
                        continue
                    it = by[o["item"]]
                    it["s2"] = o
                    for n in o.get("new") or []:
                        if isinstance(n, dict) and n.get("name") and n["name"] not in seen_new:
                            n = {k: n.get(k) for k in ("name", "slot", "description", "depends_on")}
                            n["name"] = lean_name(str(n["name"]))
                            n["depends_on"] = [lean_name(str(x)) for x in (n.get("depends_on") or [])]
                            seen_new[n["name"]] = n; self.new_words.append(n)
            pending = [it for it in self.items if "s2" not in it]
            if not pending:
                break
        for it in self.items:
            if "s2" not in it:
                it["omitted"] = "stage 2"
        self.log["counts"]["stage2_omitted"] = sum(1 for it in self.items if "s2" not in it)
        self.known_before = known

    # -- stage 3
    def stage3(self):
        words = self.work.words()
        names = set(words)
        short = {}
        for q in words:
            short.setdefault(q.split(".")[-1], []).append(q)

        def resolve(w):
            if not isinstance(w, str):
                return None
            if w in ("PUnit",) or w in names:
                return w
            if len(short.get(w, [])) == 1:
                return short[w][0]
            return None

        needs = {n["name"]: n for n in self.new_words}
        search = {"hits": 0, "unknown_names": 0}
        rename = {}
        for n in list(needs.values()):          # code search: a new word whose name and description match an index word
            best, bs = None, 0.0
            for q, d in words.items():
                s = similar(n["name"] + " " + (n["description"] or ""), q.split(".")[-1] + " " + d["doc"])
                if s > bs:
                    best, bs = q, s
            if best and bs >= 0.55:
                rename[n["name"]] = best; search["hits"] += 1
        for it in self.items:
            o = it.get("s2")
            if not o or o.get("status") != "ok":
                continue
            ok = True
            for slot, w in list((o.get("words") or {}).items()):
                if isinstance(w, str) and w.startswith("new:"):
                    nm = lean_name(w[4:])
                    if nm in rename:
                        o["words"][slot] = rename[nm]
                    elif nm in needs:
                        o["words"][slot] = f"{self.ns}.{nm}"
                    else:
                        o["words"][slot] = f"{self.ns}.{nm}"
                        needs[nm] = {"name": nm, "slot": slot, "description": it["what"], "depends_on": []}
                else:
                    r = resolve(w)
                    if r is None and w not in (None, ""):
                        search["unknown_names"] += 1
                        nm = lean_name(str(w).split(".")[-1])
                        o["words"][slot] = f"{self.ns}.{nm}"
                        needs.setdefault(nm, {"name": nm, "slot": slot, "description": f"{w}: " + it["what"], "depends_on": []})
                    elif r:
                        o["words"][slot] = r
        todo = toposort([n for n in needs.values() if n["name"] not in rename])
        self.log["counts"]["words_missing"] = len(todo)
        self.log["search"] = search
        self.defined: set[str] = set()
        if todo:
            used = sorted({w for it in self.items for w in ((it.get("s2") or {}).get("words") or {}).values()
                           if isinstance(w, str) and w in names})
            self.define(todo, self.work.definitions(used, cap=24000))
        else:
            self.log["words_compiled"] = None
        bad = {f"{self.ns}.{n['name']}" for n in todo} - self.defined
        for it in self.items:
            o = it.get("s2")
            if o and o.get("status") == "ok" and any(isinstance(w, str) and w in bad for w in (o.get("words") or {}).values()):
                it["status"] = "word not definable"

    def define(self, todo, used_defs):
        listing = "\n".join(f"{k}. {n['name']} (slot: {n['slot']}; depends on: {', '.join(n['depends_on'] or []) or 'nothing'}): {n['description']}"
                            for k, n in enumerate(todo, 1))
        msgs = [{"role": "user", "content": P3 % (self.ns, self.core_text(), used_defs, listing)}]
        mod = self.ns + "Words"
        for rnd in range(MAX_ROUNDS + 1):
            text = self.m.call("s3", SONNET, None, msgs=msgs)
            src = extract_lean(text)
            if src is None:
                msg = "no ```lean block in the reply"
            elif any(w in src for w in ("sorry", "axiom", "native_decide")):
                msg = "forbidden word (sorry, axiom or native_decide)"
            else:
                ok, out = self.work.build(mod, src)
                self.log["words_src"] = src
                if ok:
                    self.defined = {f"{self.ns}.{n['name']}" for n in todo if re.search(r"\b" + re.escape(n["name"]) + r"\b", src)}
                    self.log["words_compiled"] = {"repairs": rnd, "defined": len(self.defined), "asked": len(todo)}
                    return
                msg = "The compiler reported:\n\n" + out[:6000]
            msgs = msgs + [{"role": "assistant", "content": text}, {"role": "user", "content": msg + "\n\nFix the file. Reply with the whole corrected file in one ```lean code block."}]
        self.log["words_compiled"] = {"repairs": MAX_ROUNDS, "defined": 0, "asked": len(todo), "failed": True}

    def core_text(self):
        f = libindex.ROOT / "Organum" / "Core" / "Observation.lean"
        return f.read_text()

    # -- stage 4
    def stage4(self):
        cand = [it for it in self.items if it["kind"] == "data" and it["status"] is None and (it.get("s2") or {}).get("status") == "ok"]
        for it in self.items:        # items stage 2 ended with a reason
            o = it.get("s2") or {}
            if it["status"] is None and o.get("status") not in (None, "ok"):
                it["status"] = str(o["status"])
        used = sorted({w for it in cand for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str)})
        slotmap = self.work.slot_map()
        slotnote = "\n".join(f"-- {w} fills the {slotmap[w]} slot" for w in used if w in slotmap)
        defs = self.work.definitions(used) + "\n\n" + slotnote
        recs = []
        for i in range(0, len(cand), 30):
            b = cand[i:i + 30]
            blk = "\n".join(self.item_block([it]) + self._table_header(it) for it in b)
            out = self.m.json("s4", HAIKU, P4 % (defs + "\n\n-- words by name in this paper: " + ", ".join(used), blk))
            by = {it["id"]: it for it in b}
            for o in (out if isinstance(out, list) else []):
                if isinstance(o, dict) and o.get("item") in by:
                    by[o["item"]]["s4"] = o
        for it in cand:
            if "s4" not in it:
                it["omitted"] = "stage 4"
        self.items4 = cand
        self.build_records()

    def build_records(self):
        """Code writes the Lean records from the model's JSON; compile; repair the failing items (<= 3 rounds)."""
        for rnd in range(MAX_ROUNDS + 1):
            self.records = []
            live = [it for it in self.items4 if it["status"] is None and (it.get("s4") or {}).get("status") == "ok"]
            for it in self.items4:
                o = it.get("s4")
                if it["status"] is None and o and o.get("status") not in ("ok", None):
                    it["status"] = str(o["status"])
            n = 0
            for it in live:
                made = 0
                for r in (it["s4"].get("records") or []):
                    n += 1
                    rec = self.make_record(it, r, n)
                    if rec:
                        self.records.append(rec); made += 1
                if not made:
                    it["status"] = "failed check"
                    it.setdefault("notes", []).append("no record could be written (number or unit)")
            if not self.records:
                self.module_ok = True
                return
            src = self.records_lean()
            ok, out = self.work.build(self.ns + "Records", src)
            self.log["records_src"], self.log["records_compile_out"] = src, out[:3000]
            self.log.setdefault("records_rounds", []).append({"round": rnd, "ok": ok, "out": out[:600]})
            if ok:
                self.module_ok = True
                self.log["records_compiled"] = {"repairs": rnd, "records": len(self.records)}
                return
            errs = self.map_errors(out, src)
            if rnd == MAX_ROUNDS or errs is None:
                break
            failing = sorted({self.records[i]["item"] for i in errs})
            fix = []
            for iid in failing:
                it = next(x for x in self.items4 if x["id"] == iid)
                msgs = "\n".join(e[:400] for i in errs for e in errs[i] if self.records[i]["item"] == iid)
                fix.append(f"item {iid}: {self.item_block([it])}\nyou wrote: {it['s4']}\ncompiler: {msgs}")
            out2 = self.m.json("s4", self.model45, P4_FIX % "\n\n".join(fix))
            for o in (out2 if isinstance(out2, list) else []):
                it = next((x for x in self.items4 if x["id"] == (o or {}).get("item")), None)
                if it and iid_in(o, failing):
                    hist = it.setdefault("s4_rounds", [{"round": "main", "answer": it["s4"]}])
                    hist.append({"round": rnd + 1, "answer": o, "compiler": "\n".join(e[:400] for i in errs for e in errs[i] if self.records[i]["item"] == it["id"])})
                    if self.FIX_WND_REASON and o.get("status") == "word not definable":
                        o = dict(o, status=self.FIX_WND_REASON)
                    it["s4"] = o
            self.log.setdefault("record_repairs", 0)
            self.log["record_repairs"] += 1
        # still failing: every item with an uncompiled record ends as "no compile after 3 rounds"
        errs = self.map_errors(out, src) or {}
        bad_items = {self.records[i]["item"] for i in errs} if errs else {r["item"] for r in self.records}
        for it in self.items4:
            if it["id"] in bad_items:
                it["status"] = "no compile after 3 rounds"
        self.records = [r for r in self.records if r["item"] not in bad_items]
        if self.records:
            src = self.records_lean()
            ok, out = self.work.build(self.ns + "Records", src)
            self.module_ok = ok
        else:
            self.module_ok = True

    def make_record(self, it, r, n):
        if not isinstance(r, dict) or not isinstance(r.get("types"), dict):
            return None
        raw = r.get("number")
        if r.get("cell") and self.numbered:
            raw = self._cell_text(str(r["cell"]))
        parts = num_parts(str(raw)) if raw is not None else None
        if not parts:
            return None
        v, dec = parts
        ue = unit_expr(r.get("unit") or {}, dec)
        if not ue or not all(isinstance(r["types"].get(s), str) for s in "SPCM"):
            return None
        kind = r.get("obs_kind") if r.get("obs_kind") in ("measurement", "simulation", "summary", "copy") else "simulation"
        name = f"r{n}_{lean_name(it['id'])}"
        return {"name": name, "item": it["id"], "unit": it["unit"], "quote": it["quote"], "number": str(raw).strip(), "v": v,
                "types": r["types"], "exprs": {k: str(r.get(k) or "⟨⟩") for k in ("subject", "property", "conditions", "method")},
                "unit_expr": ue, "obs_kind": kind, "id": n}

    def records_lean(self):
        body = []
        for r in self.records:
            q = r["quote"].replace("-/", "- /").replace("/-", "/ -")[:300]
            t, e = r["types"], r["exprs"]
            body.append(f"/-- [{r['unit']}] {q} -/\ndef {r['name']} : Organum.Obs {t['S']} {t['P']} {t['C']} {t['M']} {r['unit_expr']} :=\n"
                        f"  {{ id := ⟨{r['id']}⟩, subject := {e['subject']}, property := {e['property']}, conditions := {e['conditions']},\n"
                        f"    method := {e['method']}, value := ⟨{r['v']}⟩, source := {self.ns}Src, kind := .{r['obs_kind']}, derivedFrom := [] }}\n")
        head = "import Organum\n"
        imps = self.work.imports_for("\n".join(body) + " " + " ".join(self.vocab_text()))
        if self.defined and f"{self.ns}Words" not in imps:
            imps += f"import Reading.{self.ns}Words\n"
        pre = (head + imps + f"\n/-- the paper -/\ndef {self.ns}Src : Organum.Source := ⟨{self.src_id}⟩\n\n")
        self._pre_lines = pre.count("\n")
        return pre + "\n".join(body)

    def vocab_text(self):
        return [w for it in self.items for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str)]

    def map_errors(self, out: str, src: str):
        """{record index: [messages]} from compiler output, or None if an error lies outside the records."""
        lines = src.splitlines()
        starts = [i for i, l in enumerate(lines, 1) if l.startswith("/-- [")]
        if len(starts) != len(self.records):
            return None
        spans = [(st, (starts[k + 1] - 1 if k + 1 < len(starts) else len(lines) + 1)) for k, st in enumerate(starts)]
        res = {}
        for m in re.finditer(r"\.lean:(\d+):\d+: error(?:\([^)]*\))?: ?([^\n]*)", out):
            ln = int(m.group(1))
            k = next((k for k, (a, b) in enumerate(spans) if a <= ln <= b), None)
            if k is None:
                return None
            res.setdefault(k, []).append(m.group(2))
        return res or None

    # -- stage 5
    def stage5(self):
        claims = [it for it in self.items if it["kind"] == "claim" and it["status"] is None and (it.get("s2") or {}).get("status") == "ok"]
        for it in self.items:
            o = it.get("s2") or {}
            if it["kind"] == "claim" and it["status"] is None and o.get("status") not in (None, "ok"):
                it["status"] = str(o["status"])
        if not claims:
            return
        if not self.records:
            for it in claims:
                it["status"] = "word not definable"; it["notes"] = ["no records to state the claim over"]
            return
        listing = "\n".join(f"{r['name']} : value {r['v']} ({r['number']}), unit {r['unit_expr']}, about {r['exprs']['subject']}, "
                            f"{r['types']['P']}; from [{r['unit']}]" + r.get("extent_note", "") for r in self.records)[:60000]
        imports = f"import Reading.{self.ns}Records\n" + (f"import Reading.{self.ns}Words\n" if self.defined else "")
        base = "import Organum\n" + "".join(l + "\n" for l in dict.fromkeys((self.work.imports_for(listing) + imports).splitlines()))

        def one(it):
            prompt = P5 % (listing, imports, it["id"], it["quote"], it["what"])
            msgs = [{"role": "user", "content": prompt}]
            for rnd in range(MAX_ROUNDS + 1):
                text = self.m.call("s5", self.model45, None, msgs=msgs)
                reason = re.search(r"--\s*REASON:\s*([a-z ]+)", text)
                if reason and not extract_lean(text):
                    r = reason.group(1).strip()
                    return {"item": it["id"], "outcome": None, "reason": r if r in REASONS else "out of scope", "rounds": rnd}
                src = extract_lean(text)
                if src is None:
                    msg = "no ```lean block in the reply"
                else:
                    src = re.sub(r"^import Organum\s*\n", "", src, count=1, flags=re.M)
                    src = re.sub(r"^import Reading\.\S+\s*\n", "", src, flags=re.M)
                    full = base + src
                    forb = re.search(r"\b(sorry|axiom|native_decide)\b", src)
                    ok, out = (False, "forbidden word: " + forb.group(1)) if forb else self.work.check(full)
                    oc = re.search(r"--\s*OUTCOME:\s*(proved|disproved|open)", src)
                    shape = None
                    if ok:
                        has_p = re.search(r"theorem\s+proof\s*:\s*stmt\b", src) is not None
                        has_d = re.search(r"theorem\s+disproof\s*:\s*¬\s*stmt\b", src) is not None
                        has_s = re.search(r"def\s+stmt\s*:\s*Prop", src) is not None
                        if not has_s:
                            shape = "the file must contain `def stmt : Prop := ...`"
                        elif has_p and not has_d:
                            outcome = "proved"
                        elif has_d and not has_p:
                            outcome = "disproved"
                        elif not has_p and not has_d:
                            outcome = "open"
                        else:
                            shape = "give only one of `proof` and `disproof`"
                        if not shape:
                            return {"item": it["id"], "outcome": outcome, "lean": src, "stmt": stmt_of(src), "rounds": rnd,
                                    "declared": oc.group(1) if oc else None}
                    msg = shape or ("The compiler reported:\n\n" + out[:5000])
                msgs = msgs + [{"role": "assistant", "content": text}, {"role": "user", "content": msg + "\n\nFix the file. Reply with the whole corrected file in one ```lean code block."}]
            return {"item": it["id"], "outcome": None, "reason": "no compile after 3 rounds", "rounds": MAX_ROUNDS}

        first = one(claims[0])                  # alone, so that the calls after it find the records in the cache
        with ThreadPoolExecutor(4) as ex:
            self.claims = [first] + list(ex.map(one, claims[1:]))
        by = {it["id"]: it for it in claims}
        for c in self.claims:
            if c.get("reason"):
                by[c["item"]]["status"] = c["reason"]

    # -- stage 6
    def stage6(self):
        """Code: digits of each value appear in its quoted sentence. Haiku: back-translate, then judge against the sentence."""
        for r in self.records:
            r["digits_ok"] = value_sig(r["v"]) in digits_in(self.units[r["unit"]]["text"]) if r["unit"] in self.units else value_sig(r["v"]) in digits_in(r["quote"])
        for r in self.records:
            r["fields"] = f"subject {r['exprs']['subject']} : {r['types']['S']}; property {r['types']['P']}; conditions {r['exprs']['conditions']}; method {r['exprs']['method']}; value {r['number']} in unit {r['unit_expr']}"
        self.judge(self.records, lambda r: r["fields"], lambda r: self.quote_of(r["unit"], r["quote"]))
        solid = [c for c in self.claims if c.get("outcome")]
        by = {it["id"]: it for it in self.items}
        for c in solid:
            c["quote"] = by[c["item"]]["quote"]
            c["vacuous_code"] = not re.search(r"\br\d+_", c["stmt"] or "")
        self.judge(solid, lambda c: "Lean statement: " + (c["stmt"] or ""), lambda c: c["quote"])

    def quote_of(self, unit_id, quote):
        """What the judge is shown: the sentence, or for a table row the caption, header row and row."""
        u = self.units.get(unit_id or "")
        if u and u["kind"] == "row":
            t = next(t for t in self.parsed["tables"] if t["id"] == u["table"])
            return f"[Table {t['label']}: {t['caption'][:200]}] header: {self.units[t['rows'][0]]['text']} ; row: {u['text']}"
        return quote

    def judge(self, objs, show, quote, size=25):
        for i in range(0, len(objs), size):
            b = objs[i:i + size]
            ids = {f"X{k}": o for k, o in enumerate(b)}
            a = self.m.json("s6", HAIKU, P6A % "\n".join(f"{k}: {show(o)}" for k, o in ids.items()))
            says = {x.get("id"): x.get("says", "") for x in (a if isinstance(a, list) else []) if isinstance(x, dict)}
            j = self.m.json("s6", HAIKU, P6B % "\n".join(f"{k}: sentence: \"{quote(o)}\"\n    restatement: \"{says.get(k, '')}\"" for k, o in ids.items()))
            ver = {x.get("id"): x for x in (j if isinstance(j, list) else []) if isinstance(x, dict)}
            for k, o in ids.items():
                v = ver.get(k, {})
                o["says"], o["verdict"], o["vacuous"] = says.get(k, ""), v.get("verdict", "unclear"), bool(v.get("vacuous"))
                o["why"] = v.get("why", "")

    def flagged(self, o) -> bool:
        return (o.get("digits_ok") is False) or o.get("verdict") == "different" or o.get("vacuous") or o.get("vacuous_code")

    # -- stage 7
    def ledger(self):
        by = {it["id"]: it for it in self.items}
        for it in self.items:
            if self.verify and it.get("omitted") and it["status"] is None:
                it["status"] = "failed check"; it.setdefault("notes", []).append("omitted by " + it["omitted"])
        rec_by_item: dict[str, list] = {}
        for r in self.records:
            rec_by_item.setdefault(r["item"], []).append(r)
        if self.verify:
            for iid, rs in rec_by_item.items():
                if all(self.flagged(r) for r in rs):
                    by[iid]["status"] = "failed check"; by[iid]["notes"] = ["every record flagged by stage 6"]
                else:
                    by[iid]["status"] = "record"
            for c in self.claims:
                if c.get("outcome"):
                    it = by[c["item"]]
                    it["status"] = "failed check" if self.flagged(c) else "claim " + c["outcome"]
                    if it["status"] == "failed check":
                        it["notes"] = ["claim flagged by stage 6"]
        else:
            for iid in rec_by_item:
                by[iid]["status"] = "record"
            for c in self.claims:
                if c.get("outcome"):
                    by[c["item"]]["status"] = "claim " + c["outcome"]
        # duplicates of items: the named item must exist
        for it in self.items:
            if it["status"] and it["status"].startswith("duplicate of"):
                ref = it["status"].split("of", 1)[1].strip()
                if ref in by and ref != it["id"]:
                    it["status"] = "duplicate of item"; it["dup_of"] = ref
                else:
                    it["status"] = "failed check"; it.setdefault("notes", []).append("duplicate of an item that does not exist")
        # a stated "no value stated" must be true: the unit has no number
        for it in self.items:
            if it["status"] == "no value stated" and it["unit"] and digits_in(self.units[it["unit"]]["text"]) and it["kind"] == "data":
                it["notes"] = (it.get("notes") or []) + ["sentence holds a number"]
        out = {"items_in": len(self.items), "record": 0, "claim proved": 0, "claim disproved": 0, "claim open": 0, "reasons": {}, "no_status": 0}
        for it in self.items:
            s = it["status"]
            if s is None:
                out["no_status"] += 1
            elif s in out and s != "reasons":
                out[s] += 1
            elif s in REASONS:
                out["reasons"][s] = out["reasons"].get(s, 0) + 1
            else:
                raise LedgerError(f"item {it['id']}: unknown status {s!r}")
        n_out = out["record"] + out["claim proved"] + out["claim disproved"] + out["claim open"] + sum(out["reasons"].values())
        out["items_out"] = n_out
        out["closes"] = (n_out == out["items_in"] and out["no_status"] == 0)
        self.log["ledger"] = out
        if self.verify and not out["closes"]:
            raise LedgerError(f"{self.key}: ledger does not close: {out}")
        return out

    # -- all
    def run(self):
        self.stage1()
        self.stage2()
        self.stage3()
        self.stage4()
        self.stage5()
        if self.verify:
            self.stage6()
        return self.ledger()

    def result(self) -> dict:
        return {"paper": self.key, "tag": self.tag, "items": self.items, "records": self.records, "claims": self.claims,
                "log": self.log, "new_words": self.new_words, "units": {k: v["text"] for k, v in self.units.items()},
                "ns": self.ns}


def iid_in(o, failing):
    return (o or {}).get("item") in failing


def extract_lean(text: str):
    m = re.findall(r"```(?:lean4?|lean)?\s*\n(.*?)```", text, re.S)
    return max(m, key=len) if m else None


def stmt_of(src: str) -> str:
    m = re.search(r"def\s+stmt\s*:\s*Prop\s*:=(.*?)(?=\n(?:theorem|/--|--|\Z)|\Z)", src, re.S)
    return m.group(1).strip() if m else ""

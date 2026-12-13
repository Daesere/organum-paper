"""MAT-READ-4a: the 3d reader with one stage-2 decision per block, and values that are exact, a range or a bound.

 blocks   each parsed table is a block; in prose the numbers of one paragraph are a block, which the model splits by source.
          One decision per block fixes source (this paper or a cited one), obtained (measured, computed, copied), method, shared
          conditions, unit and what rows and columns stand for. A number gives only what differs from its block
 units    from the item, else the unit the paper's text gives for that quantity (`unit_from: text`), else "unstated"
 values   a number is the value, the lower end of a range (the upper end is another listed number) or a bound
 stage 4 and the judge's restatement take source and method from the block; code sets the record's kind from `obtained`
Models see text built here and in staged_3d only.
"""
from __future__ import annotations

import collections

from . import llm, staged, staged_3d
from .llm import HAIKU
from .staged import lean_name, num_parts, value_sig

P2B = """You are choosing the library words for every number of a materials-science paper, before each number is written as a Lean
observation. Every number listed below must end in exactly one way; none is skipped.

An observation has four typed slots: subject (what the value is about), property (which quantity), conditions (what the value
depends on) and method (how it was obtained), plus a unit. A word is a type that fills a slot or a named value of such a type. The
library index below has one line per word: module | name | kind [fills slot] | type | documentation.

The numbers are grouped in blocks. A parsed table is one block. In prose, the numbers of one paragraph are one block; if they come
from different sources, give one block per source and name them <block>.1, <block>.2 and so on. For each block give ONE decision that
holds for its numbers:
- `source`: "this paper", or the cited source as the text marks it (for example "[cite R80]");
- `obtained`: "measured", "computed" or "copied" (taken from the cited source);
- `method` and `conditions`: the words the block's numbers share, chosen like any word below;
- `unit` and `symbol`, and `unit_from`;
- `rows` and `columns`: what the rows and the columns stand for (empty in prose).
Each number then gives only what differs from its block: leave a key out when the block's answer holds for the number.

For each number give its `role`:
- "observation": the number is a value of a property of a material or system (measured, computed, a summary statistic, or copied
  from cited work). It will become a record.
- "condition": the number is a setting or condition under which ANOTHER listed number holds (a temperature, pressure, field, cutoff,
  threshold, composition or size of the system the other value is for). Give `of`: the id of the listed number it qualifies. It will be
  written into that number's conditions.
- "not a value": the number is a reference, figure, table, equation or section number, a year, a count of papers, or part of a name
  or formula (the 2 of MoS2). Give `why`.
For an observation give `words`: its `subject` and `property`, and `method` or `conditions` only where they differ from the block's.
Each word is a qualified index name (for example "Hasnip2014.Crystal"), "PUnit" only if the paper says nothing about the slot, or
"new:<CamelCaseName>" when no index word means the same thing. REUSE FIRST: an index word that means the same thing, whatever its
name. Never give "none". For every new word give an entry in `new` (of the block or the number that uses it): its name, slot
(subject|property|conditions|method), a one-sentence description with the fields or constructors it needs, and `depends_on`, the
names of other new words it is built from.

The property is the quantity the number is, as the paper reports it: what was measured or computed, not a quantity it is later used to estimate or compare with; how it was obtained goes in method. When several index words fit, take the most specific one whose documentation matches, and list the other fitting words in `alternatives`.

Give the unit: an available unit word below when it is exactly the unit, else "new:<CamelCaseName>" with its `symbol` as written. Take
the unit the item states (the sentence, or the table's row label, column header or caption), with `unit_from` "item"; else the unit the
paper's text gives for that quantity, with `unit_from` "text"; else give unit "unstated". A number takes Dimensionless only when the
text says it is a ratio, count or other pure number.

A number may be a bound or one end of a range: give `extent` "below" or "above" when the text states it as an upper or a lower bound
of the value; for a range give `extent` "range" on the lower end, with `to` the id of the listed number that is the upper end.
Otherwise leave `extent` out.

Unit words (name | symbols):
%s

The paper's methods section (first part):
<methods>
%s
</methods>

Reply with one JSON object in a single ```json block, every number exactly once:
{"blocks": [{"block": "T1", "source": "this paper", "obtained": "computed", "method": "...", "conditions": "...", "unit": "<unit word or new:Name>",
   "symbol": "<unit as written, empty for a pure number>", "unit_from": "item|text", "rows": "...", "columns": "...", "new": []}],
 "numbers": [{"item": "S12.v1", "block": "T1", "role": "observation|condition|not a value", "of": "<id, for a condition>",
   "why": "<for not a value>", "what": "<short plain description of what the number is>", "words": {"subject": "...", "property": "..."},
   "new": [{"name": "...", "slot": "...", "description": "...", "depends_on": []}], "alternatives": []}]}
""" + llm.CUT + """%s

<index>
%s
</index>

<numbers>
%s
</numbers>"""

SHARED = ("method", "conditions")


class Reader4a(staged_3d.Reader3d):
    batch_items = 60              # a call takes whole blocks up to this many numbers; a larger block goes alone

    # ------------------------------------------------------------------------------------------------ blocks
    def block_id(self, uid: str) -> str:
        u = self.units[uid]
        if u["kind"] == "row":
            return u["table"]
        return f"P{u['par']}" if u.get("par") else uid

    def block_batches(self, items: list) -> list[list]:
        groups = collections.OrderedDict()
        for it in items:
            groups.setdefault(self.block_id(it["unit"]), []).append(it)
        out: list[list] = []
        for its in groups.values():
            if out and len(out[-1]) + len(its) <= self.batch_items:
                out[-1] += its
            else:
                out.append(list(its))
        return out

    def block_prompt(self, extra: str, b: list, idx: str) -> str:
        parts = []
        for one in self.block_batches_of(b):
            bid = self.block_id(one[0]["unit"])
            parts.append(f"[block {bid}]\n" + "\n\n".join(f"[{uid}] {self.unit_context(uid)}\n" + self._caption_of(uid) + "numbers:\n"
                         + "\n".join(self.number_line(it) for it in its) for uid, its in self.blocks(one)))
        return P2B % (self.unit_block(), self.methods or "(none found)", extra, self.index_for(b, idx), "\n\n".join(parts))

    def block_batches_of(self, items: list) -> list[list]:
        groups = collections.OrderedDict()
        for it in items:
            groups.setdefault(self.block_id(it["unit"]), []).append(it)
        return list(groups.values())

    def stage2(self):
        idx = self.work.index_lines(members=self.members)
        live = [it for it in self.items if it["kind"] == "data" and it["status"] is None]
        seen_new: dict[str, dict] = {}
        self.decisions: dict[str, dict] = {}

        def note(entries):
            for n in entries or []:
                if isinstance(n, dict) and n.get("name") and lean_name(str(n["name"])) not in seen_new:
                    n = {k: n.get(k) for k in ("name", "slot", "description", "depends_on")}
                    n["name"] = lean_name(str(n["name"]))
                    n["depends_on"] = [lean_name(str(x)) for x in (n.get("depends_on") or [])]
                    seen_new[n["name"]] = n

        for rnd in range(2):
            pending = [it for it in live if "s2" not in it]
            for b in self.block_batches(pending):
                extra = ("\nNew words proposed so far for this paper (reuse these names instead of proposing the same thing again): "
                         + "; ".join(f"{n['name']} ({n['slot']}): {n['description']}"[:160] for n in seen_new.values())) if seen_new else ""
                out = self.m.json("s2", HAIKU, self.block_prompt(extra, b, idx))
                out = out if isinstance(out, dict) else {}
                blocks = {str(x["block"]): x for x in (out.get("blocks") or []) if isinstance(x, dict) and x.get("block")}
                for x in blocks.values():
                    note(x.get("new"))
                self.decisions.update(blocks)
                by = {it["id"]: it for it in b}
                for o in (out.get("numbers") or []):
                    if not isinstance(o, dict) or o.get("item") not in by:
                        continue
                    it = by[o["item"]]
                    self.merge_block(it, o, blocks)
                    note(o.get("new"))
            if all("s2" in it for it in live):
                break
        self.new_words = list(seen_new.values())
        for it in live:
            if "s2" not in it:
                it["omitted"] = "stage 2"
        self.log["counts"]["stage2_omitted"] = sum(1 for it in live if "s2" not in it)
        self.log["counts"]["alternatives_listed"] = sum(1 for it in live if (it.get("s2") or {}).get("alternatives"))
        self.log["blocks"] = self.decisions
        self.apply_roles()
        self.apply_ranges()

    def merge_block(self, it: dict, o: dict, blocks: dict):
        """The number's answer with its block's filled in where it gives none. A block named wrongly or not at all is looked up by the
        number's own block id (only if that leads to one decision)."""
        own = self.block_id(it["unit"])
        bid = str(o.get("block") or "")
        if bid not in blocks:
            near = [k for k in blocks if k == own or k.startswith(own + ".")]
            bid = near[0] if len(near) == 1 else ""
        b = blocks.get(bid) or {}
        if not b:
            it.setdefault("notes", []).append("no block decision")
        o = dict(o)
        w = dict(o.get("words")) if isinstance(o.get("words"), dict) else {}
        for slot in SHARED:
            if not w.get(slot):
                w[slot] = b.get(slot)
        o["words"] = w
        for k in ("unit", "symbol", "unit_from"):
            if k not in o or (k == "unit" and not o[k]):
                o[k] = b.get(k)
        it["s2"] = o
        it["what"] = str(o.get("what") or "")[:300]
        it["block"] = {"id": bid, **{k: str(b.get(k) or "") for k in ("source", "obtained", "rows", "columns")}}
        if str(o.get("unit_from") or "").strip().lower() == "text" and str(o.get("unit") or "").lower() != "unstated":
            it["unit_from"] = "text"
            it.setdefault("notes", []).append("unit_from: text")

    def apply_ranges(self):
        """The upper end of a range is not a record of its own: it is written into the lower end's record."""
        by = self.by_id()
        for it in self.items:
            o = it.get("s2") or {}
            if it["status"] is not None or str(o.get("extent") or "").lower() != "range":
                continue
            hi = by.get(str(o.get("to") or ""))
            if hi and hi is not it and hi["kind"] == "data" and hi["values"] and not hi.get("condition_of"):
                it["range_to"] = hi["id"]
                hi.update(condition_of=it["id"], range_end=True, status=None)
            else:
                it["status"] = "failed check"; it.setdefault("notes", []).append(f"range up to {o.get('to')!r}, which is not another listed number")

    # ------------------------------------------------------------------------------------------------ stages 4 and 6
    def _words_line(self, it):
        line = super()._words_line(it)
        b = it.get("block") or {}
        if b.get("source") or b.get("obtained"):
            line += f"\n    its block: source: {b.get('source') or '?'}; obtained: {b.get('obtained') or '?'}"
        ext = str((it.get("s2") or {}).get("extent") or "").lower()
        if it.get("range_to"):
            line += f"\n    the lower end of a range up to \"{self.by_id()[it['range_to']]['values'][0]['text']}\""
        elif ext in ("below", "above"):
            line += f"\n    a bound: the value lies {ext} this number"
        return line

    def make_record(self, it, r, n):
        rec = super().make_record(it, r, n)
        if rec is None:
            return None
        b = it.get("block") or {}
        got = b.get("obtained", "").lower()
        if got == "copied":
            rec["obs_kind"] = "copy"
        elif got == "measured":
            rec["obs_kind"] = "measurement"
        elif got == "computed" and rec["obs_kind"] != "summary":
            rec["obs_kind"] = "simulation"
        rec["source_note"], rec["unit_from"] = b.get("source", ""), it.get("unit_from", "item")
        ext = str((it.get("s2") or {}).get("extent") or "").lower()
        if it.get("range_to"):
            hi = self.by_id()[it["range_to"]]["values"][0]
            lo_v, lo_d = num_parts(str(it["values"][0]["num"]))
            parts = num_parts(str(hi["num"]))
            if not parts:
                return None
            dec = max(lo_d, parts[1])
            lo_v, hi_v = lo_v * 10 ** (dec - lo_d), parts[0] * 10 ** (dec - parts[1])
            if not lo_v < hi_v:
                return None
            rec.update(v=lo_v, unit_expr=f"({rec['unit_word']} ({-dec}))", extent="range", hi=str(hi["num"]).strip(), hi_v=hi_v,
                       extent_note=f" (lower end of a range up to {hi_v})")
        elif ext in ("below", "above"):
            rec.update(extent=ext, extent_note=" (upper bound)" if ext == "below" else " (lower bound)")
        return rec

    def record_body(self, r) -> str:
        body = super().record_body(r)
        ext = r.get("extent")
        if not ext:
            return body
        lean = f".range ⟨{r['hi_v']}⟩" if ext == "range" else f".{ext}"
        return body.replace("derivedFrom := [] }", f"derivedFrom := [], extent := {lean} }}")

    def digits_ok(self, r: dict, span: str) -> bool:
        if r.get("extent") != "range":
            return super().digits_ok(r, span)
        have = staged.digits_in(span)                       # the written ends: `v` may carry zeros added to share a scale
        return all(value_sig(num_parts(x)[0]) in have for x in (r["number"], r["hi"]))

    def fields_of(self, r: dict) -> str:
        fields = super().fields_of(r)
        value = f"value {r['number']} {r['unit_h']}"
        said = {"range": f"value between {r['number']} and {r.get('hi')} {r['unit_h']}",
                "below": f"value below {r['number']} {r['unit_h']}", "above": f"value above {r['number']} {r['unit_h']}"}.get(r.get("extent"), value)
        src = r.get("source_note") or ""
        return fields.replace(value, said) + (f"; source: {src}" if src else "") + f"; kind: {r['obs_kind']}"

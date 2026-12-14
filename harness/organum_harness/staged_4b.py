"""MAT-READ-4b: the 4a block reader with voted block decisions and label overrides.

 labels   a block says which slot its rows and its columns stand for, and that slot's word for each label; a number takes the word
          of its own row or column label, and the block's value for the slot is only the default where it has no label
 votes    three stage-2 samples of the block decisions; each field takes the majority, ties keep the first sample (the unit: the
          majority of the samples that give one, since 5f). The per-number
          answers come from one sample made after the vote, given the voted blocks. All three samples and the vote are logged
The index is in the prompt's constant part, so the calls of a paper read it from the cache.
"""
from __future__ import annotations

import collections
import json
import re

from . import llm, staged_4a
from .llm import HAIKU
from .staged import lean_name

SLOTS = ("subject", "property", "conditions", "method")
AXES = (("rows", "row_words", "row"), ("columns", "column_words", "column"))
FIELDS = ("source", "obtained", "method", "conditions", "unit", "rows", "columns")
VOTES = 3


def _head() -> str:
    """4a's constant part, with the rows and columns bullet naming a slot, the index moved up and the reply format left to the tail."""
    head = staged_4a.P2B.split(llm.CUT)[0]
    old = "- `rows` and `columns`: what the rows and the columns stand for (empty in prose).\n"
    new = ('- `rows` and `columns`: the slot the row labels and the column labels stand for: "method", "conditions", "subject",\n'
           '  "property", or "" when they stand for none of these (and in prose);\n'
           '- `row_words` and `column_words`: where `rows` or `columns` names a slot, that slot\'s word for each label, as\n'
           '  {"<label>": "<word>"}. A number takes the word of its own label; the block\'s value is for numbers with no such label.\n')
    assert head.count(old) == 1
    head = head.replace(old, new)
    return head[:head.index("Reply with one JSON object")] + "<index>\n%s\n</index>\n"


P2H = _head()
P2TAIL = """%s

<numbers>
%s
</numbers>

"""
BLOCK_SHAPE = ('{"block": "T1", "source": "this paper", "obtained": "computed", "method": "...", "conditions": "...", "unit": "<unit word or new:Name>",\n'
               '   "symbol": "<unit as written, empty for a pure number>", "unit_from": "item|text", "rows": "...", "columns": "...",\n'
               '   "row_words": {"<label>": "<word>"}, "column_words": {"<label>": "<word>"}, "new": []}')
ASK_BLOCKS = ('Give the block decisions only. Reply with one JSON object in a single ```json block:\n{"blocks": [' + BLOCK_SHAPE + ']}')
ASK_NUMBERS = """The block decisions for these numbers are fixed:
<blocks>
%s
</blocks>
Reply with one JSON object in a single ```json block, every number exactly once:
{"numbers": [{"item": "S12.v1", "block": "T1", "role": "observation|condition|not a value", "of": "<id, for a condition>",
   "why": "<for not a value>", "what": "<short plain description of what the number is>", "words": {"subject": "...", "property": "..."},
   "new": [{"name": "...", "slot": "...", "description": "...", "depends_on": []}], "alternatives": []}]}"""


def norm(x) -> str:
    """A field's value as the vote compares it."""
    return re.sub(r"[\s\[\]]+", " ", str(x or "")).strip().lower()


def label_key(x) -> str:
    return re.sub(r"[^a-z0-9]", "", str(x or "").lower())


def lookup(words: dict, label: str):
    """The word a block gives for a cell's label: the same text, else the one listed label contained in it (or containing it)."""
    have = {label_key(k): v for k, v in (words or {}).items() if label_key(k) and v}
    lab = label_key(label)
    if not lab:
        return None
    if lab in have:
        return have[lab]
    near = {v for k, v in have.items() if k in lab or lab in k}
    return near.pop() if len(near) == 1 else None


def entries_of(sample: dict, base: str) -> list[dict]:
    """A sample's decisions for one table or paragraph, in the order given (ids base, base.1, base.x, baseb)."""
    pat = re.compile(re.escape(base) + r"($|\D)")
    return [x for x in sample.values() if pat.match(str(x["block"]))]


def majority(values: list):
    """The index of the first sample holding the value at least two hold; with no majority, the first sample."""
    keys = [norm(v) for v in values]
    best, n = collections.Counter(keys).most_common(1)[0]
    return keys.index(best) if n >= 2 else 0


def vote(samples: list[dict], base: str) -> tuple[list[dict], dict]:
    """(the voted decisions of one base block, what differed). The number of sub-blocks is voted first; the fields are voted over
    the samples that have that number, sub-block by sub-block in the order given."""
    per = [entries_of(s, base) for s in samples]
    counts = [len(x) for x in per]
    n = counts[majority(counts)] or max(counts, key=bool)
    pool = [x for x in per if len(x) == n]
    differ, out = set(), []
    if len(set(counts)) > 1:
        differ.add("number of sub-blocks")
    for i in range(n):
        have = [x[i] for x in pool]
        d = {"block": have[0]["block"]}
        for f in FIELDS:
            vals = [x.get(f) for x in have]
            # MAT-READ-5f: "unstated" only when no sample gives a unit, else the majority of those that do
            pool_f = [x for x in have if norm(x.get(f)) not in ("", "unstated")] or have if f == "unit" else have
            win = pool_f[majority([x.get(f) for x in pool_f])]
            d[f] = win.get(f)
            if len({norm(v) for v in vals}) > 1:
                differ.add(f)
            if f == "unit":
                d["symbol"], d["unit_from"] = win.get("symbol"), win.get("unit_from")
        for _, key, _ in AXES:
            maps = [x.get(key) if isinstance(x.get(key), dict) else {} for x in have]
            labels = list(dict.fromkeys(label_key(k) for m in maps for k in m))
            d[key] = {}
            for lab in labels:
                vals = [next((v for k, v in m.items() if label_key(k) == lab), None) for m in maps]
                written = next(k for m in maps for k in m if label_key(k) == lab)
                win = vals[majority(vals)]
                if win:
                    d[key][written] = win
                if len({norm(v) for v in vals}) > 1:
                    differ.add(key)
        out.append(d)
    return out, {"unanimous": not differ, "differ": sorted(differ), "counts": counts}


class Reader4b(staged_4a.Reader4a):
    s2_model = HAIKU          # the model of the block samples and of the numbers call

    def numbers_text(self, b: list) -> str:
        parts = []
        for one in self.block_batches_of(b):
            parts.append(f"[block {self.block_id(one[0]['unit'])}]\n" + "\n\n".join(
                f"[{uid}] {self.unit_context(uid)}\n" + self._caption_of(uid) + "numbers:\n" + "\n".join(self.number_line(it) for it in its)
                for uid, its in self.blocks(one)))
        return "\n\n".join(parts)

    def head(self, idx: str) -> str:
        return self.filled(P2H % (self.unit_block(), self.methods or "(none found)", idx))

    def block_prompt(self, extra: str, b: list, idx: str) -> str:
        """The prompt of one block sample."""
        return self.head(idx) + llm.CUT + P2TAIL % (extra, self.numbers_text(b)) + ASK_BLOCKS

    def numbers_prompt(self, extra: str, b: list, idx: str, blocks: list[dict]) -> str:
        return self.head(idx) + llm.CUT + P2TAIL % (extra, self.numbers_text(b)) + ASK_NUMBERS % json.dumps([self.without_method(x) for x in blocks], ensure_ascii=False)

    def stage2(self):
        idx = self.work.index_lines(members=self.members)
        live = [it for it in self.items if it["kind"] == "data" and it["status"] is None]
        seen_new: dict[str, dict] = {}
        self.decisions: dict[str, dict] = {}
        votes: dict[str, dict] = {}

        def note(entries):
            for n in entries or []:
                if isinstance(n, dict) and n.get("name") and lean_name(str(n["name"])) not in seen_new:
                    n = {k: n.get(k) for k in ("name", "slot", "description", "depends_on")}
                    n["name"] = lean_name(str(n["name"]))
                    n["depends_on"] = [lean_name(str(x)) for x in (n.get("depends_on") or [])]
                    seen_new[n["name"]] = n

        def ask(prompt):
            out = self.m.json("s2", self.s2_model, prompt)
            return out if isinstance(out, dict) else {}

        for rnd in range(2):
            pending = [it for it in live if "s2" not in it]
            for b in self.block_batches(pending):
                extra = ("\nNew words proposed so far for this paper (reuse these names instead of proposing the same thing again): "
                         + "; ".join(f"{n['name']} ({n['slot']}): {n['description']}"[:160] for n in seen_new.values())) if seen_new else ""
                bases = [self.block_id(one[0]["unit"]) for one in self.block_batches_of(b)]
                new = [x for x in bases if x not in votes]
                if new:                                     # a number left out of a reply is asked again under the same blocks
                    prompt = self.block_prompt(extra, b, idx)
                    samples = []
                    for _ in range(VOTES):
                        out = ask(prompt)
                        samples.append({str(x["block"]): x for x in (out.get("blocks") or []) if isinstance(x, dict) and x.get("block")})
                    for s in samples:
                        for x in s.values():
                            note(x.get("new"))
                    for base in new:
                        voted, how = vote(samples, base)
                        votes[base] = {"samples": [entries_of(s, base) for s in samples], "voted": voted, **how}
                blocks = {str(x["block"]): x for base in bases for x in votes[base]["voted"]}
                self.decisions.update(blocks)
                out = ask(self.numbers_prompt(extra, b, idx, list(blocks.values())))
                by = {it["id"]: it for it in b}
                for o in (out.get("numbers") or []):
                    if not isinstance(o, dict) or o.get("item") not in by:
                        continue
                    self.merge_block(by[o["item"]], o, blocks)
                    note(o.get("new"))
            if all("s2" in it for it in live):
                break
        self.new_words = list(seen_new.values())
        for it in live:
            if "s2" not in it:
                it["omitted"] = "stage 2"
        self.log["counts"]["stage2_omitted"] = sum(1 for it in live if "s2" not in it)
        self.log["counts"]["alternatives_listed"] = sum(1 for it in live if (it.get("s2") or {}).get("alternatives"))
        self.log["counts"]["blocks_voted"] = len(votes)
        self.log["counts"]["blocks_not_unanimous"] = sum(not v["unanimous"] for v in votes.values())
        self.log["counts"]["labels_without_a_word"] = sum(bool(it.get("label_missing")) for it in live)
        self.log["blocks"], self.log["block_votes"] = self.decisions, votes
        self.apply_roles()
        self.apply_ranges()

    def merge_block(self, it: dict, o: dict, blocks: dict):
        """4a's merge, then: a source or obtained the number gives itself, and the words of its row and column labels."""
        super().merge_block(it, o, {k: self.without_method(v) for k, v in blocks.items()})
        for k in ("source", "obtained"):
            if o.get(k):
                it["block"][k] = str(o[k])
        b = blocks.get(it["block"]["id"]) or {}
        for axis, key, part in AXES:
            slot = norm(b.get(axis))
            if slot not in SLOTS or not it["cells"]:
                continue
            found = self.named_cell(it["cells"][0])
            if not found or not found[0].get(part):
                continue                                    # no such label: the block's value stands
            word = lookup(b.get(key), found[0][part])
            if word:
                it["s2"]["words"][slot] = word
                it.setdefault("label_words", {})[slot] = found[0][part]
            else:
                it["label_missing"] = True
                it.setdefault("notes", []).append(f"label without a word: {slot} from {found[0][part]!r}")

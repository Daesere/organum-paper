"""MAT-READ-5b: stage-2 variants, tried on bench5a only. Each switch is off by default (the reader is then 4c's / 4d's).

 fill        three fill rules (subject, conditions, method) added to the block run's prompt, word for word from the brief
 own_method  a prose block whose paragraph names more than one method sets no block method; each number takes its own
 cut         the index of a call is the union of its numbers' nearest lines per slot (3r's `index_n`, 3j's similarity)
The model of stage 2 (the Sonnet arm) is set by the runner."""
from __future__ import annotations

import re

from . import llm, staged_4b, staged_4c

FILL = ("Subject is required: every value is about something; give the most specific word the text supports. Conditions: give only "
        "conditions the text states for this value; never infer defaults; if none are stated, none. Method: give how the value was "
        "obtained whenever the text or its block says it; for a value copied from cited work, the method word for 'as reported in the "
        "source'; none only if the paper says nothing about how it was obtained.")
ANCHOR = "\nThe property is the quantity the number is, as the paper reports it:"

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


class Reader5b(staged_4c.Reader4c):
    fill = own_method = cut = False
    NEAR = 40

    def head(self, idx: str) -> str:
        head = super().head(idx)
        if self.fill:
            assert head.count(ANCHOR) == 1
            head = head.replace(ANCHOR, "\n" + FILL + "\n" + ANCHOR)
        return head

    # ------------------------------------------------------------------------------------------------ the index cut
    def near(self, b: list, idx: str) -> str:
        if not self.cut:
            return idx
        self.index_n = self.NEAR
        return self.index_for(b, idx)

    def block_prompt(self, extra: str, b: list, idx: str) -> str:
        return super().block_prompt(extra, b, self.near(b, idx))

    def numbers_prompt(self, extra: str, b: list, idx: str, blocks: list[dict]) -> str:
        return super().numbers_prompt(extra, b, self.near(b, idx), [self.without_method(x) for x in blocks])

    # ------------------------------------------------------------------------------------------------ no shared method
    def paragraph(self, base: str) -> str:
        """The text of a prose block's paragraph ("" for a table)."""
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

    def merge_block(self, it: dict, o: dict, blocks: dict):
        super().merge_block(it, o, {k: self.without_method(v) for k, v in blocks.items()})

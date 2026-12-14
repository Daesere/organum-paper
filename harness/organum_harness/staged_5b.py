"""MAT-READ-5b's arms, tried on a bench. The fill rules and the no-shared-method rule are Reader3d's since 5c (on by default); what
is left here is the index cut and 5d's trimmed reply.

 cut         the index of a call is the union of its numbers' nearest lines per slot (3r's `index_n`, 3j's similarity)
 trim        the reply is not asked for `alternatives` (counted in the log, read by no stage), for empty keys or for unlisted ones
The block reader's defaults since MAT-READ-5e: the fill rules and the prose-method rule (Reader3d's), Sonnet for stage 2 with the
whole index, the trimmed reply, and 4b's 3 voted block samples."""
from __future__ import annotations

from . import staged_4b, staged_4c
from .llm import SONNET
from .staged_3d import FILL, NAMED, methods_named  # noqa: F401

ALTERNATIVES = (", and list the other fitting words in `alternatives`", ', "alternatives": []')     # in the head, in the reply shape
TRIM_BLOCKS = "\nGive only the keys of this shape, and leave out a key whose value is empty."
TRIM_NUMBERS = ("\nLeave out a key whose value is empty. Besides the keys of this shape, a number may give only `source`, `obtained`, "
                "`unit`, `symbol`, `unit_from`, `extent` and `to`, where the instructions above ask for them.")


def without(text: str, part: str) -> str:
    assert text.count(part) == 1, part
    return text.replace(part, "")


class Reader5b(staged_4c.Reader4c):
    cut = False
    trim = True               # MAT-READ-5e
    s2_model = SONNET         # MAT-READ-5e: stage 2 and the block decisions, on the whole index (5c's A3)
    NEAR = 40

    def near(self, b: list, idx: str) -> str:
        if not self.cut:
            return idx
        self.index_n = self.NEAR
        return self.index_for(b, idx)

    def head(self, idx: str) -> str:
        head = super().head(idx)
        return without(head, ALTERNATIVES[0]) if self.trim else head

    def block_prompt(self, extra: str, b: list, idx: str) -> str:
        out = super().block_prompt(extra, b, self.near(b, idx))
        return out + TRIM_BLOCKS if self.trim else out

    def numbers_prompt(self, extra: str, b: list, idx: str, blocks: list[dict]) -> str:
        out = super().numbers_prompt(extra, b, self.near(b, idx), blocks)
        if not self.trim:
            return out
        ask = out.rindex(staged_4b.ASK_NUMBERS[:40])
        return out[:ask] + without(out[ask:], ALTERNATIVES[1]) + TRIM_NUMBERS

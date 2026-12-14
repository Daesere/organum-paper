"""MAT-READ-5b's arms, tried on a bench. The fill rules and the no-shared-method rule are Reader3d's since 5c (on by default); what
is left here is the index cut.

 cut         the index of a call is the union of its numbers' nearest lines per slot (3r's `index_n`, 3j's similarity)
The model of stage 2 is set by the runner."""
from __future__ import annotations

from . import staged_4c
from .staged_3d import FILL, NAMED, methods_named  # noqa: F401


class Reader5b(staged_4c.Reader4c):
    cut = False
    NEAR = 40

    def near(self, b: list, idx: str) -> str:
        if not self.cut:
            return idx
        self.index_n = self.NEAR
        return self.index_for(b, idx)

    def block_prompt(self, extra: str, b: list, idx: str) -> str:
        return super().block_prompt(extra, b, self.near(b, idx))

    def numbers_prompt(self, extra: str, b: list, idx: str, blocks: list[dict]) -> str:
        return super().numbers_prompt(extra, b, self.near(b, idx), blocks)

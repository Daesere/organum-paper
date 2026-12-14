"""MAT-READ-4c: the 4b reader with one general rule in the block prompt that separates method from conditions.

The rule goes into the prompt the block run uses (4b's, built from 4a's P2B), not into 3d's per-number P2D, which it does not call."""
from __future__ import annotations

from . import llm, staged_4b

RULE = ("Method is how the value was obtained: the technique, instrument, theory level or functional, code, and their settings. "
        "Conditions are the state of the system the value holds for: temperature, pressure, field, composition, phase, size. "
        "A label that names a technique or its settings is method, never conditions.")


def _head() -> str:
    """4b's constant part with the rule after the bullets on the block's decisions."""
    last = "A number takes the word of its own label; the block's value is for numbers with no such label.\n"
    assert staged_4b.P2H.count(last) == 1
    return staged_4b.P2H.replace(last, last + RULE + "\n")


P2H = _head()


class Reader4c(staged_4b.Reader4b):
    def head(self, idx: str) -> str:
        return self.filled(P2H % (self.unit_block(), self.methods or "(none found)", idx))

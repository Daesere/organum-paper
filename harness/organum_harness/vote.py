"""MAT-READ-3m: the word of a number and slot by majority over k stage-2 samples. Code only.

A sample is {item id: {"words": {slot: word}, "alternatives": [...] or {slot: [...]}}}, the words as code resolved them
(`Reader3d.propose`), for the numbers the sample gave words. A new word is compared by its name."""
from __future__ import annotations

import collections

SLOTS = ("subject", "property", "conditions", "method")


def plain(word) -> str | None:
    """A new word `@paper/read|Name` as `new:Name`; a library word as it is."""
    if isinstance(word, str) and word.startswith("@"):
        return "new:" + word.split("|", 1)[-1]
    return word if isinstance(word, str) else None


def listed(alternatives, slot: str) -> list[str]:
    """The words an `alternatives` entry lists for `slot`; a plain list does not say its slot and counts for every slot."""
    a = alternatives.get(slot) if isinstance(alternatives, dict) else alternatives
    a = [a] if isinstance(a, str) else (a or [])
    return [x for x in a if isinstance(x, str)]


def majority(samples: list[dict], item: str, slot: str) -> str | None:
    """The word most of the samples that gave the number words chose for the slot; a tie goes to the word listed most often in
    the samples' `alternatives` for the number (by full or last name), then to the first by name. None when no sample has it."""
    got = [s[item] for s in samples if item in s]
    votes = collections.Counter(w for x in got for w in [plain(x["words"].get(slot))] if w)
    if not votes:
        return None
    top = max(votes.values())
    alts = [y for x in got for y in listed(x.get("alternatives"), slot)]

    def times(w):
        short = w.split(":")[-1].split(".")[-1]
        return sum(y == w or y == short for y in alts)
    return min((w for w, n in votes.items() if n == top), key=lambda w: (-times(w), w))

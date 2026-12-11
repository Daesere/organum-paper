"""Model calls for the staged reader: one place that sends text, counts tokens by (stage, model) and imputes cost.

Models see text only through `LLM.call`; nothing here reads the repository. Prices are $/token (Anthropic API,
prompts up to 100K tokens): input, output, cache write (1.25x input), cache read.
"""
from __future__ import annotations

import json
import re
import threading

HAIKU, SONNET, OPUS = "claude-haiku-5-5", "claude-sonnet-5-5", "claude-opus-5-5"
# Opus 5.5 ($4 / $20 / $5 / $0.20 per MTok) and the other two as read on 2026-12-10 from
# https://platform.claude.com/docs/en/about-claude/pricing (Haiku prices are for prompts up to 100,000 tokens).
PRICE = {HAIKU: (0.10e-6, 0.50e-6, 0.125e-6, 0.010e-6),
         SONNET: (2.0e-6, 10.0e-6, 2.5e-6, 0.10e-6),
         OPUS: (4.0e-6, 20.0e-6, 5.0e-6, 0.20e-6)}


class BudgetExceeded(BaseException):
    """Raised by a call that takes the round's imputed cost past the ceiling (a BaseException so no `except Exception` hides it)."""


GUARD = {"limit": None, "spent": 0.0}
_GLOCK = threading.Lock()
KEYS = ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")


def usd(model: str, u: dict) -> float:
    p = PRICE[model]
    return sum(u[k] * c for k, c in zip(KEYS, p))


class LLM:
    """Thread-safe caller. `tally[(stage, model)]` holds token sums and the number of calls."""

    def __init__(self, client, max_tokens: int = 64000):
        self.client, self.max_tokens, self.tally, self.lock = client, max_tokens, {}, threading.Lock()

    def _add(self, stage, model, u):
        with self.lock:
            t = self.tally.setdefault((stage, model), {**{k: 0 for k in KEYS}, "calls": 0})
            t["input_tokens"] += u.get("input_tokens", 0) or 0
            t["output_tokens"] += u.get("output_tokens", 0) or 0
            t["cache_write_tokens"] += u.get("cache_creation_input_tokens", 0) or 0
            t["cache_read_tokens"] += u.get("cache_read_input_tokens", 0) or 0
            t["calls"] += 1
        c = usd(model, {k: u.get(k2, 0) or 0 for k, k2 in zip(KEYS, ("input_tokens", "output_tokens", "cache_creation_input_tokens", "cache_read_input_tokens"))})
        with _GLOCK:
            GUARD["spent"] += c
            if GUARD["limit"] is not None and GUARD["spent"] > GUARD["limit"]:
                raise BudgetExceeded(f"imputed cost {GUARD['spent']:.2f} passed the ceiling {GUARD['limit']}")

    def call(self, stage: str, model: str, content, *, msgs=None, max_tokens: int | None = None) -> str:
        """One streamed call. `content` is the user text; `msgs` a full message list (repair loops). A reply cut at
        max_tokens is asked for again once with the same request."""
        msgs = msgs or [{"role": "user", "content": content}]
        for attempt in range(2):
            with self.client.messages.stream(model=model, max_tokens=max_tokens or self.max_tokens, messages=msgs,
                                             cache_control={"type": "ephemeral"}) as st:
                r = st.get_final_message()
            self._add(stage, model, {k: getattr(r.usage, k, 0) for k in
                                     ("input_tokens", "output_tokens", "cache_creation_input_tokens", "cache_read_input_tokens")})
            text = "".join(b.text for b in r.content if b.type == "text")
            if r.stop_reason != "max_tokens":
                return text
        return text

    def json(self, stage: str, model: str, content: str, *, retries: int = 1):
        """Call and parse the largest ```json block (or the whole reply); on a parse failure say so and ask again."""
        msgs = [{"role": "user", "content": content}]
        for k in range(retries + 1):
            text = self.call(stage, model, None, msgs=msgs)
            try:
                return parse_json(text)
            except ValueError as e:
                msgs = msgs + [{"role": "assistant", "content": text},
                               {"role": "user", "content": f"That was not valid JSON ({e}). Reply again with the JSON only, in one ```json block."}]
        return None

    def cost(self, stage=None) -> float:
        with self.lock:
            return sum(usd(m, t) for (s, m), t in self.tally.items() if stage is None or s == stage)

    def snapshot(self) -> dict:
        with self.lock:
            return {f"{s}|{m}": dict(t) for (s, m), t in self.tally.items()}


def parse_json(text: str):
    blocks = re.findall(r"```(?:json)?\s*\n(.*?)```", text, re.S)
    body = max(blocks, key=len) if blocks else text.strip()
    try:
        return json.loads(body)
    except ValueError as e:
        m = re.search(r"[\[{]", body)
        if m:
            try:
                return json.JSONDecoder().raw_decode(body[m.start():])[0]
            except ValueError:
                pass
        raise ValueError(str(e)[:80])


def merge_snapshots(snaps) -> dict:
    out = {}
    for s in snaps:
        for k, t in s.items():
            o = out.setdefault(k, {**{x: 0 for x in KEYS}, "calls": 0})
            for x in o:
                o[x] += t.get(x, 0)
    return out


def snapshot_cost(snap: dict) -> float:
    return sum(usd(k.split("|")[1], t) for k, t in snap.items())

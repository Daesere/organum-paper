"""Model calls for the staged reader: one place that sends text, counts tokens by (stage, model) and imputes cost.

Models see text only through `LLM.call`; nothing here reads the repository. Prices are $/token (Anthropic API,
prompts up to 100K tokens): input, output, cache write (1.25x input), cache read.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import tempfile
import threading

HAIKU, SONNET, OPUS = "claude-haiku-5-5", "claude-sonnet-5-5", "claude-opus-5-5"
# Opus 5.5 ($4 / $20 / $5 / $0.20 per MTok) and the other two as read on 2026-12-10 from
# https://platform.claude.com/docs/en/about-claude/pricing (Haiku prices are for prompts up to 100,000 tokens).
PRICE = {HAIKU: (0.10e-6, 0.50e-6, 0.125e-6, 0.010e-6),
         SONNET: (2.0e-6, 10.0e-6, 2.5e-6, 0.10e-6),
         OPUS: (4.0e-6, 20.0e-6, 5.0e-6, 0.20e-6)}


class BudgetExceeded(BaseException):
    """Raised by a call that takes the round's imputed cost past the ceiling (a BaseException so no `except Exception` hides it)."""


class UsageLimit(BaseException):
    """The subscription's usage-limit notice came back instead of an answer (a BaseException, like BudgetExceeded, so no
    `except Exception` turns it into a missing answer). It is never parsed, cached or retried."""


# ported from strictverif/form/routes.py (LIMIT): the CLI's limit notices arrive as the reply text
LIMIT = re.compile(r"hit your [\w -]*limit|usage limit|rate limit|limit \S* ?resets|resets \d{1,2}(?::\d{2})?\s*(?:am|pm)", re.I)
STOP = threading.Event()          # set by the first UsageLimit: every later sub call raises at once, no further spawn
SUB_LOG = {"path": None, "logged": False}       # the exact command line is written once per process (and appended to path)
SUB_SYSTEM = "Answer the user's message."       # the most minimal system prompt (replaces the CLI's default one)
# MAT-READ-3r: a prompt is written "constant part CUT per-item part". The constant part goes where a later call can read it from
# the cache: the system prompt on the sub route, its own cached block on the API route. One block holding both is never read back.
CUT = "\x1e"
CALL_LOG = {"path": None}       # when set, one JSON line of token counts per call
FORBIDDEN_ENV = ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN")
GUARD = {"limit": None, "spent": 0.0}
_GLOCK = threading.Lock()
KEYS = ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")
API_KEYS = ("input_tokens", "output_tokens", "cache_creation_input_tokens", "cache_read_input_tokens")      # the reply's names for KEYS


# A call whose prompt is over 100,000 tokens costs Haiku 5.5 five times more (MAT-READ-4a; Anthropic pricing as cached 2026-11-03:
# $0.50 / $2.50 per MTok; cache write and read scaled the same way). Sonnet and Opus have one tier.
LONG_PROMPT = 100_000
PRICE_LONG = {HAIKU: (0.50e-6, 2.50e-6, 0.625e-6, 0.05e-6)}


def usd(model: str, u: dict) -> float:
    """$ of one call, or of a tally of calls (`calls`): the tier is read from the average prompt, exact for a single call and for a
    tally whose calls are all on the same side of LONG_PROMPT. A tally that priced its calls one by one carries `usd`."""
    if "usd" in u:
        return u["usd"]
    prompt = (u["input_tokens"] + u["cache_write_tokens"] + u["cache_read_tokens"]) / max(1, u.get("calls", 1))
    p = PRICE_LONG.get(model, PRICE[model]) if prompt > LONG_PROMPT else PRICE[model]
    return sum(u[k] * c for k, c in zip(KEYS, p))


class LLM:
    """Thread-safe caller. `tally[(stage, model)]` holds token sums and the number of calls."""

    def __init__(self, client, max_tokens: int = 64000, route: str = "api", extra_env: dict | None = None):
        if route not in ("api", "sub"):
            raise ValueError(f"route must be 'api' or 'sub', not {route!r}")
        self.client, self.max_tokens, self.tally, self.lock, self.route = client, max_tokens, {}, threading.Lock(), route
        self.sub_env = None
        if route == "sub":
            self.sub_env = child_env(extra_env)         # refuses here, before any call, if an API credential is still in it

    def _add(self, stage, model, u):
        with self.lock:
            t = self.tally.setdefault((stage, model), {**{k: 0 for k in KEYS}, "calls": 0})
            t["input_tokens"] += u.get("input_tokens", 0) or 0
            t["output_tokens"] += u.get("output_tokens", 0) or 0
            t["cache_write_tokens"] += u.get("cache_creation_input_tokens", 0) or 0
            t["cache_read_tokens"] += u.get("cache_read_input_tokens", 0) or 0
            t["calls"] += 1
            one = {k: u.get(k2, 0) or 0 for k, k2 in zip(KEYS, API_KEYS)}
            t["usd"] = t.get("usd", 0.0) + usd(model, one)
            if CALL_LOG["path"]:
                with open(CALL_LOG["path"], "a") as f:
                    f.write(json.dumps({"stage": stage, "model": model, **{k: u.get(k2, 0) or 0 for k, k2 in zip(KEYS, API_KEYS)}}) + "\n")
        if self.route == "sub":              # imputed subscription cost: in the tally, never in GUARD (API spend)
            return
        c = usd(model, {k: u.get(k2, 0) or 0 for k, k2 in zip(KEYS, API_KEYS)})
        with _GLOCK:
            GUARD["spent"] += c
            if GUARD["limit"] is not None and GUARD["spent"] > GUARD["limit"]:
                raise BudgetExceeded(f"imputed cost {GUARD['spent']:.2f} passed the ceiling {GUARD['limit']}")

    def call(self, stage: str, model: str, content, *, msgs=None, max_tokens: int | None = None) -> str:
        """One streamed call. `content` is the user text; `msgs` a full message list (repair loops). A reply cut at
        max_tokens is asked for again once with the same request."""
        msgs = msgs or [{"role": "user", "content": content}]
        if self.route == "sub":
            return self._call_sub(stage, model, msgs)
        msgs = api_blocks(msgs)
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

    def _call_sub(self, stage, model, msgs) -> str:
        """One `claude -p` call on the subscription: fresh empty temp dir, prompt on stdin, no tools, no session, no settings,
        no MCP. A reply cut at max_tokens is not detectable and not re-asked; max_tokens is not passed (the CLI has no flag)."""
        if STOP.is_set():
            raise UsageLimit("usage limit already reached in this run; no call made")
        head, msgs = split_prompt(msgs)
        prompt = sub_prompt(msgs)
        with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
            system = None
            if head is not None:                        # a file outside the (empty) working dir: too long for an argument
                system = os.path.join(sd, "system.txt")
                with open(system, "w") as f:
                    f.write(SUB_SYSTEM + "\n\n" + head)
            cmd = sub_command(model, system)
            _log_command_once(cmd)
            r = subprocess.run(cmd, input=prompt, cwd=d, env=self.sub_env, capture_output=True, text=True, timeout=1800)
        try:
            j = json.loads(r.stdout)
            if not isinstance(j, dict):
                raise ValueError("reply is not an object")
        except ValueError:
            for txt in (r.stdout, r.stderr):             # a limit notice may come as plain text
                if txt and LIMIT.search(txt[:300]):
                    STOP.set()
                    raise UsageLimit("usage limit: " + txt[:160])
            raise RuntimeError(f"claude -p gave no JSON reply (exit {r.returncode}): {(r.stderr or r.stdout)[:300]}")
        res = j.get("result")
        res = res if isinstance(res, str) else ""
        if LIMIT.search(res[:300]) or (j.get("is_error") and LIMIT.search(json.dumps(j)[:600])):
            STOP.set()
            raise UsageLimit("usage limit: " + res[:160])
        if j.get("is_error") or not res:
            raise RuntimeError(f"claude -p returned no answer (exit {r.returncode}): {json.dumps(j)[:300]}")
        self._add(stage, model, j.get("usage") or {})
        return res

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


def child_env(extra: dict | None = None) -> dict:
    """The child's environment: ours without the API credentials (plus `extra`, for tests). Refuses to start if ANTHROPIC_API_KEY is
    set in our own environment (MAT-READ-3k), or if a credential is still in the child's."""
    if os.environ.get("ANTHROPIC_API_KEY"):
        raise RuntimeError("refusing the subscription route: ANTHROPIC_API_KEY is set (unset it: env -u ANTHROPIC_API_KEY ...)")
    env = {k: v for k, v in os.environ.items() if k not in FORBIDDEN_ENV}
    env.update(extra or {})
    bad = [k for k in FORBIDDEN_ENV if env.get(k)]
    if bad:
        raise RuntimeError(f"refusing the subscription route: {', '.join(bad)} is set in the child environment (it would bill the API)")
    return env


def claude_exe() -> str:
    exe = os.environ.get("ORG_CLAUDE_EXE") or shutil.which("claude") or os.environ.get("CLAUDE_CODE_EXECPATH")
    if not exe:
        raise RuntimeError("no `claude` executable found (ORG_CLAUDE_EXE, PATH, CLAUDE_CODE_EXECPATH)")
    return exe


def split_prompt(msgs):
    """(constant part or None, messages without it)."""
    first = msgs[0]["content"]
    if CUT not in first:
        return None, msgs
    head, tail = first.split(CUT, 1)
    return head, [dict(msgs[0], content=tail)] + msgs[1:]


def api_blocks(msgs):
    head, rest = split_prompt(msgs)
    if head is None:
        return msgs
    blocks = [{"type": "text", "text": head, "cache_control": {"type": "ephemeral"}}, {"type": "text", "text": rest[0]["content"]}]
    return [dict(rest[0], content=blocks)] + rest[1:]


def sub_command(model: str, system_file: str | None = None) -> list:
    """Same flags as the strictverif form/routes.py call (no --bare: that bills the API key)."""
    return [claude_exe(), "-p", "--model", model, "--tools", "", *(["--system-prompt-file", system_file] if system_file else ["--system-prompt", SUB_SYSTEM]), "--output-format", "json",
            "--no-session-persistence", "--setting-sources", "", "--strict-mcp-config"]


def sub_prompt(msgs) -> str:
    """One user turn goes in as is. choke.py has no way to send earlier turns, so a repair loop becomes one prompt with the turns labelled."""
    if len(msgs) == 1:
        return msgs[0]["content"]
    parts = [f"[Turn {i} - {'user' if m['role'] == 'user' else 'assistant (your earlier reply)'}]\n{m['content']}" for i, m in enumerate(msgs, 1)]
    return "\n\n".join(parts) + "\n\n[End of turns] Reply to the last user turn only, as the assistant."


def _log_command_once(cmd):
    with _GLOCK:
        if SUB_LOG["logged"]:
            return
        SUB_LOG["logged"] = True
    line = "SUB COMMAND LINE (first call; --model is the call's own model id; prompt on stdin, cwd a fresh empty temp dir): " + " ".join(repr(c) if (c == "" or " " in c) else c for c in cmd)
    print(line, flush=True)
    if SUB_LOG["path"]:
        with open(SUB_LOG["path"], "a") as f:
            f.write(line + "\n")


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
            if "usd" in t:
                o["usd"] = o.get("usd", 0.0) + t["usd"]
            for x in [*KEYS, "calls"]:
                o[x] += t.get(x, 0)
    return out


def snapshot_cost(snap: dict) -> float:
    return sum(usd(k.split("|")[1], t) for k, t in snap.items())

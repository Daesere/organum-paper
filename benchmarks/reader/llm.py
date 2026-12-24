"""Model calls behind one switch: `sub` runs the `claude` CLI on a Claude subscription,
`api` calls the Anthropic API. Same prompt, same model, same effort on both routes.
`openrouter` (OPENROUTER_API_KEY) reaches models of other families, for the headline judge.

A prompt is (system, turns). The system part is the same for every paper of a run,
so both routes read it from the cache.
"""
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile
import threading
from pathlib import Path

# $ per token (input, output, cache write, cache read), Anthropic pricing as read 2026-11-03.
PRICE = {"claude-opus-5-5": (4e-6, 20e-6, 5e-6, 0.20e-6),
         "claude-sonnet-5-5": (2e-6, 10e-6, 2.5e-6, 0.10e-6),
         "claude-haiku-5-5": (0.10e-6, 0.50e-6, 0.125e-6, 0.010e-6)}
USAGE = ("input_tokens", "output_tokens", "cache_creation_input_tokens", "cache_read_input_tokens")
CREDENTIALS = ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN")
# The CLI's whole environment on route sub: nothing else of the launching shell reaches it (a shell inside another
# Claude Code session carries CLAUDE_* variables). HOME and USER find the subscription sign-in.
ENV_PASSED = ("HOME", "USER")
ENV_SET = {"PATH": "/usr/local/bin:/usr/bin:/bin", "LANG": "C.UTF-8", "DISABLE_AUTOUPDATER": "1"}


def clean_env(environ):
    return {**{k: environ[k] for k in ENV_PASSED if k in environ}, **ENV_SET}
# Passed as --settings (user settings files are not read): Claude Code would otherwise re-run a request its safety
# classifiers flag on a fallback model (Fig. 1: 3 of 85 reader calls). With this false, -p ends such a turn with a
# refusal, recorded as the paper's outcome (as on the API route).
CLI_SETTINGS = {"switchModelsOnFlag": False}
REFUSAL = re.compile(r"refus|flagged|usage policy|safety classifier", re.I)
# the CLI's usage-limit notices arrive as the reply text
LIMIT = re.compile(r"hit your [\w -]*limit|usage limit|rate limit|limit \S* ?resets|resets \d{1,2}(?::\d{2})?\s*(?:am|pm)", re.I)


class UsageLimit(BaseException):
    """The subscription's limit notice came back instead of an answer. Never saved, never retried:
    the run stops and is started again later (saved replies are not asked again)."""


class ServedModelMismatch(UsageLimit):
    """A call was served, wholly or in part, by a model other than the one asked for (the CLI's modelUsage, the
    API's or OpenRouter's model field). The run stops at once; the call is logged, not saved as a reply, and a
    run with an unresolved log refuses to start (see LLM.mismatch_log)."""


class Refused(Exception):
    """The model declined (stop reason `refusal`). Recorded as a failure of the paper, not retried
    on another model, so a run measures exactly one setup."""


def settings(route, effort, max_tokens):
    """What every call of a route sends, for the manifest."""
    if route == "openrouter":
        return {"reasoning_effort": effort, "max_tokens": max_tokens, "sampling": "provider default",
                "provider_fallbacks": False,
                "served_model_check": "a call served by any model but the one asked for stops the run"}
    if route == "api":
        return {"thinking": "adaptive", "effort": effort, "max_tokens": max_tokens,
                "sampling": "provider default (these models take no temperature, top_p or top_k)",
                "system": "the prompt only, cached", "tools": "none", "fallback": "none (a refusal is an outcome)",
                "served_model_check": "a call served by any model but the one asked for stops the run"}
    return {"thinking": "CLI default (adaptive)", "effort": effort, "max_tokens": "CLI default",
            "sampling": "provider default", "system": "--system-prompt-file (replaces the CLI's own prompt)",
            "tools": "none (--tools '')", "settings": "none (--setting-sources '', --strict-mcp-config)",
            "environment": {"passed": list(ENV_PASSED), "set": dict(ENV_SET)},
            "cwd": "fresh empty temp dir", "fallback": "none asked for",
            "flag_settings": dict(CLI_SETTINGS),
            "flagged_request": "no model switch: a refusal, recorded as the paper's outcome",
            "served_model_check": "a call served by any model but the one asked for stops the run"}


def usd(model, u):
    if "cost" in u:                 # OpenRouter reports what it billed
        return u["cost"] or 0.0
    p = PRICE.get(model)
    return sum(u.get(k, 0) * c for k, c in zip(USAGE, p)) if p else 0.0


class LLM:
    def __init__(self, route, effort="high", max_tokens=64000, mismatch_log=None):
        """max_tokens applies to the API and OpenRouter routes; the CLI has no such flag. mismatch_log: a file
        where a call served by another model is written before the run stops; while it exists, nothing starts
        (someone must read it, record what happened, and move it aside)."""
        self.mismatch_log = Path(mismatch_log) if mismatch_log else None
        if self.mismatch_log and self.mismatch_log.exists():
            raise SystemExit(f"{self.mismatch_log} exists: a call was served by a model other than the one asked for. "
                             "Record it as a deviation, then move the file aside to go on.")
        if route not in ("sub", "api", "openrouter"):
            raise ValueError(f"route must be sub, api or openrouter, not {route!r}")
        self.route, self.effort, self.max_tokens = route, effort, max_tokens
        self.stop = threading.Event()
        self.lock = threading.Lock()
        self.stop_reason = None
        if route == "sub":
            if os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN"):
                raise RuntimeError("route sub: unset ANTHROPIC_API_KEY and ANTHROPIC_AUTH_TOKEN first "
                                   "(the CLI would bill the API)")
            # READER_CLAUDE names the pinned standalone binary (frozen.json `client_path`); else the PATH's
            self.exe = os.environ.get("READER_CLAUDE") or shutil.which("claude")
            if not self.exe:
                raise RuntimeError("route sub: no `claude` on PATH and no READER_CLAUDE")
            self.exe = os.path.realpath(self.exe)
            self.env = clean_env(os.environ)           # DISABLE_AUTOUPDATER: the pinned binary must not update itself
            v = subprocess.run([self.exe, "--version"], capture_output=True, text=True, env=self.env)
            self.version = "claude CLI " + v.stdout.strip()
        elif route == "openrouter":
            self.key = os.environ.get("OPENROUTER_API_KEY")
            if not self.key:
                raise RuntimeError("route openrouter: set OPENROUTER_API_KEY")
            self.version = "OpenRouter chat completions API"
        else:
            import anthropic
            self.client = anthropic.Anthropic()
            self.version = "anthropic SDK " + anthropic.__version__

    def call(self, model, system, turns):
        """turns: [{"role": "user"|"assistant", "content": str}, ...], ending with a user turn.
        Returns (text, usage dict)."""
        if self.stop.is_set():
            if self.stop_reason:
                raise ServedModelMismatch(f"run stopped: {self.stop_reason}")
            raise UsageLimit("usage limit already reached in this run")
        if self.route == "openrouter":
            text, u = self._openrouter(model, system, turns)
        else:
            text, u = self._sub(model, system, turns) if self.route == "sub" else self._api(model, system, turns)
        self.check_served(model, text, u)
        return text, u

    def check_served(self, model, text, u):
        """Stop unless the call was served by `model` alone."""
        served = u.get("served_model")
        served = sorted(served) if isinstance(served, list) else [served]
        if served == [model]:
            return
        self.stop_reason = f"asked for {model}, served by {served}"
        self.stop.set()
        if self.mismatch_log:
            with self.lock, open(self.mismatch_log, "a") as f:
                f.write(json.dumps({"at": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
                                    "route": self.route, "asked": model, "served": served, "usage": u,
                                    "text_sha256": hashlib.sha256(text.encode()).hexdigest(), "text": text}) + "\n")
        raise ServedModelMismatch(f"asked for {model}, served by {served}")

    def _openrouter(self, model, system, turns):
        import urllib.request
        body = {"model": model, "messages": [{"role": "system", "content": system}, *turns],
                "reasoning": {"effort": self.effort}, "usage": {"include": True}, "max_tokens": self.max_tokens,
                "provider": {"allow_fallbacks": False}}
        req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(body).encode(),
                                     headers={"Authorization": f"Bearer {self.key}", "Content-Type": "application/json"})
        j = json.load(urllib.request.urlopen(req, timeout=1800))
        if "error" in j:
            raise RuntimeError(f"OpenRouter: {j['error']}")
        u = j.get("usage") or {}
        return j["choices"][0]["message"]["content"] or "", {
            "input_tokens": u.get("prompt_tokens", 0), "output_tokens": u.get("completion_tokens", 0),
            "cost": u.get("cost", 0.0), "served_model": j.get("model")}

    def _api(self, model, system, turns):
        with self.client.messages.stream(
                model=model, max_tokens=self.max_tokens,
                thinking={"type": "adaptive"}, output_config={"effort": self.effort},
                system=[{"type": "text", "text": system, "cache_control": {"type": "ephemeral"}}],
                messages=turns) as s:
            r = s.get_final_message()
        if r.stop_reason == "refusal":
            raise Refused(str(getattr(r, "stop_details", "")))
        u = {k: getattr(r.usage, k, 0) or 0 for k in USAGE}
        u["served_model"] = r.model
        text = "".join(b.text for b in r.content if b.type == "text")
        if r.stop_reason == "max_tokens":
            text += "\n[reply cut at max_tokens]"
        return text, u

    def _sub(self, model, system, turns):
        # The CLI takes one prompt: earlier turns go in labelled.
        if len(turns) == 1:
            prompt = turns[0]["content"]
        else:
            prompt = "\n\n".join(f"[Turn {i} - {'user' if t['role'] == 'user' else 'assistant (your earlier reply)'}]\n"
                                 f"{t['content']}" for i, t in enumerate(turns, 1))
            prompt += "\n\n[End of turns] Reply to the last user turn only, as the assistant."
        with tempfile.TemporaryDirectory() as cwd, tempfile.TemporaryDirectory() as sd:
            sf = os.path.join(sd, "system.txt")
            with open(sf, "w") as f:
                f.write(system)
            cmd = [self.exe, "-p", "--model", model, "--effort", self.effort, "--tools", "",
                   "--system-prompt-file", sf, "--output-format", "json", "--no-session-persistence",
                   "--setting-sources", "", "--strict-mcp-config", "--settings", json.dumps(CLI_SETTINGS)]
            r = subprocess.run(cmd, input=prompt, cwd=cwd, env=self.env, capture_output=True, text=True,
                               timeout=3600)
        try:
            j = json.loads(r.stdout)
            assert isinstance(j, dict)
        except (ValueError, AssertionError):
            for txt in (r.stdout, r.stderr):
                if txt and LIMIT.search(txt[:300]):
                    self.stop.set()
                    raise UsageLimit(txt[:160])
            raise RuntimeError(f"claude -p gave no JSON (exit {r.returncode}): {(r.stderr or r.stdout)[:300]}")
        res = j.get("result") if isinstance(j.get("result"), str) else ""
        if LIMIT.search(res[:300]) or (j.get("is_error") and LIMIT.search(json.dumps(j)[:600])):
            self.stop.set()
            raise UsageLimit(res[:160])
        if j.get("stop_reason") == "refusal" or (j.get("is_error") and REFUSAL.search(json.dumps(j)[:2000])):
            raise Refused(f"claude -p: {(res or json.dumps(j))[:300]}")
        if j.get("is_error") or not res:
            raise RuntimeError(f"claude -p returned no answer: {json.dumps(j)[:300]}")
        u = j.get("usage") or {}
        out = {k: u.get(k, 0) or 0 for k in USAGE}
        out["served_model"] = sorted(j.get("modelUsage") or {})      # every model the CLI used for this call
        out["model_usage"] = j.get("modelUsage") or {}                # and its tokens and cost per model
        return res, out


def blocks(text, lang):
    """Every fenced block of a language in a reply."""
    return re.findall(rf"```{lang}[ \t]*\n(.*?)```", text, re.S)


def parse_json(text):
    """The last ```json block of a reply (or the reply itself)."""
    bs = blocks(text, "json")
    return json.loads(bs[-1] if bs else text.strip())

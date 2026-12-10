"""Truncation retry and the source check of the baseline formaliser, with a fake client (no API, no Lean)."""
from pathlib import Path
from types import SimpleNamespace as NS

from organum_harness import formalise


class Fake:
    def __init__(self, replies):
        self.replies, self.calls = list(replies), []
        self.messages = self


class _Ctx:
    def __init__(self, msg): self.msg = msg
    def __enter__(self): return NS(get_final_message=lambda: self.msg)
    def __exit__(self, *a): return False


def _fake(replies):
    f = Fake(replies)

    def stream(**kw):
        f.calls.append(kw)
        text, stop = f.replies.pop(0)
        return _Ctx(NS(content=[NS(type="text", text=text)], stop_reason=stop,
                       usage=NS(input_tokens=1, output_tokens=2, cache_creation_input_tokens=0,
                                cache_read_input_tokens=0)))
    f.stream = stream
    return f


def test_truncated_reply_is_retried_and_is_not_a_repair(monkeypatch):
    monkeypatch.setattr(formalise, "compile_lean", lambda src, package, **k: (True, ""))
    monkeypatch.setattr(formalise.records, "extract", lambda *a, **k: {"obs": [], "sources": [], "error": None})
    c = _fake([("```lean\nimport Organum\n", "max_tokens"), ("```lean\nimport Organum\n```", "end_turn")])
    r = formalise.formalise("p", "l", Path("."), c)
    assert r["ok"] and r["repairs"] == 0 and r["truncations"] == 1 and len(c.calls) == 2
    assert c.calls[0]["max_tokens"] == formalise.MAX_OUTPUT == 128000
    assert len(c.calls[1]["messages"]) == 1          # the same request, no repair turn


def test_gives_up_after_repeated_truncation(monkeypatch):
    c = _fake([("x", "max_tokens")] * 3)
    r = formalise.formalise("p", "l", Path("."), c)
    assert not r["ok"] and r["truncations"] == 3 and r["repairs"] == 0 and r["final_lean"] is None


def test_source_check():
    text = "Title\narXiv:2008.08781v1 [cond-mat]\n2.2 Method\nTABLE I. values\nsee Fig. 3"
    ok = [{"id": 1, "entry_name": "X 2020", "locator": "arXiv:2008.08781, Table I"}]
    assert formalise.source_check(ok, [{"source": 1}], text) == []
    bad = [{"id": 1, "entry_name": "X", "locator": "arXiv:2001.00001, Table IV"},
           {"id": 2, "entry_name": "arXiv:2008.08781", "locator": "somewhere"}]
    out = formalise.source_check(bad, [{"source": 3}], text)
    assert len(out) == 4 and any("no SourceEntry" in o for o in out) and any("names no table" in o for o in out)
    assert formalise.source_check([{"id": 1, "entry_name": "arXiv:2008.08781", "locator": "Section 2.2"}], [], text) == []

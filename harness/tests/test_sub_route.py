"""SUB-ROUTE-1: the subscription route (`claude -p`) against a fake `claude` on PATH. No model call, no API."""
import importlib.util
import json
import os
import stat
import sys
from pathlib import Path

import pytest

from organum_harness import llm

FAKE = r'''#!/usr/bin/env python3
import json, os, sys
rec = os.environ["FAKE_REC"]
n = len(open(rec).read().splitlines()) if os.path.exists(rec) else 0
prompt = sys.stdin.read()
with open(rec, "a") as f:
    f.write(json.dumps({"argv": sys.argv[1:], "cwd": os.getcwd(), "listing": os.listdir("."), "prompt": prompt,
                        "system_file": open(sys.argv[sys.argv.index("--system-prompt-file") + 1]).read() if "--system-prompt-file" in sys.argv else None,
                        "has_key": [k for k in ("ANTHROPIC_API_KEY", "ANTHROPIC_AUTH_TOKEN") if k in os.environ]}) + "\n")
mode = os.environ.get("FAKE_MODE", "ok")
usage = {"input_tokens": 100, "output_tokens": 50, "cache_creation_input_tokens": 10, "cache_read_input_tokens": 20}
if mode == "limit":
    out = {"type": "result", "is_error": True, "result": "You've hit your 5-hour limit - resets 2pm (America/Toronto)", "usage": {}}
elif mode == "repair":
    out = {"type": "result", "is_error": False, "result": "not json at all" if n == 0 else '```json\n{"ok": 1}\n```', "usage": usage}
else:
    out = {"type": "result", "is_error": False, "result": "hello", "usage": usage}
print(json.dumps(out))
'''


@pytest.fixture
def fake(tmp_path, monkeypatch):
    d = tmp_path / "bin"
    d.mkdir()
    exe = d / "claude"
    exe.write_text(FAKE)
    exe.chmod(exe.stat().st_mode | stat.S_IEXEC)
    rec = tmp_path / "rec.jsonl"
    monkeypatch.setenv("PATH", f"{d}{os.pathsep}{os.environ['PATH']}")
    monkeypatch.delenv("ORG_CLAUDE_EXE", raising=False)
    monkeypatch.setenv("FAKE_REC", str(rec))
    monkeypatch.delenv("ANTHROPIC_API_KEY", raising=False)        # the sub route refuses to start with it (test_refuses_with_api_key)
    monkeypatch.setenv("ANTHROPIC_AUTH_TOKEN", "tok-test")
    monkeypatch.setattr(llm, "SUB_LOG", {"path": str(tmp_path / "cmd.log"), "logged": False})
    llm.STOP.clear()
    llm.GUARD.update(limit=None, spent=0.0)
    yield lambda: [json.loads(x) for x in rec.read_text().splitlines()]
    llm.STOP.clear()


def test_normal_reply(fake, tmp_path):
    m = llm.LLM(None, route="sub")
    assert m.call("s1", llm.HAIKU, "the prompt") == "hello"
    (rec,) = fake()
    a = rec["argv"]
    assert a[:3] == ["-p", "--model", llm.HAIKU] and a[a.index("--tools") + 1] == ""
    assert "--no-session-persistence" in a and "--bare" not in a and a[a.index("--setting-sources") + 1] == ""
    assert "--strict-mcp-config" in a and a[a.index("--output-format") + 1] == "json"
    assert rec["prompt"] == "the prompt" and rec["has_key"] == []          # prompt on stdin; keys dropped
    assert rec["listing"] == [] and "Organum" not in rec["cwd"] and str(Path.cwd()) != rec["cwd"]   # fresh empty dir
    t = m.tally[("s1", llm.HAIKU)]
    assert (t["input_tokens"], t["output_tokens"], t["cache_write_tokens"], t["cache_read_tokens"], t["calls"]) == (100, 50, 10, 20, 1)
    assert m.cost() == pytest.approx(100 * 0.10e-6 + 50 * 0.5e-6 + 10 * 0.125e-6 + 20 * 0.01e-6)
    assert llm.GUARD["spent"] == 0.0                                       # imputed, never API spend


def test_command_line_logged_once(fake, tmp_path):
    m = llm.LLM(None, route="sub")
    m.call("s", llm.SONNET, "a")
    m.call("s", llm.SONNET, "b")
    lines = (tmp_path / "cmd.log").read_text().splitlines()
    assert len(lines) == 1 and "--tools ''" in lines[0] and "-p --model claude-sonnet-5-5" in lines[0]


def test_repair_loop_labelled_turns(fake):
    os.environ["FAKE_MODE"] = "repair"
    try:
        m = llm.LLM(None, route="sub")
        assert m.json("s", llm.SONNET, "give json") == {"ok": 1}
    finally:
        os.environ.pop("FAKE_MODE")
    first, second = fake()
    assert first["prompt"] == "give json"
    p = second["prompt"]
    assert "[Turn 1 - user]\ngive json" in p and "[Turn 2 - assistant (your earlier reply)]\nnot json at all" in p
    assert "[Turn 3 - user]\nThat was not valid JSON" in p and p.rstrip().endswith("as the assistant.")
    assert m.tally[("s", llm.SONNET)]["calls"] == 2


def test_usage_limit_is_never_an_answer(fake, monkeypatch):
    monkeypatch.setenv("FAKE_MODE", "limit")
    m = llm.LLM(None, route="sub")
    with pytest.raises(llm.UsageLimit):
        m.call("s", llm.HAIKU, "x")
    assert m.tally == {} and llm.GUARD["spent"] == 0.0                    # nothing counted or kept as an answer
    n = len(fake())
    with pytest.raises(llm.UsageLimit):                                    # the run is stopped: no further process is spawned
        m.call("s", llm.HAIKU, "y")
    assert len(fake()) == n
    assert not isinstance(llm.UsageLimit("x"), Exception)                  # `except Exception` cannot swallow it


def test_env_check_refuses(fake):
    with pytest.raises(RuntimeError, match="ANTHROPIC_API_KEY"):
        llm.LLM(None, route="sub", extra_env={"ANTHROPIC_API_KEY": "sk-x"})
    with pytest.raises(RuntimeError, match="ANTHROPIC_AUTH_TOKEN"):
        llm.child_env({"ANTHROPIC_AUTH_TOKEN": "t"})
    assert "ANTHROPIC_API_KEY" not in llm.child_env()


def test_refuses_with_api_key(fake, monkeypatch):
    monkeypatch.setenv("ANTHROPIC_API_KEY", "sk-test")
    with pytest.raises(RuntimeError, match="ANTHROPIC_API_KEY is set"):
        llm.LLM(None, route="sub")
    llm.LLM(None, route="api")                                             # the API route is not affected


def test_route_default_and_invalid():
    assert llm.LLM(None).route == "api"
    with pytest.raises(ValueError):
        llm.LLM(None, route="both")


def test_run3d_pause_writes_status_and_resume(tmp_path, monkeypatch):
    root = Path(__file__).resolve().parents[2]
    monkeypatch.setenv("ORG3D_D", str(tmp_path / "out"))
    monkeypatch.setenv("ORG_ROUTE", "sub")
    spec = importlib.util.spec_from_file_location("run3d_t", root / "experiments/MAT-READ-3/run3d.py")
    mod = importlib.util.module_from_spec(spec)
    sys.modules["run3d_t"] = mod
    spec.loader.exec_module(mod)
    (mod.OUT / "read_r1").mkdir(parents=True)
    (mod.OUT / "read_r1" / "2104.10991.json").write_text("{}")
    mod.pause("stage2", ["2104.10991"], ["r1", "r2"], "usage limit: resets 2pm")
    st, rs = (mod.OUT / "STATUS.md").read_text(), (mod.OUT / "RESUME.md").read_text()
    assert "phase: stage2" in st and "read_r1/2104.10991.json" in st and "route: sub" in st
    assert "ORG_ROUTE=sub ORG3D_RESUME=1" in rs and "run 2104.10991 r1,r2" in rs


def test_constant_part_goes_to_the_system_prompt(fake, tmp_path, monkeypatch):
    monkeypatch.setattr(llm, "CALL_LOG", {"path": str(tmp_path / "calls.jsonl")})
    m = llm.LLM(None, route="sub")
    m.call("s2", llm.HAIKU, "rules" + llm.CUT + "item 1")
    (rec,) = fake()
    assert rec["system_file"] == llm.SUB_SYSTEM + "\n\nrules" and rec["prompt"] == "item 1"
    assert "--system-prompt" not in rec["argv"] and rec["listing"] == []
    (line,) = (tmp_path / "calls.jsonl").read_text().splitlines()
    assert json.loads(line)["cache_read_tokens"] == 20 and json.loads(line)["stage"] == "s2"


def test_api_route_marks_the_constant_part():
    msgs = [{"role": "user", "content": "rules" + llm.CUT + "item"}, {"role": "assistant", "content": "a"}]
    first, second = llm.api_blocks(msgs)
    assert first["content"][0] == {"type": "text", "text": "rules", "cache_control": {"type": "ephemeral"}}
    assert first["content"][1]["text"] == "item" and second == msgs[1]
    assert llm.api_blocks([{"role": "user", "content": "plain"}]) == [{"role": "user", "content": "plain"}]

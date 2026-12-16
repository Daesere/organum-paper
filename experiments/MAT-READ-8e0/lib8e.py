"""MAT-READ-8e0 shared: subscription call on 7a's layout (system block, paper block with cache mark, user text); imputed-cost ledger."""
import json
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[1] / "harness"), str(HERE.parents[1] / "experiments" / "MAT-READ-5")]
from organum_harness import llm  # noqa: E402

OUT = Path.home() / "organum-data" / "mat-read-8e0"
CEILING = 7.86 + 16.0          # follow-up: $16 more, chosen 2026-12-16
PAPER = os.environ.get("PAPER", "P1")


def pdir():
    """P1's files sit at the root of OUT; every other paper has its own folder"""
    d = OUT if PAPER == "P1" else OUT / "papers" / PAPER
    d.mkdir(parents=True, exist_ok=True)
    return d


def spent() -> float:
    return sum(json.loads(f.read_text()).get("total_cost_usd") or 0 for f in OUT.glob("**/replies/*.json"))


def call(arm: str, name: str, model: str, system: str, block: str | None, user: str, reserve: float = 0.0) -> dict:
    rd = pdir() / arm / "replies"
    rd.mkdir(parents=True, exist_ok=True)
    f = rd / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    if spent() + reserve >= CEILING:
        sys.exit(f"STOPPED before {arm} {name}: imputed {spent():.2f} + reserve {reserve} reaches ${CEILING}")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    content = ([{"type": "text", "text": block, "cache_control": {"type": "ephemeral", "ttl": "1h"}}] if block else []) + [{"type": "text", "text": user}]
    msg = json.dumps({"type": "user", "message": {"role": "user", "content": content}}) + "\n"
    env = llm.child_env({"CLAUDE_CODE_MAX_OUTPUT_TOKENS": "128000"})
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        sf = Path(sd) / "system.txt"
        sf.write_text(llm.SUB_SYSTEM + "\n\n" + system)
        cmd = llm.sub_command(model, str(sf))
        cmd[cmd.index("--output-format") + 1] = "stream-json"
        cmd += ["--input-format", "stream-json", "--verbose"]
        llm._log_command_once(cmd)
        t = time.time()
        r = subprocess.run(cmd, input=msg, cwd=d, env=env, capture_output=True, text=True, timeout=3600)
    lines = [json.loads(x) for x in r.stdout.splitlines() if x.startswith("{")]
    j = next((x for x in lines if x.get("type") == "result"), None)
    if j is None or j.get("is_error") or not j.get("result"):
        (rd / f"{name}.failed.txt").write_text(r.stdout[-20000:] + "\n--- stderr ---\n" + r.stderr[-5000:])
        sys.exit(f"STOPPED {arm} {name}: {(json.dumps(j) if j else r.stdout[-600:])[:700]}")
    j["seconds"] = round(time.time() - t)
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    u = j.get("usage") or {}
    print(arm, name, f"{j['seconds']}s out {u.get('output_tokens')} write {u.get('cache_creation_input_tokens')} read {u.get('cache_read_input_tokens')} "
          f"${j.get('total_cost_usd', 0):.2f}; total ${spent():.2f}", flush=True)
    return j


import re  # noqa: E402
import run6a  # noqa: E402


def prompt():
    """8b's whole-library system text; the paper block is the drawn paper's"""
    x = dict(json.loads((Path.home() / "organum-data/mat-read-8b/prompts.json").read_text())[0])
    if PAPER != "P1":
        x["block"] = f"## The paper (arXiv {PAPER})\n\n<paper>\n" + (OUT / "text" / f"{PAPER}.txt").read_text() + "\n</paper>"
    return x


def claims():
    """[(namespace, sentence)] of the drawn claims of PAPER"""
    if PAPER == "P1":
        p = json.loads((OUT / "claims.json").read_text())["papers"]["P1"]
    else:
        p = json.loads((OUT / "claims2.json").read_text())["papers"][PAPER]
    return [(f"C{n}", p["sentences"][n - 1]) for n in p["drawn"]]


def parts(text):
    """{namespace: lean} for replies with a `### C<n>` header before each ```lean block."""
    return dict(re.findall(r"(?ms)^###\s*(C\d+)[^\n]*\n.*?^```lean[^\n]*\n(.*?)^```", text))


def compile_(src):
    ok, out = run6a.compile_(src)
    return ok, out, len(re.findall(r": error", out))


FORM = """For each sentence below, state the claim it makes as `def claim{S} (b : Block) : Prop` and prove it for the paper's data: `theorem claim{S}_holds : claim{S} block := ...`. The predicate says what the sentence says, no more and no less, and takes every number, comparison and verdict it rests on from `b` (never from `block` or a constant of the paper's data). No `sorry`, `axiom` or `native_decide`. If the data do not support the sentence, state the strongest reading that the data do support and say so in a comment.
Your code is appended to the block file, so for each sentence write `namespace C<n> ... end C<n>` around it (no imports). For each, give a header line `### C<n>` followed by one ```lean block."""


def sentences_text(cs):
    return "\n".join(f"- {ns}: \"{s}\"" for ns, s in cs)


def mentions_b(lean, name):
    """the def's body uses its argument and no paper data directly"""
    m = re.search(r"(?ms)^def " + name + r"\b\s*\((\w+)[^\n]*?:=?(.*?)^theorem", lean)
    if not m:
        return None
    b, body = m.group(1), m.group(2)
    return {"uses_arg": bool(re.search(r"(?<![\w'])" + b + r"(?![\w'])", body)),
            "names_data": bool(re.search(r"(?<![\w.])block\b", body))}


def state(reader, block, code, ns, S):
    """compile block + one claim; code checks"""
    src = block + "\n" + code
    ok, out, n = compile_(src)
    clean = re.sub(r"--[^\n]*", "", re.sub(r"(?s)/-.*?-/", "", code))
    bad = re.findall(r"\b(sorry|axiom|native_decide)\b", clean)
    return {"reader": reader, "claim": ns, "ok": ok and not bad, "errors": n, "banned": bad, "b": mentions_b(clean, "claim" + S), "out": out[-4000:]}

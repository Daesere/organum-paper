"""MAT-READ-8c shared: subscription call on 7a's layout (system block, paper block with cache mark, user text); imputed-cost ledger."""
import json
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[1] / "harness"), str(HERE.parents[1] / "experiments" / "MAT-READ-5")]
from organum_harness import llm  # noqa: E402

OUT = Path.home() / "organum-data" / "mat-read-8c"
CEILING = 15.0


def spent() -> float:
    return sum(json.loads(f.read_text()).get("total_cost_usd") or 0 for f in OUT.glob("*/replies/*.json"))


def call(arm: str, name: str, model: str, system: str, block: str | None, user: str, reserve: float = 0.0) -> dict:
    rd = OUT / arm / "replies"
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

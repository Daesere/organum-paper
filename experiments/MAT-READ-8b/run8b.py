"""MAT-READ-8b steps 2-3: arm A2 (Opus) or B (Sonnet) on 7a's cache layout. Both papers' calls first (so paper 2 reads paper 1's library
cache inside its lifetime), then compile, one repair. Subscription route. A saved call is never made again; stops at CEILING imputed.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run8b.py A2|B"""
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[1] / "harness"), str(HERE.parents[1] / "experiments" / "MAT-READ-5")]
from organum_harness import llm  # noqa: E402
import run6a  # noqa: E402

OUT = Path.home() / "organum-data" / "mat-read-8b"
CEILING = 20.0
MODEL = {"A2": llm.OPUS, "B": llm.SONNET}


def spent() -> float:
    return sum(json.loads(f.read_text()).get("total_cost_usd") or 0 for f in OUT.glob("*/replies/*.json"))


def call(arm: str, name: str, system: str, block: str, user: str, reserve: float) -> dict:
    rd = OUT / arm / "replies"
    rd.mkdir(parents=True, exist_ok=True)
    f = rd / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    if spent() + reserve >= CEILING:
        sys.exit(f"STOPPED before {arm} {name}: imputed {spent():.2f} + reserve {reserve} reaches ${CEILING}")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    content = [{"type": "text", "text": block, "cache_control": {"type": "ephemeral", "ttl": "1h"}}, {"type": "text", "text": user}]
    msg = json.dumps({"type": "user", "message": {"role": "user", "content": content}}) + "\n"
    env = llm.child_env({"CLAUDE_CODE_MAX_OUTPUT_TOKENS": "128000"})
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        sf = Path(sd) / "system.txt"
        sf.write_text(llm.SUB_SYSTEM + "\n\n" + system)
        cmd = llm.sub_command(MODEL[arm], str(sf))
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
    print(arm, name, f"{j['seconds']}s out {u.get('output_tokens')} write {u.get('cache_creation_input_tokens')} "
          f"read {u.get('cache_read_input_tokens')} ${j.get('total_cost_usd', 0):.2f}; total ${spent():.2f}", flush=True)
    return j


def main(arm: str):
    prompts = json.loads((OUT / "prompts.json").read_text())
    firsts = {}
    for x in prompts:
        firsts[x["key"]] = call(arm, f"{x['key']}.1", x["system"], x["block"], x["tail"], 6.0 if x["key"] == "P1" else 1.0)
    u = firsts["P2"].get("usage") or {}
    print(arm, "P2 library cache read:", u.get("cache_read_input_tokens"), "write:", u.get("cache_creation_input_tokens"), flush=True)
    for x in prompts:
        first = firsts[x["key"]]["result"]
        lean = run6a.blocks(first, "lean")
        ok, out = run6a.compile_(lean)
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-8000:], "repaired": None}
        if not ok and spent() < CEILING - 4:
            user = llm.sub_prompt([{"role": "user", "content": x["tail"]}, {"role": "assistant", "content": first},
                                   {"role": "user", "content": run6a.REPAIR % out[:30000]}])
            second = call(arm, f"{x['key']}.2", x["system"], x["block"], user, 1.0)["result"]
            lean2 = run6a.blocks(second, "lean")
            ok2, out2 = run6a.compile_(lean2)
            res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-8000:])
            lean = lean2 if ok2 else lean
        texts = [json.loads(f.read_text())["result"] for f in sorted((OUT / arm / "replies").glob(f"{x['key']}.[12].json"))]
        js = [b for b in (run6a.blocks(t, "json") for t in texts) if b]
        (OUT / arm / f"{x['key']}.lean").write_text(lean)
        (OUT / arm / f"{x['key']}.json").write_text(js[-1] if js else "{}")
        (OUT / arm / f"compile_{x['key']}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        print(arm, x["key"], "compile:", "ok" if ok else f"failed ({res['first_errors']}) repair {res['repaired']}", flush=True)


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ or sys.argv[1:] not in (["A2"], ["B"]):
        sys.exit(__doc__)
    main(sys.argv[1])

"""MAT-READ-8a steps 2-3: arm A (Opus) or B (Sonnet), one call per paper on the load-bearing-scope prompt, compile, one repair if the
budget allows. Subscription route only; a saved call is never made again; stops when the imputed total of all 8a calls passes CEILING.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run8a.py A|B"""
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

OUT = Path.home() / "organum-data" / "mat-read-8a"
CEILING = 12.0
MODEL = {"A": llm.OPUS, "B": llm.SONNET}
WORK = run6a.WORK


def spent() -> float:
    return sum(json.loads(f.read_text()).get("total_cost_usd") or 0 for f in OUT.glob("*/replies/*.json"))


def call(arm: str, name: str, head: str, user: str, reserve: float = 0.0) -> dict:
    rd = OUT / arm / "replies"
    rd.mkdir(parents=True, exist_ok=True)
    f = rd / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    if spent() + reserve >= CEILING:
        sys.exit(f"STOPPED before {arm} {name}: imputed {spent():.2f} + reserve {reserve} reaches the ${CEILING} ceiling")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    env = llm.child_env({"CLAUDE_CODE_MAX_OUTPUT_TOKENS": "128000"})
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        system = Path(sd) / "system.txt"
        system.write_text(llm.SUB_SYSTEM + "\n\n" + head)
        cmd = llm.sub_command(MODEL[arm], str(system))
        llm._log_command_once(cmd)
        t = time.time()
        r = subprocess.run(cmd, input=user, cwd=d, env=env, capture_output=True, text=True, timeout=3600)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        (rd / f"{name}.failed.txt").write_text(r.stdout + "\n--- stderr ---\n" + r.stderr)
        sys.exit(f"STOPPED {arm} {name}: no JSON reply: {(r.stderr or r.stdout)[:500]}")
    j["seconds"] = round(time.time() - t)
    if j.get("is_error") or not j.get("result"):
        (rd / f"{name}.failed.txt").write_text(json.dumps(j, indent=1))
        sys.exit(f"STOPPED {arm} {name}: {json.dumps(j)[:600]}")
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    u = j.get("usage") or {}
    print(arm, name, f"{j['seconds']}s turns {j.get('num_turns')} out {u.get('output_tokens')} write {u.get('cache_creation_input_tokens')} "
          f"read {u.get('cache_read_input_tokens')} ${j.get('total_cost_usd'):.2f}; total ${spent():.2f}", flush=True)
    return j


def main(arm: str):
    prompts = json.loads((OUT / "prompts.json").read_text())
    for x in prompts:                                   # P1 then P2, back to back: P2 reads P1's library cache
        first = call(arm, f"{x['key']}.1", x["head"], x["tail"], reserve=4.0 if x["key"] == "P1" else 0.5)["result"]
        lean = run6a.blocks(first, "lean")
        ok, out = run6a.compile_(lean)
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-8000:], "repaired": None}
        if not ok and spent() < CEILING - 1.5:
            user = llm.sub_prompt([{"role": "user", "content": x["tail"]}, {"role": "assistant", "content": first},
                                   {"role": "user", "content": run6a.REPAIR % out[:30000]}])
            second = call(arm, f"{x['key']}.2", x["head"], user)["result"]
            lean2 = run6a.blocks(second, "lean")
            ok2, out2 = run6a.compile_(lean2)
            res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-8000:])
            if ok2:
                lean = lean2
        (OUT / arm / f"{x['key']}.lean").write_text(lean)
        texts = [json.loads(f.read_text())["result"] for f in sorted((OUT / arm / "replies").glob(f"{x['key']}.[12].json"))]
        js = [b for b in (run6a.blocks(t, "json") for t in texts) if b]
        (OUT / arm / f"{x['key']}.json").write_text(js[-1] if js else "{}")
        (OUT / arm / f"compile_{x['key']}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        print(arm, x["key"], "compile:", "ok" if ok else f"failed ({res['first_errors']}) repair {res['repaired']}", flush=True)


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub" or "ANTHROPIC_API_KEY" in os.environ or sys.argv[1:] not in (["A"], ["B"]):
        sys.exit(__doc__)
    main(sys.argv[1])

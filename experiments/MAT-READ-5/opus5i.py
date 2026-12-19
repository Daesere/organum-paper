"""MAT-READ-5i step 3: one Opus call per drawn number on the prompts build5i.py wrote, then the pipeline's compile check.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u opus5i.py check     code only: the compile path on 5f's three example records
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u opus5i.py run
Replies are saved one file per number in ~/organum-data/mat-read-5/5i/ and never asked twice. No repair round: one call per number.
The run stops if the second call reads nothing from the cache (the shared head is ~300k tokens) or if the imputed cost passes STOP."""
import json
import os
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = Path.home() / "organum-data" / "mat-read-5" / "5i"
STOP = 10.0                                                        # imputed $
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="opus5i-"))
sys.path.insert(0, str(HERE))
_argv, sys.argv = sys.argv, ["x", "check"]
import run5f  # noqa: E402
sys.argv = _argv
from organum_harness import llm, staged_3d  # noqa: E402


def compiled(rd, number_id: str, ans: dict, n: int) -> dict:
    """The pipeline's check of one record: stage 4's answer made into a record and compiled on its own. The answer's own unit word
    and types are used as they are (no fallback to the pipeline's unit word, no block override of the kind)."""
    if str(ans.get("status") or "ok") != "ok":
        return {"result": "no record written", "why": str(ans.get("why") or "")}
    types = ans.get("types") or {}
    unit = (ans.get("unit") or {}).get("word") if isinstance(ans.get("unit"), dict) else ans.get("unit")
    if any(str(types.get(s, "")).startswith("new:") for s in "SPCM") or str(unit).startswith("new:"):
        return {"result": "new word, not compiled"}
    it = dict(rd.by_id()[number_id], unit_word=None)
    rec = staged_3d.Reader3d.make_record(rd, it, ans, n)
    if rec is None:
        return {"result": "no record could be made", "why": f"unit word {unit!r} known: {unit in rd.known}; types {types}"}
    ext = str(ans.get("extent") or "exact").lower()
    if ext in ("below", "above"):
        rec["extent"] = ext
    elif ext == "range":
        return {"result": "range, not compiled (the reply format has no upper end)"}
    ok, out = rd.work.check(rd.record_src(rec))
    return {"result": "compiles" if ok else "does not compile", "src": rd.record_body(rec), "out": "" if ok else out[-2000:]}


def check():
    _, readers = run5f.prepare()
    picked = json.loads((HERE / "draw5i.json").read_text())
    for n, (k, i) in enumerate(picked["examples"], 1):
        d = json.loads((Path.home() / "organum-data" / "mat-read-5" / "5f" / "read_r1" / f"{k}.json").read_text())
        rec = next(x for x in d["records"] if x["item"] == i)
        ans = {"types": rec["types"], **rec["exprs"], "unit": {"word": rec["unit_word"]}, "obs_kind": rec["obs_kind"]}
        res = compiled(readers["r1", k], i, ans, n)
        print(k, i, res["result"], res.get("out", "")[:600], res.get("why", ""))


def run():
    llm.CALL_LOG["path"] = str(OUT / "calls.jsonl")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    (OUT / "replies").mkdir(parents=True, exist_ok=True)
    prompts = json.loads((OUT / "prompts.json").read_text())
    m = llm.LLM(None, route="sub")

    def ask(x):
        f = OUT / "replies" / f"{x['paper']}_{x['id']}.txt"
        if f.exists():
            return
        if m.cost() > STOP:
            raise llm.BudgetExceeded(f"imputed {m.cost():.2f} passed {STOP}")
        f.write_text(m.call("opus", llm.OPUS, x["prompt"]))
        print(x["id"], "done; imputed so far", round(m.cost(), 3), flush=True)

    try:
        todo = [x for x in prompts if not (OUT / "replies" / f"{x['paper']}_{x['id']}.txt").exists()]
        for k, x in enumerate(todo[:2]):
            ask(x)
            t = m.snapshot()[f"opus|{llm.OPUS}"]
            print("tokens so far", {a: t[a] for a in llm.KEYS}, flush=True)
            if k == 1 and not t["cache_read_tokens"]:
                sys.exit("STOPPED: the second call read nothing from the cache")
        with ThreadPoolExecutor(3) as ex:
            list(ex.map(ask, todo[2:]))
    except llm.UsageLimit as e:
        sys.exit(f"USAGE LIMIT ({e})")
    finally:
        (OUT / "spend.json").write_text(json.dumps({"route": "sub", "imputed_usd": round(m.cost(), 4), "tokens": m.snapshot()}) + "\n")

    _, readers = run5f.prepare()
    out = {}
    for n, x in enumerate(prompts, 1):
        text = (OUT / "replies" / f"{x['paper']}_{x['id']}.txt").read_text()
        try:
            reply = llm.parse_json(text)
            res = compiled(readers["r1", x["paper"]], x["id"], reply.get("record") or {}, n)
        except ValueError as e:
            reply, res = None, {"result": "reply is not JSON", "why": str(e)}
        out[f"{x['paper']}/{x['id']}"] = {"group": x["group"], "reply": reply, "compile": res}
    (OUT / "opus.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    print({r: sum(v["compile"]["result"] == r for v in out.values()) for r in {v["compile"]["result"] for v in out.values()}})


if __name__ == "__main__":
    if sys.argv[1:] == ["check"]:
        check()
    elif sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    elif os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("5i runs on the subscription route only (ORG_ROUTE=sub)")
    else:
        run()

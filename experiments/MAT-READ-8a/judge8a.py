"""MAT-READ-8a arm D: the 6c field judge (Sonnet) vs the same prompt on Haiku, on a small seeded sample of A's records.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge8a.py [N per paper]"""
import hashlib
import json
import random
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parents[1] / "harness"), str(HERE.parents[1] / "experiments" / "MAT-READ-5")]
import judge6c  # noqa: E402
import records6c  # noqa: E402
import run8a  # noqa: E402
import score6b  # noqa: E402
from organum_harness import llm  # noqa: E402

OUT = run8a.OUT
CEIL = run8a.CEILING


def call(model: str, user: str) -> dict:
    d0 = OUT / "D" / "replies"
    d0.mkdir(parents=True, exist_ok=True)
    f = d0 / (model + "_" + hashlib.sha1(user.encode()).hexdigest()[:16] + ".json")
    if f.exists():
        return json.loads(f.read_text())
    if run8a.spent() >= CEIL - 0.03:
        sys.exit(f"STOPPED: imputed {run8a.spent():.3f} at the ${CEIL} ceiling")
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        sf = Path(sd) / "system.txt"
        sf.write_text(llm.SUB_SYSTEM + "\n\n" + judge6c.FIELD_PROMPT)
        r = subprocess.run(llm.sub_command(model, str(sf)), input=user, cwd=d, env=llm.child_env(), capture_output=True, text=True, timeout=900)
    j = json.loads(r.stdout)
    if j.get("is_error") or not j.get("result"):
        sys.exit("STOPPED: " + json.dumps(j)[:500])
    j["parsed"] = llm.parse_json(j["result"])
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    print(model, f"${j['total_cost_usd']:.3f} total ${run8a.spent():.3f}", flush=True)
    return j


def items(n: int) -> list:
    out = []
    for key, k in (("P1", "2104.10991"), ("P2", "2103.17110")):
        lean = (OUT / "A" / f"{key}.lean").read_text()
        rows, defs = records6c.rows(run8a.WORK, lean)
        entries = (json.loads((OUT / "A" / f"{key}.json").read_text())).get("observations") or []
        pool = []
        for r, m in zip(rows, score6b.entry_match(rows, entries)):
            o = entries[m] if m is not None else {}
            if o.get("quote") and "Int." in r["value"]:
                pool.append((r, o))
        print(key, "rows", len(rows), "with a quote and an integer value", len(pool))
        for r, o in random.Random(0).sample(pool, min(n, len(pool))):
            ctx, cover = judge6c.context(k, str(o["quote"]), "")
            stated = str((o.get("fields") or {}).get("source", "")) or "(none)"
            rec = [f"subject : {r['S']} = {r['subject']}", f"property : {r['P']} = {r['property']}", f"value : {r['value']}", f"unit : {r['unit']}",
                   f"method : {r['M']} = {r['method']}", f"conditions : {r['C']} = {r['conditions']}", f"source : {stated}"]
            used = "\n\n".join(defs[w] for w in r["words"].split() if w in defs)
            text = (f"## The paper (arXiv {k})\n\nQuote: {o['quote']}\n\nThe paragraph or table it stands in:\n<context>\n{ctx}\n</context>\n\n"
                    "## The record\n\n" + "\n".join(rec) + f"\n\n## The words the record uses\n\n```lean\n{used}\n```\n")
            out.append({"paper": key, "name": r["name"], "text": text})
    return out


if __name__ == "__main__":
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 5
    its = items(n)
    print("sample", len(its), "input chars", sum(len(i["text"]) for i in its), flush=True)
    res = []
    for it in its:
        s, h = call(llm.SONNET, it["text"])["parsed"], call(llm.HAIKU, it["text"])["parsed"]
        res.append({"paper": it["paper"], "name": it["name"], "sonnet": s, "haiku": h})
    (OUT / "D" / "result.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    same = tot = 0
    faith = {"sonnet": 0, "haiku": 0}
    for r in res:
        for f in judge6c.FIELDS:
            tot += 1
            same += r["sonnet"][f]["verdict"] == r["haiku"][f]["verdict"]
        for m in ("sonnet", "haiku"):
            faith[m] += all(r[m][f]["verdict"] in ("right", "empty-ok") for f in judge6c.FIELDS)
    print("records", len(res), "field verdicts equal", same, "of", tot, "| all-fields-faithful records:", faith)

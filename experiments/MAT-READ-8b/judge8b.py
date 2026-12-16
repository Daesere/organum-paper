"""MAT-READ-8b step 5: the 6c field judge (Sonnet only) on a seeded sample of an arm's records. Same seed and size for every arm.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge8b.py DIR TAG N      (N records per paper; DIR holds P1/P2 .lean and .json)
Replies saved under 8b/J/replies (counted against the ceiling); a reply already saved by 8a's D for the same text is reused, not paid again."""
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
import run6a  # noqa: E402
import run8b  # noqa: E402
import score6b  # noqa: E402
from organum_harness import llm  # noqa: E402

OUT = run8b.OUT
OLD = Path.home() / "organum-data" / "mat-read-8a" / "D" / "replies"
F = judge6c.FIELDS


def call(user: str) -> dict:
    h = hashlib.sha1(user.encode()).hexdigest()[:16]
    old = OLD / f"{llm.SONNET}_{h}.json"
    if old.exists():
        return json.loads(old.read_text()) | {"reused": True}
    rd = OUT / "J" / "replies"
    rd.mkdir(parents=True, exist_ok=True)
    f = rd / f"{h}.json"
    if f.exists():
        return json.loads(f.read_text())
    if run8b.spent() >= run8b.CEILING - 0.05:
        sys.exit(f"STOPPED: imputed {run8b.spent():.2f} at the ${run8b.CEILING} ceiling")
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        sf = Path(sd) / "system.txt"
        sf.write_text(llm.SUB_SYSTEM + "\n\n" + judge6c.FIELD_PROMPT)
        r = subprocess.run(llm.sub_command(llm.SONNET, str(sf)), input=user, cwd=d, env=llm.child_env(), capture_output=True, text=True, timeout=900)
    j = json.loads(r.stdout)
    if j.get("is_error") or not j.get("result"):
        sys.exit("STOPPED: " + json.dumps(j)[:500])
    j["parsed"] = llm.parse_json(j["result"])
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    return j


def items(d: Path, n: int) -> list:
    out = []
    for key, k in (("P1", "2104.10991"), ("P2", "2103.17110")):
        rows, defs = records6c.rows(run6a.WORK, (d / f"{key}.lean").read_text())
        entries = (json.loads((d / f"{key}.json").read_text() or "{}")).get("observations") or []
        pool = [(r, entries[m]) for r, m in zip(rows, score6b.entry_match(rows, entries))
                if m is not None and entries[m].get("quote") and "Int." in r["value"]]
        print(key, "rows", len(rows), "judgeable", len(pool), flush=True)
        for r, o in random.Random(0).sample(pool, min(n, len(pool))):
            ctx, _ = judge6c.context(k, str(o["quote"]), "")
            stated = str((o.get("fields") or {}).get("source", "")) or "(none)"
            rec = [f"subject : {r['S']} = {r['subject']}", f"property : {r['P']} = {r['property']}", f"value : {r['value']}", f"unit : {r['unit']}",
                   f"method : {r['M']} = {r['method']}", f"conditions : {r['C']} = {r['conditions']}", f"source : {stated}"]
            used = "\n\n".join(defs[w] for w in r["words"].split() if w in defs)
            out.append({"paper": key, "name": r["name"], "text": f"## The paper (arXiv {k})\n\nQuote: {o['quote']}\n\nThe paragraph or table it stands in:\n<context>\n{ctx}\n</context>\n\n## The record\n\n" + "\n".join(rec) + f"\n\n## The words the record uses\n\n```lean\n{used}\n```\n"})
    return out


if __name__ == "__main__":
    d, tag, n = Path(sys.argv[1]), sys.argv[2], int(sys.argv[3])
    res = []
    for it in items(d, n):
        j = call(it["text"])
        res.append({"paper": it["paper"], "name": it["name"], "verdicts": {f: j["parsed"][f] for f in F}})
    (OUT / "J" / f"result_{tag}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    ok = lambda v: v in ("right", "empty-ok")
    print(tag, "records", len(res), "fields ok", sum(ok(r["verdicts"][f]["verdict"]) for r in res for f in F), "of", len(res) * len(F),
          "| fully right", sum(all(ok(r["verdicts"][f]["verdict"]) for f in F) for r in res), "| spent", round(run8b.spent(), 3))

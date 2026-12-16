"""MAT-READ-8c step 5: the 6c field judge (Sonnet) on a seeded sample of an arm's records plus the records that named claims rest on.
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge8c.py DIR TAG N [claims.json]
claims.json: {"P1": ["theoremName", ...], "P2": [...]}: every record whose name occurs in a named claim's statement (its theorem and the
Prop it states, in the Lean file) is judged too. A saved judge reply for the same text from 8a or 8b is reused, not paid again."""
import hashlib
import json
import random
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import lib8c  # noqa: F401  (puts the harness and MAT-READ-5 on the path)
import judge6c
import lib8c
import records6c
import run6a
import score6b
from organum_harness import llm

F = judge6c.FIELDS
OLD = [Path.home() / "organum-data" / "mat-read-8b" / "J" / "replies", Path.home() / "organum-data" / "mat-read-8a" / "D" / "replies"]


def call(user: str) -> dict:
    h = hashlib.sha1(user.encode()).hexdigest()[:16]
    for d in OLD:
        for f in (d / f"{h}.json", d / f"{llm.SONNET}_{h}.json"):
            if f.exists():
                return json.loads(f.read_text()) | {"reused": True}
    f = lib8c.OUT / "J" / "replies" / f"{h}.json"
    f.parent.mkdir(parents=True, exist_ok=True)
    if f.exists():
        return json.loads(f.read_text())
    if lib8c.spent() >= lib8c.CEILING - 0.05:
        sys.exit(f"STOPPED: imputed {lib8c.spent():.2f} at the ceiling")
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


def claim_text(lean: str, names: list) -> str:
    out = []
    for n in names:
        m = re.search(r"^(?:theorem|lemma)\s+" + re.escape(n) + r"\b[^\n]*(?:\n(?!\n)[^\n]*)*", lean, re.M)
        if m:
            out.append(m.group(0))
            t = re.search(r":\s*([A-Z]\w*)\s*:=", m.group(0))
            if t:
                p = re.search(r"^(?:abbrev|def)\s+" + t.group(1) + r"\b[^\n]*(?:\n(?!\n)[^\n]*)*", lean, re.M)
                out.append(p.group(0) if p else "")
    return "\n".join(out)


def items(d: Path, n: int, claims: dict) -> list:
    out = []
    for key, k in (("P1", "2104.10991"), ("P2", "2103.17110")):
        lean = (d / f"{key}.lean").read_text()
        rows, defs = records6c.rows(run6a.WORK, lean)
        entries = (json.loads((d / f"{key}.json").read_text() or "{}", strict=False)).get("observations") or []
        pool = [(r, entries[m]) for r, m in zip(rows, score6b.entry_match(rows, entries))
                if m is not None and entries[m].get("quote") and "Int." in r["value"]]
        ctext = claim_text(lean, claims.get(key, []))
        forced = [p for p in pool if re.search(r"\b" + re.escape(p[0]["name"].split(".")[-1]) + r"\b", ctext)]
        rest = [p for p in pool if p not in forced]
        pick = forced + random.Random(0).sample(rest, min(n, len(rest)))
        print(key, "rows", len(rows), "judgeable", len(pool), "forced by claims", len(forced), "sample", len(pick) - len(forced), flush=True)
        for r, o in pick:
            ctx, _ = judge6c.context(k, str(o["quote"]), "")
            stated = str((o.get("fields") or {}).get("source", "")) or "(none)"
            rec = [f"subject : {r['S']} = {r['subject']}", f"property : {r['P']} = {r['property']}", f"value : {r['value']}", f"unit : {r['unit']}",
                   f"method : {r['M']} = {r['method']}", f"conditions : {r['C']} = {r['conditions']}", f"source : {stated}"]
            used = "\n\n".join(defs[w] for w in r["words"].split() if w in defs)
            out.append({"paper": key, "name": r["name"], "forced": (r, o) in forced,
                        "text": f"## The paper (arXiv {k})\n\nQuote: {o['quote']}\n\nThe paragraph or table it stands in:\n<context>\n{ctx}\n</context>\n\n## The record\n\n" + "\n".join(rec) + f"\n\n## The words the record uses\n\n```lean\n{used}\n```\n"})
    return out


if __name__ == "__main__":
    d, tag, n = Path(sys.argv[1]), sys.argv[2], int(sys.argv[3])
    claims = json.loads(Path(sys.argv[4]).read_text()) if len(sys.argv) > 4 else {}
    res = []
    for it in items(d, n, claims):
        j = call(it["text"])
        res.append({"paper": it["paper"], "name": it["name"], "forced": it["forced"], "reused": bool(j.get("reused")), "verdicts": {f: j["parsed"][f] for f in F}})
    (lib8c.OUT / "J" / f"result_{tag}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    ok = lambda v: v in ("right", "empty-ok")
    for sub, name in ((res, "all"), ([r for r in res if r["forced"]], "claim records"), ([r for r in res if not r["forced"]], "sampled")):
        print(tag, name, "records", len(sub), "fields ok", sum(ok(r["verdicts"][f]["verdict"]) for r in sub for f in F), "of", len(sub) * len(F),
              "| fully right", sum(all(ok(r["verdicts"][f]["verdict"]) for f in F) for r in sub))
    print("spent", round(lib8c.spent(), 3))

"""MAT-READ-3c, code only: unit errors in 3b's Haiku records (the 5 papers, both reads) by the pint check, and the 3c check's self-test."""
import collections, json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "harness"))
from organum_harness import paperparse, staged_3c  # noqa: E402
H = Path.home() / "organum-data" / "mat-read-3"
B = H / "3b"
keys = json.loads((B / "sonnet_papers.json").read_text())["chosen"]
known = staged_3c.known_units([])
out = {"papers": keys, "reads": {}}
for run in ("r1", "r2"):
    c = collections.Counter(); wrong = []; lost = collections.Counter()
    for k in keys:
        r = json.loads((B / f"read_{run}" / f"{k}.json").read_text())
        parsed = paperparse.parse((Path.home() / "organum-data/mat-read-1/papers" / f"{k}.txt").read_text())
        units = {u["id"]: u for u in parsed["units"]}
        for rec in r["records"]:
            u = units.get(rec["unit"])
            if u and u["kind"] == "row":
                t = next(t for t in parsed["tables"] if t["id"] == u["table"])
                span, hdr = u["text"], units[t["rows"][0]]["text"] + " " + (t["caption"] or "")
            else:
                span, hdr = (u["text"] if u else rec["quote"]), ""
            try:
                res = staged_3c.unit_error(rec, span, hdr, known)
            except Exception:
                res = "unchecked"
            c[res] += 1
            if res == "wrong":
                wrong.append((k, rec["item"], rec["number"], rec["unit_expr"][:60]))
        st = {i["id"]: i["status"] for i in r["items"]}
        for i in r["items"]:
            lost[i["status"] if i["status"] in ("record",) or str(i["status"]).startswith("claim") else "lost:" + str(i["status"])] += 1
    out["reads"][run] = {"records": sum(c.values()), "unit_check": dict(c), "wrong_examples": wrong[:6], "items": dict(lost)}
    print(run, dict(c), "wrong examples", wrong[:4])
print("self-test, the 3b error class (meV as 1e-22 J):", staged_3c.check_unit({"pint": "meV", "factor": "1e-22", "dim": {"length": 2, "mass": 1, "time": -2}})[:2])
print("self-test, kcal/mol as kJ/mol:", staged_3c.check_unit({"pint": "kcal/mol", "factor": "1000", "dim": {"length": 2, "mass": 1, "time": -2, "amount": -1}})[:2])
(H / "3c" / "unit_baseline.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")

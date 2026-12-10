"""Stop check summary: item counts per stage, whether the ledger closes, $ per paper, projected total.
Usage: python3 -I stopcheck.py DIR   (DIR = ~/organum-data/mat-read-2/S_chk)"""
import collections, json, sys
from pathlib import Path

PAPERS_CHARS = 1227780      # characters of the 20 papers (wc -c of the texts)
d = Path(sys.argv[1])
rows, tot_cost, tot_chars = [], 0.0, 0
for f in sorted(d.glob("*.json")):
    r = json.loads(f.read_text())
    chars = len(open(Path.home() / "organum-data/mat-read-1/papers" / f"{r['paper']}.txt").read())
    its, led = r["items"], r["log"]["ledger"]
    s2 = collections.Counter((i.get("s2") or {}).get("status", "omitted") if (i.get("s2") or {}).get("status") == "ok" else "reason" for i in its)
    claims = collections.Counter(c.get("outcome") or "reason" for c in r["claims"])
    rows.append({
        "paper": r["paper"], "units": len(r["units"]), "labels": r["log"]["labels"],
        "stage1_items": len(its), "stage1_data": sum(i["kind"] == "data" for i in its), "stage1_claim": sum(i["kind"] == "claim" for i in its),
        "stage2_ok": s2["ok"], "stage2_reason": s2["reason"], "stage2_omitted": r["log"]["counts"].get("stage2_omitted"),
        "stage3_words_missing": r["log"]["counts"]["words_missing"], "stage3_defined": (r["log"].get("words_compiled") or {}).get("defined"),
        "stage3_search_hits": r["log"]["search"]["hits"],
        "stage4_records": len(r["records"]), "stage4_repair_rounds": r["log"].get("record_repairs", 0),
        "stage5_claims": dict(claims), "stage6_flagged_records": sum(bool(x.get("digits_ok") is False or x.get("verdict") == "different" or x.get("vacuous")) for x in r["records"]),
        "ledger": led, "closes": led["closes"], "cost_usd": r["cost_usd"], "chars": chars, "error": r["error"],
        "tokens": r["tokens"]})
    tot_cost += r["cost_usd"]; tot_chars += chars
for r in rows:
    print(json.dumps({k: v for k, v in r.items() if k != "tokens"}, ensure_ascii=False))
per_char = tot_cost / tot_chars
print(f"\n$ per paper: {tot_cost / len(rows):.3f} (mean of {len(rows)}); $ per 1000 chars {per_char * 1000:.4f}")
print(f"projected, one S run on the 20 papers: ${per_char * PAPERS_CHARS:.2f}; two runs: ${2 * per_char * PAPERS_CHARS:.2f}")
print("all ledgers close:", all(r["closes"] for r in rows))

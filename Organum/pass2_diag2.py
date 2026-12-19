"""Follow-up to pass2_diag.py: settles the two open points from saved outputs only. No model or API call.
  python3 -I pass2_diag2.py [~/organum-data/mat-read-3/3c]
1. kind (data/claim) of every repeat, split by what the reread did.
2. for data repeats with no missing list: did any compile round fail in that read, and is the item named in a failing round's output."""
import json, re, sys, collections
from pathlib import Path
D = Path(sys.argv[1]).expanduser() if len(sys.argv) > 1 else Path.home() / "organum-data/mat-read-3/3c"
WND = "word not definable"
kinds = collections.Counter()
nomiss = collections.Counter()
for rd in ("r1", "r2"):
    for f in sorted((D / f"read_{rd}").glob("*.json")):
        res = json.loads(f.read_text())
        rounds = res["log"].get("records_rounds", [])
        bad_out = " ".join(r.get("out", "") for r in rounds if not r.get("ok")) + " " + (res["log"].get("records_compile_out") or "")
        any_fail = any(not r.get("ok") for r in rounds)
        repairs = res["log"].get("record_repairs", 0)
        for it in res["items"]:
            if not it.get("rescue2") or it["status"] != WND:
                continue
            kinds[it["kind"]] += 1
            s4 = it.get("s4") if isinstance(it.get("s4"), dict) else {}
            if it["kind"] == "data" and s4.get("status") == WND and not s4.get("missing"):
                named = bool(re.search(r"r\d+_" + re.escape(it["id"].replace(".", "_")), bad_out))
                nomiss[("read had a failing compile round" if any_fail else "read had NO failing compile round",
                        "item named in failing output" if named else "item not named")] += 1
        print(f"{rd} {res['paper']}: compile rounds {len(rounds)}, failing {sum(not r.get('ok') for r in rounds)}, repairs {repairs}")
print("\nrepeats by kind:", dict(kinds))
print("data repeats with no missing list:")
for k, n in nomiss.most_common():
    print(f"  {n:4d}  {k[0]}; {k[1]}")

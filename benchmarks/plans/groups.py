"""Writes project/data/arthritis.csv: every rheumatoid arthritis group of ../fig2b/arms-v2.jsonl for which the share
improved (ACR20), serious events, patients, weeks and side effects are all recorded. Run once, before any question."""
import csv
import json
from decimal import Decimal

from solve import EFFECTS, HERE

# the medicine behind a code name or a name with its dose; the rest is the name before the first + or :
NAMES = {"cp-690": "tofacitinib", "ain457": "secukinumab", "m2591": "evobrutinib", "m2951": "evobrutinib", "cdp870": "certolizumab",
         "certolizumab": "certolizumab", "filgotinib": "filgotinib", "baricitinib": "baricitinib", "peficitinib": "peficitinib"}


def medicine(key):
    return next((name for part, name in NAMES.items() if part in key), key.split("+")[0].split(":")[0].strip())


rows = [json.loads(line) for line in open(HERE.parent / "fig2b/arms-v2.jsonl", encoding="utf-8")]
rows = [r for r in rows if r["family"] == "ra_acr20" and r["named_aes"] and r["value"] and r["sae_counts"] and r["weeks"]]
rows.sort(key=lambda r: (r["nct"], r["arm"]))
with open(HERE / "project/data/arthritis.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(["id", "trial", "medicine", "works", "events", "patients", "weeks", *EFFECTS])
    for i, r in enumerate(rows, 1):
        w.writerow([f"R{i:02d}", r["nct"], medicine(r["drug_key"]), Decimal(str(r["value"])) / 100, *r["sae_counts"], int(r["weeks"]),
                    *(str((r["named_aes"].get(e) or 0) >= 0.05).lower() for e in EFFECTS)])
print(len(rows), "groups")

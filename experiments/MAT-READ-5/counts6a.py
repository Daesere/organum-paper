"""MAT-READ-6a step 5, code only: counts in the formalised sections, Opus against 5f's two reads. No model call.

  python3 -u counts6a.py
The sections are the eight that hold the drawn numbers; 2.1.2 was formalised by mistake and is left out. 5f's records are placed in a
section by their table (the paper's table ids) or by their sentence's letters. Numbers are compared as absolute values, per section,
as multisets; Opus's two readings of one value in one quote count once."""
import collections
import json
import re
from decimal import Decimal

import run6a

H = run6a.DATA
TABLES = {("2104.10991", "T1"): "P1-corr", ("2104.10991", "T2"): "P1-results", ("2104.10991", "T3"): "P1-solids",
          ("2104.10991", "T4"): "P1-pt", ("2104.10991", "T5"): "P1-thermo", ("2103.17110", "T2"): "P2-2.3"}
OUTSIDE = "P2-2.1.2"


def letters(s: str) -> str:
    s = re.sub(r"\[cite[^\]]*\]|\[ref\]|\\(cite|ref|eqref|label)\{[^}]*\}|\\[A-Za-z]+", " ", s)
    return re.sub(r"[^a-z]", "", s.lower())


def dec(r) -> Decimal:
    m = re.search(r"Int\.(ofNat|negSucc) (\d+)", r["value"])
    v = int(m[2]) if m[1] == "ofNat" else -(int(m[2]) + 1)
    e = re.search(r"(-?\d+)\)?\s*$", r["unit"])
    return Decimal(v).scaleb(int(e[1]) if e else 0)


def main():
    prompts = json.loads((run6a.OUT / "prompts.json").read_text())
    records = json.loads((run6a.OUT / "records.json").read_text())
    secs = [x for x in prompts if x["key"] != OUTSIDE]
    out = {"sections": {}}
    for x in secs:
        key, k = x["key"], x["paper"]
        lean = (run6a.OUT / f"{key}.lean").read_text()
        js = json.loads((run6a.OUT / f"{key}.json").read_text())
        obs = {str(o.get("record", "")).split(".")[-1]: o for o in js["observations"]}
        # Opus's numbers, one per (value, quote); upper ends of ranges count as numbers
        mine = set()
        for r in records[key]:
            q = letters(str(obs.get(r["name"].split(".")[-1], {}).get("quote", ""))) + str(obs.get(r["name"].split(".")[-1], {}).get("quote", ""))
            mine.add((abs(dec(r)).normalize(), q))
        ends = [dec({"value": r["extent"], "unit": r["unit"]}) for r in records[key] if "range" in r["extent"]]
        theirs = {}
        for run in ("r1", "r2"):
            d = json.loads((H / "5f" / f"read_{run}" / f"{k}.json").read_text())
            sect = letters(x["section"])
            got = []
            for it in d["items"]:
                if it["status"] not in ("record", "end of range of record", "claim proved", "claim open", "claim disproved") or not it.get("values"):
                    continue
                if it["status"].startswith("claim"):
                    continue
                uid = it["unit"]
                if re.match(r"T\d", uid):
                    here = TABLES.get((k, uid[:2])) == key
                else:
                    s = letters(d["units"].get(uid, it["quote"]))
                    chunks = [s[i:i + 30] for i in range(0, max(1, len(s) - 29), 30)]
                    here = sum(c in sect for c in chunks) * 2 > len(chunks)
                if here:
                    n = re.search(r"\d+(\.\d+)?", str(it["values"][0]["num"]))
                    got.append((Decimal(n[0]).normalize(), it["id"], it["quote"][:100]))
            theirs[run] = got
        have = collections.Counter(v for v, _ in mine) + collections.Counter(abs(v).normalize() for v in ends)
        s_ends = len(ends)
        s = {"opus_observations": len(js["observations"]), "opus_distinct_numbers": sum(have.values()), "range_upper_ends": s_ends}
        for run, got in theirs.items():
            c = collections.Counter(v for v, _, _ in got)
            only5 = c - have
            s[run] = {"5f_numbers": len(got), "5f_only": sum(only5.values()), "opus_only": sum((have - c).values()),
                      "5f_only_list": [(str(v), i, q) for v, i, q in got if v in only5]}
        nodigit = [o for o in js["observations"] if not re.search(r"\d", str((o.get("fields") or {}).get("value", "")))]
        s["not_a_number"] = [(o["record"].split(".")[-1], str(o["fields"].get("value"))[:50]) for o in nodigit]
        s["theorems"] = re.findall(r"^theorem\s+([^\s:({]+)", lean, re.M)
        s["props"] = re.findall(r"^def\s+([^\s:({]+)[^\n]*:\s*Prop\b", lean, re.M)
        s["new_types"] = re.findall(r"^(?:structure|inductive)\s+([^\s:({]+)", lean, re.M)
        s["new_units"] = re.findall(r"^def\s+([^\s:({]+)[^\n]*:\s*Organum\.U\b", lean, re.M)
        s["derived_from"] = len(re.findall(r"derivedFrom := \[[^\]]", lean))
        out["sections"][key] = s
    (run6a.OUT / "counts.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))
    for key, s in out["sections"].items():
        print(key, "obs", s["opus_observations"], "distinct numbers", s["opus_distinct_numbers"], "| not numbers", len(s["not_a_number"]),
              "| theorems", len(s["theorems"]), "open props", len(s["props"]), "| new types", len(s["new_types"]), "units", len(s["new_units"]))
        for run in ("r1", "r2"):
            r = s[run]
            print("    ", run, "5f", r["5f_numbers"], "5f only", r["5f_only"], "opus only", r["opus_only"])


if __name__ == "__main__":
    main()

"""MAT-READ-8b code checks on an arm's saved files (no model call):  python3 -I check8b.py DIR [DIR ...]   (each holds P1/P2 .lean and .json)
- numeric tokens of a record's value that are not in its quote; sign errors (value has a minus the quote does not put before that number);
  qualifier lost (the quote puts about/close to/approximately/~/>/< etc. before the number, the value carries none of them);
- claims: theorem/lemma names; disproved = type starts with the negation sign or name starts with not_;  forbidden words."""
import json
import re
import sys
from pathlib import Path

QUAL = r"(?:about|approximately|approx\.?|close to|around|roughly|nearly|almost|~|≈|<|>|≤|≥|up to|at least|over|below|above|more than|less than)"


def nums(s):
    return set(re.findall(r"\d+(?:\.\d+)?", s.replace("{,}", "")))


def one(d: Path) -> dict:
    t = {"records": 0, "tok_missing": 0, "sign_err": 0, "qual_lost": 0, "claims": 0, "disproved": 0, "forbidden": 0, "not_recorded": 0}
    names = {"sign": [], "qual": []}
    for k in ("P1", "P2"):
        lean = (d / f"{k}.lean").read_text()
        js = json.loads((d / f"{k}.json").read_text() or "{}", strict=False)
        t["not_recorded"] += len(js.get("not_recorded") or [])
        for o in js.get("observations") or []:
            q, v = str(o.get("quote", "")), str((o.get("fields") or {}).get("value", ""))
            t["records"] += 1
            nv = nums(v)
            if not nv:
                continue
            if nv - nums(q):
                t["tok_missing"] += 1
            first = sorted(nv, key=lambda x: v.find(x))[0]
            if re.search(r"(?<![\d.])[-−–]\s*" + re.escape(first), v) and not re.search(r"[-−–]\s*" + re.escape(first), q):
                t["sign_err"] += 1
                names["sign"].append(o.get("record"))
            m = re.search(r"(" + QUAL + r")\s*[-−–]?\s*" + re.escape(first) + r"(?!\d)", q, re.I)
            if m and not re.search(QUAL, v, re.I):
                t["qual_lost"] += 1
                names["qual"].append(o.get("record"))
        for m in re.finditer(r"^(?:theorem|lemma)\s+(\S+)\s*(?:\([^)]*\)\s*)*:\s*(¬?)", lean, re.M):
            t["claims"] += 1
            t["disproved"] += bool(m.group(2)) or m.group(1).startswith("not_")
        t["forbidden"] += len(re.findall(r"\b(sorry|admit|native_decide)\b|^\s*(axiom)\b", lean, re.M))
    t["names"] = names
    return t


if __name__ == "__main__":
    for a in sys.argv[1:]:
        r = one(Path(a))
        print(a, {k: v for k, v in r.items() if k != "names"}, {k: v[:6] for k, v in r["names"].items()})

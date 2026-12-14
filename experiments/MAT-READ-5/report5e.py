"""MAT-READ-5e report, code only: 4d against 5e. Writes results5e_tables.md.

  python3 report5e.py list 4d|5e     the records judged "different" with their reason, for reading
  python3 report5e.py                the tables

fields4d.json and fields5e.json hold my reading of every judged-different record: the fields its reason faults. A record is right on
the core fields (value, unit, subject, property) unless it was judged different and its reason faults one of them.
Agreement, over the numbers kept by a record in both reads, a retired word counted as its earliest:
  translation   same property type, unit word and value (the measure of 4d and before)
  core          same subject, property, unit and value (word and its fields)
  words only    core, comparing the subject and property words without their fields
  strict        core, and the same method and conditions"""
import collections
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "MAT-READ-3"))
import report3f as f  # noqa: E402  (also puts the harness on sys.path)
from organum_harness import llm  # noqa: E402

H = Path.home() / "organum-data"
ARMS = {"4d": H / "mat-read-4" / "4d", "5e": H / "mat-read-5" / "5e"}
PAPERS, RUNS = ("2104.10991", "2103.17110"), ("r1", "r2")
KEPT = ("record", "condition of record", "end of range of record")
FIELDS = ("value", "unit", "subject", "property", "conditions", "method", "obs kind", "source", "other")
CORE = {"value", "unit", "subject", "property"}
RETIRED = json.loads((HERE.parent / "MAT-READ-4" / "retired4d.json").read_text())


def earliest(x: str) -> str:
    for old, new in RETIRED.items():
        x = re.sub(r"(?<![\w.])" + re.escape(old) + r"(?![\w'])", new, x)
    return x


def load(arm, run_, k):
    res = json.loads((ARMS[arm] / f"read_{run_}" / f"{k}.json").read_text())
    for z in res["records"]:
        z["types"] = {s: earliest(t) for s, t in z["types"].items()}
        z["exprs"] = {s: earliest(t) for s, t in z["exprs"].items()}
        for key in ("unit_word", "unit_expr"):
            z[key] = earliest(z[key])
    return res


def different(arm):
    return {f"{k}/{r}/{z['item']}": z for k in PAPERS for r in RUNS for z in load(arm, r, k)["records"] if z.get("verdict") == "different"}


AGREE = {"translation": lambda z: (z["types"]["P"], z["unit_word"], z["v"]),
         "core, words only": lambda z: (z["types"]["S"], z["types"]["P"], z["v"], z["unit_expr"]),
         "core": lambda z: (f.field(z, "subject"), f.field(z, "property"), z["v"], z["unit_expr"]),
         "strict": lambda z: tuple(f.field(z, x) for x in f.FIELDS)}


def reason(it) -> str:
    """The number's final status, a failed check split by what failed it."""
    s, notes = it["status"], it.get("notes") or []
    if s.startswith("duplicate of"):
        return "duplicate"
    if s != "failed check":
        return s
    for n in notes:
        if n.startswith("flagged by stage 6: "):
            return "failed check: " + n.removeprefix("flagged by stage 6: ")
    last = notes[-1] if notes else ""
    for start, name in (("condition of", "condition not written into its record"), ("omitted by", last), ("stage 4 gave", "stage 4 status"),
                        ("no record could be written", "no record could be written"), ("range up to", "range end not a listed number")):
        if last.startswith(start):
            return "failed check: " + name
    return "failed check: other"


def column(arm, k, cls):
    reads = {r: load(arm, r, k) for r in RUNS}
    out = collections.OrderedDict()
    two = lambda fn: f"{fn('r1')} / {fn('r2')}"
    nums = {r: [i for i in reads[r]["items"] if i["kind"] == "data" and i["values"]] for r in RUNS}
    recs = {r: reads[r]["records"] for r in RUNS}
    diff = {r: [cls[f"{k}/{r}/{z['item']}"] for z in recs[r] if z.get("verdict") == "different"] for r in RUNS}
    out["Numbers"] = two(lambda r: len(nums[r]))
    out["Records written"] = two(lambda r: len(recs[r]))
    out["Kept"] = two(lambda r: sum(i["status"] in KEPT for i in nums[r]))
    out["Judged different"] = two(lambda r: len(diff[r]))
    for c in FIELDS:
        out[f"... faulting {c}"] = two(lambda r: sum(c in x for x in diff[r]))
    out["... faulting a core field"] = two(lambda r: sum(bool(CORE & set(x)) for x in diff[r]))
    out["... faulting no core field"] = two(lambda r: sum(not CORE & set(x) for x in diff[r]))
    out["Judged unclear"] = two(lambda r: sum(z.get("verdict") == "unclear" for z in recs[r]))
    out["Unit check: wrong"] = two(lambda r: sum(z.get("unit_ok") is False for z in recs[r]))
    acc = {r: (len(recs[r]) - sum(bool(CORE & set(x)) for x in diff[r]), len(recs[r])) for r in RUNS}
    out["Core-field accuracy"] = two(lambda r: f"{acc[r][0] / acc[r][1]:.0%} ({acc[r][0]} of {acc[r][1]})")
    x, y = ({(i["cand"], i["values"][0]["sig"]) for i in nums[r] if i["status"] in KEPT} for r in RUNS)
    out["Choice (Jaccard over kept numbers)"] = f"{len(x & y) / len(x | y):.2f} (union {len(x | y)})"
    a, b = (f.kept(reads[r]) for r in RUNS)
    both = set(a) & set(b)
    for name, fn in AGREE.items():
        same = sum({fn(z) for z in a[key]} == {fn(z) for z in b[key]} for key in both)
        out[f"Agreement, {name}"] = f"{same / len(both):.0%} ({same} of {len(both)})"
    usd = lambda r, s=None: sum(llm.usd(key.split("|")[1], u) for key, u in reads[r]["tokens"].items() if s in (None, key.split("|")[0]))
    out["$ per read, stages 2-6, list price"] = two(lambda r: f"{usd(r):.2f}")
    out["... of it stage 2"] = two(lambda r: f"{usd(r, 's2'):.2f}")
    return out


def ledger(k) -> list[str]:
    cols = [(a, r) for a in ARMS for r in RUNS]
    n = {(a, r): collections.Counter(reason(i) for i in load(a, r, k)["items"] if i["kind"] == "data") for a, r in cols}
    rows = sorted({x for c in n.values() for x in c}, key=lambda x: -sum(c[x] for c in n.values()))
    out = [f"### Ledger, {k}: every number by final reason", "", "| reason | " + " | ".join(f"{a} {r}" for a, r in cols) + " |", "|---|" + "---|" * len(cols)]
    out += [f"| {x} | " + " | ".join(str(n[c][x]) for c in cols) + " |" for x in rows]
    out += ["| all | " + " | ".join(str(sum(n[c].values())) for c in cols) + " |", ""]
    return out


def main():
    if sys.argv[1:2] == ["list"]:
        for i, (key, z) in enumerate(different(sys.argv[2]).items()):
            print(f"{i} {key} | {z.get('why')}\n    F: {z.get('fields')}")
        return
    cls = {a: json.loads((HERE / f"fields{a}.json").read_text()) for a in ARMS}
    for a in ARMS:
        assert set(cls[a]) == set(different(a)), (a, set(cls[a]) ^ set(different(a)))
        assert all(x and set(x) <= set(FIELDS) for x in cls[a].values()), a
    out = ["# MAT-READ-5e tables (generated by report5e.py)", ""]
    for k in PAPERS:
        cols = {a: column(a, k, cls[a]) for a in ARMS}
        out += [f"## {k}", "", "| r1 / r2 | 4d | 5e |", "|---|---|---|"]
        out += [f"| {name} | {cols['4d'][name]} | {cols['5e'][name]} |" for name in cols["4d"]] + [""]
        out += ledger(k)
    out += ["## Shared calls of the run (definitions and grouping, both papers, list price)", "", "| | 4d | 5e |", "|---|---|---|",
            "| $ | " + " | ".join(f"{json.loads((ARMS[a] / 'pass_tokens.json').read_text())['cost_usd']:.2f}" for a in ARMS) + " |"]
    (HERE / "results5e_tables.md").write_text("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()

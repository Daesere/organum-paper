"""MAT-READ-4b2 report, code only: 4a (2104.10991) and 3l (2103.17110) against the judged 4b reads, and how often the three block
samples of 4b disagreed, per field. Writes results4b2_tables.md and judge4b2_list.md.

"Different" classes are read by hand (classes4a.json, classes3l.json, classes4b.json); a record in none gets step1_3n's keyword
class and the count of those is printed."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "MAT-READ-3"))
import report3q as q  # noqa: E402  (also puts the harness on sys.path)
from organum_harness import llm, staged_4b  # noqa: E402

H, RUNS = q.H, q.RUNS
KEPT = ("record", "condition of record", "end of range of record")
D4B = H.parent / "mat-read-4" / "4b"
PAPERS = {"2104.10991": [("4a", H / "4a", HERE / "classes4a.json"), ("4b", D4B, HERE / "classes4b.json")],
          "2103.17110": [("3l", H / "3l", HERE / "classes3l.json"), ("4b", D4B, HERE / "classes4b.json")]}
# the ranges and bounds 4b wrote, read by hand against their sentence: every one not listed here is right
WRONG_RANGES = {"2103.17110/r2/S475.v17"}
VOTE_FIELDS = (("source", ("source",)), ("obtained", ("obtained",)), ("method", ("method",)), ("conditions", ("conditions",)),
               ("unit", ("unit",)), ("row/column meaning", ("rows", "columns")))


def load(d, r, k):
    return json.loads((d / f"read_{r}" / f"{k}.json").read_text())


def different(k, arm, d, f):
    cls = json.loads(f.read_text()) if f.exists() else {}
    return [{"read": r, "key": f"{k}/{r}/{x['item']}", "rec": x, "class": cls.get(f"{k}/{r}/{x['item']}"),
             "keyword": q.n3.keyword_class(x.get("why") or "")} for r in RUNS for x in load(d, r, k)["records"] if x.get("verdict") == "different"]


def column(k, arm, d, f) -> dict:
    reads = {r: load(d, r, k) for r in RUNS}
    two = lambda fn: f"{fn('r1')} / {fn('r2')}"
    nums = {r: [i for i in reads[r]["items"] if i["kind"] == "data" and i["values"]] for r in RUNS}
    count = lambda *s: two(lambda r: sum(i["status"] in s for i in nums[r]))
    x, y = ({(i["cand"], i["values"][0]["sig"]) for i in nums[r] if i["status"] in KEPT} for r in RUNS)
    q.f.DEFS.clear()
    q.f.load_defs(d / "layer_work")
    bad, both = q.f.compare({r: {k: reads[r]} for r in RUNS}, [k])[3][k]
    diff = different(k, arm, d, f)
    ext = {r: [z for z in reads[r]["records"] if z.get("extent") in ("range", "below", "above")] for r in RUNS}
    ok = lambda r: sum("/".join((k, r, z["item"])) not in WRONG_RANGES for z in ext[r])
    right = two(lambda r: "{} of {}".format(ok(r), len(ext[r])) if ext[r] else "none written")
    calls = sum(llm.usd(s.split("|")[1], u) for r in RUNS for s, u in reads[r]["tokens"].items())
    return {
        "Numbers": two(lambda r: len(nums[r])),
        "Records written": two(lambda r: len(reads[r]["records"])),
        "Kept": count(*KEPT),
        "... in the band-gap table": two(lambda r: sum(i["status"] in KEPT and i["cand"].startswith("T3r") for i in nums[r])) if k == q.K else "- / -",
        "Failed check": count("failed check"),
        "Judged different": two(lambda r: sum(z["read"] == r for z in diff)),
        **{f"... {c}": two(lambda r, c=c: sum(z["read"] == r and (z["class"] or z["keyword"]) == c for z in diff)) for c in q.n3.CLASSES},
        "Ranges and bounds judged right": right,
        "Choice (Jaccard over kept numbers)": f"{len(x & y) / len(x | y):.2f} (union {len(x | y)})",
        "Translation": f"{both - bad} of {both} ({(both - bad) / both:.0%})" if both else "0 of 0",
        "Imputed $, the two reads, stages 2-6": f"{calls:.2f}",
        "Imputed $, shared calls of the run": f"{json.loads((d / 'pass_tokens.json').read_text())['cost_usd']:.2f}",
    }


def votes() -> list[str]:
    """Per block field, the blocks whose three samples did not hold the same value (or set of values, over their sub-blocks)."""
    cols = [(k, r) for k in PAPERS for r in RUNS]
    blocks = {(k, r): json.loads((D4B / f"read_{r}" / f"{k}.before_judge.json").read_text())["log"]["block_votes"] for k, r in cols}

    def differs(v, keys):
        return len({frozenset(tuple(staged_4b.norm(x.get(f)) for f in keys) for x in s) for s in v["samples"]}) > 1

    out = ["## Step 4: blocks whose three samples disagreed, per field", "",
           "| Field | " + " | ".join(f"{k} {r}" for k, r in cols) + " | all |", "|---|" + "---|" * (len(cols) + 1)]
    total = sum(len(b) for b in blocks.values())
    rows = [(n, lambda v, keys=keys: differs(v, keys)) for n, keys in VOTE_FIELDS]
    rows.append(("number of sub-blocks", lambda v: len({len(s) for s in v["samples"]}) > 1))
    rows.append(("any of these", lambda v: len({len(s) for s in v["samples"]}) > 1 or any(differs(v, keys) for _, keys in VOTE_FIELDS)))
    for name, fn in rows:
        per = [sum(fn(v) for v in blocks[c].values()) for c in cols]
        out.append(f"| {name} | " + " | ".join(f"{n} of {len(blocks[c])}" for n, c in zip(per, cols)) + f" | {sum(per)} of {total} ({sum(per) / total:.0%}) |")
    return out


def main():
    if sys.argv[1:] == ["votes"]:
        return print("\n".join(votes()))
    out = ["# MAT-READ-4b2 tables (generated by report4b2.py)", ""]
    lst = ["# MAT-READ-4b2: the records of 4b judged \"different\" (generated by report4b2.py)", ""]
    for k, arms in PAPERS.items():
        cols = {a: column(k, a, d, f) for a, d, f in arms}
        out += [f"## {k}", "", "| r1 / r2 | " + " | ".join(cols) + " |", "|---|" + "---|" * len(cols)]
        out += [f"| {n} | " + " | ".join(c[n] for c in cols.values()) + " |" for n in cols["4b"]] + [""]
        for a, d, f in arms:
            print(k, a, "not read by hand:", sum(x["class"] is None for x in different(k, a, d, f)))
        for i, x in enumerate(different(k, "4b", D4B, HERE / "classes4b.json"), 1):
            rec = x["rec"]
            lst += [f"{i}. **{x['key']}** [{x['class'] or x['keyword'] + ' (keyword)'}] {rec.get('why')}", f"   - unit: {rec['quote'][:400]}",
                    f"   - fields: {rec.get('fields')}", f"   - restatement: {rec.get('says')}"]
    out += votes()
    (HERE / "results4b2_tables.md").write_text("\n".join(out) + "\n")
    (HERE / "judge4b2_list.md").write_text("\n".join(lst) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()

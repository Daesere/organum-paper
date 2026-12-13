"""MAT-READ-4a report, code only: 3p rescored against 4a on 2104.10991. Writes results4a_tables.md and judge4a_list.md.

"Different" classes are read by hand: classes3p.json for 3p (rescoring changed only its unit check, not its verdicts) and
classes4a.json for 4a; a record not yet in the file gets step1_3n's keyword class, and the count of those is printed."""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "MAT-READ-3"))
import report3q as q  # noqa: E402  (also puts the harness on sys.path)
from organum_harness import llm  # noqa: E402

H, K, RUNS = q.H, q.K, q.RUNS
KEPT = ("record", "condition of record", "end of range of record")
ARMS = {"3p rescored": (H / "3q" / "rescored", H / "3p" / "layer_work", HERE.parent / "MAT-READ-3" / "classes3p.json"),
        "4a": (H / "4a", H / "4a" / "layer_work", HERE / "classes4a.json")}
reads = {(a, r): json.loads((d / f"read_{r}" / f"{K}.json").read_text()) for a, (d, _, _) in ARMS.items() for r in RUNS}


def cost(snaps) -> float:
    return sum(llm.usd(k.split("|")[1], u) for s in snaps for k, u in s.items())


def different(a):
    f = ARMS[a][2]
    cls = json.loads(f.read_text()) if f.exists() else {}
    return [{"read": r, "key": f"{K}/{r}/{x['item']}", "rec": x, "class": cls.get(f"{K}/{r}/{x['item']}"),
             "keyword": q.n3.keyword_class(x.get("why") or "")} for r in RUNS for x in reads[a, r]["records"] if x.get("verdict") == "different"]


def wrong(a, r) -> int:
    """Kept records whose unit is not the one read by hand for their table and row (report3q.truth_row)."""
    d = H / "3p" if a == "3p rescored" else ARMS[a][0]
    q.KNOWN.update(q.staged_3c.known_units([{"concepts": json.loads((d / "units.json").read_text())["concepts"]}]))
    kept = {i["id"] for i in reads[a, r]["items"] if i["status"] == "record"}
    pairs = [(z, q.expected_of("3q", z)) for z in reads[a, r]["records"] if z["item"] in kept]
    return sum(bool(e) and not q.same_unit(z["unit_word"], e) for z, e in pairs)


def column(a) -> dict:
    d, layer, _ = ARMS[a]
    R = {r: reads[a, r] for r in RUNS}
    nums = {r: [i for i in R[r]["items"] if i["kind"] == "data" and i["values"]] for r in RUNS}
    two = lambda fn: f"{fn('r1')} / {fn('r2')}"
    count = lambda *s: two(lambda r: sum(i["status"] in s for i in nums[r]))
    x, y = ({(i["cand"], i["values"][0]["sig"]) for i in nums[r] if i["status"] in KEPT} for r in RUNS)
    q.f.DEFS.clear()
    q.f.load_defs(layer)
    bad, both = q.f.compare({r: {K: R[r]} for r in RUNS}, [K])[3][K]
    diff = different(a)
    form = lambda r: {e: sum(z.get("extent") == e for z in R[r]["records"]) for e in ("range", "below", "above")}
    out = {
        "Numbers": two(lambda r: len(nums[r])),
        "Kept": count(*KEPT),
        "... in the band-gap table": two(lambda r: sum(i["status"] in KEPT and i["cand"].startswith("T3r") for i in nums[r])),
        "... outside it": two(lambda r: sum(i["status"] in KEPT and not i["cand"].startswith("T3r") for i in nums[r])),
        "Wrong-unit records among kept": two(lambda r: wrong(a, r)),
        "Failed check": count("failed check"),
        "No unit stated": count("no unit stated"),
        "Word not definable": count("word not definable"),
        "No compile": count("no compile after repair", "no compile after 3 rounds"),
        "Records written": two(lambda r: len(R[r]["records"])),
        "Judged different": two(lambda r: sum(z["read"] == r for z in diff)),
        **{f"... {c}": two(lambda r, c=c: sum(z["read"] == r and (z["class"] or z["keyword"]) == c for z in diff)) for c in q.n3.CLASSES},
        "Ranges / bounds written": two(lambda r: f"{form(r)['range']} and {form(r)['below'] + form(r)['above']}"),
        "Unit taken from the text (kept records)": two(lambda r: sum(z.get("unit_from") == "text" and
                                                                    any(i["id"] == z["item"] and i["status"] == "record" for i in nums[r]) for z in R[r]["records"])),
        "Choice (Jaccard over kept numbers)": f"{len(x & y) / len(x | y):.2f} (union {len(x | y)})",
        "Translation": f"{both - bad} of {both} ({(both - bad) / both:.0%})" if both else "0 of 0",
    }
    src = H / "3p" if a == "3p rescored" else d
    shared = json.loads((src / "pass_tokens.json").read_text())["tokens"]
    rd = [json.loads((src / f"read_{r}" / f"{K}.json").read_text())["tokens"] for r in RUNS]
    if a == "4a":
        calls = [json.loads(x) for x in (d / "calls.jsonl").read_text().splitlines()]
        total, sh = sum(llm.usd(u["model"], u) for u in calls), cost([shared])
        out["Imputed $, the two reads (corrected price)"] = f"{total - sh:.2f}"
    else:
        sh = cost([shared])
        out["Imputed $, the two reads (corrected price)"] = f"{cost(rd):.2f}"
    out["Imputed $, shared calls of the run"] = f"{sh:.2f}" + (" (served 2 papers)" if a == "3p rescored" else "")
    return out


def main():
    cols = {a: column(a) for a in ARMS}
    out = ["# MAT-READ-4a tables, 2104.10991 (generated by report4a.py)", "", "| r1 / r2 | " + " | ".join(ARMS) + " |", "|---|" + "---|" * len(ARMS)]
    out += [f"| {n} | " + " | ".join(cols[a][n] for a in ARMS) + " |" for n in cols["4a"]]
    (HERE / "results4a_tables.md").write_text("\n".join(out) + "\n")
    lst = ["# MAT-READ-4a: the records of 4a judged \"different\" (generated by report4a.py)", ""]
    for i, x in enumerate(different("4a"), 1):
        rec = x["rec"]
        lst += [f"{i}. **{x['key']}** [{x['class'] or x['keyword'] + ' (keyword)'}] {rec.get('why')}", f"   - unit: {rec['quote'][:400]}", f"   - restatement: {rec.get('says')}"]
    (HERE / "judge4a_list.md").write_text("\n".join(lst) + "\n")
    print("\n".join(out))
    print("not read by hand:", {a: sum(x["class"] is None for x in different(a)) for a in ARMS})


if __name__ == "__main__":
    main()

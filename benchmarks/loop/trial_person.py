"""Stands in for the person in a trial: fills in the record check and judges the differences, with a few planted errors."""
import json
import sys

import kinds
import records


def fill_records():
    raw = {(x["nct"], x["arm"]): x for x in map(json.loads, open("../fig2b/arms-v2.jsonl"))}
    say = lambda x: records.NOT_POSTED if x is None else str(x)
    yes = lambda x: records.NOT_POSTED if x is None else "yes" if x else "no"
    done = set()
    for x in records.rows():
        w, arm, comp = raw[x["trial"], x["arm"]], f"{x['trial']}|{x['arm']}", f"{x['trial']}|{x['comparator']}|comp"
        a = {f"{comp}|placebo": yes(x["placebo"]), f"{comp}|change": say(w["comparator_value"]), f"{comp}|events": say(x["compEvents"]), f"{comp}|patients": say(x["compPatients"]),
             f"{arm}|arm|drug": x["drug"], f"{arm}|arm|change": say(w["value"]), f"{arm}|arm|events": say(x["events"]), f"{arm}|arm|patients": say(x["patients"]), f"{arm}|pair|better": yes(x["better"])}
        if x["id"] in ("A067", "A127"):
            a[f"{arm}|arm|events"] = "50"                       # planted: our record is wrong here
        if x["id"] == "A026":
            a[f"{arm}|pair|better"] = records.CANT
        for k, v in a.items():
            if k not in done:
                records.add("answers", {"key": k, "value": v})
                done.add(k)
    for r, f, _ in records.differences(records.rows(), records.log("answers")):
        records.add("judged", {"key": f"{r['id']}|{f}", "value": "mine"})
    records.score()


def judge_kinds():
    todo = kinds.disputes()
    with open(kinds.DIR / "judged.jsonl", "a", encoding="utf-8") as f:
        for i, (t, r, field, e) in enumerate(todo):
            f.write(json.dumps({"key": f"{t}|{r['id']}|{field}", "value": records.CANT if i == 1 else str(e if i % 5 == 0 else r[field])}) + "\n")
    print(len(todo), "differences judged")


{"records": fill_records, "kinds": judge_kinds}[sys.argv[1]]()

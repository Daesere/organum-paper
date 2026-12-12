"""MAT-READ-3f (code only): why 3e r1 and r2 disagree on the numbers both kept, and samples of 2103.17110's labels.
  python3 report3f.py      prints the cause table, writes results3f.md (tables, per-number list) and samples3f.md
A disagreement is report3e.py's: a number (candidate, digits) kept by a record in both reads whose sets of (property type, unit word,
value) differ. Where a read has several records for the number, the closest pair is compared."""
import collections
import itertools
import json
import os
import random
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import libindex, paperparse  # noqa: E402

E = Path(os.environ["ORG3E_D"]) if os.environ.get("ORG3E_D") else Path.home() / "organum-data" / "mat-read-3" / "3e"
FROZEN = Path.home() / "organum-data" / "mat-read-1d" / "frozen"
PAPERS = ["2104.10991", "2103.17110"]
FIELDS = ["subject", "property", "method", "conditions", "value", "unit"]
LETTER = {"subject": "S", "property": "P", "method": "M", "conditions": "C"}

# ------------------------------------------------------------------------------------------------ definitions
DEFS = {}


def load_defs(*layers):
    """qualified name -> Lean text, from the frozen library and the given layer folders."""
    for d in (FROZEN, *layers):
        for f in sorted((d / "Reading").glob("*.lean")):
            text = f.read_text()
            lines = text.splitlines()
            for x in libindex.merge.spans(text):
                DEFS.setdefault(x["name"], "\n".join(lines[x["start"]:x["end"]]))


def def_text(q):
    """The declaration without comments and with its own name blanked, or None when it is not in the layer."""
    t = DEFS.get(q)
    if t is None:
        return None
    t = re.sub(r"/-.*?-/", " ", t, flags=re.S)
    t = re.sub(r"--[^\n]*", " ", t)
    t = re.sub(r"(?<![\w.])(?:[\w']+\.)*%s(?![\w'])" % re.escape(q.split(".")[-1]), "§", t)
    return " ".join(t.split())


def word_class(a, b):
    if a == b:
        return "same name"
    if a == "PUnit" or b == "PUnit":
        return "different definitions"
    x, y = def_text(a), def_text(b)
    if x is None or y is None:
        return "different names, a definition not found"
    return "different names, same definition text" if x == y else "different definitions"


# ------------------------------------------------------------------------------------------------ records
def norm(expr):
    """Spelling only: constructor qualifiers dropped (`A.B.free` = `.free`), PUnit's forms unified, spaces collapsed."""
    e = " ".join((expr or "").split())
    e = re.sub(r"(?<![\w\"])(?:[A-Za-z_][\w']*\.)+(?=[A-Za-z_])", ".", e)
    return "⟨⟩" if e in (".unit", "PUnit.unit", "()") else e


def unit_of(r):
    m = re.match(r"\((\S+) \((-?\d+)\)\)", r["unit_expr"])
    return (m.group(1), int(m.group(2))) if m else (r.get("unit_word"), 0)


def field(r, f):
    if f in LETTER:
        return (r["types"][LETTER[f]], norm(r["exprs"].get(f)))
    if f == "value":
        return r["v"]
    return r["unit_expr"]


def differing(a, b):
    return [f for f in FIELDS if field(a, f) != field(b, f)]


def kept(d):
    """(candidate, digits) -> records, over the numbers kept by a record (as report3e)."""
    recs = {r["item"]: r for r in d["records"]}
    m = collections.defaultdict(list)
    for i in d["items"]:
        if i["kind"] == "data" and i["values"] and i["status"] == "record" and i["id"] in recs:
            m[(i["cand"], i["values"][0]["sig"])].append(recs[i["id"]])
    return m


def measure(rs):
    return {(r["types"]["P"], r.get("unit_word"), r["v"]) for r in rs}


def same_quantity(a, b):
    (_, x), (_, y) = unit_of(a), unit_of(b)
    return a["v"] * 10.0 ** x == b["v"] * 10.0 ** y


def compare(res, papers):
    """The disagreement tables of the reads res[run][paper]: (cause table, field-seen table, per-number lines, totals)."""
    rows, detail, totals = collections.Counter(), [], {}
    seen = collections.Counter()
    for k in papers:
        a, b = kept(res["r1"][k]), kept(res["r2"][k])
        both = sorted(set(a) & set(b))
        bad = [key for key in both if measure(a[key]) != measure(b[key])]
        totals[k] = (len(bad), len(both))
        for key in bad:
            x, y = min(itertools.product(a[key], b[key]), key=lambda p: len(differing(*p)))
            diff = differing(x, y)
            f = diff[0] if diff else "none (only the other records of the number differ)"
            if f in LETTER:
                cls = word_class(x["types"][LETTER[f]], y["types"][LETTER[f]])
            elif f == "unit":
                cls = word_class(unit_of(x)[0], unit_of(y)[0])
            elif f == "value":
                cls = "same quantity, other scale" if same_quantity(x, y) else "different quantity"
            else:
                cls = ""
            rows[(f, cls, k)] += 1
            # what report3e's measure saw, over the pair
            if x["types"]["P"] != y["types"]["P"]:
                seen[(k, "property type: " + word_class(x["types"]["P"], y["types"]["P"]))] += 1
            if x.get("unit_word") != y.get("unit_word"):
                seen[(k, "unit word differs")] += 1
            if x["v"] != y["v"]:
                seen[(k, "stored value differs" if not same_quantity(x, y) else "stored value differs by scale only")] += 1
            if not same_quantity(x, y):
                seen[(k, "written number x 10^exponent differs")] += 1
            show = lambda r: str(field(r, f)) if f in FIELDS else ""
            detail.append(f"| {k} | {key[0]} | {x['number']} | {f} | {cls} | {show(x)} | {show(y)} |".replace("\n", " "))

    tab = ["| first field that differs | the two words | " + " | ".join(papers) + " | both |", "|---|---|" + "---|" * (len(papers) + 1)]
    for f, cls in sorted({(f, c) for f, c, _ in rows}, key=lambda t: (FIELDS.index(t[0]) if t[0] in FIELDS else 9, t[1])):
        n = [rows[(f, cls, k)] for k in papers]
        tab.append(f"| {f} | {cls} | " + " | ".join(map(str, n)) + f" | {sum(n)} |")
    tab.append("| **total disagreements / numbers in both** | | " + " | ".join(f"{totals[k][0]} / {totals[k][1]}" for k in papers) +
               f" | {sum(t[0] for t in totals.values())} / {sum(t[1] for t in totals.values())} |")
    tab2 = ["| in the compared pair (a number can count in several rows) | " + " | ".join(papers) + " | both |", "|---|" + "---|" * (len(papers) + 1)]
    for name in sorted({n for _, n in seen}):
        n = [seen[(k, name)] for k in papers]
        tab2.append(f"| {name} | " + " | ".join(map(str, n)) + f" | {sum(n)} |")
    return tab, tab2, detail, totals


def main():
    load_defs(E / "layer_work")
    res = {r: {k: json.loads((E / f"read_{r}" / f"{k}.json").read_text()) for k in PAPERS} for r in ("r1", "r2")}
    tab, tab2, detail, totals = compare(res, PAPERS)
    out = ["# MAT-READ-3f: r1 against r2 translation disagreements (generated by report3f.py)", "",
           "Fields are compared in the order subject, property, method, conditions, value, unit; a word field differs when the type name or its filled expression does.",
           "\"Same definition text\" compares the Lean declarations with comments removed, so two fieldless structures with different docstrings count as the same.", ""] + tab + [""] + tab2 + [
        "", "## Every disagreement", "", "| paper | candidate | number | first field | class | r1 | r2 |", "|---|---|---|---|---|---|---|"] + detail
    (HERE / "results3f.md").write_text("\n".join(out) + "\n")
    print("\n".join(tab + [""] + tab2))

    # ------------------------------------------------------------------------------------------------ samples (2103.17110 r1, seed 0)
    K = "2103.17110"
    d = res["r1"][K]
    paper = (Path.home() / "organum-data" / "mat-read-1" / "papers" / f"{K}.txt").read_text()
    parsed, _ = paperparse.recover(paper, paperparse.parse(paper))
    table_of = {u["id"]: u.get("table") for u in parsed["units"]}
    caption = {t["id"]: t.get("caption") or "" for t in parsed["tables"]}


    def context(unit):
        c = caption.get(table_of.get(unit), "")
        return (f"\n\n  Table caption: {c[:300]}" if c else "") + f"\n\n  > {d['units'][unit]}"


    items = [i for i in d["items"] if i["values"]]
    not_value = [i for i in items if (i.get("s2") or {}).get("role") == "not a value"]
    out_scope = [i for i in items if i["kind"] == "none" and i.get("label") == "out of scope"]
    different = [r for r in d["records"] if r.get("verdict") == "different"]
    out = [f"# MAT-READ-3f samples: 2103.17110, read r1, seed 0", "",
           "No judgement on whether a label is right. Sentences and table rows are as the parser extracted them.", "",
           f"## 20 \"not a value\" numbers (stage 2's role; 20 of {len(not_value)})", ""]
    for n, i in enumerate(random.Random(0).sample(not_value, 20), 1):
        out += [f"### {n}. {i['id']}: \"{i['values'][0]['text']}\"", "", f"  Reason given: {i['s2'].get('why', '')}{context(i['unit'])}", ""]
    out += [f"## 20 \"out of scope\" numbers (stage 1's label; 20 of {len(out_scope)})", "",
            "These were labelled before stage 2 and are not among the data numbers. No reason is recorded, only the three votes (reused from 3c).", ""]
    for n, i in enumerate(random.Random(0).sample(out_scope, 20), 1):
        votes = next((c.get("votes") for c in d["cands"] if c["id"] == i["cand"]), None)
        out += [f"### {n}. {i['id']}: \"{i['values'][0]['text']}\"", "", f"  Votes: {votes}{context(i['unit'])}", ""]
    out += [f"## 10 records the judge called \"different\" (10 of {len(different)})", ""]
    for n, r in enumerate(random.Random(0).sample(different, 10), 1):
        out += [f"### {n}. {r['item']}: \"{r['number']}\"{context(r['unit'])}", "",
                f"  Restatement of the record: {r['says']}", "", f"  Judge's reason: {r['why']}", ""]
    (HERE / "samples3f.md").write_text("\n".join(out) + "\n")
    print(len(not_value), len(out_scope), len(different))


if __name__ == "__main__":
    main()

"""MAT-READ-3q: 3l, 3p, 3p with the new unit check, and 3q on 2104.10991. Writes results3q_tables.md, judge3q_list.md and
units3q_list.md (every kept record counted as wrong-unit, and every kept sentence record with its unit, for reading).

A kept record has the wrong unit when its unit word differs (dimension or factor) from the unit read by hand for its table and
row (TRUTH below); sentence records take the unit their sentence writes (SENTENCE). The classes of judged-"different" records
are 3l's (classes3n.json), 3p's (classes3p.json) and 3q's (classes3q.json: step1_3n's keywords, corrected by hand)."""
import collections
import json
import re
from decimal import Decimal
from pathlib import Path

import report3f as f  # also puts the harness on sys.path
import step1_3n as n3
from organum_harness import staged_3c
from rescore3q import cells_of, latex_of

HERE = Path(__file__).resolve().parent
H = Path.home() / "organum-data" / "mat-read-3"
K, RUNS = "2104.10991", ("r1", "r2")
ARMS = {"3l": (H / "3l", H / "3l" / "layer_work", "3l"), "3p": (H / "3p", H / "3p" / "layer_work", "3p"),
        "3p rescored": (H / "3q" / "rescored", H / "3p" / "layer_work", "3p"), "3q": (H / "3q", H / "3q" / "layer_work", "3q")}
KEPT = ("record", "condition of record")
reads = {(a, r): json.loads((ARMS[a][0] / f"read_{r}" / f"{K}.json").read_text()) for a in ARMS for r in RUNS}


def unit_files():
    return [H / p for p in ("3c/units.json", "3c/units_new.json", "3l/units.json", "3p/units.json", "3q/units.json") if (H / p).exists()]


KNOWN = staged_3c.known_units([{"concepts": [c for p in unit_files() for c in json.loads(p.read_text())["concepts"]]}])
CELLS = cells_of(latex_of(K))


def truth_row(table: str, row: str, number: str) -> tuple:
    """The unit of a number of table `table` (LaTeX numbering) in row `row`, read by hand from the paper."""
    if table == "T1":
        return ("%",) if row.startswith("MARE") else ("mHa",)
    if table == "T2":
        if "SBG31" in row or "(%)" in row:
            return ("%",)
        if row.startswith("Surface"):
            return ("J/m²",)          # the row label says eV; the caption says J/m² (the paper swaps these two row labels)
        if row.startswith("Adsorption"):
            return ("eV",)            # the row label says J/m²; the caption says eV
        return (re.findall(r"\(([^()]+)\)$", row)[0],)
    return {"T3": ("eV",), "T4": ("GPa",), "T5": ("kcal/mol",)}[table]


# 3l read the PDF: its table ids and the flattened Table II sentence (S97)
PDF_TABLE = {"T1": "eV", "T2": "GPa", "T3": "kcal/mol", "T6": "eV"}


def table2_units(number: str) -> tuple:
    return tuple({u for c, _cap in CELLS.values() if c["id"].startswith("T2r") and number in c["text"].split()
                  for u in truth_row("T2", c["row"], number)})


def sentence_units(quote: str, number: str) -> tuple | None:
    """The unit the sentence writes for the number, None when this code cannot tell (listed for reading)."""
    q = quote.replace("m˚A", "mÅ")
    if re.search(r"(?<![\d.])" + re.escape(number) + r"\s*%", q):
        return ("%",)
    su = staged_3c.source_unit(q, "", number)
    return (su,) if su and staged_3c.to_pint(su) else None


def same_unit(word: str, expected: tuple) -> bool:
    u = KNOWN[word]
    dim, val = {k: v for k, v in u["dim"].items() if v}, Decimal(u["mant"]) * Decimal(10) ** u["exp"]
    for e in expected:
        if e == "%":
            d, x = {}, Decimal("0.01")
        elif e == "1":
            d, x = {}, Decimal(1)
        else:
            d, x = staged_3c.pint_si(staged_3c.to_pint(e))
            if e == "eV/atom" and dim.get("amount") == -1:               # the library counts per atom as per mole
                d, x = dict(d, amount=-1), x * Decimal("6.02214076e23")
        if dim == d and abs(val - x) <= Decimal("1e-4") * x:
            return True
    return False


def expected_of(a: str, r: dict) -> tuple | None:
    if a != "3l" and r["cand"] in CELLS:
        c = CELLS[r["cand"]][0]
        return truth_row(c["id"].split("r")[0], c["row"], r["number"])
    if a == "3l" and r["unit"].startswith("T4r"):          # the PDF's table of correlation-energy errors (LaTeX T1)
        return truth_row("T1", r["quote"], r["number"])
    if a == "3l" and r["unit"][0] == "T":
        return (PDF_TABLE[r["unit"].split("r")[0]],)
    if a == "3l" and r["unit"] == "S97":
        return table2_units(r["number"])
    if a == "3l" and r["unit"] == "S59":
        return ("%",)
    return sentence_units(r["quote"], r["number"])


def kept_records(a, run_):
    res = reads[a, run_]
    kept = {i["id"] for i in res["items"] if i["status"] == "record"}
    return [x for x in res["records"] if x["item"] in kept]


def dimless(word: str) -> bool:
    return same_unit(word, ("1",))


fixed = {"3l": "classes3n.json", "3p": "classes3p.json", "3q": "classes3q.json"}
fixed = {a: json.loads((HERE / p).read_text()) if (HERE / p).exists() else {} for a, p in fixed.items()}


def different(a):
    cls = fixed[ARMS[a][2]]
    out = []
    for r in RUNS:
        for x in reads[a, r]["records"]:
            if x.get("verdict") == "different":
                key = f"{K}/{r}/{x['item']}"
                out.append({"key": key, "read": r, "rec": x, "class": cls.get(key, n3.keyword_class(x.get("why") or ""))})
    return out


def main():
    cols, listing = {}, ["# MAT-READ-3q: kept records counted as wrong-unit, and kept sentence records the code could not check", ""]
    for a in ARMS:
        f.DEFS.clear()
        f.load_defs(ARMS[a][1])
        res = {r: {K: reads[a, r]} for r in RUNS}
        nums = {r: [i for i in reads[a, r]["items"] if i["kind"] == "data" and i["values"]] for r in RUNS}
        x, y = ({(i["cand"], i["values"][0]["sig"]) for i in nums[r] if i["status"] in KEPT} for r in RUNS)
        bad, both = f.compare(res, [K])[3][K]
        two = lambda fn: f"{fn('r1')} / {fn('r2')}"
        count = lambda s: two(lambda r: sum(i["status"] in s for i in nums[r]))
        diff = different(a)
        wrong, unread = {r: [] for r in RUNS}, {r: [] for r in RUNS}
        for r in RUNS:
            for rec in kept_records(a, r):
                e = expected_of(a, rec)
                if not e:
                    unread[r].append(rec)
                elif not same_unit(rec["unit_word"], e):
                    wrong[r].append((rec, e))
            listing += [f"- {a} {r} WRONG {rec['item']} \"{rec['number']}\" {rec['unit_word']} (read: {e}) {rec['quote'][:100]}" for rec, e in wrong[r]]
            listing += [f"- {a} {r} unread {rec['item']} \"{rec['number']}\" {rec['unit_word']} :: {rec['quote'][:300]}" for rec in unread[r]]
        swap = lambda r: sum(a != "3l" and rec["cand"] in CELLS and CELLS[rec["cand"]][0]["row"].startswith(("Surface energies: MAE", "Adsorption energies: MAE"))
                             for rec, _e in wrong[r])
        cost = sum(reads[a, r].get("cost_usd") or 0 for r in RUNS)
        sp = json.loads((ARMS[a][0] / "spend.json").read_text()) if (ARMS[a][0] / "spend.json").exists() else None
        def false_alarm(r):
            """Records stopped by the unit check alone though their unit is the one read by hand."""
            out = 0
            for z in reads[a, r]["records"]:
                e = expected_of(a, z)
                out += bool(z.get("unit_ok") is False and z.get("verdict") != "different" and not z.get("vacuous") and e and same_unit(z["unit_word"], e))
            return out

        def band_gap(cand):                       # the band-gap table: LaTeX T3; in the PDF parse its table I and the flattened monolayers
            return bool(re.match(r"(T1r|T6r1)" if a == "3l" else r"T3r", cand))

        share = lambda r: f"{sum(z['read'] == r for z in diff) / max(1, len(reads[a, r]['records'])):.0%}"
        cols[a] = {
            "Numbers, r1 / r2": two(lambda r: len(nums[r])),
            "Kept, r1 / r2": count(KEPT),
            "Kept outside the band-gap table, r1 / r2": two(lambda r: sum(i["status"] in KEPT and not band_gap(i["cand"]) for i in nums[r])),
            "Kept in the band-gap table, r1 / r2": two(lambda r: sum(i["status"] in KEPT and band_gap(i["cand"]) for i in nums[r])),
            "Failed check, r1 / r2": count(("failed check",)),
            "... records with the right unit stopped by the unit check alone": two(false_alarm),
            "No unit stated, r1 / r2": count(("no unit stated",)),
            "Word not definable, r1 / r2": count(("word not definable",)),
            "Out of scope, r1 / r2": count(("out of scope",)),
            "Records written, r1 / r2": two(lambda r: len(reads[a, r]["records"])),
            "Judged different, r1 / r2": two(lambda r: sum(z["read"] == r for z in diff)),
            "... as a share of records written": two(share),
            **{f"... {c}": two(lambda r, c=c: sum(z["class"] == c and z["read"] == r for z in diff)) for c in n3.CLASSES},
            "Wrong-unit records among kept, r1 / r2": two(lambda r: len(wrong[r])),
            "... of them in the paper's two swapped rows": two(swap),
            "Kept records whose unit was not checked, r1 / r2": two(lambda r: len(unread[r])),
            "Dimensionless records written, r1 / r2": two(lambda r: sum(dimless(z["unit_word"]) for z in reads[a, r]["records"])),
            "... of them kept": two(lambda r: sum(dimless(z["unit_word"]) for z in kept_records(a, r))),
            "Choice (Jaccard over kept numbers)": f"{len(x & y) / len(x | y):.2f} (union {len(x | y)})",
            "Translation": f"{both - bad} of {both} ({(both - bad) / both:.0%})" if both else "0 of 0",
            "Imputed $, the reads (without shared calls and stage 1)": "0 (no calls)" if a == "3p rescored" else f"{cost:.2f}",
            "Imputed $, shared calls of the run": "0" if a == "3p rescored" else f"{sp['pass']:.2f}" + (" (2 papers)" if a in ("3l", "3p") else ""),
        }
    out = ["# MAT-READ-3q tables, 2104.10991 (generated by report3q.py)", "", "| r1 / r2 | " + " | ".join(ARMS) + " |", "|---|" + "---|" * len(ARMS)]
    out += [f"| {n} | " + " | ".join(cols[a][n] for a in ARMS) + " |" for n in cols["3l"]]
    (HERE / "results3q_tables.md").write_text("\n".join(out) + "\n")
    (HERE / "units3q_list.md").write_text("\n".join(listing) + "\n")
    lst = ["# MAT-READ-3q: the records of 3q judged \"different\" (generated by report3q.py)", ""]
    for i, x in enumerate(different("3q"), 1):
        rec = x["rec"]
        lst += [f"{i}. **{x['key']}** [{x['class']}] {rec.get('why')}", f"   - unit: {rec['quote'][:400]}", f"   - restatement: {rec.get('says')}"]
    (HERE / "judge3q_list.md").write_text("\n".join(lst) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()

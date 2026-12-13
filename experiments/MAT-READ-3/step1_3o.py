"""MAT-READ-3o (code only): where 3l's judged-"different" records come from, and whether a table cell's record matches its headers.

Source of a record: a cell of a table the parser built; a table of the paper that reached the pipeline as one long sentence
(the sentence ids in FLAT, found by reading); or prose. For a parsed cell: the row label is the row's first cell; the column
header is what the parsed table's first row gives at that position (only when it has as many cells as the row), and, beside it,
the true column header from the paper's table (TRUE, typed in by reading the source)."""
import collections
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import paperparse  # noqa: E402
import step1_3n as s  # noqa: E402

PAPERS = s.PAPERS
TEXTS = Path.home() / "organum-data" / "mat-read-1" / "papers"
# (paper, sentence id) -> the table of the paper it holds, flattened (by reading)
FLAT = {("2104.10991", "S59"): "Table I", ("2104.10991", "S97"): "Table III", ("2103.17110", "S475"): "Table 2", ("2103.17110", "S482"): "Table 2"}
# (paper, parsed table id) -> (table of the paper, its true column headers, label column first)
TRUE = {("2104.10991", "T1"): ("Table IV", ["Solids", "Exp.", "SCAN", "MGGAC", "rMGGAC"]),
        ("2104.10991", "T2"): ("Table V", ["Solids", "Expt.", "SCAN", "MGGAC", "rMGGAC"]),
        ("2104.10991", "T3"): ("Table VI", ["set", "SCAN", "MGGAC", "rMGGAC"]),
        ("2104.10991", "T4"): ("Table I", ["Error", "SCAN", "MGGAC", "rMGGAC"]),
        ("2104.10991", "T6"): ("Table IV, monolayers", None),
        ("2103.17110", "T2"): ("Table 1", None)}
# the parsed monolayer row of Table IV holds several materials; the row and column of each judged cell, read from the source
T6 = {2: ("h-BN", "Exp."), 7: ("MoS2", "Exp."), 12: ("MoSe2", "Exp."), 17: ("MoTe2", "Exp."), 22: ("WS2", "Exp."), 31: ("WTe2", "Exp."),
      36: ("BP", "Exp.")}
# misses of the code, fixed by reading: (paper, table, cell) -> the row label the cell has in the paper
READ_ROW = {("2103.17110", "T2", 7): "WS2"}


def parsed_paper(k):
    text = (TEXTS / f"{k}.txt").read_text()
    p, _ = paperparse.recover(text, paperparse.parse(text))
    return p


def footnote(label: str) -> str:
    """A row or column label without its footnote letter ("DI6l", "AE6a", "SCANa", "Monolayersb")."""
    return re.sub(r"(?:(?<=\d)|(?<=[A-Z]{2})|(?<=\.))[a-z]$", "", label.strip().rstrip(","))


def tokens(expr: str) -> set[str]:
    out = {t.lower() for t in re.findall(r"[A-Za-z0-9][A-Za-z0-9/+\-]*", expr)}
    out |= {t[:-len("functional")] for t in out if t.endswith("functional") and t != "functional"}
    return out


def names(label: str, expr: str) -> bool:
    """Whether `expr` names `label`: every word of the label is a name in the expression (exact, case apart)."""
    if not label:
        return False
    low, t = footnote(label).lower().rstrip("."), tokens(expr)
    if low in ("exp", "expt"):
        return any(x.startswith("experiment") for x in t)
    return low in t


def rows():
    paper = {k: parsed_paper(k) for k in PAPERS}
    out = []
    for x in s.load():
        k, r = x["paper"], x["rec"]
        units = {u["id"]: u for u in paper[k]["units"]}
        u = units[r["unit"]]
        x["cls"] = json_classes[x["key"]]
        if u["kind"] != "row":
            x["source"] = "flattened table" if (k, u["id"]) in FLAT else "prose"
            x["table"] = FLAT.get((k, u["id"]), "")
            out.append(x)
            continue
        t = next(t for t in paper[k]["tables"] if t["id"] == u["table"])
        ci = int(re.search(r"c(\d+)\.v", r["item"]).group(1))
        head = units[t["rows"][0]]["cells"]
        label, truth = TRUE[k, t["id"]]
        x["source"], x["table"], x["tid"] = "parsed cell", label, t["id"]
        x["row"] = u["cells"][0]["text"] if not u["cells"][0]["numeric"] else ""
        x["parsed_col"] = head[ci - 1]["text"] if len(head) == len(u["cells"]) and not t.get("noheader") else None
        x["true_col"] = truth[ci - 1] if truth and ci <= len(truth) and len(u["cells"]) == len(truth) else None
        if t["id"] == "T6":
            x["row"], x["true_col"] = T6[ci]
        x["row"] = READ_ROW.get((k, t["id"], ci), x["row"])
        e = r["exprs"]
        types = r["types"]
        subj = e["subject"]
        meth = e["method"] + " " + (types["M"].split(".")[-1] if "Functional" in types["M"] else "")
        other = e["conditions"] + " " + e["property"]
        col = x["true_col"]
        x["subject_row"], x["method_col"] = names(x["row"], subj), names(col, meth)
        x["col_elsewhere"] = not x["method_col"] and names(col, other)
        x["transposed"] = names(col, subj) and names(x["row"], meth)
        out.append(x)
    return out


import json  # noqa: E402

json_classes = json.loads((HERE / "classes3n.json").read_text())


def table():
    R = rows()
    cell = lambda k, f: sum(1 for x in R if x["paper"] == k and f(x))
    out = ["# MAT-READ-3o step 1: where the judged-\"different\" records come from (generated by step1_3o.py)", "",
           "| | " + " | ".join(PAPERS) + " |", "|---|---|---|"]

    def line(name, f):
        out.append(f"| {name} | " + " | ".join(str(cell(k, f)) for k in PAPERS) + " |")
    line("Judged different", lambda x: True)
    line("From a table of the paper", lambda x: x["source"] != "prose")
    line("... a cell of a parsed table", lambda x: x["source"] == "parsed cell")
    line("... a table that arrived as one sentence", lambda x: x["source"] == "flattened table")
    line("From prose", lambda x: x["source"] == "prose")
    p = lambda f: (lambda x: x["source"] == "parsed cell" and f(x))
    line("Parsed cells: parsed table gives a column header at the cell's position", p(lambda x: x["parsed_col"] is not None))
    line("... and that header is the true one", p(lambda x: x["parsed_col"] is not None and footnote(x["parsed_col"]) == footnote(x["true_col"] or "")))
    line("Parsed cells: subject names the row header and method names the column header", p(lambda x: x["subject_row"] and x["method_col"]))
    line("... subject names the row header; the column header is in conditions or property, not method", p(lambda x: x["subject_row"] and x["col_elsewhere"]))
    line("... subject names the row header; the column header is nowhere", p(lambda x: x["subject_row"] and not x["method_col"] and not x["col_elsewhere"]))
    line("... subject does not name the row header", p(lambda x: not x["subject_row"]))
    line("... of which the row header is an error statistic (MARE) and the record names no subject", p(lambda x: x["row"].startswith("MARE") and not x["subject_row"]))
    line("Parsed cells in an experiment column whose method is only a reference number", p(lambda x: footnote(x["true_col"] or "") in ("Exp.", "Expt.") and x["rec"]["exprs"]["method"].startswith("{ reference")))
    line("... transposed (subject names the column, method the row)", p(lambda x: x["transposed"]))
    out += ["", "## Verdict class by source", "", "| paper, source | " + " | ".join(s.CLASSES) + " |", "|---|" + "---|" * len(s.CLASSES)]
    for k in PAPERS:
        for src in ("parsed cell", "flattened table", "prose"):
            out.append(f"| {k}, {src} | " + " | ".join(str(cell(k, lambda x: x["source"] == src and x["cls"] == c)) for c in s.CLASSES) + " |")
    out += ["", "## The parsed cells", "", "| record | paper's table | row label | parsed header | true column | subject | method | conditions | class |",
            "|---|---|---|---|---|---|---|---|---|"]
    bar = lambda v: str(v).replace("|", "/")
    for x in R:
        if x["source"] == "parsed cell":
            e = x["rec"]["exprs"]
            out.append(f"| {x['key']} | {x['table']} | {bar(x['row'])} | {bar(x['parsed_col'] or '-')} | {x['true_col'] or '-'} | {bar(e['subject'][:60])} | "
                       f"{bar(e['method'][:40])} | {bar(e['conditions'][:50])} | {x['cls']} |")
    return out


if __name__ == "__main__":
    print("\n".join(table()))

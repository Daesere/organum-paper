"""latexparse (MAT-READ-3p) on small LaTeX snippets. No model call, no Lean."""
from organum_harness import candidates, latexparse as L, staged_3c

DOC = r"""\documentclass{revtex4-1}
\newcommand{\Tab}[1]{Table \ref{#1}}
\newcommand{\mos}{MoS$_2$}
\begin{document}
\title{Gaps of \mos}
\begin{abstract}
We study \mos. % a comment with 99 in it
\end{abstract}
\section{Computational details}
We used a cutoff of 520 eV~\cite{kresse1996,blochl1994}.

\section{Results}
The gap is $1.80 \pm 0.02$ eV and the offset $-0.35$ eV, see \Tab{tab:g} and Ref. \cite{zhang2014}.

\begin{table}
\caption{\label{tab:g} Band gaps (eV) of \mos.}
\begin{tabular}{llcc}
\hline
 & \multirow{2}{*}{Material} & \multicolumn{2}{c}{Gap (eV)} \\
 & & PBE & HSE \\
\hline
\multicolumn{4}{c}{Monolayers$^a$} \\[0.2 cm]
A & \mos & 1.67 & 2.16~\cite{zhang2014}, 2.20 \\
B & WS$_2$ & 1.81 & $-$2.03 & \\
\end{tabular}
\begin{tablenotes}\item[]a) at 0 K.\end{tablenotes}
\end{table}
\end{document}
"""


def parsed():
    return L.parse(DOC)


def test_text_and_markers():
    p = parsed()
    texts = [u["text"] for u in p["units"] if u["kind"] == "sentence"]
    assert "Title: Gaps of MoS2" in texts and "We study MoS2." in texts
    assert not any("99" in t for t in texts)
    res = next(t for t in texts if t.startswith("The gap is"))
    assert res == "The gap is 1.80 ± 0.02 eV and the offset -0.35 eV, see Table [ref] and Ref. [cite R3]."
    assert [v["num"] for v in candidates.numbers_in(res)] == ["1.80", "0.02", "-0.35"]          # no citation is a number
    assert p["methods"] == "We used a cutoff of 520 eV [cite R1,R2]."
    assert "a) at 0 K." in texts


def test_reference_numbers_follow_the_bbl():
    p = L.parse(DOC, bbl=r"\bibitem [{a}]{zhang2014} x \bibitem{kresse1996} y \bibitem{blochl1994} z")
    assert any("Ref. [cite R1]" in u["text"] for u in p["units"])


def test_table_spans_header_group_and_cell_names():
    p = parsed()
    t = p["tables"][0]
    units = {u["id"]: u for u in p["units"]}
    assert t["label"] == "I" and t["caption"] == "Band gaps (eV) of MoS2." and not t["noheader"]
    head = [c["text"] for c in units[t["rows"][0]]["cells"]]
    assert head == ["", "Material", "Gap (eV) PBE", "Gap (eV) HSE"]                # multirow and multicolumn spread
    row = units[t["rows"][1]]
    assert row["cells"][1]["text"] == "MoS2" and row["cells"][2]["row"] == "Monolayers [note a]: A"
    assert row["cells"][3]["column"] == "Gap (eV) HSE"
    assert [v["num"] for v in row["cells"][3]["values"]] == ["2.16", "2.20"]       # two values in one cell, no citation
    assert [v["num"] for v in units[t["rows"][2]]["cells"][3]["values"]] in (["-2.03"], ["−2.03"])
    cands = [c for c in candidates.candidates_broad(p) if c["kind"] == "cell"]
    assert [v["num"] for v in cands[1]["values"]] == ["2.16", "2.20"]
    assert not any(c["id"].startswith(t["rows"][0]) for c in cands)


def test_headerless_table_and_one_column_list():
    p = L.parse(r"\begin{document}\begin{tabular}{lc} Si & 1.1 \\ Ge & 0.7 \\ \end{tabular}"
                r"\begin{table}\caption{Solids.}\begin{tabular}{c} Li, Na \\ Ca \\ \end{tabular}\end{table}\end{document}")
    assert len(p["tables"]) == 1 and p["tables"][0]["noheader"]
    assert any(u["kind"] == "sentence" and u["text"] == "Li, Na" for u in p["units"])


def test_signs_exponents_and_notes():
    assert L.detex(r"$\sim - 4$ and 10$^{12}$ cm$^{-2}$, 30$^\circ$") == "~ -4 and 10¹² cm⁻², 30°"
    assert L.detex(r"S22$^o$", notes=True) == "S22 [note o]"


def test_reader_names_cells_and_leaves_the_pdf_path_alone(tmp_path):
    from test_staged_3d import KNOWN, TEXT, FakeLLM, FakeWork
    from organum_harness import staged_3d
    latex = parsed()
    new = staged_3d.Reader3d("2001.00001", TEXT, FakeLLM(), FakeWork(tmp_path / "a"), tag="t", run="r1", known=dict(KNOWN), labels={}, latex=latex)
    cell = next(c for c in new.cands if c["kind"] == "cell" and len(c["values"]) == 2)
    item = {"id": cell["id"] + ".v1", "kind": "data", "unit": cell["unit"], "cells": [cell["id"]], "values": cell["values"][:1], "what": "w",
            "quote": new.units[cell["unit"]]["text"]}
    named = 'row: Monolayers [note a]: A | column: Gap (eV) HSE | cell: "2.16 [cite R3], 2.20"'
    assert named in new.number_line(item) and named in new._words_line(item)
    assert "caption: Band gaps (eV) of MoS2.; " + named in new.item_block([item])
    assert new.methods == latex["methods"] and new.unglued == []
    old = staged_3d.Reader3d("2001.00001", TEXT, FakeLLM(), FakeWork(tmp_path / "b"), tag="t", run="r1", known=dict(KNOWN), labels={})
    cell = next(c for c in old.cands if c["kind"] == "cell")
    item.update(id=cell["id"] + ".v1", unit=cell["unit"], cells=[cell["id"]], values=cell["values"])
    assert "row:" not in old.number_line(item) + old._words_line(item) and " cells: " in old.item_block([item])


def test_cell_unit_comes_from_row_then_column_then_caption():
    cap = "Error statistics (mean absolute error (MAE)) of the energy per electron (Ec/N in mHa) for 25 atoms."
    assert staged_3c.label_unit(cap) == "mHa"
    assert staged_3c.label_unit("Errors (111) of the SBG31 test (PBE)") is None
    assert staged_3c.cell_label_unit({"row": "Bulk moduli: MAE (GPa)", "column": "SCAN (eV)"}, cap) == "GPa"
    assert staged_3c.cell_label_unit({"row": "MoS2", "column": "Gap (eV)"}, cap) == "eV"
    assert staged_3c.cell_label_unit({"row": "MAE", "column": "SCAN"}, cap) == "mHa"
    assert staged_3c.cell_label_unit({"row": "MoS2", "column": "SCAN"}, "Band gaps.") is None


def test_unit_check_of_a_cell_reads_its_row_before_the_caption():
    known = staged_3c.known_units([])
    known["U.GPa"] = {"symbols": ["GPa"], "dim": {"mass": 1, "length": -1, "time": -2}, "mant": 1, "exp": 9, "lib": False}
    rec = {"number": "7.5", "v": 75, "unit_expr": "(U.GPa (-1))"}
    cell = {"row": "MAE (GPa)", "column": "SCAN", "text": "7.5"}
    caption = "Surface energies (in J/m²)."
    assert staged_3c.unit_error(rec, "MAE (GPa) | 7.5", caption, known) == "wrong"               # without the cell: the caption's
    assert staged_3c.unit_error(rec, "MAE (GPa) | 7.5", caption, known, cell=(cell, caption)) == "ok"

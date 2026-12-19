# organum-paper

Lean, LaTeX and benchmarks of the paper "Organum: checkable claims over
evidence, and a structure for building alignment on them" (Lewis, 2026), built on
[Organum](https://github.com/organum-lean/Organum).

```
Lewis2026.lean      the paper's words, records and claims
paper/              LaTeX source (main.tex, sections/, references.bib)
scripts/            Decls.lean lists declarations; marks.py checks the paper's marks
benchmarks/         experiments and their pre-registration
```

## Check

```
lake build
lake env lean --run scripts/Decls.lean > decls.txt
python3 scripts/marks.py decls.txt
```

`lake build` checks every proof. `marks.py` checks that each mark in the paper,
such as `[P: risk_bound]`, names a theorem or definition of that kind, and that
no declaration uses an axiom beyond `propext`, `Classical.choice` and `Quot.sound`.

## Build the PDF

```
cd paper && pdflatex main && bibtex main && pdflatex main && pdflatex main
```

When the paper is frozen, `Lewis2026.lean` enters Organum as one entry, and its
`paperIntake` cites the lake hash of the frozen text.

Earlier development (reader rounds MAT-READ-0 to 8e1, the old core and harness)
is kept at tag `archive/mat-read-8e1`.

# organum-paper

Lean, LaTeX and benchmarks of the paper "Organum: a loop for building checked
claims on recorded evidence" (Lewis, 2026), built on
[Organum](https://github.com/organum-lean/Organum).

```
Lewis2026.lean      the paper's words, records and claims
PaperClaims.lean    the main claim and the claim behind each test of the loop (locked), with organum.toml
PaperLogic.lean     what the paper says by logic alone about reuse, corrections and its tests
Results/            the printed counts, worked out in Lean from the saved results
paper/              LaTeX source: main.tex with sections/, and supplement.tex with supplement/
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
such as `[P: part1]` (proved), `[C: lost]` (counted by Lean from saved results) or `[D: Intake]`
(a definition), names a theorem or definition of that kind, and that
no declaration uses an axiom beyond `propext`, `Classical.choice` and `Quot.sound`.

## Build the PDF

```
cd paper && latexmk -pdf main && latexmk -pdf supplement
```

The supplement holds the full report of every registered test, the exploratory analyses and longer design
notes. It takes section numbers from `main.aux`, so build the paper first.

When the paper is frozen, `Lewis2026.lean` enters Organum as one entry, and its
`paperIntake` cites the lake hash of the frozen text.

Earlier development (reader rounds MAT-READ-0 to 8e1, the old core and harness)
is kept at tag `archive/mat-read-8e1`.

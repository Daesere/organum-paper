# Organum

Licensed under Apache 2.0 (see `LICENSE`).

Lean used as it stands, extended from mathematics to empirical claims by what is put in the
files. Only what Lean proves counts.

## Lean package

Lean `v4.36.0` and Mathlib `v4.36.0`, pinned by commit in `lakefile.toml` and `lake-manifest.json`.

```
lake exe cache get   # Mathlib's prebuilt files
lake build           # fails on any warning, so on any `sorry`; then checks axioms
```

* `Organum/Core/Unit.lean`: units in the type (`Organum.U`, `Organum.Qty`).
* `Organum/Core/Observation.lean`: the observation record (`Organum.Obs`): value with its
  unit in the type, source, kind (measurement, simulation, summary, copy), derived-from; and the
  source table (`Organum.SourceEntry`, `Organum.Source.lookup`) naming each source number.
* `Organum/Core/Draw.lean`: how the hidden results were drawn (`Organum.Draw`), as Lean data.
* `Organum/Core/Block.lean`: the error sum and the block lemma `Organum.sae_blocks`.
* `Organum/Core/Coverage.lean`: the finite coverage theorem `Organum.Conformal.coverage`.
* `OrganumTest/Axioms.lean`: fails the build if any `Organum` declaration is an axiom or rests on
  an axiom other than `propext`, `Classical.choice` and `Quot.sound`, or if the two ported
  theorems' axioms change.

## Harness

```
cd harness
python3 -m organum_harness challenge --rows R.json --sources S.json --group-by a,b --unit Organum.U.one \
    --fraction 0.2 --seed 1 --data-version V --out DIR
python3 -m organum_harness check --out DIR --answer Answer.lean
python3 -m organum_harness score --out DIR
python3 -m organum_harness tables          # rebuild every experiment table
python3 -m pytest
```

`DIR/public/Challenge.lean` is the question: the revealed observations, the source table, the
draw, and the statement with its blank (`Challenge.Blank`); the answer is
`def explain : Challenge.Blank := ...`. `DIR/private/` is not given to the reasoner. An answer is
accepted when it compiles and rests only on `propext`, `Classical.choice` and `Quot.sound`. Scores are calculated by `#eval`, not proved, and are labelled so.

## Experiments

One folder per experiment under `experiments/`, from `experiments/TEMPLATE.md`; results in
`results.json`; tables rebuilt by `python3 -m organum_harness tables`.

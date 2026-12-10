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
* `Organum/Core/Draw.lean`: how the hidden results were drawn (`Organum.Draw`), as Lean data:
  each group's revealed (fitting) cases and how many are withheld.
* `Organum/Core/Block.lean`: the error sum and the block lemma `Organum.sae_blocks`.
* `Organum/Core/Coverage.lean`: the finite coverage theorem `Organum.Conformal.coverage`.
* `Organum/Core/CoverageAt.lean`: the same theorem at a level `k` of `n` and for any score
  (`Organum.Conformal.coverageAt`).
* `Organum/Core/Likelihood.lean`: the likelihood, as covered hold-out positions out of all; the
  draw hypothesis (`Organum.DrawHypothesis`); and the statement an accepted band must have
  (`Organum.Valid`).
* `Organum/Core/Band.lean`: the band from a predictor and an optional width, its proof of
  `Organum.Valid` (`Organum.Conformal.band_valid`), and the interval score.
* `OrganumTest/Axioms.lean`: fails the build if any `Organum` declaration is an axiom or rests on
  an axiom other than `propext`, `Classical.choice` and `Quot.sound`, or if the axioms of the two
  ported theorems, `coverageAt` or `band_valid` change.

## Harness

```
cd harness
python3 -m organum_harness challenge --rows R.json --sources S.json --group-by a,b --unit Organum.U.one \
    --fraction 0.2 --seed 1 --level 9/10 --data-version V --out DIR
python3 -m organum_harness check --out DIR --answer Answer.lean
python3 -m organum_harness score --out DIR
python3 -m organum_harness tables          # rebuild every experiment table
python3 -m pytest
```

`DIR/public/Challenge.lean` is the question: the revealed observations (each group's fitting
part), the source table, the draw, the level, the environment's draw hypothesis
(`Challenge.hypothesis`), and the blank. The answer is `def predictor : Challenge.Blank := ...`
and, optionally, `def width : Challenge.Width := ...`. `DIR/private/` is not given to the
reasoner: it holds each group's withheld cases, the calibration cases and the hidden one.

An answer is accepted when it compiles, states no draw hypothesis or likelihood of its own, and
the band built from it has a proof of `Organum.Valid Challenge.hypothesis Challenge.level _`
resting only on `propext`, `Classical.choice` and `Quot.sound`. The proof comes from a route in
`ROUTES` (now only the conformal band). An answer with no accepted proof gets no score. The score
is the mean interval score of the band on the hidden cases whose band is bounded, always with the
number of unbounded bands (the whole line) beside it, in `score.json` and in every table. Scores
are calculated by `#eval`, not proved, and are labelled so.

## Experiments

One folder per experiment under `experiments/`, from `experiments/TEMPLATE.md`; results in
`results.json`; tables rebuilt by `python3 -m organum_harness tables`.

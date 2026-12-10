# Experiment: NAME

Copy this file to `experiments/NAME/experiment.md` and fill every section before any result
exists, except Result. Store results as `experiments/NAME/results.json`, a list of flat records;
`python -m organum_harness tables` rebuilds every table from them.

## Question

What the experiment asks, in one sentence.

## Measure

The number that answers it, and how it is computed.

## Prediction

The value or direction expected, written before the run.

## Data version

The data's version or digest.

## Seed

The seed of the draw.

## Result

Filled after the run; the table is `table.md`.

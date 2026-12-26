# The paper's results, worked out in Lean

`lake build` runs everything here in Lean's kernel. No `native_decide`, no axiom beyond Lean's three.

| File | What it proves |
|---|---|
| `Raw/` | the observations: registry rows, saved model replies, seeded draws, each with where it came from. Written by `scripts/records.py` from the saved runs. |
| `Words`, `Stats`, `Cox`, `Groups`, `Tally`, `Inside` | the words the numbers are stated in, and faster versions proved equal to them |
| `PartA`, `PartAScores` | Fig. 2, the 5,079 past trials |
| `Bins` | Fig. 2's chart: the five bins of the past trials |
| `Locked`, `LockedInside` | Fig. 2, the 185 locked trials, the retest and the carried model |
| `PartB`, `Cutoff` | Fig. 2, the 460 trials and the split at the cutoff |
| `Arms`, `Gate` | Fig. 3 and Fig. 4. `_locked` is the rule fixed before the run; `_later` is the rule chosen after the results. |
| `Labels`, `Causes` | why 86 of Fig. 1's 114 answers failed, and the share of claims whose paper gives a test, with its range. The labels are one model's judgment, made after the run and checked by no person. |
| `Limits` | whether Lean was ever what kept a claim of Fig. 1 from being stated: asked after the results, one model's judgment, checked by no person. |
| `Again` | the Haiku repeat (cx-v3) on the corrected records, by both rules: 345 main tasks and all 358 |
| `Counted`, `Counts` | the counts of the main text: registry records found wrong, digits read right (from `Images/`), tricks against the gate, the overseer test, and the decisions behind the worked example |
| `Judged`, `Meaning`, `MeaningArxiv` | The two reading runs (Fig. 1 and the arXiv run, Fig. 1b): the judges' rulings and what they add up to. Written by `scripts/fig1.py` from the saved runs. |

`scripts/numbers.txt` lists the paper's sentences with each proved number replaced by its theorem, and
CI checks them against the paper. Its `@` lines tie a chart's data file in the same way.

Not proved here, and why:
- what a model replied, what a judge ruled, what a call cost: recorded, since Lean did not run the model;
- bootstrap and permutation intervals and p-values: the output of a seeded program outside Lean;
- that a registry row says what the trial's page says: checked by comparing with the source.

To add a result: write its raw replies with a function in `scripts/records.py`, state its numbers with
`Prints`, and add its sentences to `scripts/numbers.txt`.

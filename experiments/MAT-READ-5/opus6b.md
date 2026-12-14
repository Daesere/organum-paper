# MAT-READ-6b: Opus and Sonnet on a words-only library, two reads each

2026-12-14. Subscription route. Spec: [task6b.md](task6b.md) (the 6a rules plus the one source sentence). Scripts: build6b.py, run6b.py, records6b.py, score6b.py; hand judgements in match6b.json (drawn numbers) and classes6b.json (new words). Replies and outputs: `~/organum-data/mat-read-5/6b/`. Scorer: bench5a.json and the 25 numbers of draw5i.json, as in 6a.

## Result

- **Opus is well ahead on accuracy.** Acceptable slot words over the 25 drawn numbers, out of 100: Opus 39 and 30, Sonnet 13 and 15 (6a: 73).
- **Sonnet builds its own vocabulary beside the library.** It wrote its own method type, its own source-and-record types and more words. Only 61% and 50% of its reply entries are library records; all of Opus's are.
- **Both reads of one model find the same numbers more often than they name them the same way.** About 80% of observations pair up. On those, the slot words agree far less.
- **Source keys work.** Both models used the reference keys, and paired observations got the same key 98% (Opus) and 95% (Sonnet) of the time.
- **Sonnet costs half as much as Opus**, not a third.

## The table

Pairs of numbers are read 1 / read 2. 6a is one Opus read on the full library.

| Measure | 6a | Opus | Sonnet |
|---|---|---|---|
| Drawn numbers recorded (of 25) | 24 | 24 / 24 | 24 / 23 |
| Acceptable subject word | 23 | 7 / 4 | 0 / 2 |
| Acceptable property word | 22 | 13 / 13 | 13 / 13 |
| Acceptable conditions word | 11 | 4 / 0 | 0 / 0 |
| Acceptable method word | 17 | 15 / 13 | 0 / 0 |
| Observations (Lean records) | 428 | 470 / 442 | 402 / 348 |
| Numbers recorded in the eight sections | 364 | 438 / 417 | 388 / 329 |
| Reply entries held by a library record | all | 470 of 470 / 442 of 442 | 379 of 622 / 285 of 569 |
| Sections compiling first time (of 8) | 6 | 8 / 8 | 7 / 7 (8 / 8 after one repair) |
| **Agreement between the two reads** | | | |
| Observations paired by value and quote | | 364 (80%) | 290 (77%) |
| Same subject word | | 13% to 38% | 0% to 24% |
| Same property word | | 9% to 45% | 30% to 94% |
| Same conditions word | | 2% to 43% | 0% to 46% |
| Same method word | | 32% to 48% | 0% to 97% |
| Same unit (dimension and scale) | | 96% | 95% |
| Same kind | | 66% | 97% |
| Same source key, or both "own paper" | | 98% | 95% |
| **Cited values** | | | |
| Observations citing another paper | 275 of 448 | 281 / 238 | 260 / 221 |
| …with exactly one key | no keys given | 279 / 238 | 219 / 200 |
| …with several keys | | 0 / 0 | 41 / 21 |
| Keys that have a single Lean `Source` id within the read | ids invented per call | 57 of 66 / 55 of 56 | 47 of 51 / 42 of 46 |
| **New declarations** | | 72 / 79 | 115 / 117 |
| …words filling a slot | | 38 / 45 | 24 / 19 |
| …helper types | | 9 / 17 | 55 / 44 |
| …own record or row types | | 0 / 0 | 23 / 44 |
| …units | | 4 / 7 | 8 / 6 |
| …unit abbreviations | | 21 / 10 | 5 / 4 |
| Duplicate new words (my reading) | | 0 / 3, plus 2 / 0 repeated unit abbreviations | 4 / 1, not counting record types |
| **Cost** | | | |
| This read, CLI $ | about 16.5 | 11.70 / 11.63 | 5.05 / 6.17 |
| Calls / output tokens | | 8, 262k / 8, 257k | 9, 289k / 9, 271k |
| Projected, whole 2104.10991 | 11.5 | 8.8 / 8.9 | 4.6 / 4.5 |
| Projected, whole 2103.17110 | 12.5 | 9.5 / 9.0 | 4.1 / 5.0 |

**How to read the agreement ranges.** The low figure counts two new words as never equal. The high figure counts them equal where I judged them to stand for the same content (classes6b.json). Only the slot's word is compared, not the value inside it. The high figure is generous for Sonnet's method: its two method types, `Meth` and `Obtained`, play the same role but list different values.

**Projection.** One cache write of the constant part, plus the rest scaled from the formalised characters to the whole body. The 6a figures use the same formula.

**Why accuracy drops, in part.** The key accepts existing words, and accepts a new word only where the key itself says "new". L0 lacks 32 of the 44 existing words the key accepts for these numbers: 28 were proposed only by the two target papers and 4 sat in a target paper's own module. So part of the drop from 6a was built in.

- **Subject:** existing compound words remain (`Xin2021.Compound`, `Pal2021.Compound`), but every read mostly made a new solid word.
- **Conditions:** no accepted word is left. Only "no conditions" can score.
- **Property:** every read scores 13 of a reachable 16: the 11 band gaps and the 2 reduced masses (where the key says "new"). The other 3 are error statistics, where a live word exists and no read used it.

## Prediction

| Predicted | Outcome |
|---|---|
| Both arms lose some accuracy against 6a | Yes, and much more than "some": 73 to about 35 (Opus) and 14 (Sonnet) |
| Opus ahead of Sonnet by under 10 points | No. About 20 points of 100 |
| Sonnet at about a third of Opus's cost | No. About half (0.48 as run, 0.50 projected) |
| Cited keys consistent in both | Mostly. Same key across reads 98% and 95%. Inside a read, a key still gets more than one Lean `Source` id in 1 to 9 cases |

## Ten disagreements, Opus read 1 against Sonnet read 1

Pairing ignores sign and unit scale. `J.` is `Jana2021.`, `A.` is `Arora2021.`

| # | Quote (section) | Opus | Sonnet | What differs |
|---|---|---|---|---|
| 1 | "WS2 rMGGAC 1.14" (solids) | `J.Solid`; `W3c.BandGap`; `J.GapConditions`; `Hasnip2014.Method` (Kohn-Sham) | `J.Subj.solid`; `W3c.BandGap`; `J.Solids.SysState`; `J.Meth.computed` | Sonnet did not use the library's method word |
| 2 | "GaAs & 22.9 (rMGGAC)" (transition pressure) | `Xin2021.Compound`; `J.PhaseTransitionPressure`; `Hasnip2014.Method` | `J.Subj.solid`; `J.Phase.TransitionPressure`; `J.Meth.computed` | Same content, three different words. Both record the temperature correction |
| 3 | "MAE of COH20 … 0.11 & 0.38 & 0.27" | subject is the test set, functional is a condition; no method; `summary` | subject is the functional; test set is in the property; method `takenFromCited`; `simulation` | Which thing is the subject, and the kind of an error average |
| 4 | "rMGGAC … MAE ≈ 38 mÅ" (solids) | 3.8 pm; test set LC41; `summary` | 38 mÅ; subject the functional; `approximate`; `simulation` | Same quantity, same unit in the end. Only Sonnet marks "≈" |
| 5 | "(q) 9 hydrogenic" (thermochemistry) | `W3b.BandGapDataset`; `J.BenchmarkSize`; no method; `copy` | `J.Thermo.MoleculeSet`; `J.Thermo.MemberCount`; `takenFromCited`; `measurement` | A set's size: a copied value or a measurement. Opus reused a dataset word |
| 6 | "non-hydrogen transfer barrier heights of 38 molecules" | source `Peverati20120476`; `copy` | source `Peverati20120476; doi:10.1021/jp801805p`; `measurement` | Sonnet added a DOI beside the key |
| 7 | "bright A and B exciton g factors close to 4" | −4.00; all monolayers; `summary`; source "summary of refs 87, 96, …" with no key | 4.00; TMDC monolayer, approximate; `measurement`; source "ref87, with ref96, 145-147, …" | Neither gives one clean key for a many-source summary. Opus records the sign convention |
| 8 | "to about 0.33 at room temperature" | GaAs quantum well as a formula string; source `ref161` | GaAs, layering = quantum well; source `ref68, ref135, ref161` | One source against three. Both reads hold both signs |
| 9 | "Landau quantization energy of 8.69 meV at 15 T" | subject `J.Solid` (a word Opus made for the other paper); `summary` | `A.Sample` with hBN surround; `measurement` | Kind. Both cite `ref131` |
| 10 | "0.04 – 0.08 for heavy hole excitons in GaAs QWs 46,47" | `ref46`, "one possible reading"; `measurement` | `ref46` "(also ref47)"; `copy` | Joint citation: neither read can say which source holds which end |

## The library L0

Words only. Of the 471 modules 6a showed, 302 stay, 169 are removed and 3 are rewritten without their import of the 2104 module. Index words: 1,465 in 6a, 716 in L0.

| Removed from the index | Words |
|---|---|
| Records, record types, builders and sources (all from paper modules) | 417 |
| Words proposed only by the two target papers | 320 |
| The target paper's own module | 94 |
| Unit words from the target papers | 16: `BohrMagneton`, `Degree2`, `ElectronMass`, `Femtosecond`, `GigaPascal`, `Kelvin`, `KilocaloriePerMole`, `Microsecond`, `MilliAngstrom`, `MilliElectronVolt`, `MilliHartreePerElectron`, `MixedUnitsTable`, `Nanometer`, `Nanosecond`, `PerSquareCentimeter`, `Tesla` |

Retired duplicates are hidden. Seven words with uses in both target and other papers were kept. Prompt: about 344k tokens (790k and 837k characters for the two papers), against 615k tokens in 6a. Reference lists: 198 keys from the .bbl (2104), `ref1` to `ref301` (2103).

## Departures

| What | Why, and what it touches |
|---|---|
| The reads were restarted twice | Two faults in my code for carrying new words forward (instance order; field defaults). Three Sonnet read 1 replies made before the second fix were discarded and redone: $1.14. Calls in flight at each stop were lost; their cost was not recorded |
| S179.v7 is scored from 2.1.1 | The extra 2.1.2 section of 6a was not run |
| The papers' own reference sections were replaced by the keyed list | So the keys are the only reference text |
| New words carry across both papers within a read | "Sections in order, each seeing the read's earlier new words" |
| Replies were matched to Lean records by name, then by value | Read 2 of Opus and both Sonnet reads name rows and pairs differently from their records. 2 records in each Sonnet read have no entry, and 21 and 61 share one |

## Cost and tokens

Recorded model calls: $35.69 CLI, imputed (four reads $34.55, discarded replies $1.14). Nothing was billed to the API.

This session (Sonnet 5.5), up to writing this report: about 94k output, 438k cache write, 15.5M cache read, about $3.6 at the harness's price table.

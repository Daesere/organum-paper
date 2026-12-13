# MAT-READ-4b: voted block decisions and label overrides

**Not finished: the run stopped before the judge.** The run code stops at $9 imputed, and the round's ceiling is $10. The stop came during stage 6 at $9.21, and the verdicts made up to then were not saved. Redoing the judge is about $2.6 (33 batches), which would pass $10. So there are no "judged different" counts or classes.

All tables below are read **before the judge**: code checks and ledger only, with the same code for both arms (report4b.py). They are not comparable with the judged figures in results4a.md.

## Code

- `staged_4b.py`: each block is sampled three times and its fields voted (ties keep the first sample). The per-number answers come from one later call, given the voted blocks. A row or column label's word overrides the block's word for that slot.
- `tests/test_staged_4b.py`: 4 stub tests, including the MGGAC column case. The whole suite passes (86).
- One change not asked for: the library index moved into the cached constant part of the stage-2 prompt, so the four calls of a batch share it.

## 2104.10991 (r1 / r2)

| | 4a | 4b |
|---|---|---|
| Records written | 222 / 150 | 228 / 220 |
| Kept | 222 / 150 | 225 / 217 |
| ... in the band-gap table | 71 / 0 | 71 / 61 |
| Wrong-unit records among kept | 6 / 6 | 6 / 6 |
| Failed code checks | 0 / 0 | 6 / 9 |
| No unit stated | 9 / 79 | 4 / 3 |
| Word not definable | 3 / 1 | 0 / 10 |
| No compile | 3 / 6 | 5 / 0 |
| Ranges and bounds written | 0 / 0 | 0 / 0 |
| Choice | 0.64 | 0.92 |
| Translation | 68 of 145 (47%) | 128 of 212 (60%) |
| Blocks not unanimous | not voted | 12 of 13 / 12 of 12 |
| Imputed $, two reads, stages 2-5 | 1.55 | 1.65 |

## 2103.17110 (r1 / r2)

| | 3l | 4b |
|---|---|---|
| Records written | 119 / 121 | 104 / 116 |
| Kept | 121 / 124 | 99 / 116 |
| Failed code checks | 6 / 8 | 20 / 16 |
| No unit stated | 0 / 0 | 13 / 10 |
| Word not definable | 1 / 10 | 2 / 7 |
| No compile | 45 / 20 | 4 / 4 |
| Ranges and bounds written | 0 / 0 | 3 / 8 |
| Ranges and bounds judged right (my reading) | - | 3 of 3 / 7 of 8 |
| Choice | 0.65 | 0.61 |
| Translation | 49 of 85 (58%) | 48 of 78 (62%) |
| Blocks not unanimous | not voted | 35 of 35 / 32 of 36 |
| Imputed $, two reads, stages 2-5 | 3.02 | 2.35 |

3l predates the 3q to 4a changes, so this column does not isolate 4b's. The one wrong range is "5 to 8287 nm" (r2 S475.v17), a reference number glued to the upper end.

Shared definition calls for the 4b run: $3.78 (80 concepts, both papers).

## Findings

1. **4a's stated cause of its 32 r1 method verdicts was wrong.** The records carried the right word (`W3c.MGGACFunctional`). That word has no fields, so its value prints as `method ⟨⟩`, and the restatement never sees the word's name. The judge then says the functional was dropped. 4b does not change this: MGGAC-column records still print `⟨⟩` (41 in r1, 24 in r2), so I expect the same verdicts again.
2. **The override only acts when the block names the right slot.** For several tables the vote called the columns "conditions" although they are methods (T1, T2, T5 in r2). Those numbers took no method from their column: in r1 and r2 some SCAN, MGGAC and rMGGAC columns carry `KohnShamMethod`, `LiteratureCopyMethod` or no method.
3. **Voting did not settle the blocks.** Almost every block differed somewhere among its three samples, mostly in method and conditions (and source on 2103.17110). Values are compared as strings.
4. **Some labels got no word** (71 in r1 of 2104.10991, rows as subject). Those numbers kept their own word or the block's.

## Predictions (2104.10991)

| Prediction | Result |
|---|---|
| Both reads keep the band-gap table | Holds before the judge (71 / 61) |
| Method verdicts fall | Not tested; finding 1 says this change should not move the r1 ones |
| Choice above 0.7 | Not scored (0.92 before the judge) |
| Translation above 75% | Not scored (60% before the judge) |

## Cost

| | Imputed $ |
|---|---|
| Stage 2 (Haiku, 96 calls) | 3.54 |
| Definitions (Sonnet) | 3.79 |
| Judge calls before the stop, results lost | 1.43 |
| Stages 4 and 5 | 0.45 |
| **Calls in the run** | **9.21** |
| Session's own tokens (Sonnet), this round | about 1.3 |

My estimate before the run was $7. It left out that the definition pass grows with a second paper.

`report3d.py` was not run: it reads finished reads.

The Ning dev draw (step 3) is committed in f80942f.

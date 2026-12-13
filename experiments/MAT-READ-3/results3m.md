# MAT-READ-3m: stage-2 noise against field lists, and majority of 3

Written for: Thomas. Subscription route. Stage 2 only: six samples per paper with the field lists (3l's P2D) and six without (3k's), no definitions, no stages 4-6. Full tables: `results3m_tables.md`. Samples: `~/organum-data/mat-read-3/3m`.

## Answer

- **The gap-word split in 3l was sampling noise, not the field lists.** The off-`BandGap` choices are about as common in both arms (39 and 37 of 408), and `Hasnip2014.bandGap`, one of 3l's two split words, appeared only without lists. A single sample can put some 30 numbers on another word at once.
- **The field lists still matter elsewhere.** Single samples agree less with lists (50.7% against 58.2% on 2104.10991, 62.0% against 67.6% on 2103.17110). Most of that is the method slot of 2104.10991: 41.4% against 75.2%.
- **Majority of 3 helps, unevenly.** Over the four slots it adds more than 10 points in three of the four cases, but only 2.5 on 2104.10991 without lists. It does not fix a slot where the samples have no favourite word.

| Prediction | Result |
|---|---|
| Single-sample agreement similar with and without lists | Held for property; failed on the four-slot mean (lists lower by 7.5 and 5.6 points) |
| Majority of 3 raises it by over 10 points | Held in three of four paper-and-arm cases on the four-slot mean; not slot by slot |

## Word agreement

(a) single samples, mean of the 15 pairs; (b) majority of samples 1-3 against majority of samples 4-6.

### 2104.10991 (238 numbers)

| slot | measure | with field lists | without |
|---|---|---|---|
| subject | a | 46.9% | 42.5% |
| subject | b | 64.3% | 47.5% |
| property | a | 67.3% | 73.2% |
| property | b | 73.5% | 72.3% |
| conditions | a | 47.3% | 41.9% |
| conditions | b | 81.1% | 39.9% |
| method | a | 41.4% | 75.2% |
| method | b | 45.8% | 83.2% |

### 2103.17110 (146 numbers with lists, 144 without)

| slot | measure | with field lists | without |
|---|---|---|---|
| subject | a | 50.4% | 58.2% |
| subject | b | 54.1% | 75.0% |
| property | a | 76.4% | 74.6% |
| property | b | 85.6% | 86.1% |
| conditions | a | 59.0% | 66.2% |
| conditions | b | 73.3% | 90.3% |
| method | a | 62.0% | 71.4% |
| method | b | 76.0% | 73.6% |

## Gap numbers (2104.10991; 2103.17110 has none)

68 numbers, six samples each.

| property word | with field lists | without |
|---|---|---|
| `W3c.BandGap` | 369 | 371 |
| `Hasnip2014.bandGap` | 0 | 31 |
| `Capelle2006.KohnShamGap` | 24 | 0 |
| `Borlido2020.GeneralizedKohnShamGap` | 12 | 4 |
| `W3c.ExperimentalBandGap` | 3 | 2 |

The two majorities of 3 both say `W3c.BandGap` for 68 of 68 numbers without lists and 63 of 68 with.

## Reading the other slots

- **Method on 2104.10991.** Without lists most samples use the functional words (`W3c.RMGGACFunctional`, `MGGACFunctional`, `ScanFunctional`). With lists, four of the six samples move to `LiteratureCopyMethod`, `W3b.Dft` or `Hasnip2014.Method`, and the mix differs from sample to sample.
- **Subject on 2104.10991 is not like for like.** Without lists, 68% of the subject disagreements are between two new names, against 19% with lists. Words are compared by name here; the definition pass would merge many of these, so agreement without lists is understated.

## Calls and cost

207 Haiku stage-2 calls, imputed $4.87 ($2.59 with lists, $2.28 without). No number was left out of a reply. The run stopped once at the usage limit and resumed from the saved samples.

## Choices I made where the brief was silent

- All 12 samples use r1's stage 1 labels, so the numbers match (3l's two reads had different labels).
- Both measures use the numbers that got words in at least 2 of samples 1-3 and at least 2 of samples 4-6.
- A gap number is one where at least half of its property words, over all 12 samples, end in "gap".
- **Definer index (step 1, not run).** A strict "same slot first" would never reach a helper type, so each same-slot word brings the helper types its definition uses, within the 40 lines. The index goes from about 279,000 characters to about 10,000. The sentence above it in P3C is unchanged, so it does not say the list is partial.
- **Voting (step 2).** A list of `alternatives` that names no slot counts for every slot.

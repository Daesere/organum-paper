# MAT-READ-6a: Opus formalises whole paper sections under the nine general rules

2026-12-13. Subscription route. Spec: [task5i.md](task5i.md). Scripts: build6a.py, run6a.py, obs6a.py, compare6a.py, counts6a.py. Every reply and output is in `~/organum-data/mat-read-5/6a/`.

## Result

- **It works end to end.** All nine sections compile with no `sorry` or `axiom`, two of them after their one repair. The prompt (about 615k tokens) was accepted, and the second call read the cache.
- **The 25 drawn numbers.** Opus recorded 24. The pipeline recorded 14 (r1) and 20 (r2). Opus holds the paper's value and unit for all 24 (the pipeline left S179.v7's unit unstated).
- **Coverage.** In the eight sections, the pipeline has almost nothing that Opus lacks. Opus has 164 (against r1) and 125 (against r2) numbers that the pipeline did not record.
- **Weak spot: conditions.** Opus defines its own composite condition words. They hold more than the key's words but score 11/25. Across separate calls it also defines the same word twice.

## Departures from the brief

| What | Why, and what it touches |
|---|---|
| Removed 82 records of 2104.10991 from the index and definitions | The frozen module P2104_10991 holds an earlier formalisation of this paper's tables, values included (`def b02 := gapSim 2 (bulkS "HfS2") .scan 129`). The index filter missed records whose type is inferred. Words and types stayed, including 8 from that module. Records of other papers stayed. |
| "Section" = finest LaTeX heading (`\subsection` where there is one) | "Results and Discussions" as a whole holds four tables, about 300 numbers, too much for one reply. |
| One section too many (2.1.2) | S179.v7's sentence is in 2.1.1; I listed it under 2.1.2. It is scored from 2.1.1, which was formalised. 2.1.2 is left out of the counts, but its compile, ambiguity list and cost are reported. |
| Added reply-format text to the prompt | The spec does not say how to reply. Quoted in full below. |
| `CLAUDE_CODE_MAX_OUTPUT_TOKENS=128000` | No reply was cut: the largest was 57,913 tokens. |
| The CLI made its own small Haiku call beside each Opus call | $0.009 in all. It does not feed the answer. |

## Compile and repair

| Section | Records | First compile | Repair |
|---|---|---|---|
| 2104 §2 Correlation functional | 8 | ok | |
| 2104 §3 Results (opening, error table) | 54 | ok | |
| 2104 §3.2 Solids | 146 | 1 error: missing class instance | ok |
| 2104 §3.4 Transition pressure | 34 | 8 errors: the reserved word `calc` used as a name, missing instances | ok |
| 2104 §3.5 Thermochemistry | 51 | ok | |
| 2103 §2.1.1 Bright excitons | 50 | ok | |
| 2103 §2.1.2 Dark excitons (extra) | 20 | ok | |
| 2103 §2.3 Landau, Rydberg | 48 | ok | |
| 2103 §2.4 Diamagnetic shift | 37 | ok | |

## Step 4: code checks (nine sections; they change nothing)

| Check | Result |
|---|---|
| `sorry`, `admit`, `axiom`, `native_decide` | none |
| JSON entries against Lean records | 448 and 448; every entry names a record in its file |
| Value Lean holds appears in its quote | 436 of 448. The other 12 are encodings: a sign of an error as 0, a zero or non-zero gap as 0.00, presence or ordering as 1, a count of five listed metals, "two to three orders" as 100, and 6.5 with a citation number stuck to it. No invented value. |
| Value string in JSON appears in the quote | Fails often, mostly for format (§3.4 writes `120 (12.0 GPa)`, and sign readings are annotated). The line above is the meaningful check. |
| Every number in the section's text is in an observation or the not-recorded list | Not met literally. The missing tokens are formula constants, citation superscripts, figure and section numbers, years, DOI parts and set sizes. By my reading of their contexts, none is a reported result. |

## Step 5: the 25 numbers

In the key's acceptable set (of 25; Opus's missing number counts against it):

| Slot | Opus | 5f r1 | 5f r2 |
|---|---|---|---|
| subject | 23 | 17 | 24 |
| property | 22 | 24 | 24 |
| conditions | 11 | 7 | 7 |
| method | 17 | 13 | 21 |

Each difference, classed by my reading (I also wrote the key, so "key wrong" is me disagreeing with myself). One count is one number in one slot where Opus's word differs from at least one read.

| Slot | Numbers | Difference | Opus right | Pipeline right | Both valid | Key wrong |
|---|---|---|---|---|---|---|
| subject | 8 computed band gaps | r1 wrote the constructor `bulkS`/`monoS` as a type | 8 | | | |
| subject | S475.v5 | r2 defined a substrate-sample subject; Opus uses CarrierState | 1 | | | |
| subject | T2r1c41 | Opus puts hBN encapsulation in a string, not HBNEncapsulatedHost | | 1 | | |
| subject | T5r14c4, S123, S475.v20 | two library words, both true | | | 3 | |
| property | 11 band gaps | GeneralizedKohnShamGap or ExperimentalBandGap against BandGap | | | 11 | |
| property | T1r2c2 | r1 defined a wider error statistic | 1 | | | |
| property | T2r15c3, S128 | Opus defined a new word (surface error), or used an inner type (`…GFactor.Family`), where a word exists | | 2 | | |
| property | T5r14c4, S123, T1r3c4 | two library words, both true | | | 3 | |
| conditions | 8 computed band gaps | Opus records functional, lattice-constant origin and SOC correction (all stated); no accepted word holds them | | | | 8 |
| conditions | T4r6c4, T4r6c5 | temperature correction stated; Opus and pipeline both record it in new words | | | | 2 |
| conditions | T5r14c4, S123, T2r15c3, T1r2c2, T1r3c4, S128 | pipeline defined a new word where the functional or setting word fits | 6 | | | |
| conditions | S475.v20 | Opus's `Setting` repeats the library's hBN environment | | 1 | | |
| conditions | S475.v5, S466, S179 | substrate or monolayer recorded differently | | | 3 | |
| method | 8 computed band gaps | Opus: DFT Kohn-Sham (functional is in conditions); r1: new VASP word; r2: functional word | | | 8 | |
| method | T5r14c4 | pipeline defined a Q-Chem word; Opus reused Method but lost the code | 1 | | | |
| method | T4r6c4, T4r6c5, S123 | correction or functional in method or in conditions | | | 3 | |
| method | T1r2c2, T1r3c4 | Opus left method empty | | 2 | | |
| method | T2r1c41, S475.v20, S475.v5, S466 | cited value: Opus wrote a measurement or a new CitedRoute word, not LiteratureCopyMethod | | 4 | | |
| method | S128 | Opus: an empty optical list; r2: copy | | 1 | | |
| kind | 3 experimental gaps, T2r1c41 | measurement against copy | | | 4 | |
| kind | T1r2c2, T1r3c4, T2r15c3, S123 | summary against simulation for a set statistic | 4 | | | |
| kind | S128 | value from Ref. 146: measurement against copy | | 1 | | |

S157.v1 ("the value of 4" in the MoS2 sentence): Opus recorded 1.7 from that sentence but not the 4, and did not list it as skipped. It recorded "close to 4" elsewhere. The pipeline's record holds "4,182,201,202" and failed its check. Neither is right.

## Step 5: counts in the eight sections

| | Opus | 5f r1 | 5f r2 |
|---|---|---|---|
| Numbers recorded | 364 distinct (413 before removing 49 repeats) | 207 | 250 |
| Recorded here, not by the other | 164 / 125 (against r1 / r2) | 1 | 2 |
| Numbers ended "word not definable" / "failed check" | | 64 / 71 | 22 / 67 |
| Claims | 80 theorems (some disprove a statement of the paper), 4 claims stated and left open | 6 proved, 1 open | 10 proved |

- **The pipeline's only-ones** are 17 T (r1, r2), and β ≈ 1 and a second "1" (r2). Opus holds 17 T as a state condition and records one of the 1s.
- **Repeats.** The §3.2 call re-recorded the neighbouring section's error table. Each call sees the whole paper, so "the section reports and discusses it" pulled the table in.
- **Observations that are not numbers: 9** (three signs of an error, two gap or no-gap, two stable-polymorph orderings, two visibility statements). All are encoded as numbers. Further categorical statements (symmetry, polarisation direction) are in the not-recorded lists for lack of a word.
- **Relations.** 9 records carry `derivedFrom` links. By name, 31 of the 80 theorems are equalities or consistency checks between records (same quantity, two readings, a mean against its rows). The rest are comparisons.
- **The theorem count is names, not strength.** Most compare recorded integers with `decide`.

### What the pipeline never looks at

- The error table's header and caption give opposite units for surface and adsorption energies. I checked the source: they do. Opus recorded both readings.
- "In all the cases" MGGAC and rMGGAC beat SCAN on band gaps: disproved for bulk WS2 and WSe2 from the recorded values. I checked the two rows.
- "SCAN performs better here for all transition pressures": two readings, one proved (lowest total deviation), one disproved (every solid).
- The thermochemistry TMAE row, checked against its own rows (3.99 recomputed against 3.98 printed, within rounding).
- The PDF text drops minus signs; Opus noticed and recorded both readings.

### Words Opus defined that duplicate something

| Word | Duplicate of |
|---|---|
| `ExcitonReducedMass` (§2.3 and §2.4) | each other; calls cannot see each other. The pipeline also had to define it. |
| `jPerM2` (§3 and §3.2) | each other |
| `Setting`, `Environment` | in part, `W3b.ExperimentalConditions.SampleEnvironment` |
| `CitedRoute` | in part, `W3c.LiteratureCopyMethod` |
| `GapConditions`, `LatticeOrigin` | in part, `W3c.BandGapConditions` (Opus says why it differs) |

`Jana2021.gigapascal` and `W3c.GigaPascal` already duplicate each other in the library; Opus used the first. `SurfaceQuantity`, `LatticeOrigin`, `Route`, `Environment`, `DielectricComponent` and `GFactorTerm.Term` carry no "differs from" note (rule 6).

## Opus's ambiguity lists, grouped

It listed 61 points. Almost all are about the paper or the library, not the wording of the spec.

| Group (rule) | What it raised | Sections |
|---|---|---|
| What is an observation (1) | constants that define a functional: recorded as method definition, not observation | §2 |
| Source (2) | caption attributes rows to two works; MGGAC source unstated; several citations but one `Source` field; assigned source numbers | §3, §3.2, §3.4, §3.5, 2.1.2, 2.3 |
| Approximate values (2) | "about", "≈", "of the order of", "up to" stored as exact: `Extent` has no "approximately" | §3.2, 2.1.1, 2.3, 2.4 |
| Empty against inferred (4) | method not stated: left empty in §2, filled with Kohn-Sham DFT in §3. The two calls decided differently. | §2, §3, §3.5 |
| Multiple readings (5) | unit conflict; lost minus signs and garbled symbols; "overall" read two ways; out-of-plane or unstated | §3, §3.2, §3.4, §3.5, 2.1.1, 2.1.2, 2.3, 2.4 |
| Kind and derivation (library, 7) | summaries and copies with nothing to derive from fail `Obs.WellFormed`; no "unstated" kind; summary or simulation for per-set errors | §2, §3.2, §3.5, 2.1.1, 2.4 |
| Library words (6) | no surface or adsorption case; words not marked as filling a slot | §3.2, 2.4 |
| Claims without a tolerance (8) | "in line with", "comparable", "close", "similar": left open with a tolerance parameter | §2, §3.2, §3.5 |

## Calls, tokens, cost

| Call | Output (of which thinking) | Cache write | Cache read | $ (CLI) | s |
|---|---|---|---|---|---|
| §3 Results, first call | 21,973 (7,316) | 616,740 | 0 | 5.37 | 167 |
| §3.4, and its repair | 14,712 (5,256); 5,239 (805) | 2,184; 12,236 | 614,582 each | 0.43; 0.33 | 116; 37 |
| §2 | 16,549 (9,140) | 5,925 | 614,582 | 0.50 | 139 |
| §3.2, and its repair | 57,913 (21,403); 15,924 (258) | 4,719; 41,413 | 614,582 each | 1.32; 0.77 | 425; 104 |
| §3.5 | 21,769 (8,103) | 3,242 | 614,582 | 0.58 | 164 |
| 2.1.2 (extra), first call for 2103 | 17,155 (7,127) | 568,455 | 0 | 4.89 | 137 |
| 2.1.1 | 39,427 (22,130) | 4,864 | 565,464 | 0.94 | 321 |
| 2.3 | 39,011 (21,675) | 5,379 | 565,464 | 0.94 | 305 |
| 2.4 | 35,021 (19,454) | 3,464 | 565,464 | 0.84 | 279 |
| **11 calls** | **284,693 (122,667)** | **1,268,621** | **5,383,884** | **16.92** | |

Imputed only; nothing was billed to the API. $16.92 is the CLI's figure (cache written at the one-hour rate). At the harness's price table it is $13.11. Without the extra section, 2.4 would have paid the 2103 cache write, so the extra cost about $0.45. 

This session (Sonnet 5.5), up to writing this report: 86k output, 255k cache write, 8.8M cache read, about $2.4 at the harness's price table.

## Added to the prompt besides the spec

Order in the constant part: spec, this reply format, the Organum core and materials files, unit words and their definitions, the index, all definitions, the paper. The per-section part is the last block below.

````
## Your reply

Reply with exactly two fenced blocks.

1. A ```lean block: one Lean file holding your new words, records, relations and claims. It is compiled as it is, on its own. `import Reading.All6a` gives the whole library shown below (the core and every word and unit).
2. A ```json block:
{"observations": [{"quote": "<the words of the paper>", "record": "<Lean name>", "fields": {"about": "", "quantity": "", "value": "", "unit": "", "obtained": "", "state": "", "source": ""}}],
 "not_recorded": [{"quote": "", "reason": ""}],
 "ambiguous_in_spec": [""]}
with one entry in "observations" per observation.
````

```
## The section to formalise

Formalise this section of the paper above. Its text, from its heading to the next:

<section>
…
</section>
```

The repair call added: the compiler output, then "Reply with the whole corrected file in a ```lean block; repeat the ```json block only if it changes."

## Listing: the 25 numbers

Words are Opus's / r1's / r2's; `*` marks a new word, `✗` outside the key's set.

| Number | Opus record | Slot | Opus | r1 | r2 |
|---|---|---|---|---|---|
| T3r4c5.v1 | br_MoS2 | subject | Solid2021 | bulkS ✗ | Solid2021 |
| T3r4c5.v1 | br_MoS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r4c5.v1 | br_MoS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r4c5_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r4c5.v1 | br_MoS2 | method | Method | *new:VaspSolidStateCalculation ✗ | RMGGACFunctional |
| T3r8c5.v1 | br_ZrS2 | subject | Solid2021 | bulkS ✗ | Solid2021 |
| T3r8c5.v1 | br_ZrS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r8c5.v1 | br_ZrS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r8c5_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r8c5.v1 | br_ZrS2 | method | Method | *new:VaspSolidStateCalculation ✗ | RMGGACFunctional |
| T3r6c4.v1 | bm_WS2 | subject | Solid2021 | bulkS ✗ | Solid2021 |
| T3r6c4.v1 | bm_WS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r6c4.v1 | bm_WS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r6c4_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r6c4.v1 | bm_WS2 | method | Method | *new:VaspSolidStateCalculation ✗ | MGGACFunctional |
| T3r10c2.v2 | mx_hBN_paleari | subject | Solid2021 | Solid2021 | Solid2021 |
| T3r10c2.v2 | mx_hBN_paleari | property | ExperimentalBandGap | BandGap | BandGap |
| T3r10c2.v2 | mx_hBN_paleari | conditions | ExperimentalConditions2 | ExperimentalConditions2 | ExperimentalConditions2 |
| T3r10c2.v2 | mx_hBN_paleari | method | ExperimentalMeasurement | ExperimentalMeasurement | ExperimentalMeasurement |
| T3r14c3.v1 | ms_WS2 | subject | Solid2021 | monoS ✗ | Solid2021 |
| T3r14c3.v1 | ms_WS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r14c3.v1 | ms_WS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r14c3_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r14c3.v1 | ms_WS2 | method | Method | *new:VaspSolidStateCalculation ✗ | ScanFunctional |
| T3r11c2.v2 | mx_MoS2_jena | subject | Solid2021 | Solid2021 | Solid2021 |
| T3r11c2.v2 | mx_MoS2_jena | property | ExperimentalBandGap | BandGap | BandGap |
| T3r11c2.v2 | mx_MoS2_jena | conditions | ExperimentalConditions2 | ExperimentalConditions2 | ExperimentalConditions2 |
| T3r11c2.v2 | mx_MoS2_jena | method | ExperimentalMeasurement | ExperimentalMeasurement | ExperimentalMeasurement |
| T3r4c4.v1 | bm_MoS2 | subject | Solid2021 | bulkS ✗ | Solid2021 |
| T3r4c4.v1 | bm_MoS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r4c4.v1 | bm_MoS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r4c4_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r4c4.v1 | bm_MoS2 | method | Method | *new:VaspSolidStateCalculation ✗ | MGGACFunctional |
| T3r16c2.v1 | mx_WTe2_dixit | subject | Solid2021 | Solid2021 | Solid2021 |
| T3r16c2.v1 | mx_WTe2_dixit | property | ExperimentalBandGap | BandGap | BandGap |
| T3r16c2.v1 | mx_WTe2_dixit | conditions | ExperimentalConditions2 | ExperimentalConditions2 | ExperimentalConditions2 |
| T3r16c2.v1 | mx_WTe2_dixit | method | ExperimentalMeasurement | ExperimentalMeasurement | ExperimentalMeasurement |
| T3r5c4.v1 | bm_MoSe2 | subject | Solid2021 | bulkS ✗ | Solid2021 |
| T3r5c4.v1 | bm_MoSe2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r5c4.v1 | bm_MoSe2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r5c4_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r5c4.v1 | bm_MoSe2 | method | Method | *new:VaspSolidStateCalculation ✗ | MGGACFunctional |
| T3r11c3.v1 | ms_MoS2 | subject | Solid2021 | monoS ✗ | Solid2021 |
| T3r11c3.v1 | ms_MoS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r11c3.v1 | ms_MoS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r11c3_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r11c3.v1 | ms_MoS2 | method | Method | *new:VaspSolidStateCalculation ✗ | ScanFunctional |
| T2r1c41.v1 | tWSe2m202 | subject | CarrierState ✗ | HBNEncapsulatedHost | HBNEncapsulatedHost |
| T2r1c41.v1 | tWSe2m202 | property | *ExcitonReducedMass | *new:ExcitonReducedMass | *new:ExcitonReducedMass |
| T2r1c41.v1 | tWSe2m202 | conditions | ExperimentalConditions | ExperimentalConditions | ExperimentalConditions |
| T2r1c41.v1 | tWSe2m202 | method | ExperimentalMeasurement ✗ | LiteratureCopyMethod | LiteratureCopyMethod |
| T5r14c4.v1 | pps5_rmggac | subject | BandGapDataset | PPS5Benchmark | PPS5Benchmark |
| T5r14c4.v1 | pps5_rmggac | property | ErrorStatistic | ErrorStatistic | MeanAbsoluteError |
| T5r14c4.v1 | pps5_rmggac | conditions | Conditions2021 | *new:Pps5BenchmarkSet ✗ | none |
| T5r14c4.v1 | pps5_rmggac | method | Method | *new:QChemMolecularCalculation ✗ | *new:QChemMolecularCalculation ✗ |
| T4r6c4.v1 | mggac_Pb | subject | Solid2021 | Solid2021 | Solid2021 |
| T4r6c4.v1 | mggac_Pb | property | PhaseTransitionPressure | PhaseTransitionPressure | PhaseTransitionPressure |
| T4r6c4.v1 | mggac_Pb | conditions | *PtConditions ✗ | *new:ComputedPhaseTransitionPressureConditions ✗ | *new:ComputedPhaseTransitionPressureConditions ✗ |
| T4r6c4.v1 | mggac_Pb | method | Method | *new:TemperatureCorrectedFunctionalCalculation ✗ | *new:TemperatureCorrectedFunctionalCalculation ✗ |
| T1r2c2.v1 | maeScan | subject | BandGapDataset | BandGapDataset | BandGapDataset |
| T1r2c2.v1 | maeScan | property | ErrorStatistic | *new:ErrorStatisticWide ✗ | ErrorStatistic |
| T1r2c2.v1 | maeScan | conditions | Conditions2021 | *new:CorrelationEnergyPerElectronAtomsIonsSet ✗ | *new:CorrelationEnergyPerElectronAtomsIonsSet ✗ |
| T1r2c2.v1 | maeScan | method | none ✗ | ScanFunctional | ScanFunctional |
| T4r6c5.v1 | rmggac_Pb | subject | Solid2021 | Solid2021 | Solid2021 |
| T4r6c5.v1 | rmggac_Pb | property | PhaseTransitionPressure | PhaseTransitionPressure | PhaseTransitionPressure |
| T4r6c5.v1 | rmggac_Pb | conditions | *PtConditions ✗ | *new:ComputedPhaseTransitionPressureConditions ✗ | *new:ComputedPhaseTransitionPressureConditions ✗ |
| T4r6c5.v1 | rmggac_Pb | method | Method | *new:TemperatureCorrectedFunctionalCalculation ✗ | *new:TemperatureCorrectedFunctionalCalculation ✗ |
| S123.v1 | cohMae_scan | subject | BandGapDataset | FunctionalSubject | FunctionalSubject |
| S123.v1 | cohMae_scan | property | ErrorStatistic | COH41Benchmark | COH41Benchmark |
| S123.v1 | cohMae_scan | conditions | Conditions2021 | *new:BenchmarkConditionsWide ✗ | *new:BenchmarkConditionsWide ✗ |
| S123.v1 | cohMae_scan | method | Method | Method | ScanFunctional |
| S475.v20 | wse2Hbn_A1s_202 | subject | CarrierState | CarrierState | HBNEncapsulatedHost |
| S475.v20 | wse2Hbn_A1s_202 | property | ExcitonRadiusState | ExcitonRadiusState | ExcitonRadiusState |
| S475.v20 | wse2Hbn_A1s_202 | conditions | *Setting ✗ | ExperimentalConditions | *new:Exciton1sState ✗ |
| S475.v20 | wse2Hbn_A1s_202 | method | *CitedRoute ✗ | LiteratureCopyMethod | LiteratureCopyMethod |
| S179.v7 | wse2Lines | subject | CarrierState | CarrierState | CarrierState |
| S179.v7 | wse2Lines | property | GFactor | GFactor | GFactor |
| S179.v7 | wse2Lines | conditions | ExperimentalConditions | none | none |
| S179.v7 | wse2Lines | method | MagnetoOpticalMeasurement | MagnetoOpticalMeasurement | MagnetoOpticalMeasurement |
| S466.v1 | ws2Mass | subject | CarrierState | CarrierState | CarrierState |
| S466.v1 | ws2Mass | property | *ExcitonReducedMass | *new:ExcitonReducedMass | *new:ExcitonReducedMass |
| S466.v1 | ws2Mass | conditions | *Setting ✗ | SpectralConditions ✗ | SpectralConditions ✗ |
| S466.v1 | ws2Mass | method | *CitedRoute ✗ | LiteratureCopyMethod | LiteratureCopyMethod |
| S128.v3 | cbMoSe2P | subject | CarrierState | CarrierState | CarrierState |
| S128.v3 | cbMoSe2P | property | Family ✗ | LowerConductionBandGFactor | LowerConductionBandGFactor |
| S128.v3 | cbMoSe2P | conditions | ExperimentalConditions | *new:LowerConductionBandState ✗ | *new:LowerConductionBandState ✗ |
| S128.v3 | cbMoSe2P | method | MagnetoOpticalMeasurement ✗ | MagnetoOpticalMeasurement ✗ | LiteratureCopyMethod |
| T3r8c4.v1 | bm_ZrS2 | subject | Solid2021 | bulkS ✗ | Solid2021 |
| T3r8c4.v1 | bm_ZrS2 | property | GeneralizedKohnShamGap | BandGap | BandGap |
| T3r8c4.v1 | bm_ZrS2 | conditions | *GapConditions ✗ | *new:ConditionsForT3r8c4_v1 ✗ | *new:SpinOrbitCorrectionApplied ✗ |
| T3r8c4.v1 | bm_ZrS2 | method | Method | *new:VaspSolidStateCalculation ✗ | MGGACFunctional |
| T2r15c3.v1 | surfMareMggac | subject | BandGapDataset | BandGapDataset | BandGapDataset |
| T2r15c3.v1 | surfMareMggac | property | *SurfaceQuantityError ✗ | MeanAbsoluteRelativeError | *new:SurfaceEnergyErrorStatistic ✗ |
| T2r15c3.v1 | surfMareMggac | conditions | Conditions2021 | *new:SurfaceEnergyBenchmarkSet ✗ | *new:SurfaceEnergyBenchmarkSet ✗ |
| T2r15c3.v1 | surfMareMggac | method | Method | MGGACFunctional | MGGACFunctional |
| S475.v5 | ws2SiO2_B1s | subject | CarrierState | CarrierState | *new:SubstrateSupportedSampleSubject ✗ |
| S475.v5 | ws2SiO2_B1s | property | ExcitonRadiusState | ExcitonRadiusState | ExcitonRadiusState |
| S475.v5 | ws2SiO2_B1s | conditions | *Setting ✗ | *new:SubstrateSupportedSampleConditions ✗ | *new:Exciton1sState ✗ |
| S475.v5 | ws2SiO2_B1s | method | *CitedRoute ✗ | LiteratureCopyMethod | LiteratureCopyMethod |
| S157.v1 | — | subject | no record | CarrierState | CarrierState |
| S157.v1 | — | property | no record | ExcitonGFactor | ExcitonGFactor |
| S157.v1 | — | conditions | no record | ExperimentalConditions | none |
| S157.v1 | — | method | no record | LiteratureCopyMethod | *new:LiteratureCopyMethodWide ✗ |
| T1r3c4.v1 | mareRmggac | subject | BandGapDataset | BandGapDataset | BandGapDataset |
| T1r3c4.v1 | mareRmggac | property | ErrorStatistic | MeanAbsoluteRelativeError | ErrorStatistic |
| T1r3c4.v1 | mareRmggac | conditions | Conditions2021 | *new:CorrelationEnergyPerElectronAtomsIonsSet ✗ | *new:CorrelationEnergyPerElectronAtomsIonsSet ✗ |
| T1r3c4.v1 | mareRmggac | method | none ✗ | RMGGACFunctional | RMGGACFunctional |

## Listings: Opus's Lean files

The final version of each (the repair's where there was one). The JSON entries are beside them in the data directory.

<details><summary>P1-corr: Correlation functional construction</summary>

```lean
import Reading.All6a

/-!
# Jana et al. 2021 (arXiv:2104.10991), Sec. II: the rMGGAC correlation functional

This file holds:

* the functional form of Sec. II: the interpolation functions `g`, `f₁` and `f₂`, and the named
  constants, kept as a definition rather than as observations;
* the Table I error statistics as records;
* the MGGAC exchange enhancement factor values that Fig. 3 shows as records;
* the 41-solid test set of Table II, as a dataset word;
* the claims of the section, stated over those records.
-/

namespace Jana2021Corr

open Organum

/-! ### Slot instances, under local names so they cannot clash with the library's -/

instance jcSubjDataset : Organum.Subject W3b.BandGapDataset := ⟨⟩
instance jcPropErr : Organum.Property W3b.ErrorStatistic := ⟨⟩
instance jcSubjFunc : Organum.Subject W3b.FunctionalSubject := ⟨⟩
instance jcPropFx : Organum.Property W3b.ExchangeEnhancementFactor := ⟨⟩
instance jcCondXc : Organum.Conditions Jana2021.Conditions2021 := ⟨⟩

/-! ### New word -/

/-- **Functional constants.** The named numerical constants that fix the form of one part of a
named density functional, such as `b1c = 0.0285764` or `γ₁ = 0.08`. The constants are part of the
definition of the functional. They are not values measured or computed for a material.

New because the existing words do not cover this:
* `W3b.CorrelationLinearResponseParameter` is a property naming one coefficient (β).
* `W3c.MetaGGAFunctional` names a functional but carries no constants.

This word holds the whole parameter set of a functional part, so the set can serve as a method
definition. -/
structure FunctionalConstants where
  /-- the named functional -/
  xc : Jana2021.MetaXc2021
  /-- which part of the functional: "exchange" or "correlation" -/
  part : String
  /-- the constants, by name as the paper writes them -/
  constants : List (String × ℚ)

instance jcMethodConsts : Organum.ObsMethod FunctionalConstants := ⟨⟩

/-- The rMGGAC correlation constants of Sec. II.
* `b1c`, `b2c`, `b3c`, `chiInf` and `gamma` are taken from SCAN (Sun et al. 2015).
* `Gc coefficient` is the 2.3631 of `G_c(ζ)`.
* `beta` is the PBE high-density coefficient.
* `gamma1` and `gamma2` are chosen from the AE6 atomization energies. -/
def rmggacCorrelationConstants : FunctionalConstants :=
  { xc := .rmggac, part := "correlation",
    constants := [("b1c", 285764 / 10000000), ("b2c", 889 / 10000), ("b3c", 125541 / 1000000),
      ("chiInf(zeta=0)", 128026 / 1000000), ("gamma", 31091 / 1000000),
      ("beta", 66725 / 1000000), ("Gc coefficient", 23631 / 10000),
      ("gamma1", 8 / 100), ("gamma2", 3 / 10)] }

/-! ### The interpolation functions of Sec. II -/

/-- `g(α, s) = (1 + γ₁) α / (γ₁ + α + γ₂ s²)`, with `γ₁ = 0.08` and `γ₂ = 0.3`. -/
def gFn (α s : ℚ) : ℚ := (1 + 8 / 100) * α / (8 / 100 + α + 3 / 10 * s ^ 2)

/-- `f₂ = 3g³ / (1 + g³ + g⁶)`. -/
def f2 (α s : ℚ) : ℚ := 3 * (gFn α s) ^ 3 / (1 + (gFn α s) ^ 3 + (gFn α s) ^ 6)

/-- `f₁ = 1 - f₂`. -/
def f1 (α s : ℚ) : ℚ := 1 - f2 α s

/-- Construction condition (i): at `α = 1`, `s = 0` the weight of `ε_c¹` is one. -/
theorem f2_slowlyVarying : f2 1 0 = 1 := by norm_num [f2, gFn]

/-- Construction condition (ii): at `α = 0` the weight of `ε_c⁰` is one, for every `s`. -/
theorem f1_alphaZero (s : ℚ) : f1 0 s = 1 := by norm_num [f1, f2, gFn]

/-! ### Datasets -/

/-- The benchmark of 25 atoms and ions used for `E_c/N`, as in Constantin 2019. -/
def atoms25 : W3b.BandGapDataset :=
  { name := "25 atoms and ions (benchmark of Constantin, PRB 99, 085117)",
    kind := .atomsAndIons, role := .benchmark, fidelities := [], order := .unspecified,
    size := some 25, members := [] }

/-- The same benchmark with the H atom excluded, the set the MARE is computed over. The paper
does not state the size. -/
def atoms25noH : W3b.BandGapDataset :=
  { name := "25 atoms and ions, H atom excluded", kind := .atomsAndIons, role := .benchmark,
    fidelities := [], order := .unspecified, size := none, members := [] }

/-- Table II: the 41 solids used for lattice constants, bulk moduli and cohesive energies. -/
def solids41 : W3b.BandGapDataset :=
  { name := "41 solids (Table II)", kind := .compounds, role := .benchmark, fidelities := [],
    order := .ordered, size := some 41,
    members := ["Li", "Na", "Ca", "Sr", "Ba", "Al", "Cu", "Rh", "Pd", "Ag", "Au", "Cs", "Fe",
      "Ir", "K", "Mo", "Nb", "Ni", "Pt", "Rb", "Ta", "V", "W", "C", "Si", "Ge", "SiC", "GaAs",
      "AlAs", "AlN", "AlP", "GaN", "GaP", "InAs", "InP", "InSb", "LiF", "LiCl", "NaF", "NaCl",
      "MgO"] }

/-! ### Table I records -/

/-- Mean absolute error of the correlation energy per electron. -/
def maeProp : W3b.ErrorStatistic := ⟨.absolute, .correlationEnergy ⟨.system⟩⟩

/-- Mean absolute relative error of the correlation energy per electron. -/
def mareProp : W3b.ErrorStatistic := ⟨.relative, .correlationEnergy ⟨.system⟩⟩

/-- A Table I MAE record, in tenths of a mHa. -/
abbrev MaeObs : Type :=
  Obs W3b.BandGapDataset W3b.ErrorStatistic Jana2021.Conditions2021 PUnit
    (W3c.MilliHartreePerElectron (-1))

/-- A Table I MARE record, in tenths of a percent. -/
abbrev MareObs : Type :=
  Obs W3b.BandGapDataset W3b.ErrorStatistic Jana2021.Conditions2021 PUnit (W3c.Percent (-1))

/-- An MAE record. It is a summary of per-atom errors that are given only in the supplement. -/
def ecMae (n : Nat) (x : Jana2021.MetaXc2021) (v : Int) : MaeObs :=
  { id := ⟨n⟩, subject := atoms25, property := maeProp, conditions := { xc := x },
    method := ⟨⟩, value := ⟨v⟩, source := Jana2021.paperSource, kind := .summary,
    derivedFrom := [] }

/-- A MARE record, over the set without H. -/
def ecMare (n : Nat) (x : Jana2021.MetaXc2021) (v : Int) : MareObs :=
  { id := ⟨n⟩, subject := atoms25noH, property := mareProp, conditions := { xc := x },
    method := ⟨⟩, value := ⟨v⟩, source := Jana2021.paperSource, kind := .summary,
    derivedFrom := [] }

def maeScan : MaeObs := ecMae 1 .scan 37
def maeMggac : MaeObs := ecMae 2 .mggac 105
def maeRmggac : MaeObs := ecMae 3 .rmggac 34
def mareScan : MareObs := ecMare 4 .scan 113
def mareMggac : MareObs := ecMare 5 .mggac 485
def mareRmggac : MareObs := ecMare 6 .rmggac 110

/-! ### Fig. 3 records: MGGAC exchange enhancement factor at r_s = 0, ζ = 0 -/

/-- An exchange enhancement factor record, in thousandths. -/
abbrev FxObs : Type :=
  Obs W3b.FunctionalSubject W3b.ExchangeEnhancementFactor PUnit PUnit (W3c.Dimensionless (-3))

/-- An exchange enhancement factor read at a fixed `α` and at `r_s = 0`. -/
def fxAt (α : ℚ) : W3b.ExchangeEnhancementFactor :=
  { derivativeWrt := none, alphaAt := W3b.ExchangeEnhancementFactor.Locus.«at» α,
    sAt := .free, rsAt := W3b.ExchangeEnhancementFactor.Locus.«at» 0 }

def fxMggacAlpha0 : FxObs :=
  { id := ⟨7⟩, subject := ⟨.mggac⟩, property := fxAt 0, conditions := ⟨⟩, method := ⟨⟩,
    value := ⟨1174⟩, source := Jana2021.paperSource, kind := .simulation, derivedFrom := [] }

def fxMggacAlpha1 : FxObs :=
  { id := ⟨8⟩, subject := ⟨.mggac⟩, property := fxAt 1, conditions := ⟨⟩, method := ⟨⟩,
    value := ⟨1000⟩, source := Jana2021.paperSource, kind := .simulation, derivedFrom := [] }

/-! ### Relations between the records -/

/-- Table I MAE records: one quantity on one set, for three functionals. -/
def tableIMae : List MaeObs := [maeScan, maeMggac, maeRmggac]

/-- Table I MARE records: one quantity on one set, for three functionals. -/
def tableIMare : List MareObs := [mareScan, mareMggac, mareRmggac]

/-! ### Claims -/

/-- "The rMGGAC correlation energy considerably improves over MGGAC": rMGGAC has the lower MAE
and the lower MARE in Table I. -/
def claimImprovesOverMggac : Prop :=
  maeRmggac.value.v < maeMggac.value.v ∧ mareRmggac.value.v < mareMggac.value.v

theorem claimImprovesOverMggac_holds : claimImprovesOverMggac := by
  unfold claimImprovesOverMggac; decide

/-- "Being in line with the SCAN correlation". The paper states no tolerance, so the claim takes
one: the rMGGAC and SCAN MAEs differ by at most `tolTenthsMHa` tenths of a mHa. It is left
open. -/
def claimInLineWithScan (tolTenthsMHa : Nat) : Prop :=
  absDiff maeRmggac.value.v maeScan.value.v ≤ tolTenthsMHa

/-- The source table for this file. -/
def sources : List SourceEntry :=
  [⟨Jana2021.paperSource, "Jana2021rMGGAC", "arXiv:2104.10991"⟩]

end Jana2021Corr
```

</details>

<details><summary>P1-results: Results and Discussions</summary>

```lean
import Reading.All6a

/-!
# Jana et al. 2021 (arXiv:2104.10991), Results and Discussions: Table `tabab1`

The table gives the error statistics (MAE and MARE) of SCAN, MGGAC and rMGGAC over these test sets:

* lattice constants, bulk moduli and cohesive energies of 41 solids, and of the LC20, BM20 and
  COH20 sets;
* band gaps of 40 bulk semiconductors, and the band-gap MARE of the SBG31 set;
* surface energies of the (111) surfaces of five transition metals;
* CO adsorption energies on those (111) surfaces.

Each table cell is one record. Its subject is the test set and its conditions name the
functional. The caption says the SCAN values and some MGGAC values are taken from other works.
Those records carry the cited work as their source.

Two rows of the table have units that disagree with the caption:

* the surface-energy MAE is headed "eV" in the table, while the caption says J/m²;
* the adsorption-energy MAE is headed "J/m²" in the table, while the caption says eV.

Each of these cells is therefore recorded under both readings.
-/

namespace Jana2021R

/-! ## Sources -/

/-- Mejia-Rodriguez and Trickey, Phys. Rev. B 102, 121109 (2020): the cited source of the SCAN
values. -/
def mejia : Organum.Source := ⟨102121109⟩

/-- Patra et al., Phys. Rev. B 100, 155140 (2019): the cited source of the MGGAC subset values and
of the SCAN and MGGAC surface and adsorption values. -/
def patra : Organum.Source := ⟨100155140⟩

/-- This paper. -/
def here : Organum.Source := Jana2021.paperSource

def sources : List Organum.SourceEntry :=
  [ ⟨here, "Jana2021 rMGGAC", "arXiv:2104.10991"⟩,
    ⟨mejia, "MejiaRodriguez2020", "doi:10.1103/PhysRevB.102.121109"⟩,
    ⟨patra, "Patra2019 MGGAC", "doi:10.1103/PhysRevB.100.155140"⟩ ]

/-! ## Slot instances for library words used here -/

instance instSubjDatasetR : Organum.Subject W3b.BandGapDataset := ⟨⟩
instance instPropErrStatR : Organum.Property W3b.ErrorStatistic := ⟨⟩

/-! ## New words -/

/-- A surface quantity whose benchmark error is reported: the surface energy of a slab facet,
or the adsorption energy of a CO molecule on top of a facet. -/
inductive SurfaceQuantity where
  /-- surface energy of a facet -/
  | surfaceEnergy
  /-- on-top CO adsorption energy on a facet -/
  | coAdsorptionEnergy
  deriving DecidableEq, Repr

/-- **Surface-quantity error statistic.** The MAE or MARE of a functional over a benchmark set of
surfaces, for either surface energies or CO adsorption energies.

New because `W3b.ErrorStatistic.Benchmarked` has no surface or adsorption energy. It can only call
such a quantity `unspecified`, and here the quantity is named. `W3b.MeanAbsoluteError` has no
relative (MARE) kind. -/
structure SurfaceQuantityError where
  /-- absolute (MAE) or relative (MARE) -/
  kind : W3b.ErrorStatistic.Kind
  /-- which surface quantity -/
  quantity : SurfaceQuantity
  deriving DecidableEq, Repr

instance instPropSurfErrR : Organum.Property SurfaceQuantityError := ⟨⟩

/-- The joule per square metre (`kg s⁻²`), at the decimal scale `10 ^ k`. No unit word in the
library has the dimension of a surface energy. -/
def jPerM2 (k : Int) : Organum.U := ⟨{ mass := 1, time := -2 }, 1, k⟩

/-! ## Units -/

abbrev uMA : Organum.U := W3c.MilliAngstrom 0
abbrev uPct : Organum.U := W3c.Percent (-2)
abbrev uGPa : Organum.U := W3c.GigaPascal (-1)
abbrev uEVA : Organum.U := Organum.Materials.U.eVPerAtom (-2)
abbrev uEV1 : Organum.U := Organum.Materials.U.eV (-1)
abbrev uEV2 : Organum.U := Organum.Materials.U.eV (-2)
abbrev uJ2 : Organum.U := jPerM2 (-2)

/-! ## Subjects: the test sets -/

def solids41 : W3b.BandGapDataset :=
  { name := "41 solids (lattice constants, bulk moduli, cohesive energies)", kind := .compounds,
    role := .benchmark, fidelities := [], order := .unspecified, size := some 41, members := [] }
def lc20 : W3b.BandGapDataset :=
  { name := "LC20", kind := .compounds, role := .benchmark, fidelities := [],
    order := .unspecified, size := some 20, members := [] }
def bm20 : W3b.BandGapDataset :=
  { name := "BM20", kind := .compounds, role := .benchmark, fidelities := [],
    order := .unspecified, size := some 20, members := [] }
def coh20 : W3b.BandGapDataset :=
  { name := "COH20", kind := .compounds, role := .benchmark, fidelities := [],
    order := .unspecified, size := some 20, members := [] }
def gap40 : W3b.BandGapDataset :=
  { name := "40 bulk semiconductors (SBG31 plus Cu2O, CuBr, ScN, SnTe, MgO, NaCl, LiCl, NaF, LiF)",
    kind := .compounds, role := .benchmark, fidelities := [], order := .unspecified,
    size := some 40, members := [] }
def sbg31 : W3b.BandGapDataset :=
  { name := "SBG31", kind := .compounds, role := .benchmark, fidelities := [],
    order := .unspecified, size := some 31, members := [] }
def surf111 : W3b.BandGapDataset :=
  { name := "(111) surfaces of five transition metals", kind := .compounds, role := .benchmark,
    fidelities := [], order := .unspecified, size := some 5, members := [] }

/-! ## Properties -/

def lcAbs : W3b.ErrorStatistic := ⟨.absolute, .latticeConstant⟩
def lcRel : W3b.ErrorStatistic := ⟨.relative, .latticeConstant⟩
def bmAbs : W3b.ErrorStatistic := ⟨.absolute, .bulkModulus⟩
def bmRel : W3b.ErrorStatistic := ⟨.relative, .bulkModulus⟩
def cohAbs : W3b.ErrorStatistic := ⟨.absolute, .cohesiveEnergy⟩
def cohRel : W3b.ErrorStatistic := ⟨.relative, .cohesiveEnergy⟩
def gapAbs : W3b.ErrorStatistic := ⟨.absolute, .bandGap⟩
def gapRel : W3b.ErrorStatistic := ⟨.relative, .bandGap⟩
def surfAbs : SurfaceQuantityError := ⟨.absolute, .surfaceEnergy⟩
def surfRel : SurfaceQuantityError := ⟨.relative, .surfaceEnergy⟩
def adsAbs : SurfaceQuantityError := ⟨.absolute, .coAdsorptionEnergy⟩
def adsRel : SurfaceQuantityError := ⟨.relative, .coAdsorptionEnergy⟩

/-! ## Record type and constructor -/

/-- A record of the table: a test set, an error statistic, the functional, and a DFT
(Kohn-Sham) method. -/
abbrev Rec (π : Type) [Organum.Property π] (u : Organum.U) : Type :=
  Organum.Obs W3b.BandGapDataset π Jana2021.Conditions2021 Hasnip2014.Method u

/-- A summary statistic over a test set. The per-solid values it is computed from are not
recorded, so `derivedFrom` is empty. -/
def mk {π : Type} [Organum.Property π] {u : Organum.U} (n : Nat) (s : W3b.BandGapDataset)
    (p : π) (x : Jana2021.MetaXc2021) (v : Int) (src : Organum.Source) : Rec π u :=
  { id := ⟨n⟩, subject := s, property := p, conditions := ⟨x⟩,
    method := Hasnip2014.Method.dft .kohnSham, value := ⟨v⟩, source := src,
    kind := .summary, derivedFrom := [] }

/-! ## Lattice constants -/

def lcMaeScan : Rec W3b.ErrorStatistic uMA := mk 1 solids41 lcAbs .scan 38 mejia
def lcMaeMggac : Rec W3b.ErrorStatistic uMA := mk 2 solids41 lcAbs .mggac 51 here
def lcMaeRmggac : Rec W3b.ErrorStatistic uMA := mk 3 solids41 lcAbs .rmggac 38 here
def lcMareScan : Rec W3b.ErrorStatistic uPct := mk 4 solids41 lcRel .scan 81 mejia
def lcMareMggac : Rec W3b.ErrorStatistic uPct := mk 5 solids41 lcRel .mggac 109 here
def lcMareRmggac : Rec W3b.ErrorStatistic uPct := mk 6 solids41 lcRel .rmggac 81 here
def lc20Scan : Rec W3b.ErrorStatistic uMA := mk 7 lc20 lcAbs .scan 25 mejia
def lc20Mggac : Rec W3b.ErrorStatistic uMA := mk 8 lc20 lcAbs .mggac 45 patra
def lc20Rmggac : Rec W3b.ErrorStatistic uMA := mk 9 lc20 lcAbs .rmggac 30 here

/-! ## Bulk moduli -/

def bmMaeScan : Rec W3b.ErrorStatistic uGPa := mk 10 solids41 bmAbs .scan 75 mejia
def bmMaeMggac : Rec W3b.ErrorStatistic uGPa := mk 11 solids41 bmAbs .mggac 115 here
def bmMaeRmggac : Rec W3b.ErrorStatistic uGPa := mk 12 solids41 bmAbs .rmggac 85 here
def bmMareScan : Rec W3b.ErrorStatistic uPct := mk 13 solids41 bmRel .scan 630 mejia
def bmMareMggac : Rec W3b.ErrorStatistic uPct := mk 14 solids41 bmRel .mggac 1120 here
def bmMareRmggac : Rec W3b.ErrorStatistic uPct := mk 15 solids41 bmRel .rmggac 880 here
def bm20Scan : Rec W3b.ErrorStatistic uGPa := mk 16 bm20 bmAbs .scan 42 mejia
def bm20Mggac : Rec W3b.ErrorStatistic uGPa := mk 17 bm20 bmAbs .mggac 100 patra
def bm20Rmggac : Rec W3b.ErrorStatistic uGPa := mk 18 bm20 bmAbs .rmggac 46 here

/-! ## Cohesive energies -/

def cohMaeScan : Rec W3b.ErrorStatistic uEVA := mk 19 solids41 cohAbs .scan 19 mejia
def cohMaeMggac : Rec W3b.ErrorStatistic uEVA := mk 20 solids41 cohAbs .mggac 36 here
def cohMaeRmggac : Rec W3b.ErrorStatistic uEVA := mk 21 solids41 cohAbs .rmggac 30 here
def cohMareScan : Rec W3b.ErrorStatistic uPct := mk 22 solids41 cohRel .scan 480 mejia
def cohMareMggac : Rec W3b.ErrorStatistic uPct := mk 23 solids41 cohRel .mggac 929 here
def cohMareRmggac : Rec W3b.ErrorStatistic uPct := mk 24 solids41 cohRel .rmggac 811 here
def coh20Scan : Rec W3b.ErrorStatistic uEVA := mk 25 coh20 cohAbs .scan 11 mejia
def coh20Mggac : Rec W3b.ErrorStatistic uEVA := mk 26 coh20 cohAbs .mggac 38 patra
def coh20Rmggac : Rec W3b.ErrorStatistic uEVA := mk 27 coh20 cohAbs .rmggac 27 here

/-! ## Band gaps -/

def gapMaeScan : Rec W3b.ErrorStatistic uEV1 := mk 28 gap40 gapAbs .scan 11 mejia
def gapMaeMggac : Rec W3b.ErrorStatistic uEV1 := mk 29 gap40 gapAbs .mggac 8 here
def gapMaeRmggac : Rec W3b.ErrorStatistic uEV1 := mk 30 gap40 gapAbs .rmggac 5 here
def gapMareScan : Rec W3b.ErrorStatistic uPct := mk 31 gap40 gapRel .scan 3920 mejia
def gapMareMggac : Rec W3b.ErrorStatistic uPct := mk 32 gap40 gapRel .mggac 4060 here
def gapMareRmggac : Rec W3b.ErrorStatistic uPct := mk 33 gap40 gapRel .rmggac 4330 here
def sbgScan : Rec W3b.ErrorStatistic uPct := mk 34 sbg31 gapRel .scan 3810 mejia
def sbgMggac : Rec W3b.ErrorStatistic uPct := mk 35 sbg31 gapRel .mggac 4070 patra
def sbgRmggac : Rec W3b.ErrorStatistic uPct := mk 36 sbg31 gapRel .rmggac 4260 here

/-! ## Surface energies

Reading A takes the unit from the caption (J/m²). Reading B takes the unit from the table
header (eV). -/

def surfMaeScanA : Rec SurfaceQuantityError uJ2 := mk 37 surf111 surfAbs .scan 48 patra
def surfMaeMggacA : Rec SurfaceQuantityError uJ2 := mk 38 surf111 surfAbs .mggac 21 patra
def surfMaeRmggacA : Rec SurfaceQuantityError uJ2 := mk 39 surf111 surfAbs .rmggac 27 here
def surfMaeScanB : Rec SurfaceQuantityError uEV2 := mk 40 surf111 surfAbs .scan 48 patra
def surfMaeMggacB : Rec SurfaceQuantityError uEV2 := mk 41 surf111 surfAbs .mggac 21 patra
def surfMaeRmggacB : Rec SurfaceQuantityError uEV2 := mk 42 surf111 surfAbs .rmggac 27 here
def surfMareScan : Rec SurfaceQuantityError uPct := mk 43 surf111 surfRel .scan 2280 patra
def surfMareMggac : Rec SurfaceQuantityError uPct := mk 44 surf111 surfRel .mggac 1050 patra
def surfMareRmggac : Rec SurfaceQuantityError uPct := mk 45 surf111 surfRel .rmggac 1220 here

/-! ## CO adsorption energies

Reading A takes the unit from the caption (eV). Reading B takes the unit from the table
header (J/m²). -/

def adsMaeScanA : Rec SurfaceQuantityError uEV2 := mk 46 surf111 adsAbs .scan 51 patra
def adsMaeMggacA : Rec SurfaceQuantityError uEV2 := mk 47 surf111 adsAbs .mggac 28 patra
def adsMaeRmggacA : Rec SurfaceQuantityError uEV2 := mk 48 surf111 adsAbs .rmggac 31 here
def adsMaeScanB : Rec SurfaceQuantityError uJ2 := mk 49 surf111 adsAbs .scan 51 patra
def adsMaeMggacB : Rec SurfaceQuantityError uJ2 := mk 50 surf111 adsAbs .mggac 28 patra
def adsMaeRmggacB : Rec SurfaceQuantityError uJ2 := mk 51 surf111 adsAbs .rmggac 31 here
def adsMareScan : Rec SurfaceQuantityError uPct := mk 52 surf111 adsRel .scan 4210 patra
def adsMareMggac : Rec SurfaceQuantityError uPct := mk 53 surf111 adsRel .mggac 2370 patra
def adsMareRmggac : Rec SurfaceQuantityError uPct := mk 54 surf111 adsRel .rmggac 2430 here

/-! ## Relations and claims over the records -/

/-- Comparison: rMGGAC and SCAN have the same lattice-constant MAE on the 41 solids. -/
theorem lcMae_rmggac_eq_scan : lcMaeRmggac.value.v = lcMaeScan.value.v := rfl

/-- Comparison: rMGGAC and SCAN have the same lattice-constant MARE on the 41 solids. -/
theorem lcMare_rmggac_eq_scan : lcMareRmggac.value.v = lcMareScan.value.v := rfl

/-- Claim: on the 41-solid set, rMGGAC has a lower MAE than MGGAC for lattice constants, bulk
moduli and cohesive energies. -/
theorem rmggac_improves_mggac_41 :
    lcMaeRmggac.value.v < lcMaeMggac.value.v ∧
    bmMaeRmggac.value.v < bmMaeMggac.value.v ∧
    cohMaeRmggac.value.v < cohMaeMggac.value.v := by
  refine ⟨?_, ?_, ?_⟩ <;> decide

/-- Claim: SCAN has the lowest bulk-modulus and cohesive-energy MAE of the three functionals on
the 41-solid set. -/
theorem scan_lowest_bm_coh :
    bmMaeScan.value.v < bmMaeRmggac.value.v ∧ cohMaeScan.value.v < cohMaeRmggac.value.v := by
  refine ⟨?_, ?_⟩ <;> decide

/-- Comparison: the band-gap MAE is ordered rMGGAC < MGGAC < SCAN. The band-gap MARE is ordered
the other way, SCAN < MGGAC < rMGGAC. -/
theorem gap_mae_mare_opposite :
    gapMaeRmggac.value.v < gapMaeMggac.value.v ∧ gapMaeMggac.value.v < gapMaeScan.value.v ∧
    gapMareScan.value.v < gapMareMggac.value.v ∧ gapMareMggac.value.v < gapMareRmggac.value.v := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> decide

/-- Comparison: for the surface-energy MARE and the adsorption-energy MARE, both MGGAC and rMGGAC
are lower than SCAN. -/
theorem surface_mare_below_scan :
    surfMareMggac.value.v < surfMareScan.value.v ∧ surfMareRmggac.value.v < surfMareScan.value.v ∧
    adsMareMggac.value.v < adsMareScan.value.v ∧ adsMareRmggac.value.v < adsMareScan.value.v := by
  refine ⟨?_, ?_, ?_, ?_⟩ <;> decide

/-- Same quantity under two readings. Records 37 to 42, 46 to 51 come in pairs that differ only
in the unit. -/
theorem surf_readings_same_number :
    surfMaeRmggacA.value.v = surfMaeRmggacB.value.v ∧ adsMaeRmggacA.value.v = adsMaeRmggacB.value.v :=
  ⟨rfl, rfl⟩

end Jana2021R
```

</details>

<details><summary>P1-solids: General assessment for solids</summary>

```lean
import Reading.All6a

/-!
# Jana et al. 2021 (arXiv 2104.10991), section "General assessment for solids"

This file records the error statistics of SCAN, MGGAC and rMGGAC for 41 bulk solids (Table
`tabab1`, which this section reports and discusses). It also records the literature values the
section quotes, the composition of the 40-solid band-gap set, the InSb band gaps, the sign of the
Cs lattice-constant error, and the band gaps of bulk TMDCs and monolayers (Table `ta3`).
-/

namespace Jana2021Solids

/-! ## Slot instances for the library words used here
Some of these instances may already exist. Duplicates of these `Prop` classes are harmless. -/

instance instSubjDataset : Organum.Subject W3b.BandGapDataset := ⟨⟩
instance instSubjSolid : Organum.Subject Jana2021.Solid2021 := ⟨⟩
instance instPropErr : Organum.Property W3b.ErrorStatistic := ⟨⟩
instance instPropCount : Organum.Property W3b.MaterialCount := ⟨⟩
instance instPropExpGap : Organum.Property W3c.ExperimentalBandGap := ⟨⟩
instance instPropPredErr : Organum.Property W3b.PredictionError := ⟨⟩
instance instPropGks : Organum.Property Borlido2020.GeneralizedKohnShamGap := ⟨⟩
instance instCondExp : Organum.Conditions W3c.ExperimentalConditions2 := ⟨⟩
instance instCondXc : Organum.Conditions Borlido2020.Xc := ⟨⟩
instance instCondJana : Organum.Conditions Jana2021.Conditions2021 := ⟨⟩
instance instMethExp : Organum.ObsMethod W3b.ExperimentalMeasurement := ⟨⟩
instance instMethHas : Organum.ObsMethod Hasnip2014.Method := ⟨⟩

/-! ## New word -/

/-- Where the lattice constants behind a computed band gap come from: experimental lattice
constants, lattice constants computed with RPA and cited from other work, or lattice constants
optimised with PBE. -/
inductive LatticeOrigin where
  /-- experimental lattice constants -/
  | experimental
  /-- RPA-calculated lattice constants taken from cited work -/
  | rpaCited
  /-- lattice constants optimised with the PBE functional -/
  | pbeOptimized
  deriving DecidableEq, Repr

/-- **Conditions of a meta-GGA band gap.** These are the named functional (SCAN, MGGAC or
rMGGAC), the origin of the lattice constants, and whether a spin-orbit coupling correction was
applied (`none` when the paper does not say).

New because `W3c.BandGapConditions` names the functional only as a string, has no spin-orbit
correction field, and cannot express lattice constants optimised with a functional other than the
one that gives the gap (here PBE). `Jana2021.Conditions2021` has only the functional. -/
structure GapConditions where
  /-- the functional giving the gap -/
  xc : Jana2021.MetaXc2021
  /-- where the lattice constants come from -/
  lattice : LatticeOrigin
  /-- whether an SOC correction is applied, if stated -/
  socCorrected : Option Bool
  deriving DecidableEq, Repr

instance instCondGap : Organum.Conditions GapConditions := ⟨⟩

/-- The unit `10 ^ k` joules per square metre (surface energy). -/
def jPerM2 (k : Int) : Organum.U := ⟨{ mass := 1, time := -2 }, 1, k⟩

abbrev mA : Organum.U := W3c.MilliAngstrom 0
abbrev gpa1 : Organum.U := W3c.GigaPascal (-1)
abbrev evAt2 : Organum.U := Organum.Materials.U.eVPerAtom (-2)
abbrev ev1 : Organum.U := Organum.Materials.U.eV (-1)
abbrev ev2 : Organum.U := Organum.Materials.U.eV (-2)
abbrev pct2 : Organum.U := W3c.Percent (-2)
abbrev pct0 : Organum.U := W3c.Percent 0
abbrev jm2 : Organum.U := jPerM2 (-2)
abbrev one : Organum.U := W3c.Dimensionless 0

/-! ## Sources -/

def paper : Organum.Source := Jana2021.paperSource
def srcSun2011 : Organum.Source := ⟨900000101⟩
def srcJana2019 : Organum.Source := ⟨900000102⟩
def srcMejia2020 : Organum.Source := ⟨900000103⟩
def srcPatra2019rel : Organum.Source := ⟨900000104⟩
def srcPatra2019eff : Organum.Source := ⟨900000105⟩
def srcOkada2000 : Organum.Source := ⟨900000201⟩
def srcPaleari2018 : Organum.Source := ⟨900000202⟩
def srcEknapakul2014 : Organum.Source := ⟨900000203⟩
def srcJena2007 : Organum.Source := ⟨900000204⟩
def srcUgeda2014 : Organum.Source := ⟨900000205⟩
def srcChoi2017 : Organum.Source := ⟨900000206⟩
def srcZhang2014 : Organum.Source := ⟨900000207⟩
def srcTongay2012 : Organum.Source := ⟨900000208⟩
def srcRuppert2014 : Organum.Source := ⟨900000209⟩
def srcLezama2015 : Organum.Source := ⟨900000210⟩
def srcLezama2014 : Organum.Source := ⟨900000211⟩
def srcAmin2014 : Organum.Source := ⟨900000212⟩
def srcZhang2019 : Organum.Source := ⟨900000213⟩
def srcHsu2017 : Organum.Source := ⟨900000214⟩
def srcBlundo2020 : Organum.Source := ⟨900000215⟩
def srcDixit2018 : Organum.Source := ⟨900000216⟩
def srcHuisheng2020 : Organum.Source := ⟨900000217⟩

def sources : List Organum.SourceEntry :=
  [ ⟨paper, "Jana2021 rMGGAC", "arXiv:2104.10991"⟩,
    ⟨srcSun2011, "Sun2011 self-consistent meta-GGA", "doi:10.1103/PhysRevB.84.035117"⟩,
    ⟨srcJana2019, "Jana2019 improving", "J. Phys. Chem. A 123, 6356 (2019)"⟩,
    ⟨srcMejia2020, "MejiaRodriguez2020 metaGGA", "doi:10.1103/PhysRevB.102.121109"⟩,
    ⟨srcPatra2019rel, "Patra2019 relevance (MGGAC)", "doi:10.1103/PhysRevB.100.155140"⟩,
    ⟨srcPatra2019eff, "Patra2019 efficient", "Phys. Rev. B 100, 045147 (2019)"⟩,
    ⟨srcOkada2000, "Okada2000", "doi:10.1103/PhysRevB.62.9896"⟩,
    ⟨srcPaleari2018, "Paleari2018", "doi:10.1088/2053-1583/aad586"⟩,
    ⟨srcEknapakul2014, "Eknapakul2014", "doi:10.1021/nl4042824"⟩,
    ⟨srcJena2007, "Jena2007", "Phys. Rev. Lett. 98, 136805 (2007)"⟩,
    ⟨srcUgeda2014, "Ugeda2014", "Nature Materials 13, 1091 (2014)"⟩,
    ⟨srcChoi2017, "Choi2017", "Nanoscale Res. Lett. 12, 492 (2017)"⟩,
    ⟨srcZhang2014, "Zhang2014", "Nature Nanotechnology 9, 111 (2014)"⟩,
    ⟨srcTongay2012, "Tongay2012", "doi:10.1021/nl302584w"⟩,
    ⟨srcRuppert2014, "Ruppert2014", "Nano Lett. 14, 6231 (2014)"⟩,
    ⟨srcLezama2015, "Lezama2015", "Nano Lett. 15, 2336 (2015)"⟩,
    ⟨srcLezama2014, "Lezama2014", "doi:10.1088/2053-1583/1/2/021002"⟩,
    ⟨srcAmin2014, "Amin2014", "RSC Adv. 4, 34561 (2014)"⟩,
    ⟨srcZhang2019, "Zhang2019", "Science Advances 5 (2019)"⟩,
    ⟨srcHsu2017, "Hsu2017", "Nature Communications 8, 929 (2017)"⟩,
    ⟨srcBlundo2020, "Blundo2020", "doi:10.1103/PhysRevResearch.2.012024"⟩,
    ⟨srcDixit2018, "Dixit2018", "AIP Conf. Proc. 1953, 070020 (2018)"⟩,
    ⟨srcHuisheng2020, "Huisheng2020", "Nanoscale 12"⟩ ]

/-! ## Datasets -/

def ds (n : String) (sz : Option Nat) (mem : List String := []) : W3b.BandGapDataset :=
  { name := n, kind := .compounds, role := .benchmark, fidelities := [], order := .unspecified,
    size := sz, members := mem }

def solids41 : W3b.BandGapDataset := ds "41 bulk solids (LC41/BM41/COH41)" (some 41)
def lc20 : W3b.BandGapDataset := ds "LC20" (some 20)
def bm20 : W3b.BandGapDataset := ds "BM20" (some 20)
def coh20 : W3b.BandGapDataset := ds "COH20" (some 20)
def gap40 : W3b.BandGapDataset := ds "40 bulk semiconductors band gaps" (some 40)
def sbg31 : W3b.BandGapDataset := ds "SBG31" (some 31)
def extra9 : W3b.BandGapDataset :=
  ds "9 additional band-gap solids" (some 9)
    ["Cu2O", "CuBr", "ScN", "SnTe", "MgO", "NaCl", "LiCl", "NaF", "LiF"]
def surf111 : W3b.BandGapDataset :=
  ds "(111) surface energies of transition metals" (some 5) ["Cu", "Pd", "Pt", "Rh", "Ir"]
def ads111 : W3b.BandGapDataset :=
  ds "on-top CO adsorption on (111) surfaces" (some 5) ["Cu", "Pd", "Pt", "Rh", "Ir"]

/-! ## Properties -/

def maeLC : W3b.ErrorStatistic := ⟨.absolute, .latticeConstant⟩
def mareLC : W3b.ErrorStatistic := ⟨.relative, .latticeConstant⟩
def maeBM : W3b.ErrorStatistic := ⟨.absolute, .bulkModulus⟩
def mareBM : W3b.ErrorStatistic := ⟨.relative, .bulkModulus⟩
def maeCOH : W3b.ErrorStatistic := ⟨.absolute, .cohesiveEnergy⟩
def mareCOH : W3b.ErrorStatistic := ⟨.relative, .cohesiveEnergy⟩
def maeGap : W3b.ErrorStatistic := ⟨.absolute, .bandGap⟩
def mareGap : W3b.ErrorStatistic := ⟨.relative, .bandGap⟩
def maeOther : W3b.ErrorStatistic := ⟨.absolute, .unspecified⟩
def mareOther : W3b.ErrorStatistic := ⟨.relative, .unspecified⟩

def ks : Hasnip2014.Method := .dft .kohnSham

/-! ## Error statistics (Table tabab1, quoted in the section) -/

abbrev ErrObs (u : Organum.U) :=
  Organum.Obs W3b.BandGapDataset W3b.ErrorStatistic Jana2021.Conditions2021 Hasnip2014.Method u

def errObs {u : Organum.U} (n : Nat) (d : W3b.BandGapDataset) (p : W3b.ErrorStatistic)
    (x : Jana2021.MetaXc2021) (src : Organum.Source) (v : Int) : ErrObs u :=
  { id := ⟨n⟩, subject := d, property := p, conditions := ⟨x⟩, method := ks, value := ⟨v⟩,
    source := src, kind := .summary, derivedFrom := [] }

def lcMae_scan : ErrObs mA := errObs 1 solids41 maeLC .scan srcMejia2020 38
def lcMae_mggac : ErrObs mA := errObs 2 solids41 maeLC .mggac paper 51
def lcMae_rmggac : ErrObs mA := errObs 3 solids41 maeLC .rmggac paper 38
def lcMare_scan : ErrObs pct2 := errObs 4 solids41 mareLC .scan srcMejia2020 81
def lcMare_mggac : ErrObs pct2 := errObs 5 solids41 mareLC .mggac paper 109
def lcMare_rmggac : ErrObs pct2 := errObs 6 solids41 mareLC .rmggac paper 81
def lc20Mae_scan : ErrObs mA := errObs 7 lc20 maeLC .scan srcMejia2020 25
def lc20Mae_mggac : ErrObs mA := errObs 8 lc20 maeLC .mggac srcPatra2019rel 45
def lc20Mae_rmggac : ErrObs mA := errObs 9 lc20 maeLC .rmggac paper 30
def bmMae_scan : ErrObs gpa1 := errObs 10 solids41 maeBM .scan srcMejia2020 75
def bmMae_mggac : ErrObs gpa1 := errObs 11 solids41 maeBM .mggac paper 115
def bmMae_rmggac : ErrObs gpa1 := errObs 12 solids41 maeBM .rmggac paper 85
def bmMare_scan : ErrObs pct2 := errObs 13 solids41 mareBM .scan srcMejia2020 630
def bmMare_mggac : ErrObs pct2 := errObs 14 solids41 mareBM .mggac paper 1120
def bmMare_rmggac : ErrObs pct2 := errObs 15 solids41 mareBM .rmggac paper 880
def bm20Mae_scan : ErrObs gpa1 := errObs 16 bm20 maeBM .scan srcMejia2020 42
def bm20Mae_mggac : ErrObs gpa1 := errObs 17 bm20 maeBM .mggac srcPatra2019rel 100
def bm20Mae_rmggac : ErrObs gpa1 := errObs 18 bm20 maeBM .rmggac paper 46
def cohMae_scan : ErrObs evAt2 := errObs 19 solids41 maeCOH .scan srcMejia2020 19
def cohMae_mggac : ErrObs evAt2 := errObs 20 solids41 maeCOH .mggac paper 36
def cohMae_rmggac : ErrObs evAt2 := errObs 21 solids41 maeCOH .rmggac paper 30
def cohMare_scan : ErrObs pct2 := errObs 22 solids41 mareCOH .scan srcMejia2020 480
def cohMare_mggac : ErrObs pct2 := errObs 23 solids41 mareCOH .mggac paper 929
def cohMare_rmggac : ErrObs pct2 := errObs 24 solids41 mareCOH .rmggac paper 811
def coh20Mae_scan : ErrObs evAt2 := errObs 25 coh20 maeCOH .scan srcMejia2020 11
def coh20Mae_mggac : ErrObs evAt2 := errObs 26 coh20 maeCOH .mggac srcPatra2019rel 38
def coh20Mae_rmggac : ErrObs evAt2 := errObs 27 coh20 maeCOH .rmggac paper 27
def gapMae_scan : ErrObs ev1 := errObs 28 gap40 maeGap .scan srcMejia2020 11
def gapMae_mggac : ErrObs ev1 := errObs 29 gap40 maeGap .mggac paper 8
def gapMae_rmggac : ErrObs ev1 := errObs 30 gap40 maeGap .rmggac paper 5
def gapMare_scan : ErrObs pct2 := errObs 31 gap40 mareGap .scan srcMejia2020 3920
def gapMare_mggac : ErrObs pct2 := errObs 32 gap40 mareGap .mggac paper 4060
def gapMare_rmggac : ErrObs pct2 := errObs 33 gap40 mareGap .rmggac paper 4330
def sbgMare_scan : ErrObs pct2 := errObs 34 sbg31 mareGap .scan srcMejia2020 3810
def sbgMare_mggac : ErrObs pct2 := errObs 35 sbg31 mareGap .mggac srcPatra2019rel 4070
def sbgMare_rmggac : ErrObs pct2 := errObs 36 sbg31 mareGap .rmggac paper 4260
-- surface-energy MAE, reading A: J/m^2 (the caption's unit)
def surfMaeJ_scan : ErrObs jm2 := errObs 37 surf111 maeOther .scan srcPatra2019rel 48
def surfMaeJ_mggac : ErrObs jm2 := errObs 38 surf111 maeOther .mggac srcPatra2019rel 21
def surfMaeJ_rmggac : ErrObs jm2 := errObs 39 surf111 maeOther .rmggac paper 27
-- surface-energy MAE, reading B: eV (the table row label)
def surfMaeEV_scan : ErrObs ev2 := errObs 40 surf111 maeOther .scan srcPatra2019rel 48
def surfMaeEV_mggac : ErrObs ev2 := errObs 41 surf111 maeOther .mggac srcPatra2019rel 21
def surfMaeEV_rmggac : ErrObs ev2 := errObs 42 surf111 maeOther .rmggac paper 27
def surfMare_scan : ErrObs pct2 := errObs 43 surf111 mareOther .scan srcPatra2019rel 2280
def surfMare_mggac : ErrObs pct2 := errObs 44 surf111 mareOther .mggac srcPatra2019rel 1050
def surfMare_rmggac : ErrObs pct2 := errObs 45 surf111 mareOther .rmggac paper 1220
-- adsorption-energy MAE, reading A: eV (the caption's unit)
def adsMaeEV_scan : ErrObs ev2 := errObs 46 ads111 maeOther .scan srcPatra2019rel 51
def adsMaeEV_mggac : ErrObs ev2 := errObs 47 ads111 maeOther .mggac srcPatra2019rel 28
def adsMaeEV_rmggac : ErrObs ev2 := errObs 48 ads111 maeOther .rmggac paper 31
-- adsorption-energy MAE, reading B: J/m^2 (the table row label)
def adsMaeJ_scan : ErrObs jm2 := errObs 49 ads111 maeOther .scan srcPatra2019rel 51
def adsMaeJ_mggac : ErrObs jm2 := errObs 50 ads111 maeOther .mggac srcPatra2019rel 28
def adsMaeJ_rmggac : ErrObs jm2 := errObs 51 ads111 maeOther .rmggac paper 31
def adsMare_scan : ErrObs pct2 := errObs 52 ads111 mareOther .scan srcPatra2019rel 4210
def adsMare_mggac : ErrObs pct2 := errObs 53 ads111 mareOther .mggac srcPatra2019rel 2370
def adsMare_rmggac : ErrObs pct2 := errObs 54 ads111 mareOther .rmggac paper 2430

/-! ## Literature error statistics quoted in the section -/

abbrev CitedErrObs (u : Organum.U) :=
  Organum.Obs W3b.BandGapDataset W3b.ErrorStatistic Borlido2020.Xc Hasnip2014.Method u

def citedObs {u : Organum.U} (n : Nat) (d : W3b.BandGapDataset) (p : W3b.ErrorStatistic)
    (x : Borlido2020.Xc) (src : Organum.Source) (v : Int) : CitedErrObs u :=
  { id := ⟨n⟩, subject := d, property := p, conditions := x, method := ks, value := ⟨v⟩,
    source := src, kind := .summary, derivedFrom := [] }

def lc20Mae_revtpss : CitedErrObs mA := citedObs 55 lc20 maeLC .revTpss srcSun2011 32
def lc20Mae_tm : CitedErrObs mA := citedObs 56 lc20 maeLC .tm srcJana2019 32
def bm20Mae_pbesol : CitedErrObs gpa1 := citedObs 57 bm20 maeBM .pbeSol srcSun2011 62
def bm20Mae_revtpss : CitedErrObs gpa1 := citedObs 58 bm20 maeBM .revTpss srcSun2011 87
def bm20Mae_tm : CitedErrObs gpa1 := citedObs 59 bm20 maeBM .tm srcJana2019 42
def coh20Mae_pbesol : CitedErrObs evAt2 := citedObs 60 coh20 maeCOH .pbeSol srcSun2011 25
def coh20Mae_tm : CitedErrObs evAt2 := citedObs 61 coh20 maeCOH .tm srcJana2019 28

/-! ## Set sizes -/

abbrev CountObs :=
  Organum.Obs W3b.BandGapDataset W3b.MaterialCount PUnit PUnit one

def countObs (n : Nat) (d : W3b.BandGapDataset) (v : Int)
    (from_ : List Organum.ObsId := []) : CountObs :=
  { id := ⟨n⟩, subject := d, property := ⟨.material⟩, conditions := PUnit.unit,
    method := PUnit.unit, value := ⟨v⟩, source := paper, kind := .summary,
    derivedFrom := from_ }

def count_solids41 : CountObs := countObs 62 solids41 41
def count_gap40 : CountObs := countObs 63 gap40 40 [⟨64⟩, ⟨65⟩]
def count_sbg31 : CountObs := countObs 64 sbg31 31
def count_extra9 : CountObs := countObs 65 extra9 9
def count_surf : CountObs := countObs 66 surf111 5

/-! ## Cs lattice constant: every functional overestimates it (relative error above 0 %) -/

abbrev CsObs :=
  Organum.Obs Jana2021.Solid2021 W3b.PredictionError Jana2021.Conditions2021 Hasnip2014.Method pct0

def csObs (n : Nat) (x : Jana2021.MetaXc2021) : CsObs :=
  { id := ⟨n⟩, subject := Jana2021.bulkS "Cs", property := ⟨.signed⟩, conditions := ⟨x⟩,
    method := ks, value := ⟨0⟩, source := paper, kind := .summary, derivedFrom := [],
    extent := .above }

def cs_scan : CsObs := csObs 67 .scan
def cs_mggac : CsObs := csObs 68 .mggac
def cs_rmggac : CsObs := csObs 69 .rmggac

/-! ## Band gaps -/

abbrev GapObs :=
  Organum.Obs Jana2021.Solid2021 Borlido2020.GeneralizedKohnShamGap GapConditions
    Hasnip2014.Method ev2

def gapObs (n : Nat) (s : Jana2021.Solid2021) (c : GapConditions) (v : Int)
    (e : Organum.Extent ev2 := .exact) : GapObs :=
  { id := ⟨n⟩, subject := s, property := ⟨⟩, conditions := c, method := ks, value := ⟨v⟩,
    source := paper, kind := .simulation, derivedFrom := [], extent := e }

abbrev ExpGapObs :=
  Organum.Obs Jana2021.Solid2021 W3c.ExperimentalBandGap W3c.ExperimentalConditions2
    W3b.ExperimentalMeasurement ev2

def expObs (n : Nat) (s : Jana2021.Solid2021) (src : Organum.Source) (v : Int)
    (k : Organum.Kind := .measurement) : ExpGapObs :=
  { id := ⟨n⟩, subject := s, property := ⟨⟩, conditions := ⟨⟩,
    method := ⟨.unspecified, none⟩, value := ⟨v⟩, source := src, kind := k, derivedFrom := [] }

def setC (x : Jana2021.MetaXc2021) : GapConditions := ⟨x, .experimental, none⟩
def bulkC (x : Jana2021.MetaXc2021) : GapConditions := ⟨x, .rpaCited, some true⟩
def monoC (x : Jana2021.MetaXc2021) : GapConditions := ⟨x, .pbeOptimized, some true⟩

-- InSb (40-solid set, experimental lattice constants)
def insb_rmggac : GapObs := gapObs 70 (Jana2021.bulkS "InSb") (setC .rmggac) 134
def insb_scan : GapObs := gapObs 71 (Jana2021.bulkS "InSb") (setC .scan) 0
def insb_mggac : GapObs := gapObs 72 (Jana2021.bulkS "InSb") (setC .mggac) 0 .above
def insb_exp : ExpGapObs := expObs 73 (Jana2021.bulkS "InSb") paper 24 .copy

-- Table ta3, bulk TMDC: experiment (via Patra 2019, Table III)
def bx_HfS2 : ExpGapObs := expObs 74 (Jana2021.bulkS "HfS2") srcPatra2019eff 196
def bx_HfSe2 : ExpGapObs := expObs 75 (Jana2021.bulkS "HfSe2") srcPatra2019eff 113
def bx_MoS2 : ExpGapObs := expObs 76 (Jana2021.bulkS "MoS2") srcPatra2019eff 129
def bx_MoSe2 : ExpGapObs := expObs 77 (Jana2021.bulkS "MoSe2") srcPatra2019eff 110
def bx_WS2 : ExpGapObs := expObs 78 (Jana2021.bulkS "WS2") srcPatra2019eff 135
def bx_WSe2 : ExpGapObs := expObs 79 (Jana2021.bulkS "WSe2") srcPatra2019eff 120
def bx_ZrS2 : ExpGapObs := expObs 80 (Jana2021.bulkS "ZrS2") srcPatra2019eff 168
def bx_ZrSe2 : ExpGapObs := expObs 81 (Jana2021.bulkS "ZrSe2") srcPatra2019eff 120
-- bulk TMDC, SCAN
def bs_HfS2 : GapObs := gapObs 82 (Jana2021.bulkS "HfS2") (bulkC .scan) 129
def bs_HfSe2 : GapObs := gapObs 83 (Jana2021.bulkS "HfSe2") (bulkC .scan) 68
def bs_MoS2 : GapObs := gapObs 84 (Jana2021.bulkS "MoS2") (bulkC .scan) 101
def bs_MoSe2 : GapObs := gapObs 85 (Jana2021.bulkS "MoSe2") (bulkC .scan) 96
def bs_WS2 : GapObs := gapObs 86 (Jana2021.bulkS "WS2") (bulkC .scan) 118
def bs_WSe2 : GapObs := gapObs 87 (Jana2021.bulkS "WSe2") (bulkC .scan) 111
def bs_ZrS2 : GapObs := gapObs 88 (Jana2021.bulkS "ZrS2") (bulkC .scan) 112
def bs_ZrSe2 : GapObs := gapObs 89 (Jana2021.bulkS "ZrSe2") (bulkC .scan) 51
-- bulk TMDC, MGGAC
def bm_HfS2 : GapObs := gapObs 90 (Jana2021.bulkS "HfS2") (bulkC .mggac) 151
def bm_HfSe2 : GapObs := gapObs 91 (Jana2021.bulkS "HfSe2") (bulkC .mggac) 92
def bm_MoS2 : GapObs := gapObs 92 (Jana2021.bulkS "MoS2") (bulkC .mggac) 108
def bm_MoSe2 : GapObs := gapObs 93 (Jana2021.bulkS "MoSe2") (bulkC .mggac) 103
def bm_WS2 : GapObs := gapObs 94 (Jana2021.bulkS "WS2") (bulkC .mggac) 116
def bm_WSe2 : GapObs := gapObs 95 (Jana2021.bulkS "WSe2") (bulkC .mggac) 109
def bm_ZrS2 : GapObs := gapObs 96 (Jana2021.bulkS "ZrS2") (bulkC .mggac) 138
def bm_ZrSe2 : GapObs := gapObs 97 (Jana2021.bulkS "ZrSe2") (bulkC .mggac) 80
-- bulk TMDC, rMGGAC
def br_HfS2 : GapObs := gapObs 98 (Jana2021.bulkS "HfS2") (bulkC .rmggac) 150
def br_HfSe2 : GapObs := gapObs 99 (Jana2021.bulkS "HfSe2") (bulkC .rmggac) 90
def br_MoS2 : GapObs := gapObs 100 (Jana2021.bulkS "MoS2") (bulkC .rmggac) 106
def br_MoSe2 : GapObs := gapObs 101 (Jana2021.bulkS "MoSe2") (bulkC .rmggac) 102
def br_WS2 : GapObs := gapObs 102 (Jana2021.bulkS "WS2") (bulkC .rmggac) 114
def br_WSe2 : GapObs := gapObs 103 (Jana2021.bulkS "WSe2") (bulkC .rmggac) 108
def br_ZrS2 : GapObs := gapObs 104 (Jana2021.bulkS "ZrS2") (bulkC .rmggac) 136
def br_ZrSe2 : GapObs := gapObs 105 (Jana2021.bulkS "ZrSe2") (bulkC .rmggac) 76
-- monolayers, experiment (cited)
def mx_hBN_okada : ExpGapObs := expObs 106 (Jana2021.monoS "h-BN") srcOkada2000 580
def mx_hBN_paleari : ExpGapObs := expObs 107 (Jana2021.monoS "h-BN") srcPaleari2018 600
def mx_MoS2_eknapakul : ExpGapObs := expObs 108 (Jana2021.monoS "MoS2") srcEknapakul2014 186
def mx_MoS2_jena : ExpGapObs := expObs 109 (Jana2021.monoS "MoS2") srcJena2007 180
def mx_MoS2_ugeda : ExpGapObs := expObs 110 (Jana2021.monoS "MoS2") srcUgeda2014 216
def mx_MoSe2_choi : ExpGapObs := expObs 111 (Jana2021.monoS "MoSe2") srcChoi2017 154
def mx_MoSe2_zhang : ExpGapObs := expObs 112 (Jana2021.monoS "MoSe2") srcZhang2014 158
def mx_MoSe2_tongay : ExpGapObs := expObs 113 (Jana2021.monoS "MoSe2") srcTongay2012 155
def mx_MoTe2_ruppert : ExpGapObs := expObs 114 (Jana2021.monoS "MoTe2") srcRuppert2014 110
def mx_MoTe2_lezama15 : ExpGapObs := expObs 115 (Jana2021.monoS "MoTe2") srcLezama2015 110
def mx_MoTe2_lezama14 : ExpGapObs := expObs 116 (Jana2021.monoS "MoTe2") srcLezama2014 102
def mx_WS2_amin : ExpGapObs := expObs 117 (Jana2021.monoS "WS2") srcAmin2014 158
def mx_WS2_zhang : ExpGapObs := expObs 118 (Jana2021.monoS "WS2") srcZhang2019 157
def mx_WSe2_hsu : ExpGapObs := expObs 119 (Jana2021.monoS "WSe2") srcHsu2017 166
def mx_WSe2_blundo : ExpGapObs := expObs 120 (Jana2021.monoS "WSe2") srcBlundo2020 166
def mx_WTe2_dixit : ExpGapObs := expObs 121 (Jana2021.monoS "WTe2") srcDixit2018 144
def mx_BP_huisheng : ExpGapObs := expObs 122 (Jana2021.monoS "BP") srcHuisheng2020 112
-- monolayers, SCAN
def ms_hBN : GapObs := gapObs 123 (Jana2021.monoS "h-BN") (monoC .scan) 480
def ms_MoS2 : GapObs := gapObs 124 (Jana2021.monoS "MoS2") (monoC .scan) 183
def ms_MoSe2 : GapObs := gapObs 125 (Jana2021.monoS "MoSe2") (monoC .scan) 153
def ms_MoTe2 : GapObs := gapObs 126 (Jana2021.monoS "MoTe2") (monoC .scan) 112
def ms_WS2 : GapObs := gapObs 127 (Jana2021.monoS "WS2") (monoC .scan) 171
def ms_WSe2 : GapObs := gapObs 128 (Jana2021.monoS "WSe2") (monoC .scan) 141
def ms_WTe2 : GapObs := gapObs 129 (Jana2021.monoS "WTe2") (monoC .scan) 73
def ms_BP : GapObs := gapObs 130 (Jana2021.monoS "BP") (monoC .scan) 119
-- monolayers, MGGAC
def mm_hBN : GapObs := gapObs 131 (Jana2021.monoS "h-BN") (monoC .mggac) 539
def mm_MoS2 : GapObs := gapObs 132 (Jana2021.monoS "MoS2") (monoC .mggac) 178
def mm_MoSe2 : GapObs := gapObs 133 (Jana2021.monoS "MoSe2") (monoC .mggac) 148
def mm_MoTe2 : GapObs := gapObs 134 (Jana2021.monoS "MoTe2") (monoC .mggac) 108
def mm_WS2 : GapObs := gapObs 135 (Jana2021.monoS "WS2") (monoC .mggac) 185
def mm_WSe2 : GapObs := gapObs 136 (Jana2021.monoS "WSe2") (monoC .mggac) 151
def mm_WTe2 : GapObs := gapObs 137 (Jana2021.monoS "WTe2") (monoC .mggac) 79
def mm_BP : GapObs := gapObs 138 (Jana2021.monoS "BP") (monoC .mggac) 153
-- monolayers, rMGGAC
def mr_hBN : GapObs := gapObs 139 (Jana2021.monoS "h-BN") (monoC .rmggac) 533
def mr_MoS2 : GapObs := gapObs 140 (Jana2021.monoS "MoS2") (monoC .rmggac) 180
def mr_MoSe2 : GapObs := gapObs 141 (Jana2021.monoS "MoSe2") (monoC .rmggac) 149
def mr_MoTe2 : GapObs := gapObs 142 (Jana2021.monoS "MoTe2") (monoC .rmggac) 109
def mr_WS2 : GapObs := gapObs 143 (Jana2021.monoS "WS2") (monoC .rmggac) 187
def mr_WSe2 : GapObs := gapObs 144 (Jana2021.monoS "WSe2") (monoC .rmggac) 153
def mr_WTe2 : GapObs := gapObs 145 (Jana2021.monoS "WTe2") (monoC .rmggac) 81
def mr_BP : GapObs := gapObs 146 (Jana2021.monoS "BP") (monoC .rmggac) 139

/-! ## Relations and claims -/

/-- The 40-solid band-gap set is the 31 SBG31 solids plus 9 further solids (derived count). -/
theorem gap40_is_31_plus_9 :
    count_gap40.value.v = count_sbg31.value.v + count_extra9.value.v := by decide

/-- Claim: rMGGAC improves the LC41 MAE over MGGAC. -/
theorem lc41_rmggac_improves_on_mggac : lcMae_rmggac.value.v < lcMae_mggac.value.v := by decide
/-- Claim: rMGGAC is close to SCAN on LC41 (the two recorded MAEs are equal). -/
theorem lc41_rmggac_equals_scan : lcMae_rmggac.value.v = lcMae_scan.value.v := by decide
/-- The two cited LC20 MAEs (revTPSS, TM) are the same value. -/
theorem lc20_revtpss_eq_tm : lc20Mae_revtpss.value.v = lc20Mae_tm.value.v := by decide

/-- Claim: rMGGAC improves the BM41 MAE over MGGAC. -/
theorem bm41_rmggac_improves : bmMae_rmggac.value.v < bmMae_mggac.value.v := by decide
/-- SCAN has the lower BM41 MAE than rMGGAC. -/
theorem bm41_scan_lower : bmMae_scan.value.v < bmMae_rmggac.value.v := by decide
/-- Claim: on BM20 rMGGAC is better than PBEsol and revTPSS. -/
theorem bm20_rmggac_better_than_pbesol_revtpss :
    bm20Mae_rmggac.value.v < bm20Mae_pbesol.value.v ∧
      bm20Mae_rmggac.value.v < bm20Mae_revtpss.value.v := by decide
/-- Claim "comparable to TM" on BM20, within a tolerance the paper does not give (left open). -/
def bm20_comparable_to_tm (tol : Int) : Prop :=
  bm20Mae_rmggac.value.v ≤ bm20Mae_tm.value.v + tol
/-- TM's cited BM20 MAE is strictly lower than rMGGAC's. -/
theorem bm20_tm_lower : bm20Mae_tm.value.v < bm20Mae_rmggac.value.v := by decide

/-- Claim: rMGGAC improves the COH41 MAE over MGGAC, and SCAN is better than rMGGAC. -/
theorem coh41_order :
    cohMae_rmggac.value.v < cohMae_mggac.value.v ∧
      cohMae_scan.value.v < cohMae_rmggac.value.v := by decide
/-- Claim "rMGGAC COH20 close to PBEsol and TM", with the tolerance (hundredths of eV/atom) as
a parameter; the paper gives none. -/
def coh20_close (tol : Nat) : Prop :=
  Organum.absDiff coh20Mae_rmggac.value.v coh20Mae_pbesol.value.v ≤ tol ∧
    Organum.absDiff coh20Mae_rmggac.value.v coh20Mae_tm.value.v ≤ tol
theorem coh20_close_within_002 : coh20_close 2 := by
  unfold coh20_close
  decide

/-- Claim: MGGAC and rMGGAC have a band-gap MARE worse than SCAN. -/
theorem gap_mare_worse_than_scan :
    gapMare_scan.value.v < gapMare_mggac.value.v ∧
      gapMare_scan.value.v < gapMare_rmggac.value.v := by decide

/-- Claim: the rMGGAC InSb gap is larger than the experimental value. -/
theorem insb_rmggac_overestimates : insb_exp.value.v < insb_rmggac.value.v := by decide

/-- Claim: without vdW corrections MGGAC and rMGGAC are better than SCAN for surface and
adsorption energies (holds in both unit readings, which share the numbers). -/
theorem surface_ads_better_than_scan :
    surfMaeJ_mggac.value.v < surfMaeJ_scan.value.v ∧
      surfMaeJ_rmggac.value.v < surfMaeJ_scan.value.v ∧
      adsMaeEV_mggac.value.v < adsMaeEV_scan.value.v ∧
      adsMaeEV_rmggac.value.v < adsMaeEV_scan.value.v := by decide

/-- The paper's Table ta3 claim "in all the cases MGGAC and rMGGAC predict the band gaps better
than SCAN" fails for bulk WS2 (rMGGAC error 0.21 eV against SCAN's 0.17 eV). -/
theorem bulk_WS2_rmggac_not_better :
    ¬ (Organum.absDiff br_WS2.value.v bx_WS2.value.v <
        Organum.absDiff bs_WS2.value.v bx_WS2.value.v) := by decide
/-- It also fails for bulk WSe2. -/
theorem bulk_WSe2_rmggac_not_better :
    ¬ (Organum.absDiff br_WSe2.value.v bx_WSe2.value.v <
        Organum.absDiff bs_WSe2.value.v bx_WSe2.value.v) := by decide
/-- Monolayer h-BN: rMGGAC is closer to Okada's experimental gap than SCAN. -/
theorem mono_hBN_rmggac_better :
    Organum.absDiff mr_hBN.value.v mx_hBN_okada.value.v <
      Organum.absDiff ms_hBN.value.v mx_hBN_okada.value.v := by decide

/-- The same value (1.10 eV, MoTe2 monolayer) reported by two cited sources. -/
theorem MoTe2_two_sources_agree :
    mx_MoTe2_ruppert.value.v = mx_MoTe2_lezama15.value.v := by decide
/-- The same value (1.66 eV, WSe2 monolayer) reported by two cited sources. -/
theorem WSe2_two_sources_agree : mx_WSe2_hsu.value.v = mx_WSe2_blundo.value.v := by decide

end Jana2021Solids
```

</details>

<details><summary>P1-pt: Transition pressure and structural stability</summary>

```lean
import Reading.All6a

/-!
# arXiv 2104.10991, Sec. "Transition pressure and structural stability"

Table IV (phase-transition pressures of eight solids: experiment, SCAN, MGGAC, rMGGAC) and the
two SCAN energy orderings the text reports for FeS2 and TiO2.

The experimental and SCAN columns are taken from Ref. (Sengupta et al. 2018) "and all references
therein". Their source is that cited work. The MGGAC and rMGGAC columns are this paper's
calculations, with the SCAN temperature corrections added.
-/

open Organum

namespace Jana2021PT

/-! ### Sources -/

/-- This paper, arXiv:2104.10991 (the library's number for it). -/
def paper : Source := Jana2021.paperSource

/-- Sengupta, Bates, Ruzsinszky, PRB 97, 235136 (2018), the source of the Expt. and SCAN columns. -/
def sengupta2018 : Source := ⟨2018235136⟩

/-- Patra, Jana, Constantin, Samal, J. Phys. Chem. C (2021) ("mggac_study"), cited for the
SCAN energy orderings of FeS2 and TiO2. -/
def patra2021 : Source := ⟨2021000001⟩

def sources : List SourceEntry :=
  [ ⟨paper, "Jana2021", "arXiv:2104.10991"⟩,
    ⟨sengupta2018, "Sengupta2018", "doi:10.1103/PhysRevB.97.235136"⟩,
    ⟨patra2021, "Patra2021", "J. Phys. Chem. C (2021), accepted; cited as mggac_study"⟩ ]

/-! ### New words -/

/-- **Conditions of a computed transition pressure.** The named functional, and whether SCAN
temperature corrections were added to the ground-state result. `none` means the paper does not
say.
New because: `Jana2021.Conditions2021` names only the functional. It cannot say that the
MGGAC and rMGGAC pressures carry SCAN's temperature correction. -/
structure PtConditions where
  /-- the named functional -/
  xc : Jana2021.MetaXc2021
  /-- SCAN temperature corrections added to the ground-state result (`none`: not stated) -/
  scanTemperatureCorrection : Option Bool
  deriving DecidableEq, Repr

instance : Organum.Conditions PtConditions := ⟨⟩

/-- **Lowest-energy polymorph.** The property "the named phase is the most stable (lowest energy)
of the polymorphs of the subject compound, as a calculation predicts it". The value is `1` when
the source reports the phase as lowest.
New because: `W3b.PhaseEnergyDifference` is a difference between two named phases. The paper
here states which phase is lowest and gives no energy difference. `W3c.EnergyOrderingCorrect` is
a claim about whole orderings, not a reported category. -/
structure LowestEnergyPolymorph where
  /-- the phase's name, e.g. "marcasite" -/
  phase : String
  deriving DecidableEq, Repr

instance : Organum.Property LowestEnergyPolymorph := ⟨⟩

/-! ### Record types -/

/-- Tenths of a gigapascal: 12.0 GPa is 120. -/
abbrev gpa1 : U := Jana2021.gigapascal (-1)

/-- The DFT (generalized) Kohn-Sham calculation. -/
def ks : Hasnip2014.Method := Hasnip2014.Method.dft Capelle2006.DftMethod.kohnSham

abbrev CalcPt :=
  Obs Jana2021.Solid2021 Jana2021.PhaseTransitionPressure PtConditions Hasnip2014.Method gpa1

/-- Experimental pressure: conditions and technique are not stated, so both slots are empty. -/
abbrev ExptPt :=
  Obs Jana2021.Solid2021 Jana2021.PhaseTransitionPressure PUnit PUnit gpa1

abbrev OrderObs :=
  Obs Jana2021.Solid2021 LowestEnergyPolymorph Jana2021.Conditions2021 Hasnip2014.Method
    (W3c.Dimensionless 0)

def expt (n : Nat) (s : String) (v : Int) : ExptPt :=
  { id := ⟨n⟩, subject := Jana2021.bulkS s, property := ⟨⟩, conditions := (), method := (),
    value := ⟨v⟩, source := sengupta2018, kind := .measurement, derivedFrom := [] }

def mkCalc (n : Nat) (s : String) (c : PtConditions) (src : Source) (v : Int) : CalcPt :=
  { id := ⟨n⟩, subject := Jana2021.bulkS s, property := ⟨⟩, conditions := c, method := ks,
    value := ⟨v⟩, source := src, kind := .simulation, derivedFrom := [] }

def cScan : PtConditions := ⟨.scan, none⟩
def cMggac : PtConditions := ⟨.mggac, some true⟩
def cRmggac : PtConditions := ⟨.rmggac, some true⟩

def scan (n : Nat) (s : String) (v : Int) : CalcPt := mkCalc n s cScan sengupta2018 v
def mggac (n : Nat) (s : String) (v : Int) : CalcPt := mkCalc n s cMggac paper v
def rmggac (n : Nat) (s : String) (v : Int) : CalcPt := mkCalc n s cRmggac paper v

/-! ### Table IV records (GPa, in tenths) -/

def expt_Si := expt 1 "Si" 120
def expt_Ge := expt 2 "Ge" 106
def expt_SiC := expt 3 "SiC" 1000
def expt_GaAs := expt 4 "GaAs" 150
def expt_Pb := expt 5 "Pb" 140
def expt_C := expt 6 "C" 37
def expt_BN := expt 7 "BN" 50
def expt_SiO2 := expt 8 "SiO2" 75

def scan_Si := scan 9 "Si" 138
def scan_Ge := scan 10 "Ge" 104
def scan_SiC := scan 11 "SiC" 691
def scan_GaAs := scan 12 "GaAs" 161
def scan_Pb := scan 13 "Pb" 222
def scan_C := scan 14 "C" 83
def scan_BN := scan 15 "BN" 61
def scan_SiO2 := scan 16 "SiO2" 52

def mggac_Si := mggac 17 "Si" 202
def mggac_Ge := mggac 18 "Ge" 158
def mggac_SiC := mggac 19 "SiC" 692
def mggac_GaAs := mggac 20 "GaAs" 241
def mggac_Pb := mggac 21 "Pb" 137
def mggac_C := mggac 22 "C" 77
def mggac_BN := mggac 23 "BN" 44
def mggac_SiO2 := mggac 24 "SiO2" 20

def rmggac_Si := rmggac 25 "Si" 148
def rmggac_Ge := rmggac 26 "Ge" 137
def rmggac_SiC := rmggac 27 "SiC" 616
def rmggac_GaAs := rmggac 28 "GaAs" 229
def rmggac_Pb := rmggac 29 "Pb" 131
def rmggac_C := rmggac 30 "C" 65
def rmggac_BN := rmggac 31 "BN" 37
def rmggac_SiO2 := rmggac 32 "SiO2" 26

/-! ### Energy orderings reported in the text (SCAN, from cited work) -/

def order (n : Nat) (s ph : String) : OrderObs :=
  { id := ⟨n⟩, subject := Jana2021.bulkS s, property := ⟨ph⟩, conditions := ⟨.scan⟩,
    method := ks, value := ⟨1⟩, source := patra2021, kind := .simulation, derivedFrom := [] }

/-- SCAN predicts marcasite as the most stable FeS2 phase. -/
def scanLowest_FeS2 := order 33 "FeS2" "marcasite"
/-- SCAN predicts anatase as the most stable TiO2 phase. -/
def scanLowest_TiO2 := order 34 "TiO2" "anatase"

/-! ### Relations

Each solid is the subject of four records: one experimental and three computed. All four share
the property and the unit. The computed ones share the method `ks`. The MGGAC and rMGGAC
records share the SCAN temperature correction. -/

/-- One row of Table IV: Expt., SCAN, MGGAC, rMGGAC. -/
abbrev Row := ExptPt × CalcPt × CalcPt × CalcPt

def table : List Row :=
  [ (expt_Si, scan_Si, mggac_Si, rmggac_Si), (expt_Ge, scan_Ge, mggac_Ge, rmggac_Ge),
    (expt_SiC, scan_SiC, mggac_SiC, rmggac_SiC), (expt_GaAs, scan_GaAs, mggac_GaAs, rmggac_GaAs),
    (expt_Pb, scan_Pb, mggac_Pb, rmggac_Pb), (expt_C, scan_C, mggac_C, rmggac_C),
    (expt_BN, scan_BN, mggac_BN, rmggac_BN), (expt_SiO2, scan_SiO2, mggac_SiO2, rmggac_SiO2) ]

/-- Absolute deviation of a computed pressure from the experimental one, in tenths of a GPa. -/
def err (e : ExptPt) (c : CalcPt) : Nat := absDiff c.value.v e.value.v

def sumErr (f : Row → CalcPt) : Nat := (table.map fun r => err r.1 (f r)).sum

/-! ### Claims -/

/-- "MGGAC has the tendency of overestimating the phase transition pressure for Si and Ge." -/
def MggacOverestimatesSiGe : Prop :=
  expt_Si.value.v < mggac_Si.value.v ∧ expt_Ge.value.v < mggac_Ge.value.v

theorem mggacOverestimatesSiGe : MggacOverestimatesSiGe := by
  unfold MggacOverestimatesSiGe; decide

/-- "rMGGAC corrects this limitation": for Si and Ge, the rMGGAC pressure is closer to experiment
than the MGGAC one. -/
def RmggacCorrectsSiGe : Prop :=
  err expt_Si rmggac_Si < err expt_Si mggac_Si ∧ err expt_Ge rmggac_Ge < err expt_Ge mggac_Ge

theorem rmggacCorrectsSiGe : RmggacCorrectsSiGe := by
  unfold RmggacCorrectsSiGe; decide

/-- "Overall, SCAN performs better for all transition pressures", first reading: summed over the
eight solids, SCAN's absolute deviation is smaller than MGGAC's and rMGGAC's. -/
def ScanBestOverall : Prop :=
  sumErr (fun r => r.2.1) < sumErr (fun r => r.2.2.2) ∧
  sumErr (fun r => r.2.1) < sumErr (fun r => r.2.2.1)

theorem scanBestOverall : ScanBestOverall := by
  unfold ScanBestOverall; decide

/-- Second reading: for every solid separately, SCAN is at least as close to experiment as
rMGGAC. -/
def ScanBetterEachSolid : Prop :=
  table.all (fun r => decide (err r.1 r.2.1 ≤ err r.1 r.2.2.2)) = true

/-- The second reading fails: Pb and C are counterexamples. -/
theorem not_scanBetterEachSolid : ¬ ScanBetterEachSolid := by
  unfold ScanBetterEachSolid; decide

/-- The two SCAN ordering records name different compounds. -/
theorem order_subjects_differ : scanLowest_FeS2.subject ≠ scanLowest_TiO2.subject := by decide

end Jana2021PT
```

</details>

<details><summary>P1-thermo: General thermochemical assessment</summary>

```lean
import Reading.All6a

/-!
# Jana et al. 2021 (arXiv:2104.10991), "General thermochemical assessment"

This file records the table `tabthermo`: the mean absolute errors (MAE), in kcal/mol, of SCAN,
MGGAC and rMGGAC on 16 molecular benchmark sets, and the total MAE (TMAE) of each functional.
Values are stored in hundredths of a kcal/mol.

The rMGGAC values are computed in this paper. The table caption says the SCAN and MGGAC values
are taken from Patra et al. 2019 (PRB 100, 155140), so those records carry that paper as their
source.

Library words used:
* `W3b.BandGapDataset`: a named dataset with `role := .benchmark`. It is the subject.
* `W3b.ErrorStatistic` with kind `.absolute` and benchmarked quantity `.reactionEnergy`. It is
  the property.
* `Jana2021.Conditions2021`: the named functional. It fills the conditions slot.
* `Hasnip2014.Method`: the Kohn-Sham route. It fills the method slot.
* `W3c.KilocaloriePerMole`: the unit.

No new word is defined.
-/

namespace Jana2021Thermo

/-- Slot instances for the library words used here. They are named explicitly so they cannot
clash with any instance the library already has. -/
instance thermoSubjectInst : Organum.Subject W3b.BandGapDataset := ⟨⟩
instance thermoPropertyInst : Organum.Property W3b.ErrorStatistic := ⟨⟩

/-- Patra, Jana, Constantin, Samal, PRB 100, 155140 (2019), the MGGAC paper. The table takes its
SCAN and MGGAC values from this source. -/
def patra2019 : Organum.Source := ⟨1019155140⟩

def sources : List Organum.SourceEntry :=
  [⟨Jana2021.paperSource, "Jana2021 rMGGAC", "arXiv:2104.10991"⟩,
   ⟨patra2019, "Patra2019 MGGAC", "doi:10.1103/PhysRevB.100.155140"⟩]

/-- Hundredths of a kcal/mol. -/
abbrev kcal2 : Organum.U := W3c.KilocaloriePerMole (-2)

abbrev MaeObs : Type :=
  Organum.Obs W3b.BandGapDataset W3b.ErrorStatistic Jana2021.Conditions2021
    Hasnip2014.Method kcal2

/-- A benchmark set, named as in the table. Its size comes from the table footnotes. -/
def benchSet (n : String) (k : W3b.BandGapDataset.MemberKind) (sz : Option Nat) :
    W3b.BandGapDataset :=
  { name := n, kind := k, role := .benchmark, fidelities := [], order := .unspecified,
    size := sz, members := [] }

def maeProp : W3b.ErrorStatistic := ⟨.absolute, .reactionEnergy⟩

def ksMethod : Hasnip2014.Method := .dft .kohnSham

/-- One MAE cell of the table. rMGGAC values come from this paper. SCAN and MGGAC values come
from Patra 2019, as the caption states. -/
def mae (n : Nat) (s : W3b.BandGapDataset) (x : Jana2021.MetaXc2021) (v : Int) : MaeObs :=
  { id := ⟨n⟩, subject := s, property := maeProp, conditions := ⟨x⟩, method := ksMethod,
    value := ⟨v⟩,
    source := (match x with
      | .rmggac => Jana2021.paperSource
      | _ => patra2019),
    kind := .simulation, derivedFrom := [] }

/-! ### Benchmark sets -/

def ae6 := benchSet "AE6" .molecules (some 6)
def g2148 := benchSet "G2/148" .molecules (some 148)
def ea13 := benchSet "EA13" .molecules (some 13)
def ip13 := benchSet "IP13" .molecules (some 13)
def pa8 := benchSet "PA8" .molecules (some 8)
def dc9 := benchSet "DC9/12" .molecules (some 9)
def hc7 := benchSet "HC7" .reactions (some 7)
def bh76rc := benchSet "BH76RC" .reactions (some 30)
def htbh38 := benchSet "HTBH38" .reactions (some 38)
def nhtbh38 := benchSet "NHTBH38" .reactions (some 38)
def hb6 := benchSet "HB6" .molecules (some 6)
def di6 := benchSet "DI6" .molecules (some 6)
def pps5 := benchSet "PPS5" .molecules (some 5)
def ct7 := benchSet "CT7" .molecules (some 7)
def s22 := benchSet "S22" .molecules (some 22)
def water27 := benchSet "WATER27" .molecules (some 27)
/-- All 16 sets of the table together, the subject of the TMAE row. -/
def allSets := benchSet "MGT+BH+NCI (16 sets of tabthermo)" .mixed (some 16)

/-! ### Main group thermochemistry (MGT) -/

def ae6_scan : MaeObs := mae 1 ae6 .scan 343
def ae6_mggac : MaeObs := mae 2 ae6 .mggac 524
def ae6_rmggac : MaeObs := mae 3 ae6 .rmggac 464
def g2148_scan : MaeObs := mae 4 g2148 .scan 373
def g2148_mggac : MaeObs := mae 5 g2148 .mggac 438
def g2148_rmggac : MaeObs := mae 6 g2148 .rmggac 461
def ea13_scan : MaeObs := mae 7 ea13 .scan 322
def ea13_mggac : MaeObs := mae 8 ea13 .mggac 316
def ea13_rmggac : MaeObs := mae 9 ea13 .rmggac 414
def ip13_scan : MaeObs := mae 10 ip13 .scan 443
def ip13_mggac : MaeObs := mae 11 ip13 .mggac 804
def ip13_rmggac : MaeObs := mae 12 ip13 .rmggac 573
def pa8_scan : MaeObs := mae 13 pa8 .scan 141
def pa8_mggac : MaeObs := mae 14 pa8 .mggac 559
def pa8_rmggac : MaeObs := mae 15 pa8 .rmggac 274
def dc9_scan : MaeObs := mae 16 dc9 .scan 1113
def dc9_mggac : MaeObs := mae 17 dc9 .mggac 635
def dc9_rmggac : MaeObs := mae 18 dc9 .rmggac 1175
def hc7_scan : MaeObs := mae 19 hc7 .scan 651
def hc7_mggac : MaeObs := mae 20 hc7 .mggac 410
def hc7_rmggac : MaeObs := mae 21 hc7 .rmggac 663
def bh76rc_scan : MaeObs := mae 22 bh76rc .scan 232
def bh76rc_mggac : MaeObs := mae 23 bh76rc .mggac 251
def bh76rc_rmggac : MaeObs := mae 24 bh76rc .rmggac 263

/-! ### Barrier heights (BH) -/

def htbh38_scan : MaeObs := mae 25 htbh38 .scan 731
def htbh38_mggac : MaeObs := mae 26 htbh38 .mggac 286
def htbh38_rmggac : MaeObs := mae 27 htbh38 .rmggac 513
def nhtbh38_scan : MaeObs := mae 28 nhtbh38 .scan 788
def nhtbh38_mggac : MaeObs := mae 29 nhtbh38 .mggac 495
def nhtbh38_rmggac : MaeObs := mae 30 nhtbh38 .rmggac 529

/-! ### Non-covalent interactions (NCI) -/

def hb6_scan : MaeObs := mae 31 hb6 .scan 76
def hb6_mggac : MaeObs := mae 32 hb6 .mggac 87
def hb6_rmggac : MaeObs := mae 33 hb6 .rmggac 79
def di6_scan : MaeObs := mae 34 di6 .scan 53
def di6_mggac : MaeObs := mae 35 di6 .mggac 65
def di6_rmggac : MaeObs := mae 36 di6 .rmggac 61
def pps5_scan : MaeObs := mae 37 pps5 .scan 72
def pps5_mggac : MaeObs := mae 38 pps5 .mggac 67
def pps5_rmggac : MaeObs := mae 39 pps5 .rmggac 119
def ct7_scan : MaeObs := mae 40 ct7 .scan 299
def ct7_mggac : MaeObs := mae 41 ct7 .mggac 218
def ct7_rmggac : MaeObs := mae 42 ct7 .rmggac 160
def s22_scan : MaeObs := mae 43 s22 .scan 92
def s22_mggac : MaeObs := mae 44 s22 .mggac 120
def s22_rmggac : MaeObs := mae 45 s22 .rmggac 161
def water27_scan : MaeObs := mae 46 water27 .scan 799
def water27_mggac : MaeObs := mae 47 water27 .mggac 576
def water27_rmggac : MaeObs := mae 48 water27 .rmggac 472

/-! ### Rows and the TMAE summaries -/

def scanRow : List MaeObs :=
  [ae6_scan, g2148_scan, ea13_scan, ip13_scan, pa8_scan, dc9_scan, hc7_scan, bh76rc_scan,
   htbh38_scan, nhtbh38_scan, hb6_scan, di6_scan, pps5_scan, ct7_scan, s22_scan, water27_scan]
def mggacRow : List MaeObs :=
  [ae6_mggac, g2148_mggac, ea13_mggac, ip13_mggac, pa8_mggac, dc9_mggac, hc7_mggac,
   bh76rc_mggac, htbh38_mggac, nhtbh38_mggac, hb6_mggac, di6_mggac, pps5_mggac, ct7_mggac,
   s22_mggac, water27_mggac]
def rmggacRow : List MaeObs :=
  [ae6_rmggac, g2148_rmggac, ea13_rmggac, ip13_rmggac, pa8_rmggac, dc9_rmggac, hc7_rmggac,
   bh76rc_rmggac, htbh38_rmggac, nhtbh38_rmggac, hb6_rmggac, di6_rmggac, pps5_rmggac,
   ct7_rmggac, s22_rmggac, water27_rmggac]

/-- The TMAE row. It is read as a summary of the 16 MAEs of the same column. The arithmetic
supports this reading (see `tmae_*_consistent`), but the paper does not define TMAE. -/
def tmae (n : Nat) (x : Jana2021.MetaXc2021) (v : Int) (row : List MaeObs) : MaeObs :=
  { mae n allSets x v with kind := .summary, derivedFrom := row.map (·.id) }

def tmae_scan : MaeObs := tmae 49 .scan 408 scanRow
def tmae_mggac : MaeObs := tmae 50 .mggac 366 mggacRow
def tmae_rmggac : MaeObs := tmae 51 .rmggac 398 rmggacRow

/-! ### Relations -/

/-- The three columns are measured on the same benchmark sets: they share their subjects. -/
theorem shared_subject_ae6 : ae6_scan.subject = ae6_rmggac.subject ∧
    ae6_mggac.subject = ae6_rmggac.subject := ⟨rfl, rfl⟩
theorem shared_subject_water27 : water27_scan.subject = water27_rmggac.subject := rfl

/-- Each TMAE is a well-formed summary. -/
theorem tmae_wellFormed :
    tmae_scan.WellFormed ∧ tmae_mggac.WellFormed ∧ tmae_rmggac.WellFormed := by decide

/-- The sum of the values of a list of records, in hundredths of a kcal/mol. -/
def sumV (xs : List MaeObs) : Int := xs.foldl (fun s o => s + o.value.v) 0

/-- A total is consistent with being the mean of the rounded entries, allowing for rounding.
Each entry and the total are rounded to the nearest hundredth, so
`|n·T − Σ| ≤ n/2 + n/2 = n`. -/
abbrev MeanWithinRounding (t : MaeObs) (xs : List MaeObs) : Prop :=
  ((xs.length : Int) * t.value.v - sumV xs).natAbs ≤ xs.length

theorem tmae_scan_consistent : MeanWithinRounding tmae_scan scanRow := by decide
theorem tmae_mggac_consistent : MeanWithinRounding tmae_mggac mggacRow := by decide
theorem tmae_rmggac_consistent : MeanWithinRounding tmae_rmggac rmggacRow := by decide

/-! ### Claims of the text -/

/-- "rMGGAC improves over MGGAC for AE6, IP13 and PA8". -/
theorem rmggac_improves_ae6_ip13_pa8 :
    ae6_rmggac.value.v < ae6_mggac.value.v ∧ ip13_rmggac.value.v < ip13_mggac.value.v ∧
    pa8_rmggac.value.v < pa8_mggac.value.v := by decide

/-- "rMGGAC is worse than MGGAC for DC9". -/
theorem rmggac_worse_dc9 : dc9_mggac.value.v < dc9_rmggac.value.v := by decide

def mgtScan : List MaeObs := scanRow.take 8
def mgtMggac : List MaeObs := mggacRow.take 8
def mgtRmggac : List MaeObs := rmggacRow.take 8

/-- "for MGT ... [rMGGAC is] slightly worse than MGGAC", read as a larger summed MAE over the
eight MGT sets. -/
theorem rmggac_worse_than_mggac_mgt : sumV mgtMggac < sumV mgtRmggac := by decide

/-- "for MGT, rMGGAC performs quite similarly to SCAN". The paper gives no tolerance, so this is
stated with the tolerance as a parameter and left open. -/
def MgtSimilarToScan (tolHundredths : Nat) : Prop :=
  (sumV mgtRmggac - sumV mgtScan).natAbs ≤ tolHundredths

/-- "rMGGAC is considerably better than MGGAC for CT7 and WATER27". -/
theorem rmggac_better_ct7_water27 :
    ct7_rmggac.value.v < ct7_mggac.value.v ∧
    water27_rmggac.value.v < water27_mggac.value.v := by decide

/-- "for S22 and PPS5 test cases, SCAN and MGGAC perform better than rMGGAC". -/
theorem scan_mggac_better_s22_pps5 :
    s22_scan.value.v < s22_rmggac.value.v ∧ s22_mggac.value.v < s22_rmggac.value.v ∧
    pps5_scan.value.v < pps5_rmggac.value.v ∧ pps5_mggac.value.v < pps5_rmggac.value.v := by
  decide

end Jana2021Thermo
```

</details>

<details><summary>P2-2.1.1: 2.1.1.</summary>

```lean
import Reading.All6a

/-!
# Arora 2021 (arXiv:2103.17110), Sec. 2.1.1: neutral bright excitons in TMDCs

The g-factor records of the section.

The extracted text drops most minus signs: "close to 4", "g factor of 4", "0.44 to about 0.33",
"g factor of 9.4". Each g factor whose sign the text does not print is therefore recorded twice:
once with the printed sign (`…P`) and once with a minus sign (`…N`). The theorems `*_readings`
relate each pair. Values the text gives as "close to", "about" or "as low as" are recorded as the
number stated.
-/

namespace Arora2021Sec211

open Organum

/-! ## New words -/

/-- **Stated uncertainty.** The half-width of the `±` interval that a source states for one of its
other values, in that value's unit. The value it qualifies is named by `of`.
New because: `W3b.MaeUncertainty` is the spread of a model's mean absolute error over runs, and
`Wang2021.CorrectionUncertainty` is the regression uncertainty of a fitted energy correction.
`Organum.MeasuredFactor.uncertainty` belongs only to unit factors. No word names the `±` half-width
of an arbitrary reported value. -/
structure StatedUncertainty where
  /-- the observation whose `±` half-width this is -/
  of : ObsId
  deriving DecidableEq, Repr

/-- Which magnetic-moment term of a g factor is meant. -/
inductive GFactorTerm.Term where
  /-- the spin term -/
  | spin
  /-- the orbital (atomic-orbital) term -/
  | orbital
  /-- the valley (Berry-curvature, effective-mass) term -/
  | valley
  deriving DecidableEq, Repr

/-- **g-factor term.** The contribution of one term (spin, orbital or valley magnetic moment) to the
g factor of a band or exciton. It is dimensionless.
New because: `W3b.GFactor` is the total Landé g factor. `W3b.OrbitalMagneticMoment` is a moment in
J/T, not a dimensionless g contribution, and it covers only the orbital term. -/
structure GFactorTerm where
  /-- which term -/
  term : GFactorTerm.Term
  deriving DecidableEq, Repr

/-! ## Slot instances (repeated harmlessly if the library already gives them) -/

instance : Organum.Property StatedUncertainty := ⟨⟩
instance : Organum.Property GFactorTerm := ⟨⟩
instance : Organum.Subject W3b.CarrierState := ⟨⟩
instance : Organum.Property W3b.GFactor := ⟨⟩
instance : Organum.Property W3c.LowerConductionBandGFactor.Family := ⟨⟩
instance : Organum.Property W3b.DarkBrightSplitting := ⟨⟩
instance : Organum.Property W3b.OrbitalMagneticMoment := ⟨⟩
instance : Organum.Property W3c.ExcitonDetectability := ⟨⟩
instance : Organum.Conditions (W3b.ExperimentalConditions × Option W3b.Thickness) := ⟨⟩
instance : Organum.Conditions W3b.ZeroFieldConditions := ⟨⟩
instance : Organum.ObsMethod (List W3b.MagnetoOpticalMeasurement) := ⟨⟩
instance : Organum.ObsMethod W3b.ModelEstimate := ⟨⟩

/-! ## Sources -/

/-- This review. -/
def paper : Source := Arora2021.paperSource

/-- A reference cited by the review, by its number in the reference list. -/
def ref (n : Nat) : Source := ⟨2103171100000 + n⟩

/-- The source table. -/
def sources : List SourceEntry :=
  [ ⟨paper, "Arora 2021, Magnetooptics of layered 2D semiconductors", "https://doi.org/10.1063/5.0042683"⟩,
    ⟨ref 99, "Li et al. 2014", "Phys. Rev. Lett. 113, 266804 (2014)"⟩,
    ⟨ref 146, "Koperski et al. 2018", "2D Mater. 6, 015001 (2018)"⟩,
    ⟨ref 170, "Robert et al. 2017", "Phys. Rev. B 96, 155423 (2017)"⟩,
    ⟨ref 189, "Robert et al. 2021", "Phys. Rev. Lett. 126, 067403 (2021)"⟩,
    ⟨ref 201, "Cadiz et al. 2017", "Phys. Rev. X 7, 021026 (2017)"⟩ ]

/-! ## Slot types, units and the record builder -/

abbrev Cond : Type := W3b.ExperimentalConditions × Option W3b.Thickness
abbrev Meas : Type := List W3b.MagnetoOpticalMeasurement

/-- Hundredths of a pure number. -/
abbrev gU : U := W3c.Dimensionless (-2)

abbrev GObs : Type := Obs W3b.CarrierState W3b.GFactor Cond Meas gU
abbrev GModelObs : Type := Obs W3b.CarrierState W3b.GFactor Cond W3b.ModelEstimate gU
abbrev BandObs : Type := Obs W3b.CarrierState W3c.LowerConductionBandGFactor.Family Cond Meas gU
abbrev TermObs : Type := Obs W3b.CarrierState GFactorTerm Cond Meas gU
abbrev UncObs : Type := Obs W3b.CarrierState StatedUncertainty Cond Meas gU
abbrev MomObs : Type :=
  Obs W3b.CarrierState W3b.OrbitalMagneticMoment Cond W3b.ModelEstimate (W3c.BohrMagneton 0)
abbrev SplitObs : Type :=
  Obs W3b.CarrierState W3b.DarkBrightSplitting Cond Meas (W3c.MilliElectronVolt (-1))
abbrev DetObs : Type :=
  Obs W3b.CarrierState W3c.ExcitonDetectability W3b.ZeroFieldConditions Meas (W3c.Dimensionless 0)

def base : Nat := 2103171100000

/-- A record of this section. -/
def mk {σ π γ μ : Type} [Subject σ] [Property π] [Conditions γ] [ObsMethod μ] {u : U}
    (n : Nat) (s : σ) (p : π) (c : γ) (m : μ) (v : Int) (src : Source) (k : Kind)
    (d : List Nat := []) (e : Extent u := .exact) : Obs σ π γ μ u :=
  { id := ⟨base + n⟩, subject := s, property := p, conditions := c, method := m, value := ⟨v⟩,
    source := src, kind := k, derivedFrom := d.map (fun i => ⟨base + i⟩), extent := e }

/-! ## Slot values -/

def gOut : W3b.GFactor := ⟨.outOfPlane⟩
def gIn : W3b.GFactor := ⟨.inPlane⟩
def gAny : W3b.GFactor := ⟨.unspecified⟩

def cHeOut : Cond := (⟨some .outOfPlane, some .liquidHelium, none⟩, some (.layers 1))
def cOut : Cond := (⟨some .outOfPlane, none, none⟩, some (.layers 1))
def cHbn : Cond := (⟨none, none, some .hBNEncapsulated⟩, some (.layers 1))
def cMl : Cond := (⟨none, none, none⟩, some (.layers 1))
def cIn : Cond := (⟨some .inPlane, none, none⟩, some (.layers 1))
def cLowT : Cond := (⟨none, none, none⟩, none)
def cRoom : Cond := (⟨none, some .room, none⟩, none)

def mRTP : Meas := [.magnetoreflectance, .transmittance, .photoluminescence]
def mPL : Meas := [.photoluminescence]
def mNone : Meas := []

def sA : W3b.CarrierState := ⟨.hostClass "monolayer TMDC", .aExciton⟩
def sB : W3b.CarrierState := ⟨.hostClass "monolayer TMDC", .bExciton⟩
def sVbTop : W3b.CarrierState := ⟨.hostClass "monolayer TMDC, top valence band d orbitals", .hole⟩
def sMoSe2X0 : W3b.CarrierState := ⟨.material "MoSe2", .exciton⟩
def sMoSe2Xm : W3b.CarrierState := ⟨.material "MoSe2", .trion⟩
def sWS2X : W3b.CarrierState := ⟨.material "WS2", .exciton⟩
def sMoSe2X : W3b.CarrierState := ⟨.material "MoSe2", .exciton⟩
def sWS2e : W3b.CarrierState := ⟨.material "WS2", .electron⟩
def sMoSe2e : W3b.CarrierState := ⟨.material "MoSe2", .electron⟩
def sWSe2e : W3b.CarrierState := ⟨.material "WSe2", .electron⟩
def sWSe2h : W3b.CarrierState := ⟨.material "WSe2", .hole⟩
def sMoS2A : W3b.CarrierState := ⟨.material "MoS2", .aExciton⟩
def sGaAs : W3b.CarrierState := ⟨.quantumWell "GaAs", .electron⟩
def sLowLines : W3b.CarrierState :=
  ⟨.hostClass "WS2 and WSe2 monolayers: PL lines below the bright trions", .otherQuasiparticle⟩
def sWSe2Lines : W3b.CarrierState := ⟨.material "WSe2", .otherQuasiparticle⟩
def sDarkTmdc : W3b.CarrierState := ⟨.hostClass "monolayer TMDC", .darkExciton⟩
def sWSe2Dark : W3b.CarrierState := ⟨.material "WSe2", .darkExciton⟩
def sWSe2Gray : W3b.CarrierState := ⟨.material "WSe2", .grayExciton⟩
def sTmdcE : W3b.CarrierState := ⟨.hostClass "monolayer TMDC", .electron⟩

def pValley : GFactorTerm := ⟨.valley⟩
def pMom : W3b.OrbitalMagneticMoment := { magneticQuantumNumber := none }
def pDoublet : W3b.DarkBrightSplitting := ⟨.darkDoublet⟩
def unc (n : Nat) : StatedUncertainty := ⟨⟨base + n⟩⟩

/-! ## Records -/

-- Summary of many works: bright A and B exciton g factors "close to (−)4"
def aSumN : GObs := mk 1 sA gOut cHeOut mRTP (-400) paper .summary
def aSumP : GObs := mk 2 sA gOut cHeOut mRTP 400 paper .summary
def bSumN : GObs := mk 3 sB gOut cHeOut mRTP (-400) paper .summary
def bSumP : GObs := mk 4 sB gOut cHeOut mRTP 400 paper .summary

-- Fig. 3 (Ref. 99): MoSe2 neutral and charged exciton g "about (−)4"
def moSe2X0N : GObs := mk 5 sMoSe2X0 gOut cOut mPL (-400) (ref 99) .measurement
def moSe2X0P : GObs := mk 6 sMoSe2X0 gOut cOut mPL 400 (ref 99) .measurement
def moSe2XmN : GObs := mk 7 sMoSe2Xm gOut cOut mPL (-400) (ref 99) .measurement
def moSe2XmP : GObs := mk 8 sMoSe2Xm gOut cOut mPL 400 (ref 99) .measurement

-- Atomic picture: orbital moments ±2 μB, then exciton g (−)4
def momP : MomObs := mk 9 sVbTop pMom cMl .atomicPicture 2 paper .simulation
def momN : MomObs := mk 10 sVbTop pMom cMl .atomicPicture (-2) paper .simulation
def aAtomN : GModelObs := mk 11 sA gOut cMl .atomicPicture (-400) paper .simulation [9, 10]
def aAtomP : GModelObs := mk 12 sA gOut cMl .atomicPicture 400 paper .simulation [9, 10]
def bAtomN : GModelObs := mk 13 sB gOut cMl .atomicPicture (-400) paper .simulation [9, 10]
def bAtomP : GModelObs := mk 14 sB gOut cMl .atomicPicture 400 paper .simulation [9, 10]

-- Ref. 146: valley term g_v = 1.5 ± 0.5 for WS2 and MoSe2
def valWS2P : TermObs := mk 15 sWS2X pValley cMl mNone 150 (ref 146) .measurement
def valWS2N : TermObs := mk 16 sWS2X pValley cMl mNone (-150) (ref 146) .measurement
def valMoSe2P : TermObs := mk 17 sMoSe2X pValley cMl mNone 150 (ref 146) .measurement
def valMoSe2N : TermObs := mk 18 sMoSe2X pValley cMl mNone (-150) (ref 146) .measurement
def valWS2U : UncObs := mk 19 sWS2X (unc 15) cMl mNone 50 (ref 146) .measurement
def valMoSe2U : UncObs := mk 20 sMoSe2X (unc 17) cMl mNone 50 (ref 146) .measurement

-- Ref. 146: lower conduction band g of WS2 (1.08) and MoSe2 (1.84)
def cbWS2P : BandObs := mk 21 sWS2e .lowerConductionBand cMl mNone 108 (ref 146) .measurement
def cbWS2N : BandObs := mk 22 sWS2e .lowerConductionBand cMl mNone (-108) (ref 146) .measurement
def cbMoSe2P : BandObs := mk 23 sMoSe2e .lowerConductionBand cMl mNone 184 (ref 146) .measurement
def cbMoSe2N : BandObs := mk 24 sMoSe2e .lowerConductionBand cMl mNone (-184) (ref 146) .measurement

-- Ref. 189: hBN-encapsulated WSe2 band g factors
def wCbLowP : BandObs := mk 25 sWSe2e .lowerConductionBand cHbn mNone 86 (ref 189) .measurement
def wCbLowN : BandObs := mk 26 sWSe2e .lowerConductionBand cHbn mNone (-86) (ref 189) .measurement
def wCbLowU : UncObs := mk 27 sWSe2e (unc 25) cHbn mNone 10 (ref 189) .measurement
def wCbUpP : BandObs := mk 28 sWSe2e .upperConductionBand cHbn mNone 384 (ref 189) .measurement
def wCbUpN : BandObs := mk 29 sWSe2e .upperConductionBand cHbn mNone (-384) (ref 189) .measurement
def wCbUpU : UncObs := mk 30 sWSe2e (unc 28) cHbn mNone 10 (ref 189) .measurement
def wVbP : BandObs := mk 31 sWSe2h .valenceBand cHbn mNone 610 (ref 189) .measurement
def wVbN : BandObs := mk 32 sWSe2h .valenceBand cHbn mNone (-610) (ref 189) .measurement
def wVbU : UncObs := mk 33 sWSe2h (unc 31) cHbn mNone 10 (ref 189) .measurement

-- Ref. 201: hBN-encapsulated MoS2 A exciton g "as low as (−)1.7"
def moS2P : GObs := mk 34 sMoS2A gOut cHbn mNone 170 (ref 201) .measurement
def moS2N : GObs := mk 35 sMoS2A gOut cHbn mNone (-170) (ref 201) .measurement

-- Refs. 68, 135, 161: GaAs quantum-well electron g, low temperature and room temperature
def gaasLowP : GObs := mk 36 sGaAs gAny cLowT mNone 44 paper .summary
def gaasLowN : GObs := mk 37 sGaAs gAny cLowT mNone (-44) paper .summary
def gaasRoomP : GObs := mk 38 sGaAs gAny cRoom mNone 33 paper .summary
def gaasRoomN : GObs := mk 39 sGaAs gAny cRoom mNone (-33) paper .summary

-- Ref. 146: anomalous g factors of low-energy PL lines, from −4 to −13
def lowLines : GObs :=
  mk 40 sLowLines gAny cMl mPL (-1300) (ref 146) .measurement [] (Extent.range (⟨-400⟩ : Qty gU))

-- Ref. 146: predicted g factor of intravalley dark excitons, (−)8
def darkPredN : GModelObs := mk 41 sDarkTmdc gAny cMl .atomicPicture (-800) (ref 146) .simulation
def darkPredP : GModelObs := mk 42 sDarkTmdc gAny cMl .atomicPicture 800 (ref 146) .simulation

-- Many works: g factors of the identified WSe2 lines, from −6 to −13
def wse2Lines : GObs :=
  mk 43 sWSe2Lines gAny cMl mPL (-1300) paper .summary [] (Extent.range (⟨-600⟩ : Qty gU))

-- Fig. 5 (Ref. 170): WSe2 exchange splitting 0.6 meV, dark exciton g (−)9.4
def wse2Exch : SplitObs := mk 44 sWSe2Dark pDoublet cOut mPL 6 (ref 170) .measurement
def wse2DarkN : GObs := mk 45 sWSe2Dark gOut cOut mPL (-940) (ref 170) .measurement
def wse2DarkP : GObs := mk 46 sWSe2Dark gOut cOut mPL 940 (ref 170) .measurement

-- Fig. 6 (Refs. 182, 185): in-plane electronic g "about 2"
def eInP : GObs := mk 47 sTmdcE gIn cIn mNone 200 paper .summary
def eInN : GObs := mk 48 sTmdcE gIn cIn mNone (-200) paper .summary

-- Fig. 5 (Ref. 170): at 0 T only the gray exciton is visible (value 1 = the stated outcome holds)
def grayAt0 : DetObs :=
  mk 49 sWSe2Gray (⟨sWSe2Gray, .detected⟩ : W3c.ExcitonDetectability) ({} : W3b.ZeroFieldConditions)
    mPL 1 (ref 170) .measurement
def darkAt0 : DetObs :=
  mk 50 sWSe2Dark (⟨sWSe2Dark, .notDetected⟩ : W3c.ExcitonDetectability) ({} : W3b.ZeroFieldConditions)
    mPL 1 (ref 170) .measurement

/-! ## Relations: the two sign readings of one printed value -/

theorem aSum_readings : aSumN.value.v = - aSumP.value.v := by decide
theorem bSum_readings : bSumN.value.v = - bSumP.value.v := by decide
theorem moSe2X0_readings : moSe2X0N.value.v = - moSe2X0P.value.v := by decide
theorem moSe2Xm_readings : moSe2XmN.value.v = - moSe2XmP.value.v := by decide
theorem aAtom_readings : aAtomN.value.v = - aAtomP.value.v := by decide
theorem valWS2_readings : valWS2N.value.v = - valWS2P.value.v := by decide
theorem cbWS2_readings : cbWS2N.value.v = - cbWS2P.value.v := by decide
theorem wVb_readings : wVbN.value.v = - wVbP.value.v := by decide
theorem moS2_readings : moS2N.value.v = - moS2P.value.v := by decide
theorem gaasLow_readings : gaasLowN.value.v = - gaasLowP.value.v := by decide
theorem wse2Dark_readings : wse2DarkN.value.v = - wse2DarkP.value.v := by decide

/-! ## Derivation: the atomic-picture g magnitude is the difference of the ±2 μB moments -/

theorem aAtom_from_moments : aAtomP.value.v = 100 * (momP.value.v - momN.value.v) := by decide

/-! ## Claims over the records -/

/-- The atomic picture gives the value the bright-exciton summary reports. -/
theorem atomic_matches_bright : aAtomN.value.v = aSumN.value.v := by decide

/-- The hBN-encapsulated MoS2 value lies well below the usual magnitude of 4. -/
theorem moS2_below_usual : moS2P.value.v < aSumP.value.v := by decide

/-- The GaAs electron g factor differs between low and room temperature. -/
theorem gaas_temperature_dependent : gaasLowN.value.v ≠ gaasRoomN.value.v := by decide

/-- The valley term's stated interval, 1.5 ± 0.5, excludes zero. -/
theorem valley_term_nonzero : 0 < valWS2P.value.v - valWS2U.value.v := by decide

/-- The anomalous lines reach g factors more negative than the bright exciton's −4. -/
theorem anomalous_beyond_bright : lowLines.value.v < aSumN.value.v := by decide

/-- Under the negative reading, the atomic-picture dark-exciton prediction (−8) lies inside the
observed WSe2 range [−13, −6]. -/
theorem dark_prediction_in_observed_range :
    wse2Lines.value.v ≤ darkPredN.value.v ∧ darkPredN.value.v ≤ -600 := by decide

/-- Under the negative reading, the dark-exciton g of Ref. 170 (−9.4) lies inside the observed
range [−13, −6]. -/
theorem dark_wse2_in_observed_range :
    wse2Lines.value.v ≤ wse2DarkN.value.v ∧ wse2DarkN.value.v ≤ -600 := by decide

end Arora2021Sec211
```

</details>

<details><summary>P2-2.1.2: 2.1.2.</summary>

```lean
import Reading.All6a

/-!
# Arora 2021 (arXiv 2103.17110), Sec. 2.1.2: neutral dark excitons in TMDCs

Every record has the review as its source. The cited reference numbers are given in the JSON.
g factors are stored in hundredths, using `W3c.Dimensionless (-2)`.
-/

namespace Arora2021Dark

open Organum

/-! ### Slot instances for library words used here -/

instance : Organum.Subject W3b.CarrierState := ⟨⟩
instance : Organum.Property W3b.GFactor := ⟨⟩
instance : Organum.Property W3b.DarkBrightSplitting := ⟨⟩
instance : Organum.Conditions W3b.ExperimentalConditions := ⟨⟩
instance : Organum.ObsMethod W3b.MagnetoOpticalMeasurement := ⟨⟩
instance : Organum.ObsMethod W3b.ModelEstimate := ⟨⟩

/-! ### New word -/

/-- **Exciton lifetime ratio.** The lifetime of one kind of exciton divided by the lifetime of
another kind in the same host. It is a dimensionless number.
New because: `W3c.ExcitonLifetime` records a single absolute lifetime with its unit. It has no
way to state a ratio between two exciton kinds when the paper gives no absolute value. -/
structure ExcitonLifetimeRatio where
  /-- the exciton kind whose lifetime is the numerator -/
  numerator : W3c.ExcitonLifetime.Kind
  /-- the exciton kind whose lifetime is the denominator -/
  denominator : W3c.ExcitonLifetime.Kind
  deriving DecidableEq, Repr

instance : Organum.Property ExcitonLifetimeRatio := ⟨⟩

/-! ### Sources -/

/-- The source table: the review, which reports every value below. -/
def sources : List Organum.SourceEntry :=
  [⟨Arora2021.paperSource, "Arora2021 magneto-optics review", "arXiv:2103.17110"⟩]

/-- An observation reported by the review. -/
def mk {σ π γ μ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ]
    [Organum.ObsMethod μ] {u : Organum.U} (n : Nat) (s : σ) (p : π) (c : γ) (m : μ) (v : Int)
    (k : Organum.Kind) (e : Organum.Extent u := .exact) : Organum.Obs σ π γ μ u :=
  { id := ⟨n⟩, subject := s, property := p, conditions := c, method := m, value := ⟨v⟩,
    source := Arora2021.paperSource, kind := k, derivedFrom := [], extent := e }

/-! ### Dark-exciton fine-structure splitting (two readings of a garbled symbol) -/

/-- Reading A: the splitting is about 1 meV. -/
def splitApprox : Organum.Obs W3b.CarrierState W3b.DarkBrightSplitting PUnit PUnit
    (W3c.MilliElectronVolt 0) :=
  mk 1 (⟨.hostClass "TMDC monolayer", .darkExciton⟩ : W3b.CarrierState)
    (⟨.darkDoublet⟩ : W3b.DarkBrightSplitting) PUnit.unit PUnit.unit 1 .measurement

/-- Reading B: the splitting is below 1 meV. -/
def splitBelow : Organum.Obs W3b.CarrierState W3b.DarkBrightSplitting PUnit PUnit
    (W3c.MilliElectronVolt 0) :=
  mk 2 (⟨.hostClass "TMDC monolayer", .darkExciton⟩ : W3b.CarrierState)
    (⟨.darkDoublet⟩ : W3b.DarkBrightSplitting) PUnit.unit PUnit.unit 1 .measurement .below

/-! ### In-plane electron g factors -/

def gParMoS2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 3 (⟨.material "MoS2", .electron⟩ : W3b.CarrierState) (⟨.inPlane⟩ : W3b.GFactor)
    PUnit.unit PUnit.unit 200 .measurement

def gParMoSe2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 4 (⟨.material "MoSe2", .electron⟩ : W3b.CarrierState) (⟨.inPlane⟩ : W3b.GFactor)
    PUnit.unit PUnit.unit 200 .measurement

def gParWSe2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 5 (⟨.material "WSe2", .electron⟩ : W3b.CarrierState) (⟨.inPlane⟩ : W3b.GFactor)
    PUnit.unit PUnit.unit 200 .measurement

/-- |g0| about 1.86 in CVD-grown monolayer MoS2, from time-resolved Kerr rotation under an
in-plane field. The value is a magnitude. -/
def g0MoS2 : Organum.Obs W3b.CarrierState W3b.GFactor W3b.ExperimentalConditions
    W3b.MagnetoOpticalMeasurement (W3c.Dimensionless (-2)) :=
  mk 6 (⟨.material "MoS2", .electron⟩ : W3b.CarrierState) (⟨.inPlane⟩ : W3b.GFactor)
    ({ fieldDirection := some .inPlane, temperature := none, environment := some .cvdGrown } :
      W3b.ExperimentalConditions)
    W3b.MagnetoOpticalMeasurement.timeResolvedKerrRotation 186 .measurement

/-! ### Lifetime ratio of dark to bright excitons: from 100 to 1000 -/

def lifetimeRatio : Organum.Obs W3b.CarrierState ExcitonLifetimeRatio PUnit PUnit
    (W3c.Dimensionless 0) :=
  mk 7 (⟨.hostClass "TMDC monolayer", .darkExciton⟩ : W3b.CarrierState)
    (⟨.dark, .bright⟩ : ExcitonLifetimeRatio) PUnit.unit PUnit.unit 100 .measurement
    (.range ⟨1000⟩)

/-! ### Dark-exciton g factors (out-of-plane field) -/

def gDarkWSe2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 8 (⟨.material "WSe2", .darkExciton⟩ : W3b.CarrierState) (⟨.outOfPlane⟩ : W3b.GFactor)
    PUnit.unit PUnit.unit (-900) .measurement

def gDarkMoSe2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit
    W3b.MagnetoOpticalMeasurement (W3c.Dimensionless (-2)) :=
  mk 9 (⟨.material "MoSe2", .darkExciton⟩ : W3b.CarrierState) (⟨.outOfPlane⟩ : W3b.GFactor)
    PUnit.unit W3b.MagnetoOpticalMeasurement.photoluminescence (-863) .measurement

def gDarkMoS2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit
    W3b.MagnetoOpticalMeasurement (W3c.Dimensionless (-2)) :=
  mk 10 (⟨.material "MoS2", .darkExciton⟩ : W3b.CarrierState) (⟨.outOfPlane⟩ : W3b.GFactor)
    PUnit.unit W3b.MagnetoOpticalMeasurement.photoluminescence (-650) .measurement

/-- The atomic-picture expectation for the dark-exciton g factor: -8. -/
def gDarkAtomic : Organum.Obs W3b.CarrierState W3b.GFactor PUnit W3b.ModelEstimate
    (W3c.Dimensionless (-2)) :=
  mk 11 (⟨.hostClass "TMDC monolayer", .darkExciton⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit W3b.ModelEstimate.atomicPicture (-800) .simulation

/-! ### Bright-exciton g factor of MoS2: a range from -4 to -1.7 -/

def gBrightMoS2 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit
    (W3c.Dimensionless (-2)) :=
  mk 12 (⟨.material "MoS2", .brightExciton⟩ : W3b.CarrierState) (⟨.outOfPlane⟩ : W3b.GFactor)
    PUnit.unit PUnit.unit (-400) .measurement (.range ⟨-170⟩)

/-! ### Figure 8, expected g factors (Ref. 146): momentum-forbidden -10, spin-forbidden -8 -/

def gFig8Momentum : Organum.Obs W3b.CarrierState W3b.GFactor PUnit W3b.ModelEstimate
    (W3c.Dimensionless (-2)) :=
  mk 13 (⟨.material "WSe2", .otherQuasiparticle⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit W3b.ModelEstimate.atomicPicture (-1000) .simulation

def gFig8Spin : Organum.Obs W3b.CarrierState W3b.GFactor PUnit W3b.ModelEstimate
    (W3c.Dimensionless (-2)) :=
  mk 14 (⟨.material "WSe2", .darkExciton⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit W3b.ModelEstimate.atomicPicture (-800) .simulation

/-! ### Figure 9: phonon-assisted transitions, about -9 (spin-forbidden) and -12 (momentum-forbidden) -/

def gFig9Spin : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 15 (⟨.material "WSe2", .darkExcitonPhononReplica⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit PUnit.unit (-900) .measurement

def gFig9Momentum : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit
    (W3c.Dimensionless (-2)) :=
  mk 16 (⟨.material "WSe2", .darkExcitonPhononReplica⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit PUnit.unit (-1200) .measurement

/-! ### Phonon replicas in monolayer WS2 and WSe2: g about -9 or about -12 -/

def gReplica9 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit
    W3b.MagnetoOpticalMeasurement (W3c.Dimensionless (-2)) :=
  mk 17 (⟨.hostClass "monolayer WS2 and WSe2", .darkExcitonPhononReplica⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit W3b.MagnetoOpticalMeasurement.photoluminescence
    (-900) .measurement

def gReplica12 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit
    W3b.MagnetoOpticalMeasurement (W3c.Dimensionless (-2)) :=
  mk 18 (⟨.hostClass "monolayer WS2 and WSe2", .darkExcitonPhononReplica⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit W3b.MagnetoOpticalMeasurement.photoluminescence
    (-1200) .measurement

/-! ### Single-photon emission lines in TMDCs: g about -9 or about -13 -/

def gSpe9 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 19 (⟨.hostClass "TMDC single-photon emitters", .otherQuasiparticle⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit PUnit.unit (-900) .measurement

def gSpe13 : Organum.Obs W3b.CarrierState W3b.GFactor PUnit PUnit (W3c.Dimensionless (-2)) :=
  mk 20 (⟨.hostClass "TMDC single-photon emitters", .otherQuasiparticle⟩ : W3b.CarrierState)
    (⟨.outOfPlane⟩ : W3b.GFactor) PUnit.unit PUnit.unit (-1300) .measurement

/-! ### Relations and claims -/

/-- Same quantity: the atomic-picture value (record 11) and the Fig. 8 spin-forbidden
expectation (record 14) both come from Ref. 146 and both give -8. -/
theorem atomic_same_as_fig8 : gDarkAtomic.value.v = gFig8Spin.value.v := rfl

/-- Claim: the atomic-picture value -8 is "close" (within 1) to the observed dark g factors of
WSe2 and MoSe2. -/
def ClaimCloseToAtomic : Prop :=
  Organum.absDiff gDarkWSe2.value.v gDarkAtomic.value.v ≤ 100 ∧
  Organum.absDiff gDarkMoSe2.value.v gDarkAtomic.value.v ≤ 100

theorem claimCloseToAtomic : ClaimCloseToAtomic := by
  unfold ClaimCloseToAtomic; decide

/-- Claim: MoS2 deviates "strongly": it lies further from the atomic picture than WSe2 or
MoSe2 does. -/
def ClaimMoS2Deviates : Prop :=
  Organum.absDiff gDarkWSe2.value.v gDarkAtomic.value.v <
    Organum.absDiff gDarkMoS2.value.v gDarkAtomic.value.v ∧
  Organum.absDiff gDarkMoSe2.value.v gDarkAtomic.value.v <
    Organum.absDiff gDarkMoS2.value.v gDarkAtomic.value.v

theorem claimMoS2Deviates : ClaimMoS2Deviates := by
  unfold ClaimMoS2Deviates; decide

/-- Claim (for MoS2): the dark-exciton g factor is larger in magnitude than the bright one.
The dark value lies below the most negative end of the bright range. -/
def ClaimDarkLargerMoS2 : Prop := gDarkMoS2.value.v < gBrightMoS2.value.v

theorem claimDarkLargerMoS2 : ClaimDarkLargerMoS2 := by
  unfold ClaimDarkLargerMoS2; decide

/-- Claim: |g0| = 1.86 in CVD MoS2 is close to the in-plane g factor of about 2, to within 0.2.
The review's own comparison is with the free-electron value, which it does not record. -/
def ClaimG0NearTwo : Prop := Organum.absDiff g0MoS2.value.v gParMoS2.value.v ≤ 20

theorem claimG0NearTwo : ClaimG0NearTwo := by
  unfold ClaimG0NearTwo; decide

end Arora2021Dark
```

</details>

<details><summary>P2-2.3: 2.3</summary>

```lean
import Reading.All6a

/-!
# arXiv:2103.17110, Sec. 2.3: Landau quantization and Rydberg spectroscopy

Records for the section on Landau quantization, Rydberg exciton states, exciton reduced masses
and binding energies (Table 1), and for the caption of Fig. 16, which falls inside the section's
text. Values reported by cited works carry the cited reference as their source. The number of a
cited reference is `cite r`.
-/

namespace Arora2021S23

/-! ### New words -/

/-- **Exciton reduced mass.** `μ* = (1/m_e* + 1/m_h*)⁻¹`, the reduced mass of the bound
electron-hole pair, which sets the cyclotron energy `ħeB/μ*` of a magnetoexciton. It is given in
units of the free electron mass.
New because: `Hong2021.EffectiveMass` is the total (translational) mass of the exciton,
`m_e + m_h`. `W3b.EffectiveMass2` is the band mass of one carrier. Neither is the reduced mass of
the pair. -/
structure ExcitonReducedMass where
  deriving DecidableEq, Repr

instance : Organum.Property ExcitonReducedMass := ⟨⟩

/-- **Screening length of a 2D Rytova-Keldysh potential.** `r₀ = 2πχ₂D`, the length scale
below which the screened potential of a 2D layer departs from the Coulomb form. It is a length.
New because: `Arcudia2020.InterlayerDistance` and `W3c.InterlayerDistance2` are spacings between
layers, and `Arora2021.ExcitonRadius` is the size of an exciton state. None of them is a
parameter of the interaction potential. -/
structure ScreeningLength where
  deriving DecidableEq, Repr

instance : Organum.Property ScreeningLength := ⟨⟩

/-! ### Slot instances for library words used here -/

instance s23SubjCS : Organum.Subject W3b.CarrierState := ⟨⟩
instance s23SubjCSL : Organum.Subject (W3b.CarrierState × W3c.ExcitonStateLabel) := ⟨⟩
instance s23CondEC :
    Organum.Conditions (W3b.ExperimentalConditions × Option W3c.RydbergStateEnergyVsField.FieldSpec) :=
  ⟨⟩
instance s23MethEM : Organum.ObsMethod W3b.ExperimentalMeasurement := ⟨⟩
instance s23PropRyd : Organum.Property W3b.RydbergStateNumber := ⟨⟩
instance s23PropLandau : Organum.Property W3c.LandauQuantizationEnergy := ⟨⟩
instance s23PropHF : Organum.Property W3c.HighFieldLimitCrossover := ⟨⟩
instance s23PropDiel : Organum.Property W3b.DielectricConstant := ⟨⟩
instance s23PropDecay : Organum.Property W3c.ExcitonicValleyCoherenceDecayTime := ⟨⟩

abbrev Subj := W3b.CarrierState × W3c.ExcitonStateLabel
abbrev Cond := W3b.ExperimentalConditions × Option W3c.RydbergStateEnergyVsField.FieldSpec
abbrev Meas := W3b.ExperimentalMeasurement

/-! ### Sources -/

/-- This paper. -/
def paper : Organum.Source := Arora2021.paperSource

/-- Reference `r` of the paper's reference list. -/
def cite (r : Nat) : Organum.Source := ⟨2103171100000 + r⟩

def sources : List Organum.SourceEntry :=
  [ ⟨paper, "Arora2021", "arXiv:2103.17110"⟩,
    ⟨cite 96, "Schmidt2016 (ref 96)", "Phys. Rev. Lett. 117, 077402 (2016)"⟩,
    ⟨cite 126, "Qiu2013 (ref 126)", "Phys. Rev. Lett. 111, 216805 (2013)"⟩,
    ⟨cite 127, "Chernikov2014 (ref 127)", "Phys. Rev. Lett. 113, 076802 (2014)"⟩,
    ⟨cite 129, "Stier2018 (ref 129)", "Phys. Rev. Lett. 120, 057405 (2018)"⟩,
    ⟨cite 130, "Molas2019 (ref 130)", "Phys. Rev. Lett. 123, 136801 (2019)"⟩,
    ⟨cite 131, "Wang2020 (ref 131)", "Nano Lett. 20, 7635 (2020)"⟩,
    ⟨cite 142, "Stier2016 (ref 142)", "Nat. Commun. 7, 10643 (2016)"⟩,
    ⟨cite 143, "Arora2017 (ref 143)", "Nat. Commun. 8, 639 (2017)"⟩,
    ⟨cite 163, "Kormanyos2015 (ref 163)", "2D Mater. 2, 022001 (2015)"⟩,
    ⟨cite 202, "Goryca2019 (ref 202)", "Nat. Commun. 10, 4172 (2019)"⟩,
    ⟨cite 273, "Wang2017 (ref 273)", "Nat. Nanotechnol. 12, 144 (2017)"⟩ ]

/-! ### Helpers -/

def mk {σ π γ μ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ]
    [Organum.ObsMethod μ] {u : Organum.U} (n : Nat) (s : σ) (p : π) (c : γ) (m : μ) (v : Int)
    (src : Organum.Source) (k : Organum.Kind) (e : Organum.Extent u := .exact) :
    Organum.Obs σ π γ μ u :=
  { id := ⟨n⟩, subject := s, property := p, conditions := c, method := m, value := ⟨v⟩,
    source := src, kind := k, derivedFrom := [], extent := e }

def hbn : W3b.ExperimentalConditions :=
  { fieldDirection := none, temperature := none, environment := some .hBNEncapsulated }

def plain : W3b.ExperimentalConditions :=
  { fieldDirection := none, temperature := none, environment := none }

def atB (b : Rat) : W3c.RydbergStateEnergyVsField.FieldSpec :=
  W3c.RydbergStateEnergyVsField.FieldSpec.«at» b

def hWSe2 : W3b.CarrierState.Host := .material "1L hBN/WSe2/hBN"
def hMoS2 : W3b.CarrierState.Host := .material "1L hBN/MoS2/hBN"
def hMoSe2 : W3b.CarrierState.Host := .material "1L hBN/MoSe2/hBN"
def hWS2 : W3b.CarrierState.Host := .material "1L hBN/WS2/hBN"
def hMoTe2 : W3b.CarrierState.Host := .material "1L hBN/MoTe2/hBN"
def hWS2SiO2 : W3b.CarrierState.Host := .material "1L WS2 on SiO2"
def hWS2mono : W3b.CarrierState.Host := .material "1L WS2"

def lbl (n : Nat) : W3c.ExcitonStateLabel := ⟨⟨n⟩, .s⟩
def aX (h : W3b.CarrierState.Host) : W3b.CarrierState := ⟨h, .aExciton⟩
def meas (t : String) (r : Nat) : Meas := { technique := .other t, reference := some r }

abbrev MassObs := Organum.Obs W3b.CarrierState ExcitonReducedMass Cond Meas (W3c.ElectronMass (-3))
abbrev MassThObs := Organum.Obs W3b.CarrierState ExcitonReducedMass PUnit PUnit (W3c.ElectronMass (-3))
abbrev EbObs := Organum.Obs Subj Arora2021.ExcitonBindingEnergy Cond Meas (W3c.MilliElectronVolt (-1))
abbrev HFObs := Organum.Obs Subj W3c.HighFieldLimitCrossover Cond Meas (W3c.Tesla 0)
abbrev RydObs := Organum.Obs W3b.CarrierState W3b.RydbergStateNumber Cond Meas (W3c.Dimensionless 0)

def tabMeas (r : Nat) : Meas :=
  meas "combined analysis of ground- and excited-exciton-state energies in the low- and high-field limits" r

def tabMass (n : Nat) (h : W3b.CarrierState.Host) (r : Nat) (v : Int) : MassObs :=
  mk n (aX h) (⟨⟩ : ExcitonReducedMass) ((hbn, none) : Cond) (tabMeas r) v (cite r) .measurement

def tabEb (n : Nat) (h : W3b.CarrierState.Host) (c : W3b.ExperimentalConditions) (r : Nat)
    (v : Int) : EbObs :=
  mk n ((aX h, lbl 1) : Subj) (⟨⟩ : Arora2021.ExcitonBindingEnergy) ((c, none) : Cond) (tabMeas r) v
    (cite r) .measurement

def lowP : W3c.HighFieldLimitCrossover :=
  { label := .lowFieldLimit, dependence := .quadratic, direction := .blue, fieldLower := 0,
    fieldUpper := some 65 }

def crossP (b : Rat) : W3c.HighFieldLimitCrossover :=
  { label := .crossoverToHighField, dependence := .linear, direction := .blue, fieldLower := b,
    fieldUpper := none }

def highP (b : Rat) : W3c.HighFieldLimitCrossover :=
  { label := .highFieldLimit, dependence := .linear, direction := .blue, fieldLower := b,
    fieldUpper := none }

def m129 : Meas := meas "circular-polarization-resolved magnetotransmittance, pulsed fields up to 65 T" 129
def m130 : Meas := meas "magneto-photoluminescence" 130
def m131 : Meas := meas "magnetophotocurrent spectroscopy" 131

/-! ### Rydberg states observed -/

def ryd11WSe2 : RydObs :=
  mk 1 (⟨hWSe2, .rydbergExciton⟩ : W3b.CarrierState) (⟨11⟩ : W3b.RydbergStateNumber)
    ((hbn, some (atB 17)) : Cond) m131 11 (cite 131) .measurement

def ryd5WS2 : RydObs :=
  mk 2 (⟨hWS2mono, .rydbergExciton⟩ : W3b.CarrierState) (⟨5⟩ : W3b.RydbergStateNumber)
    ((plain, some (atB 0)) : Cond) (meas "reflectance contrast spectroscopy" 127) 5 (cite 127)
    .measurement

def ryd4WSe2 : RydObs :=
  mk 3 (⟨hWSe2, .rydbergExciton⟩ : W3b.CarrierState) (⟨4⟩ : W3b.RydbergStateNumber)
    ((hbn, some (.upTo 65)) : Cond) m129 4 (cite 129) .measurement

/-! ### Field regimes of the Rydberg states -/

def low1s : HFObs :=
  mk 4 ((aX hWSe2, lbl 1) : Subj) lowP ((hbn, some (.upTo 65)) : Cond) m129 65 (cite 129) .measurement
def low2s : HFObs :=
  mk 5 ((aX hWSe2, lbl 2) : Subj) lowP ((hbn, some (.upTo 65)) : Cond) m129 65 (cite 129) .measurement
def cross3s : HFObs :=
  mk 6 ((aX hWSe2, lbl 3) : Subj) (crossP 50) ((hbn, some (.above 50)) : Cond) m129 50 (cite 129) .measurement
def cross4s : HFObs :=
  mk 7 ((aX hWSe2, lbl 4) : Subj) (crossP 50) ((hbn, some (.above 50)) : Cond) m129 50 (cite 129) .measurement
def cross5s : HFObs :=
  mk 10 ((aX hWSe2, lbl 5) : Subj) (crossP 9) ((hbn, some (.above 9)) : Cond) m130 9 (cite 130) .measurement
def high9s : HFObs :=
  mk 11 ((aX hWSe2, lbl 9) : Subj) (highP 10) ((hbn, some (.above 10)) : Cond) m131 10 (cite 131) .measurement
def high10s : HFObs :=
  mk 12 ((aX hWSe2, lbl 10) : Subj) (highP 10) ((hbn, some (.above 10)) : Cond) m131 10 (cite 131) .measurement
def high11s : HFObs :=
  mk 13 ((aX hWSe2, lbl 11) : Subj) (highP 10) ((hbn, some (.above 10)) : Cond) m131 10 (cite 131) .measurement

/-! ### Binding energy of 11s against the Landau energy -/

def b11s : Organum.Obs Subj Arora2021.ExcitonBindingEnergy Cond Meas (W3c.MilliElectronVolt (-2)) :=
  mk 8 ((aX hWSe2, lbl 11) : Subj) (⟨⟩ : Arora2021.ExcitonBindingEnergy) ((hbn, none) : Cond) m131 120
    (cite 131) .measurement

def landau15 :
    Organum.Obs W3b.CarrierState W3c.LandauQuantizationEnergy Cond PUnit (W3c.MilliElectronVolt (-2)) :=
  mk 9 (⟨hWSe2, .exciton⟩ : W3b.CarrierState) (⟨15⟩ : W3c.LandauQuantizationEnergy)
    ((hbn, some (atB 15)) : Cond) (⟨⟩ : PUnit) 869 paper .simulation

/-! ### Reduced masses in the text -/

def mu129Upper : MassObs :=
  mk 14 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) ((hbn, some (.above 50)) : Cond)
    (meas "fit of the nearly linear shift of 3s and 4s at high fields" 129) 230 (cite 129)
    .measurement .below
/-- Reading 1 of "find this value [symbol lost] 0.25 m0": an upper limit. -/
def mu130Below : MassObs :=
  mk 15 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) ((hbn, some (.above 9)) : Cond)
    (meas "magneto-photoluminescence of the 5s state" 130) 250 (cite 130) .measurement .below
/-- Reading 2 of the same sentence: approximately 0.25 m0. -/
def mu130Approx : MassObs :=
  mk 16 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) ((hbn, some (.above 9)) : Cond)
    (meas "magneto-photoluminescence of the 5s state" 130) 250 (cite 130) .measurement
def mu131High : MassObs :=
  mk 17 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) ((hbn, some (.above 10)) : Cond)
    (meas "high-field limit of 9s, 10s and 11s Rydberg states" 131) 200 (cite 131) .measurement
def muTheory : MassThObs :=
  mk 18 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) (⟨⟩ : PUnit) (⟨⟩ : PUnit) 170 (cite 163) .simulation
def mu273 : MassObs :=
  mk 19 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) ((hbn, none) : Cond)
    (meas "magnetoreflectance of inter-Landau-level transitions, gated sample" 273) 268 (cite 273)
    .measurement

/-! ### Rytova-Keldysh fit parameters (Fig. 17(f), ref 131) -/

def fitMeas : Meas := meas "numerical Rytova-Keldysh fit to the Landau-fan diagram" 131

def epsFit131 : Organum.Obs W3b.CarrierState W3b.DielectricConstant Cond Meas (W3c.Dimensionless (-1)) :=
  mk 20 (aX hWSe2) (⟨⟩ : W3b.DielectricConstant) ((hbn, none) : Cond) fitMeas 43 (cite 131) .summary
def r0Fit131 : Organum.Obs W3b.CarrierState ScreeningLength Cond Meas (W3c.Nanometer (-1)) :=
  mk 21 (aX hWSe2) (⟨⟩ : ScreeningLength) ((hbn, none) : Cond) fitMeas 45 (cite 131) .summary
def muFit131 : MassObs :=
  mk 22 (aX hWSe2) (⟨⟩ : ExcitonReducedMass) ((hbn, none) : Cond) fitMeas 200 (cite 131) .summary

/-! ### Predicted binding energies (ab initio) -/

def ebFreeMono :
    Organum.Obs Subj Arora2021.ExcitonBindingEnergy PUnit PUnit (Organum.Materials.U.eV 0) :=
  mk 23 ((aX (.hostClass "free-standing TMDC monolayer"), lbl 1) : Subj)
    (⟨⟩ : Arora2021.ExcitonBindingEnergy) (⟨⟩ : PUnit) (⟨⟩ : PUnit) 1 (cite 126) .simulation
def ebBulk :
    Organum.Obs Subj Arora2021.ExcitonBindingEnergy PUnit PUnit (Organum.Materials.U.eV (-1)) :=
  mk 24 ((aX (.hostClass "bulk TMDC"), lbl 1) : Subj)
    (⟨⟩ : Arora2021.ExcitonBindingEnergy) (⟨⟩ : PUnit) (⟨⟩ : PUnit) 1 (cite 143) .simulation

/-! ### Captions -/

def ebCaption131 : EbObs :=
  mk 25 ((aX hWSe2, lbl 1) : Subj) (⟨⟩ : Arora2021.ExcitonBindingEnergy) ((hbn, none) : Cond)
    (meas "extrapolation of the Landau-fan diagram" 131) 1686 (cite 131) .measurement

def decayWS2 :
    Organum.Obs W3b.CarrierState W3c.ExcitonicValleyCoherenceDecayTime Cond Meas (W3c.Femtosecond 0) :=
  mk 26 (⟨hWS2mono, .exciton⟩ : W3b.CarrierState)
    (⟨⟨hWS2mono, .exciton⟩⟩ : W3c.ExcitonicValleyCoherenceDecayTime)
    ((plain, some (.range (-25) 25)) : Cond)
    (meas "rotation and depolarization of the linearly polarized emission versus field" 96) 260
    (cite 96) .summary

/-! ### Table 1: reduced masses, in 10⁻³ m0 -/

def tMoS2m202 := tabMass 27 hMoS2 202 275
def tMoS2m130 := tabMass 28 hMoS2 130 260
def tMoSe2m202 := tabMass 29 hMoSe2 202 350
def tMoSe2m130 := tabMass 30 hMoSe2 130 440
def tWS2m202 := tabMass 31 hWS2 202 175
def tWS2m130 := tabMass 32 hWS2 130 150
def tWSe2m202 := tabMass 33 hWSe2 202 200
def tWSe2m130 := tabMass 34 hWSe2 130 210
def tWSe2m131 := tabMass 35 hWSe2 131 200
def tMoTe2m202 := tabMass 36 hMoTe2 202 360

/-! ### Table 1: A exciton binding energies, in 0.1 meV -/

def tWS2SiO2e142 := tabEb 37 hWS2SiO2 plain 142 4100
def tMoS2e202 := tabEb 38 hMoS2 hbn 202 2210
def tMoS2e130 := tabEb 39 hMoS2 hbn 130 2170
def tMoSe2e202 := tabEb 40 hMoSe2 hbn 202 2310
def tMoSe2e130 := tabEb 41 hMoSe2 hbn 130 2160
def tWS2e202 := tabEb 42 hWS2 hbn 202 1800
def tWS2e130 := tabEb 43 hWS2 hbn 130 1740
def tWSe2e202 := tabEb 44 hWSe2 hbn 202 1670
def tWSe2e129 := tabEb 45 hWSe2 hbn 129 1670
def tWSe2e131 := tabEb 46 hWSe2 hbn 131 1686
def tWSe2e130 := tabEb 47 hWSe2 hbn 130 1670
def tMoTe2e202 := tabEb 48 hMoTe2 hbn 202 1770

/-! ### Relations and claims -/

/-- Same quantity, same source (ref 131), reported three times: the high-field value, the
Rytova-Keldysh fit parameter, and the Table 1 entry for the WSe2 reduced mass. -/
theorem wse2_mu_131_repeated :
    mu131High.value = muFit131.value ∧ muFit131.value = tWSe2m131.value := ⟨rfl, rfl⟩

/-- Same quantity, same source (ref 131): the Fig. 17 caption and Table 1 give one binding
energy. -/
theorem wse2_eb_131_repeated : ebCaption131.value = tWSe2e131.value := rfl

/-- Claim (high-field limit of 11s): the 11s binding energy, 1.2 meV, lies below the Landau
quantization energy at 15 T, 8.69 meV. -/
theorem high_field_limit_11s : b11s.value.v < landau15.value.v := by decide

/-- Claim: every WSe2 reduced mass that is reported as a value lies above the theoretical
0.17 m0. -/
theorem wse2_mu_above_theory :
    ∀ v ∈ [mu131High.value.v, mu273.value.v, tWSe2m202.value.v, tWSe2m130.value.v,
      tWSe2m131.value.v], muTheory.value.v < v := by decide

/-- Claim: the Table 1 WSe2 reduced masses satisfy the 0.23 m0 upper limit of ref 129. -/
theorem wse2_mu_within_upper_limit :
    ∀ v ∈ [tWSe2m202.value.v, tWSe2m130.value.v, tWSe2m131.value.v, mu131High.value.v],
      v ≤ mu129Upper.value.v := by decide

/-- Claim: the two Table 1 reduced masses for MoSe2 (refs 202 and 130) differ by more than
0.05 m0. -/
theorem mose2_mu_disagree :
    50 < Organum.absDiff tMoSe2m202.value.v tMoSe2m130.value.v := by decide

/-- Claim: the four WSe2 binding energies of Table 1 agree within 1.6 meV. -/
theorem wse2_eb_agree :
    ∀ v ∈ [tWSe2e202.value.v, tWSe2e129.value.v, tWSe2e130.value.v],
      Organum.absDiff v tWSe2e131.value.v ≤ 16 := by decide

end Arora2021S23
```

</details>

<details><summary>P2-2.4: 2.4</summary>

```lean
import Reading.All6a

/-!
# Arora 2021 (arXiv:2103.17110), Sec. 2.4: diamagnetic shift, exciton masses and Bohr radii

Every value in this section is relayed from a cited work. Each record therefore has this review
as its source and kind `copy`. The `derivedFrom` list is empty because the original observations
are not in the store. The method slot names the cited reference numbers and the route the
section gives for the value, which may be unstated.
-/

namespace Arora2021S24

/-! ### New words -/

/-- How a relayed value was obtained, as far as this section says. -/
inductive Route where
  /-- derived from a measured diamagnetic shift in the low-field limit (Table 2 caption) -/
  | lowFieldDiamagneticShift
  /-- measured magneto-optically, technique not stated -/
  | magnetoOpticalUnstated
  /-- predicted by (ab initio) calculation -/
  | calculation
  /-- expected from an analytic theory -/
  | analyticTheory
  /-- the section does not say -/
  | unstated
  deriving DecidableEq, Repr

/-- **Cited route.** A value relayed by a review: the numbers of the cited references in the
review's list, and the route the review gives for the value.
New because: `W3c.LiteratureCopyMethod` names one reference and no route.
`W3b.MagnetoOpticalMeasurement` names an optical technique and no reference. -/
structure CitedRoute where
  /-- reference numbers in the review's list -/
  references : List Nat
  /-- how the cited work obtained the value, if stated -/
  route : Route
  deriving DecidableEq, Repr

/-- The dielectric environment of a sample. -/
inductive Environment where
  /-- encapsulated in hBN -/
  | hbnEncapsulated
  /-- lying on a named substrate -/
  | onSubstrate (formula : String)
  /-- not stated -/
  | unstated
  deriving DecidableEq, Repr

/-- **Sample setting.** The layer thickness (if stated), the dielectric environment, and the
applied field in tesla (if a value is tied to one).
New because: `W3b.ExperimentalConditions` has no substrate and no thickness, and
`W3b.Thickness` alone has no environment or field. -/
structure Setting where
  /-- the thickness, if stated -/
  thickness : Option W3b.Thickness
  /-- the dielectric environment -/
  environment : Environment
  /-- the applied magnetic field in tesla, if stated -/
  fieldTesla : Option Nat
  deriving DecidableEq, Repr

/-- **Exciton reduced mass** μ*, in units of the free electron mass.
New because: `Hong2021.EffectiveMass` is the exciton (total) effective mass, and
`W3b.EffectiveMass2` is a single-carrier mass. -/
structure ExcitonReducedMass where
  deriving DecidableEq, Repr

/-- Which component of a dielectric tensor is meant. -/
inductive DielectricComponent where
  /-- the out-of-plane component -/
  | outOfPlane
  /-- the component is not stated -/
  | unstated
  deriving DecidableEq, Repr

/-- **Dielectric constant, by component.**
New because: `W3b.DielectricConstant` does not say which tensor component, and the paper
specifies the out-of-plane one for some values. -/
structure DielectricConstantComponent where
  /-- the component -/
  component : DielectricComponent
  deriving DecidableEq, Repr

instance : Organum.Subject W3b.CarrierState := ⟨⟩
instance : Organum.Property W3c.ExcitonRadiusState := ⟨⟩
instance : Organum.Property W3b.DiamagneticShift := ⟨⟩
instance : Organum.Property W3c.DiamagneticShiftRatio := ⟨⟩
instance : Organum.Property W3c.PercentDeviation := ⟨⟩
instance : Organum.Property ExcitonReducedMass := ⟨⟩
instance : Organum.Property DielectricConstantComponent := ⟨⟩
instance : Organum.Conditions Setting := ⟨⟩
instance : Organum.ObsMethod CitedRoute := ⟨⟩

/-- Source table. -/
def sources : List Organum.SourceEntry :=
  [⟨Arora2021.paperSource, "Arora2021", "https://doi.org/10.1063/5.0042683"⟩]

/-! ### Units -/

abbrev nmC : Organum.U := W3c.Nanometer (-2)
abbrev meV : Organum.U := W3c.MilliElectronVolt 0
abbrev meVd : Organum.U := W3c.MilliElectronVolt (-1)
abbrev m0c : Organum.U := W3c.ElectronMass (-2)
abbrev dim0 : Organum.U := W3c.Dimensionless 0
abbrev dim1 : Organum.U := W3c.Dimensionless (-1)
abbrev dim2 : Organum.U := W3c.Dimensionless (-2)
abbrev pct : Organum.U := W3c.Percent 0

/-! ### Helpers -/

/-- A record of this review. By default it is a copy of a cited value. -/
def mk {σ π : Type} [Organum.Subject σ] [Organum.Property π] {u : Organum.U}
    (n : Nat) (s : σ) (p : π) (c : Setting) (m : CitedRoute) (v : Int)
    (k : Organum.Kind := .copy) (d : List Organum.ObsId := [])
    (e : Organum.Extent u := .exact) : Organum.Obs σ π Setting CitedRoute u :=
  { id := ⟨n⟩, subject := s, property := p, conditions := c, method := m, value := ⟨v⟩,
    source := Arora2021.paperSource, kind := k, derivedFrom := d, extent := e }

def aX (f : String) : W3b.CarrierState := ⟨.material f, .aExciton⟩
def bX (f : String) : W3b.CarrierState := ⟨.material f, .bExciton⟩
def rs (n : Nat) : W3c.ExcitonRadiusState := ⟨n, .s⟩
def mono (e : Environment) : Setting := ⟨some (.layers 1), e, none⟩
def bulkOn (f : String) : Setting := ⟨some .bulk, .onSubstrate f, none⟩
def tab (r : Nat) : CitedRoute := ⟨[r], .lowFieldDiamagneticShift⟩

abbrev RadObs :=
  Organum.Obs W3b.CarrierState W3c.ExcitonRadiusState Setting CitedRoute nmC

/-! ### Table 2: RMS radii (hundredths of a nm) -/

def ws2SiO2_A1s : RadObs := mk 1 (aX "WS2") (rs 1) (mono (.onSubstrate "SiO2")) (tab 142) 153
def ws2SiO2_B1s : RadObs := mk 2 (bX "WS2") (rs 1) (mono (.onSubstrate "SiO2")) (tab 142) 116
def mos2Hbn_A1s : RadObs := mk 3 (aX "MoS2") (rs 1) (mono .hbnEncapsulated) (tab 202) 120
def mose2Hbn_A1s : RadObs := mk 4 (aX "MoSe2") (rs 1) (mono .hbnEncapsulated) (tab 202) 110
def ws2Hbn_A1s_202 : RadObs := mk 5 (aX "WS2") (rs 1) (mono .hbnEncapsulated) (tab 202) 180
def ws2Hbn_A1s_287 : RadObs := mk 6 (aX "WS2") (rs 1) (mono .hbnEncapsulated) (tab 287) 200
def ws2Hbn_A2s_287 : RadObs :=
  mk 7 (aX "WS2") (rs 2) (mono .hbnEncapsulated) (tab 287) 500 (e := .range ⟨800⟩)
def wse2Hbn_A1s_202 : RadObs := mk 8 (aX "WSe2") (rs 1) (mono .hbnEncapsulated) (tab 202) 170
def wse2Hbn_A1s_129 : RadObs := mk 9 (aX "WSe2") (rs 1) (mono .hbnEncapsulated) (tab 129) 170
def wse2Hbn_A1s_131 : RadObs := mk 10 (aX "WSe2") (rs 1) (mono .hbnEncapsulated) (tab 131) 175
def wse2Hbn_A1s_291 : RadObs := mk 11 (aX "WSe2") (rs 1) (mono .hbnEncapsulated) (tab 291) 270
def wse2Hbn_A2s_129 : RadObs := mk 12 (aX "WSe2") (rs 2) (mono .hbnEncapsulated) (tab 129) 660
def wse2Hbn_A2s_131 : RadObs := mk 13 (aX "WSe2") (rs 2) (mono .hbnEncapsulated) (tab 131) 680
def wse2Hbn_A2s_291 : RadObs := mk 14 (aX "WSe2") (rs 2) (mono .hbnEncapsulated) (tab 291) 770
def wse2Hbn_A3s_129 : RadObs := mk 15 (aX "WSe2") (rs 3) (mono .hbnEncapsulated) (tab 129) 1430
def wse2Hbn_A3s_131 : RadObs := mk 16 (aX "WSe2") (rs 3) (mono .hbnEncapsulated) (tab 131) 1545
def mote2Hbn_A1s : RadObs := mk 17 (aX "MoTe2") (rs 1) (mono .hbnEncapsulated) (tab 202) 130
def wse2Bulk_A1s : RadObs := mk 18 (aX "WSe2") (rs 1) (bulkOn "Al2O3") (tab 144) 200
def wse2Bulk_A2s : RadObs := mk 19 (aX "WSe2") (rs 2) (bulkOn "Al2O3") (tab 144) 430
def mote2Bulk_A1s : RadObs := mk 20 (aX "MoTe2") (rs 1) (bulkOn "SiO2") (tab 143) 120
def mote2Bulk_A2s : RadObs := mk 21 (aX "MoTe2") (rs 2) (bulkOn "SiO2") (tab 143) 480
/-- The 11s Rydberg state of WSe2 (Wang et al.). The text states neither the thickness nor the
environment. -/
def wse2_11s : RadObs :=
  mk 22 (⟨.material "WSe2", .rydbergExciton⟩ : W3b.CarrierState) (rs 11)
    ⟨none, .unstated, none⟩ ⟨[131], .unstated⟩ 21400

/-! ### Diamagnetic shifts -/

def gaAs1s_10T :
    Organum.Obs W3b.CarrierState W3b.DiamagneticShift Setting CitedRoute meV :=
  mk 23 (⟨.quantumWell "GaAs", .exciton⟩ : W3b.CarrierState) (⟨1⟩ : W3b.DiamagneticShift)
    ⟨none, .unstated, some 10⟩ ⟨[45], .unstated⟩ 2
def gaAs1s_20T :
    Organum.Obs W3b.CarrierState W3b.DiamagneticShift Setting CitedRoute meV :=
  mk 24 (⟨.quantumWell "GaAs", .exciton⟩ : W3b.CarrierState) (⟨1⟩ : W3b.DiamagneticShift)
    ⟨none, .unstated, some 20⟩ ⟨[45], .unstated⟩ 7
/-- Monolayer WS2 A exciton 1s shift below 1.5 meV at 65 T (tenths of a meV). -/
def ws2A1s_65T :
    Organum.Obs W3b.CarrierState W3b.DiamagneticShift Setting CitedRoute meVd :=
  mk 25 (aX "WS2") (⟨1⟩ : W3b.DiamagneticShift) ⟨some (.layers 1), .unstated, some 65⟩
    ⟨[142], .magnetoOpticalUnstated⟩ 15 (e := .below)

/-! ### Reduced masses (hundredths of m0) -/

abbrev MassObs := Organum.Obs W3b.CarrierState ExcitonReducedMass Setting CitedRoute m0c

def ws2Mass : MassObs :=
  mk 26 (⟨.material "WS2", .exciton⟩ : W3b.CarrierState) (⟨⟩ : ExcitonReducedMass)
    (mono .unstated) ⟨[221], .unstated⟩ 15
def gaAsHHMassHi : Int := 8
def gaAsHHMass : MassObs :=
  mk 27 (⟨.quantumWell "GaAs", .heavyHoleExciton⟩ : W3b.CarrierState)
    (⟨⟩ : ExcitonReducedMass) ⟨none, .unstated, none⟩ ⟨[46, 47], .unstated⟩ 4
    (e := .range ⟨gaAsHHMassHi⟩)
def mose2MassTheory : MassObs :=
  mk 28 (⟨.material "MoSe2", .exciton⟩ : W3b.CarrierState) (⟨⟩ : ExcitonReducedMass)
    ⟨none, .unstated, none⟩ ⟨[163], .calculation⟩ 27

/-! ### Dielectric constants -/

def ws2Kappa :
    Organum.Obs Pal2021.Compound DielectricConstantComponent Setting CitedRoute dim2 :=
  mk 29 (⟨"WS2"⟩ : Pal2021.Compound) (⟨.outOfPlane⟩ : DielectricConstantComponent)
    (mono .unstated) ⟨[289], .unstated⟩ 413
/-- Reading 1: "out-of-plane" also qualifies the GaAs value. -/
def gaAsKappaOut :
    Organum.Obs Pal2021.Compound DielectricConstantComponent Setting CitedRoute dim1 :=
  mk 30 (⟨"GaAs"⟩ : Pal2021.Compound) (⟨.outOfPlane⟩ : DielectricConstantComponent)
    ⟨none, .unstated, none⟩ ⟨[46], .unstated⟩ 125
/-- Reading 2: the GaAs value has no stated component. -/
def gaAsKappaUnst :
    Organum.Obs Pal2021.Compound DielectricConstantComponent Setting CitedRoute dim1 :=
  mk 31 (⟨"GaAs"⟩ : Pal2021.Compound) (⟨.unstated⟩ : DielectricConstantComponent)
    ⟨none, .unstated, none⟩ ⟨[46], .unstated⟩ 125
def mos2BulkKappa :
    Organum.Obs Pal2021.Compound DielectricConstantComponent Setting CitedRoute dim1 :=
  mk 32 (⟨"MoS2"⟩ : Pal2021.Compound) (⟨.unstated⟩ : DielectricConstantComponent)
    ⟨some .bulk, .unstated, none⟩ ⟨[289], .unstated⟩ 145

/-! ### Expected 2D diamagnetic-shift ratios ns/1s -/

abbrev RatioObs :=
  Organum.Obs W3b.CarrierState W3c.DiamagneticShiftRatio Setting CitedRoute dim0

def twoD : W3b.CarrierState := ⟨.hostClass "2D exciton", .exciton⟩
def ratio2s : RatioObs :=
  mk 33 twoD (⟨⟨2⟩, ⟨1⟩⟩ : W3c.DiamagneticShiftRatio) ⟨none, .unstated, none⟩
    ⟨[50], .analyticTheory⟩ 39
def ratio3s : RatioObs :=
  mk 34 twoD (⟨⟨3⟩, ⟨1⟩⟩ : W3c.DiamagneticShiftRatio) ⟨none, .unstated, none⟩
    ⟨[50], .analyticTheory⟩ 275
def ratio4s : RatioObs :=
  mk 35 twoD (⟨⟨4⟩, ⟨1⟩⟩ : W3c.DiamagneticShiftRatio) ⟨none, .unstated, none⟩
    ⟨[50], .analyticTheory⟩ 1029

/-! ### Deviation of experimental reduced masses from calculation -/

abbrev DevObs := Organum.Obs W3b.CarrierState W3c.PercentDeviation Setting CitedRoute pct

def mose2MassDev : DevObs :=
  mk 36 (⟨.material "MoSe2", .exciton⟩ : W3b.CarrierState)
    (⟨.excitonMass, .calculatedVsMeasured⟩ : W3c.PercentDeviation) ⟨none, .unstated, none⟩
    ⟨[130, 163, 202, 221], .unstated⟩ 70 (k := .summary) (d := [⟨28⟩])
def otherMassDev : DevObs :=
  mk 37 (⟨.hostClass "TMDCs other than MoSe2", .exciton⟩ : W3b.CarrierState)
    (⟨.excitonMass, .calculatedVsMeasured⟩ : W3c.PercentDeviation) ⟨none, .unstated, none⟩
    ⟨[130, 163, 202, 221], .unstated⟩ 10 (k := .summary) (e := .range ⟨15⟩)

/-! ### Relations -/

/-- The same quantity (WSe2 hBN-encapsulated monolayer, A exciton 1s radius) is reported by
four works. -/
theorem wse2_1s_same_target :
    wse2Hbn_A1s_202.subject = wse2Hbn_A1s_129.subject ∧
    wse2Hbn_A1s_202.property = wse2Hbn_A1s_129.property ∧
    wse2Hbn_A1s_202.conditions = wse2Hbn_A1s_129.conditions ∧
    wse2Hbn_A1s_202.subject = wse2Hbn_A1s_131.subject ∧
    wse2Hbn_A1s_202.property = wse2Hbn_A1s_131.property ∧
    wse2Hbn_A1s_202.conditions = wse2Hbn_A1s_131.conditions ∧
    wse2Hbn_A1s_202.subject = wse2Hbn_A1s_291.subject ∧
    wse2Hbn_A1s_202.property = wse2Hbn_A1s_291.property ∧
    wse2Hbn_A1s_202.conditions = wse2Hbn_A1s_291.conditions :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- WS2 hBN-encapsulated 1s radius is reported twice. -/
theorem ws2Hbn_1s_same_target :
    ws2Hbn_A1s_202.subject = ws2Hbn_A1s_287.subject ∧
    ws2Hbn_A1s_202.property = ws2Hbn_A1s_287.property ∧
    ws2Hbn_A1s_202.conditions = ws2Hbn_A1s_287.conditions := ⟨rfl, rfl, rfl⟩

/-- Table 2 radii share one route. -/
theorem table2_shared_route :
    ws2SiO2_A1s.method.route = .lowFieldDiamagneticShift ∧
    wse2Hbn_A3s_131.method.route = .lowFieldDiamagneticShift ∧
    mote2Bulk_A2s.method.route = .lowFieldDiamagneticShift := ⟨rfl, rfl, rfl⟩

/-! ### Claims -/

/-- Claim: the WS2 A exciton 1s shift at 65 T is below the GaAs 2D exciton shift at 10 T. -/
theorem ws2_shift_below_gaAs :
    ws2A1s_65T.extent = .below ∧ ws2A1s_65T.value.v < 10 * gaAs1s_10T.value.v :=
  ⟨rfl, by show (15 : Int) < 10 * 2; norm_num⟩

/-- Claim: the exciton reduced mass in monolayer WS2 exceeds the GaAs heavy-hole range. -/
theorem ws2_mass_exceeds_gaAs :
    gaAsHHMass.extent = .range ⟨gaAsHHMassHi⟩ ∧ gaAsHHMassHi < ws2Mass.value.v :=
  ⟨rfl, by show (8 : Int) < 15; norm_num⟩

/-- Claim: the out-of-plane dielectric constant of monolayer WS2 is below that of GaAs
(either reading). -/
theorem ws2_kappa_below_gaAs :
    ws2Kappa.value.v < 10 * gaAsKappaOut.value.v ∧
    ws2Kappa.value.v < 10 * gaAsKappaUnst.value.v := by
  show (413 : Int) < 10 * 125 ∧ (413 : Int) < 10 * 125
  norm_num

/-- Claim: the bulk MoS2 dielectric constant is larger than the monolayer WS2 one. -/
theorem bulk_mos2_kappa_large : ws2Kappa.value.v < 10 * mos2BulkKappa.value.v := by
  show (413 : Int) < 10 * 145
  norm_num

/-- The 2D ground-state diamagnetic shift scales as κ² / μ*³ (Eq. 6 with Eq. 7). -/
def eq6Scaling (κ μ : ℚ) : ℚ := κ ^ 2 / μ ^ 3

/-- Claim: from the recorded κ and μ*, Eq. 6 scaling gives a larger shift for GaAs, even at the
top of its mass range, than for monolayer WS2. This is the paper's explanation. -/
theorem gaAs_scaling_exceeds_ws2 :
    eq6Scaling ((ws2Kappa.value.v : ℚ) / 100) ((ws2Mass.value.v : ℚ) / 100) <
      eq6Scaling ((gaAsKappaOut.value.v : ℚ) / 10) ((gaAsHHMassHi : ℚ) / 100) := by
  have h1 : ws2Kappa.value.v = 413 := rfl
  have h2 : ws2Mass.value.v = 15 := rfl
  have h3 : gaAsKappaOut.value.v = 125 := rfl
  rw [h1, h2, h3]
  norm_num [eq6Scaling, gaAsHHMassHi]

/-- Claim: in hBN-encapsulated WSe2 (ref 129) the RMS radius grows from 1s to 2s to 3s. -/
theorem wse2_radius_grows :
    wse2Hbn_A1s_129.value.v < wse2Hbn_A2s_129.value.v ∧
    wse2Hbn_A2s_129.value.v < wse2Hbn_A3s_129.value.v := by
  show (170 : Int) < 660 ∧ (660 : Int) < 1430
  norm_num

/-- Claim (environment dependence): monolayer WS2 A 1s radius differs between SiO2 substrate and
hBN encapsulation. Proved on the records; whether the environment causes it stays open. -/
theorem ws2_radius_env_differs :
    ws2SiO2_A1s.conditions ≠ ws2Hbn_A1s_202.conditions ∧
    ws2SiO2_A1s.value.v ≠ ws2Hbn_A1s_202.value.v := by
  refine ⟨by decide, ?_⟩
  show (153 : Int) ≠ 180
  norm_num

/-- Open claim: the dielectric environment causes the difference in RMS radius. It is stated
here and not proved. -/
def EnvironmentCausesRadiusChange : Prop :=
  ∀ f : Setting → Int, f (mono (.onSubstrate "SiO2")) ≠ f (mono .hbnEncapsulated) →
    ws2SiO2_A1s.value.v ≠ ws2Hbn_A1s_202.value.v

end Arora2021S24
```

</details>

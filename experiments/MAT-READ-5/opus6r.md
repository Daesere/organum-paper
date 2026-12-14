# MAT-READ-6r: what Opus did in 6a, where its tokens went, and what a paged planner with cheaper writers would need

2026-12-14. No model calls. Source: the 6a prompts, replies, Lean files and logs in `~/organum-data/mat-read-5/6a/`. Scripts: deps6r.py, slots6r.py, rank6r.py, defs6r.py, reach6r.py, cost6r.py (outputs in `~/organum-data/mat-read-5/6r/`). Companion to [opus6a.md](opus6a.md).

"Words used" means library words that the elaborated Lean of a section refers to. Words Opus only mentions in comments are not counted.

## Headlines

- Of 284,693 output tokens, 43% is reasoning, 28% JSON, 22% Lean code and 7% Lean comments.
- Lean is 29% of output, about $1.66 of the $13.11 (13%), or 22% of the $7.42 it would cost with the library already cached.
- The nine sections use 89 distinct library words (178 section–word pairs). Under plain token overlap, within slot, 52 / 90 / 109 / 125 of the pairs are in the top 10 / 25 / 50 / 100.
- Most of the misses are parts of a parent word (enums, record fields), helpers and source constants. These carry no slot, so they sit in a pool of 944.

This round's own use (Sonnet 5.5, up to the first commit): 58 uncached input, 48k output, 207k cache write, 4.2M cache read, about $1.42 at the harness's price table. Model calls made by the round: none ($0).

## 1. Tokens

Reasoning is the API's count. The rest of each reply's output is divided in proportion to characters, so those shares are estimates. Repair calls are included.

| Section | Calls | Input: cache write | Input: cache read | Input: uncached | Output | Reasoning | Lean code | Lean comments | JSON | Notes |
|---|---|---|---|---|---|---|---|---|---|---|
| 2104 correlation | 1 | 5,925 | 614,582 | 2 | 16,549 | 55% | 14% | 10% | 21% | 0% |
| 2104 results | 1 | 616,740 | 0 | 2 | 21,973 | 33% | 23% | 9% | 35% | 0% |
| 2104 solids | 2 | 46,132 | 1,229,164 | 4 | 73,837 | 29% | 34% | 6% | 30% | 0% |
| 2104 transition pressure | 2 | 14,420 | 1,229,164 | 4 | 19,951 | 30% | 26% | 17% | 27% | 1% |
| 2104 thermochemistry | 1 | 3,242 | 614,582 | 2 | 21,769 | 37% | 18% | 7% | 38% | 0% |
| 2103 §2.1.1 | 1 | 4,864 | 565,464 | 2 | 39,427 | 56% | 14% | 5% | 26% | 0% |
| 2103 §2.1.2 | 1 | 568,455 | 0 | 2 | 17,155 | 42% | 23% | 8% | 28% | 0% |
| 2103 §2.3 | 1 | 5,379 | 565,464 | 2 | 39,011 | 56% | 16% | 4% | 25% | 0% |
| 2103 §2.4 | 1 | 3,464 | 565,464 | 2 | 35,021 | 56% | 17% | 6% | 21% | 0% |
| **All** | 11 | 1,268,621 | 5,383,884 | 22 | 284,693 | 43% | 22% | 7% | 28% | 0% |

The JSON is mostly the observation list; the not-recorded and ambiguity lists are the rest.

### What a section costs with a cheaper writer

Prices are the harness table, imputed. These are arithmetic on measured sizes, not runs.

| Section | As run | As run, library already cached | Opus plans, Sonnet writes | Opus plans, Haiku writes | Paged planner, Sonnet writes | Paged planner, Haiku writes | Pages |
|---|---|---|---|---|---|---|---|
| 2104 correlation | 0.48 | 0.48 | 0.54 | 0.41 | 0.59 | 0.46 | 4 |
| 2104 results | 3.52 | 0.57 | 0.60 | 0.44 | 0.85 | 0.69 | 9 |
| 2104 solids | 1.95 | 1.95 | 1.30 | 1.03 | 1.87 | 1.60 | 16 |
| 2104 transition pressure | 0.72 | 0.71 | 0.47 | 0.35 | 0.53 | 0.40 | 4 |
| 2104 thermochemistry | 0.58 | 0.57 | 0.62 | 0.47 | 0.68 | 0.53 | 4 |
| 2103 §2.1.1 | 0.93 | 0.93 | 0.97 | 0.79 | 1.17 | 1.00 | 9 |
| 2103 §2.1.2 | 3.19 | 0.47 | 0.52 | 0.37 | 0.56 | 0.42 | 4 |
| 2103 §2.3 | 0.92 | 0.92 | 0.96 | 0.77 | 1.13 | 0.95 | 8 |
| 2103 §2.4 | 0.83 | 0.83 | 0.85 | 0.68 | 0.91 | 0.74 | 5 |
| **All** ($) | 13.11 | 7.42 | 6.82 | 5.31 | 8.30 | 6.79 | 63 |

Assumptions:

- **Planner.** Opus at the same reasoning tokens as measured, writing the measured JSON as its plan. Whether it reasons less without writing Lean is unknown. The JSON does not carry the claims, so a real plan would be longer.
- **Writer.** Input is the core, unit definitions, the definitions of the words used, the section and the plan (45k–72k tokens). Output is the measured Lean. No writer reasoning and no repair is counted, so writer columns are floors. Writer reasoning equal to the Lean's length would add about $0.63 (Sonnet) or $0.03 (Haiku) over all nine.
- **Paged planner.** The index and definitions are removed from the constant part, leaving about 96k–128k tokens. Pages are 25 index lines (about 2.1k tokens), one search per slot, down to the deepest used word. It then reads only the definitions of the words used. It never reads a wrong definition, so this is a floor too.
- **One-off costs per paper, excluded from all cached columns.** Writing the full 6a constant part to cache cost $3.08 (2104) and $2.84 (2103). The paged constant part would cost about $0.62 and $0.49.
- **Not measured.** Whether a cheaper writer produces Lean that compiles, or a paged planner picks the same words.

With the library cached, reading all 615k tokens costs $0.12 a call. Paging writes 11k–44k new tokens at the write price over several turns, so per section it comes out dearer than the cached whole library. It saves on the one-off write.

## 2. Library use

Slot is how Opus used the word. "Part" is a field type, enum or helper. The search is the count of distinct shared tokens between (section text + observation quote) and (word name + doc as the index showed it, truncated). Each word takes its best rank over the observations that use it, so these ranks are slightly optimistic. Rank is within the words the library marks for that slot: subject 81, property 311, conditions 72, method 57, unit 26. Parts rank among the 944 unmarked words.

| Section | Words | Subject | Property | Conditions | Method | Part | Unit | Top 10/25/50/100 | Same, IDF-weighted |
|---|---|---|---|---|---|---|---|---|---|
| 2104 correlation | 20 | 2 | 2 | 1 | 0 | 12 | 3 | 6/11/14/14 | 4/10/14/14 |
| 2104 results | 16 | 1 | 1 | 1 | 1 | 9 | 3 | 2/6/9/13 | 2/6/8/10 |
| 2104 solids | 30 | 2 | 5 | 3 | 2 | 14 | 4 | 5/12/14/20 | 5/12/15/19 |
| 2104 transition pressure | 10 | 1 | 1 | 1 | 1 | 5 | 1 | 4/6/7/7 | 4/6/7/7 |
| 2104 thermochemistry | 14 | 1 | 1 | 1 | 1 | 9 | 1 | 3/6/7/7 | 2/6/7/9 |
| 2103 §2.1.1 | 23 | 1 | 5 | 2 | 1 | 11 | 3 | 10/12/16/16 | 9/12/15/16 |
| 2103 §2.1.2 | 18 | 1 | 2 | 1 | 2 | 10 | 2 | 7/12/13/14 | 7/13/13/14 |
| 2103 §2.3 | 29 | 1 | 6 | 1 | 1 | 14 | 6 | 8/15/18/21 | 6/14/20/21 |
| 2103 §2.4 | 18 | 2 | 4 | 0 | 0 | 7 | 5 | 7/10/11/13 | 8/10/12/14 |

By slot, all sections:

| Slot | Pairs | Top 10 | Top 25 | Top 50 | Top 100 |
|---|---|---|---|---|---|
| subject | 12 | 3 | 9 | 12 | 12 |
| property | 27 | 12 | 17 | 18 | 23 |
| conditions | 11 | 6 | 11 | 11 | 11 |
| method | 9 | 3 | 6 | 9 | 9 |
| unit | 28 | 14 | 28 | 28 | 28 |
| part | 91 | 14 | 19 | 31 | 42 |
| **All** | 178 | 52 | 90 | 109 | 125 |

- **Pages.** At 25 a page, one page holds 90 of 178 pairs, two hold 109 and four hold 125. The deepest slot-marked word needs 11 pages (`W3b.MaterialCount`, rank 252).
- **Parts come with their parent.** Of 150 non-unit pairs, 59 are slot words and 69 are named in the definition of one of those (directly or through another part). The other 22 are mostly `paperSource`, `bulkS`, `monoS` and `gigapascal`, plus `Thickness`, `MagnetoOpticalMeasurement`, `ExcitonLifetime` and `ExcitonStateLabel`, which Opus composed into tuples or lists. Of the 59 slot words, 24 / 43 / 50 / 55 are in the top 10 / 25 / 50 / 100.
- **Quote-only query.** Dropping the section text does better: 80 / 106 / 135 / 137 of 178.
- **Whole index, no slot filter.** 26 / 58 / 67 / 80 of 178.
- **The target papers' own earlier words.** The 6a index still held words from the earlier formalisations of these two papers (`Jana2021.*`, `Arora2021.*`). 2104 sections use 3–7 of them each, 2103 sections 1–2. A planner on an unread paper would not have them.

Every word with its rank is in the last section.

## 3. Definitions

"Needed" is read off the Lean: did it build the structure, name a constructor or a field? Opus had all definitions in front of it, so this says what the code depends on, not what Opus read.

| What the use needed | Distinct words |
|---|---|
| Name and doc only (an empty marker type, or a type used only as a type) | 10 |
| A signature, which the index's type column shows (helper functions and source constants) | 5 |
| Fields or constructors, all shown in the index line's member list | 60 |
| Member list cut by the 200-character cap, used members still shown (`Borlido2020.Xc`) | 1 |
| Member list cut, used members hidden (`CarrierState.ParticleKind`) | 1 |
| Unit words (name plus the scale argument, which the unit definitions give) | 12 |

- Name and doc only: `BandGapDataset.Fidelity`, `ExchangeEnhancementFactor.Variable`, `Solid2021`, `GeneralizedKohnShamGap`, `ExperimentalBandGap`, `ExperimentalConditions2`, `PhaseTransitionPressure`, `ExcitonLifetime`, `ExcitonBindingEnergy`, `DielectricConstant`.
- The full definition (doc comments per field, argument types in full) was strictly needed for one word, by member names. Argument types the capped list shortens were not checked separately.
- Name and doc **without** the member list would not have been enough for 62 of the 89.

| Section | Name+doc | Signature | Index member list | List cut | Unit |
|---|---|---|---|---|---|
| 2104 correlation | 2 | 1 | 14 | 0 | 3 |
| 2104 results | 1 | 1 | 11 | 0 | 3 |
| 2104 solids | 5 | 3 | 17 | 1 | 4 |
| 2104 transition pressure | 2 | 3 | 4 | 0 | 1 |
| 2104 thermochemistry | 1 | 1 | 11 | 0 | 1 |
| 2103 §2.1.1 | 0 | 1 | 18 | 1 | 3 |
| 2103 §2.1.2 | 1 | 1 | 13 | 1 | 2 |
| 2103 §2.3 | 2 | 1 | 19 | 1 | 6 |
| 2103 §2.4 | 0 | 1 | 11 | 1 | 5 |

The definitions of the words a section uses total 6k–21k characters (3k–10k tokens), against about 368k tokens for all definitions.

## 4. New words

The difference is Opus's own, shortened. The call is mine.

| Word (section) | Opus's difference from the nearest words | Call |
|---|---|---|
| `FunctionalConstants` (correlation) | `CorrelationLinearResponseParameter` names one coefficient; `MetaGGAFunctional` carries no constants | **Too specific.** No observation uses it |
| `SurfaceQuantity` + `SurfaceQuantityError` (results) | `ErrorStatistic.Benchmarked` has no surface or adsorption energy; `MeanAbsoluteError` has no relative kind | **Needed.** The index has neither quantity. The solids call recorded the same cells as `unspecified` |
| `jPerM2` (results) | No unit has the dimension of a surface energy | **Needed** |
| `jPerM2` (solids) | same | **Duplicate** of the other call's |
| `LatticeOrigin` (solids) | none stated | **Duplicate** of `BandGapConditions.LatticeSource` but for one value (optimised with another functional) |
| `GapConditions` (solids) | `BandGapConditions` has the functional only as a string and no spin-orbit field | **Mostly duplicate.** Only the spin-orbit flag is new |
| `PtConditions` (transition pressure) | `Conditions2021` cannot say a temperature correction was applied | **Needed** |
| `LowestEnergyPolymorph` (transition pressure) | `PhaseEnergyDifference` needs two phases and a number; `EnergyOrderingCorrect` is about whole orderings | **Needed** |
| `StatedUncertainty` (§2.1.1) | No word holds the ± of an arbitrary value | **Needed** |
| `GFactorTerm` + `.Term` (§2.1.1) | `GFactor` is the total; `OrbitalMagneticMoment` is in J/T and orbital only | **Needed** |
| `ExcitonLifetimeRatio` (§2.1.2) | `ExcitonLifetime` holds one absolute lifetime | **Needed** |
| `ExcitonReducedMass` (§2.3) | `EffectiveMass` is the total mass; `EffectiveMass2` one carrier | **Needed** |
| `ExcitonReducedMass` (§2.4) | same | **Duplicate** of §2.3's |
| `ScreeningLength` (§2.3) | Interlayer distances and exciton radius are other lengths | **Needed** |
| `CitedRoute` + `Route` (§2.4) | `LiteratureCopyMethod` has one reference and no route | **Duplicate** in part; only the route is new |
| `Setting` + `Environment` (§2.4) | `ExperimentalConditions` has no substrate or thickness | **Duplicate** in part; the substrate is what is missing |
| `DielectricConstantComponent` + `DielectricComponent` (§2.4) | `DielectricConstant` does not name the tensor component | **Too specific.** One component and "unstated" |

## 5. Cited values

| Section | Records | From other papers | Where the source went | Method word on those | `kind` |
|---|---|---|---|---|---|
| 2104 correlation | 8 | 0 | | | |
| 2104 results | 54 | 28 | `source` uid, 2 distinct | `Hasnip2014.Method` | summary 28 |
| 2104 solids | 146 | 60 | `source` uid, 22 distinct | `Hasnip2014.Method` 35, `ExperimentalMeasurement` 25 | summary 35, measurement 25 |
| 2104 transition pressure | 34 | 18 | `source` uid, 2 distinct | `Hasnip2014.Method` 10, empty 8 | simulation 10, measurement 8 |
| 2104 thermochemistry | 51 | 34 | `source` uid, 1 | `Hasnip2014.Method` | simulation 32, summary 2 |
| 2103 §2.1.1 | 50 | 33 | `source` uid = paper id + reference number, 5 distinct | magneto-optical list or model estimate | measurement 31, simulation 2 |
| 2103 §2.1.2 | 20 | 20 | **JSON text only**; Lean `source` is the review | magneto-optical measurement or empty | measurement 17, simulation 3 |
| 2103 §2.3 | 48 | 47 | `source` uid, 11 distinct | `ExperimentalMeasurement` with `reference` | measurement 40, summary 4, simulation 3 |
| 2103 §2.4 | 37 | 35 | **`CitedRoute.references`**; Lean `source` is the review | Opus's `CitedRoute` | copy 35 |
| **All** | 448 | 275 | | | |

- `W3c.LiteratureCopyMethod` was used 0 times. The pipeline used it and `kind := copy` heavily.
- `kind := copy` is on 36 records: 35 in §2.4 and 1 in the solids section. Elsewhere cited values carry the kind of the original work. Opus's ambiguity lists say a copy with nothing to derive from fails `Obs.WellFormed`.
- No cited record has a `derivedFrom` link.
- Source numbers are invented per call. Patra 2019 is `100155140` (results), `900000104` (solids) and `1019155140` (thermochemistry).
- Three different conventions for "where this came from" across nine calls.

## 6. Approach

**Shape of every reply.** One Lean file, then one JSON block, no prose (the two repairs add two or three sentences). The reasoning text is not in the saved replies, so the order of thought is unknown; what follows is the order on the page.

**Order in a file.** A header saying what the section holds and which readings are doubtful; sources; slot instances for library words; new words with "New because"; unit abbreviations; subjects and properties; a record type abbreviation and a small builder function; then one line per record; then relations and claims. 446 of 448 records are written through a builder.

**Grouping.** By table where there is one: in the table's row and column order, with shared parts (subject list, conditions per column) named once. In prose sections, by the text's topic, with a heading for each.

**Relations and claims.** Each sentence of comparison becomes a theorem over the records' values, usually closed by `decide`. A vague word ("close", "in line with") usually becomes a definition with a tolerance parameter, left open; in a few places Opus picked a tolerance and proved it. A sentence with two readings gets both.

### Excerpts, two per section

**2104 correlation**
```lean
structure FunctionalConstants where
  xc : Jana2021.MetaXc2021
  part : String
  constants : List (String × ℚ)
```
```lean
def claimInLineWithScan (tolTenthsMHa : Nat) : Prop :=
  absDiff maeRmggac.value.v maeScan.value.v ≤ tolTenthsMHa
```

**2104 results** (a unit conflict in the table, recorded both ways)
```lean
def surfMaeScanA : Rec SurfaceQuantityError uJ2 := mk 37 surf111 surfAbs .scan 48 patra
def surfMaeScanB : Rec SurfaceQuantityError uEV2 := mk 40 surf111 surfAbs .scan 48 patra
```
```lean
theorem gap_mae_mare_opposite :
    gapMaeRmggac.value.v < gapMaeMggac.value.v ∧ gapMaeMggac.value.v < gapMaeScan.value.v ∧
    gapMareScan.value.v < gapMareMggac.value.v ∧ gapMareMggac.value.v < gapMareRmggac.value.v := by
```

**2104 solids**
```lean
def bulkC (x : Jana2021.MetaXc2021) : GapConditions := ⟨x, .rpaCited, some true⟩
def br_HfS2 : GapObs := gapObs 98 (Jana2021.bulkS "HfS2") (bulkC .rmggac) 150
```
```lean
/-- The paper's Table ta3 claim "in all the cases MGGAC and rMGGAC predict the band gaps better
than SCAN" fails for bulk WS2 (rMGGAC error 0.21 eV against SCAN's 0.17 eV). -/
theorem bulk_WS2_rmggac_not_better :
```

**2104 transition pressure** ("SCAN performs better", two readings)
```lean
def ScanBestOverall : Prop :=
  sumErr (fun r => r.2.1) < sumErr (fun r => r.2.2.2) ∧
  sumErr (fun r => r.2.1) < sumErr (fun r => r.2.2.1)
```
```lean
theorem not_scanBetterEachSolid : ¬ ScanBetterEachSolid := by
```

**2104 thermochemistry** (the printed total checked against its rows)
```lean
abbrev MeanWithinRounding (t : MaeObs) (xs : List MaeObs) : Prop :=
  ((xs.length : Int) * t.value.v - sumV xs).natAbs ≤ xs.length
```
```lean
theorem rmggac_worse_than_mggac_mgt : sumV mgtMggac < sumV mgtRmggac := by decide
```

**2103 §2.1.1** (lost minus signs: both readings)
```lean
theorem moS2_readings : moS2N.value.v = - moS2P.value.v := by decide
```
```lean
theorem aAtom_from_moments : aAtomP.value.v = 100 * (momP.value.v - momN.value.v) := by decide
```

**2103 §2.1.2** (a garbled "≈ or <" symbol)
```lean
/-- Reading B: the splitting is below 1 meV. -/
def splitBelow : ... PUnit.unit PUnit.unit 1 .measurement .below
```
```lean
def ClaimMoS2Deviates : Prop :=
  Organum.absDiff gDarkWSe2.value.v gDarkAtomic.value.v <
    Organum.absDiff gDarkMoS2.value.v gDarkAtomic.value.v ∧ ...
```

**2103 §2.3**
```lean
def tMoS2m202 := tabMass 27 hMoS2 202 275
def tMoS2m130 := tabMass 28 hMoS2 130 260
```
```lean
theorem wse2_mu_131_repeated :
    mu131High.value = muFit131.value ∧ muFit131.value = tWSe2m131.value := ⟨rfl, rfl⟩
```

**2103 §2.4**
```lean
def tab (r : Nat) : CitedRoute := ⟨[r], .lowFieldDiamagneticShift⟩
```
```lean
/-- Open claim: the dielectric environment causes the difference in RMS radius. It is stated
here and not proved. -/
def EnvironmentCausesRadiusChange : Prop :=
```

### Things Opus did that the pipeline never did

Checked against the four saved 5f reads (`5f/read_r1`, `read_r2`).

| Opus | Pipeline (5f) |
|---|---|
| Recorded one sentence or cell under two readings | No item has more than one record |
| Composed library words into tuple or list types (state × label; conditions × thickness) | No product types in any record |
| Linked records with `derivedFrom` | No links |
| Claims over a whole list or a sum (`∀ v ∈ [...]`, recomputed totals) | No claim statement uses a list, sum or `∀` |
| Left a claim open with the tolerance as a parameter | No parameterised claim |
| Stated which of two readings of a sentence holds and which fails | No claim names a reading |

Opus also encoded categorical statements (sign of an error, stable polymorph, visibility) as records and flagged a conflict between a table's header and caption; I did not check the pipeline for these.

Not new: the pipeline also disproved some claims (1–4 per read) and recorded ranges and bounds.

## Every word used, with its rank

Pool is the number of words it was ranked among. Section labels: corr, results, solids, pt, thermo are 2104; numbers are 2103.

| Slot | Word | Pool | Rank by section |
|---|---|---|---|
| subject | `Jana2021.Solid2021` | 81 | solids 27, pt 12 |
| subject | `Pal2021.Compound` | 81 | 2.4 41 |
| subject | `W3b.BandGapDataset` | 81 | corr 9, results 12, solids 4, thermo 20 |
| subject | `W3b.CarrierState` | 81 | 2.1.1 33, 2.1.2 14, 2.3 14, 2.4 6 |
| subject | `W3b.FunctionalSubject` | 81 | corr 19 |
| property | `Arora2021.ExcitonBindingEnergy` | 311 | 2.3 24 |
| property | `Borlido2020.GeneralizedKohnShamGap` | 311 | solids 52 |
| property | `Jana2021.PhaseTransitionPressure` | 311 | pt 2 |
| property | `W3b.DarkBrightSplitting` | 311 | 2.1.1 1, 2.1.2 1 |
| property | `W3b.DiamagneticShift` | 311 | 2.4 6 |
| property | `W3b.DielectricConstant` | 311 | 2.3 24 |
| property | `W3b.ErrorStatistic` | 311 | corr 8, results 121, solids 25, thermo 6 |
| property | `W3b.ExchangeEnhancementFactor` | 311 | corr 34 |
| property | `W3b.GFactor` | 311 | 2.1.1 10, 2.1.2 8 |
| property | `W3b.MaterialCount` | 311 | solids 252 |
| property | `W3b.OrbitalMagneticMoment` | 311 | 2.1.1 4 |
| property | `W3b.PredictionError` | 311 | solids 52 |
| property | `W3b.RydbergStateNumber` | 311 | 2.3 24 |
| property | `W3c.DiamagneticShiftRatio` | 311 | 2.4 2 |
| property | `W3c.ExcitonDetectability` | 311 | 2.1.1 124 |
| property | `W3c.ExcitonRadiusState` | 311 | 2.4 11 |
| property | `W3c.ExcitonicValleyCoherenceDecayTime` | 311 | 2.3 81 |
| property | `W3c.ExperimentalBandGap` | 311 | solids 4 |
| property | `W3c.HighFieldLimitCrossover` | 311 | 2.3 10 |
| property | `W3c.LandauQuantizationEnergy` | 311 | 2.3 81 |
| property | `W3c.LowerConductionBandGFactor.Family` | 311 | 2.1.1 124 |
| property | `W3c.PercentDeviation` | 311 | 2.4 56 |
| conditions | `Borlido2020.Xc` | 72 | solids 7 |
| conditions | `Jana2021.Conditions2021` | 72 | corr 16, results 12, solids 13, pt 4, thermo 13 |
| conditions | `W3b.ExperimentalConditions` | 72 | 2.1.1 1, 2.1.2 1, 2.3 1 |
| conditions | `W3b.ZeroFieldConditions` | 72 | 2.1.1 3 |
| conditions | `W3c.ExperimentalConditions2` | 72 | solids 19 |
| method | `Hasnip2014.Method` | 57 | results 42, solids 12, pt 9, thermo 22 |
| method | `W3b.ExperimentalMeasurement` | 57 | solids 33, 2.3 31 |
| method | `W3b.MagnetoOpticalMeasurement` | 57 | 2.1.2 5 |
| method | `W3b.ModelEstimate` | 57 | 2.1.1 7, 2.1.2 15 |
| part | `Arora2021.paperSource` | 944 | 2.1.1 820, 2.1.2 770, 2.3 827, 2.4 769 |
| part | `Capelle2006.DftMethod` | 944 | results 679, solids 52, pt 31, thermo 103 |
| part | `Jana2021.MetaXc2021` | 944 | corr 5, results 8, solids 7, pt 1, thermo 6 |
| part | `Jana2021.bulkS` | 944 | solids 347, pt 237 |
| part | `Jana2021.gigapascal` | 944 | pt 237 |
| part | `Jana2021.monoS` | 944 | solids 848 |
| part | `Jana2021.paperSource` | 944 | corr 807, results 679, solids 601, pt 641, thermo 635 |
| part | `W3b.BandGapDataset.Fidelity` | 944 | corr 506, results 33, solids 88, thermo 233 |
| part | `W3b.BandGapDataset.MemberKind` | 944 | corr 807, results 96, solids 347, thermo 635 |
| part | `W3b.BandGapDataset.Order` | 944 | corr 255, results 96, solids 347, thermo 635 |
| part | `W3b.BandGapDataset.Role` | 944 | corr 123, results 33, solids 51, thermo 46 |
| part | `W3b.CarrierState.Host` | 944 | 2.1.1 42, 2.1.2 14, 2.3 8, 2.4 4 |
| part | `W3b.CarrierState.ParticleKind` | 944 | 2.1.1 373, 2.1.2 450, 2.3 200, 2.4 446 |
| part | `W3b.CorrelationEnergyPerElectron` | 944 | corr 23 |
| part | `W3b.CorrelationEnergyPerElectron.Scope` | 944 | corr 9 |
| part | `W3b.DarkBrightSplitting.Pair` | 944 | 2.1.1 42, 2.1.2 6 |
| part | `W3b.ErrorStatistic.Benchmarked` | 944 | corr 255, results 96, solids 176, thermo 103 |
| part | `W3b.ErrorStatistic.Kind` | 944 | corr 35, results 96, solids 182, thermo 103 |
| part | `W3b.ExchangeEnhancementFactor.Locus` | 944 | corr 35 |
| part | `W3b.ExchangeEnhancementFactor.Variable` | 944 | corr 9 |
| part | `W3b.ExperimentalConditions.FieldDirection` | 944 | 2.1.1 42, 2.1.2 14, 2.3 33 |
| part | `W3b.ExperimentalConditions.SampleEnvironment` | 944 | 2.1.1 228, 2.1.2 225, 2.3 354 |
| part | `W3b.ExperimentalConditions.Temperature` | 944 | 2.1.1 373, 2.1.2 450, 2.3 354 |
| part | `W3b.ExperimentalMeasurement.Technique` | 944 | solids 347, 2.3 354 |
| part | `W3b.GFactor.Direction` | 944 | 2.1.1 8, 2.1.2 6 |
| part | `W3b.MagnetoOpticalMeasurement` | 944 | 2.1.1 5 |
| part | `W3b.MaterialCount.Item` | 944 | solids 347 |
| part | `W3b.PredictionError.Summary` | 944 | solids 51 |
| part | `W3b.Thickness` | 944 | 2.1.1 9, 2.4 112 |
| part | `W3c.ExcitonDetectability.Outcome` | 944 | 2.1.1 576 |
| part | `W3c.ExcitonLifetime` | 944 | 2.1.2 60 |
| part | `W3c.ExcitonLifetime.Kind` | 944 | 2.1.2 31 |
| part | `W3c.ExcitonRadiusState.Orbital` | 944 | 2.4 51 |
| part | `W3c.ExcitonStateLabel` | 944 | 2.3 114 |
| part | `W3c.ExcitonStateLabel.Orbital` | 944 | 2.3 113 |
| part | `W3c.ExcitonStateLabel.Principal` | 944 | 2.3 113 |
| part | `W3c.HighFieldLimitCrossover.FieldDependence` | 944 | 2.3 15 |
| part | `W3c.HighFieldLimitCrossover.Label` | 944 | 2.3 66 |
| part | `W3c.HighFieldLimitCrossover.ShiftDirection` | 944 | 2.3 33 |
| part | `W3c.PercentDeviation.Comparison` | 944 | 2.4 112 |
| part | `W3c.PercentDeviation.Quantity` | 944 | 2.4 112 |
| part | `W3c.RydbergStateEnergyVsField.FieldSpec` | 944 | 2.3 15 |
| unit | `W3c.BohrMagneton` | 26 | 2.1.1 17 |
| unit | `W3c.Dimensionless` | 26 | corr 19, solids 18, pt 14, 2.1.1 17, 2.1.2 17, 2.3 8, 2.4 18 |
| unit | `W3c.ElectronMass` | 26 | 2.3 1, 2.4 1 |
| unit | `W3c.Femtosecond` | 26 | 2.3 8 |
| unit | `W3c.GigaPascal` | 26 | results 3, solids 6 |
| unit | `W3c.KilocaloriePerMole` | 26 | thermo 1 |
| unit | `W3c.MilliAngstrom` | 26 | results 16, solids 18 |
| unit | `W3c.MilliElectronVolt` | 26 | 2.1.1 2, 2.1.2 2, 2.3 2, 2.4 6 |
| unit | `W3c.MilliHartreePerElectron` | 26 | corr 1 |
| unit | `W3c.Nanometer` | 26 | 2.3 8, 2.4 6 |
| unit | `W3c.Percent` | 26 | corr 19, results 16, solids 18, 2.4 18 |
| unit | `W3c.Tesla` | 26 | 2.3 19 |
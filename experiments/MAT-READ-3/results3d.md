# MAT-READ-3d, one read: 2104.10991 r1

Written for: Thomas. One paper, one read (r1), same stage-1 labels as 3c. Ceiling $1.60 projected, hard guard $1.90. Code of d7374c7, no change made. Two reads were not run, so agreement is not measured.

## Answer

3d keeps 19 of 258 numbers (7.4%) against 8 of 258 (3.1%) in 3c r1. More are kept, but 195 of the 258 are lost at "no compile after repair", a status 3c had at 0. "Word not definable" fell from 231 to 16, as predicted. "No compile" did not fall; it is now the main loss.

Records written 27, of which the judge called 8 'different' (29.6%; 3c: 0 of 21).

## MAT-READ-3d tables (3c against 3d, same papers, same stage-1 labels)

Papers: 2104.10991; reads: r1

| Measure | 3c r1 | 3d r1 |
|---|---|---|
| Numbers (data or both) | 258 | 258 |
| Kept (record or condition of record) | 8 | 19 |
| Coverage per number | 3.1% | 7.4% |
| status: condition of lost record | 0 | 4 |
| status: failed check | 13 | 8 |
| status: no compile after repair | 0 | 195 |
| status: no value stated | 6 | 0 |
| status: out of scope | 0 | 16 |
| status: record | 8 | 19 |
| status: word not definable | 231 | 16 |
| Records written / judged 'different' | 21 / 0 | 27 / 8 |
| Judge 'different' rate | 0.0% | 29.6% |
| $ of the read (imputed) | 0.21 | 0.31 |

| 3d, per read | 2104.10991 r1 |
|---|---|
| roles from stage 2 | {"observation": 238, "condition": 4, "not a value": 16} |
| word proposals | 20 |
| unit proposals | 1 |
| methods text found (chars) | 1500 |
| cells with glued citations (counted, not split) | 0 |
| compile rounds (checked / failing) | 222/195; 0/0 |
| records module compiled | True |
| unit check of records (ok / wrong / unchecked) | 11/0/16 |
| claims: proved / disproved / open / other | 0/0/0/38 |

Definition passes and grouping (imputed $): 0.3403; whole round: 0.6503.

### 10 numbers 3d lost (seed 0)

- 2104.10991 r1 T6r1c12.v1 "1.55158": **no compile after repair**; stage 4: MonolayerCompound.MoSe2 is undeclared; W3c.BandGapConditions.LatticeSource has no constructor literature; the literature reference 158 is unverified.
  > Monolayersb h-BN 5.80151, | 6.00152 | 4.80 | 5.39 | 5.33 | MoS2 1.86153, 1.80154, | 2.16155 | 1.83 | 1.78 | 1.80 | MoSe2 1.54156, 1.58157, | 1.55158 | 1.53 | 1.48 | 1.49 | MoTe2 1.10159,160, | 1.02161 | 1.12 | 1.08 | 1.09 | WS2 1.58162, | 1.57163 | 1.71 | 1.85 | 1.87 | WSe2 1.66164,165 | 1.41 | 1.51
- 2104.10991 r1 S110.v5 "0.28": **no compile after repair**; stage 4: W3b.MeanAbsoluteError.Scope has no constructor bulkSolids40; the literature reference 77 is unverified.
  > [FIG. 6] Shown is the calculated versus experimental band gap for SCAN and rMGGAC functionals for 40 bulk solids considered in this work. We do not show MGGAC as its band gaps are practically same as rMGGAC. GGA PBEsol (MAE 0.25 eV/atom) 142 and TM meta- GGA semilocal functionals (MAE 0.28 eV/atom)7
- 2104.10991 r1 T3r19c3.v1 "1.20": **word not definable**; stage 4: The property word W3b.MeanAbsoluteError has fields quantity, reference and scope whose enumeration values are not given in the definitions, so the property expression cannot be written faithfully. The
  > S22o | 0.92 | 1.20 | 1.61
- 2104.10991 r1 T6r1c25.v1 "1.87": **no compile after repair**; stage 4: MonolayerCompound.WS2 is undeclared; W3c.BandGapConditions.LatticeSource has no constructor rpaCalculated; Jana2021.MetaXc2021.rMGGAC is undeclared.
  > Monolayersb h-BN 5.80151, | 6.00152 | 4.80 | 5.39 | 5.33 | MoS2 1.86153, 1.80154, | 2.16155 | 1.83 | 1.78 | 1.80 | MoSe2 1.54156, 1.58157, | 1.55158 | 1.53 | 1.48 | 1.49 | MoTe2 1.10159,160, | 1.02161 | 1.12 | 1.08 | 1.09 | WS2 1.58162, | 1.57163 | 1.71 | 1.85 | 1.87 | WSe2 1.66164,165 | 1.41 | 1.51
- 2104.10991 r1 T1r5c5.v1 "0.90": **no compile after repair**; stage 4: Jana2021.MetaXc2021.rMGGAC is undeclared; the unit word W3c.Dimensionless disagrees with the eV unit used in the record.
  > HfSe2 | 1.13 | 0.68 | 0.92 | 0.90
- 2104.10991 r1 S59.v5 "3.4": **no compile after repair**; stage 4: W3b.MeanAbsoluteError.Quantity, Reference and Scope have no constructors named correlationEnergyPerElectron, exactOrFCI or atomsAndIons25; Jana2021.MetaXc2021.rMGGAC is undeclared.
  > [FIG. 2] Exchange-correlation energy in the low-density limit for spin-polarized one electron Gaussian density. TABLE I. Error statistics (mean absolute error (MAE) and mean absolute relative error (MARE)) of the correlation en- ergy per electron (Ec/N in mHa) for 25 atoms and ions. Full results are
- 2104.10991 r1 S97.v41 "10.5": **no compile after repair**; stage 4: MeanAbsoluteRelativeError.Benchmarked.surfaceEnergy is not a known identifier; Jana2021.MetaXc2021.MGGAC is undeclared.
  > SCAN MGGAC rMGGAC Lattice constants MAE (m˚A) 38 51 38 MARE (%) 0.81 1.09 0.81 MAE of LC20 (m˚A) 25 45 30 Bulk moduli MAE (GPa) 7.5 11.5 8.5 MARE (%) 6.3 11.2 8.8 MAE of BM20 (GPa) 4.2 10.0 4.6 Cohesive energies MAE (eV/atom) 0.19 0.36 0.30 MARE (%) 4.80 9.29 8.11 MAE of COH20 (eV/atom) 0.11 0.38 0.
- 2104.10991 r1 T2r3c3.v1 "10.4": **no compile after repair**; stage 4: Jana2021.MetaXc2021.SCAN is undeclared (used in both conditions and method).
  > Ge | 10.6 | 10.4 | 15.8 | 13.7
- 2104.10991 r1 T1r11c4.v1 "0.80": **failed check**; flagged by stage 6: judge
  > ZrSe2 | 1.2 | 0.51 | 0.80 | 0.76
- 2104.10991 r1 T1r4c4.v1 "1.51": **failed check**; flagged by stage 6: judge
  > HfS2 | 1.96 | 1.29 | 1.51 | 1.50

## precheck.json and projection.json

- precheck: spent 0.158; 20 word proposals, 1 unit proposal, 280 live items; stage 2 roles on 258 numbers: 238 observation, 4 condition, 16 not a value; projected_upper 1.42.
- projection: 20 concepts at $0.02, spent 0.178, stages 4-6 0.84, total projected 1.42 against ceiling 1.6; go = true. The run did not stop.

## The 10 lost numbers: stage 2's role

Seven of the ten are "no compile after repair", one "word not definable", two "failed check" (judge). Every lost number carries the role observation from stage 2. Where the role looks wrong:

- T6r1c12 "1.55158": the cell is the value 1.55 glued to citation 158 ("1.55158"). Role observation is right, the value text is wrong. The report counts 0 glued cells, so the glue is not detected here.
- T6r1c25 "1.87": observation is right. The failure is in the words (undeclared WS2 and rMGGAC, a missing constructor), not the role.
- S110.v5 "0.28": observation is right (MAE of TM meta-GGA, 0.28 eV/atom). The source text sits next to citation 77, which the compile treats as unverified.
- T3r19c3 "1.20", T1r5c5 "0.90", T2r3c3 "10.4", T1r11c4 "0.80", T1r4c4 "1.51": table cells, observation plausible. Losses come from words and compile (undeclared SCAN and rMGGAC, a mismatched dimensionless unit word on 0.90), or from the judge.
- S59.v5 "3.4": from a figure and table caption on error statistics for 25 atoms and ions in mHa. Observation is plausible. I did not check which table column "3.4" is.
- S97.v41 "10.5": from a run-together table of MAE and MARE rows. Observation is plausible, but the row and column cannot be told from the flattened text, so a wrong measure or a MAE/MARE mixup is possible. Not checked against the PDF.

None of the 10 is clearly a wrong role. I only compared against the printed context, not the PDF.

## Why the rest are lost

195 of 258 fail the compile after repair. In the 7 shown the causes are undeclared words and missing constructors (Jana2021.MetaXc2021.SCAN/MGGAC/rMGGAC undeclared in 4 of 7, MonolayerCompound.MoSe2/WS2 undeclared in 2, missing constructors in W3b.MeanAbsoluteError and W3c.BandGapConditions.LatticeSource in 3), and literature references unverified. Compile rounds 222 checked, 195 failing. The repair step cannot declare the missing words.

## spend.json

{"total": 0.6503, "pass": 0.3403, "phase": "done"} (imputed $). The read itself cost $0.31. Session token use was not measured separately.

## Rerun after the compile fix (sub)

Written for: Thomas. Same read (2104.10991 r1), stage 2 and the definitions reused from the first 3d run (`ORG3D_REUSE=1`), stages 4-6 run again on the subscription route (`ORG_ROUTE=sub`, `ORG3D_JOBS=2`) with the code of 3bfb599 (definitions with full names, repair sees them, unglued citations). Output: `~/organum-data/mat-read-3/3d1/rerun`. The route and the code both changed, so the table cannot say which one moved the numbers.

| Measure | 3c r1 | 3d r1 (first) | 3d r1 rerun (sub) |
|---|---|---|---|
| Numbers (data or both) | 258 | 258 | 258 |
| Kept (record or condition of record) | 8 | 19 | 170 |
| Coverage per number | 3.1% | 7.4% | 65.9% |
| status: record | 8 | 19 | 174 |
| status: condition of lost record | 0 | 4 | 4 |
| status: failed check | 13 | 8 | 25 |
| status: no compile after repair | 0 | 195 | 15 |
| status: word not definable | 231 | 16 | 24 |
| status: out of scope | 0 | 16 | 16 |
| Records written / judged 'different' | 21 / 0 | 27 / 8 | 199 / 16 |
| Judge 'different' rate | 0.0% | 29.6% | 8.0% |
| Compile rounds checked / failing | | 222 / 195 | 214 / 45, then 30 / 0 |
| Unit check of records (ok / wrong / unchecked) | | 11/0/16 | 77/9/113 |
| $ of the read (imputed) | 0.21 | 0.31 | 0.79 |

(The "kept" row counts 4 more numbers than "record" in the first column's source table only through "condition of record"; the rerun's 170 is what the report prints as kept, against 174 + 4 statuses. I did not reconcile the two counts.)

Unglued citations: 0 cells (glued_cells and unglued are both empty in the rerun's log), so none was split in this read.

Tokens of the rerun (all `claude -p`, subscription): s4 Haiku 11 calls, s5 Haiku 43, s6 Haiku 9, s6 Sonnet 9 (72 calls; about 1.24M cache-write tokens, 0.19M output). Imputed $0.786. Subscription % used: not measured; `claude -p` replies carry no quota figure and the weekly percentage is only on the account's usage page. Steps 1-2 added about $0.017 imputed more.

### The remaining compile losses: 15 of 258 (first 5 in item order)

All 15 are the same two causes: `Organum.Subject W3c.MGGACFunctional` has no instance (the S26/S27/S65 values, 7 numbers) and the same kind of failure on the T2r2/T2r3 pressure cells (8 numbers). The first 5:

1. S26.v1 "1.174": `Check.lean:454:16: error(lean.synthInstanceFailed): failed to synthesize instance of type class Organum.Subject W3c.MGGACFunctional`
2. S26.v2 "1.174": `Check.lean:475:16: ... failed to synthesize instance of type class Organum.Subject W3c.MGGACFunctional`
3. S26.v3 "1": same message, `Check.lean:475:16`
4. S26.v5 "0.937": same message, `Check.lean:475:16`
5. S27.v1 "0.030": same message, `Check.lean:475:16`

The five are one failure (a functional word used in the subject slot), not five. The list of all 15 ids is in the rerun's read_r1 json.

### Route and label check (same session)

- 3 live calls: Haiku (2 in, 4 out, 855 cache-write; $0.00011), Sonnet (2 in, 4 out, 833 cache-write; $0.0021), repair loop on Haiku (2 calls, 4 in, 15 out, 1857 cache-write; $0.00024). Every call carries about 850 cache-write tokens of CLI overhead even with the minimal system prompt.
- Stage-1 labels, 2104.10991, one sub vote per candidate (253 candidates, 14 Haiku calls, $0.017) against 3b r1's cached votes: (a) sub vs API majority 241/253 = 95.3%; (b) each API vote vs the majority of the other two 720/733 = 98.2% (733 of 759 pairs have two agreeing others). Gap 3.0 points, inside the 5-point stop. Sub-vs-API disagreements: out of scope to neither 7, neither to out of scope 3, data to both 1, out of scope to claim 1. Per API label (agree/n): both 11/11, claim 27/27, data 125/126, neither 12/15, out of scope 66/74. Reference for (a) is a three-vote majority and for (b) a two-vote one.

# MAT-READ-5a: why stage 2 picks different words, and a fixed test of it

**Most split slots are not a case of missing context.** Of 115 split slots in 40 numbers, 54 are a word against none, 35 are between words that are both valid, 26 have a wrong word that the text shown could rule out, and 0 need text the model did not see. The bench is built (60 numbers) and scores 4d. No model calls, and no fix, model or prompt change.

## Step 1: facts

| | |
|---|---|
| Model, block decision (3 samples) | claude-haiku-5-5 |
| Model, per-number answers (1 call, after the vote) | claude-haiku-5-5 |
| Stage-2 calls in 4d | 98 |
| Input tokens per call, mean / max | 133,500 / 144,800 (cache included) |
| Output tokens per call, mean / max | 8,500 / 35,100 |
| Prompt characters, mean / max | about 302,000 / 319,000 |
| Index lines seen by every call | 1,547, the whole listed index (about 275,000 characters) |

- **Only the block decision is sampled three times** (method, conditions, and the words for row and column labels). A number's subject and property are asked once per read, so their samples below are 4d's two reads.
- **The index is about 90% of the prompt.**

## Step 2: diagnosis

387 numbers that a read called an observation were answered; 379 of them split on at least one slot. 40 were drawn with seed 0, 10 from each of (paper, table or prose). All prompts were rebuilt from 4d's saved replies and match what was sent (96 of 96).

| Class | subject | property | conditions | method | all |
|---|---|---|---|---|---|
| a. both valid | 18 | 12 | 0 | 5 | 35 |
| b. one wrong, the text settles it | 2 | 6 | 5 | 13 | 26 |
| c. one wrong, the text does not settle it | 0 | 0 | 0 | 0 | 0 |
| d. word against none | 12 | 1 | 23 | 18 | 54 |
| split slots | 32 | 19 | 28 | 36 | 115 |

Of the d cases, 27 also have two or more different words besides none (subject 0, property 0, conditions 20, method 7).

The classes are my reading, by one reader. A slot with several competitors takes a wrong word first (b or c), then word against none (d), then both valid (a). All 40 cases are in diag5a_cases.md.

### Why the words differ

- **Whether to fill the slot at all (d).** Mostly conditions and method. The text often states something (encapsulation in a row label, a citation, a named test set) and the samples differ on whether it belongs in this slot, or in any.
- **More than one acceptable answer (a).** Mostly subject and property: a specific word against a general one, two library words for one quantity, or two newly proposed names for one thing.
- **A wrong word the text rules out (b).** Mostly method. In prose comparing several functionals, one block decision gives the whole paragraph one of them. In tables, the experimental column gets a DFT word, or a computed column gets "experimental measurement".
- **Missing context (c): none in this draw.** For a few cited values the text does not say how the source obtained them, but the copy word was right there regardless.
- **Library words passed over.** In the hBN table, both reads proposed a new sample word although `W3c.HBNEncapsulatedHost` was listed.

### Examples

### a. both valid

**32. 2104.10991 T5r14c4.v1** (table), number "1.19"

Text seen (with the methods section and the whole index):

> table row: [Table V: MAEs (in kcal/mol) for Main group thermochemistry (MGT), Barrier heights (BH), and Non-covalent interactions (NCI) test sets. The SCAN and MGGAC values from reference [cite R80]. The SCAN and MGGAC values are taken from ref. [cite R80].] header:  | SCAN | MGGAC | rMGGAC ; row: Non-covalent interactions (NCI): PPS5 [note m] | 0.72 | 0.67 | 1.19
>     around it: rows Main group thermochemistry (MGT): HC7 [note g] | 6.51 | 4.10 | 6.63 ; Main group thermochemistry (MGT): BH76RC [note h] | 2.32 | 2.51 | 2.63 ; Barrier heights (BH): HTBH38 [note i] | 7.31 | 2.86 | 5.13 ; Barrier heights (BH): NHTBH38 [note j] | 7.88 | 4.95 | 5.29 ; Non-covalent interactions (NCI): HB6 [note k] | 0.76 | 0.87 | 0.79 ; Non-covalent interactions (NCI): DI6 [note l] | 0.53 | 0.65 | 0.61 ; Non-covalent interactions (NCI): PPS5 [note m] | 0.72 | 0.67 | 1.19 ; Non-covalent interactions (NCI): CT7 [note n] | 2.99 | 2.18 | 1.60 ; Non-covalent interactions (NCI): S22 [note o] | 0.92 | 1.20 | 1.61 ; Non-covalent interactions (NCI): WATER27 [note p] | 7.99 | 5.76 | 4.72 ; Non-covalent interactions (NCI): TMAE | 4.08 | 3.66 | 3.98

- **subject**, class a: new set word against W3c.PPS5Benchmark. Samples: `new:MolecularBenchmarkSet` x1; `W3c.PPS5Benchmark` x1. Final answers r1 / r2: new:MolecularBenchmarkSet / W3c.PPS5Benchmark.
    - `new:MolecularBenchmarkSet`: not in the library (a word the sample proposed)
    - `W3c.PPS5Benchmark` (structure): A benchmark test-case set, identified by its set name (PPS5, or S22 beside it). It fills the subject slot of an observation, so that a … | fields: set : PPS5Benchmark.SetName

**11. 2103.17110 T2r1c55.v1** (table), number "168.6"

Text seen (with the methods section and the whole index):

> table row: [Table : ] header: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | , | 0.15 | 130 | 180 | 202 | , | 174 | 130 | 1L hBN/WSe 2/hBN | 0.20 | 202 | , | 0.21 | 130 | , | 0.20 | 131 | 167 | 202 | , | 167 | 129 | , | 168.6 | 131 | , | 167 | 130 | 1L hBN/MoTe 2/hBN | 0.36 | 202 | 177 | 202 ; row: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | , | 0.15 | 130 | 180 | 202 | , | 174 | 130 | 1L hBN/WSe 2/hBN | 0.20 | 202 | , | 0.21 | 130 | , | 0.20 | 131 | 167 | 202 | , | 167 | 129 | , | 168.6 | 131 | , | 167 | 130 | 1L hBN/MoTe 2/hBN | 0.36 | 202 | 177 | 202
>     around it: rows 
>     (the parser found no header row for this table)

- **property**, class a: two library words for the exciton binding energy, both fit. Samples: `Arora2021.ExcitonBindingEnergy` x1; `Hong2021.ExcitonBindingEnergy` x1. Final answers r1 / r2: Arora2021.ExcitonBindingEnergy / Hong2021.ExcitonBindingEnergy.
    - `Arora2021.ExcitonBindingEnergy` (structure [fills property]): **Exciton binding energy.** The energy by which an exciton lies below the band gap. New because: the index has no exciton binding energy … | no fields
    - `Hong2021.ExcitonBindingEnergy` (inductive [fills property]): The exciton binding energy of a monolayer. New because: the readings have no exciton binding energy among their properties. | constructors: aExciton

**22. 2104.10991 S81.v2** (prose), number "1.174"

Text seen (with the methods section and the whole index):

> sentence: "In both panels, the rs=0 represents the exchange-only (high-density) limit, and we observe that MGGAC (rMGGAC) enhancement factor is independent on s (Fx^MGGAC=1.174 for α=0, and Fx^MGGAC=1 for α=1)."
>     paragraph around it: "Finally in Fig. [ref] we compare the SCAN, MGGAC, and rMGGAC XC enhancement factors Fxc(ζ,α,s,rs), for the spin-unpolarized choice (ζ=0) and α=0 (that is describing the two-electron singlet states) and α=1 (the case of slowly-varying density limit when s≤ 1). In both panels, the rs=0 represents the exchange-only (high-density) limit, and we observe that MGGAC (rMGGAC) enhancement factor is independent on s (Fx^MGGAC=1.174 for α=0, and Fx^MGGAC=1 for α=1). Overall, the rMGGAC XC enhancement factor is slightly bigger than SCAN for α=0, and slightly smaller than SCAN α=1. We also note the large differences between MGGAC and rMGGAC, especially for the low-density cases (rs=10)."

- **method**, class a: MGGAC functional against DFT: specific against general. Samples: `W3c.MGGACFunctional` x5; `W3b.Dft` x1. Final answers r1 / r2: W3c.MGGACFunctional / W3c.MGGACFunctional.
    - `W3c.MGGACFunctional` (structure): The modified meta-GGA density functional approximation (MGGAC), taken as a calculation method. Values computed with it can be compared … | no fields
    - `W3b.Dft` (structure): **Density functional theory (DFT) calculation.** The method by which a value is obtained: a first-principles electronic-structure … | no fields

### b. one wrong, the text settles it

**36. 2104.10991 T3r7c2.v1** (table), number "1.2"

Text seen (with the methods section and the whole index):

> table row: [Table III: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono] header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: WSe2 | 1.2 | 1.11 | 1.09 | 1.08
>     around it: rows Bulk TMDC [note a]: HfS2 | 1.96 | 1.29 | 1.51 | 1.50 ; Bulk TMDC [note a]: HfSe2 | 1.13 | 0.68 | 0.92 | 0.90 ; Bulk TMDC [note a]: MoS2 | 1.29 | 1.01 | 1.08 | 1.06 ; Bulk TMDC [note a]: MoSe2 | 1.1 | 0.96 | 1.03 | 1.02 ; Bulk TMDC [note a]: WS2 | 1.35 | 1.18 | 1.16 | 1.14 ; Bulk TMDC [note a]: WSe2 | 1.2 | 1.11 | 1.09 | 1.08 ; Bulk TMDC [note a]: ZrS2 | 1.68 | 1.12 | 1.38 | 1.36 ; Bulk TMDC [note a]: ZrSe2 | 1.2 | 0.51 | 0.80 | 0.76 ; Monolayers [note b]: h-BN | 5.80 [cite R151], 6.00 [cite R152] | 4.80 | 5.39 | 5.33 ; Monolayers [note b]: MoS2 | 1.86 [cite R153], 1.80 [cite R154], 2.16 [cite R155] | 1.83 | 1.78 | 1.80 ; Monolayers [note b]: MoSe2 | 1.54 [cite R156], 1.58 [cite R157], 1.55 [cite R158] | 1.53 | 1.48 | 1.49 ; Monolayers [note b]: MoTe2 | 1.10 [cite R159,R160], 1.02 [cite R161] | 1.12 | 1.08 | 1.09

- **method**, class b: a DFT method on the Exp. column. Samples: `W3b.ExperimentalMeasurement` x3; `Capelle2006.DftMethod` x1; `W3c.LiteratureCopyMethod` x1; `Hasnip2014.Method` x1. Final answers r1 / r2: W3b.ExperimentalMeasurement / W3b.ExperimentalMeasurement.
    - `W3b.ExperimentalMeasurement` (structure): **Experimental measurement.** A value obtained by measuring a physical sample in an experiment, rather than by calculation: the technique … | fields: technique : ExperimentalMeasurement.Technique; reference : Option Nat
    - `Capelle2006.DftMethod` (inductive [fills method]): **Method.** How a value is obtained in density-functional theory, as the paper names the routes: `kohnSham` the self-consistent Kohn-Sham … | constructors: kohnSham; hartreeFock; thomasFermi; gw; timeDependent; ensemble; postFunctional
    - `W3c.LiteratureCopyMethod` (structure): A method for a value that is not computed in the paper but copied from a cited reference, for example from one of its tables. The field … | fields: reference : Nat
    - `Hasnip2014.Method` (inductive [fills method]): **Method.** How a value is obtained in the review: a route of density-functional theory (`dft`, as named in the earlier reading), random … | constructors: dft (m : Capelle2006.DftMethod); randomSearch; dfpt; linearResponseU; deltaScf; bornOppenheimerMd; pathIntegralMd; screenedExchange

**12. 2103.17110 T2r1c20.v1** (table), number "0.35"

Text seen (with the methods section and the whole index):

> table row: [Table : ] header: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | , | 0.15 | 130 | 180 | 202 | , | 174 | 130 | 1L hBN/WSe 2/hBN | 0.20 | 202 | , | 0.21 | 130 | , | 0.20 | 131 | 167 | 202 | , | 167 | 129 | , | 168.6 | 131 | , | 167 | 130 | 1L hBN/MoTe 2/hBN | 0.36 | 202 | 177 | 202 ; row: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | , | 0.15 | 130 | 180 | 202 | , | 174 | 130 | 1L hBN/WSe 2/hBN | 0.20 | 202 | , | 0.21 | 130 | , | 0.20 | 131 | 167 | 202 | , | 167 | 129 | , | 168.6 | 131 | , | 167 | 130 | 1L hBN/MoTe 2/hBN | 0.36 | 202 | 177 | 202
>     around it: rows 
>     (the parser found no header row for this table)

- **property**, class b: the header says reduced mass; Hong2021.EffectiveMass is the exciton effective mass. Samples: `new:ExcitonReducedMass` x1; `Hong2021.EffectiveMass` x1. Final answers r1 / r2: new:ExcitonReducedMass / Hong2021.EffectiveMass.
    - `new:ExcitonReducedMass`: not in the library (a word the sample proposed)
    - `Hong2021.EffectiveMass` (inductive [fills property]): The exciton effective mass in units of the electron mass. New because: the readings have no effective mass among their properties. | constructors: aExciton

**26. 2104.10991 S123.v1** (prose), number "0.19"

Text seen (with the methods section and the whole index):

> sentence: "Here, the SCAN (MAE of 0.19 eV/atom) performs better than rMGGAC."
>     paragraph around it: "The results for the COH41 test also display the improved performance from rMGGAC (MAE of 0.30 eV/atom) over the MGGAC (MAE of 0.36 eV/atom). Here, the SCAN (MAE of 0.19 eV/atom) performs better than rMGGAC. However, our reported MAE values for COH20 indicates that rMGGAC values are close to the GGA PBEsol (MAE 0.25 eV/atom) [cite R142] and TM meta-GGA semilocal functionals (MAE 0.28 eV/atom) [cite R77]. Note that for cohesive energies, well balanced performances for solids and atoms are required."

- **method**, class b: the sentence says SCAN; two samples give rMGGAC. Samples: `W3c.MetaGGAFunctional` x2; `W3c.RMGGACFunctional` x2; `Hasnip2014.Method` x1; `Capelle2006.DftMethod` x1. Final answers r1 / r2: W3c.MetaGGAFunctional / W3c.RMGGACFunctional.
    - `W3c.MetaGGAFunctional` (structure): **Meta-GGA functional.** The density functional used to compute a value, taken as the method of an observation. It records which named … | fields: name : Option MetaGGAFunctional.Name; vdwCorrection : Option Bool
    - `W3c.RMGGACFunctional` (structure): The revised MGGAC (rMGGAC) meta-GGA functional as a calculation method. It is identified by the functional name in `Jana2021.MetaXc2021`, … | fields: xc : Jana2021.MetaXc2021
    - `Hasnip2014.Method` (inductive [fills method]): **Method.** How a value is obtained in the review: a route of density-functional theory (`dft`, as named in the earlier reading), random … | constructors: dft (m : Capelle2006.DftMethod); randomSearch; dfpt; linearResponseU; deltaScf; bornOppenheimerMd; pathIntegralMd; screenedExchange
    - `Capelle2006.DftMethod` (inductive [fills method]): **Method.** How a value is obtained in density-functional theory, as the paper names the routes: `kohnSham` the self-consistent Kohn-Sham … | constructors: kohnSham; hartreeFock; thomasFermi; gw; timeDependent; ensemble; postFunctional

### c. one wrong, the text does not settle it

None in the 40.

### d. word against none

**11. 2103.17110 T2r1c55.v1** (table), number "168.6"

Text seen (with the methods section and the whole index):

> table row: [Table : ] header: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | , | 0.15 | 130 | 180 | 202 | , | 174 | 130 | 1L hBN/WSe 2/hBN | 0.20 | 202 | , | 0.21 | 130 | , | 0.20 | 131 | 167 | 202 | , | 167 | 129 | , | 168.6 | 131 | , | 167 | 130 | 1L hBN/MoTe 2/hBN | 0.36 | 202 | 177 | 202 ; row: Material Reduced A exciton mass ! ∗ (V:) A exciton binding energy (meV) 1L WS | 2 | on SiO | 2 | - | 410 | 142 | 1L hBN/MoS 2/hBN | 0.275 | 202 | , | 0.26 | 130 | 221 | 202 | , | 217 | 130 | 1L hBN/MoSe 2/hBN | 0.35 | 202 | , | 0.44 | 130 | 231 | 202 | ,216 | 130 | 1L hBN/WS 2/hBN | 0.175 | 202 | , | 0.15 | 130 | 180 | 202 | , | 174 | 130 | 1L hBN/WSe 2/hBN | 0.20 | 202 | , | 0.21 | 130 | , | 0.20 | 131 | 167 | 202 | , | 167 | 129 | , | 168.6 | 131 | , | 167 | 130 | 1L hBN/MoTe 2/hBN | 0.36 | 202 | 177 | 202
>     around it: rows 
>     (the parser found no header row for this table)

- **conditions**, class d: the row label states encapsulation or substrate; some samples put it in conditions, some leave them empty. Samples: `new:TmdcSampleConditions` x3; `none` x2; `new:SubstrateEncapsulation` x1. Final answers r1 / r2: none / new:TmdcSampleConditions.
    - `none`: empty slot
    - `new:SubstrateEncapsulation`: not in the library (a word the sample proposed)
    - `new:TmdcSampleConditions`: not in the library (a word the sample proposed)

**24. 2104.10991 S119.v1** (prose), number "7.5"

Text seen (with the methods section and the whole index):

> sentence: "Our benchmark values are also close to that of the SCAN where the later gives MAE of 7.5 GPa."
>     paragraph around it: "The improvement of the lattice constants from rMGGAC functional is also followed by its performance for the bulk moduli, showing that the rMGGAC predicts the realistic shape of the energy versus volume curve near the equilibrium point. Thus, we obtain for the BM41 test, an improved MAE ≈ 8.5 GPa from rMGGAC compared to the MGGAC (MAE ≈ 11.5). Our benchmark values are also close to that of the SCAN where the later gives MAE of 7.5 GPa. For BM20 test set we obtain MAE of 4.6 GPa from rMGGAC. The performance of the rMGGAC for BM20 is also better or comparable than the state-of-art GGA for solids, PBEsol (MAE 6.2 GPa) [cite R142] and meta-GGA revTPSS (MAE 8.7 GPa) [cite R142] and TM (MAE 4.2 GPa) [cite R77]."

- **subject**, class d: the text names the test set; one read makes a subject of it, the other leaves it empty. Samples: `new:Solid41Set` x1; `none` x1. Final answers r1 / r2: new:Solid41Set / none.
    - `new:Solid41Set`: not in the library (a word the sample proposed)
    - `none`: empty slot

**25. 2104.10991 S122.v1** (prose), number "0.30"

Text seen (with the methods section and the whole index):

> sentence: "The results for the COH41 test also display the improved performance from rMGGAC (MAE of 0.30 eV/atom) over the MGGAC (MAE of 0.36 eV/atom)."
>     paragraph around it: "The results for the COH41 test also display the improved performance from rMGGAC (MAE of 0.30 eV/atom) over the MGGAC (MAE of 0.36 eV/atom). Here, the SCAN (MAE of 0.19 eV/atom) performs better than rMGGAC. However, our reported MAE values for COH20 indicates that rMGGAC values are close to the GGA PBEsol (MAE 0.25 eV/atom) [cite R142] and TM meta-GGA semilocal functionals (MAE 0.28 eV/atom) [cite R77]. Note that for cohesive energies, well balanced performances for solids and atoms are required."

- **conditions**, class d: DFT condition words of different detail against empty; the paragraph states no conditions beyond the functional. Samples: `none` x2; `Capelle2006.DftConditions` x2; `Hasnip2014.Conditions` x1; `Jana2021.Conditions2021` x1. Final answers r1 / r2: Hasnip2014.Conditions / Capelle2006.DftConditions.
    - `Hasnip2014.Conditions` (structure [fills conditions]): **Conditions of a solid-state DFT value.** The DFT conditions of the earlier reading (the functional, the spin formulation, the temperature … | fields: extends Capelle2006.DftConditions; correction : Correction
    - `none`: empty slot
    - `Capelle2006.DftConditions` (structure [fills conditions]): **DFT conditions.** The choices a DFT value depends on, as the paper lists them: the density functional approximation, the formulation … | fields: functional : Functional; formulation : Formulation; temperature : Temperature; core : CoreTreatment
    - `Jana2021.Conditions2021` (structure [fills conditions]): The conditions of a value in this paper: the named functional. New because: the solid-state DFT conditions of the earlier readings require … | fields: xc : MetaXc2021

## Step 3: the bench

bench5a.json holds 60 numbers (seed 1): 20 from the band-gap table, 20 from other tables, 20 from prose, with acceptable words per slot, and the stage-2 inputs (stage-1 labels, blocks, unit words, methods sections, index). `bench5a.prompts()` builds the prompts for these 60 alone: 2 batches.

- **Rules for the acceptable sets** are at the top of bench5a.py. They are my reading and have had no second reader.
- **"new" is a third answer** beside a word and "none", for slots no library word fits.
- **One number was left out by hand:** 2103.17110 S264.v2 is an uncertainty, not an observation.
- **A rerun will not repeat 4d's prompts exactly.** It lists only the 60 numbers and carries no new words over from earlier batches. Block context and index are the same.
- 8 of the 60 are also among the 40 diagnosed.

## Step 4: 4d on the bench

"final" is what stage 2 gave each number in r1 and r2. "block" is the six block samples, for the two slots they decide.

**final** (2 samples)

| Slot | in the acceptable set | agreement | none-rate | answers |
|---|---|---|---|---|
| subject | 54% | 27% | 11% | 120 |
| property | 87% | 65% | 1% | 120 |
| conditions | 75% | 52% | 43% | 120 |
| method | 84% | 82% | 10% | 120 |

| In the acceptable set, by stratum | subject | property | conditions | method |
|---|---|---|---|---|
| band-gap table | 45% | 100% | 68% | 100% |
| other tables | 45% | 75% | 95% | 100% |
| prose | 72% | 85% | 62% | 52% |

**block** (6 samples)

| Slot | in the acceptable set | agreement | none-rate | answers |
|---|---|---|---|---|
| method | 76% | 56% | 10% | 360 |
| conditions | 80% | 51% | 61% | 360 |

| In the acceptable set, by stratum | method | conditions |
|---|---|---|
| band-gap table | 78% | 67% |
| other tables | 94% | 93% |
| prose | 55% | 79% |


- **Subject is the weakest slot:** 54% acceptable and 27% agreement. Much of the miss is newly proposed words for test sets and monolayer compounds where a library word fits.
- **These are stage 2's raw answers.** A "new:" answer counts as a miss even where the definition pass later folded it into a library word, so record-level figures would differ.
- **Acceptable is not agreement:** where several words are accepted, two samples can both score and still disagree.

## Notes

- The brief asked for a new session; this round ran in the same session as 4d.
- Session's own tokens for this round: about $1.4 imputed (Sonnet; roughly 4.0M cache read, 0.13M cache write, 0.06M output). It carries 4d's context, which a new session would not have.

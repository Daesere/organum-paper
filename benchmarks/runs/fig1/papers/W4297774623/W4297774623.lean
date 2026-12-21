import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4297774623_intake : Intake :=
  { source := "sha256:cfdab785dd16611be00c1931b3aee856a6024177bbc5b288e04062a12316065f", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claim 5):

Claim 5: Hydrogen gas further decreased the levels of XIAP and BIRC3 expression than in nude mice (P < 0.01).
No theorem. The sentence compares with nothing: "further ... than in nude mice" has no
reference group. The paper also prints only P < 0.05 for the mouse immunohistochemistry
comparisons. That bound neither establishes nor rules out P < 0.01.
-/

/-- A P value as a paper prints it: an exact value, an upper bound ("P < b") or a lower
    bound ("P > b"). The library's `PValueAsReported` has no case for a printed lower
    bound. Papers print such a bound for a comparison they call not significant. -/
inductive PValueAsPrintedWithBounds where
  /-- the paper prints the P value itself. -/
  | equals (p : Rat)
  /-- the paper prints only that P is below this bound. -/
  | below (bound : Rat)
  /-- the paper prints only that P is above this bound. -/
  | above (bound : Rat)
  deriving DecidableEq, Repr

/-- whether the printed P value establishes that P is below the threshold `t`. -/
def PValueAsPrintedWithBounds.establishesBelow : PValueAsPrintedWithBounds → Rat → Bool
  | .equals v, t => decide (v < t)
  | .below b, t => decide (b ≤ t)
  | .above _, _ => false

/-- The mean and spread of one measured quantity in a treated group and in its control
    group, as a paper prints them, with the P value printed for the comparison.
    It differs from two library words:
    - `GroupMeanWithSpread` holds one group, tied to a shift-period point.
    - `ActivityRhythmMeanComparison` is fixed to blink measures and a printed t test.
    Here the subjects, measure and treatment are free text, and no test statistic is
    required. -/
structure TreatedVersusControlGroupMeans where
  /-- what was measured on: cells, animals, tissue. -/
  subjects : String
  /-- the quantity measured. -/
  measure : String
  /-- how it was measured. -/
  method : String
  /-- unit as printed; `none` when the paper prints none. -/
  unit : Option String
  /-- what the treated group received. -/
  treatment : String
  /-- the treatment level, when the paper gives it as a number. -/
  treatmentLevel : Option Rat
  /-- the unit of the treatment level. -/
  treatmentLevelUnit : Option String
  /-- what the control group received. -/
  control : String
  /-- printed mean of the control group. -/
  controlMean : Rat
  /-- printed spread of the control group. -/
  controlSpread : Rat
  /-- printed mean of the treated group. -/
  treatedMean : Rat
  /-- printed spread of the treated group. -/
  treatedSpread : Rat
  /-- what the spread is, as far as the paper says. -/
  spreadKind : Option String
  /-- number of replicates or animals per group, when the text states it. -/
  replicates : Option Nat
  /-- the P value printed for the treated-versus-control comparison. -/
  p : PValueAsPrintedWithBounds
  /-- what the printed P covers. -/
  pScope : String
  /-- the test used for this comparison; `none` when not stated. -/
  test : Option String
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- The differentially expressed genes that a pathway enrichment links to one biological
    process, with their printed log2 fold changes, as a paper lists them. No library word
    holds sequencing results. -/
structure PathwayLinkedDifferentialGenes where
  /-- the material sequenced. -/
  subjects : String
  /-- the two groups compared. -/
  comparison : String
  /-- how the expression data were produced. -/
  method : String
  /-- how differential genes were selected. -/
  selection : String
  /-- the pathway database used for the enrichment. -/
  pathwayDatabase : String
  /-- the process the listed genes are stated to be related to. -/
  relatedTo : String
  /-- the genes, in the paper's order. -/
  genes : List String
  /-- their printed log2 fold changes, in the same order. -/
  log2FoldChanges : List Rat
  /-- total number of differentially expressed genes, when stated. -/
  differentiallyExpressedTotal : Option Nat
  /-- where the data come from. -/
  source : String
  deriving Repr

/-- Flow cytometry, A549 cells: apoptosis rate, 20% hydrogen group against control. -/
def R27af299b650264e7 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "apoptosis rate (percentage of apoptotic cells)",
        method := "flow cytometry of ethanol-fixed cells stained with PI/RNase Staining Buffer",
        unit := some "%",
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; whether the exposure was repeated, and when cells were collected for flow cytometry, is not stated",
        treatmentLevel := some 20, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 1.27, controlSpread := 0.096,
        treatedMean := 2.25, treatedSpread := 0.076,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.001,
        pScope := "one P printed for the rates of all hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Flow cytometry, A549 cells: apoptosis rate, 40% hydrogen group against control. -/
def Rda7e8ccd232a5269 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "apoptosis rate (percentage of apoptotic cells)",
        method := "flow cytometry of ethanol-fixed cells stained with PI/RNase Staining Buffer",
        unit := some "%",
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; whether the exposure was repeated, and when cells were collected for flow cytometry, is not stated",
        treatmentLevel := some 40, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 1.27, controlSpread := 0.096,
        treatedMean := 3.08, treatedSpread := 0.040,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.001,
        pScope := "one P printed for the rates of all hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Flow cytometry, A549 cells: apoptosis rate, 60% hydrogen group against control. -/
def R8b06dd2ed4cf4d30 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "apoptosis rate (percentage of apoptotic cells)",
        method := "flow cytometry of ethanol-fixed cells stained with PI/RNase Staining Buffer",
        unit := some "%",
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; whether the exposure was repeated, and when cells were collected for flow cytometry, is not stated",
        treatmentLevel := some 60, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 1.27, controlSpread := 0.096,
        treatedMean := 7.76, treatedSpread := 0.050,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.001,
        pScope := "one P printed for the rates of all hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Western blot, A549 cells: XIAP to β-actin gray-value ratio, 20% hydrogen against control. -/
def Rdd9adb235e50f2aa : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "ratio of gray value of XIAP to β-actin",
        method := "Western blot (SDS-PAGE, PVDF membrane, ECL development)",
        unit := none,
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; cells collected after 3 days of intervention and total protein extracted",
        treatmentLevel := some 20, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 0.355, controlSpread := 0.012,
        treatedMean := 0.300, treatedSpread := 0.016,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the decrease of XIAP and BIRC3 in the 20%, 40% and 60% hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Western blot, A549 cells: XIAP to β-actin gray-value ratio, 40% hydrogen against control. -/
def Raa57264d74ee35ed : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "ratio of gray value of XIAP to β-actin",
        method := "Western blot (SDS-PAGE, PVDF membrane, ECL development)",
        unit := none,
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; cells collected after 3 days of intervention and total protein extracted",
        treatmentLevel := some 40, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 0.355, controlSpread := 0.012,
        treatedMean := 0.303, treatedSpread := 0.019,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the decrease of XIAP and BIRC3 in the 20%, 40% and 60% hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Western blot, A549 cells: XIAP to β-actin gray-value ratio, 60% hydrogen against control. -/
def Rd747f45f5b4506e6 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "ratio of gray value of XIAP to β-actin",
        method := "Western blot (SDS-PAGE, PVDF membrane, ECL development)",
        unit := none,
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; cells collected after 3 days of intervention and total protein extracted",
        treatmentLevel := some 60, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 0.355, controlSpread := 0.012,
        treatedMean := 0.231, treatedSpread := 0.022,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the decrease of XIAP and BIRC3 in the 20%, 40% and 60% hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Western blot, A549 cells: BIRC3 to β-actin gray-value ratio, 20% hydrogen against control. -/
def R70e6e6a70f0baa68 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "ratio of gray value of BIRC3 to β-actin",
        method := "Western blot (SDS-PAGE, PVDF membrane, ECL development)",
        unit := none,
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; cells collected after 3 days of intervention and total protein extracted",
        treatmentLevel := some 20, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 0.702, controlSpread := 0.178,
        treatedMean := 0.536, treatedSpread := 0.122,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the decrease of XIAP and BIRC3 in the 20%, 40% and 60% hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Western blot, A549 cells: BIRC3 to β-actin gray-value ratio, 40% hydrogen against control. -/
def Re78c640f2505d862 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "ratio of gray value of BIRC3 to β-actin",
        method := "Western blot (SDS-PAGE, PVDF membrane, ECL development)",
        unit := none,
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; cells collected after 3 days of intervention and total protein extracted",
        treatmentLevel := some 40, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 0.702, controlSpread := 0.178,
        treatedMean := 0.388, treatedSpread := 0.052,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the decrease of XIAP and BIRC3 in the 20%, 40% and 60% hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Western blot, A549 cells: BIRC3 to β-actin gray-value ratio, 60% hydrogen against control. -/
def R638de6469dd6fa8b : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells cultured in RPMI-1640 medium containing 10% fetal bovine serum",
        measure := "ratio of gray value of BIRC3 to β-actin",
        method := "Western blot (SDS-PAGE, PVDF membrane, ECL development)",
        unit := none,
        treatment := "hydrogen gas in a hydrogen incubator for 2 hours; cells collected after 3 days of intervention and total protein extracted",
        treatmentLevel := some 60, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "placed in the common cell culture box",
        controlMean := 0.702, controlSpread := 0.178,
        treatedMean := 0.415, treatedSpread := 0.092,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the decrease of XIAP and BIRC3 in the 20%, 40% and 60% hydrogen groups against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Immunohistochemistry of nude-mouse tumours: XIAP average optical density, hydrogen against control. -/
def Re8ebc2333fd5b54c : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "tumour tissue of subcutaneous A549 tumours in 5-6 week old male nude mice",
        measure := "average optical density of XIAP immunostaining (mainly cytoplasmic)",
        method := "immunohistochemistry; average optical density analysed with Image protein Plus6.0 software",
        unit := none,
        treatment := "60% hydrogen inhalation once a day for four hours each time after subcutaneous tumour formation; mice sacrificed after 3 weeks",
        treatmentLevel := some 60, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "fed normally",
        controlMean := 0.090, controlSpread := 0.033,
        treatedMean := 0.041, treatedSpread := 0.012,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the hydrogen group and the cisplatin group each against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Immunohistochemistry of nude-mouse tumours: BIRC3 average optical density, hydrogen against control. -/
def Raf14c0929f69391f : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "tumour tissue of subcutaneous A549 tumours in 5-6 week old male nude mice",
        measure := "average optical density of BIRC3 immunostaining (mainly cytoplasmic)",
        method := "immunohistochemistry; average optical density analysed with Image protein Plus6.0 software",
        unit := none,
        treatment := "60% hydrogen inhalation once a day for four hours each time after subcutaneous tumour formation; mice sacrificed after 3 weeks",
        treatmentLevel := some 60, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "fed normally",
        controlMean := 0.322, controlSpread := 0.028,
        treatedMean := 0.258, treatedSpread := 0.035,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.05,
        pScope := "one P printed for the hydrogen group and the cisplatin group each against the control group",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Nude-mouse tumour volume, cisplatin group against control. -/
def R0e0e5baa7afe01cc : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "subcutaneous A549 tumours in 5-6 week old male nude mice",
        measure := "tumour volume",
        method := "volume of the tumours; how and when the volume was measured is not stated",
        unit := some "cm, as printed; the hydrogen comparison prints cm³ for the same control figures",
        treatment := "intraperitoneal cisplatin injection, 4 mg/kg once a week, after subcutaneous tumour formation; mice sacrificed after 3 weeks",
        treatmentLevel := some 4, treatmentLevelUnit := some "mg/kg per weekly intraperitoneal injection",
        control := "fed normally",
        controlMean := 0.3043, controlSpread := 0.0884,
        treatedMean := 0.0834, treatedSpread := 0.0474,
        spreadKind := some "printed after + rather than ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .below 0.001,
        pScope := "printed for the cisplatin against control comparison",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Nude-mouse tumour volume, hydrogen group against control. -/
def R2a16394b2e3f3a31 : Record TreatedVersusControlGroupMeans :=
  { value :=
      { subjects := "subcutaneous A549 tumours in 5-6 week old male nude mice",
        measure := "tumour volume",
        method := "volume of the tumours; how and when the volume was measured is not stated",
        unit := some "cm³",
        treatment := "60% hydrogen inhalation once a day for four hours each time after subcutaneous tumour formation; mice sacrificed after 3 weeks",
        treatmentLevel := some 60, treatmentLevelUnit := some "percent hydrogen concentration",
        control := "fed normally",
        controlMean := 0.3043, controlSpread := 0.0884,
        treatedMean := 0.3205, treatedSpread := 0.1652,
        spreadKind := some "printed after ±; the statistical analysis section states data are expressed as x±s",
        replicates := none,
        p := .above 0.05,
        pScope := "printed for the hydrogen against control comparison, stated as no significant difference",
        test := none,
        source := "this paper, measured by the authors" },
    intake := W4297774623_intake }

/-- Transcriptome sequencing of A549 cells: the differential genes linked to apoptosis by KEGG enrichment. -/
def R0753647ac50e2b37 : Record PathwayLinkedDifferentialGenes :=
  { value :=
      { subjects := "A549 lung adenocarcinoma cells",
        comparison := "cells treated with 60% hydrogen against routinely cultured control cells",
        method := "total RNA extracted by the TRIzol method; Illumina HiSeq/MiSeq sequencing at Source of NOA, Beijing",
        selection := "differential genes screened at P value below 0.005 and absolute log2 fold change above 1",
        pathwayDatabase := "KEGG",
        relatedTo := "apoptosis",
        genes := ["XIAP", "BIRC2", "BIRC3", "BAX", "PIK3CD", "ATM"],
        log2FoldChanges := [-1.0014, -1.579, -2.0717, 1.0262, 1.2161, -3.4458],
        differentiallyExpressedTotal := some 823,
        source := "transcriptome sequencing of hydrogen-treated A549 cells; the introduction states it was carried out in the authors' previous study (reference 2), and the results section reports it; whether the KEGG apoptosis list is new to this paper is not stated" },
    intake := W4297774623_intake }

/-- Claim 1: Compared with the control group, the apoptosis rates in the 20%, 40%, and 60% hydrogen gas groups were significantly increased (P < 0.01).

    In each of the 20%, 40% and 60% hydrogen groups the printed mean apoptosis rate exceeds
    the control rate. The paper prints P < 0.001 for these comparisons, which establishes
    P < 0.01. -/
theorem W4297774623_claim_1 :
    R27af299b650264e7.value.treatmentLevel = some 20 ∧
    R27af299b650264e7.value.controlMean < R27af299b650264e7.value.treatedMean ∧
    R27af299b650264e7.value.p.establishesBelow 0.01 = true ∧
    Rda7e8ccd232a5269.value.treatmentLevel = some 40 ∧
    Rda7e8ccd232a5269.value.controlMean < Rda7e8ccd232a5269.value.treatedMean ∧
    Rda7e8ccd232a5269.value.p.establishesBelow 0.01 = true ∧
    R8b06dd2ed4cf4d30.value.treatmentLevel = some 60 ∧
    R8b06dd2ed4cf4d30.value.controlMean < R8b06dd2ed4cf4d30.value.treatedMean ∧
    R8b06dd2ed4cf4d30.value.p.establishesBelow 0.01 = true := by
  decide +kernel

/-- Claim 2: The levels of XIAP and BIRC3 protein expression were clearly decreased in the hydrogen gas group compared to the control group.

    Two readings of "the hydrogen gas group" are proved.
    - A549 cells by Western blot: in each of the 20%, 40% and 60% hydrogen groups, the XIAP
      and BIRC3 gray-value ratios are below control, with the printed P < 0.05.
    - Nude-mouse tumours by immunohistochemistry: in the single hydrogen group, the XIAP and
      BIRC3 average optical densities are below control, with the printed P < 0.05.

    The test level used is the paper's own, α = 0.05.

    not stated: clearly: the paper gives no criterion for when a decrease is clear; it reports only that the decreases are significant at P < 0.05. -/
theorem W4297774623_claim_2 :
    (Rdd9adb235e50f2aa.value.treatedMean < Rdd9adb235e50f2aa.value.controlMean ∧
     Rdd9adb235e50f2aa.value.p.establishesBelow 0.05 = true ∧
     Raa57264d74ee35ed.value.treatedMean < Raa57264d74ee35ed.value.controlMean ∧
     Raa57264d74ee35ed.value.p.establishesBelow 0.05 = true ∧
     Rd747f45f5b4506e6.value.treatedMean < Rd747f45f5b4506e6.value.controlMean ∧
     Rd747f45f5b4506e6.value.p.establishesBelow 0.05 = true ∧
     R70e6e6a70f0baa68.value.treatedMean < R70e6e6a70f0baa68.value.controlMean ∧
     R70e6e6a70f0baa68.value.p.establishesBelow 0.05 = true ∧
     Re78c640f2505d862.value.treatedMean < Re78c640f2505d862.value.controlMean ∧
     Re78c640f2505d862.value.p.establishesBelow 0.05 = true ∧
     R638de6469dd6fa8b.value.treatedMean < R638de6469dd6fa8b.value.controlMean ∧
     R638de6469dd6fa8b.value.p.establishesBelow 0.05 = true) ∧
    (Re8ebc2333fd5b54c.value.treatedMean < Re8ebc2333fd5b54c.value.controlMean ∧
     Re8ebc2333fd5b54c.value.p.establishesBelow 0.05 = true ∧
     Raf14c0929f69391f.value.treatedMean < Raf14c0929f69391f.value.controlMean ∧
     Raf14c0929f69391f.value.p.establishesBelow 0.05 = true) := by
  decide +kernel

/-- Claim 3: Moreover, cisplatin and hydrogen gas reduced the tumor volume in nude mice (P < 0.01).

    Negation proved. Cisplatin holds: mean volume 0.0834 against control 0.3043, with
    P < 0.001. Hydrogen fails: mean volume 0.3205 is above control 0.3043, and the paper
    prints P > 0.05 and no significant difference. So it is not the case that both
    treatments lowered the mean tumour volume with P < 0.01. -/
theorem W4297774623_claim_3 :
    ¬ ((R0e0e5baa7afe01cc.value.treatedMean < R0e0e5baa7afe01cc.value.controlMean ∧
        R0e0e5baa7afe01cc.value.p.establishesBelow 0.01 = true) ∧
       (R2a16394b2e3f3a31.value.treatedMean < R2a16394b2e3f3a31.value.controlMean ∧
        R2a16394b2e3f3a31.value.p.establishesBelow 0.01 = true)) := by
  decide +kernel

/-- Claim 4: Transcriptome sequencing showed that XIAP, BIRC2, BIRC3, BAX, PIK3CD, and ATM were related to apoptosis.

    The KEGG enrichment of the transcriptome-sequencing differential genes lists exactly
    these six genes as related to apoptosis. -/
theorem W4297774623_claim_4 :
    R0753647ac50e2b37.value.pathwayDatabase = "KEGG" ∧
    R0753647ac50e2b37.value.relatedTo = "apoptosis" ∧
    R0753647ac50e2b37.value.genes = ["XIAP", "BIRC2", "BIRC3", "BAX", "PIK3CD", "ATM"] :=
  ⟨rfl, rfl, rfl⟩

/-- Claim 6: Hydrogen gas promoted apoptosis of A549 cells by reducing the expression of XIAP and BIRC3 protein.

    Proved part, at each of the 20%, 40% and 60% hydrogen concentrations in A549 cells:
    - the apoptosis rate is above control, with P < 0.001;
    - the XIAP and BIRC3 Western blot ratios are below control, with P < 0.05.

    not stated: by reducing: the paper tests no causal link from the lower XIAP and BIRC3 levels to the higher apoptosis rate; it does not manipulate XIAP or BIRC3, and its own conclusion presents the mechanism only as a possibility. -/
theorem W4297774623_claim_6 :
    R27af299b650264e7.value.treatmentLevel = some 20 ∧
    R27af299b650264e7.value.controlMean < R27af299b650264e7.value.treatedMean ∧
    R27af299b650264e7.value.p.establishesBelow 0.05 = true ∧
    Rdd9adb235e50f2aa.value.treatmentLevel = some 20 ∧
    Rdd9adb235e50f2aa.value.treatedMean < Rdd9adb235e50f2aa.value.controlMean ∧
    Rdd9adb235e50f2aa.value.p.establishesBelow 0.05 = true ∧
    R70e6e6a70f0baa68.value.treatmentLevel = some 20 ∧
    R70e6e6a70f0baa68.value.treatedMean < R70e6e6a70f0baa68.value.controlMean ∧
    R70e6e6a70f0baa68.value.p.establishesBelow 0.05 = true ∧
    Rda7e8ccd232a5269.value.treatmentLevel = some 40 ∧
    Rda7e8ccd232a5269.value.controlMean < Rda7e8ccd232a5269.value.treatedMean ∧
    Rda7e8ccd232a5269.value.p.establishesBelow 0.05 = true ∧
    Raa57264d74ee35ed.value.treatmentLevel = some 40 ∧
    Raa57264d74ee35ed.value.treatedMean < Raa57264d74ee35ed.value.controlMean ∧
    Raa57264d74ee35ed.value.p.establishesBelow 0.05 = true ∧
    Re78c640f2505d862.value.treatmentLevel = some 40 ∧
    Re78c640f2505d862.value.treatedMean < Re78c640f2505d862.value.controlMean ∧
    Re78c640f2505d862.value.p.establishesBelow 0.05 = true ∧
    R8b06dd2ed4cf4d30.value.treatmentLevel = some 60 ∧
    R8b06dd2ed4cf4d30.value.controlMean < R8b06dd2ed4cf4d30.value.treatedMean ∧
    R8b06dd2ed4cf4d30.value.p.establishesBelow 0.05 = true ∧
    Rd747f45f5b4506e6.value.treatmentLevel = some 60 ∧
    Rd747f45f5b4506e6.value.treatedMean < Rd747f45f5b4506e6.value.controlMean ∧
    Rd747f45f5b4506e6.value.p.establishesBelow 0.05 = true ∧
    R638de6469dd6fa8b.value.treatmentLevel = some 60 ∧
    R638de6469dd6fa8b.value.treatedMean < R638de6469dd6fa8b.value.controlMean ∧
    R638de6469dd6fa8b.value.p.establishesBelow 0.05 = true := by
  decide +kernel

end Organum

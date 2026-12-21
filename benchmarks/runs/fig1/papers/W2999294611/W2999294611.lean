import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2999294611_intake : Intake :=
  { source := "sha256:6c2f8377923f27e9595ce7e235f90e0064e493737779f1552da10b2bf1967987", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+e1eb80d5582b", submitter := "organum-reader" }

/-- The direction of a difference between a group and its comparison group, as a paper
    states it in words. No library word holds a stated direction. The closest word,
    `GroupMeanWithSpread`, holds a printed group mean and spread; this word holds only
    the direction the text reports. -/
inductive StatedChangeDirection where
  /-- the group's value is stated as higher, increased, elevated or upregulated. -/
  | increased
  /-- the group's value is stated as lower, decreased or downregulated. -/
  | decreased
  /-- the paper states no change. -/
  | unchanged
  deriving DecidableEq, Repr

/-- A comparison between two groups that a paper reports in its text: what was compared,
    the stated direction, and the approximate relative change when one is stated (for
    example "about 55%"). It differs from `GroupMeanWithSpread`, which holds printed
    means with spreads. Here there are no means, only the reported direction and the
    rounded size of the change. `comparator` is `none` when the passage does not name
    the comparison group. `statedSignificant` is `none` when the text does not say
    whether the difference is statistically significant. -/
structure StatedGroupComparison where
  /-- the organisms or cells compared, and their treatment. -/
  subject : String
  /-- the quantity compared. -/
  quantity : String
  /-- how the quantity was measured. -/
  method : String
  /-- the group whose value is described. -/
  group : String
  /-- the comparison group, when the passage names it. -/
  comparator : Option String
  /-- the stated direction of the difference. -/
  direction : StatedChangeDirection
  /-- the approximate relative change in percent, as stated; `none` when no size is given. -/
  statedApproximatePercent : Option Rat
  /-- whether the text states the difference is statistically significant; `none` when not stated. -/
  statedSignificant : Option Bool
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- A count of differentially expressed genes in one direction from a sequencing
    comparison, together with how many of them were assigned to a named functional
    category. No library word holds gene counts. -/
structure DifferentialExpressionTally where
  /-- the samples compared. -/
  comparison : String
  /-- how the genes were called and categorised. -/
  method : String
  /-- the direction of the counted genes. -/
  direction : StatedChangeDirection
  /-- number of differentially expressed genes in that direction. -/
  geneCount : Nat
  /-- the functional category named. -/
  categoryName : String
  /-- number of those genes assigned to the category. -/
  inCategoryCount : Nat
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- A set of named genes that a paper reports as changing in one direction, together
    with the biological role the paper assigns to them. It differs from
    `DifferentialExpressionTally`, which holds only counts. -/
structure StatedGeneSet where
  /-- the samples compared. -/
  comparison : String
  /-- the analysis and list the genes come from. -/
  analysis : String
  /-- the gene symbols named. -/
  genes : List String
  /-- the role the paper assigns to these genes. -/
  statedRole : String
  /-- the stated direction of change of these genes. -/
  direction : StatedChangeDirection
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- Hepatic PEDF mRNA in CDAA-fed mice compared with control mice, by quantitative RT-PCR. -/
def Rb5ac3f0d746f4214 : Record StatedGroupComparison :=
  { value :=
      { subject := "mice fed a CDAA (choline-deficient L-amino acid-defined) diet as a diet-induced NAFLD model, and control mice fed a standard diet",
        quantity := "PEDF mRNA expression in the liver",
        method := "quantitative RT-PCR of liver RNA samples",
        group := "CDAA diet",
        comparator := some "control mice on a standard diet",
        direction := .decreased,
        statedApproximatePercent := some 30,
        statedSignificant := some true,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Hepatic PEDF protein in CDAA-fed mice, by immunohistochemistry. -/
def R5d1007af07660bca : Record StatedGroupComparison :=
  { value :=
      { subject := "mice fed a CDAA (choline-deficient L-amino acid-defined) diet as a diet-induced NAFLD model",
        quantity := "PEDF protein staining in the liver",
        method := "immunohistochemical staining",
        group := "CDAA diet",
        comparator := none,
        direction := .decreased,
        statedApproximatePercent := none,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Lipid droplet staining in fatty-acid-loaded Hep3B cells after PEDF knockdown. -/
def R93cda9c7150c9038 : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B human hepatocellular carcinoma cells incubated with a free fatty acid mixture of 0.2 mM palmitate (PA) and 0.1 mM oleate (OA)",
        quantity := "cellular lipid droplet staining with BODIPY 493/503",
        method := "fluorescent staining of lipid droplets",
        group := "PEDF knockdown",
        comparator := some "cells incubated with the same fatty acid mixture without PEDF knockdown",
        direction := .increased,
        statedApproximatePercent := some 55,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Fatty acid uptake, read as BODIPY FL C16 fluorescence, in Hep3B cells after PEDF knockdown. -/
def R55e7cab7b7723ece : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells with PEDF knockdown, and control cells",
        quantity := "uptake of BODIPY FL C16, a fluorescent palmitate analogue, read as fluorescence intensity",
        method := "fluorescence of the palmitate analogue BODIPY FL C16",
        group := "PEDF knockdown",
        comparator := some "control cells",
        direction := .increased,
        statedApproximatePercent := none,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- CD36 expression in fatty-acid-treated Hep3B cells after PEDF knockdown. -/
def R2d1ad26b691c8078 : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells transfected with control or PEDF siRNA, then treated with the PA/OA fatty acid mixture",
        quantity := "CD36 expression",
        method := "gene expression measurement; the text does not name the assay here, and it reports CD36 protein separately by immunoblotting",
        group := "PEDF knockdown, fatty acid treated",
        comparator := some "control siRNA, fatty acid treated",
        direction := .increased,
        statedApproximatePercent := none,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- CD36 protein in fatty-acid-treated Hep3B cells after PEDF knockdown, by immunoblotting. -/
def Ra40780febb8d1f22 : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells transfected with control or PEDF siRNA, then treated with the PA/OA fatty acid mixture",
        quantity := "CD36 protein level",
        method := "immunoblotting; the text states it corroborated the elevation of CD36 after PEDF knockdown",
        group := "PEDF knockdown, fatty acid treated",
        comparator := some "control siRNA, fatty acid treated",
        direction := .increased,
        statedApproximatePercent := none,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- FABP1 mRNA in Hep3B cells after PEDF knockdown. -/
def Re4392d2205e187cf : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells transfected with PEDF siRNA",
        quantity := "FABP1 (fatty acid binding protein 1) mRNA level",
        method := "mRNA level measurement",
        group := "PEDF siRNA transfected",
        comparator := none,
        direction := .increased,
        statedApproximatePercent := none,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Lipid droplet accumulation in the fatty acid mobilization assay after PEDF knockdown. -/
def R59c56cb755a95b85 : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells transfected with control or PEDF siRNA, labelled with BODIPY 558/568 C12 and then treated with oleate (OA) overnight",
        quantity := "lipid droplet accumulation (green channel, BODIPY 493/503) normalized to cell number",
        method := "fluorescence imaging in a pulse-chase fatty acid mobilization assay",
        group := "PEDF knockdown",
        comparator := none,
        direction := .increased,
        statedApproximatePercent := some 35,
        statedSignificant := none,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Fatty acid mobilization (red C12 signal outside lipid droplets) after PEDF knockdown. -/
def Ref137125b8c769e3 : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells transfected with control or PEDF siRNA, labelled with BODIPY 558/568 C12 and then treated with oleate (OA) overnight",
        quantity := "red channel intensity of the merged images, representing the distribution of C12 fatty acids outside the lipid droplets, normalized to DAPI-stained cell number",
        method := "fluorescence imaging in a pulse-chase fatty acid mobilization assay",
        group := "PEDF knockdown",
        comparator := none,
        direction := .increased,
        statedApproximatePercent := some 70,
        statedSignificant := some true,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Fatty acid mobilization under the ATGL inhibitor Atglistatin. -/
def R549a60ae1c0f167a : Record StatedGroupComparison :=
  { value :=
      { subject := "Hep3B cells in the C12 fatty acid mobilization assay; which transfection group received the inhibitor is not stated in the text",
        quantity := "mobilization of C12 fatty acids",
        method := "fluorescence imaging in a pulse-chase fatty acid mobilization assay",
        group := "incubation with the ATGL inhibitor Atglistatin",
        comparator := none,
        direction := .decreased,
        statedApproximatePercent := none,
        statedSignificant := some true,
        source := "this paper, measured by the authors" },
    intake := W2999294611_intake }

/-- Upregulated differentially expressed genes after PEDF knockdown, and those in the NAFLD category. -/
def R61a115fb36a1a1a2 : Record DifferentialExpressionTally :=
  { value :=
      { comparison := "PEDF siRNA versus control siRNA transfected Hep3B samples",
        method := "mRNA sequencing; the results call differentially expressed genes by the DESeq method with Benjamini-Hochberg correction, while the methods section names Mann-Whitney unpaired tests with Benjamini-Hochberg multiple gene correction; genes categorised by Gene Ontology enrichment analysis",
        direction := .increased,
        geneCount := 2258,
        categoryName := "NAFLD",
        inCategoryCount := 83,
        source := "this paper, computed by the authors" },
    intake := W2999294611_intake }

/-- Genes involved in lipid droplet formation among the upregulated genes after PEDF knockdown. -/
def Ra7a0281d2e896e96 : Record StatedGeneSet :=
  { value :=
      { comparison := "PEDF siRNA versus control siRNA transfected Hep3B samples",
        analysis := "mRNA sequencing; listed among the NAFLD-category upregulated differentially expressed genes in the hierarchical clustering dendrogram",
        genes := ["PLIN1", "DGAT2", "PNPLA3", "FABP1"],
        statedRole := "involved in lipid droplet formation",
        direction := .increased,
        source := "this paper, computed by the authors" },
    intake := W2999294611_intake }

/-- Claim 1: Our data revealed that hepatic PEDF was downregulated in a mouse NAFLD model.

    The mouse NAFLD model is the CDAA diet-induced model. Liver PEDF mRNA is stated as
    lower in CDAA mice than in controls, and the decrease is stated as significant. Liver
    PEDF immunostaining is stated as decreased in the CDAA group. -/
theorem W2999294611_claim_1 :
    Rb5ac3f0d746f4214.value.direction = .decreased ∧
    Rb5ac3f0d746f4214.value.statedSignificant = some true ∧
    R5d1007af07660bca.value.direction = .decreased := by
  decide +kernel

/-- Claim 2: We further showed that decreased PEDF levels in hepatocytes in vitro resulted in elevated fatty acid uptake and lipid droplet formation, with concomitant upregulation of fatty acid transport proteins CD36 and fatty acid binding protein 1 (FABP1).

    The hepatocytes in vitro are Hep3B hepatocellular carcinoma cells, and PEDF is
    decreased by siRNA knockdown. After knockdown, the paper reports higher BODIPY FL C16
    uptake, more lipid droplet staining in two assays, higher CD36 expression and protein,
    and upregulated FABP1 mRNA. -/
theorem W2999294611_claim_2 :
    R55e7cab7b7723ece.value.direction = .increased ∧
    R93cda9c7150c9038.value.direction = .increased ∧
    R59c56cb755a95b85.value.direction = .increased ∧
    R2d1ad26b691c8078.value.direction = .increased ∧
    Ra40780febb8d1f22.value.direction = .increased ∧
    Re4392d2205e187cf.value.direction = .increased := by
  decide +kernel

/-- Claim 3: RNA sequencing analysis of PEDF knocked down hepatocytes revealed an alteration in gene expression profile toward lipid accumulation.

    Proved part: sequencing of PEDF knockdown cells yields upregulated differentially
    expressed genes, some of them in the NAFLD category. The genes the paper names as
    involved in lipid droplet formation are among the upregulated genes.
    not stated: toward lipid accumulation: the paper reports no enrichment statistic or other criterion for when a gene expression profile counts as oriented toward lipid accumulation; it only names upregulated genes it assigns to lipid droplet formation. -/
theorem W2999294611_claim_3 :
    R61a115fb36a1a1a2.value.direction = .increased ∧
    0 < R61a115fb36a1a1a2.value.geneCount ∧
    0 < R61a115fb36a1a1a2.value.inCategoryCount ∧
    Ra7a0281d2e896e96.value.direction = .increased ∧
    0 < Ra7a0281d2e896e96.value.genes.length := by
  decide +kernel

/-- Claim 4: Additionally, decreased PEDF promotes mobilization of fatty acids, an observation distinct from blocking ATGL activity.

    PEDF knockdown significantly increases the red C12 signal outside lipid droplets
    (fatty acid mobilization). The ATGL inhibitor Atglistatin significantly decreases C12
    fatty acid mobilization. The two stated directions differ. -/
theorem W2999294611_claim_4 :
    Ref137125b8c769e3.value.direction = .increased ∧
    Ref137125b8c769e3.value.statedSignificant = some true ∧
    R549a60ae1c0f167a.value.direction = .decreased ∧
    Ref137125b8c769e3.value.direction ≠ R549a60ae1c0f167a.value.direction := by
  decide +kernel

/-- Claim 5: Taken together, our data suggest that hepatic PEDF downregulation causes molecular changes that favor triglyceride accumulation, which may further lead to NAFLD progression.

    Proved part: after PEDF knockdown in hepatocellular cells, molecular changes occur.
    CD36 expression and protein rise, FABP1 mRNA rises, and the genes named as involved in
    lipid droplet formation are upregulated.
    not stated: favor triglyceride accumulation: the paper measures no triglyceride content and gives no test linking these molecular changes to triglyceride accumulation.
    not stated: may further lead to NAFLD progression: the paper gives no measure of NAFLD progression tied to PEDF downregulation; it is a hedged possibility with no test. -/
theorem W2999294611_claim_5 :
    R2d1ad26b691c8078.value.direction = .increased ∧
    Ra40780febb8d1f22.value.direction = .increased ∧
    Re4392d2205e187cf.value.direction = .increased ∧
    Ra7a0281d2e896e96.value.direction = .increased := by
  decide +kernel

end Organum

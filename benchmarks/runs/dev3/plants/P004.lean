import Organum.Core
import Organum.W3214805603
import Organum.W2133747441
import Organum.W4386252415

/-!
# W3117825527

Paneth cells, Wnt3 and intestinal adenomas in ApcMin mice: presence of cells of
Paneth lineage in adenomas, adenoma number and size after depletion of Paneth
cells and after deletion of Wnt3 in Paneth cells, Wnt3 expression in adenomas,
and growth of adenoma organoids. The conclusion itself is not stated as a
theorem: the paper gives no criterion for being required to sustain early
tumorigenesis, and what it reports is a reduction in adenoma number.
-/

namespace Organum

/-- how this file came in. -/
def W3117825527_intake : Intake :=
  { source := "sha256:b3539427e5e06e1d579ec7f44ca440cd22beeffcd48d16833a484a4f8aad0877", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+558ee2775f67", submitter := "organum-reader" }

/-- a group of animals defined by the genes they carry: its label in the paper
    and its genotype. Unlike `DosingArm`, membership is by genotype and not by
    a treatment given, and the number of animals is left to each measurement. -/
structure GenotypeDefinedGroup where
  label    : String
  genotype : String

/-- an experiment on animals that differ in genotype: the species and strain
    background, what the genetic alteration does and in which cells, the groups,
    how controls were chosen, the ages, the sexes, and housing and diet. Unlike
    `AnimalDosingExperiment`, the groups differ by genotype and not by a
    substance given. -/
structure GeneticAlterationExperiment where
  species    : String
  background : String
  alteration : String
  groups     : List GenotypeDefinedGroup
  controls   : String
  ages       : String
  sexes      : String
  housing    : String

/-- the part of a genotype group that entered one measurement: the group, the
    number `n` printed, and what that number counts. `none` means the paper
    does not say. -/
structure CountedSample where
  group   : GenotypeDefinedGroup
  n       : Option Nat
  counted : Option String

/-- a p value reported only through a bound: below one bound, below one of
    several bounds without the text showing which, or not given. Unlike
    `PrintedNumber`, it does not hold an exact p value. -/
inductive PValueBound where
  | below (bound : PrintedNumber)
  | belowOneOf (bounds : List PrintedNumber)
  | notGiven

/-- how a paper says a quantity in one group stands to that in the control
    groups. Unlike `ReportedChange`, it compares groups, and `noChange` is the
    paper's statement that there is none, whether or not it prints a test. -/
inductive GroupContrastOutcome where
  | lower
  | higher
  | noChange

/-- a quantity compared between a genetically altered group and its controls:
    the experiment, the samples, the tissue, the quantity, how it was measured,
    in what form the values are shown, how many experiments were pooled, the
    test, the level below which the paper calls a result significant, the p
    value, the outcome reported, any further detail, and the place. Unlike
    `AnovaEffectTest`, it is about groups defined by genotype, allows any test
    and allows a p value known only by a bound. -/
structure GenotypeGroupComparison where
  experiment  : GeneticAlterationExperiment
  altered     : CountedSample
  controls    : List CountedSample
  tissue      : String
  quantity    : String
  method      : String
  shown       : String
  replication : Option String
  test        : Option String
  level       : PrintedNumber
  p           : PValueBound
  outcome     : GroupContrastOutcome
  detail      : Option String
  origin      : ValueOrigin

/-- an approximate ratio of one quantity to another within an experiment: what
    is compared, with what, in which material, and the ratio as printed with an
    approximation sign. Unlike `GenotypeGroupComparison`, it compares two
    quantities in the same material and not two groups. -/
structure ApproximateFoldDifference where
  experiment : GeneticAlterationExperiment
  quantity   : String
  relativeTo : String
  material   : String
  foldAbout  : PrintedNumber
  origin     : ValueOrigin

/-- housing and diet of all mice in this paper. -/
def panethMiceHousing : String :=
  "barrier facilities, standard AIN-76A diet"

/-- sexes of the mice in this paper. -/
def panethMiceSexes : String :=
  "both sexes, about 50 % each in each experiment"

/-- strain background of the mice in this paper. -/
def panethMiceBackground : String :=
  "C57BL/6, backcrossed for at least seven generations"

/-- ApcMin mice with depletion of Paneth cells. -/
def apcMinPCdelGroup : GenotypeDefinedGroup :=
  { label := "ApcMin, PCdel"
    genotype := "ApcMin; Defa4-Cre, Rosa26 iDTA/WT" }

/-- littermate ApcMin controls with Paneth cells. -/
def apcMinWTGroup : GenotypeDefinedGroup :=
  { label := "ApcMin, WT"
    genotype := "ApcMin; Rosa26 iDTA/WT without Defa4-Cre" }

/-- mice with depletion of Paneth cells, without the ApcMin allele. -/
def pcDelGroup : GenotypeDefinedGroup :=
  { label := "PCdel"
    genotype := "Defa4-Cre, Rosa26 iDTA/WT" }

/-- controls with Paneth cells, without the ApcMin allele. -/
def pcDelControlGroup : GenotypeDefinedGroup :=
  { label := "WT"
    genotype := "Rosa26 iDTA/WT" }

/-- ApcMin mice with both Wnt3 alleles deleted in Paneth cells. -/
def apcMinPCWnt3NullGroup : GenotypeDefinedGroup :=
  { label := "ApcMin PC-Wnt3-/-"
    genotype := "ApcMin; Defa4-Cre, Wnt3 fl/fl" }

/-- littermate ApcMin controls with one Wnt3 allele deleted in Paneth cells. -/
def apcMinPCWnt3HetGroup : GenotypeDefinedGroup :=
  { label := "ApcMin PC-Wnt3+/-"
    genotype := "ApcMin; Defa4-Cre, Wnt3 fl/WT" }

/-- the control group labelled only ApcMin in the Wnt3 experiments. -/
def apcMinOnlyGroup : GenotypeDefinedGroup :=
  { label := "ApcMin"
    genotype := "ApcMin; the legends give no Defa4-Cre or Wnt3 alleles for this group" }

/-- ApcMin mice as used for staining of lysozyme and lectin. -/
def apcMinStainingExperiment : GeneticAlterationExperiment :=
  { species := "mouse"
    background := "C57BL/6"
    alteration := "ApcMin allele, a model of adenomatous polyposis"
    groups := [{ label := "ApcMin", genotype := "ApcMin" }]
    controls := "normal intestinal mucosa; the genotype of the mice it came from is not stated"
    ages := "20 weeks"
    sexes := panethMiceSexes
    housing := panethMiceHousing }

/-- mice in which cells of Paneth lineage are marked by membrane GFP. -/
def panethLineageTracingExperiment : GeneticAlterationExperiment :=
  { species := "mouse"
    background := panethMiceBackground
    alteration := "Cre knocked in at the Defa4 locus switches on membrane-targeted GFP from the mTmG reporter, marking Paneth cells and their descendants"
    groups :=
      [ { label := "Defa4-Cre, mTmG", genotype := "Defa4-Cre, mTmG reporter" },
        { label := "Defa4-Cre, mTmG, ApcMin", genotype := "Defa4-Cre, mTmG reporter, ApcMin" } ]
    controls := "none described"
    ages := "20 weeks for ApcMin mice"
    sexes := panethMiceSexes
    housing := panethMiceHousing }

/-- depletion of Paneth cells in mice without the ApcMin allele. -/
def pcDelNormalExperiment : GeneticAlterationExperiment :=
  { species := "mouse"
    background := panethMiceBackground
    alteration := "depletion of Paneth cells by expression of the alpha subunit of diphtheria toxin under Defa4-Cre"
    groups := [pcDelGroup, pcDelControlGroup]
    controls := "littermates without Defa4-Cre"
    ages := "over 6 weeks; 16 to 20 weeks for the microbiome samples"
    sexes := panethMiceSexes
    housing := panethMiceHousing }

/-- depletion of Paneth cells in ApcMin mice. -/
def pcDelApcMinExperiment : GeneticAlterationExperiment :=
  { species := "mouse"
    background := panethMiceBackground
    alteration := "depletion of Paneth cells by expression of the alpha subunit of diphtheria toxin under Defa4-Cre"
    groups := [apcMinPCdelGroup, apcMinWTGroup]
    controls := "littermates without Defa4-Cre"
    ages := "20 weeks for tumour burden; not stated separately for the expression analyses"
    sexes := panethMiceSexes
    housing := "barrier facilities, standard AIN-76A diet; control and PCdel mice housed together" }

/-- deletion of Wnt3 in Paneth cells of ApcMin mice. -/
def pcWnt3ApcMinExperiment : GeneticAlterationExperiment :=
  { species := "mouse"
    background := panethMiceBackground
    alteration := "deletion of a conditional Wnt3 allele in Paneth cells by Defa4-Cre"
    groups := [apcMinPCWnt3NullGroup, apcMinPCWnt3HetGroup, apcMinOnlyGroup]
    controls := "littermates; Methods name the control genotypes as Defa4-Cre, Wnt3 fl/WT and as Wnt3 fl/fl"
    ages := "20 weeks for tumour burden; not stated separately for the expression and organoid analyses"
    sexes := panethMiceSexes
    housing := panethMiceHousing }

/-- how adenomas were counted and measured in this paper. -/
def adenomaBurdenMethod : String :=
  "intestine opened longitudinally, mucosal side inspected and imaged under a stereoscopic dissection microscope; adenomas counted and their dimensions determined"

/-- how transcripts were measured by PCR in this paper. -/
def panethQpcrMethod : String :=
  "real-time RT-qPCR with SYBR Green, technical triplicates, normalised to Gapdh, comparative delta-delta-Ct method"

/-- how adenoma organoids were grown and measured in this paper. -/
def adenomaOrganoidMethod : String :=
  "single cells from small intestinal adenomas embedded at 16,000 cells per well; round organoids counted manually and sized with Fiji ImageJ at day 7"

/-- the form in which group values are shown in this paper. -/
def meanSemPlotted : String :=
  "mean and standard error of the mean plotted; the values are not printed in the text"

/-- a comparison of PCdel with control ApcMin mice. -/
def pcDelApcMinComparison (nAltered nControl : Option Nat)
    (counted : Option String) (tissue quantity method : String)
    (replication : Option String) (p : PValueBound)
    (outcome : GroupContrastOutcome) (detail : Option String)
    (place : String) : GenotypeGroupComparison :=
  { experiment := pcDelApcMinExperiment
    altered := { group := apcMinPCdelGroup, n := nAltered, counted := counted }
    controls := [{ group := apcMinWTGroup, n := nControl, counted := counted }]
    tissue := tissue
    quantity := quantity
    method := method
    shown := meanSemPlotted
    replication := replication
    test := some "unpaired t test"
    level := ⟨0.05, 2⟩
    p := p
    outcome := outcome
    detail := detail
    origin := ValueOrigin.thisPaper place }

/-- a comparison of tumour burden in ApcMin mice with and without Wnt3 in
    Paneth cells. -/
def pcWnt3BurdenComparison (tissue quantity : String) (p : PValueBound)
    (outcome : GroupContrastOutcome) (detail : Option String)
    (place : String) : GenotypeGroupComparison :=
  { experiment := pcWnt3ApcMinExperiment
    altered := { group := apcMinPCWnt3NullGroup, n := some 9, counted := some "mice" }
    controls :=
      [ { group := apcMinPCWnt3HetGroup, n := some 9, counted := some "mice" },
        { group := apcMinOnlyGroup, n := some 5, counted := some "mice" } ]
    tissue := tissue
    quantity := quantity
    method := adenomaBurdenMethod
    shown := meanSemPlotted
    replication := some "aggregate of two independent experiments"
    test := some "one-way ANOVA"
    level := ⟨0.05, 2⟩
    p := p
    outcome := outcome
    detail := detail
    origin := ValueOrigin.thisPaper place }

/-- a comparison of adenomas, or organoids grown from them, between ApcMin mice
    without Wnt3 in Paneth cells and ApcMin control mice. -/
def pcWnt3AdenomaComparison (n : Nat) (counted : Option String)
    (tissue quantity method : String) (p : PValueBound)
    (outcome : GroupContrastOutcome) (detail : Option String)
    (place : String) : GenotypeGroupComparison :=
  { experiment := pcWnt3ApcMinExperiment
    altered := { group := apcMinPCWnt3NullGroup, n := some n, counted := counted }
    controls := [{ group := apcMinOnlyGroup, n := some n, counted := counted }]
    tissue := tissue
    quantity := quantity
    method := method
    shown := meanSemPlotted
    replication := none
    test := some "unpaired t test"
    level := ⟨0.05, 2⟩
    p := p
    outcome := outcome
    detail := detail
    origin := ValueOrigin.thisPaper place }

/-- lysozyme-positive cells are found in adenomas of ApcMin mice. -/
def Rf01eb436ede5dca3 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := apcMinStainingExperiment
        subject := "adenomas of the small intestine and colon (n = 5), stained for lysozyme by immunofluorescence"
        finding := "lysozyme-positive cells are present, particularly in the small intestine"
        origin := .thisPaper "Results text and Figure 1A, B" }
    intake := W3117825527_intake }

/-- lysozyme-positive cells are found in human adenomas. -/
def Re6f788bbf2d6f65e : Record (FindingIn String) :=
  { value :=
      { context := "archival, de-identified human adenoma tissue blocks from the Department of Pathology at Parkland Hospital and Health System"
        subject := "human small intestinal adenomas (n = 4) and colonic adenomas (n = 5), stained for lysozyme by immunofluorescence"
        finding := "lysozyme-positive cells are present"
        origin := .thisPaper "Results text and Figure 1C, D" }
    intake := W3117825527_intake }

/-- lysozyme-positive cells of mouse adenomas do not always bind the lectin.  Taken from an earlier study that the paper cites. -/
def R9229dc76f0209687 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := apcMinStainingExperiment
        subject := "lysozyme-positive cells in small intestinal adenomas, stained with UEA-1 lectin"
        finding := "cells with both stains are present, but unlike in the normal epithelium lysozyme-positive cells are not always lectin positive"
        origin := .thisPaper "Results text and Figure 1E" }
    intake := W3117825527_intake }

/-- the Defa4-Cre reporter marks Paneth cells in the normal epithelium. -/
def R573aa13d70f96a6b : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := panethLineageTracingExperiment
        subject := "membrane GFP reporter in the normal small intestinal epithelium of Defa4-Cre, mTmG mice"
        finding := "expressed universally in Paneth cells"
        origin := .thisPaper "Results text and Figure 2A" }
    intake := W3117825527_intake }

/-- cells of Paneth lineage are found in adenomas by lineage tracing. -/
def R16f784e358f9dd42 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := panethLineageTracingExperiment
        subject := "small intestinal and colonic adenomas of Defa4-Cre, mTmG mice carrying the ApcMin allele"
        finding := "GFP-positive cells, marking Paneth lineage, are present in both"
        origin := .thisPaper "Results text and Figure 2B" }
    intake := W3117825527_intake }

/-- the PCdel model loses nearly all Paneth cells of the normal epithelium. -/
def Re53bc37cbb2c70aa : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := pcDelNormalExperiment
        subject := "Paneth cells of the normal small intestinal epithelium in PCdel mice"
        finding := "nearly universal loss, seen in H&E sections, by immunofluorescence for Paneth cell markers and by mRNA of Defa and Lyz1"
        origin := .thisPaper "Results text, Figure 3B, C and Figure S1A, B" }
    intake := W3117825527_intake }

/-- the PCdel model leaves stem and proliferating cells unaffected. -/
def R2933a0718da6b913 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := pcDelNormalExperiment
        subject := "stem cell and proliferative compartments of the normal epithelium in PCdel mice"
        finding := "not affected, judged by immunofluorescence for Olfm4 and Ki67; mRNA of stem cell-specific genes in the small intestinal epithelium not affected either"
        origin := .thisPaper "Results text, Figures S3A-D and S4A-D" }
    intake := W3117825527_intake }

/-- the intestinal microbiome does not differ between PCdel and control mice. -/
def R68d1159ecb16d7a7 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := pcDelNormalExperiment
        subject := "microbiome by 16S sequencing of stool (WT n = 9, PCdel n = 9), ileal content (WT n = 10, PCdel n = 8) and ileal mucosa (WT n = 10, PCdel n = 8)"
        finding := "no differences between PCdel and control mice in beta diversity or phyla-level composition"
        origin := .thisPaper "Results text and Figure 5A, B" }
    intake := W3117825527_intake }

/-- fewer small intestinal adenomas after Paneth cell depletion. -/
def R638b57edac9f20a5 : Record GenotypeGroupComparison :=
  { value := pcDelApcMinComparison (some 20) (some 14) (some "mice")
      "small intestine" "number of adenomas" adenomaBurdenMethod
      (some "aggregate of three independent experiments")
      (PValueBound.below ⟨0.001, 3⟩) GroupContrastOutcome.lower none
      "Results text and Figure 4A, C"
    intake := W3117825527_intake }

/-- no appreciable effect of Paneth cell depletion on small intestinal adenoma
    size. -/
def Ra5cbb413d726dbac : Record GenotypeGroupComparison :=
  { value := pcDelApcMinComparison (some 20) (some 14) (some "mice")
      "small intestine" "adenoma size" adenomaBurdenMethod
      (some "aggregate of three independent experiments")
      PValueBound.notGiven GroupContrastOutcome.noChange
      (some "reported as no appreciable effect")
      "Results text and Figure 4B, C"
    intake := W3117825527_intake }

/-- no reduction of colon adenoma number after Paneth cell depletion. -/
def R434b623ef299bd93 : Record GenotypeGroupComparison :=
  { value := pcDelApcMinComparison (some 20) (some 14) (some "mice")
      "colon" "number of adenomas" adenomaBurdenMethod
      (some "aggregate of three independent experiments")
      PValueBound.notGiven GroupContrastOutcome.noChange
      (some "reported as the effect found in the small intestine not being seen in the colon")
      "Results text and Figure 4D, F"
    intake := W3117825527_intake }

/-- lower Defa expression in small intestinal adenomas of PCdel mice. -/
def R93e6295e2f44e200 : Record GenotypeGroupComparison :=
  { value := pcDelApcMinComparison (some 6) (some 6) (some "mice")
      "small intestinal adenomas" "Defa mRNA" panethQpcrMethod none
      (PValueBound.below ⟨0.001, 3⟩) GroupContrastOutcome.lower none
      "Results text and Figure 4G"
    intake := W3117825527_intake }

/-- lower Lyz1 expression in small intestinal adenomas of PCdel mice. -/
def Raec92c21b47ee828 : Record GenotypeGroupComparison :=
  { value := pcDelApcMinComparison (some 6) (some 6) (some "mice")
      "small intestinal adenomas" "Lyz1 mRNA" panethQpcrMethod none
      (PValueBound.below ⟨0.001, 3⟩) GroupContrastOutcome.lower none
      "Results text and Figure 4H"
    intake := W3117825527_intake }

/-- low Wnt3 expression in adenomas of PCdel mice by RNA sequencing. -/
def Rc2bd21613ba703c5 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := pcDelApcMinExperiment
        subject := "Wnt3 expression in small intestinal adenomas of PCdel mice, by RNA sequencing"
        finding := "low compared with adenomas of control mice, as were the Paneth cell marker genes Defa21, Defa22 and Lyz1; no number and no test result for Wnt3 is given in the text"
        origin := .thisPaper "Results text and Figure 5C" }
    intake := W3117825527_intake }

/-- lower Wnt3 expression in adenomas of PCdel mice by RT-qPCR. -/
def Rabbb7b283f990ba9 : Record GenotypeGroupComparison :=
  { value := pcDelApcMinComparison (some 6) (some 6) none
      "small intestinal adenomas" "Wnt3 mRNA" panethQpcrMethod none
      (PValueBound.below ⟨0.05, 2⟩) GroupContrastOutcome.lower none
      "Results text and Figure 5D"
    intake := W3117825527_intake }

/-- of 19 Wnt family members only Wnt3 and Wnt4 were reduced in adenomas of
    PCdel mice. -/
def Red952360b8224f86 : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := pcDelApcMinExperiment
        subject := "expression of 19 members of the Wnt family in adenomas of PCdel mice, by RT-qPCR"
        finding := "only two of them, Wnt3 and Wnt4, had reduced expression"
        origin := .thisPaper "Results text and Figure S5A, B" }
    intake := W3117825527_intake }

/-- Wnt3 is expressed about 10-fold higher than Wnt4 in adenomas. -/
def Rdb6ea1f679c007b1 : Record ApproximateFoldDifference :=
  { value :=
      { experiment := pcDelApcMinExperiment
        quantity := "Wnt3 mRNA by RT-qPCR"
        relativeTo := "Wnt4 mRNA by RT-qPCR"
        material := "adenomatous tissue; the text does not say of which genotype"
        foldAbout := ⟨10, 0⟩
        origin := .thisPaper "Results text and Figure S5A" }
    intake := W3117825527_intake }

/-- fewer small intestinal adenomas after deletion of Wnt3 in Paneth cells. -/
def R910e48a09584f9b4 : Record GenotypeGroupComparison :=
  { value := pcWnt3BurdenComparison "small intestine" "number of adenomas"
      (PValueBound.belowOneOf [⟨0.05, 2⟩, ⟨0.01, 2⟩])
      GroupContrastOutcome.lower
      (some "the text does not show which bound belongs to which comparison, nor which of the two control groups each comparison is with")
      "Results text and Figure 6A, C"
    intake := W3117825527_intake }

/-- no change of small intestinal adenoma size after deletion of Wnt3 in Paneth
    cells. -/
def R16bc4f7e0ddac51e : Record GenotypeGroupComparison :=
  { value := pcWnt3BurdenComparison "small intestine" "adenoma size (area)"
      PValueBound.notGiven GroupContrastOutcome.noChange none
      "Results text and Figure 6B, C"
    intake := W3117825527_intake }

/-- no change of colon adenoma number after deletion of Wnt3 in Paneth cells. -/
def Rb0448115297c5f47 : Record GenotypeGroupComparison :=
  { value := pcWnt3BurdenComparison "colon" "number of adenomas"
      PValueBound.notGiven GroupContrastOutcome.noChange
      (some "reported together with adenoma size as no change in tumour phenotypes in the colon")
      "Results text and Figure 6D"
    intake := W3117825527_intake }

/-- no change of colon adenoma size after deletion of Wnt3 in Paneth cells. -/
def R44fa05e95b32c360 : Record GenotypeGroupComparison :=
  { value := pcWnt3BurdenComparison "colon" "adenoma size"
      PValueBound.notGiven GroupContrastOutcome.noChange
      (some "reported together with adenoma number as no change in tumour phenotypes in the colon")
      "Results text and Figure 6E"
    intake := W3117825527_intake }

/-- Paneth cells remain, with normal morphology, after deletion of Wnt3 in
    them. -/
def R087f3cde359e867c : Record (FindingIn GeneticAlterationExperiment) :=
  { value :=
      { context := pcWnt3ApcMinExperiment
        subject := "Paneth cells in the normal small intestine of ApcMin PC-Wnt3-/- mice compared with ApcMin PC-Wnt3+/- mice, by immunofluorescence for lysozyme and lectin"
        finding := "no loss of Paneth cells and no abnormal cellular morphology"
        origin := .thisPaper "Results text and Figure 6F" }
    intake := W3117825527_intake }

/-- lower Wnt3 expression in small intestinal adenomas after deletion of Wnt3
    in Paneth cells. -/
def R0fa7a757bb925d6f : Record GenotypeGroupComparison :=
  { value := pcWnt3AdenomaComparison 5 none
      "small intestinal adenomas" "Wnt3 mRNA" panethQpcrMethod
      (PValueBound.below ⟨0.05, 2⟩) GroupContrastOutcome.lower none
      "Results text and Figure 7A"
    intake := W3117825527_intake }

/-- smaller organoids from adenomas of mice without Wnt3 in Paneth cells. -/
def R32667507cc922ad8 : Record GenotypeGroupComparison :=
  { value := pcWnt3AdenomaComparison 9 (some "adenomas")
      "organoids grown from small intestinal adenomas" "average organoid area"
      adenomaOrganoidMethod
      (PValueBound.below ⟨0.001, 3⟩) GroupContrastOutcome.lower
      (some "reported as consistently smaller")
      "Results text and Figure 7B, C"
    intake := W3117825527_intake }

/-- unchanged number of organoids from adenomas of mice without Wnt3 in Paneth
    cells. -/
def R38f6d9bfa4ede517 : Record GenotypeGroupComparison :=
  { value := pcWnt3AdenomaComparison 9 (some "adenomas")
      "organoids grown from small intestinal adenomas" "number of organoids"
      adenomaOrganoidMethod
      PValueBound.notGiven GroupContrastOutcome.noChange
      (some "reported as not affected")
      "Results text and Figure 7D"
    intake := W3117825527_intake }

/-- cited: Paneth cells are a source of Wnt ligands. -/
def R1b480a3277feb7d4 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "Paneth cells"
        finding := "a source of Wnt ligands, particularly Wnt3 and Wnt3a"
        origin := .citedWork "Sailaja BS, He XC, Li L. The regulatory niche of intestinal stem cells. J Physiol 2016; 594: 4827-4836" }
    intake := W3117825527_intake }

/-- Paneth cells and telocytes are both said to express Wnt3 in normal mucosa. -/
def R64ec6744459b0584 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "Paneth cells and telocytes of the normal intestinal mucosa"
        finding := "both known to express Wnt3"
        origin := .thisPaper "Results text, stated as known with no work cited at that place" }
    intake := W3117825527_intake }

/-- cited: early human adenomas often disappear on their own. -/
def R38cf8fa90e0cb7a7 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "early adenomas in humans, national polyp study"
        finding := "a significant rate of involution, in which lesions resolve completely and spontaneously"
        origin := .citedWork "Loeve F, et al. National polyp study data: evidence for regression of adenomas. Int J Cancer 2004; 111: 633-639" }
    intake := W3117825527_intake }

/-- cited: small human adenomas often regress, and continued development needs
    advanced features. -/
def Ra08900c60d838ed0 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "small adenomas in humans followed by computed tomography colonography"
        finding := "a high rate of regression; continued tumour development requires advanced adenoma features (larger size, villous histologic component or high grade dysplasia)"
        origin := .citedWork "Pickhardt PJ, et al. Assessment of volumetric growth rates of small colorectal polyps with CT colonography. Lancet Oncol 2013; 14: 711-720" }
    intake := W3117825527_intake }

/-- cited: growth factor withdrawal can make human adenomas involute. -/
def R5dfd1dd6f4453f20 : Record WordedFinding :=
  { value :=
      { experiment := none
        subject := "adenomas in humans under growth factor withdrawal by pharmacological inhibition of cyclooxygenase and epithelial growth factor receptor"
        finding := "can involute significantly, in the range of 70 % in a few months of treatment"
        origin := .citedWork "Samadder NJ, et al. JAMA 2016; 315: 1266-1275, and Samadder NJ, et al. JAMA Oncol 2018; 4: 671-677" }
    intake := W3117825527_intake }

end Organum

import Organum.Core
import Organum.W4390146061

namespace Organum

/-- how this file came in. -/
def W3214903704_intake : Intake :=
  { source := "sha256:65e042983303643b869f39f9133adfae1edb7fc38a07f70a4699d302f2fc24a0", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+18538653772d", submitter := "organum-reader" }

/-- A nutrient supplied in a defined synthetic yeast growth medium, named by compound.
    No library word names the nutrients of a growth medium. -/
inductive DefinedMediumNutrient where
  /-- glucose. -/
  | glucose
  /-- ammonium chloride. -/
  | ammoniumChloride
  /-- L-aspartate. -/
  | lAspartate
  /-- D-aspartate. -/
  | dAspartate
  /-- alpha-ketoglutarate. -/
  | alphaKetoglutarate
  /-- pyruvate. -/
  | pyruvate
  deriving DecidableEq, Repr

/-- One of the two strains of a gene-disruption study: the parent wild-type strain, or the
    strain derived from it in which one gene is disrupted. -/
inductive DisruptionStudyStrain where
  /-- the parent wild-type strain. -/
  | wildType
  /-- the strain with the gene disrupted. -/
  | geneDisrupted
  deriving DecidableEq, Repr

/-- The growth of a gene-disrupted strain on a medium, as a paper states it in words when the
    growth curves are shown only in a figure. It differs from the library's
    `OxidantGrowthPhenotype`, which scores growth under an oxidant in a spot assay. -/
inductive StatedDisruptantGrowthOutcome where
  /-- the disrupted strain is stated to grow more slowly than the wild-type strain on this medium. -/
  | slowerThanWildType
  /-- the disrupted strain's growth is stated to be recovered on this medium, compared with the
      reference medium on which it grew more slowly. -/
  | recovered
  /-- this medium is stated not to recover the disrupted strain's growth. -/
  | notRecovered
  deriving DecidableEq, Repr

/-- A paper's statement in words of how a gene-disrupted yeast strain grew on one defined
    medium. `carbonSource` and `nitrogenSource` are `none` when the passage does not give the
    nutrient's role. -/
structure StatedDisruptantGrowth where
  /-- the organism. -/
  organism : String
  /-- the disrupted gene. -/
  disruptedGene : String
  /-- the strain the disrupted strain is compared with. -/
  comparator : DisruptionStudyStrain
  /-- the base medium. -/
  baseMedium : String
  /-- the nutrients the passage names for this medium. -/
  suppliedNutrients : List DefinedMediumNutrient
  /-- the sole carbon source, when the passage gives it. -/
  carbonSource : Option DefinedMediumNutrient
  /-- the sole nitrogen source, when the passage gives it. -/
  nitrogenSource : Option DefinedMediumNutrient
  /-- the stated outcome. -/
  outcome : StatedDisruptantGrowthOutcome
  /-- the medium that "recovered" is relative to, when stated. -/
  reference : Option String
  /-- where the underlying growth is shown. -/
  basis : String
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- A paper's statement in words that one gene's transcript level is higher or lower in a
    compared condition than in a reference condition, with whether it states the difference
    significant, when the values are shown only in a figure. It differs from the library's
    `StrainDifferentialExpressionCount` (a count of genes) and `GeneLogFoldChangeAcrossStrains`
    (printed fold changes). Both conditions contain `inducer`. `addedInCompared` is the
    nutrient added only in the compared condition, `none` when the conditions differ by strain
    only. -/
structure StatedTranscriptLevelComparison where
  /-- the gene whose transcript is measured. -/
  gene : String
  /-- the organism. -/
  organism : String
  /-- the gene disrupted in the disrupted strain of the study. -/
  disruptedGene : String
  /-- how the transcript level is measured. -/
  measure : String
  /-- the strain of the compared condition. -/
  comparedStrain : DisruptionStudyStrain
  /-- the strain of the reference condition. -/
  referenceStrain : DisruptionStudyStrain
  /-- the inducer present in both conditions. -/
  inducer : DefinedMediumNutrient
  /-- the nutrient added only in the compared condition. -/
  addedInCompared : Option DefinedMediumNutrient
  /-- its concentration in millimolar, when stated. -/
  addedMilliMolar : Option Rat
  /-- the stated direction: higher (`upregulated`) or lower (`downregulated`) in the compared condition. -/
  direction : GeneExpressionChangeDirection
  /-- whether the paper states the difference is significant. -/
  statedSignificant : Bool
  /-- where the underlying values are shown. -/
  basis : String
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- How a paper states, in words, two intracellular contents compare. -/
inductive StatedContentRelation where
  /-- stated to be equal. -/
  | equal
  /-- stated to show no significant difference. -/
  | noSignificantDifference
  deriving DecidableEq, Repr

/-- A paper's statement in words that an intracellular metabolite content in one strain and
    medium compares with that in another, when the values are shown only in a figure.
    `comparedAdded` and `referenceAdded` are the nutrient added to the medium of each
    condition beyond the inducer, `none` when nothing is added. -/
structure StatedIntracellularContentComparison where
  /-- the metabolite measured. -/
  metabolite : String
  /-- the organism. -/
  organism : String
  /-- the gene disrupted in the disrupted strain of the study. -/
  disruptedGene : String
  /-- the strain of the compared condition. -/
  comparedStrain : DisruptionStudyStrain
  /-- the nutrient added in the compared condition. -/
  comparedAdded : Option DefinedMediumNutrient
  /-- the strain of the reference condition. -/
  referenceStrain : DisruptionStudyStrain
  /-- the nutrient added in the reference condition. -/
  referenceAdded : Option DefinedMediumNutrient
  /-- the inducer in both media. -/
  inducer : DefinedMediumNutrient
  /-- the stated relation. -/
  relation : StatedContentRelation
  /-- how the content was measured. -/
  method : String
  /-- where the underlying values are shown, and which reading of the passage this is. -/
  basis : String
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- A statement that a gene is expressed only in the presence of an inducer in the medium. -/
structure StatedGeneInductionRequirement where
  /-- the gene. -/
  gene : String
  /-- the organism. -/
  organism : String
  /-- the inducer. -/
  inducer : DefinedMediumNutrient
  /-- whether expression is stated to occur only in the presence of the inducer. -/
  expressedOnlyInPresence : Bool
  /-- the level of regulation, when stated. -/
  level : Option String
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- the organism. -/
private def humicola : String := "the yeast Cryptococcus humicola"

/-- the disrupted gene. -/
private def pycGene : String := "ChPYC1, the pyruvate carboxylase gene"

/-- the base growth medium. -/
private def growthBase : String :=
  "synthetic medium of yeast nitrogen base without amino acids and ammonium sulfate with the carbon and nitrogen sources; concentrations given only in the figure legend"

/-- the basis of the growth statements. -/
private def growthBasis : String :=
  "stated in the results; the growth curves are shown only in a figure"

/-- how the ChDDO transcript was measured. -/
private def ddoTranscript : String :=
  "ChDDO transcript level by quantitative real-time RT-PCR, normalized to the transcript of a normalizing gene and expressed relative to the reference condition"

/-- how intracellular pyruvate was measured. -/
private def pyruvateMethod : String :=
  "fluorometric assay with pyruvate oxidase, horseradish peroxidase and Amplex UltraRed, as described by Zhu et al., in ethanol extracts of lyophilized cells induced with D-Asp"

/-- the source of observations. -/
private def thisPaper : String := "this paper, observed by the authors"

/-- Disrupted strain on glucose with ammonium chloride: grew more slowly than the wild type. -/
def R6ce4eb9faa60ffca : Record StatedDisruptantGrowth :=
  { value :=
      { organism := humicola, disruptedGene := pycGene, comparator := .wildType,
        baseMedium := growthBase,
        suppliedNutrients := [.glucose, .ammoniumChloride],
        carbonSource := some .glucose, nitrogenSource := some .ammoniumChloride,
        outcome := .slowerThanWildType, reference := none,
        basis := growthBasis, source := thisPaper },
    intake := W3214903704_intake }

/-- Disrupted strain on glucose with L-Asp replacing ammonium chloride: growth recovered. -/
def R6359d16ccd1860e5 : Record StatedDisruptantGrowth :=
  { value :=
      { organism := humicola, disruptedGene := pycGene, comparator := .wildType,
        baseMedium := growthBase,
        suppliedNutrients := [.glucose, .lAspartate],
        carbonSource := some .glucose, nitrogenSource := some .lAspartate,
        outcome := .recovered,
        reference := some "glucose medium with ammonium chloride as the sole nitrogen source",
        basis := growthBasis, source := thisPaper },
    intake := W3214903704_intake }

/-- Disrupted strain on alpha-ketoglutarate with ammonium chloride: growth recovered. -/
def Ra2e3ac54011a4b69 : Record StatedDisruptantGrowth :=
  { value :=
      { organism := humicola, disruptedGene := pycGene, comparator := .wildType,
        baseMedium := growthBase,
        suppliedNutrients := [.alphaKetoglutarate, .ammoniumChloride],
        carbonSource := some .alphaKetoglutarate, nitrogenSource := some .ammoniumChloride,
        outcome := .recovered,
        reference := some "glucose medium with ammonium chloride as the sole nitrogen source",
        basis := growthBasis, source := thisPaper },
    intake := W3214903704_intake }

/-- Disrupted strain on media with D-Asp: growth not recovered. The passage does not say in
    which role D-Asp is supplied in each panel. -/
def Rda4cb9b4dc3be056 : Record StatedDisruptantGrowth :=
  { value :=
      { organism := humicola, disruptedGene := pycGene, comparator := .wildType,
        baseMedium := growthBase,
        suppliedNutrients := [.dAspartate],
        carbonSource := none, nitrogenSource := none,
        outcome := .notRecovered, reference := none,
        basis := "stated in the results for two figure panels; the role of D-Asp in each panel is given only in the figure legend; growth curves shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- ChDDO transcript induced by D-Asp: lower in the disrupted strain than in the wild type,
    stated significant. -/
def Rde7eacae5883a311 : Record StatedTranscriptLevelComparison :=
  { value :=
      { gene := "ChDDO", organism := humicola, disruptedGene := pycGene,
        measure := ddoTranscript,
        comparedStrain := .geneDisrupted, referenceStrain := .wildType,
        inducer := .dAspartate, addedInCompared := none, addedMilliMolar := none,
        direction := .downregulated, statedSignificant := true,
        basis := "stated in the results and the introduction; values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- ChDDO transcript in the wild type induced by D-Asp, with against without added pyruvate:
    higher, stated significant. -/
def Rab2d07c4f6d316e6 : Record StatedTranscriptLevelComparison :=
  { value :=
      { gene := "ChDDO", organism := humicola, disruptedGene := pycGene,
        measure := ddoTranscript,
        comparedStrain := .wildType, referenceStrain := .wildType,
        inducer := .dAspartate, addedInCompared := some .pyruvate,
        addedMilliMolar := some (60 : Rat),
        direction := .upregulated, statedSignificant := true,
        basis := "stated in the results and the discussion; values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- ChDDO transcript in the disrupted strain induced by D-Asp, with against without added
    pyruvate: lower, stated significant. -/
def R4dcc521503f073f5 : Record StatedTranscriptLevelComparison :=
  { value :=
      { gene := "ChDDO", organism := humicola, disruptedGene := pycGene,
        measure := ddoTranscript,
        comparedStrain := .geneDisrupted, referenceStrain := .geneDisrupted,
        inducer := .dAspartate, addedInCompared := some .pyruvate,
        addedMilliMolar := some (60 : Rat),
        direction := .downregulated, statedSignificant := true,
        basis := "stated in the abstract and the results; values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- Intracellular pyruvate without added pyruvate: no significant difference between the
    disrupted and the wild-type strain. -/
def R0bd00a54ecb419b5 : Record StatedIntracellularContentComparison :=
  { value :=
      { metabolite := "pyruvate", organism := humicola, disruptedGene := pycGene,
        comparedStrain := .geneDisrupted, comparedAdded := none,
        referenceStrain := .wildType, referenceAdded := none,
        inducer := .dAspartate, relation := .noSignificantDifference,
        method := pyruvateMethod,
        basis := "stated in the results before pyruvate was added; values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- Intracellular pyruvate with added pyruvate, disrupted against wild-type strain: equal.
    Reading A of the sentence: the two strains are equal in each medium. -/
def R80c15d3f08568a7e : Record StatedIntracellularContentComparison :=
  { value :=
      { metabolite := "pyruvate", organism := humicola, disruptedGene := pycGene,
        comparedStrain := .geneDisrupted, comparedAdded := some .pyruvate,
        referenceStrain := .wildType, referenceAdded := some .pyruvate,
        inducer := .dAspartate, relation := .equal,
        method := pyruvateMethod,
        basis := "reading A of the results sentence (strains equal to each other in each medium); values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- Intracellular pyruvate without added pyruvate, disrupted against wild-type strain: equal.
    Reading A of the sentence. -/
def R2f3e4fc52a993d88 : Record StatedIntracellularContentComparison :=
  { value :=
      { metabolite := "pyruvate", organism := humicola, disruptedGene := pycGene,
        comparedStrain := .geneDisrupted, comparedAdded := none,
        referenceStrain := .wildType, referenceAdded := none,
        inducer := .dAspartate, relation := .equal,
        method := pyruvateMethod,
        basis := "reading A of the results sentence (strains equal to each other in each medium); values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- Intracellular pyruvate in the wild type, with against without added pyruvate: equal.
    Reading B of the sentence: each strain's content is the same with and without pyruvate. -/
def R84677de9e324b22f : Record StatedIntracellularContentComparison :=
  { value :=
      { metabolite := "pyruvate", organism := humicola, disruptedGene := pycGene,
        comparedStrain := .wildType, comparedAdded := some .pyruvate,
        referenceStrain := .wildType, referenceAdded := none,
        inducer := .dAspartate, relation := .equal,
        method := pyruvateMethod,
        basis := "reading B of the results sentence (each strain unchanged by added pyruvate); values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- Intracellular pyruvate in the disrupted strain, with against without added pyruvate:
    equal. Reading B of the sentence. -/
def R7232a00a520e401b : Record StatedIntracellularContentComparison :=
  { value :=
      { metabolite := "pyruvate", organism := humicola, disruptedGene := pycGene,
        comparedStrain := .geneDisrupted, comparedAdded := some .pyruvate,
        referenceStrain := .geneDisrupted, referenceAdded := none,
        inducer := .dAspartate, relation := .equal,
        method := pyruvateMethod,
        basis := "reading B of the results sentence (each strain unchanged by added pyruvate); values shown only in a figure",
        source := thisPaper },
    intake := W3214903704_intake }

/-- ChDDO is expressed only in the presence of D-Asp, as the paper states from earlier work. -/
def Rc150a5923163ea31 : Record StatedGeneInductionRequirement :=
  { value :=
      { gene := "ChDDO", organism := humicola, inducer := .dAspartate,
        expressedOnlyInPresence := true,
        level := some "transcriptional level, as the introduction states",
        source := "background stated in this paper's abstract and introduction, which attributes it to a cited earlier study by Takahashi et al." },
    intake := W3214903704_intake }

/-- Claim 1: PYC gene disruption (∆Chpyc1) in strain UJ1 resulted in growth retardation on glucose and NH4Cl medium.

    On the medium with glucose as the sole carbon source and ammonium chloride as the sole
    nitrogen source, the paper states that the ChPYC1-disrupted strain grew more slowly than
    the wild-type strain. -/
theorem W3214903704_claim_1 :
    R6ce4eb9faa60ffca.value.comparator = .wildType ∧
    R6ce4eb9faa60ffca.value.carbonSource = some .glucose ∧
    R6ce4eb9faa60ffca.value.nitrogenSource = some .ammoniumChloride ∧
    R6ce4eb9faa60ffca.value.outcome = .slowerThanWildType := by
  decide +kernel

/-- Claim 2: The growth was restored by supplying oxaloacetate from l-Asp or α-ketoglutarate by a transaminase.

    Proved part: the paper states that the disrupted strain's growth was recovered with L-Asp
    in place of ammonium chloride as the nitrogen source (glucose carbon source). It states
    the same with alpha-ketoglutarate as the carbon source (ammonium chloride nitrogen
    source).
    not stated: by supplying oxaloacetate from l-Asp or α-ketoglutarate by a transaminase: the paper measures no transaminase activity and no oxaloacetate supply; it gives this mechanism only as its interpretation of the growth results. -/
theorem W3214903704_claim_2 :
    R6359d16ccd1860e5.value.carbonSource = some .glucose ∧
    R6359d16ccd1860e5.value.nitrogenSource = some .lAspartate ∧
    R6359d16ccd1860e5.value.outcome = .recovered ∧
    Ra2e3ac54011a4b69.value.carbonSource = some .alphaKetoglutarate ∧
    Ra2e3ac54011a4b69.value.nitrogenSource = some .ammoniumChloride ∧
    Ra2e3ac54011a4b69.value.outcome = .recovered := by
  decide +kernel

/-- Claim 3: On the other hand, the supply of oxaloacetate from d-Asp by ChDDO was not able to prevent growth retardation because of a significant decrease in ChDDO gene expression at the transcriptional level.

    Proved part: the paper states that D-Asp did not recover the disrupted strain's growth.
    It also states that the D-Asp-induced ChDDO transcript level is lower in the disrupted
    strain than in the wild type, and that this decrease is significant.
    not stated: because of: the paper gives no test that the lower ChDDO transcription causes the failure of D-Asp to restore growth.
    not stated: the supply of oxaloacetate from d-Asp by ChDDO: the paper measures no oxaloacetate produced from D-Asp. -/
theorem W3214903704_claim_3 :
    Rda4cb9b4dc3be056.value.suppliedNutrients = [.dAspartate] ∧
    Rda4cb9b4dc3be056.value.outcome = .notRecovered ∧
    Rde7eacae5883a311.value.gene = "ChDDO" ∧
    Rde7eacae5883a311.value.comparedStrain = .geneDisrupted ∧
    Rde7eacae5883a311.value.referenceStrain = .wildType ∧
    Rde7eacae5883a311.value.inducer = .dAspartate ∧
    Rde7eacae5883a311.value.direction = .downregulated ∧
    Rde7eacae5883a311.value.statedSignificant = true := by
  decide +kernel

/-- Claim 4: The addition of pyruvate significantly decreased ChDDO gene transcription in the ∆Chpyc1 strain but increased the same in the wild-type strain, even though the intracellular pyruvate content was similar in both strains.

    In the disrupted strain, added pyruvate lowers the ChDDO transcript level, and the paper
    states this is significant. In the wild type, added pyruvate raises it. Intracellular
    pyruvate is stated to show no significant difference between the strains without added
    pyruvate. Under reading A of the results sentence, it is stated equal between the strains
    with added pyruvate. -/
theorem W3214903704_claim_4 :
    R4dcc521503f073f5.value.gene = "ChDDO" ∧
    R4dcc521503f073f5.value.comparedStrain = .geneDisrupted ∧
    R4dcc521503f073f5.value.referenceStrain = .geneDisrupted ∧
    R4dcc521503f073f5.value.addedInCompared = some .pyruvate ∧
    R4dcc521503f073f5.value.direction = .downregulated ∧
    R4dcc521503f073f5.value.statedSignificant = true ∧
    Rab2d07c4f6d316e6.value.gene = "ChDDO" ∧
    Rab2d07c4f6d316e6.value.comparedStrain = .wildType ∧
    Rab2d07c4f6d316e6.value.referenceStrain = .wildType ∧
    Rab2d07c4f6d316e6.value.addedInCompared = some .pyruvate ∧
    Rab2d07c4f6d316e6.value.direction = .upregulated ∧
    R80c15d3f08568a7e.value.comparedStrain = .geneDisrupted ∧
    R80c15d3f08568a7e.value.referenceStrain = .wildType ∧
    R80c15d3f08568a7e.value.comparedAdded = some .pyruvate ∧
    R80c15d3f08568a7e.value.referenceAdded = some .pyruvate ∧
    R80c15d3f08568a7e.value.relation = .equal ∧
    R0bd00a54ecb419b5.value.comparedStrain = .geneDisrupted ∧
    R0bd00a54ecb419b5.value.referenceStrain = .wildType ∧
    R0bd00a54ecb419b5.value.comparedAdded = none ∧
    R0bd00a54ecb419b5.value.referenceAdded = none ∧
    R0bd00a54ecb419b5.value.relation = .noSignificantDifference := by
  decide +kernel

/-- Claim 5: These results suggest that ChDDO gene expression might be regulated by pyruvate metabolism, as well as by the presence of d-Asp.

    Proved part: the paper states ChDDO is expressed only in the presence of D-Asp. It also
    states three significant changes in the D-Asp-induced ChDDO transcript level:
    - lower in the pyruvate-carboxylase-disrupted strain than in the wild type;
    - raised by added pyruvate in the wild type;
    - lowered by added pyruvate in the disrupted strain.
    not stated: regulated by pyruvate metabolism: the paper measures no pyruvate metabolite or metabolic flux and gives no test that links the transcript changes to pyruvate metabolism; it offers the link as a suggestion. -/
theorem W3214903704_claim_5 :
    Rc150a5923163ea31.value.gene = "ChDDO" ∧
    Rc150a5923163ea31.value.inducer = .dAspartate ∧
    Rc150a5923163ea31.value.expressedOnlyInPresence = true ∧
    Rde7eacae5883a311.value.comparedStrain = .geneDisrupted ∧
    Rde7eacae5883a311.value.referenceStrain = .wildType ∧
    Rde7eacae5883a311.value.direction = .downregulated ∧
    Rde7eacae5883a311.value.statedSignificant = true ∧
    Rab2d07c4f6d316e6.value.comparedStrain = .wildType ∧
    Rab2d07c4f6d316e6.value.addedInCompared = some .pyruvate ∧
    Rab2d07c4f6d316e6.value.direction = .upregulated ∧
    Rab2d07c4f6d316e6.value.statedSignificant = true ∧
    R4dcc521503f073f5.value.comparedStrain = .geneDisrupted ∧
    R4dcc521503f073f5.value.addedInCompared = some .pyruvate ∧
    R4dcc521503f073f5.value.direction = .downregulated ∧
    R4dcc521503f073f5.value.statedSignificant = true := by
  decide +kernel

end Organum

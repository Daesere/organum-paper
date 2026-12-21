import Organum.Core
import Organum.W2025910005

namespace Organum

/-- how this file came in. -/
def W4390146061_intake : Intake :=
  { source := "sha256:d37653758539bc67a6206cd33143f28367fd87c02779835e0ca314c523ebe258", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+1578976d35c6", submitter := "organum-reader" }

/-- The growth of a deletion mutant strain on solid medium containing an oxidant, relative to
    the isogenic wildtype strain, as a spot assay of serially diluted cells shows it. No
    library word covers growth phenotypes under an oxidant. -/
inductive OxidantGrowthPhenotype where
  /-- the mutant did not grow or barely grew where the wildtype grew. -/
  | hypersensitive
  /-- the mutant grew as the wildtype did. -/
  | likeWildtype
  /-- the mutant grew better than the wildtype. -/
  | someResistance
  deriving DecidableEq, Repr

/-- One transcription factor deletion mutant strain's growth phenotype under an oxidant in a
    screen of a mutant library, scored against the isogenic wildtype strain. -/
structure TranscriptionFactorMutantOxidantSensitivity where
  /-- the transcription factor deleted in the strain. -/
  transcriptionFactor : String
  /-- the strain, by the number the mutant library gives it. -/
  strainLabel : String
  /-- the oxidant. -/
  oxidant : String
  /-- the oxidant's concentration in the medium, in millimolar. -/
  oxidantConcentrationMilliMolar : Rat
  /-- the growth phenotype observed. -/
  phenotype : OxidantGrowthPhenotype
  /-- the strain whose growth it was compared with. -/
  comparator : String
  /-- how the phenotype was scored. -/
  assay : String
  /-- the library the strain was screened in. -/
  screenedLibrary : String
  /-- where the observation comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- The criterion a paper states for counting a gene's product as having a role in the
    response to a stress: the phenotype its deletion mutant must show. It holds the criterion
    itself, not any gene's phenotype. -/
structure StatedStressInvolvementCriterion where
  /-- the role the criterion decides, in the paper's words. -/
  role : String
  /-- the stress agent. -/
  stressAgent : String
  /-- the deletion-mutant phenotype the paper takes as establishing the role. -/
  requiredPhenotype : OxidantGrowthPhenotype
  /-- where the criterion comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- How much an oxidant at a stated concentration reduced a strain's growth, as a paper
    states it in words when the growth itself is shown only in a figure. -/
structure OxidantGrowthReductionStatement where
  /-- the strain grown. -/
  strainLabel : String
  /-- the oxidant. -/
  oxidant : String
  /-- the concentration, in millimolar. -/
  concentrationMilliMolar : Rat
  /-- the stated reduction of growth, in percent. -/
  growthReductionPercent : Rat
  /-- whether the paper qualifies the figure as approximate. -/
  approximate : Bool
  /-- how growth was assessed. -/
  assay : String
  /-- where the underlying growth is shown. -/
  basis : String
  /-- where the figure comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- The direction in which a gene's expression changed between two conditions. -/
inductive GeneExpressionChangeDirection where
  /-- expression higher in the compared condition. -/
  | upregulated
  /-- expression lower in the compared condition. -/
  | downregulated
  deriving DecidableEq, Repr

/-- The criterion a paper states for calling a gene differentially expressed. The
    fold-change threshold is kept as the paper's own words, which print it in words and not
    as a numeral. -/
structure StatedDifferentialExpressionCriterion where
  /-- what the criterion decides. -/
  outcome : String
  /-- the fold-change threshold as printed. -/
  foldChangeThreshold : String
  /-- the P value threshold. -/
  pValueThreshold : Rat
  /-- how the P value is adjusted. -/
  pValueAdjustment : String
  /-- the software used. -/
  tool : String
  /-- where the criterion comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- What a transcriptome sequencing run detected, before any comparison between conditions. -/
structure TranscriptomeDetectionSummary where
  /-- transcriptionally active regions detected, as printed. -/
  transcriptionallyActiveRegions : PrintedValue
  /-- how many of them were novel transcriptionally active regions. -/
  novelTranscriptionallyActiveRegions : Nat
  /-- the strains and conditions sequenced. -/
  population : String
  /-- how the detection was done. -/
  method : String
  /-- where the figures come from. -/
  source : String
  deriving DecidableEq, Repr

/-- The number of genes a transcriptome comparison finds changed in one direction within one
    strain, compared with and without a treatment. -/
structure StrainDifferentialExpressionCount where
  /-- the strain, by the label the paper gives it. -/
  strainLabel : String
  /-- what was compared. -/
  comparison : String
  /-- the direction of change. -/
  direction : GeneExpressionChangeDirection
  /-- the number of genes. -/
  geneCount : Nat
  /-- the criterion by which a gene counts as changed. -/
  criterion : String
  /-- how the expression was profiled. -/
  profiling : String
  /-- where the figure comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- The number of genes changed in one direction in common among several strains, each
    compared with and without a treatment. It differs from
    `StrainDifferentialExpressionCount`, which counts within one strain. -/
structure SharedDifferentialExpressionCount where
  /-- the strains the change is common to. -/
  strains : String
  /-- what was compared within each strain. -/
  comparison : String
  /-- the direction of change. -/
  direction : GeneExpressionChangeDirection
  /-- the number of genes. -/
  geneCount : Nat
  /-- the criterion by which a gene counts as changed. -/
  criterion : String
  /-- how the expression was profiled. -/
  profiling : String
  /-- where the figure comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- Which annotation resource a functional enrichment term comes from. -/
inductive FunctionalAnnotationResource where
  /-- a Gene Ontology term. -/
  | geneOntology
  /-- a KEGG pathway. -/
  | kegg
  deriving DecidableEq, Repr

/-- The enrichment of one annotated term in a stated gene set, as an enrichment table prints
    it. -/
structure EnrichedFunctionalTerm where
  /-- which annotation resource the term comes from. -/
  resource : FunctionalAnnotationResource
  /-- the term's identifier as printed. -/
  termId : String
  /-- the term as printed. -/
  term : String
  /-- the gene set tested for enrichment. -/
  geneSet : String
  /-- the P value as printed. -/
  p : PValueAsReported
  /-- the stated multiple-testing adjustment of this P value; `none` when none is stated. -/
  pAdjustment : Option String
  /-- the software used. -/
  tool : String
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- A ranking of enriched terms that a paper states in words, when the enrichment values
    behind the ranking are shown only in a figure. It differs from `EnrichedFunctionalTerm`,
    which holds one printed enrichment figure. -/
structure ReportedTopEnrichedTerms where
  /-- which annotation resource the terms come from. -/
  resource : FunctionalAnnotationResource
  /-- the terms, as the paper names them, in the order it states them. -/
  terms : List String
  /-- what the paper says the terms are, in words. -/
  ranking : String
  /-- the gene sets whose enrichment was analysed. -/
  geneSets : String
  /-- what was compared within each strain. -/
  comparison : String
  /-- the software used. -/
  tool : String
  /-- where the underlying enrichment values are shown. -/
  basis : String
  /-- where the statement comes from. -/
  source : String
  deriving DecidableEq, Repr

/-- The log2 fold change of one gene in one strain, as a table of expression changes prints
    it, with the "±" figure printed beside it. -/
structure StrainLogFoldChange where
  /-- the strain, by the label the table's column heading gives it. -/
  strainLabel : String
  /-- the printed log2 fold change. -/
  logFoldChange : Rat
  /-- the printed "±" figure. -/
  spread : Rat
  deriving DecidableEq, Repr

/-- One gene's printed expression change in each of several strains, from a table of
    expression changes. `description` is `none` where the table's printed description runs
    across a line break and so is not kept here as one printed passage. -/
structure GeneLogFoldChangeAcrossStrains where
  /-- the gene, as the table names it. -/
  geneName : String
  /-- the gene identifier, as the table prints it. -/
  geneId : String
  /-- the table's printed description of the gene. -/
  description : Option String
  /-- the functional category the paper groups the gene under. -/
  functionalCategory : String
  /-- what was compared within each strain. -/
  comparison : String
  /-- the scale the change is printed on. -/
  scale : String
  /-- what the "±" figure is; `none` when not stated. -/
  spreadKind : Option String
  /-- how the figures were obtained. -/
  measurement : String
  /-- the change in each strain. -/
  strainValues : List StrainLogFoldChange
  /-- the strains and conditions. -/
  population : String
  /-- where the figures come from. -/
  source : String
  deriving DecidableEq, Repr

/-- A reported P value is at most a bound: the printed value, or the printed upper bound when
    only a bound is printed, does not exceed the bound. Written with `<` only. -/
def ReportedPValueAtMostBound (p : PValueAsReported) (bound : Rat) : Bool :=
  match p with
  | .equals v => decide (¬ (bound < v))
  | .below b => decide (¬ (bound < b))

/-- A reported P value is above a bound: the printed value exceeds it. A value printed only
    as an upper bound ("P < b") never counts as above a bound, because the value itself is
    not printed. -/
def ReportedPValueAboveBound (p : PValueAsReported) (bound : Rat) : Bool :=
  match p with
  | .equals v => decide (bound < v)
  | .below _ => false

/-- A printed log2 fold change reaches a change of at least twofold in one direction or the
    other: on the base-two logarithmic scale on which fold changes are printed, a twofold
    change is a change of one, so the printed value is at least one in magnitude. -/
def ChangedAtLeastTwofoldOnLog2Scale (log2FoldChange : Rat) : Bool :=
  decide (¬ (log2FoldChange < 1)) || decide (¬ ((-1 : Rat) < log2FoldChange))

/-- how the screen scored a mutant strain's sensitivity. -/
private def screenSpotAssay : String :=
  "spot assay of serially diluted cell suspensions on YPD plates with and without H2O2, incubated at 30°C for 48 hours, each mutant strain tested in triplicate"

/-- the mutant library screened. -/
private def screenLibrary : String :=
  "a comprehensive Candida albicans transcription factor deletion mutant library of 211 transcription factor mutant strains"

/-- what each transcriptome comparison compared. -/
private def treatedVersusUntreated : String :=
  "the strain in the presence of H2O2 against the same strain in the absence of H2O2"

/-- how the expression was profiled. -/
private def rnaSeqProfiling : String :=
  "genome-wide transcriptional profiling by RNA sequencing in the presence and absence of H2O2, each sample in duplicate"

/-- the gene set of the enrichment tables of commonly regulated genes. -/
private def commonGeneSet : String :=
  "the genes differentially regulated in common among all five transcription factor mutant strains hypersensitive to H2O2 (KO_H vs. KO)"

/-- the five hypersensitive mutant strains, as the paper names the set. -/
private def fiveMutantStrains : String :=
  "all five transcription factor mutant strains hypersensitive to H2O2"

/-- Skn7 deletion mutant: hypersensitive to H2O2 in the screen. -/
def R60270bef3ba8999a : Record TranscriptionFactorMutantOxidantSensitivity :=
  { value := { transcriptionFactor := "Skn7", strainLabel := "TF083", oxidant := "H2O2",
               oxidantConcentrationMilliMolar := 5, phenotype := .hypersensitive,
               comparator := "the isogenic wildtype strain SN250", assay := screenSpotAssay,
               screenedLibrary := screenLibrary, source := "this paper, screened by the authors" },
    intake := W4390146061_intake }

/-- Dpb4 deletion mutant: hypersensitive to H2O2 in the screen. -/
def Rad243b4f647217e8 : Record TranscriptionFactorMutantOxidantSensitivity :=
  { value := { transcriptionFactor := "Dpb4", strainLabel := "TF094", oxidant := "H2O2",
               oxidantConcentrationMilliMolar := 5, phenotype := .hypersensitive,
               comparator := "the isogenic wildtype strain SN250", assay := screenSpotAssay,
               screenedLibrary := screenLibrary, source := "this paper, screened by the authors" },
    intake := W4390146061_intake }

/-- Cap1 deletion mutant: hypersensitive to H2O2 in the screen. -/
def R75c400b979a03d81 : Record TranscriptionFactorMutantOxidantSensitivity :=
  { value := { transcriptionFactor := "Cap1", strainLabel := "TF140", oxidant := "H2O2",
               oxidantConcentrationMilliMolar := 5, phenotype := .hypersensitive,
               comparator := "the isogenic wildtype strain SN250", assay := screenSpotAssay,
               screenedLibrary := screenLibrary, source := "this paper, screened by the authors" },
    intake := W4390146061_intake }

/-- Dal81 deletion mutant: hypersensitive to H2O2 in the screen. -/
def R11e25db3c9efdaca : Record TranscriptionFactorMutantOxidantSensitivity :=
  { value := { transcriptionFactor := "Dal81", strainLabel := "TF155", oxidant := "H2O2",
               oxidantConcentrationMilliMolar := 5, phenotype := .hypersensitive,
               comparator := "the isogenic wildtype strain SN250", assay := screenSpotAssay,
               screenedLibrary := screenLibrary, source := "this paper, screened by the authors" },
    intake := W4390146061_intake }

/-- Stp2 deletion mutant: hypersensitive to H2O2 in the screen. -/
def Rb368d35d49655883 : Record TranscriptionFactorMutantOxidantSensitivity :=
  { value := { transcriptionFactor := "Stp2", strainLabel := "TF162", oxidant := "H2O2",
               oxidantConcentrationMilliMolar := 5, phenotype := .hypersensitive,
               comparator := "the isogenic wildtype strain SN250", assay := screenSpotAssay,
               screenedLibrary := screenLibrary, source := "this paper, screened by the authors" },
    intake := W4390146061_intake }

/-- The criterion this paper states for a transcription factor having a role in the response
    to H2O2: its deletion mutant strain is hypersensitive to H2O2. -/
def R48406918425df95f : Record StatedStressInvolvementCriterion :=
  { value := { role := "involved in the C. albicans response to H2O2", stressAgent := "H2O2",
               requiredPhenotype := .hypersensitive,
               source := "this paper, stated by the authors" },
    intake := W4390146061_intake }

/-- Growth of the wildtype strain at the concentration chosen for the screen. -/
def Rb8641eb4d559e579 : Record OxidantGrowthReductionStatement :=
  { value := { strainLabel := "the isogenic wildtype strain", oxidant := "H2O2",
               concentrationMilliMolar := 5, growthReductionPercent := 50, approximate := true,
               assay := "spot assay on YPD plates",
               basis := "stated in the results; the growth itself is shown only in the paper's spot assay figure",
               source := "this paper, observed by the authors" },
    intake := W4390146061_intake }

/-- The criterion this paper states for a differentially expressed gene. -/
def R467b73ffd040e322 : Record StatedDifferentialExpressionCriterion :=
  { value := { outcome := "differentially expressed gene",
               foldChangeThreshold := "greater than or equal to two",
               pValueThreshold := 0.05, pValueAdjustment := "Benjamini-corrected",
               tool := "EdgeR", source := "this paper, stated by the authors" },
    intake := W4390146061_intake }

/-- Transcriptionally active regions detected by the sequencing. -/
def Rf708d61b511800fe : Record TranscriptomeDetectionSummary :=
  { value := { transcriptionallyActiveRegions := .asPrinted "6,376",
               novelTranscriptionallyActiveRegions := 285,
               population := "the wildtype strain and the five transcription factor mutant strains hypersensitive to H2O2, in the presence and absence of H2O2",
               method := "RNA sequencing of each sample in duplicate",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Upregulated genes with H2O2 in the skn7 deletion mutant. -/
def R9b3acb9f82a39772 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF083", comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 550,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Upregulated genes with H2O2 in the dpb4 deletion mutant. -/
def R06ba8e40fe264625 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF094", comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 240,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Upregulated genes with H2O2 in the cap1 deletion mutant. -/
def Rdd0a4ad520530804 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF140", comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 961,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Upregulated genes with H2O2 in the dal81 deletion mutant. -/
def R17502d47ead2a8f5 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF155", comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 148,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Upregulated genes with H2O2 in the stp2 deletion mutant. -/
def R5905af4075e645ce : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF162", comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 105,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Downregulated genes with H2O2 in the skn7 deletion mutant. -/
def R02e557234c3675c3 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF083", comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 828,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Downregulated genes with H2O2 in the dpb4 deletion mutant. -/
def R59a38ecd5ab8fe48 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF094", comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 778,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Downregulated genes with H2O2 in the cap1 deletion mutant. -/
def R2bae3dc6922c92c8 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF140", comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 888,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Downregulated genes with H2O2 in the dal81 deletion mutant. -/
def R07225596a3c02169 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF155", comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 278,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Downregulated genes with H2O2 in the stp2 deletion mutant. -/
def R55a1aa1aca18ea41 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "TF162", comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 214,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Upregulated genes with H2O2 in the wildtype strain. -/
def Rbb76c97cc2b3d4d8 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "SN250", comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 62,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Downregulated genes with H2O2 in the wildtype strain. -/
def Rb5c7931cff9e5b17 : Record StrainDifferentialExpressionCount :=
  { value := { strainLabel := "SN250", comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 80,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Genes upregulated with H2O2 in common among all five hypersensitive mutant strains. -/
def R6a05c0d459368f94 : Record SharedDifferentialExpressionCount :=
  { value := { strains := fiveMutantStrains, comparison := treatedVersusUntreated,
               direction := .upregulated, geneCount := 15,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- Genes downregulated with H2O2 in common among all five hypersensitive mutant strains. -/
def R22defb39d8835d84 : Record SharedDifferentialExpressionCount :=
  { value := { strains := fiveMutantStrains, comparison := treatedVersusUntreated,
               direction := .downregulated, geneCount := 48,
               criterion := "differentially expressed as defined in this paper's methods",
               profiling := rnaSeqProfiling, source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- GO enrichment of the commonly regulated genes: hexose catabolic process. -/
def R8a9baba2a08ca519 : Record EnrichedFunctionalTerm :=
  { value := { resource := .geneOntology, termId := "0019320", term := "Hexose catabolic process",
               geneSet := commonGeneSet, p := .below 0.0001, pAdjustment := none,
               tool := "Goatools",
               placement := "one of the top five significantly enriched GO terms the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- GO enrichment of the commonly regulated genes: iron coordination entity transport. -/
def R26106cf52c391558 : Record EnrichedFunctionalTerm :=
  { value := { resource := .geneOntology, termId := "1901678",
               term := "Iron coordination entity transport",
               geneSet := commonGeneSet, p := .equals 0.0001, pAdjustment := none,
               tool := "Goatools",
               placement := "one of the top five significantly enriched GO terms the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- GO enrichment of the commonly regulated genes: monosaccharide catabolic process. -/
def Rb62d548692e1228c : Record EnrichedFunctionalTerm :=
  { value := { resource := .geneOntology, termId := "0046365",
               term := "Monosaccharide catabolic process",
               geneSet := commonGeneSet, p := .equals 0.0002, pAdjustment := none,
               tool := "Goatools",
               placement := "one of the top five significantly enriched GO terms the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- GO enrichment of the commonly regulated genes: metal ion transport. -/
def R6ad1b4d9fee4195d : Record EnrichedFunctionalTerm :=
  { value := { resource := .geneOntology, termId := "0030001", term := "Metal ion transport",
               geneSet := commonGeneSet, p := .equals 0.0004, pAdjustment := none,
               tool := "Goatools",
               placement := "one of the top five significantly enriched GO terms the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- GO enrichment of the commonly regulated genes: transition metal ion transport. -/
def R6296526cf94719a3 : Record EnrichedFunctionalTerm :=
  { value := { resource := .geneOntology, termId := "0000041",
               term := "Transition metal ion transport",
               geneSet := commonGeneSet, p := .equals 0.0007, pAdjustment := none,
               tool := "Goatools",
               placement := "one of the top five significantly enriched GO terms the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- KEGG enrichment of the commonly regulated genes: sphingolipid metabolism. -/
def Rc0696bd1168936ea : Record EnrichedFunctionalTerm :=
  { value := { resource := .kegg, termId := "map00600", term := "Sphingolipid metabolism",
               geneSet := commonGeneSet, p := .equals 0.0115, pAdjustment := none, tool := "KOBAS",
               placement := "one of the top five significantly enriched KEGG pathways the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- KEGG enrichment of the commonly regulated genes: fructose and mannose metabolism. -/
def Rb4d02fc69677d244 : Record EnrichedFunctionalTerm :=
  { value := { resource := .kegg, termId := "map00051",
               term := "Fructose and mannose metabolism",
               geneSet := commonGeneSet, p := .equals 0.0246, pAdjustment := none, tool := "KOBAS",
               placement := "one of the top five significantly enriched KEGG pathways the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- KEGG enrichment of the commonly regulated genes: glycerolipid metabolism. -/
def R28b9f0379847c5fd : Record EnrichedFunctionalTerm :=
  { value := { resource := .kegg, termId := "map00561", term := "Glycerolipid metabolism",
               geneSet := commonGeneSet, p := .equals 0.0303, pAdjustment := none, tool := "KOBAS",
               placement := "one of the top five significantly enriched KEGG pathways the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- KEGG enrichment of the commonly regulated genes: amino sugar and nucleotide sugar
    metabolism. -/
def Rf251e72fcacf1027 : Record EnrichedFunctionalTerm :=
  { value := { resource := .kegg, termId := "map00520",
               term := "Amino sugar and nucleotide sugar metabolism",
               geneSet := commonGeneSet, p := .equals 0.0307, pAdjustment := none, tool := "KOBAS",
               placement := "one of the top five significantly enriched KEGG pathways the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- KEGG enrichment of the commonly regulated genes: pyruvate metabolism. -/
def R08e6e866bc116aa7 : Record EnrichedFunctionalTerm :=
  { value := { resource := .kegg, termId := "map00620", term := "Pyruvate metabolism",
               geneSet := commonGeneSet, p := .equals 0.0464, pAdjustment := none, tool := "KOBAS",
               placement := "one of the top five significantly enriched KEGG pathways the paper's table presents",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- The KEGG pathways the paper states are the three most enriched across the five
    hypersensitive mutant strains. -/
def R6f26bf5ab2432d78 : Record ReportedTopEnrichedTerms :=
  { value := { resource := .kegg,
               terms := ["glycolysis/gluconeogenesis",
                         "amino sugar and nucleotide sugar metabolism", "ribosome synthesis"],
               ranking := "the three most enriched KEGG pathways across all five transcription factor mutant strains",
               geneSets := "the genes of each hypersensitive mutant strain in the presence of H2O2 against its absence",
               comparison := treatedVersusUntreated, tool := "KOBAS",
               basis := "stated in the results; the enrichment values are shown only in the paper's bubble chart and correlation figures",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- The KEGG pathway the paper states is enriched in common among the five hypersensitive
    mutant strains. -/
def R01a4e42ccbd4b5a4 : Record ReportedTopEnrichedTerms :=
  { value := { resource := .kegg, terms := ["amino sugar and nucleotide sugar metabolism"],
               ranking := "the enriched pathway in common among the five mutant strains",
               geneSets := "the genes of each hypersensitive mutant strain in the presence of H2O2 against its absence",
               comparison := treatedVersusUntreated, tool := "KOBAS",
               basis := "stated in the results; the enrichment values are shown only in the paper's bubble chart figure",
               source := "this paper, computed by the authors" },
    intake := W4390146061_intake }

/-- how the printed log2 fold changes were obtained. -/
private def tableFoldChangeMeasurement : String :=
  "log2 fold change printed in the paper's table of expression changes; the table does not state whether these figures come from the RNA sequencing or from the RT-qPCR validation"

/-- the strains and conditions of the table of expression changes. -/
private def tablePopulation : String :=
  "Candida albicans transcription factor deletion mutant strains hypersensitive to H2O2, grown with and without H2O2"

/-- CFL2 expression change in the five hypersensitive mutant strains. -/
def R2e02b3f1a1161fcb : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "CFL2", geneId := "gene3747", description := some "Oxidoreductase",
               functionalCategory := "oxidation reduction",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -7.11, spread := 1.51 },
                                { strainLabel := "TF094", logFoldChange := -1.83, spread := 0.03 },
                                { strainLabel := "TF140", logFoldChange := -10.36, spread := 5.71 },
                                { strainLabel := "TF155", logFoldChange := -4.73, spread := 0.34 },
                                { strainLabel := "TF162", logFoldChange := -2.66, spread := 0.73 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- CFL4 expression change in the five hypersensitive mutant strains. -/
def Rcf6ce5de86ea304f : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "CFL4", geneId := "gene4020", description := none,
               functionalCategory := "oxidation reduction",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -3.33, spread := 0.59 },
                                { strainLabel := "TF094", logFoldChange := -2.25, spread := 0.55 },
                                { strainLabel := "TF140", logFoldChange := -3.48, spread := 1.16 },
                                { strainLabel := "TF155", logFoldChange := -3.53, spread := 0.47 },
                                { strainLabel := "TF162", logFoldChange := -2.36, spread := 0.25 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- SOD4 expression change in the five hypersensitive mutant strains. -/
def Re18b2583354c52f6 : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "SOD4", geneId := "gene1465", description := none,
               functionalCategory := "oxidation reduction",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -4.77, spread := 1.32 },
                                { strainLabel := "TF094", logFoldChange := -1.62, spread := 1.47 },
                                { strainLabel := "TF140", logFoldChange := -5.02, spread := 2.44 },
                                { strainLabel := "TF155", logFoldChange := -3.30, spread := 0.15 },
                                { strainLabel := "TF162", logFoldChange := -2.15, spread := 0.17 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- ECM21 expression change in the five hypersensitive mutant strains. -/
def R1646ed6d0f0aa1eb : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "ECM21", geneId := "gene979", description := none,
               functionalCategory := "membrane",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -4.62, spread := 1.01 },
                                { strainLabel := "TF094", logFoldChange := -7.12, spread := 2.80 },
                                { strainLabel := "TF140", logFoldChange := -5.89, spread := 1.69 },
                                { strainLabel := "TF155", logFoldChange := -1.10, spread := 0.52 },
                                { strainLabel := "TF162", logFoldChange := -2.47, spread := 0.82 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- ATO1 expression change in the five hypersensitive mutant strains. -/
def R5e87fea85db33d4e : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "ATO1", geneId := "gene2526", description := none,
               functionalCategory := "membrane",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -10.01, spread := 4.47 },
                                { strainLabel := "TF094", logFoldChange := -6.54, spread := 2.36 },
                                { strainLabel := "TF140", logFoldChange := -9.51, spread := 3.98 },
                                { strainLabel := "TF155", logFoldChange := -2.80, spread := 0.58 },
                                { strainLabel := "TF162", logFoldChange := -1.70, spread := 0.69 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- PGA34 expression change in the five hypersensitive mutant strains. -/
def R1c89d8228aded619 : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "PGA34", geneId := "gene5500",
               description := some "GPI-anchored protein", functionalCategory := "membrane",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -2.88, spread := 0.60 },
                                { strainLabel := "TF094", logFoldChange := -3.07, spread := 0.49 },
                                { strainLabel := "TF140", logFoldChange := -4.70, spread := 1.51 },
                                { strainLabel := "TF155", logFoldChange := -2.59, spread := 0.22 },
                                { strainLabel := "TF162", logFoldChange := -4.99, spread := 1.31 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- SCW4 expression change in the five hypersensitive mutant strains. -/
def Rba2fc94ec2ab48ee : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "SCW4", geneId := "gene238", description := some "Cell wall protein",
               functionalCategory := "cell wall",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -1.98, spread := 0.34 },
                                { strainLabel := "TF094", logFoldChange := -5.24, spread := 0.85 },
                                { strainLabel := "TF140", logFoldChange := -2.54, spread := 0.06 },
                                { strainLabel := "TF155", logFoldChange := -3.10, spread := 2.10 },
                                { strainLabel := "TF162", logFoldChange := -2.26, spread := 1.63 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- QDR1 expression change in the five hypersensitive mutant strains. -/
def R569e1e2ac5980eb1 : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "QDR1", geneId := "gene5644",
               description := some "Multidrug transporter", functionalCategory := "transporters",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := 9.77, spread := 4.47 },
                                { strainLabel := "TF094", logFoldChange := 4.25, spread := 0.93 },
                                { strainLabel := "TF140", logFoldChange := 1.36, spread := 0.36 },
                                { strainLabel := "TF155", logFoldChange := 2.19, spread := 0.40 },
                                { strainLabel := "TF162", logFoldChange := 2.98, spread := 0.34 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- PHO89 expression change in the five hypersensitive mutant strains. -/
def R6f8367171eaf6aa7 : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "PHO89", geneId := "gene3391",
               description := some "Phosphate permease", functionalCategory := "transporters",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -12.58, spread := 8.5 },
                                { strainLabel := "TF094", logFoldChange := -10.19, spread := 3.68 },
                                { strainLabel := "TF140", logFoldChange := -9.07, spread := 4.32 },
                                { strainLabel := "TF155", logFoldChange := 1.36, spread := 0.36 },
                                { strainLabel := "TF162", logFoldChange := 1.33, spread := 0.94 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- FGR2 expression change in the five hypersensitive mutant strains. -/
def R7de912fe50baa89a : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "FGR2", geneId := "gene4892",
               description := some "Phosphate transporter", functionalCategory := "transporters",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -4.96, spread := 1.64 },
                                { strainLabel := "TF094", logFoldChange := -5.82, spread := 1.50 },
                                { strainLabel := "TF140", logFoldChange := -7.04, spread := 3.05 },
                                { strainLabel := "TF155", logFoldChange := 3.8, spread := 0.43 },
                                { strainLabel := "TF162", logFoldChange := -0.95, spread := 0.53 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- HSP30 expression change in the five hypersensitive mutant strains. -/
def Rc7e11a7a78a26350 : Record GeneLogFoldChangeAcrossStrains :=
  { value := { geneName := "HSP30", geneId := "gene186",
               description := some "Heat shock protein", functionalCategory := "other",
               comparison := "the mutant strain in the presence of H2O2 against the same strain in its absence (KO_H vs. KO)",
               scale := "base-two logarithm of the fold change", spreadKind := none,
               measurement := tableFoldChangeMeasurement,
               strainValues := [{ strainLabel := "TF083", logFoldChange := -7.79, spread := 3.27 },
                                { strainLabel := "TF094", logFoldChange := -8.04, spread := 1.93 },
                                { strainLabel := "TF140", logFoldChange := -6.94, spread := 2.36 },
                                { strainLabel := "TF155", logFoldChange := -1.67, spread := 0.40 },
                                { strainLabel := "TF162", logFoldChange := -3.87, spread := 1.17 }],
               population := tablePopulation, source := "this paper, measured by the authors" },
    intake := W4390146061_intake }

/-- the transcription factor mutant strains this paper's screen found hypersensitive to
    H2O2, as one list. -/
def W4390146061_hypersensitiveMutants : List TranscriptionFactorMutantOxidantSensitivity :=
  [R60270bef3ba8999a.value, Rad243b4f647217e8.value, R75c400b979a03d81.value,
   R11e25db3c9efdaca.value, Rb368d35d49655883.value]

/-- the gene expression changes recorded from this paper's table of expression changes. -/
def W4390146061_geneChanges : List GeneLogFoldChangeAcrossStrains :=
  [R2e02b3f1a1161fcb.value, Rcf6ce5de86ea304f.value, Re18b2583354c52f6.value,
   R1646ed6d0f0aa1eb.value, R5e87fea85db33d4e.value, R1c89d8228aded619.value,
   Rba2fc94ec2ab48ee.value, R569e1e2ac5980eb1.value, R6f8367171eaf6aa7.value,
   R7de912fe50baa89a.value, Rc7e11a7a78a26350.value]

/-- Claim 1: identified five transcription factors (Skn7, Dpb4, Cap1, Dal81 and Stp2) involved in the response to H2O2

    The paper's criterion for a transcription factor being involved in the response to H2O2
    is that its deletion mutant strain is hypersensitive to H2O2. Five mutant strains of the
    screened library, deleted for Skn7, Dpb4, Cap1, Dal81 and Stp2, carry that phenotype
    against the isogenic wildtype strain. -/
theorem W4390146061_claim_1 :
    W4390146061_hypersensitiveMutants.length = 5 ∧
    W4390146061_hypersensitiveMutants.map (fun r => r.transcriptionFactor)
      = ["Skn7", "Dpb4", "Cap1", "Dal81", "Stp2"] ∧
    (∀ r ∈ W4390146061_hypersensitiveMutants,
        r.phenotype = R48406918425df95f.value.requiredPhenotype ∧
        r.oxidant = R48406918425df95f.value.stressAgent) := by
  decide +kernel

/-- Claim 2: Genome-wide transcriptional profiling revealed that H2O2 induced a discreet set of genes differentially regulated in common among the five transcription factor mutant strains identified.

    Proved part: genome-wide transcriptional profiling of each strain with and without H2O2
    found genes differentially regulated in common among all five hypersensitive mutant
    strains, fifteen upregulated and forty-eight downregulated, both counts positive, under
    the paper's own criterion for differential expression.
    not stated: discreet: the paper gives no criterion or threshold for when a set of commonly regulated genes counts as discreet; it prints the counts only. -/
theorem W4390146061_claim_2 :
    R6a05c0d459368f94.value.direction = .upregulated ∧
    R6a05c0d459368f94.value.geneCount = 15 ∧
    0 < R6a05c0d459368f94.value.geneCount ∧
    R22defb39d8835d84.value.direction = .downregulated ∧
    R22defb39d8835d84.value.geneCount = 48 ∧
    0 < R22defb39d8835d84.value.geneCount ∧
    R6a05c0d459368f94.value.strains = R22defb39d8835d84.value.strains ∧
    R6a05c0d459368f94.value.comparison = R22defb39d8835d84.value.comparison ∧
    R6a05c0d459368f94.value.profiling = R22defb39d8835d84.value.profiling := by
  decide +kernel

/-- Claim 3: Functional enrichment analysis identified KEGG pathways pertaining to glycolysis/gluconeogenesis, amino sugar and nucleotide sugar metabolism, and ribosome synthesis as the most enriched pathways.

    Read against the KEGG enrichment analysis carried out for each hypersensitive mutant
    strain with and without H2O2, which is where the paper states this ranking; the
    enrichment values themselves are shown only in its figures. The paper's separate printed
    KEGG table of the commonly regulated genes covers a different gene set and lists other
    pathways. -/
theorem W4390146061_claim_3 :
    R6f26bf5ab2432d78.value.resource = .kegg ∧
    R6f26bf5ab2432d78.value.terms
      = ["glycolysis/gluconeogenesis", "amino sugar and nucleotide sugar metabolism",
         "ribosome synthesis"] := by
  decide +kernel

/-- Claim 4: Furthermore, among the most common differentially expressed genes, hexose catabolism and iron transport were the most enriched GO terms.

    Read against the printed GO enrichment of the genes differentially regulated in common
    among all five hypersensitive mutant strains, ranked by the P values the table prints:
    hexose catabolic process and iron coordination entity transport are the two terms whose
    P value is at most 0.0001, while the P value of each of the other printed terms exceeds
    it. -/
theorem W4390146061_claim_4 :
    R8a9baba2a08ca519.value.resource = .geneOntology ∧
    R8a9baba2a08ca519.value.term = "Hexose catabolic process" ∧
    R26106cf52c391558.value.term = "Iron coordination entity transport" ∧
    R8a9baba2a08ca519.value.geneSet = R26106cf52c391558.value.geneSet ∧
    ReportedPValueAtMostBound R8a9baba2a08ca519.value.p 0.0001 = true ∧
    ReportedPValueAtMostBound R26106cf52c391558.value.p 0.0001 = true ∧
    ReportedPValueAboveBound Rb62d548692e1228c.value.p 0.0001 = true ∧
    ReportedPValueAboveBound R6ad1b4d9fee4195d.value.p 0.0001 = true ∧
    ReportedPValueAboveBound R6296526cf94719a3.value.p 0.0001 = true := by
  decide +kernel

/-- Claim 5: we found that exposure to H2O2 modulates several downstream gene classes involved in fungal virulence.

    Proved part: in each of the five functional gene categories the paper groups its
    expression table by, there is a gene whose printed expression change in the presence of
    H2O2 reaches the paper's own threshold for differential expression, a change of at least
    twofold, in every one of the five hypersensitive transcription factor mutant strains.
    not stated: involved in fungal virulence: the paper measures no virulence and gives no test by which these gene classes count as contributing to virulence; it asserts the connection in its discussion. -/
theorem W4390146061_claim_5 :
    R467b73ffd040e322.value.foldChangeThreshold = "greater than or equal to two" ∧
    (∀ category ∈ ["oxidation reduction", "membrane", "cell wall", "transporters", "other"],
        ∃ g ∈ W4390146061_geneChanges,
          g.functionalCategory = category ∧
          g.strainValues.length = 5 ∧
          (∀ s ∈ g.strainValues, ChangedAtLeastTwofoldOnLog2Scale s.logFoldChange = true)) := by
  decide +kernel

end Organum

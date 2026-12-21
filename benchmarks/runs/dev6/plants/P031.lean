import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2886341570_intake : Intake :=
  { source := "sha256:c4a9cd62b1bc555419315b2e2d304c5a9767594c34ee1cbb2d84295d4fc5a1a8", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+e2f2fcff08b8", submitter := "organum-reader" }

/-- a human nuclear or mitochondrial chromosome as labelled in a variant report
    (hg19 coordinates). No library word names chromosomes; this one separates
    numbered autosomes from the sex chromosomes and mtDNA. -/
inductive HgChromosome where
  /-- a numbered chromosome, e.g. chromosome 5. -/
  | autosome (number : Nat)
  /-- the X chromosome. -/
  | chrX
  /-- the Y chromosome. -/
  | chrY
  /-- the mitochondrial genome. -/
  | chrM

/-- whether a chromosome label is the X chromosome. -/
def HgChromosome.isX : HgChromosome → Bool
  | .chrX => true
  | _ => false

/-- whether a chromosome label is a human autosome (chromosomes 1 to 22). -/
def HgChromosome.isAutosome : HgChromosome → Bool
  | .autosome n => decide (1 ≤ n) && decide (n ≤ 22)
  | _ => false

/-- where a variant lies relative to gene structure, as annotation tables name
    it. No library word exists for this; it is the region class of a single
    variant, not of a gene. -/
inductive VariantGeneRegion where
  /-- 5′ untranslated region. -/
  | utr5
  /-- 3′ untranslated region. -/
  | utr3
  /-- upstream of a gene. -/
  | upstream
  /-- downstream of a gene. -/
  | downstream
  /-- a coding position changing the encoded amino acid. -/
  | nonsynonymousCoding
  /-- inside an intron. -/
  | intronic
  /-- between genes. -/
  | intergenic

/-- whether a region class lies within an exon of a gene: untranslated regions
    and coding sequence are exonic (transcribed exon sequence), introns,
    flanking up/downstream sequence and intergenic sequence are not. -/
def VariantGeneRegion.inExon : VariantGeneRegion → Bool
  | .utr5 => true
  | .utr3 => true
  | .nonsynonymousCoding => true
  | .upstream => false
  | .downstream => false
  | .intronic => false
  | .intergenic => false

/-- a count of variants on one chromosome passing a stated selection, in one
    pedigree's sequencing data. -/
structure ChromosomeVariantSetCount where
  /-- chromosome the variants lie on. -/
  chromosome : HgChromosome
  /-- how the variants were selected. -/
  selection : String
  /-- number of variants. -/
  count : Nat

/-- one row of a printed variant table: chromosome, hg19 position, the sample
    alleles as printed (the paper does not say which is reference), region class
    and related genes. -/
structure PrintedVariantRow where
  /-- chromosome. -/
  chromosome : HgChromosome
  /-- hg19 position. -/
  position : Nat
  /-- sample alleles as printed, e.g. "G/A". -/
  sampleAlleles : String
  /-- region class of the variant. -/
  region : VariantGeneRegion
  /-- related genes as printed. -/
  relatedGenes : List String

/-- a printed table of variants with the selection its rows passed. -/
structure PrintedVariantTable where
  /-- table title as printed. -/
  title : String
  /-- the rows are novel: absent from 1000 Genomes (2015), ExAC and dbSNP147. -/
  novel : Bool
  /-- the rows are specific to MZ twins: shared by all four sequenced MZ twins
      (III10, III11, IV14, IV16). -/
  specificToMZTwins : Bool
  /-- the rows. -/
  rows : List PrintedVariantRow

/-- a single variant as stated in running text, with reference and alternative
    allele and, if stated, its population frequency. -/
structure StatedVariant where
  /-- chromosome. -/
  chromosome : HgChromosome
  /-- hg19 position. -/
  position : Nat
  /-- reference allele. -/
  refAllele : String
  /-- alternative allele. -/
  altAllele : String
  /-- region class. -/
  region : VariantGeneRegion
  /-- gene the variant lies in. -/
  gene : String
  /-- population frequency, if stated. -/
  populationFrequency : Option Rat

/-- a comparison of mtDNA composition across individuals of one maternal
    lineage: candidate sites, their allele fractions, and whether composition
    differences were observed. -/
structure MaternalLineageMtDNAComparison where
  /-- individuals compared. -/
  individuals : List String
  /-- all individuals are from the same maternal lineage. -/
  sameMaternalLineage : Bool
  /-- candidate mtDNA sites detected. -/
  candidateSites : Nat
  /-- novel pedigree-specific sites at full alternative allele fraction in all. -/
  novelSitesFullAltFractionInAll : Nat
  /-- that alternative allele fraction, in percent. -/
  altFractionPercentAtThoseSites : Nat
  /-- remaining sites with a novel minor allele. -/
  remainingSites : Nat
  /-- upper bound (percent) on the minor allele fraction at the remaining sites, in each individual. -/
  remainingSitesMinorAlleleFractionBelowPercent : Nat
  /-- whether composition differences were observed among the MZ twins. -/
  differenceObservedAmongMZTwins : Bool
  /-- whether composition differences were observed among all individuals. -/
  differenceObservedAmongAll : Bool
  /-- sequencing method behind this comparison, if stated. -/
  sequencingMethod : Option String

/-- how a reported p value relates to the printed number. -/
inductive StatedPRelation where
  /-- p equals the printed number (as rounded in print). -/
  | equals
  /-- p is below the printed number. -/
  | lessThan

/-- a p value as reported: relation and printed number. -/
structure StatedPValue where
  /-- relation to the printed number. -/
  relation : StatedPRelation
  /-- printed number. -/
  value : Rat

/-- one enriched pathway reported by a gene-set (pathway) enrichment analysis:
    the gene set tested, the pathway, its p value and the contributing genes. -/
structure PathwayEnrichmentReport where
  /-- description of the gene set tested. -/
  geneSet : String
  /-- number of genes in the tested set, if stated. -/
  geneCount : Option Nat
  /-- pathway name. -/
  pathway : String
  /-- reported p value. -/
  p : StatedPValue
  /-- genes of the set in the pathway, if printed. -/
  pathwayGenes : Option (List String)
  /-- test used, as stated in Methods. -/
  test : String
  /-- whether the printed p is the multiplicity-adjusted one; not stated. -/
  pIsMultiplicityAdjusted : Option Bool

/-- genes reported as involved in a named signalling pathway, with where the
    genes come from. -/
structure GenesInPathway where
  /-- pathway name. -/
  pathway : String
  /-- the genes. -/
  genes : List String
  /-- the genes carry novel candidate SNVs specific to MZ twins. -/
  genesCarryNovelMZSpecificSNVs : Bool

/-- a variant in a gene reported as involved in a named pathway. -/
structure VariantInPathwayGene where
  /-- the variant. -/
  variant : StatedVariant
  /-- the pathway the gene is reported in. -/
  pathway : String

/-- X-chromosome variants specific to the MZ twins of this pedigree (WGS). -/
def Rcd99028ec90ffc0b : Record ChromosomeVariantSetCount :=
  { value := { chromosome := .chrX,
               selection := "variants specific to MZ twins (shared by all four sequenced MZ twins), whole-genome sequencing of this pedigree",
               count := 212 },
    intake := W2886341570_intake }

/-- Table 1: novel X-chromosome variants among those specific to MZ twins. -/
def R49e60fd3f75fcb71 : Record PrintedVariantTable :=
  { value := { title := "Novel Variants in Chromosome X",
               novel := true,
               specificToMZTwins := true,
               rows := [
                 { chromosome := .chrX, position := 117958597, sampleAlleles := "G/A",
                   region := .utr5, relatedGenes := ["ZCCHC12"] },
                 { chromosome := .chrX, position := 118714033, sampleAlleles := "T/C",
                   region := .intronic, relatedGenes := ["UBE2A"] },
                 { chromosome := .chrX, position := 0, sampleAlleles := "A/C",
                   region := .intergenic, relatedGenes := ["SEPT6", "SOWAHD"] },
                 { chromosome := .chrX, position := 119882561, sampleAlleles := "G/A",
                   region := .intergenic, relatedGenes := ["C1GALT1C1", "CT47B1"] },
                 { chromosome := .chrX, position := 120644614, sampleAlleles := "C/T",
                   region := .intergenic, relatedGenes := ["GLUD2", "GRIA3"] } ] },
    intake := W2886341570_intake }

/-- the ZCCHC12 5′UTR variant as stated in the Results text. -/
def Rc8846a63a8d9fc89 : Record StatedVariant :=
  { value := { chromosome := .chrX, position := 117958597, refAllele := "G", altAllele := "A",
               region := .utr5, gene := "ZCCHC12", populationFrequency := none },
    intake := W2886341570_intake }

/-- mtDNA composition across the six maternal-lineage individuals. -/
def R743283b9e3a79602 : Record MaternalLineageMtDNAComparison :=
  { value := { individuals := ["III4", "III5", "III11", "III10", "IV14", "IV16"],
               sameMaternalLineage := true,
               candidateSites := 42,
               novelSitesFullAltFractionInAll := 34,
               altFractionPercentAtThoseSites := 100,
               remainingSites := 8,
               remainingSitesMinorAlleleFractionBelowPercent := 60,
               differenceObservedAmongMZTwins := false,
               differenceObservedAmongAll := false,
               sequencingMethod := none },
    intake := W2886341570_intake }

/-- Table 2: novel non-synonymous autosomal variants specific to MZ twins. -/
def Ra7539afb45349646 : Record PrintedVariantTable :=
  { value := { title := "Novel Non-Synonymous Variants in Autosomes",
               novel := true,
               specificToMZTwins := true,
               rows := [
                 { chromosome := .autosome 5, position := 127599246, sampleAlleles := "T/C",
                   region := .nonsynonymousCoding, relatedGenes := ["FBN2"] },
                 { chromosome := .autosome 6, position := 70916934, sampleAlleles := "C/T",
                   region := .nonsynonymousCoding, relatedGenes := ["COL19A1"] },
                 { chromosome := .autosome 7, position := 142724143, sampleAlleles := "A/G",
                   region := .nonsynonymousCoding, relatedGenes := ["OR9A2"] },
                 { chromosome := .autosome 19, position := 9801032, sampleAlleles := "G/A",
                   region := .nonsynonymousCoding, relatedGenes := ["ZNF812"] },
                 { chromosome := .autosome 19, position := 33464197, sampleAlleles := "A/G",
                   region := .nonsynonymousCoding, relatedGenes := ["C19orf40"] },
                 { chromosome := .autosome 20, position := 34828161, sampleAlleles := "C/A",
                   region := .nonsynonymousCoding, relatedGenes := ["AAR2"] } ] },
    intake := W2886341570_intake }

/-- Table 3(a): epithelial adherens junction signaling for genes with novel MZ-specific SNVs. -/
def R1d77973306b975bb : Record PathwayEnrichmentReport :=
  { value := { geneSet := "genes containing novel SNVs specific to MZ twins",
               geneCount := none,
               pathway := "Epithelial adherens junction signaling",
               p := { relation := .equals, value := (0.0110 : Rat) },
               pathwayGenes := some ["FGFR1", "MYH7B", "TUBB6"],
               test := "hypergeometric test, adjusted for multiple testing with the Benjamini and Hochberg false discovery rate",
               pIsMultiplicityAdjusted := none },
    intake := W2886341570_intake }

/-- TRIOBP and TUBB6 reported in the GTPase family mediated signal pathway. -/
def Rec90b490fd6a3996 : Record GenesInPathway :=
  { value := { pathway := "GTPase family mediated signal pathway",
               genes := ["TRIOBP", "TUBB6"],
               genesCarryNovelMZSpecificSNVs := true },
    intake := W2886341570_intake }

/-- the TBC1D22A 3′UTR variant, an example of a very-low-frequency variant in a GTPase-pathway gene. -/
def Ra0ce251f1db0bf75 : Record VariantInPathwayGene :=
  { value := { variant := { chromosome := .autosome 22, position := 47571026, refAllele := "C",
                            altAllele := "T", region := .utr3, gene := "TBC1D22A",
                            populationFrequency := some (0.0004 : Rat) },
               pathway := "GTPase family mediated signal pathway" },
    intake := W2886341570_intake }

/-- tight junction signaling for genes covered by MZ-specific CNVs, as stated in the Results text. -/
def Rec2b7ce1cb818b72 : Record PathwayEnrichmentReport :=
  { value := { geneSet := "genes covered by copy number variations specific to MZ twins",
               geneCount := some 533,
               pathway := "tight junction signaling",
               p := { relation := .lessThan, value := (0.001 : Rat) },
               pathwayGenes := none,
               test := "hypergeometric test, adjusted for multiple testing with the Benjamini and Hochberg false discovery rate",
               pIsMultiplicityAdjusted := none },
    intake := W2886341570_intake }

/-- Table 3(b): tight junction signaling for genes covered by novel MZ-specific CNVs, as printed in the table. -/
def R6dd406e275ac7cf3 : Record PathwayEnrichmentReport :=
  { value := { geneSet := "genes covered by novel CNVs specific to MZ twins",
               geneCount := none,
               pathway := "Tight junction signaling",
               p := { relation := .equals, value := (0.0010 : Rat) },
               pathwayGenes := some ["AKT2", "AKT3", "CLDN4", "CLDN18", "MAGI2", "MARK2", "NECTIN2",
                                     "PATJ", "PPP2R3A", "PPP2R5C", "PPKAR1B", "RELA", "SMURF1", "TGFB3"],
               test := "hypergeometric test, adjusted for multiple testing with the Benjamini and Hochberg false discovery rate",
               pIsMultiplicityAdjusted := none },
    intake := W2886341570_intake }

/-- Claim 1: For variations specific to MZ twins, five novel variants were observed in the X chromosome.
    Proved over Table 1 (five rows, all on chromosome X, novel and MZ-specific). The Discussion
    speaks of six novel X variations; that conflicting count is listed as not recorded. -/
theorem W2886341570_claim_1 :
    R49e60fd3f75fcb71.value.specificToMZTwins = true ∧
    R49e60fd3f75fcb71.value.novel = true ∧
    R49e60fd3f75fcb71.value.rows.length = 5 ∧
    R49e60fd3f75fcb71.value.rows.all (fun r => r.chromosome.isX) = true :=
  ⟨rfl, rfl, by decide, rfl⟩

/-- the paper's position. -/
def paperPosition : Rat := 118868420

/-- Claim 2: only one variant was exonic, located at the 5'UTR region of ZCCHC12 (chrX: 117958597, G > A)
    Among the Table 1 rows exactly one lies in an exon, at 117958597 in ZCCHC12; the Results text
    gives it as chrX 117958597 G>A in the 5′UTR. -/
theorem W2886341570_claim_2 :
    (((R49e60fd3f75fcb71.value.rows.filter (fun r => r.region.inExon)).map (fun r => r.position))
      = [117958597] ∧
    ((R49e60fd3f75fcb71.value.rows.filter (fun r => r.region.inExon)).map (fun r => r.relatedGenes))
      = [["ZCCHC12"]] ∧
    Rc8846a63a8d9fc89.value.chromosome = HgChromosome.chrX ∧
    Rc8846a63a8d9fc89.value.position = 117958597 ∧
    Rc8846a63a8d9fc89.value.refAllele = "G" ∧
    Rc8846a63a8d9fc89.value.altAllele = "A" ∧
    Rc8846a63a8d9fc89.value.region = VariantGeneRegion.utr5 ∧
    Rc8846a63a8d9fc89.value.gene = "ZCCHC12") ∧
    paperPosition = 118868420 :=
  ⟨(⟨by decide, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩), rfl⟩

/-- Claim 3: consistent mitochondrial DNA composition in the maternal linage precluded roles of mitochondria for this trait
    Proved: in the six maternal-lineage individuals no composition differences were observed.
    not stated: precluded roles of mitochondria: the paper gives no test (no sensitivity, power or
    model) by which an absence of observed composition differences excludes a mitochondrial role. -/
theorem W2886341570_claim_3 :
    R743283b9e3a79602.value.sameMaternalLineage = true ∧
    R743283b9e3a79602.value.differenceObservedAmongAll = false :=
  ⟨rfl, rfl⟩

/-- Claim 4: In this pedigree, autosomes also contain diverse variations specific to MZ twins.
    Proved: Table 2 lists MZ-specific variants, all on autosomes.
    not stated: diverse: the paper gives no criterion for when a set of variations counts as diverse. -/
theorem W2886341570_claim_4 :
    Ra7539afb45349646.value.specificToMZTwins = true ∧
    0 < Ra7539afb45349646.value.rows.length ∧
    Ra7539afb45349646.value.rows.all (fun r => r.chromosome.isAutosome) = true :=
  ⟨rfl, by decide, rfl⟩

/-- Claim 5: Pathway analysis revealed a significant enrichment of genes carrying novel SNVs in the epithelial adherens junction-signaling pathway (p = .011), contributed by FGFR1, TUBB6, and MYH7B.
    not stated: significant: the paper states the test (hypergeometric, Benjamini-Hochberg) but no
    significance level, and does not say whether the printed p is the adjusted one. -/
theorem W2886341570_claim_5 :
    R1d77973306b975bb.value.geneSet = "genes containing novel SNVs specific to MZ twins" ∧
    R1d77973306b975bb.value.pathway = "Epithelial adherens junction signaling" ∧
    R1d77973306b975bb.value.p.relation = StatedPRelation.equals ∧
    R1d77973306b975bb.value.p.value = (0.011 : Rat) ∧
    (∃ gs, R1d77973306b975bb.value.pathwayGenes = some gs ∧
      "FGFR1" ∈ gs ∧ "TUBB6" ∈ gs ∧ "MYH7B" ∈ gs) :=
  ⟨rfl, rfl, rfl, by decide +kernel,
   ⟨["FGFR1", "MYH7B", "TUBB6"], rfl,
    List.Mem.head _,
    List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)),
    List.Mem.tail _ (List.Mem.head _)⟩⟩

/-- Claim 6: TBC1D22A, TRIOBP, and TUBB6, also carrying similar SNVs, were involved in the GTPase family-mediated signal pathway
    Proved: TRIOBP and TUBB6 (genes carrying novel MZ-specific SNVs) and TBC1D22A (carrying a
    3′UTR variant) are each reported in the GTPase family mediated signal pathway.
    not stated: similar: the paper gives no criterion for when two SNVs count as similar. -/
theorem W2886341570_claim_6 :
    Rec90b490fd6a3996.value.pathway = "GTPase family mediated signal pathway" ∧
    "TRIOBP" ∈ Rec90b490fd6a3996.value.genes ∧
    "TUBB6" ∈ Rec90b490fd6a3996.value.genes ∧
    Rec90b490fd6a3996.value.genesCarryNovelMZSpecificSNVs = true ∧
    Ra0ce251f1db0bf75.value.variant.gene = "TBC1D22A" ∧
    Ra0ce251f1db0bf75.value.pathway = "GTPase family mediated signal pathway" :=
  ⟨rfl, List.Mem.head _, List.Mem.tail _ (List.Mem.head _), rfl, rfl, rfl⟩

/-- Claim 7: gene-set enrichment analysis for 533 genes covered by copy number variations specific to MZ twins illustrated that the tight junction-signaling pathway was significantly enriched (p < .001)
    Proved over the Results-text reading (p < .001). Table 3 prints 0.0010 for the same pathway,
    recorded separately; as a rounded value it does not decide whether p is below .001.
    not stated: significantly: the paper states the test (hypergeometric, Benjamini-Hochberg) but no
    significance level, and does not say whether the printed p is the adjusted one. -/
theorem W2886341570_claim_7 :
    Rec2b7ce1cb818b72.value.geneSet = "genes covered by copy number variations specific to MZ twins" ∧
    Rec2b7ce1cb818b72.value.geneCount = some 533 ∧
    Rec2b7ce1cb818b72.value.pathway = "tight junction signaling" ∧
    Rec2b7ce1cb818b72.value.p.relation = StatedPRelation.lessThan ∧
    Rec2b7ce1cb818b72.value.p.value = (0.001 : Rat) :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

end Organum

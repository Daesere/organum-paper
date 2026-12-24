import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_40562_intake : Intake :=
  { source := "sha256:a0d789f21b813bd1c3b76c1b0eee12a7e29b80507c57d2affa5d49b86589c732", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A materials property whose prediction error on held-out chemical systems is measured,
    with the density functional of its Alexandria reference data. -/
inductive ElementSpaceTarget where
  /-- formation energy per atom, Alexandria PBE calculations -/
  | formationEnergyPBE
  /-- formation energy per atom, Alexandria PBEsol calculations -/
  | formationEnergyPBEsol
  /-- formation energy per atom, Alexandria SCAN calculations -/
  | formationEnergySCAN
  /-- energy above the convex hull, Alexandria PBE calculations -/
  | energyAboveHull
  /-- magnitude of the total magnetic moment of the cell per site, Alexandria PBE calculations -/
  | magnetizationPerAtom
  deriving DecidableEq, Repr

/-- A regression model that sees chemistry only through an element space: the element
    channels are contracted onto a chosen number of channels before the model reads them. -/
inductive ElementSpaceModel where
  /-- ridge regression on the structure-averaged power spectrum of the contracted neighbor density ("lin") -/
  | ridgeOnPowerSpectrum
  /-- per-atom neural network on the power spectrum of the contracted neighbor density ("net") -/
  | atomNetworkOnPowerSpectrum
  /-- cubic polynomial in the composition-weighted mean element vector, plus a term linear in the element fractions ("pl3") -/
  | compositionCubicPolynomial
  deriving DecidableEq, Repr

/-- The set of chemical elements a model covers. -/
inductive ElementSetChoice where
  /-- the twenty-five d-block metals studied by Lopanitsyna et al. -/
  | dBlockMetals
  /-- the eighty-six common elements -/
  | commonElements
  deriving DecidableEq, Repr

/-- A published element embedding distributed with the ElementEmbeddings package. -/
inductive PublishedElementEmbedding where
  /-- Magpie (tabulated properties) -/
  | magpie
  /-- Oliynyk (tabulated properties) -/
  | oliynyk
  /-- XenonPy (tabulated properties) -/
  | xenonPy
  /-- mat2vec (literature) -/
  | mat2vec
  /-- MatScholar (literature) -/
  | matScholar
  /-- MatSciBERT (literature) -/
  | matSciBERT
  /-- MEGNet (model of crystal structures) -/
  | megNet
  /-- SkipAtom (model of crystal structures) -/
  | skipAtom
  /-- CGNF (model of crystal structures) -/
  | cgnf
  /-- CrystaLLM (model of crystal structures) -/
  | crystaLLM
  /-- Chemeleon (model of crystal structures) -/
  | chemeleon
  /-- CHGNet (universal interatomic potential) -/
  | chgnet
  /-- MACE-MP-0 (universal interatomic potential) -/
  | maceMP0
  /-- ORB v2 (universal interatomic potential) -/
  | orbV2
  /-- SevenNet (universal interatomic potential) -/
  | sevenNet
  deriving DecidableEq, Repr

/-- Where a published element embedding comes from, as the paper groups them. -/
inductive EmbeddingOrigin where
  /-- vectors of tabulated element properties -/
  | tabulatedProperties
  /-- vectors learned from the scientific literature -/
  | literature
  /-- vectors learned by models of crystal structures -/
  | crystalStructureModel
  /-- vectors taken from universal interatomic potentials -/
  | universalInteratomicPotential
  deriving DecidableEq, Repr

/-- The paper's grouping of the fifteen published embeddings by origin. -/
def PublishedElementEmbedding.origin : PublishedElementEmbedding → EmbeddingOrigin
  | .magpie | .oliynyk | .xenonPy => .tabulatedProperties
  | .mat2vec | .matScholar | .matSciBERT => .literature
  | .megNet | .skipAtom | .cgnf | .crystaLLM | .chemeleon => .crystalStructureModel
  | .chgnet | .maceMP0 | .orbV2 | .sevenNet => .universalInteratomicPotential

/-- How the element matrix (the element space) of a model was obtained. -/
inductive ElementSpaceChoice where
  /-- learned jointly with the model on the training set itself (LRN) -/
  | learnedWithModel
  /-- leading principal components of the Wang et al. substitution embedding, no constant column (FIX-SUB) -/
  | substitution
  /-- leading principal components of the substitution embedding plus a constant column (FIX-SUB+) -/
  | substitutionPlusConstant
  /-- learned once on PBE formation energies of a larger training set and then kept fixed in a new task (FIX-LRN) -/
  | transferredLearned
  /-- leading principal components of a published embedding, with a constant column in the structural models -/
  | published (e : PublishedElementEmbedding)
  deriving DecidableEq, Repr

/-- the origin of an element space if it is a published embedding. -/
def ElementSpaceChoice.publishedOrigin : ElementSpaceChoice → Option EmbeddingOrigin
  | .published e => some e.origin
  | _ => none

/-- Size of a training set, in the scales the paper uses. -/
inductive TrainingSetScale where
  /-- one thousand training structures -/
  | thousand
  /-- ten thousand training structures -/
  | tenThousand
  /-- one hundred thousand training structures -/
  | hundredThousand
  /-- the separate draw of ten to the sixth training structures used for the largest runs -/
  | largeDraw
  /-- the full training set of compositions of the composition route -/
  | fullCompositionSet
  deriving DecidableEq, Repr

/-- Held-out test errors of one model with one kind of element space at several
    element-space dimensions, as pairs (dimension, error). Differs from a single test
    error in that it holds a sweep over the dimension of the element space. -/
structure ElementSpaceSweep where
  /-- the property predicted -/
  target     : ElementSpaceTarget
  /-- the model that reads the element space -/
  model      : ElementSpaceModel
  /-- the elements covered -/
  elements   : ElementSetChoice
  /-- how the element matrix was obtained -/
  space      : ElementSpaceChoice
  /-- the training-set size -/
  size       : TrainingSetScale
  /-- training conditions (epochs, seeds), data source and how the test set was chosen -/
  conditions : String
  /-- the error statistic -/
  statistic  : String
  /-- the unit of the errors -/
  unit       : String
  /-- (element-space dimension, test error) as stated -/
  points     : List (Nat × Rat)
  /-- where the values come from in the paper -/
  source     : String

/-- Test errors of several element spaces in one setting (property, model, elements,
    training-set size). -/
structure ElementSpaceComparison where
  /-- the property predicted -/
  target   : ElementSpaceTarget
  /-- the model -/
  model    : ElementSpaceModel
  /-- the elements covered -/
  elements : ElementSetChoice
  /-- the training-set size -/
  size     : TrainingSetScale
  /-- the test error of each element space -/
  errors   : List (ElementSpaceChoice × Rat)

/-- A table of element-space comparisons. -/
structure ElementSpaceComparisonTable where
  /-- what the table holds, its units and conditions -/
  description : String
  /-- the entries -/
  entries     : List ElementSpaceComparison
  /-- where the table comes from -/
  source      : String

/-- Formation-energy test errors of one element space used as a bottleneck of dimension
    four (and eight in the linear model) in three models. -/
structure EmbeddingBottleneckRow where
  /-- the element space -/
  space             : ElementSpaceChoice
  /-- linear model, dimension four -/
  linearAtFour      : Rat
  /-- linear model, dimension eight -/
  linearAtEight     : Rat
  /-- network model, dimension four -/
  networkAtFour     : Rat
  /-- composition model, dimension four -/
  compositionAtFour : Rat

/-- A table of bottleneck errors for several element spaces. -/
structure EmbeddingBottleneckTable where
  /-- conditions and units -/
  description : String
  /-- the rows -/
  rows        : List EmbeddingBottleneckRow

/-- A correlation between a direction of a learned element space and an elemental property. -/
structure ElementSpaceDirectionCorrelation where
  /-- the learned element space analysed -/
  space     : String
  /-- how the direction was obtained -/
  direction : String
  /-- the elemental property correlated with -/
  property  : String
  /-- the elements over which the correlation is computed -/
  elements  : String
  /-- the correlation coefficient r as stated (kind of coefficient not stated) -/
  r         : Rat
  /-- where the value comes from -/
  source    : String

/-- Leave-one-out R squared of an elemental property fitted linearly from learned
    element spaces of three models and from random spaces. -/
structure ElementPropertyRecovery where
  /-- the elemental property -/
  property      : String
  /-- the number of elements fitted -/
  elementCount  : Nat
  /-- network-model space -/
  networkR2     : Rat
  /-- linear-model space -/
  linearR2      : Rat
  /-- composition-model space -/
  compositionR2 : Rat
  /-- random spaces -/
  randomR2      : Rat
  /-- how the fits were made -/
  conditions    : String

/-- the error of a given element space in a comparison, if listed. -/
def ElementSpaceComparison.errorOf (e : ElementSpaceComparison) (k : ElementSpaceChoice) : Option Rat :=
  (e.errors.find? (fun p => p.1 == k)).map (fun p => p.2)

/-- whether element space `a` has a strictly lower error than `b` in a comparison. -/
def ElementSpaceComparison.lowerB (e : ElementSpaceComparison) (a b : ElementSpaceChoice) : Bool :=
  match e.errorOf a, e.errorOf b with
  | some x, some y => decide (x < y)
  | _, _ => false

/-- whether the row of space `k` has the lowest value of `f` in the table. -/
def EmbeddingBottleneckTable.lowestB (t : EmbeddingBottleneckTable) (k : ElementSpaceChoice)
    (f : EmbeddingBottleneckRow → Rat) : Bool :=
  t.rows.any (fun r => r.space == k && t.rows.all (fun q => decide (f r ≤ f q)))

/-- the linear-model errors of a row as a sweep over dimension. -/
def EmbeddingBottleneckRow.linearSweep (r : EmbeddingBottleneckRow) : List (Nat × Rat) :=
  [(4, r.linearAtFour), (8, r.linearAtEight)]

/-- the network-model error of a row as a sweep over dimension. -/
def EmbeddingBottleneckRow.networkSweep (r : EmbeddingBottleneckRow) : List (Nat × Rat) :=
  [(4, r.networkAtFour)]

/-- the composition-model error of a row as a sweep over dimension. -/
def EmbeddingBottleneckRow.compositionSweep (r : EmbeddingBottleneckRow) : List (Nat × Rat) :=
  [(4, r.compositionAtFour)]

/-- whether two sweeps share property, model, elements and training-set size. -/
def ElementSpaceSweep.sameSettingB (a b : ElementSpaceSweep) : Bool :=
  a.target == b.target && a.model == b.model && a.elements == b.elements && a.size == b.size

/-- the lowest error of a sweep is reached at one of `dims`. -/
def sweepOptimumAmongB (pts : List (Nat × Rat)) (dims : List Nat) : Bool :=
  pts.any (fun p => dims.contains p.1 && pts.all (fun q => decide (p.2 ≤ q.2)))

/-- The lowest test error of a dimension sweep is reached at one of the dimensions `dims`. -/
abbrev OptimumAmong (pts : List (Nat × Rat)) (dims : List Nat) : Prop :=
  sweepOptimumAmongB pts dims = true

/-- for every tested learned dimension n, every tested fixed dimension below factor·n has a
    strictly higher error than the learned one at n; and at least one such pair is tested. -/
def sweepNeedsFactorB (fixed learned : List (Nat × Rat)) (factor : Nat) : Bool :=
  learned.all (fun q => fixed.all (fun p => !(decide (p.1 < factor * q.1)) || decide (q.2 < p.2))) &&
  learned.any (fun q => fixed.any (fun p => decide (p.1 < factor * q.1)))

/-- A fixed element space needs at least `factor` times as many dimensions as a learned
    one: at no tested dimension below `factor` times a tested learned dimension does the
    fixed space reach the learned space's error at that dimension. -/
abbrev NeedsAtLeastFactor (fixed learned : List (Nat × Rat)) (factor : Nat) : Prop :=
  sweepNeedsFactorB fixed learned factor = true

/-- `x` lies in the closed range from `lo` to `hi` that a text states. -/
abbrev WithinStatedRange (x lo hi : Rat) : Prop := lo ≤ x ∧ x ≤ hi

/-- whether all elements of a list are different. -/
private def allDistinctB : List ElementSpaceChoice → Bool
  | [] => true
  | x :: xs => !(xs.contains x) && allDistinctB xs

/-- the data source and held-out split used throughout. -/
def heldOutSystems : String :=
  "Alexandria PBE calculations; test set of chemical systems held out from training: each chemical system is assigned to training, validation or test by a hash of its sorted element symbols, so no test compound shares its element set with a training compound"

/-- the error statistic used throughout. -/
private def maeTest : String := "mean absolute error on the held-out test set"

/-- an entry of the reuse table: substitution, freshly learned and transferred spaces. -/
private def reuseEntry (t : ElementSpaceTarget) (m : ElementSpaceModel) (el : ElementSetChoice)
    (s : TrainingSetScale) (sub lrn flrn : Rat) : ElementSpaceComparison :=
  { target := t, model := m, elements := el, size := s,
    errors := [(ElementSpaceChoice.substitutionPlusConstant, sub), (ElementSpaceChoice.learnedWithModel, lrn),
               (ElementSpaceChoice.transferredLearned, flrn)] }

/-- an entry of the supplementary reuse table: three published embeddings and the transferred space. -/
private def publishedReuseEntry (t : ElementSpaceTarget) (m : ElementSpaceModel) (el : ElementSetChoice)
    (s : TrainingSetScale) (xen cg mace flrn : Rat) : ElementSpaceComparison :=
  { target := t, model := m, elements := el, size := s,
    errors := [(ElementSpaceChoice.published .xenonPy, xen), (ElementSpaceChoice.published .cgnf, cg),
               (ElementSpaceChoice.published .maceMP0, mace), (ElementSpaceChoice.transferredLearned, flrn)] }

/-- a row of the published-embedding table. -/
private def embRow (e : PublishedElementEmbedding) (l4 l8 n4 c4 : Rat) : EmbeddingBottleneckRow :=
  { space := .published e, linearAtFour := l4, linearAtEight := l8, networkAtFour := n4, compositionAtFour := c4 }

/-- Network model, learned space, eighty-six elements: formation-energy errors by dimension
    (compound-class table, all test structures). -/
def R92655f48e0c5a39f : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .learnedWithModel, size := .hundredThousand,
        conditions := "seed 0; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(2, 98.6), (3, 56.8), (4, 45.7), (6, 38.3), (8, 35.6), (12, 35.8), (16, 36.6)],
        source := "this paper, supplementary table of formation-energy errors by compound class, column for all test structures" },
    intake := arXiv_2611_40562_intake }

/-- Network model, learned space, eighty-six elements: formation-energy errors at larger dimensions, as rounded in the main text. -/
def R624615bdf34aec5f : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .learnedWithModel, size := .hundredThousand,
        conditions := heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(8, 36), (12, 36), (16, 37), (32, 42)],
        source := "this paper, main text, rounded to whole meV/atom" },
    intake := arXiv_2611_40562_intake }

/-- Network model, learned space, eighty-six elements, the large training draw, ten epochs. -/
def R5b22d462d5177f37 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .learnedWithModel, size := .largeDraw,
        conditions := "ten epochs; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(2, 50), (3, 33), (4, 28), (8, 21), (12, 20), (16, 20), (32, 22)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Network model, substitution space with constant column, eighty-six elements, the large training draw, ten epochs. -/
def Rcd96247f589c15ed : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .substitutionPlusConstant, size := .largeDraw,
        conditions := "ten epochs; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(2, 182), (3, 64), (4, 39), (8, 27), (12, 25), (16, 26), (32, 27)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Network model, learned space, eighty-six elements, the large training draw, twenty epochs. -/
def Ref435c9210144d37 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .learnedWithModel, size := .largeDraw,
        conditions := "twenty epochs; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(2, 39.4), (3, 25.5), (4, 22.7), (8, 17.9), (12, 17.7), (16, 18.3), (32, 20.7)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Network model, substitution space with constant column, eighty-six elements, the large training draw, twenty epochs. -/
def R997f5dc92719f1ea : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .substitutionPlusConstant, size := .largeDraw,
        conditions := "twenty epochs; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(2, 156), (3, 49.0), (4, 31.8), (8, 23.6), (12, 22.5), (16, 23.1), (32, 24.8)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Network model, substitution space with constant column, eighty-six elements, dimension four (compound-class table). -/
def R06845bc46f29ab98 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .substitutionPlusConstant, size := .hundredThousand,
        conditions := "seed 0; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(4, 85.5)],
        source := "this paper, supplementary table of formation-energy errors by compound class, column for all test structures" },
    intake := arXiv_2611_40562_intake }

/-- Network model, substitution space with constant column, eighty-six elements, larger dimensions (main text). -/
def R11bfadbe696777f4 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .atomNetworkOnPowerSpectrum, elements := .commonElements,
        space := .substitutionPlusConstant, size := .hundredThousand,
        conditions := "training-set size not restated in the sentence; it is that of the main sweeps of the section, which the text treats before introducing the larger set; " ++ heldOutSystems,
        statistic := maeTest, unit := "meV/atom",
        points := [(12, 50), (16, 51), (32, 52)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Linear model, learned space, eighty-six elements: formation-energy errors by dimension (compound-class table). -/
def R613a0947a21015f0 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .ridgeOnPowerSpectrum, elements := .commonElements,
        space := .learnedWithModel, size := .hundredThousand,
        conditions := "seed 0; ridge penalty chosen on validation data; " ++ heldOutSystems,
        statistic := maeTest, unit := "meV/atom",
        points := [(3, 99.2), (4, 84.5), (6, 71.0), (8, 64.5), (12, 65.0), (16, 65.8)],
        source := "this paper, supplementary table of formation-energy errors by compound class, column for all test structures" },
    intake := arXiv_2611_40562_intake }

/-- Linear model, substitution space with constant column, eighty-six elements, dimension four (compound-class table). -/
def Rcf9edfb1673f53e7 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .ridgeOnPowerSpectrum, elements := .commonElements,
        space := .substitutionPlusConstant, size := .hundredThousand,
        conditions := "seed 0; " ++ heldOutSystems, statistic := maeTest, unit := "meV/atom",
        points := [(4, 159.4)],
        source := "this paper, supplementary table of formation-energy errors by compound class, column for all test structures" },
    intake := arXiv_2611_40562_intake }

/-- Linear model, substitution space with constant column, eighty-six elements, larger dimensions (main text). -/
def Rcd2f48b3cf38c5d8 : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .ridgeOnPowerSpectrum, elements := .commonElements,
        space := .substitutionPlusConstant, size := .hundredThousand,
        conditions := "training-set size not restated in the sentence; it is that of the main sweeps of the section; " ++ heldOutSystems,
        statistic := maeTest, unit := "meV/atom",
        points := [(8, 114), (16, 93)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Composition model of degree three, learned element vectors, eighty-six elements: formation-energy errors by dimension. -/
def R5cca858e7acd953e : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .compositionCubicPolynomial, elements := .commonElements,
        space := .learnedWithModel, size := .fullCompositionSet,
        conditions := "with three-body terms; element vectors learned jointly for formation energy, band gap and volume; each reduced composition kept once as its lowest-energy polymorph; " ++ heldOutSystems,
        statistic := maeTest, unit := "meV/atom",
        points := [(6, 205), (8, 194), (16, 179), (24, 173), (32, 171)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Composition model of degree three, substitution principal components without constant column, larger dimensions. -/
def R39552cc713c433ae : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .compositionCubicPolynomial, elements := .commonElements,
        space := .substitution, size := .fullCompositionSet,
        conditions := "with three-body terms; principal components weighted by composition; " ++ heldOutSystems,
        statistic := maeTest, unit := "meV/atom",
        points := [(16, 203), (32, 179)],
        source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Composition model of degree three, substitution principal components without constant column, dimension four (embedding table). -/
def Rfd022fde5bf576ac : Record ElementSpaceSweep :=
  { value :=
      { target := .formationEnergyPBE, model := .compositionCubicPolynomial, elements := .commonElements,
        space := .substitution, size := .fullCompositionSet,
        conditions := "degree three, three properties jointly; without the constant column in the composition model; " ++ heldOutSystems,
        statistic := maeTest, unit := "meV/atom",
        points := [(4, 292)],
        source := "this paper, table of published element embeddings, reference row for the substitution embedding" },
    intake := arXiv_2611_40562_intake }

/-- Formation-energy errors of the fifteen published embeddings used as fixed bottlenecks, eighty-six elements. -/
def R4ab926bfdab78ff6 : Record EmbeddingBottleneckTable :=
  { value :=
      { description := "each published embedding reduced to its top principal components without using the target and used as a fixed bottleneck, with a constant column in the structural models; linear model with ten to the fifth training structures, network model with ten to the fourth, composition model of degree three for three properties jointly; formation-energy test errors in meV/atom on held-out chemical systems",
        rows := [
          embRow .magpie 172 126 184 291,
          embRow .oliynyk 177 130 182 289,
          embRow .xenonPy 159 112 163 291,
          embRow .mat2vec 216 153 225 327,
          embRow .matScholar 216 151 218 326,
          embRow .matSciBERT 287 217 320 410,
          embRow .megNet 191 147 169 297,
          embRow .skipAtom 206 136 219 295,
          embRow .cgnf 148 110 166 280,
          embRow .crystaLLM 177 141 193 284,
          embRow .chemeleon 209 166 213 330,
          embRow .chgnet 179 118 182 290,
          embRow .maceMP0 172 121 174 292,
          embRow .orbV2 195 110 193 284,
          embRow .sevenNet 181 143 207 312 ] },
    intake := arXiv_2611_40562_intake }

/-- Formation-energy errors of the learned spaces in the same settings as the published-embedding table. -/
def Rf9a6b787d224b395 : Record EmbeddingBottleneckRow :=
  { value :=
      { space := .learnedWithModel, linearAtFour := 84, linearAtEight := 64, networkAtFour := 75,
        compositionAtFour := 220 },
    intake := arXiv_2611_40562_intake }

/-- Reuse of a four-dimensional element space: substitution, freshly learned and transferred spaces. -/
def R2c7eeb95257277f0 : Record ElementSpaceComparisonTable :=
  { value :=
      { description := "test errors with a four-dimensional element space fixed from the substitution embedding with constant column, learned on the training set itself, or learned once on PBE formation energies of ten to the fifth structures and then kept fixed; mean over three seeds; meV/atom except magnetization in milli Bohr magnetons per atom; held-out chemical systems",
        entries := [
          reuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .dBlockMetals .thousand 108 113 78,
          reuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .dBlockMetals .tenThousand 75 50 50,
          reuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .commonElements .thousand 264 395 178,
          reuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .commonElements .tenThousand 185 114 101,
          reuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 91 60 64,
          reuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 48 33 32,
          reuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .commonElements .thousand 293 167 195,
          reuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .commonElements .tenThousand 184 74 75,
          reuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .dBlockMetals .thousand 104 115 75,
          reuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .dBlockMetals .tenThousand 67 46 43,
          reuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .commonElements .thousand 279 407 189,
          reuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .commonElements .tenThousand 197 117 106,
          reuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 96 59 78,
          reuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 47 31 35,
          reuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .commonElements .thousand 347 182 245,
          reuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .commonElements .tenThousand 210 76 107,
          reuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .dBlockMetals .thousand 126 129 91,
          reuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .dBlockMetals .tenThousand 87 55 58,
          reuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .commonElements .thousand 311 431 205,
          reuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .commonElements .tenThousand 222 130 124,
          reuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 108 76 87,
          reuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 56 40 42,
          reuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .commonElements .thousand 358 192 267,
          reuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .commonElements .tenThousand 226 89 125,
          reuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 85 68 68,
          reuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 48 39 38,
          reuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .commonElements .thousand 227 158 175,
          reuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .commonElements .tenThousand 142 83 88,
          reuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 136 110 116,
          reuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 81 67 67,
          reuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .commonElements .thousand 154 123 143,
          reuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .commonElements .tenThousand 109 71 79 ],
        source := "this paper, main-text table on reusing a four-dimensional element space" },
    intake := arXiv_2611_40562_intake }

/-- Reuse of a four-dimensional element space: transferred space against three published embeddings. -/
def R5a8740080a586f73 : Record ElementSpaceComparisonTable :=
  { value :=
      { description := "test errors with the transferred learned space against XenonPy, CGNF and MACE-MP-0 kept fixed at dimension four (top three principal components plus a constant column); mean over three seeds; meV/atom except magnetization in milli Bohr magnetons per atom; held-out chemical systems",
        entries := [
          publishedReuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .dBlockMetals .thousand 130 109 122 78,
          publishedReuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .dBlockMetals .tenThousand 96 81 86 50,
          publishedReuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .commonElements .thousand 281 243 287 178,
          publishedReuseEntry .formationEnergyPBE .ridgeOnPowerSpectrum .commonElements .tenThousand 185 170 197 101,
          publishedReuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 105 95 101 64,
          publishedReuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 50 47 53 32,
          publishedReuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .commonElements .thousand 276 268 288 195,
          publishedReuseEntry .formationEnergyPBE .atomNetworkOnPowerSpectrum .commonElements .tenThousand 164 166 171 75,
          publishedReuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .dBlockMetals .thousand 136 108 117 75,
          publishedReuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .dBlockMetals .tenThousand 94 76 80 43,
          publishedReuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .commonElements .thousand 277 251 294 189,
          publishedReuseEntry .formationEnergyPBEsol .ridgeOnPowerSpectrum .commonElements .tenThousand 185 178 212 106,
          publishedReuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 121 100 113 78,
          publishedReuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 50 46 50 35,
          publishedReuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .commonElements .thousand 299 319 342 245,
          publishedReuseEntry .formationEnergyPBEsol .atomNetworkOnPowerSpectrum .commonElements .tenThousand 176 186 210 107,
          publishedReuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .dBlockMetals .thousand 152 123 136 91,
          publishedReuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .dBlockMetals .tenThousand 113 90 99 58,
          publishedReuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .commonElements .thousand 304 280 322 205,
          publishedReuseEntry .formationEnergySCAN .ridgeOnPowerSpectrum .commonElements .tenThousand 209 198 237 124,
          publishedReuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 127 109 121 87,
          publishedReuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 58 53 59 42,
          publishedReuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .commonElements .thousand 322 340 360 267,
          publishedReuseEntry .formationEnergySCAN .atomNetworkOnPowerSpectrum .commonElements .tenThousand 196 205 230 125,
          publishedReuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 96 87 95 68,
          publishedReuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 54 49 55 38,
          publishedReuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .commonElements .thousand 205 212 223 175,
          publishedReuseEntry .energyAboveHull .atomNetworkOnPowerSpectrum .commonElements .tenThousand 121 131 137 88,
          publishedReuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .dBlockMetals .thousand 151 134 146 116,
          publishedReuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .dBlockMetals .tenThousand 86 82 85 67,
          publishedReuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .commonElements .thousand 151 153 148 143,
          publishedReuseEntry .magnetizationPerAtom .atomNetworkOnPowerSpectrum .commonElements .tenThousand 105 102 88 79 ],
        source := "this paper, supplementary table comparing the transferred space with published embeddings" },
    intake := arXiv_2611_40562_intake }

/-- First canonical direction of the network space and its correlation with electronegativity. -/
def Rcc34e13548171127 : Record ElementSpaceDirectionCorrelation :=
  { value :=
      { space := "four-dimensional element space learned by the network model for formation energy",
        direction := "first direction found by canonical correlation analysis against eight textbook properties, shared by all three models, canonical correlations 0.95 to 0.97",
        property := "electronegativity", elements := "84 elements with all eight textbook properties",
        r := 0.88, source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Second canonical direction and its correlation with the molar volume. -/
def R7cee41a2b34b7211 : Record ElementSpaceDirectionCorrelation :=
  { value :=
      { space := "learned four-dimensional element space; the sentence does not say which model's space the single value is for",
        direction := "second direction found by canonical correlation analysis against eight textbook properties, shared by all three models, canonical correlations 0.89 to 0.91",
        property := "molar volume", elements := "84 elements with all eight textbook properties",
        r := 0.79, source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Residual direction of the network space and its correlation with the d-electron count. -/
def R70ba2153237f67a7 : Record ElementSpaceDirectionCorrelation :=
  { value :=
      { space := "network-model element space",
        direction := "direction remaining after removing the directions that predict electronegativity, Mendeleev number and molar volume; its sign is arbitrary",
        property := "number of d electrons", elements := "the 30 d-block elements",
        r := 0.83, source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Residual direction of the linear space and its correlation with the d-electron count. -/
def R2ef0a736fdca4734 : Record ElementSpaceDirectionCorrelation :=
  { value :=
      { space := "linear-model element space",
        direction := "direction remaining after removing the directions that predict electronegativity, Mendeleev number and molar volume; its sign is arbitrary",
        property := "number of d electrons", elements := "the 30 d-block elements",
        r := 0.70, source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Residual direction of the composition space and its correlation with the d-electron count. -/
def R625514cb28477905 : Record ElementSpaceDirectionCorrelation :=
  { value :=
      { space := "composition-model element space",
        direction := "direction remaining after removing the directions that predict electronegativity, Mendeleev number and molar volume; its sign is arbitrary",
        property := "number of d electrons", elements := "the 30 d-block elements",
        r := 0.78, source := "this paper, main text" },
    intake := arXiv_2611_40562_intake }

/-- Leave-one-out recovery of Miedema's chemical potential from the learned four-dimensional spaces. -/
def R17f10abb07488267 : Record ElementPropertyRecovery :=
  { value :=
      { property := "Miedema's electronegativity-like chemical potential phi star, tabulated through matminer",
        elementCount := 73, networkR2 := 0.89, linearR2 := 0.86, compositionR2 := 0.94, randomR2 := -0.09,
        conditions := "leave-one-out R squared of a linear fit with an intercept from the learned four-dimensional spaces; formation energy for the structural models, three properties jointly for the composition model; models for 86 elements" },
    intake := arXiv_2611_40562_intake }

/-- Leave-one-out recovery of Miedema's boundary electron density from the learned four-dimensional spaces. -/
def Rebe8bb30429df78c : Record ElementPropertyRecovery :=
  { value :=
      { property := "cube root of Miedema's electron density at the boundary of the Wigner-Seitz cell, tabulated through matminer",
        elementCount := 73, networkR2 := 0.85, linearR2 := 0.77, compositionR2 := 0.86, randomR2 := -0.09,
        conditions := "leave-one-out R squared of a linear fit with an intercept from the learned four-dimensional spaces; formation energy for the structural models, three properties jointly for the composition model; models for 86 elements" },
    intake := arXiv_2611_40562_intake }

/-- Leave-one-out recovery of Miedema's molar-volume parameter from the learned four-dimensional spaces. -/
def R8aaf03e986b963c5 : Record ElementPropertyRecovery :=
  { value :=
      { property := "two-thirds power of Miedema's molar volume, tabulated through matminer",
        elementCount := 73, networkR2 := 0.72, linearR2 := 0.51, compositionR2 := 0.82, randomR2 := -0.09,
        conditions := "leave-one-out R squared of a linear fit with an intercept from the learned four-dimensional spaces; formation energy for the structural models, three properties jointly for the composition model; models for 86 elements" },
    intake := arXiv_2611_40562_intake }

/-- Claim 1: On the Alexandria database, with whole chemical systems held out, both routes agree for 86 elements.

The part proved: both routes were run for the 86 elements on Alexandria calculations with
whole chemical systems held out by the chemical-system hash. The structural route is the
network model on the contracted power spectrum; the composition route is the cubic polynomial
in the composition-weighted element vectors.
not stated: agree: the paper never states when two dimension estimates count as agreeing; its account of the agreement rests on "most" and "suffice", which also have no test. -/
theorem arXiv_2611_40562_claim_1 :
    R92655f48e0c5a39f.value.model = .atomNetworkOnPowerSpectrum ∧
    R92655f48e0c5a39f.value.elements = .commonElements ∧
    R92655f48e0c5a39f.value.conditions = "seed 0; " ++ heldOutSystems ∧
    R5cca858e7acd953e.value.model = .compositionCubicPolynomial ∧
    R5cca858e7acd953e.value.elements = .commonElements ∧
    R5cca858e7acd953e.value.conditions =
      "with three-body terms; element vectors learned jointly for formation energy, band gap and volume; each reduced composition kept once as its lowest-energy polymorph; " ++ heldOutSystems :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 2: Four learned dimensions capture most of what formation energies need and eight to twelve capture nearly all of it, an optimum that does not move when the training set grows from 105 to 106 structures.

The part proved: for the network model with a learned space on 86 elements, the lowest
held-out formation-energy error over the tested dimensions is reached at dimension 8 or 12.
This holds with ten to the fifth training structures and again with the large draw of ten to
the sixth, both in the ten-epoch sweep and in the twenty-epoch check.
not stated: most: the paper gives no threshold for the share of the error that four dimensions must capture to count as most.
not stated: nearly all: the paper gives no threshold for the share of the error that counts as nearly all. -/
theorem arXiv_2611_40562_claim_2 :
    R92655f48e0c5a39f.value.space = .learnedWithModel ∧
    R92655f48e0c5a39f.value.size = .hundredThousand ∧
    R624615bdf34aec5f.value.space = .learnedWithModel ∧
    R624615bdf34aec5f.value.sameSettingB R92655f48e0c5a39f.value = true ∧
    R5b22d462d5177f37.value.space = .learnedWithModel ∧
    R5b22d462d5177f37.value.size = .largeDraw ∧
    R5b22d462d5177f37.value.target = R92655f48e0c5a39f.value.target ∧
    R5b22d462d5177f37.value.model = R92655f48e0c5a39f.value.model ∧
    R5b22d462d5177f37.value.elements = R92655f48e0c5a39f.value.elements ∧
    Ref435c9210144d37.value.space = .learnedWithModel ∧
    Ref435c9210144d37.value.sameSettingB R5b22d462d5177f37.value = true ∧
    OptimumAmong (R92655f48e0c5a39f.value.points ++ R624615bdf34aec5f.value.points) [8, 12] ∧
    OptimumAmong R5b22d462d5177f37.value.points [8, 12] ∧
    OptimumAmong Ref435c9210144d37.value.points [8, 12] := by
  decide +kernel

/-- Claim 3: Spaces built from substitution statistics, and fifteen published element embeddings including those of universal interatomic potentials, need at least twice as many dimensions.

Read as: in each paired sweep (same property, model, elements and training-set size), at no
tested dimension below twice a tested learned dimension does the fixed space reach the error
of the learned space at that dimension.
Substitution spaces are checked in four settings: the network and linear models at ten to the
fifth structures, the network model on the large draw (ten and twenty epochs), and the
composition model.
Published embeddings are checked as the fifteen rows of the embedding table. They are all
different, and some come from universal interatomic potentials. Each row is compared with the
learned row in the linear, network and composition settings of that table. -/
theorem arXiv_2611_40562_claim_3 :
    R92655f48e0c5a39f.value.space = .learnedWithModel ∧
    R624615bdf34aec5f.value.space = .learnedWithModel ∧
    R06845bc46f29ab98.value.space = .substitutionPlusConstant ∧
    R11bfadbe696777f4.value.space = .substitutionPlusConstant ∧
    (R624615bdf34aec5f.value.sameSettingB R92655f48e0c5a39f.value &&
      R06845bc46f29ab98.value.sameSettingB R92655f48e0c5a39f.value &&
      R11bfadbe696777f4.value.sameSettingB R92655f48e0c5a39f.value) = true ∧
    NeedsAtLeastFactor (R06845bc46f29ab98.value.points ++ R11bfadbe696777f4.value.points)
      (R92655f48e0c5a39f.value.points ++ R624615bdf34aec5f.value.points) 2 ∧
    R613a0947a21015f0.value.space = .learnedWithModel ∧
    Rcf9edfb1673f53e7.value.space = .substitutionPlusConstant ∧
    Rcd2f48b3cf38c5d8.value.space = .substitutionPlusConstant ∧
    (Rcf9edfb1673f53e7.value.sameSettingB R613a0947a21015f0.value &&
      Rcd2f48b3cf38c5d8.value.sameSettingB R613a0947a21015f0.value) = true ∧
    NeedsAtLeastFactor (Rcf9edfb1673f53e7.value.points ++ Rcd2f48b3cf38c5d8.value.points)
      R613a0947a21015f0.value.points 2 ∧
    R5b22d462d5177f37.value.space = .learnedWithModel ∧
    Rcd96247f589c15ed.value.space = .substitutionPlusConstant ∧
    Rcd96247f589c15ed.value.sameSettingB R5b22d462d5177f37.value = true ∧
    NeedsAtLeastFactor Rcd96247f589c15ed.value.points R5b22d462d5177f37.value.points 2 ∧
    Ref435c9210144d37.value.space = .learnedWithModel ∧
    R997f5dc92719f1ea.value.space = .substitutionPlusConstant ∧
    R997f5dc92719f1ea.value.sameSettingB Ref435c9210144d37.value = true ∧
    NeedsAtLeastFactor R997f5dc92719f1ea.value.points Ref435c9210144d37.value.points 2 ∧
    R5cca858e7acd953e.value.space = .learnedWithModel ∧
    R39552cc713c433ae.value.space = .substitution ∧
    Rfd022fde5bf576ac.value.space = .substitution ∧
    (R39552cc713c433ae.value.sameSettingB R5cca858e7acd953e.value &&
      Rfd022fde5bf576ac.value.sameSettingB R5cca858e7acd953e.value) = true ∧
    NeedsAtLeastFactor (Rfd022fde5bf576ac.value.points ++ R39552cc713c433ae.value.points)
      R5cca858e7acd953e.value.points 2 ∧
    R4ab926bfdab78ff6.value.rows.length = 15 ∧
    allDistinctB (R4ab926bfdab78ff6.value.rows.map (fun r => r.space)) = true ∧
    (R4ab926bfdab78ff6.value.rows.all (fun r => r.space.publishedOrigin.isSome)) = true ∧
    (R4ab926bfdab78ff6.value.rows.any (fun r =>
      r.space.publishedOrigin == some EmbeddingOrigin.universalInteratomicPotential)) = true ∧
    Rf9a6b787d224b395.value.space = .learnedWithModel ∧
    (R4ab926bfdab78ff6.value.rows.all (fun r =>
      sweepNeedsFactorB r.linearSweep Rf9a6b787d224b395.value.linearSweep 2 &&
      sweepNeedsFactorB r.networkSweep Rf9a6b787d224b395.value.networkSweep 2 &&
      sweepNeedsFactorB r.compositionSweep Rf9a6b787d224b395.value.compositionSweep 2)) = true := by
  decide +kernel

/-- Claim 4: A four-dimensional space learned once can be reused: kept fixed, it outperforms the substitution-based space and the best published embeddings on small training sets, for other properties (energy above the hull, magnetization), and for other functionals (PBEsol, SCAN).

"Outperforms" is read as a strictly lower mean test error. The reuse table covers ten to the
third and ten to the fourth training structures, with PBE, PBEsol and SCAN formation
energies, energy above the hull and magnetization. In every entry of that table the
transferred space beats the substitution space with constant column. In every entry of the
supplementary table it beats XenonPy and CGNF. Among the fifteen published embeddings at
dimension four, CGNF has the lowest linear and composition errors and XenonPy the lowest
network error. -/
theorem arXiv_2611_40562_claim_4 :
    (R2c7eeb95257277f0.value.entries.all (fun e =>
      e.lowerB .transferredLearned .substitutionPlusConstant)) = true ∧
    (R5a8740080a586f73.value.entries.all (fun e =>
      e.lowerB .transferredLearned (.published .xenonPy) &&
      e.lowerB .transferredLearned (.published .cgnf))) = true ∧
    R4ab926bfdab78ff6.value.lowestB (.published .cgnf) (fun r => r.linearAtFour) = true ∧
    R4ab926bfdab78ff6.value.lowestB (.published .xenonPy) (fun r => r.networkAtFour) = true ∧
    R4ab926bfdab78ff6.value.lowestB (.published .cgnf) (fun r => r.compositionAtFour) = true ∧
    ([ElementSpaceTarget.formationEnergyPBE, ElementSpaceTarget.energyAboveHull,
      ElementSpaceTarget.magnetizationPerAtom, ElementSpaceTarget.formationEnergyPBEsol,
      ElementSpaceTarget.formationEnergySCAN].all (fun t =>
        R2c7eeb95257277f0.value.entries.any (fun e => e.target == t) &&
        R5a8740080a586f73.value.entries.any (fun e => e.target == t))) = true ∧
    (R2c7eeb95257277f0.value.entries.all (fun e =>
      e.size == TrainingSetScale.thousand || e.size == TrainingSetScale.tenThousand)) = true ∧
    (R5a8740080a586f73.value.entries.all (fun e =>
      e.size == TrainingSetScale.thousand || e.size == TrainingSetScale.tenThousand)) = true := by
  decide +kernel

/-- Claim 5: Its directions are an electronegativity scale, an atomic size, and the filling of the d shell, and it reproduces the element parameters of Miedema's model of alloy formation enthalpies.

The part proved: the first canonical direction correlates with electronegativity (r = 0.88 in
the network space) and the second with the molar volume (r = 0.79). The residual direction
correlates with the number of d electrons of the d-block elements: 0.83, 0.70 and 0.78 in the
network, linear and composition spaces.
Miedema's phi star is recovered with leave-one-out R squared within 0.86 to 0.94 in all three
spaces, and his cube-root boundary density within 0.77 to 0.86, as the text states. His volume
parameter is recorded (0.72, 0.51, 0.82), but the text states no range for it.
not stated: are: the paper identifies directions with properties through correlation coefficients but gives no threshold above which a direction counts as that property.
not stated: reproduces: the paper reports leave-one-out R squared values but gives no threshold above which a parameter counts as reproduced. -/
theorem arXiv_2611_40562_claim_5 :
    Rcc34e13548171127.value.r = (0.88 : Rat) ∧
    R7cee41a2b34b7211.value.r = (0.79 : Rat) ∧
    R70ba2153237f67a7.value.r = (0.83 : Rat) ∧
    R2ef0a736fdca4734.value.r = (0.70 : Rat) ∧
    R625514cb28477905.value.r = (0.78 : Rat) ∧
    WithinStatedRange R17f10abb07488267.value.networkR2 0.86 0.94 ∧
    WithinStatedRange R17f10abb07488267.value.linearR2 0.86 0.94 ∧
    WithinStatedRange R17f10abb07488267.value.compositionR2 0.86 0.94 ∧
    WithinStatedRange Rebe8bb30429df78c.value.networkR2 0.77 0.86 ∧
    WithinStatedRange Rebe8bb30429df78c.value.linearR2 0.77 0.86 ∧
    WithinStatedRange Rebe8bb30429df78c.value.compositionR2 0.77 0.86 := by
  decide +kernel

end Organum

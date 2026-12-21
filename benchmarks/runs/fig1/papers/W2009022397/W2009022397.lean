import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2009022397_intake : Intake :=
  { source := "sha256:a034a78b68a8b4b74bb1723617849b9996f5ab370e2e039cf30b57e716563b9b", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+39cbffa9fbca", submitter := "organum-reader" }

/-!
Claim of this paper with no theorem (claim 5):

Claim 5: These data suggest that exaptation of the AS021 SINE locus might be involved in enhancement of Satb2 expression, leading to the establishment of interhemispheric communication via the corpus callosum, a eutherian-specific brain structure.
No theorem. This is an evolutionary suggestion. The paper does not manipulate the AS021 locus,
does not measure Satb2 expression with and without it, and does not measure interhemispheric
communication or corpus callosum formation. No record can carry the causal chain the sentence
proposes.
-/

/-- A mouse developmental stage at which tissue is examined: embryonic day (E) or
    postnatal day (P). Only the stages the records of this file use are listed. -/
inductive MouseDevelopmentalStage where
  /-- embryonic day 12.5. -/
  | E12_5
  /-- embryonic day 13.5. -/
  | E13_5
  /-- embryonic day 16.5. -/
  | E16_5
  /-- postnatal day 0, the day of birth. -/
  | P0
  /-- postnatal day 2. -/
  | P2
  deriving DecidableEq, Repr

/-- A marker detected by staining in mouse forebrain sections. -/
inductive ForebrainMarker where
  /-- β-galactosidase, the product of a lacZ reporter transgene (the source text prints it "bgal"). -/
  | betaGal
  /-- the transcription factor Satb2. -/
  | satb2
  /-- the protein Tbr1. -/
  | tbr1
  /-- the protein TAG1. -/
  | tag1
  /-- the neuropeptide NPY. -/
  | npy
  deriving DecidableEq, Repr

/-- A laminar part of the developing or postnatal mouse neocortex, as a paper groups layers. -/
inductive CorticalLaminarGroup where
  /-- the deep layers, with no layer numbers given. -/
  | deepLayers
  /-- layers 5 and 6. -/
  | layers5to6
  /-- layers 2 to 4 together with the marginal zone (MZ). -/
  | layers2to4AndMarginalZone
  /-- layers 2 and 3. -/
  | layers2to3
  deriving DecidableEq, Repr

/-- The birth-order group of cortical neurons: generated early or late in corticogenesis. -/
inductive NeuronBirthCohort where
  /-- neurons generated early in corticogenesis. -/
  | earlyBorn
  /-- neurons generated late in corticogenesis. -/
  | lateBorn
  deriving DecidableEq, Repr

/-- The direction of a change in a staining or reporter signal that is described in words. -/
inductive SignalChange where
  /-- the signal went down. -/
  | decreased
  /-- the signal went up. -/
  | increased
  deriving DecidableEq, Repr

/-- A forebrain axonal tract. -/
inductive ForebrainAxonTract where
  /-- the corpus callosum (CC). -/
  | corpusCallosum
  /-- the anterior commissure (ACo). -/
  | anteriorCommissure
  /-- the internal capsule (IC). -/
  | internalCapsule
  deriving DecidableEq, Repr

/-- The dorsal or ventral domain of the corpus callosum. -/
inductive CallosalDomain where
  /-- the dorsal (upper) domain. -/
  | dorsal
  /-- the ventral (lower) domain. -/
  | ventral
  deriving DecidableEq, Repr

/-- The share of a counted cell population, defined by one marker, that also carries a
    second marker. It is stated as an approximate percentage range for one region and stage.
    It differs from the library's `GroupMeanWithSpread`, which is a mean of a measured
    indicator over a group of people. This is a co-expression share of stained cells,
    given as a range and not as a mean. -/
structure CellCoexpressionRange where
  /-- the marker that defines the counted cells. -/
  countedCells : ForebrainMarker
  /-- the marker whose co-expression is scored. -/
  coexpressedMarker : ForebrainMarker
  /-- the tissue region, as the paper names it. -/
  region : String
  /-- the developmental stage. -/
  stage : MouseDevelopmentalStage
  /-- the lower end of the range, in percent. -/
  lowPercent : Rat
  /-- the upper end of the range, in percent. -/
  highPercent : Rat
  /-- whether the source marks the range as approximate. -/
  approximate : Bool
  /-- how the range is printed. -/
  printedNote : String
  /-- the animals examined. -/
  animals : String
  /-- how the cells were labelled. -/
  method : String
  /-- where the figure comes from. -/
  source : String

/-- The share of a counted cell population, defined by one marker, that also carries a
    second marker within a laminar group of the cortex. It is printed as a mean followed by a
    spread whose kind the passage does not name. It differs from `CellCoexpressionRange`
    because it is a mean with a spread, not a range. It differs from `GroupMeanWithSpread`
    because the subject is stained cells sorted by cortical layer, not people. -/
structure LaminarCoexpressionPercent where
  /-- the marker that defines the counted cells. -/
  countedCells : ForebrainMarker
  /-- the marker whose co-expression is scored. -/
  coexpressedMarker : ForebrainMarker
  /-- the laminar group. -/
  layers : CorticalLaminarGroup
  /-- the counting bins of the cortical plate the group covers, as printed. -/
  bins : String
  /-- the developmental stage. -/
  stage : MouseDevelopmentalStage
  /-- the mean percentage, as printed. -/
  meanPercent : Rat
  /-- the figure printed after the separator. -/
  spread : Option Rat
  /-- what the spread is; `none` when the passage does not say. -/
  spreadKind : Option String
  /-- how the figure is printed in the source text. -/
  printedNote : String
  /-- the animals examined. -/
  animals : String
  /-- how the cells were labelled. -/
  method : String
  /-- where the figure comes from. -/
  source : String

/-- The finding that every reporter-positive cell in a region also carries a marker that
    the paper describes as identifying a birth-order cohort of neurons. No library word
    covers a marker-defined neuron cohort. -/
structure CohortMarkerCoexpression where
  /-- the marker that defines the reporter-positive cells. -/
  reporterCells : ForebrainMarker
  /-- the region examined. -/
  region : String
  /-- the developmental stage. -/
  stage : MouseDevelopmentalStage
  /-- the cohort marker. -/
  marker : ForebrainMarker
  /-- the birth-order cohort the paper says the marker identifies. -/
  markedCohort : Option NeuronBirthCohort
  /-- the cell type the paper says the marker identifies. -/
  markedCellType : String
  /-- whether the paper states that all reporter-positive cells co-express the marker. -/
  allReporterCellsCoexpress : Bool
  /-- the animals examined. -/
  animals : String
  /-- how the cells were labelled. -/
  method : String
  /-- where the observation comes from. -/
  source : String

/-- A change in a signal that is described in words, with no value given, in a region
    between two stages or by a given stage. No library word covers a qualitative change
    in staining. -/
structure SignalChangeObservation where
  /-- the signal, as the paper names it. -/
  signal : String
  /-- the region, as the paper names it. -/
  region : String
  /-- the laminar group, when the paper gives one. -/
  layers : Option CorticalLaminarGroup
  /-- the earlier stage of the comparison, when the paper gives one. -/
  fromStage : Option MouseDevelopmentalStage
  /-- the stage at which the change is reported. -/
  atStage : MouseDevelopmentalStage
  /-- the direction of the change. -/
  change : SignalChange
  /-- the animals examined. -/
  animals : String
  /-- where the observation comes from. -/
  source : String

/-- Whether strong expression of a marker was observed in a laminar group at a stage, as
    the paper states it in words. -/
structure StrongSignalObservation where
  /-- the marker. -/
  marker : ForebrainMarker
  /-- the laminar group. -/
  layers : CorticalLaminarGroup
  /-- the stage. -/
  stage : MouseDevelopmentalStage
  /-- whether the paper states that strong expression of this marker was observed. -/
  strongExpressionObserved : Bool
  /-- the animals examined. -/
  animals : String
  /-- where the observation comes from. -/
  source : String

/-- Whether a reporter labels an axonal tract. -/
structure ReporterTractLabel where
  /-- the reporter. -/
  reporter : ForebrainMarker
  /-- the animals examined. -/
  animals : String
  /-- the tract. -/
  tract : ForebrainAxonTract
  /-- the stages the passage names; empty when it names none. -/
  stages : List MouseDevelopmentalStage
  /-- whether the tract is reported as labelled. -/
  labelled : Bool
  /-- whether the paper hedges the finding ("appeared to"). -/
  hedged : Bool
  /-- how the label was detected, when the passage says. -/
  method : Option String
  /-- where the observation comes from. -/
  source : String

/-- A statement that neurons expressing a marker project axons through a tract. -/
structure MarkerNeuronTractProjection where
  /-- the marker. -/
  marker : ForebrainMarker
  /-- the tract. -/
  tract : ForebrainAxonTract
  /-- whether the neurons project through the tract. -/
  projectsThrough : Bool
  /-- where the statement comes from. -/
  source : String

/-- A statement that a marker stains one domain of the corpus callosum. -/
structure CallosalDomainStain where
  /-- the marker. -/
  marker : ForebrainMarker
  /-- the domain it stains. -/
  domain : CallosalDomain
  /-- where the statement comes from. -/
  source : String

/-- Whether a reporter's signal co-localizes with a domain marker in a domain of the
    corpus callosum. -/
structure CallosalDomainColocalization where
  /-- the reporter. -/
  reporter : ForebrainMarker
  /-- the domain marker. -/
  domainMarker : ForebrainMarker
  /-- the domain. -/
  domain : CallosalDomain
  /-- the stage, when the passage ties one to this finding. -/
  stage : Option MouseDevelopmentalStage
  /-- whether the signals co-localize. -/
  colocalized : Bool
  /-- the animals examined. -/
  animals : String
  /-- how the signals were labelled. -/
  method : String
  /-- where the observation comes from. -/
  source : String

/-- E12.5: share of βgal+ cells in the CP that express Satb2. -/
def R55afcdd54e3cfde7 : Record CellCoexpressionRange :=
  { value :=
      { countedCells := .betaGal, coexpressedMarker := .satb2,
        region := "CP (cortical plate)", stage := .E12_5,
        lowPercent := 90, highPercent := 97, approximate := true,
        printedNote := "called the vast majority; the sign printed before the range is read as an approximation sign",
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        method := "co-immunostaining for bgal and Satb2",
        source := "this paper, measured by the authors" },
    intake := W2009022397_intake }

/-- E13.5: all βgal+ cells in the MZ and CP co-express Tbr1. -/
def R6bf4abdb895177fb : Record CohortMarkerCoexpression :=
  { value :=
      { reporterCells := .betaGal,
        region := "MZ and CP of the prospective neocortex", stage := .E13_5,
        marker := .tbr1, markedCohort := some .earlyBorn,
        markedCellType := "glutamatergic neurons",
        allReporterCellsCoexpress := true,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        method := "immunostaining with an antibody for Tbr1",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- P0: share of Satb2+ neurons in layers 5–6 that are βgal+. -/
def R09a68e56061d6d16 : Record LaminarCoexpressionPercent :=
  { value :=
      { countedCells := .satb2, coexpressedMarker := .betaGal,
        layers := .layers5to6, bins := "bins 1–6", stage := .P0,
        meanPercent := 81.15, spread := some 3.61, spreadKind := none,
        printedNote := "printed 81.1563.61, the separator rendered as 6; read as mean 81.15 and spread 3.61",
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        method := "co-immunostaining for bgal and Satb2",
        source := "this paper, measured by the authors" },
    intake := W2009022397_intake }

/-- P0: share of Satb2+ neurons in layers 2–4 and the MZ that are βgal+. -/
def Refa2856d4161be9f : Record LaminarCoexpressionPercent :=
  { value :=
      { countedCells := .satb2, coexpressedMarker := .betaGal,
        layers := .layers2to4AndMarginalZone, bins := "bins 7–10", stage := .P0,
        meanPercent := 15.30, spread := some 4.67, spreadKind := none,
        printedNote := "printed 15.30 64.67, the separator rendered as 6; read as mean 15.30 and spread 4.67",
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        method := "co-immunostaining for bgal and Satb2",
        source := "this paper, measured by the authors" },
    intake := W2009022397_intake }

/-- Deep layers: Satb2 staining decreased between P0 and P2. -/
def R1831e34fac341291 : Record SignalChangeObservation :=
  { value :=
      { signal := "Satb2 staining", region := "deep layers",
        layers := some .deepLayers, fromStage := some .P0, atStage := .P2,
        change := .decreased,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- Deep layers: AS021-lacZ activity was reduced between P0 and P2. -/
def R71588bb274d693a3 : Record SignalChangeObservation :=
  { value :=
      { signal := "AS021-lacZ activity", region := "deep layers",
        layers := some .deepLayers, fromStage := some .P0, atStage := .P2,
        change := .decreased,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- P2, layers 2–3: strong expression of Satb2 was observed. -/
def R980df864fa3f0efd : Record StrongSignalObservation :=
  { value :=
      { marker := .satb2, layers := .layers2to3, stage := .P2,
        strongExpressionObserved := true,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- P2, layers 2–3: strong expression of βgal was not observed. -/
def Rf7dd6c67e451860a : Record StrongSignalObservation :=
  { value :=
      { marker := .betaGal, layers := .layers2to3, stage := .P2,
        strongExpressionObserved := false,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- E16.5: the number of Satb2+ neurons not expressing βgal increased. -/
def R19e6558826649ac2 : Record SignalChangeObservation :=
  { value :=
      { signal := "number of Satb2+ neurons not expressing bgal",
        region := "neocortex, when later-born neurons destined for superficial layers start to populate the CP",
        layers := none, fromStage := none, atStage := .E16_5,
        change := .increased,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- X-Gal staining: βgal expression is observed in the corpus callosum. -/
def Ra89945cc5a950384 : Record ReporterTractLabel :=
  { value :=
      { reporter := .betaGal,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        tract := .corpusCallosum, stages := [], labelled := true, hedged := false,
        method := some "X-Gal staining",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- P0 and P2: AS021-lacZ appeared to label axons in the corpus callosum. -/
def Rdf2ca59681256c5b : Record ReporterTractLabel :=
  { value :=
      { reporter := .betaGal,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        tract := .corpusCallosum, stages := [.P0, .P2], labelled := true, hedged := true,
        method := none,
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- Cited: Satb2 is expressed in neurons projecting through the corpus callosum. -/
def Rd109279a4a9689b2 : Record MarkerNeuronTractProjection :=
  { value :=
      { marker := .satb2, tract := .corpusCallosum, projectsThrough := true,
        source := "cited work, references [42,45]" },
    intake := W2009022397_intake }

/-- P0: βgal co-localizes with NPY in the ventral domain of the corpus callosum. -/
def Rdcf2d873a567871d : Record CallosalDomainColocalization :=
  { value :=
      { reporter := .betaGal, domainMarker := .npy, domain := .ventral,
        stage := some .P0, colocalized := true,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        method := "co-immunostaining for bgal along with TAG1 and NPY",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- βgal does not co-localize with TAG1 in the dorsal domain of the corpus callosum. -/
def R719efe407469b0f4 : Record CallosalDomainColocalization :=
  { value :=
      { reporter := .betaGal, domainMarker := .tag1, domain := .dorsal,
        stage := none, colocalized := false,
        animals := "stable transgenic mouse line carrying the AS021-HSF51 construct (AS021-lacZ)",
        method := "co-immunostaining for bgal along with TAG1 and NPY",
        source := "this paper, observed by the authors" },
    intake := W2009022397_intake }

/-- Cited: NPY stains the ventral domain of the corpus callosum. -/
def R0945758f3c9ff348 : Record CallosalDomainStain :=
  { value := { marker := .npy, domain := .ventral, source := "cited work, reference [53]" },
    intake := W2009022397_intake }

/-- Cited: TAG1 stains the dorsal domain of the corpus callosum. -/
def Ra4e0d86f5b7622fd : Record CallosalDomainStain :=
  { value := { marker := .tag1, domain := .dorsal, source := "cited work, reference [53]" },
    intake := W2009022397_intake }

/-- Claim 1: First, we showed that the AS021 enhancer is specifically activated in early-born Satb2(+) neurons.

    The paper's criterion for specificity is that a majority of βgal+ neurons express Satb2,
    as stated in the legend of its Figure 4E. At E12.5 the share of βgal+ cells in the CP
    that express Satb2 is at least 90%, more than half. For "early-born" the paper uses
    Tbr1, which it describes as a marker of early-born glutamatergic neurons at E13.5. All
    βgal+ cells in the MZ and CP co-express it. -/
theorem W2009022397_claim_1 :
    R55afcdd54e3cfde7.value.countedCells = .betaGal ∧
    R55afcdd54e3cfde7.value.coexpressedMarker = .satb2 ∧
    R55afcdd54e3cfde7.value.stage = .E12_5 ∧
    (50 : Rat) < R55afcdd54e3cfde7.value.lowPercent ∧
    R6bf4abdb895177fb.value.reporterCells = .betaGal ∧
    R6bf4abdb895177fb.value.marker = .tbr1 ∧
    R6bf4abdb895177fb.value.markedCohort = some .earlyBorn ∧
    R6bf4abdb895177fb.value.allReporterCellsCoexpress = true := by
  decide +kernel

/-- Claim 2: Second, we demonstrated that the activity of the AS021 enhancer recapitulates the expression of Satb2 at later embryonic and postnatal stages in deep-layer but not superficial-layer neurons, suggesting the possibility that the expression of Satb2 in these two subpopulations of cortical neurons is under genetically distinct transcriptional control.

    Proved part:
    - At P0 the share of Satb2+ neurons that are βgal+ is higher in layers 5–6 than in
      layers 2–4 and the MZ.
    - In the deep layers, Satb2 staining and AS021-lacZ activity both decreased between P0
      and P2.
    - At P2 in layers 2–3, strong expression was observed for Satb2 but not for βgal.
    - At E16.5 the number of Satb2+ neurons not expressing βgal increased.

    not stated: recapitulates: the paper gives no test for when the reporter pattern counts as recapitulating Satb2 expression.
    not stated: but not superficial-layer: the paper gives no threshold for absence of reporter expression; at P0 a nonzero share of Satb2+ neurons in layers 2–4 and the MZ are βgal+.
    not stated: genetically distinct transcriptional control: a suggested possibility that the paper does not test. -/
theorem W2009022397_claim_2 :
    R09a68e56061d6d16.value.layers = .layers5to6 ∧
    Refa2856d4161be9f.value.layers = .layers2to4AndMarginalZone ∧
    R09a68e56061d6d16.value.stage = .P0 ∧
    Refa2856d4161be9f.value.stage = .P0 ∧
    Refa2856d4161be9f.value.meanPercent < R09a68e56061d6d16.value.meanPercent ∧
    R1831e34fac341291.value.layers = some .deepLayers ∧
    R1831e34fac341291.value.fromStage = some .P0 ∧
    R1831e34fac341291.value.atStage = .P2 ∧
    R1831e34fac341291.value.change = .decreased ∧
    R71588bb274d693a3.value.layers = some .deepLayers ∧
    R71588bb274d693a3.value.fromStage = some .P0 ∧
    R71588bb274d693a3.value.atStage = .P2 ∧
    R71588bb274d693a3.value.change = .decreased ∧
    R980df864fa3f0efd.value.marker = .satb2 ∧
    R980df864fa3f0efd.value.layers = .layers2to3 ∧
    R980df864fa3f0efd.value.strongExpressionObserved = true ∧
    Rf7dd6c67e451860a.value.marker = .betaGal ∧
    Rf7dd6c67e451860a.value.layers = .layers2to3 ∧
    Rf7dd6c67e451860a.value.strongExpressionObserved = false ∧
    R19e6558826649ac2.value.atStage = .E16_5 ∧
    R19e6558826649ac2.value.change = .increased := by
  decide +kernel

/-- Claim 3: Third, we showed that the AS021 enhancer is activated in neurons projecting through the corpus callosum, as described for Satb2(+) neurons.

    The βgal reporter labels the corpus callosum. This is reported once by X-Gal staining
    and, hedged, again at P0 and P2. Cited work describes Satb2-expressing neurons as
    projecting through the corpus callosum. -/
theorem W2009022397_claim_3 :
    Ra89945cc5a950384.value.reporter = .betaGal ∧
    Ra89945cc5a950384.value.tract = .corpusCallosum ∧
    Ra89945cc5a950384.value.labelled = true ∧
    Rdf2ca59681256c5b.value.tract = .corpusCallosum ∧
    Rdf2ca59681256c5b.value.labelled = true ∧
    Rd109279a4a9689b2.value.marker = .satb2 ∧
    Rd109279a4a9689b2.value.tract = .corpusCallosum ∧
    Rd109279a4a9689b2.value.projectsThrough = true := by
  decide +kernel

/-- Claim 4: Notably, AS021 drives specific expression in axons crossing through the ventral (TAG1(-)/NPY(+)) portion of the corpus callosum, confirming that it is active in a subpopulation of callosal neurons.

    In the corpus callosum, βgal co-localizes with NPY in the ventral domain and does not
    co-localize with TAG1 in the dorsal domain. Cited work identifies NPY with the ventral
    domain and TAG1 with the dorsal domain. The labelled axons are therefore confined to one
    of the two domains. -/
theorem W2009022397_claim_4 :
    Rdcf2d873a567871d.value.reporter = .betaGal ∧
    Rdcf2d873a567871d.value.domainMarker = .npy ∧
    Rdcf2d873a567871d.value.domain = .ventral ∧
    Rdcf2d873a567871d.value.colocalized = true ∧
    R719efe407469b0f4.value.reporter = .betaGal ∧
    R719efe407469b0f4.value.domainMarker = .tag1 ∧
    R719efe407469b0f4.value.domain = .dorsal ∧
    R719efe407469b0f4.value.colocalized = false ∧
    R0945758f3c9ff348.value.marker = .npy ∧
    R0945758f3c9ff348.value.domain = .ventral ∧
    Ra4e0d86f5b7622fd.value.marker = .tag1 ∧
    Ra4e0d86f5b7622fd.value.domain = .dorsal ∧
    Rdcf2d873a567871d.value.domain ≠ R719efe407469b0f4.value.domain := by
  decide +kernel

end Organum

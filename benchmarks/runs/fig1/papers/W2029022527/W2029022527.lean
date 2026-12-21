import Organum.Core
import Organum.W2025910005

namespace Organum

/-- how this file came in. -/
def W2029022527_intake : Intake :=
  { source := "sha256:68caf06c159fb0d21847ae870e34022165d6df67cb5cec4f15b526f3bb1dbc89", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claim 4):

Claim 4: These cell groups proved to be useful for the study of growth in the shoot apex
No theorem. The claim's content is the judgement "useful". The paper uses the numbers of
constituent cells of the cell groups to compare surface growth between the summit area and
the flank. It gives no test by which a kind of structure counts as useful for that study,
so the claim cannot be stated over the records without changing its meaning.
not stated: useful: the paper gives no test by which a structure counts as useful for the study of growth in the shoot apex.
-/

/-- A part of the surface of a vegetative shoot apex, as named in a surface-view or
    histological study of the apex. No library word names parts of a shoot apex. -/
inductive ShootApexSurfaceRegion where
  /-- the distal part of the apical dome above a stated latitude, taken as a circle around
      the apical summit. -/
  | summitArea
  /-- an area around the apical summit whose extent the paper does not tie to the
      summit-area boundary. -/
  | aroundApicalSummit
  /-- the apical dome below the summit area, down to the axils of the youngest foliar
      primordia. -/
  | flank
  /-- the upper third of the flank along a meridian. -/
  | upperFlank
  /-- the middle third of the flank along a meridian. -/
  | middleFlank
  /-- the lower third of the flank along a meridian. -/
  | lowerFlank
  deriving DecidableEq, Repr

/-- How the surface layer of a shoot apex is viewed. -/
inductive ShootApexViewMethod where
  /-- a photomicrograph of the intact, fresh apical surface taken by reflected light,
      single or as a montage. -/
  | surfacePhotomicrograph
  /-- a section cut parallel to the surface of fixed, embedded, stained material. -/
  | paradermalSection
  deriving DecidableEq, Repr

/-- A qualitative finding about the cells of the surface layer of a shoot apex and about
    the groups (packets) of cells derived from them, as a paper states it from its views.
    No library word covers cell lineages in a meristem surface. -/
inductive ShootApexCellGroupFinding where
  /-- none of the superficial cells viewed had yet divided: no mitotic figure and no
      partition wall was found in them. -/
  | noSuperficialCellDivided
  /-- most superficial cells viewed were undivided, while a few showed a partition wall
      from a recent division. -/
  | fewSuperficialCellsRecentlyDivided
  /-- superficial cells had divided, and the original wall surrounding each pair of
      daughter cells was thickened and more darkly stained than the new partition wall
      between them. -/
  | daughterCellsWithinThickenedOriginalWall
  /-- a cell that looked single in surface view proved, in section, to be a group of
      cells. -/
  | seeminglySingleCellIsCellGroup
  /-- the region consisted of many groups of cells. -/
  | manyCellGroups
  /-- packets of cells bounded by an encompassing wall were obvious. -/
  | cellPacketsObvious
  /-- packets were hardly discernible, and portions of the thickened wall surrounding a
      packet of cells had faded out in several places. -/
  | encompassingWallsFadingOut
  /-- no group of cells surrounded by a thickened wall was seen: the surface consisted of
      individual cells with walls of equal thickness. -/
  | noThickenedWallCellGroups
  deriving DecidableEq, Repr

/-- One observation of the surface layer of one shoot apex at one plastochron stage, with
    the finding the paper states for it. -/
structure ShootApexSurfaceObservation where
  /-- the plant species. -/
  species : String
  /-- the plastochron stage: n when the youngest foliar primordium is the n-th leaf
      after the cotyledons. -/
  plastochronStage : Nat
  /-- the time from soaking of the seed to harvest, as the paper words it. -/
  daysAfterSoaking : String
  /-- the part of the apical surface the finding is about. -/
  region : ShootApexSurfaceRegion
  /-- the views on which the finding rests. -/
  methods : List ShootApexViewMethod
  /-- the finding. -/
  finding : ShootApexCellGroupFinding
  /-- which cells or groups the finding is about, with the paper's labels. -/
  cells : String
  /-- the figure showing it. -/
  figure : String
  /-- growth and preparation conditions. -/
  conditions : String
  /-- where the observation comes from. -/
  source : String

/-- A measure of a group of cells derived from one surface cell of a shoot apex. -/
inductive ShootApexCellGroupMeasure where
  /-- the number of cells the group contains. -/
  | constituentCellNumber
  /-- the area the group covers on the apical surface. -/
  | surfaceArea
  deriving DecidableEq, Repr

/-- The direction of the trend of one cell-group measure against another across the cell
    groups of one shoot apex, as the paper states it in words. It differs from the
    library's `ReportedTrendOfBlinkMeasure`, which is fixed to blink measures and species
    factors; the direction word `ReportedTrendDirection` is reused. -/
structure ShootApexCellGroupTrend where
  /-- the plant species. -/
  species : String
  /-- the plastochron stage of the apex. -/
  plastochronStage : Nat
  /-- the time from soaking to harvest, as the paper words it. -/
  daysAfterSoaking : String
  /-- the cell groups compared. -/
  groups : String
  /-- the measure whose trend is stated. -/
  response : ShootApexCellGroupMeasure
  /-- the measure it is stated against. -/
  predictor : ShootApexCellGroupMeasure
  /-- the stated direction. -/
  direction : ReportedTrendDirection
  /-- how the values were obtained. -/
  howObtained : String
  /-- limits the paper states on the values. -/
  caveats : String
  /-- growth and preparation conditions. -/
  conditions : String
  /-- where the data come from. -/
  source : String

/-- A statement that a cell-group measure is greater, in at least the stated share of the
    groups, in a shoot apex at one plastochron stage than in one at another stage. The
    paper states it in words; no counts are printed. `none` for a region: not stated. -/
structure ShootApexCellGroupStageComparison where
  /-- the plant species. -/
  species : String
  /-- the measure compared. -/
  measure : ShootApexCellGroupMeasure
  /-- the stage at which the measure is greater. -/
  greaterStage : Nat
  /-- time from soaking to harvest of that apex, as worded. -/
  greaterDaysAfterSoaking : String
  /-- the region of the groups at that stage. -/
  greaterRegion : Option ShootApexSurfaceRegion
  /-- the stage it is compared to. -/
  lesserStage : Nat
  /-- time from soaking to harvest of that apex, as worded. -/
  lesserDaysAfterSoaking : String
  /-- the region of the groups at that stage. -/
  lesserRegion : Option ShootApexSurfaceRegion
  /-- which of the groups the statement covers. -/
  scope : String
  /-- the views on which the comparison rests. -/
  methods : List ShootApexViewMethod
  /-- the figures compared. -/
  figure : String
  /-- growth and preparation conditions. -/
  conditions : String
  /-- where the comparison comes from. -/
  source : String

/-- the species studied. -/
private def lupinusSpecies : String := "Lupinus albus"

/-- growth and preparation conditions of the study. -/
private def lupinusConditions : String :=
  "seeds imbibed with water and sown in wet sand and peat moss in a growth chamber at constant temperature with a daily light period and a weekly balanced mineral solution; shoot apices in the vegetative phase; shoot tips excised with all but the youngest three foliar primordia removed"

/-- the source of the observations. -/
private def lupinusSource : String :=
  "this paper: observed by the author; each shoot apex was photographed by reflected light and then fixed and sectioned, so apices at different stages are different plants"

/-- Shoot apex at the 6th plastochron stage: no superficial cell had divided. -/
def R1e9600459d3f375f : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 6,
        daysAfterSoaking := "two days after soaking",
        region := .aroundApicalSummit, methods := [.paradermalSection],
        finding := .noSuperficialCellDivided,
        cells := "the superficial cells around the summit; in surface view each was turgid, convex and surrounded by a thin anticlinal wall",
        figure := "Fig. 3", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 8th plastochron stage, earlier plant: a few recent divisions. -/
def R7c48efa54887e1c9 : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 8,
        daysAfterSoaking := "3 days after soaking",
        region := .aroundApicalSummit, methods := [.surfacePhotomicrograph, .paradermalSection],
        finding := .fewSuperficialCellsRecentlyDivided,
        cells := "cells #1 to #6 undivided in surface and sectional views; cells #7 and #8 with a shallow furrow and a partition wall beneath it",
        figure := "Fig. 4", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 8th plastochron stage, later plant: daughter pairs within a thickened original wall. -/
def Rf014941394153e53 : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 8,
        daysAfterSoaking := "four days after soaking",
        region := .summitArea, methods := [.paradermalSection],
        finding := .daughterCellsWithinThickenedOriginalWall,
        cells := "cells #1 to #11 divided and cell #12 in metaphase in paradermal sections; the walls are shown for cells #4, #9, #10 and #11; in surface view most cells seemed single",
        figure := "Fig. 5", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 10th plastochron stage: many cell groups on the flank. -/
def R482c390662a2d1cb : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 10,
        daysAfterSoaking := "7 days after soaking",
        region := .flank, methods := [.surfacePhotomicrograph],
        finding := .manyCellGroups,
        cells := "the superficial cells of the flank; those within the summit area seemed single in the montage",
        figure := "Fig. 6A", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 10th plastochron stage: a seemingly single cell at the summit-area margin is a group. -/
def R0d332bca4568cc4a : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 10,
        daysAfterSoaking := "7 days after soaking",
        region := .summitArea, methods := [.paradermalSection],
        finding := .seeminglySingleCellIsCellGroup,
        cells := "cell #1 at the margin of the summit area, revealed by a section cut through the flank",
        figure := "Fig. 6B", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Table 1: surface area of the cell groups against their number of constituent cells. -/
def R611d59fdf14b7719 : Record ShootApexCellGroupTrend :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 10,
        daysAfterSoaking := "7 days after soaking",
        groups := "cell groups #1 to #10 shown in Fig. 6",
        response := .surfaceArea, predictor := .constituentCellNumber,
        direction := .increasing,
        howObtained := "area measured with a planimeter on the surface photomicrograph of Fig. 6A; constituent cells counted in surface and sectional views",
        caveats := "cell group #7 was injured, so its count could be one or two more; for some groups the actual number of constituent cells was not known because the section had not been cut through them",
        conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 11th plastochron stage: packets of cells obvious in the summit area. -/
def Rdc14aefa3abec3b2 : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 11,
        daysAfterSoaking := "seven days after soaking",
        region := .summitArea, methods := [.surfacePhotomicrograph],
        finding := .cellPacketsObvious,
        cells := "packets of cells in the summit area",
        figure := "Fig. 7A", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- More constituent cells in some summit packets at the 11th than at the 10th plastochron stage. -/
def R1e53d160e5544a1e : Record ShootApexCellGroupStageComparison :=
  { value :=
      { species := lupinusSpecies, measure := .constituentCellNumber,
        greaterStage := 11, greaterDaysAfterSoaking := "seven days after soaking",
        greaterRegion := some .summitArea,
        lesserStage := 10, lesserDaysAfterSoaking := "7 days after soaking",
        lesserRegion := none,
        scope := "some of the packets of cells in the summit area",
        methods := [.paradermalSection],
        figure := "Fig. 7C compared with Fig. 6",
        conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 17th plastochron stage: encompassing walls fading out on the flank. -/
def R6cc06b749818c529 : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 17,
        daysAfterSoaking := "17 days after soaking",
        region := .flank, methods := [.surfacePhotomicrograph],
        finding := .encompassingWallsFadingOut,
        cells := "packets of cells on the flank, plus side of the meridians",
        figure := "Fig. 8A", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Shoot apex at the 28th plastochron stage: no cell group surrounded by a thickened wall. -/
def R32a70c090ebceda3 : Record ShootApexSurfaceObservation :=
  { value :=
      { species := lupinusSpecies, plastochronStage := 28,
        daysAfterSoaking := "39 days after soaking",
        region := .aroundApicalSummit, methods := [.surfacePhotomicrograph],
        finding := .noThickenedWallCellGroups,
        cells := "the superficial cells of the area around the apical summit",
        figure := "Fig. 9A", conditions := lupinusConditions, source := lupinusSource },
    intake := W2029022527_intake }

/-- Claim 1: The cells derived from individual cells in the surface of the shoot apex of an embryo, referred to as“ initial cells”, remained for a time within the original walls, which were stretched and became thickened.

    Proved part. At the 6th plastochron stage, when the foliar primordia present are
    those of the seed, no superficial cell had divided. At the 8th stage a few cells had
    just divided. In a later 8th-stage apex the daughter cells lay within the original
    wall, which in sections was thickened and more darkly stained than the new partition
    wall. Packets were still obvious at the 11th stage. "For a time": at the 28th stage
    no group of cells surrounded by a thickened wall was seen.
    not stated: stretched: the paper measures no wall length or thickness change; it states the stretching only as an inference ("It is probable that such thickened walls had been stretched"). -/
theorem W2029022527_claim_1 :
    R1e9600459d3f375f.value.plastochronStage = 6 ∧
    R1e9600459d3f375f.value.finding = .noSuperficialCellDivided ∧
    R7c48efa54887e1c9.value.plastochronStage = 8 ∧
    R7c48efa54887e1c9.value.finding = .fewSuperficialCellsRecentlyDivided ∧
    Rf014941394153e53.value.plastochronStage = 8 ∧
    Rf014941394153e53.value.finding = .daughterCellsWithinThickenedOriginalWall ∧
    ShootApexViewMethod.paradermalSection ∈ Rf014941394153e53.value.methods ∧
    Rdc14aefa3abec3b2.value.plastochronStage = 11 ∧
    Rdc14aefa3abec3b2.value.finding = .cellPacketsObvious ∧
    Rdc14aefa3abec3b2.value.plastochronStage < R32a70c090ebceda3.value.plastochronStage ∧
    R32a70c090ebceda3.value.finding = .noThickenedWallCellGroups := by
  decide +kernel

/-- Claim 2: Thus, the surface layer of the shoot apex of a young plant consisted of many packets of cells, “ primary cell groups”, encompassed by the thickened original walls, as revealed by surface photomicrographs and paradermal sections.

    Proved part. In surface photomicrographs, the flank of the 10th-stage apex consisted
    of many groups of cells, and packets of cells were obvious in the summit area at the
    11th stage. In paradermal sections, a cell that looked single at the 10th stage was a
    group of cells, and at the 8th stage the original wall around daughter cells was
    thickened.
    not stated: young: the paper gives no plastochron stage or age separating young from old apices; the 10th and 11th stages, seven days after soaking, are the apices used here. -/
theorem W2029022527_claim_2 :
    R482c390662a2d1cb.value.plastochronStage = 10 ∧
    R482c390662a2d1cb.value.region = .flank ∧
    R482c390662a2d1cb.value.finding = .manyCellGroups ∧
    ShootApexViewMethod.surfacePhotomicrograph ∈ R482c390662a2d1cb.value.methods ∧
    Rdc14aefa3abec3b2.value.plastochronStage = 11 ∧
    Rdc14aefa3abec3b2.value.region = .summitArea ∧
    Rdc14aefa3abec3b2.value.finding = .cellPacketsObvious ∧
    ShootApexViewMethod.surfacePhotomicrograph ∈ Rdc14aefa3abec3b2.value.methods ∧
    R0d332bca4568cc4a.value.plastochronStage = 10 ∧
    R0d332bca4568cc4a.value.finding = .seeminglySingleCellIsCellGroup ∧
    ShootApexViewMethod.paradermalSection ∈ R0d332bca4568cc4a.value.methods ∧
    Rf014941394153e53.value.finding = .daughterCellsWithinThickenedOriginalWall ∧
    ShootApexViewMethod.paradermalSection ∈ Rf014941394153e53.value.methods := by
  decide +kernel

/-- Claim 3: As the plastochron stages proceeded, these cell groups became enlarged in area due to an increased number of derivatives by cell divisions, until the encompassing walls became stretched and obscure, due to increase in cell number.

    Proved part. Some summit packets had more constituent cells at the 11th than at the
    10th stage. At the 10th stage the surface area of the cell groups increases with their
    number of constituent cells (Table 1). At the later 17th stage the encompassing walls
    had faded out in places on the flank. At the 28th stage no group surrounded by a
    thickened wall was seen. The stages are different plants.
    not stated: due to: the paper reports only that group area rises with the number of constituent cells and that walls fade at later stages; it gives no test that separates cause from co-occurrence.
    not stated: stretched: the paper measures no wall stretching; it states it only as probable. -/
theorem W2029022527_claim_3 :
    R1e53d160e5544a1e.value.measure = .constituentCellNumber ∧
    R1e53d160e5544a1e.value.lesserStage < R1e53d160e5544a1e.value.greaterStage ∧
    R611d59fdf14b7719.value.plastochronStage = R1e53d160e5544a1e.value.lesserStage ∧
    R611d59fdf14b7719.value.response = .surfaceArea ∧
    R611d59fdf14b7719.value.predictor = .constituentCellNumber ∧
    R611d59fdf14b7719.value.direction = .increasing ∧
    R1e53d160e5544a1e.value.greaterStage < R6cc06b749818c529.value.plastochronStage ∧
    R6cc06b749818c529.value.finding = .encompassingWallsFadingOut ∧
    R6cc06b749818c529.value.plastochronStage < R32a70c090ebceda3.value.plastochronStage ∧
    R32a70c090ebceda3.value.finding = .noThickenedWallCellGroups := by
  decide +kernel

end Organum

import Organum.Core
import Organum.W3214805603

/-!
# W4386252415

A forest-dwelling population of Pyrenean chamois at low altitude in Sobrarbe
County, Spain, in 2022: the rows of the sightings table, the least number
sighted, the animals photographed, and the comparisons the paper reports. The
conclusion itself is not stated as a theorem: the paper gives no criterion for
a normal demographic structure and no figures for the populations it compares
with.
-/

namespace Organum

/-- how this file came in. -/
def W4386252415_intake : Intake :=
  { source := "sha256:3d4b251e51868fa156aeaee0305eeebbbfa93399d05389b5ce0b408c57b165d3", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+30526ceaf55e", submitter := "organum-reader" }

/-- a survey of free-living animals in an area: the animals, the place, its
    habitat, the surface surveyed, why the area was chosen, how animals were
    counted, each statement the paper makes on when counts took place (they may
    disagree), the observers, how double counts were avoided, and what other
    sightings were kept. Unlike `SurveyedGroup`, it describes the search of an
    area, not a group of people who took part. -/
structure WildlifeSurvey where
  animals          : String
  place            : String
  habitat          : String
  surface          : String
  areaChosen       : String
  method           : String
  timing           : List String
  observers        : String
  doubleCounts     : String
  otherSightings   : String

/-- a whole number of things as printed in a table, possibly as a range: the
    lowest and highest number (equal when one number is printed) and any note
    attached to it. Unlike `PrintedNumber`, it can hold a range and a note. -/
structure PrintedCountRange where
  lowest  : Nat
  highest : Nat
  note    : Option String

/-- a single printed count without a note. -/
def singleCount (n : Nat) : PrintedCountRange :=
  { lowest := n, highest := n, note := none }

/-- every way to place a list of values under column headings so that the order
    is kept and each heading holds at most one value. -/
def headingPlacements {α : Type} : List String → List α → List (List (String × α))
  | _, [] => [[]]
  | [], _ :: _ => []
  | h :: hs, c :: cs =>
      (headingPlacements hs cs).map (fun rest => (h, c) :: rest) ++
        headingPlacements hs (c :: cs)

/-- a row of a table of animal counts with blank cells whose position is not
    visible in the text: the survey, all column headings in order, the period
    (`none`: the row gives none), the source of the row, the counts in printed
    order, and the place. Which heading each count stands under is left open.
    Unlike `SerumPanelSummary`, it holds counts, not means, and does not assign
    them to columns. -/
structure SparseCountRow where
  survey   : WildlifeSurvey
  headings : List String
  period   : Option String
  source   : String
  cells    : List PrintedCountRange
  origin   : ValueOrigin

/-- all the readings of a row with invisible blank cells: each placement of its
    counts under the headings that keeps their order. -/
def SparseCountRow.readings (r : SparseCountRow) :
    List (List (String × PrintedCountRange)) :=
  headingPlacements r.headings r.cells

/-- a least number of animals reported for a survey: what was counted, the
    number it is said to reach at least, the period, and the place. Unlike
    `PrintedCountRange`, it has no upper end. -/
structure LeastCount where
  survey  : WildlifeSurvey
  counted : String
  atLeast : Nat
  period  : String
  origin  : ValueOrigin

/-- a finding a paper reports in words, within a described context of any type
    (a survey, an experiment): the context, the subject, the finding in the
    recorder's words, and where it comes from. Unlike `WordedFinding`, the
    context need not be an animal dosing experiment. -/
structure FindingIn (σ : Type) where
  context : σ
  subject : String
  finding : String
  origin  : ValueOrigin

/-- the survey of this paper: Pyrenean chamois in a low-altitude forest area of
    Sobrarbe County in 2022. -/
def sobrarbeChamoisSurvey2022 : WildlifeSurvey :=
  { animals := "Pyrenean chamois, Rupicapra pyrenaica pyrenaica"
    place := "a hunting ground in Sobrarbe County, southern Pyrenees, Spain; the chamois moved between 600 and 650 m above sea level"
    habitat := "strong loam slopes; forest mainly of Aleppo pine (Pinus halepensis), with Quercus × cerrioides, Pinus nigra and Pinus sylvestris locally common, and some lucerne pastures"
    surface := "around 1,000 ha in total"
    areaChosen := "the area where the chamois were supposed to live, after two local hunters reported their presence in February 2022"
    method := "block counts: a planned route walked after sunrise for around 4 h, with binoculars, spotting scopes, mobile phones and cameras; animals sighted were entered in a sheet"
    timing :=
      [ "Material and methods: once each in April (before parturition), June (after parturition), September and November (rut) of 2022",
        "abstract: block counts from April to December",
        "Table 1: rows with source count for April, July, August, September and November 2022" ]
    observers := "four operators"
    doubleCounts := "avoided by pooling the information at the end of each survey, considering sex, age, location and time"
    otherSightings := "occasional sightings were recorded too" }

/-- the column headings of counts in Table 1, in order. -/
def chamoisTable1Headings : List String :=
  ["Males", "Females", "Kids", "Yearlings", "Adults", "Indet.", "Total"]

/-- a row of Table 1 of this paper. -/
def chamoisTable1Row (period : Option String) (source : String)
    (cells : List PrintedCountRange) : SparseCountRow :=
  { survey := sobrarbeChamoisSurvey2022
    headings := chamoisTable1Headings
    period := period
    source := source
    cells := cells
    origin := ValueOrigin.thisPaper "Table 1" }

/-- Table 1, February, from hunters: 2, 15 and 17. -/
def R5227de798bf50b8d : Record SparseCountRow :=
  { value := chamoisTable1Row (some "February 2022") "sightings by hunters"
      [singleCount 2, singleCount 15, singleCount 17]
    intake := W4386252415_intake }

/-- Table 1, March, casual sighting: 7 and 7. -/
def R90e7e002a52e4537 : Record SparseCountRow :=
  { value := chamoisTable1Row (some "March 2022") "casual sighting"
      [singleCount 7, singleCount 7]
    intake := W4386252415_intake }

/-- Table 1, April count: 5, 2, 2 and 9. -/
def Re66c14511f330dbe : Record SparseCountRow :=
  { value := chamoisTable1Row (some "April 2022") "block count"
      [singleCount 5, singleCount 2, singleCount 2, singleCount 9]
    intake := W4386252415_intake }

/-- Table 1, June, casual sighting: 4, the only number in the row. -/
def R9e7b29fcb0f7aee2 : Record SparseCountRow :=
  { value := chamoisTable1Row (some "June 2022") "casual sighting"
      [singleCount 4]
    intake := W4386252415_intake }

/-- Table 1, July count: 4, 2, 5 and 11. -/
def Rdac91ef365f2d301 : Record SparseCountRow :=
  { value := chamoisTable1Row (some "July 2022") "block count"
      [singleCount 4, singleCount 2, singleCount 5, singleCount 11]
    intake := W4386252415_intake }

/-- Table 1, August count: 10 to 12, printed twice. -/
def Rd382e70d880b8359 : Record SparseCountRow :=
  { value := chamoisTable1Row (some "August 2022") "block count"
      [ { lowest := 10, highest := 12, note := none },
        { lowest := 0, highest := 12, note := none } ]
    intake := W4386252415_intake }

/-- Table 1, September count: 3, 7 (with a note), 4 and 14. -/
def Rf413a41fda24736d : Record SparseCountRow :=
  { value := chamoisTable1Row (some "September 2022") "block count"
      [ singleCount 3,
        { lowest := 7
          highest := 7
          note := some "marked with an asterisk; the note under the table says that a part of these were probably kids" },
        singleCount 4,
        singleCount 14 ]
    intake := W4386252415_intake }

/-- Table 1, November count: 5, 3 and 1. -/
def R112fa32341f86ec1 : Record SparseCountRow :=
  { value := chamoisTable1Row (some "November 2022") "block count"
      [singleCount 5, singleCount 3, singleCount 1]
    intake := W4386252415_intake }

/-- Table 1, the estimate: 5, 5, 3, 5 and 18. -/
def Ra0556bc80f42b6cc : Record SparseCountRow :=
  { value := chamoisTable1Row none
      "the authors' estimate; how it was derived from the sightings is not said"
      [singleCount 5, singleCount 5, singleCount 3, singleCount 5, singleCount 18]
    intake := W4386252415_intake }

/-- at least 18 chamois were sighted over the study period. -/
def Rd9a01ab2093c4e9a : Record LeastCount :=
  { value :=
      { survey := sobrarbeChamoisSurvey2022
        counted := "chamois sighted in the study area"
        atLeast := 18
        period := "the whole study period"
        origin := .thisPaper "Results and discussion" }
    intake := W4386252415_intake }

/-- the population structure is reported to be comparable to that of other
    forest populations. -/
def R4e205b2dfb52b631 : Record (FindingIn WildlifeSurvey) :=
  { value :=
      { context := sobrarbeChamoisSurvey2022
        subject := "structure of the surveyed chamois population"
        finding := "comparable to that of other forest populations, for which the paper cites Garin and Herrero 1997 (Pyrenean chamois in Navarre, Mammalia 61(1): 55-63); no figures and no measure of comparison are given"
        origin := .thisPaper "Results and discussion" }
    intake := W4386252415_intake }

/-- movements of chamois from the neighbouring massif could not be excluded. -/
def R2fdf83f8797415a5 : Record (FindingIn WildlifeSurvey) :=
  { value :=
      { context := sobrarbeChamoisSurvey2022
        subject := "movements of chamois from the neighbouring Sierra Ferrera"
        finding := "could not be excluded"
        origin := .thisPaper "Results and discussion" }
    intake := W4386252415_intake }

/-- the upper photograph shows an adult female and a kid. -/
def Rf9cb4bd0111bd265 : Record (FindingIn WildlifeSurvey) :=
  { value :=
      { context := sobrarbeChamoisSurvey2022
        subject := "chamois in the upper photograph, date not given"
        finding := "one adult female and one kid, on loam"
        origin := .thisPaper "Figure 2, above" }
    intake := W4386252415_intake }

/-- the lower photograph shows a kid, a yearling and two adult females. -/
def R91684dcd0eeeb415 : Record (FindingIn WildlifeSurvey) :=
  { value :=
      { context := sobrarbeChamoisSurvey2022
        subject := "group of chamois in the lower photograph, date not given"
        finding := "one kid, one yearling and two adult females, on loam among Aleppo pines"
        origin := .thisPaper "Figure 2, below" }
    intake := W4386252415_intake }

/-- the paper's lowest. -/
def paperLowest : Rat := 10

end Organum

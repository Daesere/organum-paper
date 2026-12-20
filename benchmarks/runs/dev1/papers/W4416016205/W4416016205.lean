import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4416016205_intake : Intake :=
  { source := "sha256:b2b701031e59a56eddb1b93492b9b6531505e1de1944fb58b4b0faf30f682d62", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9702ba8aab39+organum@v0.2.0", submitter := "organum-reader" }

/-- The N (regional lymph node) category of TNM staging, without subdivisions.
    Whether it was assigned clinically or pathologically is said by the field that
    holds it, not by the category itself. -/
inductive NodalCategory where
  | n0
  | n1
  | n2
  | n3

/-- Where a reported statement comes from: the paper being read, at a given place,
    or other work that the paper cites, with the citation as printed. -/
inductive ReportOrigin where
  | thisPaper (place : String)
  | citedWork (citation : String) (place : String)

/-- A group of patients selected from a data source for a study: who they are, how
    they were treated, and how they were selected. `statedUnknowns` lists what the
    paper itself says could not be determined about them. -/
structure PatientCohort where
  population     : String
  treatment      : String
  dataSource     : String
  design         : String
  period         : String
  inclusion      : List String
  exclusion      : List String
  stagingRules   : String
  statedUnknowns : List String

/-- A part of a cohort picked out by nodal category before and after preoperative
    therapy. `clinical` lists the admitted clinical (pretreatment) categories.
    `postTherapy` lists the admitted post-therapy pathologic categories; `none`
    means the group is not restricted by post-therapy category. -/
structure NodalGroup where
  clinical    : List NodalCategory
  postTherapy : Option (List NodalCategory)

/-- The reported size of a group within a larger group of the same cohort, as a
    number of patients, as a percentage of the larger group, or both. A form that
    the recorded passage does not print is `none`. Percentages are as printed, so
    they carry the paper's rounding. -/
structure NodalGroupSize where
  cohort         : PatientCohort
  group          : NodalGroup
  whole          : NodalGroup
  patients       : Option Nat
  percentOfWhole : Option Rat
  obtained       : String
  origin         : ReportOrigin

/-- Which way a reported comparison goes, for the first group against the second. -/
inductive ComparisonDirection where
  | higher
  | lower
  | noDifference

/-- A comparison of one quantity between two groups that is reported in words.
    Unlike `NodalGroupSize` it holds no size for either group; `magnitude` is `none`
    when the paper prints no figure for the difference. -/
structure WordedComparison where
  quantity   : String
  first      : String
  second     : String
  direction  : ComparisonDirection
  wording    : String
  magnitude  : Option String
  conditions : Option String
  origin     : ReportOrigin

/-- The cohort analysed in the paper, as its Methods, abstract and Limitations
    describe it. -/
def W4416016205_cohort : PatientCohort :=
  { population := "patients diagnosed with non-small cell lung cancer (NSCLC), clinical stage cN1 or cN2, who underwent lung cancer surgery"
    treatment := "neoadjuvant chemoimmunotherapy, then surgical resection"
    dataSource := "National Cancer Database (NCDB), clinical and oncologic data from > 1,500 Commission on Cancer-accredited facilities across the United States"
    design := "retrospective database study"
    period := "diagnosed between 2017 and 2021"
    inclusion :=
      ["diagnosed with NSCLC between the years 2017-2021",
       "underwent lung cancer surgery after receiving neoadjuvant chemoimmunotherapy",
       "staged as cN1 or cN2"]
    exclusion :=
      ["received neoadjuvant radiation",
       "documented to have clinical or pathologic N3 disease",
       "clinically negative nodes at the time of diagnosis"]
    stagingRules := "clinical staging by AJCC 7th edition for 2017 and AJCC 8th edition for 2018-2021"
    statedUnknowns :=
      ["EGFR and ALK mutation or PD-1 status",
       "burden or spread of lymph node disease, and whether bulky or multi-station disease was present",
       "patient attrition and chemoimmunotherapy regimen completion",
       "type of immunotherapy administered",
       "number of cycles of systemic therapy received"] }

/-- All patients of the cohort: cN1 or cN2, any post-therapy category. -/
def W4416016205_all : NodalGroup :=
  { clinical := [NodalCategory.n1, NodalCategory.n2], postTherapy := none }

/-- The patients of the cohort staged cN1, any post-therapy category. -/
def W4416016205_cN1 : NodalGroup :=
  { clinical := [NodalCategory.n1], postTherapy := none }

/-- The patients of the cohort staged cN2, any post-therapy category. -/
def W4416016205_cN2 : NodalGroup :=
  { clinical := [NodalCategory.n2], postTherapy := none }

/-- The final analysis included 621 patients. -/
def Rf09a4d68a373a4d7 : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := W4416016205_all
        whole := W4416016205_all
        patients := some 621
        percentOfWhole := none
        obtained := "count of patients in the final analysis after selection from the database"
        origin := ReportOrigin.thisPaper "Results, first paragraph; abstract" }
    intake := W4416016205_intake }

/-- 229 (37%) of the 621 patients were diagnosed with cN1 disease. -/
def Rad097fec0a8684ac : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := W4416016205_cN1
        whole := W4416016205_all
        patients := some 229
        percentOfWhole := some 37
        obtained := "count and percentage of patients by clinical N stage in the database"
        origin := ReportOrigin.thisPaper "Results, first paragraph; abstract" }
    intake := W4416016205_intake }

/-- 392 (63%) of the 621 patients were staged as cN2. -/
def Rb9b9e4dd34ac1e3f : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := W4416016205_cN2
        whole := W4416016205_all
        patients := some 392
        percentOfWhole := some 63
        obtained := "count and percentage of patients by clinical N stage in the database"
        origin := ReportOrigin.thisPaper "Results, first paragraph; abstract" }
    intake := W4416016205_intake }

/-- Among the 229 cN1 patients, 135 were ypN- (ypN0) after therapy. -/
def Rdc7fb83a4b11521b : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := { clinical := [NodalCategory.n1], postTherapy := some [NodalCategory.n0] }
        whole := W4416016205_cN1
        patients := some 135
        percentOfWhole := none
        obtained := "count of patients by post-therapy pathologic lymph node status, negative (ypN0)"
        origin := ReportOrigin.thisPaper "Table 1A, column heading" }
    intake := W4416016205_intake }

/-- Among the 229 cN1 patients, 94 were ypN+ (ypN1 or ypN2) after therapy. -/
def R43e553a8ff23942a : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group :=
          { clinical := [NodalCategory.n1]
            postTherapy := some [NodalCategory.n1, NodalCategory.n2] }
        whole := W4416016205_cN1
        patients := some 94
        percentOfWhole := none
        obtained := "count of patients by post-therapy pathologic lymph node status, positive (ypN1 and ypN2)"
        origin := ReportOrigin.thisPaper "Table 1A, column heading" }
    intake := W4416016205_intake }

/-- Among the 392 cN2 patients, 158 were ypN- (ypN0) after therapy. -/
def Rd4d559a624d24f2a : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := { clinical := [NodalCategory.n2], postTherapy := some [NodalCategory.n0] }
        whole := W4416016205_cN2
        patients := some 158
        percentOfWhole := none
        obtained := "count of patients by post-therapy pathologic lymph node status, negative (ypN0)"
        origin := ReportOrigin.thisPaper "Table 1B, column heading" }
    intake := W4416016205_intake }

/-- Among the 392 cN2 patients, 234 were ypN+ (ypN1 or ypN2) after therapy. -/
def Ra53492a0217076a6 : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group :=
          { clinical := [NodalCategory.n2]
            postTherapy := some [NodalCategory.n1, NodalCategory.n2] }
        whole := W4416016205_cN2
        patients := some 234
        percentOfWhole := none
        obtained := "count of patients by post-therapy pathologic lymph node status, positive (ypN1 and ypN2)"
        origin := ReportOrigin.thisPaper "Table 1B, column heading" }
    intake := W4416016205_intake }

/-- 59% of cN1 patients were down-staged to ypN0. -/
def R7575f66a46aef90f : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := { clinical := [NodalCategory.n1], postTherapy := some [NodalCategory.n0] }
        whole := W4416016205_cN1
        patients := none
        percentOfWhole := some 59
        obtained := "percentage of patients down-staged to ypN0 (complete nodal response), from clinical stage and post-therapy pathologic stage"
        origin := ReportOrigin.thisPaper "abstract, Results; Discussion, first paragraph" }
    intake := W4416016205_intake }

/-- 40% of cN2 patients were down-staged to ypN0. -/
def R54b563be86057661 : Record NodalGroupSize :=
  { value :=
      { cohort := W4416016205_cohort
        group := { clinical := [NodalCategory.n2], postTherapy := some [NodalCategory.n0] }
        whole := W4416016205_cN2
        patients := none
        percentOfWhole := some 40
        obtained := "percentage of patients down-staged to ypN0 (complete nodal response), from clinical stage and post-therapy pathologic stage"
        origin := ReportOrigin.thisPaper "abstract, Results; Discussion, first paragraph" }
    intake := W4416016205_intake }

/-- Cited work is said to report a significantly higher rate of lymph node
    downstaging after ICI therapy than after chemotherapy alone. The paper prints no
    rates and no conditions for this comparison. -/
def R078a16e6e4e0f76a : Record WordedComparison :=
  { value :=
      { quantity := "rate of lymph node downstaging"
        first := "following immune checkpoint inhibitor (ICI) therapy"
        second := "chemotherapy alone"
        direction := ComparisonDirection.higher
        wording := "significantly higher"
        magnitude := none
        conditions := none
        origin := ReportOrigin.citedWork "[9-18]" "Introduction, second paragraph" }
    intake := W4416016205_intake }

end Organum

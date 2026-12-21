import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4389283449_intake : Intake :=
  { source := "sha256:ef0e78021832a95aa7b34433a0915f34d753ea4dc11a3c3cb578846109f61931", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+18538653772d", submitter := "organum-reader" }

/-!
Claims with no theorem (claims 4 and 5):

Claim 4: With the unexpected global lockdown during COVID-19, education had a good opportunity to pave the road for global links through a coalition of connected institutions.
No theorem. The paper reports no observation about global links or coalitions of institutions
and gives no criterion for a "good opportunity". This is the authors' view, not a finding over data.

Claim 5: Because the cost of ICT is prohibitively high for disadvantaged groups, authorities must address these issues in a way that benefits their future.
No theorem. This is a recommendation. The paper reports no measured ICT cost and no criterion
for "prohibitively high", so the sentence cannot be stated over records without changing its meaning.
-/

/-- The area a Gross Enrolment Ratio figure covers. -/
inductive EnrolmentArea where
  /-- the state of Tamil Nadu, India. -/
  | tamilNadu
  /-- India as a whole (the national figure). -/
  | india
  deriving DecidableEq, Repr

/-- The population group a Gross Enrolment Ratio figure covers. -/
inductive EnrolmentGroup where
  /-- women. -/
  | women
  /-- Scheduled Tribe men. -/
  | scheduledTribeMen
  /-- Scheduled Tribe women. -/
  | scheduledTribeWomen
  deriving DecidableEq, Repr

/-- A Gross Enrolment Ratio (GER) in higher education as a paper states it, in percent.
    The area and group are kept together with the basis on which they are read, since a paper
    may state a figure without naming its area, group or even the measure. `none` means
    the paper does not say. -/
structure GrossEnrolmentRatioFigure where
  /-- the area the figure covers. -/
  area : EnrolmentArea
  /-- how the area is known from the paper's text. -/
  areaBasis : String
  /-- the group covered, or `none` when the paper names no group. -/
  group : Option EnrolmentGroup
  /-- how the group is known from the paper's text. -/
  groupBasis : String
  /-- how the measure (GER in higher education) is known from the paper's text. -/
  measureBasis : String
  /-- the ratio as printed, in percent. -/
  ratioPercent : Rat
  /-- the year or period the figure refers to, when stated. -/
  period : Option String
  /-- how the figure was obtained, when stated. -/
  obtainedBy : Option String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A position among states that a paper reports for a state in some field. -/
inductive StateStanding where
  /-- first place. -/
  | first
  /-- some other position, by its number. -/
  | other (position : Nat)
  deriving DecidableEq, Repr

/-- A state's standing among the states of a country in a field, as a paper reports it,
    with the criterion and any earlier standing when stated. -/
structure ReportedStateStanding where
  /-- the state. -/
  area : EnrolmentArea
  /-- the field the standing is in. -/
  field : String
  /-- what the state is ranked among. -/
  comparedAmong : String
  /-- the reported standing. -/
  standing : StateStanding
  /-- the criterion of the ranking, when stated. -/
  criterion : Option String
  /-- the earlier standing the state rose from, when stated. -/
  earlierStanding : Option StateStanding
  /-- where the standing comes from. -/
  source : String
  deriving Repr

/-- Tamil Nadu's Gross Enrolment Ratio as stated. -/
def R5292cdd7bf5a43a9 : Record GrossEnrolmentRatioFigure :=
  { value :=
      { area := .tamilNadu,
        areaBasis := "not named in the sentence; the passage sets it against the national average and against other states, and is about Tamil Nadu",
        group := none, groupBasis := "no group named",
        measureBasis := "named as the Gross Enrollment Ratio; that it is for higher education is read from the passage",
        ratioPercent := 51.4, period := none, obtainedBy := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- The national average Gross Enrolment Ratio as stated. -/
def R19c15a1b1cd4eacb : Record GrossEnrolmentRatioFigure :=
  { value :=
      { area := .india, areaBasis := "stated as the national average",
        group := none, groupBasis := "no group named",
        measureBasis := "stated as the national average of the Gross Enrollment Ratio",
        ratioPercent := 27.1, period := none, obtainedBy := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- Tamil Nadu's standing in higher education among Indian states as stated. -/
def R44b2aad513fcbde3 : Record ReportedStateStanding :=
  { value :=
      { area := .tamilNadu, field := "higher education in India",
        comparedAmong := "the states of India",
        standing := .first, criterion := none, earlierStanding := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- Women's Gross Enrolment Ratio as stated. -/
def R572106b8bd916325 : Record GrossEnrolmentRatioFigure :=
  { value :=
      { area := .tamilNadu,
        areaBasis := "not named in the sentence; set against a national figure in a passage about Tamil Nadu",
        group := some .women, groupBasis := "stated as women's GER",
        measureBasis := "stated as GER",
        ratioPercent := 51, period := none, obtainedBy := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- The national figure set against women's Gross Enrolment Ratio, as stated. -/
def R1cfcdbdb2ead5c7e : Record GrossEnrolmentRatioFigure :=
  { value :=
      { area := .india, areaBasis := "stated as a national figure",
        group := none,
        groupBasis := "not named; the paper sets it against women's GER without saying which group it covers",
        measureBasis := "not named; set against women's GER",
        ratioPercent := 27.3, period := none, obtainedBy := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- The figure for Scheduled Tribe men, as stated. -/
def R057593e8103e1ca1 : Record GrossEnrolmentRatioFigure :=
  { value :=
      { area := .tamilNadu,
        areaBasis := "not named in the sentence; listed after Tamil Nadu's figures",
        group := some .scheduledTribeMen, groupBasis := "stated as Scheduled Tribe men",
        measureBasis := "not named; listed after the GER figures, so read as a GER",
        ratioPercent := 43.8, period := none, obtainedBy := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- The figure for Scheduled Tribe women, as stated. -/
def Rbd651cc239530c07 : Record GrossEnrolmentRatioFigure :=
  { value :=
      { area := .tamilNadu,
        areaBasis := "not named in the sentence; listed after Tamil Nadu's figures",
        group := some .scheduledTribeWomen, groupBasis := "stated as Scheduled Tribe women",
        measureBasis := "not named; listed after the GER figures, so read as a GER",
        ratioPercent := 37.7, period := none, obtainedBy := none,
        source := "this paper, stated without a cited source" },
    intake := W4389283449_intake }

/-- Claim 1: When compared to other states, the Gross Enrollment Ratio (GER) is 51.4 percent, compared to the national average of 27.1 percent.

    The stated Tamil Nadu GER is 51.4 percent and the stated national average is 27.1 percent. -/
theorem W4389283449_claim_1 :
    R5292cdd7bf5a43a9.value.area = .tamilNadu ∧
    R5292cdd7bf5a43a9.value.ratioPercent = (51.4 : Rat) ∧
    R19c15a1b1cd4eacb.value.area = .india ∧
    R19c15a1b1cd4eacb.value.ratioPercent = (27.1 : Rat) := by
  decide +kernel

/-- Claim 2: Tamil Nadu has risen to the first place in higher education in India.

    Proved part: the paper reports Tamil Nadu's standing among the states of India in higher
    education as first.
    not stated: risen: the paper gives no earlier standing of Tamil Nadu, so no rise can be tested. -/
theorem W4389283449_claim_2 :
    R44b2aad513fcbde3.value.area = .tamilNadu ∧
    R44b2aad513fcbde3.value.standing = .first := by
  decide +kernel

/-- Claim 3: Women's GER is 51%, compared to a national figure of 27.3 percent, while vulnerable societies' Scheduled Tribe men and women are 43.8 and 37.7 percent, respectively. -/
theorem W4389283449_claim_3 :
    R572106b8bd916325.value.group = some .women ∧
    R572106b8bd916325.value.ratioPercent = (51 : Rat) ∧
    R1cfcdbdb2ead5c7e.value.area = .india ∧
    R1cfcdbdb2ead5c7e.value.ratioPercent = (27.3 : Rat) ∧
    R057593e8103e1ca1.value.group = some .scheduledTribeMen ∧
    R057593e8103e1ca1.value.ratioPercent = (43.8 : Rat) ∧
    Rbd651cc239530c07.value.group = some .scheduledTribeWomen ∧
    Rbd651cc239530c07.value.ratioPercent = (37.7 : Rat) := by
  decide +kernel

end Organum

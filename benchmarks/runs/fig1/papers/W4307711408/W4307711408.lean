import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4307711408_intake : Intake :=
  { source := "sha256:364441ad7165e51cb12d9a29cb4dc50b2e7312fdf06079fdf8736f6dce83c4d3", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claim 2):

Claim 2: Judicial reform has mostly affected judges and prosecutors, but also lawyers in court cases as well and the public had an important role to denounce any judge or prosecutor who had given court decisions in violation of the law but also cases of corruption of judges or prosecutors.
No theorem. The paper reports no observation of how much the reform affected judges,
prosecutors or lawyers. It reports no observation of denunciations made by the public, only
a description of the legal procedure for making them.
not stated: mostly: the paper reports no measure of how much the reform affected judges, prosecutors or lawyers, so no comparison is possible.
-/

/-- Direction of a change over time in one quantity, as a source states it in words with
    no figure. The closest library word is `ReportedTrendDirection` (W2025910005). That word
    gives the direction of a measure against a predictor across units. It does not describe
    a change of one quantity over time, and it has no `unchanged` case. -/
inductive StatedChangeDirection where
  /-- the source states the quantity went up. -/
  | increased
  /-- the source states the quantity went down. -/
  | decreased
  /-- the source states the quantity did not change. -/
  | unchanged
  deriving DecidableEq, Repr

/-- A change in a public attitude toward an institution (for example confidence or trust)
    that a report states in words, without figures. It also holds what the report
    attributes the change to. `none` marks what the report, as cited, does not say.
    No library word covers public attitudes. -/
structure StatedPublicAttitudeChange where
  /-- the attitude, in the source's words. -/
  attitude : String
  /-- whose attitude it is, beyond "public"; `none` when not stated. -/
  population : Option String
  /-- the stated direction of change. -/
  direction : StatedChangeDirection
  /-- what the source attributes the change to. -/
  attributedTo : String
  /-- the period over which the change is stated; `none` when not stated. -/
  period : Option String
  /-- how the attitude was measured; `none` when not stated. -/
  measurement : Option String
  /-- where the statement comes from. -/
  source : String
  deriving Repr

/-- Public confidence in justice. The European Commission report of 2021, as this paper
    cites it, states that it increased. The report attributes the increase to the steady
    progress of the structure of the new justice bodies. The paper places these bodies
    (the High Judicial Council and High Prosecution Council) within the judicial reform. -/
def R067c85e45d9c20a3 : Record StatedPublicAttitudeChange :=
  { value :=
      { attitude := "public confidence in justice",
        population := none,
        direction := .increased,
        attributedTo := "the steady progress of the structure of the new bodies of the justice system formed under the judicial reform",
        period := none,
        measurement := none,
        source := "European Commission report of 2021, as cited by this paper; the paper gives neither the report's own wording nor its data" },
    intake := W4307711408_intake }

/-- Claim 1: Justice reform is a mechanism that made it possible for citizens to increase their trust in justice.

    The only observation the paper gives for this claim is the cited European Commission
    report of 2021. That report states that public confidence in justice increased. It
    attributes the increase to the progress of the new justice bodies formed under the
    reform. The theorem rests on the report's attribution as the paper cites it. -/
theorem W4307711408_claim_1 :
    R067c85e45d9c20a3.value.attitude = "public confidence in justice" ∧
    R067c85e45d9c20a3.value.direction = .increased ∧
    R067c85e45d9c20a3.value.attributedTo =
      "the steady progress of the structure of the new bodies of the justice system formed under the judicial reform" :=
  ⟨rfl, rfl, rfl⟩

end Organum

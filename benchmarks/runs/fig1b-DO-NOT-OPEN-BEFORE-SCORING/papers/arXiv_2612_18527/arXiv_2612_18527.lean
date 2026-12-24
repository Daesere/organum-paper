import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_18527_intake : Intake :=
  { source := "sha256:e51ecbbc937662f0eafda5c32c7ff4722f9711c0d8f02aacdac10f7937fae357", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A number as a paper states it: plainly, as approximate ("about"), or only as
    a strict lower or upper bound ("over", "less than", "shorter than"). Unlike a
    bare `Rat`, it keeps the qualifier the paper attaches to the number. -/
inductive QualifiedNumber where
  /-- the value as stated, with no qualifier. -/
  | exact (v : Rat)
  /-- the value stated as approximate ("about"). -/
  | about (v : Rat)
  /-- stated only as strictly above `v` ("over", "longer than"). -/
  | above (v : Rat)
  /-- stated only as strictly below `v` ("less than", "shorter than"). -/
  | below (v : Rat)

/-- `surelyBelow x y` is `true` when every value allowed by `x` is strictly below
    every value allowed by `y`. Approximate values give no such guarantee. -/
def QualifiedNumber.surelyBelow : QualifiedNumber → QualifiedNumber → Bool
  | .exact a, .exact b => decide (a < b)
  | .exact a, .above b => decide (a ≤ b)
  | .below a, .exact b => decide (a ≤ b)
  | .below a, .above b => decide (a ≤ b)
  | _, _ => false

/-- `surelyAtMost x y` is `true` when every value allowed by `x` is at most
    every value allowed by `y`. Approximate values give no such guarantee. -/
def QualifiedNumber.surelyAtMost : QualifiedNumber → QualifiedNumber → Bool
  | .exact a, .exact b => decide (a ≤ b)
  | .exact a, .above b => decide (a ≤ b)
  | .below a, .exact b => decide (a ≤ b)
  | .below a, .above b => decide (a ≤ b)
  | _, _ => false

/-- Multiply a stated number by a positive factor `k`, keeping its qualifier.
    Used for unit conversion. Only meaningful for `k > 0`. -/
def QualifiedNumber.scale (k : Rat) : QualifiedNumber → QualifiedNumber
  | .exact v => .exact (k * v)
  | .about v => .about (k * v)
  | .above v => .above (k * v)
  | .below v => .below (k * v)

/-- million years in one billion years (unit conversion Myr → Gyr). -/
def megayearsInGigayear : Rat := 1000

/-- How many of a stated set of simulation runs show a stated outcome. -/
inductive SimRunShare where
  /-- every run of the set. -/
  | allRuns
  /-- no run of the set. -/
  | noRuns
  /-- `num` of `den` runs. -/
  | fraction (num den : Nat)

/-- Direction of a stated monotone dependence of a simulated output on a driver. -/
inductive MonotoneSense where
  /-- the response grows with the driver. -/
  | increasing
  /-- the response shrinks with the driver. -/
  | decreasing

/-- A stated outcome over a stated set of runs of a numerical model. Unlike a
    single measured value, it says for how many runs of a set an outcome holds. -/
structure SimRunOutcome where
  /-- the model that produced the runs. -/
  model : String
  /-- the set of runs the statement is about. -/
  runs : String
  /-- the variable by which runs were further selected, or "none". -/
  selectedBy : String
  /-- the range of that variable for the selected runs, if any. -/
  selectedRange : Option QualifiedNumber
  /-- the outcome, as stated. -/
  outcome : String
  /-- for how many of the selected runs the outcome holds. -/
  share : SimRunShare
  /-- where the statement comes from. -/
  provenance : String

/-- A stated monotone dependence of one model output on one variable. -/
structure SimOutputTrend where
  /-- the model. -/
  model : String
  /-- the runs the trend is read from. -/
  runs : String
  /-- the output that changes. -/
  response : String
  /-- the variable it changes with. -/
  driver : String
  /-- how the response changes as the driver grows. -/
  direction : MonotoneSense
  /-- the qualifier the paper attaches to the trend, as stated. -/
  strength : String
  /-- where the statement comes from. -/
  provenance : String

/-- A stated number about a model's output or setup, or a cited estimate, with
    its qualifier, unit, how it was obtained and the conditions it holds for. -/
structure SimStatedQuantity where
  /-- what the number is about. -/
  subject : String
  /-- the quantity. -/
  quantity : String
  /-- which statistic of it (maximum, value at a time, required range, ...). -/
  statistic : String
  /-- the number as stated. -/
  amount : QualifiedNumber
  /-- its unit. -/
  unit : String
  /-- how it was obtained. -/
  obtainedBy : String
  /-- the conditions it holds for. -/
  conditions : String
  /-- where it comes from. -/
  provenance : String

/-- The spin-climate model of this paper. -/
def salazarVenusSpinClimateModel : String :=
  "coupled spin-obliquity evolution model of Venus with gravitational tide (Andrade rheology), core-mantle friction and atmospheric thermal tide, with parametrized climate states (steam, habitable, modern Venus) and rotation- and insolation-dependent albedo in the habitable state; Monte-Carlo runs with uniform sampling of initial obliquity and initial rotation rate and random prescribed steam-state duration"

/-- Termination of the habitable state through thermal-tide spin-up, in all cases. -/
def R47acab92102191d4 : Record SimRunOutcome :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "habitable states in the model runs (all cases)"
        selectedBy := "none"
        selectedRange := none
        outcome := "the habitable state terminates by an increase in rotation rate and the subsequent decrease in cloud cover, driven by the atmospheric thermal tide of the habitable atmosphere"
        share := .allRuns
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- In the habitable state the planet spins up until it can no longer keep
    substellar cloud cover and enters a runaway greenhouse. -/
def R750757f0f9c83a59 : Record SimRunOutcome :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "model planets that enter a habitable state at the end of the steam atmosphere state"
        selectedBy := "none"
        selectedRange := none
        outcome := "rotation rate increases until the planet rotates too rapidly to maintain substellar cloud cover and enters a runaway greenhouse"
        share := .allRuns
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- In the habitable state the thermal tide is strong and dominates the other torques. -/
def Re2a06708420d9874 : Record SimRunOutcome :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "the habitable state in the model"
        selectedBy := "none"
        selectedRange := none
        outcome := "the atmospheric thermal tide is strong and dominates the torque contributions from the gravitational tide and core-mantle friction"
        share := .allRuns
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- Spin-out occurs for every solution ending with asynchronous rotation. -/
def Ra533931feba35bb7 : Record SimRunOutcome :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "model solutions that end with an asynchronous rotation (tidally locked solutions excluded)"
        selectedBy := "none"
        selectedRange := none
        outcome := "spin-out of the habitable state via the atmospheric thermal tide occurs"
        share := .allRuns
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- More recent habitable states are shorter-lived than ancient ones. -/
def Rcc582f0464b034ef : Record SimOutputTrend :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "habitable states of the model solutions"
        response := "duration of the habitable state"
        driver := "how recent the habitable state is"
        direction := .decreasing
        strength := "significantly; decreases sharply"
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- Rotation-period threshold for habitability at the beginning of the Solar System. -/
def R8583c72aedebe4a4 : Record SimStatedQuantity :=
  { value :=
      { subject := "Venus in the spin-climate model"
        quantity := "retrograde rotation period threshold for habitability (critical rotation for strong cloud cover)"
        statistic := "value at the beginning of the Solar System"
        amount := .exact 16
        unit := "days"
        obtainedBy := "model: rotation- and insolation-dependent albedo, runaway greenhouse limit and solar evolution"
        conditions := "beginning of the Solar System"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- Rotation-period threshold for habitability at the present day. -/
def R97ceb19a913ead7c : Record SimStatedQuantity :=
  { value :=
      { subject := "Venus in the spin-climate model"
        quantity := "retrograde rotation period threshold for habitability (critical rotation for strong cloud cover)"
        statistic := "value at the present day"
        amount := .above 200
        unit := "days"
        obtainedBy := "model: rotation- and insolation-dependent albedo, runaway greenhouse limit and solar evolution"
        conditions := "present day"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- Maximum habitable duration among solutions ending with the observed Venus spin. -/
def R8df2306e96d7b73b : Record SimStatedQuantity :=
  { value :=
      { subject := "habitable states of the model solutions that end with an observed Venus spin state"
        quantity := "habitable duration"
        statistic := "maximum"
        amount := .exact 290
        unit := "Myr"
        obtainedBy := "Monte-Carlo runs of the spin-climate model"
        conditions := "baseline model"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- Maximum habitable period duration, stated as approximate. -/
def Rb51578c3c65ece51 : Record SimStatedQuantity :=
  { value :=
      { subject := "Venus in the spin-climate model"
        quantity := "habitable period duration"
        statistic := "maximum"
        amount := .about 300
        unit := "million years"
        obtainedBy := "spin-climate model runs"
        conditions := "requires a slow initial rotation period"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- Initial rotation period required to reach the maximum habitable duration. -/
def R59acfa22326d02be : Record SimStatedQuantity :=
  { value :=
      { subject := "Venus in the spin-climate model"
        quantity := "initial rotation period required to achieve the maximum habitable period duration"
        statistic := "required range"
        amount := .below 32
        unit := "days"
        obtainedBy := "spin-climate model runs"
        conditions := "to achieve the maximum habitable period duration"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- Maximum possible Venusian habitable period found. -/
def Rd12985e022116755 : Record SimStatedQuantity :=
  { value :=
      { subject := "Venus in the spin-climate model"
        quantity := "habitable period duration"
        statistic := "maximum possible"
        amount := .exact 300
        unit := "million years"
        obtainedBy := "spin-climate model runs"
        conditions := "baseline model"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- When the maximum-duration habitable period would have ended. -/
def R039f5747148e77c1 : Record SimStatedQuantity :=
  { value :=
      { subject := "the maximum-duration habitable period of Venus in the spin-climate model"
        quantity := "time at which the period would have ended"
        statistic := "value"
        amount := .exact 4
        unit := "Gya (billion years before present)"
        obtainedBy := "spin-climate model runs"
        conditions := "the maximum possible habitable period"
        provenance := "this paper" },
    intake := arXiv_2612_18527_intake }

/-- No planet with a fast initial rotation reached a modern Venus spin state. -/
def R8d08f1344b3479e1 : Record SimRunOutcome :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "planets in the model"
        selectedBy := "initial rotation period (days)"
        selectedRange := some (.below 4)
        outcome := "spun down to a modern Venus spin state within the age of the Solar System"
        share := .noRuns
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- Planets with a fast initial rotation cannot spin down to the observed Venus spin. -/
def R9da1ef7876f00be3 : Record SimRunOutcome :=
  { value :=
      { model := salazarVenusSpinClimateModel
        runs := "planets in the model"
        selectedBy := "initial rotation period (days)"
        selectedRange := some (.below 4)
        outcome := "can spin down to the observed Venus spin state within the age of the Solar System (all such planets are instead not equilibrated)"
        share := .noRuns
        provenance := "this paper, model result" },
    intake := arXiv_2612_18527_intake }

/-- Possible habitable duration of Venus with always-slow rotation, from previous work. -/
def Rb41c105e998b8966 : Record SimStatedQuantity :=
  { value :=
      { subject := "Venus, if it always had a slow rotation that promoted strong cloud cover"
        quantity := "duration of habitability with surface liquid water"
        statistic := "upper end (up to)"
        amount := .exact 4
        unit := "billion years"
        obtainedBy := "previous climate model studies with fixed slow rotation"
        conditions := "always slow rotation"
        provenance := "stated in this paper's abstract; attributed in its introduction to cited studies by Yang et al., Way et al., and Way and Del Genio" },
    intake := arXiv_2612_18527_intake }

/-- Claim 1: the strong atmospheric thermal tide generated by a habitable atmosphere pushes the planet into a rapidly rotating regime with weak cloud cover, inducing a runaway greenhouse

Stated over the model's runs: every habitable state ends by thermal-tide spin-up and loss of
cloud cover; every planet entering the habitable state spins up until it enters a runaway
greenhouse; in the habitable state the thermal tide is strong and dominates the other torques
(the paper's test of "strong"); spin-out occurs for all asynchronous solutions. -/
theorem arXiv_2612_18527_claim_1 :
    R47acab92102191d4.value.share = SimRunShare.allRuns ∧
    R750757f0f9c83a59.value.share = SimRunShare.allRuns ∧
    Re2a06708420d9874.value.share = SimRunShare.allRuns ∧
    Ra533931feba35bb7.value.share = SimRunShare.allRuns :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Claim 2: the duration of the habitable state decreases the later it begins, as a brighter Sun requires progressively slower rotation to maintain habitability

Stated as: the habitable duration decreases with recency, and the rotation-period threshold
for habitability rises from its value at the start of the Solar System to the present. -/
theorem arXiv_2612_18527_claim_2 :
    Rcc582f0464b034ef.value.direction = MonotoneSense.decreasing ∧
    R8583c72aedebe4a4.value.amount.surelyBelow R97ceb19a913ead7c.value.amount = true :=
  ⟨rfl, by decide +kernel⟩

/-- Claim 3: The maximum duration is 300 million years if Venus's initial rotation rate was slow and habitability started soon after formation

Stated as: the maximum possible habitable period is 300 million years (also given as about
300), the largest simulated value does not exceed it, it requires an initial rotation period
below 32 days, and that period would have ended 4 Gya.
not stated: soon: the paper gives no criterion for how soon after formation habitability must start. -/
theorem arXiv_2612_18527_claim_3 :
    Rd12985e022116755.value.amount = QualifiedNumber.exact 300 ∧
    Rb51578c3c65ece51.value.amount = QualifiedNumber.about 300 ∧
    R8df2306e96d7b73b.value.amount.surelyAtMost Rd12985e022116755.value.amount = true ∧
    R59acfa22326d02be.value.amount = QualifiedNumber.below 32 ∧
    R039f5747148e77c1.value.amount = QualifiedNumber.exact 4 :=
  ⟨rfl, rfl, by decide +kernel, rfl, rfl⟩

/-- Claim 4: Only planets with initial rotation periods longer than 4 days reached a modern Venus spin state within the age of the Solar System

Stated as: among model planets with initial rotation period shorter than 4 days, none
reached a modern Venus spin state within the age of the Solar System. -/
theorem arXiv_2612_18527_claim_4 :
    R8d08f1344b3479e1.value.selectedRange = some (QualifiedNumber.below 4) ∧
    R8d08f1344b3479e1.value.share = SimRunShare.noRuns ∧
    R9da1ef7876f00be3.value.selectedRange = some (QualifiedNumber.below 4) ∧
    R9da1ef7876f00be3.value.share = SimRunShare.noRuns :=
  ⟨rfl, rfl, rfl, rfl⟩

/-- Claim 5: Our results suggest that if Venus had a habitable state, it was early in its history and short-lived

Stated as: "short-lived" relative to the prior estimate of up to four billion years cited in the
paper (the maximum simulated habitable duration, converted to billion years, is below it); the
maximum-duration habitable period would have ended 4 Gya; and habitable durations decrease with
recency.
not stated: early: the paper gives no criterion for what part of Venus's history counts as early. -/
theorem arXiv_2612_18527_claim_5 :
    (R8df2306e96d7b73b.value.amount.scale (1 / megayearsInGigayear)).surelyBelow
        Rb41c105e998b8966.value.amount = true ∧
    R039f5747148e77c1.value.amount = QualifiedNumber.exact 4 ∧
    Rcc582f0464b034ef.value.direction = MonotoneSense.decreasing :=
  ⟨by decide +kernel, rfl, rfl⟩

end Organum

import Organum.Core

/-!
# W4400582349: words of the claims that the paper gives no test for

Claim 1 ("Diverging from existing criteria, this lemma represents a significant extension of prior findings, laying the groundwork for subsequent investigations."):
not stated: significant: the paper gives no criterion by which an extension of prior findings counts as significant
not stated: Diverging from existing criteria: the paper does not state the existing criteria or compare the lemma with them

Claim 2 ("we derive new, robust conditions that ensure the attainment of synchronization within a predefined time frame."):
not stated: new: the paper gives no comparison with prior conditions
not stated: robust: the paper gives no robustness test (no perturbation or uncertainty analysis)

Claim 3 ("This innovative approach not only enhances our understanding of finite-time synchronization, but also offers practical solutions for its realization in complex systems."):
not stated: innovative: no comparison or criterion for innovation is given
not stated: enhances our understanding: the paper gives no measure of understanding
not stated: practical: no application to a real system and no criterion of practicality is given; only simulations of a model
-/

namespace Organum

/-- how this file came in. -/
def W4400582349_intake : Intake :=
  { source := "sha256:6338e3b4ddb564543a033726a8b864b8e8ff919f6ffda0121e74e8eca3747768", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+09a9bbc78718", submitter := "organum-reader" }

/-- a decimal number as a paper prints it in scientific form: `mantissa × 10^exponent`.
    Differs from a plain `Rat` in keeping the printed mantissa and exponent separately. -/
structure ScientificDecimal where
  mantissa : Rat
  exponent : Int
  deriving Repr

/-- a closed interval of rationals `[lower, upper]`, with the unit of its ends (if stated). -/
structure ClosedRatInterval where
  lower : Rat
  upper : Rat
  unit  : Option String
  deriving Repr

/-- a quantity a paper reports as computed (from a formula or a numerical simulation)
    for a worked example, rather than measured on a physical system. It keeps what the
    quantity is, its value, its unit (none if the paper gives none), how it was obtained,
    the conditions it holds for, and where it comes from. -/
structure ComputedQuantity (α : Type) where
  quantity   : String
  value      : α
  unit       : Option String
  method     : String
  conditions : String
  origin     : String

/-- conditions shared by the records of the paper's second numerical example. -/
private def secondExampleConditions : String :=
  "master and slave fractional-order Degn-Harrison reaction-diffusion systems coupled by the linear controllers of the paper's synchronization theorem, with the parameter values, one-dimensional spatial domain and constant initial conditions of the paper's second numerical example"

/-- Second numerical example: the time interval over which the master-slave
    synchronization was simulated, in the time variable z (unit not stated). -/
def R41f707660e6f3f46 : Record (ComputedQuantity ClosedRatInterval) :=
  { value :=
      { quantity := "time interval of the simulation of the master-slave synchronization"
        value := { lower := (0 : Rat), upper := (5 : Rat), unit := none }
        unit := none
        method := "chosen as the simulation time range"
        conditions := secondExampleConditions
        origin := "this paper" },
    intake := W4400582349_intake }

/-- Second numerical example: value at time zero of the Lyapunov functional
    (half the spatial integral of the squared synchronization errors), as computed. -/
def R6a05449e70bb1cd1 : Record (ComputedQuantity Rat) :=
  { value :=
      { quantity := "Lyapunov functional of the synchronization errors at time zero"
        value := (12.5 : Rat)
        unit := none
        method := "computed by the authors; computation not described"
        conditions := secondExampleConditions
        origin := "this paper" },
    intake := W4400582349_intake }

/-- Second numerical example: estimated synchronization (settling) time, obtained by
    evaluating the paper's settling-time formula of its synchronization theorem. -/
def R20a14bc1fe38082e : Record (ComputedQuantity Rat) :=
  { value :=
      { quantity := "estimated synchronization time of the master-slave systems"
        value := (4.9937 : Rat)
        unit := some "s"
        method := "evaluated from the paper's settling-time formula with the example's parameter values"
        conditions := secondExampleConditions
        origin := "this paper" },
    intake := W4400582349_intake }

/-- Second numerical example: value of the synchronization Lyapunov functional at the
    estimated synchronization time, reported as approximately equal to its value at the
    end of the simulated interval, obtained from the finite difference simulation. -/
def R39277a1bf726517c : Record (ComputedQuantity (Rat × ScientificDecimal)) :=
  { value :=
      { quantity := "Lyapunov functional of the synchronization errors, paired with the time at which it is evaluated"
        value := ((4.9937 : Rat), { mantissa := (4.6605 : Rat), exponent := -6 })
        unit := none
        method := "finite difference numerical simulation"
        conditions := secondExampleConditions
        origin := "this paper" },
    intake := W4400582349_intake }

end Organum

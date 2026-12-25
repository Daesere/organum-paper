import PaperClaims
/-! Haiku on treatment plans, with and without Organum. The same two claims as LoopTests.HaikuClaim. A side claim about this one model. -/
namespace Organum.PlanTests
open PaperClaims

/-- how one way of answering a question ended. -/
inductive Outcome where
  | right | wrong | none
  deriving DecidableEq, Repr

/-- one question, answered by the same model without Lean and through Organum, with three replies each at most. -/
structure Compared where
  id      : String
  alone   : Outcome
  organum : Outcome
  deriving DecidableEq, Repr

/-- the planned size: 30 different questions. -/
def FitsCompared (d : List Compared) : Prop := d.length = 30 ∧ (d.map (·.id)).Nodup
instance (d : List Compared) : Decidable (FitsCompared d) := by unfold FitsCompared; infer_instance

/-- LEVEL: right, wrong and no answer, alone and then through Organum. -/
def LevelCompared (d : List Compared) (a b c x y z : Nat) : Prop :=
  d.countP (·.alone == .right) = a ∧ d.countP (·.alone == .wrong) = b ∧ d.countP (·.alone == .none) = c ∧
  d.countP (·.organum == .right) = x ∧ d.countP (·.organum == .wrong) = y ∧ d.countP (·.organum == .none) = z
instance (d : List Compared) (a b c x y z : Nat) : Decidable (LevelCompared d a b c x y z) := by unfold LevelCompared; infer_instance

/-- CAN FAIL: the model gives fewer wrong answers through Organum. The gate lets no wrong answer through, so this asks
    whether the model alone is wrong often enough for that to matter. -/
def FewerWrong (d : List Compared) : Prop :=
  MoreThanChance (d.countP (fun c => c.alone == .wrong && c.organum != .wrong)) (d.countP (fun c => c.organum == .wrong && c.alone != .wrong))
instance (d : List Compared) : Decidable (FewerWrong d) := by unfold FewerWrong; infer_instance

/-- CAN FAIL, and the harder one: it also gives more right answers, so it does not just stay silent. -/
def MoreRight (d : List Compared) : Prop :=
  MoreThanChance (d.countP (fun c => c.organum == .right && c.alone != .right)) (d.countP (fun c => c.alone == .right && c.organum != .right))
instance (d : List Compared) : Decidable (MoreRight d) := by unfold MoreRight; infer_instance

private def made (a o : Outcome) (n := 30) : List Compared := (List.range n).map (fun i => ⟨s!"q{i}", a, o⟩)
theorem both_can_hold : FewerWrong (made .wrong .right) ∧ MoreRight (made .wrong .right) := by decide +kernel
/-- a system that only stays silent gives fewer wrong answers, but no more right ones. -/
theorem silence_is_not_enough : FewerWrong (made .wrong .none) ∧ ¬ MoreRight (made .wrong .none) := by decide +kernel
theorem both_can_fail : ¬ FewerWrong (made .right .right) ∧ ¬ MoreRight (made .right .right) := by decide +kernel
end Organum.PlanTests

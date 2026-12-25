import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EB03. -/
namespace Organum.LoopTests.EB03.Earlier
/-- If a drug name does not occur in a list of arms, filtering that list for the drug gives nothing. -/
theorem filter_drug_nil (l : List Arm) (d : String) (P : Arm → Bool)
    (h : d ∉ l.map (·.drug)) :
    l.filter (fun a => a.drug == d && a.counts && P a) = [] := by
  induction l with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, List.mem_cons, not_or] at h
    have hx : (x.drug == d) = false := by
      cases hb : (x.drug == d)
      · rfl
      · exact absurd (eq_of_beq hb).symm h.1
    rw [List.filter_cons_of_neg (by simp [hx])]
    exact ih h.2

/-- A name that is not the drug of any row of the table has in no trial a counted arm. -/
theorem trials_zero_of_not_mem (P : Arm → Bool) (d : String)
    (h : d ∉ table.map (·.drug)) : trials P d = 0 := by
  unfold trials arms
  rw [filter_drug_nil table d P h]
  rfl

/-- For every drug of the table with at least two trials, tirzepatide's share is no larger. -/
theorem key_check : ∀ e ∈ table.map (·.drug),
    2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) e →
    harmed (fun a => a.noMoreHarm && !a.placebo) "tirzepatide" * atRisk (fun a => a.noMoreHarm && !a.placebo) e ≤ harmed (fun a => a.noMoreHarm && !a.placebo) e * atRisk (fun a => a.noMoreHarm && !a.placebo) "tirzepatide" := by
  decide +kernel

theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  refine ⟨by decide +kernel, ?_⟩
  intro e he
  by_cases hm : e ∈ table.map (·.drug)
  · exact key_check e hm he
  · exfalso
    have h0 := trials_zero_of_not_mem (fun a => a.noMoreHarm && !a.placebo) e hm
    omega

end Organum.LoopTests.EB03.Earlier

/-- the answer to EB03, as the challenge states it. -/
theorem Organum.LoopTests.EB03.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EB03.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.EB03.Earlier.claim

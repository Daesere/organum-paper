import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EB04. -/
namespace Organum.LoopTests.EB04.Earlier
/-- A drug name that does not occur in the table has no arms, whatever the condition P. -/
theorem arms_nil (P : Arm → Bool) (e : String) (h : e ∉ table.map (·.drug)) :
    arms P e = [] := by
  unfold arms
  rw [List.filter_eq_nil_iff]
  intro a ha hp
  apply h
  rw [List.mem_map]
  refine ⟨a, ha, ?_⟩
  have h1 : (a.drug == e) = true := by
    revert hp
    cases h' : (a.drug == e) <;> simp
  exact beq_iff_eq.mp h1

/-- A drug name that does not occur in the table is in no trials, whatever the condition P. -/
theorem trials_nil (P : Arm → Bool) (e : String) (h : e ∉ table.map (·.drug)) :
    trials P e = 0 := by
  unfold trials
  rw [arms_nil P e h]
  rfl

/-- Finite check: among the drugs of the table, linagliptin has the lowest share for the question's condition. -/
theorem all_drugs : ∀ e ∈ table.map (·.drug), e ≠ "insulin efsitora alfa" →
    2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) e →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" * atRisk (fun a => a.noMoreHarm && a.atLeast 100) e
      ≤ harmed (fun a => a.noMoreHarm && a.atLeast 100) e * atRisk (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" := by
  decide +kernel

theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h2
  by_cases hm : e ∈ table.map (·.drug)
  · exact all_drugs e hm he h2
  · have h0 := trials_nil (fun a => a.noMoreHarm && a.atLeast 100) e hm
    omega

end Organum.LoopTests.EB04.Earlier

/-- the answer to EB04, as the challenge states it. -/
theorem Organum.LoopTests.EB04.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EB04.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.EB04.Earlier.claim

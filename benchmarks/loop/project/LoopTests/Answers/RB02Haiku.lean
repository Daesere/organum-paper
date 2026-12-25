import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RB02. -/
namespace Organum.LoopTests.RB02.Haiku
/-- an arm counted for drug e has drug e. -/
theorem arm_drug (P : Arm → Bool) (e : String) (a : Arm) (h : a ∈ arms P e) : a.drug = e := by
  unfold arms at h
  have hf := (List.mem_filter.mp h).2
  simp only [Bool.and_eq_true, beq_iff_eq] at hf
  exact hf.1.1

/-- an arm counted for drug e is a row of the table. -/
theorem arm_table (P : Arm → Bool) (e : String) (a : Arm) (h : a ∈ arms P e) : a ∈ table := by
  unfold arms at h
  exact (List.mem_filter.mp h).1

/-- a drug with at least 3 trials under P has a counted arm, so it is a drug name in the table. -/
theorem drug_mem (P : Arm → Bool) (e : String) (h : 3 ≤ trials P e) :
    e ∈ table.map (fun a => a.drug) := by
  have hne : arms P e ≠ [] := by
    intro hnil
    unfold trials at h
    rw [hnil] at h
    exact absurd h (by decide)
  obtain ⟨a, ha⟩ : ∃ a, a ∈ arms P e := by
    cases hl : arms P e with
    | nil => exact absurd hl hne
    | cons b rest => exact ⟨b, by simp [hl]⟩
  exact List.mem_map.mpr ⟨a, arm_table P e a ha, arm_drug P e a ha⟩

/-- linagliptin meets the question: at least 3 trials, and its pooled share of serious events
is no larger than that of any other drug (other than tirzepatide) with at least 3 trials. -/
theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  unfold Q
  refine ⟨by decide, by decide +kernel, ?_⟩
  intro e hne hEe
  have hmem := drug_mem (fun a => a.noMoreHarm && a.atLeast 100) e hEe
  have key : ∀ d ∈ table.map (fun a => a.drug),
      d ≠ "tirzepatide" →
      3 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) d →
      harmed (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" *
          atRisk (fun a => a.noMoreHarm && a.atLeast 100) d ≤
        harmed (fun a => a.noMoreHarm && a.atLeast 100) d *
          atRisk (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" := by
    decide +kernel
  exact key e hmem hne hEe

end Organum.LoopTests.RB02.Haiku

/-- the answer to RB02, as the challenge states it. -/
theorem Organum.LoopTests.RB02.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RB02.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.RB02.Haiku.claim

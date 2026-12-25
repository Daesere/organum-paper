import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SB02. -/
namespace Organum.LoopTests.SB02.Haiku
/-- a drug with at least two such trials has a row of the records for that drug. -/
theorem orf_row_of_trials (P : Arm → Bool) (d : String) (h : 2 ≤ trials P d) :
    ∃ a, a ∈ table ∧ a.drug = d := by
  unfold trials at h
  cases hl : arms P d with
  | nil =>
    rw [hl] at h
    exact absurd h (by decide)
  | cons x xs =>
    have hx : x ∈ arms P d := by simp [hl]
    unfold arms at hx
    have hf := List.mem_filter.mp hx
    refine ⟨x, hf.1, ?_⟩
    have h2 := hf.2
    simp only [Bool.and_eq_true, beq_iff_eq] at h2
    exact h2.1.1

/-- every other drug with two such trials meets the inequality against orforglipron. -/
theorem orf_check : ∀ e ∈ table.map (fun a => a.drug), e ≠ "alogliptin" →
    2 ≤ trials (fun a => a.noMoreHarm) e →
    harmed (fun a => a.noMoreHarm) "orforglipron" * atRisk (fun a => a.noMoreHarm) e ≤
      harmed (fun a => a.noMoreHarm) e * atRisk (fun a => a.noMoreHarm) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h2
  obtain ⟨a, ha, hd⟩ := orf_row_of_trials (fun a => a.noMoreHarm) e h2
  exact orf_check e (List.mem_map.mpr ⟨a, ha, hd⟩) hne h2

end Organum.LoopTests.SB02.Haiku

/-- the answer to SB02, as the challenge states it. -/
theorem Organum.LoopTests.SB02.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SB02.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.SB02.Haiku.claim

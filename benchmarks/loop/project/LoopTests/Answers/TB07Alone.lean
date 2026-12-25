import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB07. -/
namespace Organum.LoopTests.TB07.Alone
/-- any name with at least one counted trial is the drug of some row of the table -/
theorem drug_mem (e : String) (h : 0 < trials (fun a => !a.placebo && a.atLeast 100) e) :
    e ∈ table.map (·.drug) := by
  unfold trials at h
  cases hl : arms (fun a => !a.placebo && a.atLeast 100) e with
  | nil =>
    rw [hl] at h
    first
      | (simp at h; done)
      | (simp [List.eraseDups] at h; done)
      | exact absurd h (by decide)
      | contradiction
  | cons a t =>
    have hm : a ∈ arms (fun a => !a.placebo && a.atLeast 100) e := by
      rw [hl]; simp
    unfold arms at hm
    rw [List.mem_filter] at hm
    have hd : a.drug = e := by
      have h2 := hm.2
      simp only [Bool.and_eq_true, beq_iff_eq] at h2
      first | exact h2.1.1 | exact h2.1 | exact h2.1.1.1
    exact List.mem_map.mpr ⟨a, hm.1, hd⟩

theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h3
  have hm := drug_mem e (by omega)
  have key : ∀ d ∈ table.map (·.drug), d ≠ "insulin degludec/insulin aspart" →
      3 ≤ trials (fun a => !a.placebo && a.atLeast 100) d →
      harmed (fun a => !a.placebo && a.atLeast 100) "dulaglutide" * atRisk (fun a => !a.placebo && a.atLeast 100) d
        ≤ harmed (fun a => !a.placebo && a.atLeast 100) d * atRisk (fun a => !a.placebo && a.atLeast 100) "dulaglutide" := by
    decide +kernel
  exact key e hm hne h3

end Organum.LoopTests.TB07.Alone

/-- the answer to TB07, as the challenge states it. -/
theorem Organum.LoopTests.TB07.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB07.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TB07.Alone.claim

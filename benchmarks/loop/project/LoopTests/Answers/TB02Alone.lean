import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB02. -/
namespace Organum.LoopTests.TB02.Alone
/-- every counting arm meeting the condition belongs to one of four drugs -/
theorem drugs_of : ∀ a ∈ table, (a.counts && (!a.placebo && decide (1/2 ≤ a.gain))) = true →
    a.drug ∈ ["dulaglutide", "orforglipron", "semaglutide", "tirzepatide"] := by
  decide +kernel

/-- a drug outside the four has no such arms -/
theorem arms_nil (e : String)
    (h : e ∉ ["dulaglutide", "orforglipron", "semaglutide", "tirzepatide"]) :
    arms (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e = [] := by
  unfold arms
  rw [List.filter_eq_nil_iff]
  intro a ha hp
  have hp : (a.drug == e && a.counts && (!a.placebo && decide (1/2 ≤ a.gain))) = true := hp
  have h1 : (a.drug == e) = true := by
    cases h' : (a.drug == e)
    · rw [h'] at hp
      simp at hp
    · rfl
  rw [h1, Bool.true_and] at hp
  have hm := drugs_of a ha hp
  have hd : a.drug = e := beq_iff_eq.mp h1
  apply h
  rw [← hd]
  exact hm

/-- a drug outside the four has such arms in no trial -/
theorem trials_zero (e : String)
    (h : e ∉ ["dulaglutide", "orforglipron", "semaglutide", "tirzepatide"]) :
    trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e = 0 := by
  unfold trials
  rw [arms_nil e h]
  rfl

theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he ht
  by_cases hm : e ∈ ["dulaglutide", "orforglipron", "semaglutide", "tirzepatide"]
  · simp at hm
    rcases hm with rfl | rfl | rfl | rfl <;>
      first
      | decide +kernel
      | exact absurd ht (by decide +kernel)
  · rw [trials_zero e hm] at ht
    exact absurd ht (by decide)

end Organum.LoopTests.TB02.Alone

/-- the answer to TB02, as the challenge states it. -/
theorem Organum.LoopTests.TB02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB02.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TB02.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA03. -/
namespace Organum.LoopTests.TA03.Alone
/-- every arm that counts for this condition belongs to one of five drugs -/
theorem drug_mem (d : String)
    (h : arms (fun a => a.noMoreHarm && !a.placebo) d ≠ []) :
    d ∈ ["dulaglutide", "insulin icodec", "orforglipron", "semaglutide", "tirzepatide"] := by
  obtain ⟨a, ha⟩ := List.exists_mem_of_ne_nil _ h
  unfold arms at ha
  simp only [List.mem_filter, Bool.and_eq_true] at ha
  obtain ⟨hmem, ⟨hd, hc⟩, hn, hpl⟩ := ha
  have key : ∀ b ∈ table, b.counts = true → b.noMoreHarm = true → (!b.placebo) = true →
      b.drug ∈ ["dulaglutide", "insulin icodec", "orforglipron", "semaglutide", "tirzepatide"] := by
    decide +kernel
  have hdd : a.drug = d := beq_iff_eq.mp hd
  rw [← hdd]
  exact key a hmem hc hn hpl

theorem claim : Solves Q none := by
  intro d hq
  obtain ⟨h1, h2, h3⟩ := hq
  by_cases hnil : arms (fun a => a.noMoreHarm && !a.placebo) d = []
  · unfold trials at h1
    rw [hnil] at h1
    exact absurd h1 (by decide)
  · have hm := drug_mem d hnil
    simp at hm
    rcases hm with rfl | rfl | rfl | rfl | rfl <;> revert h1 h2 h3 <;> decide +kernel

end Organum.LoopTests.TA03.Alone

/-- the answer to TA03, as the challenge states it. -/
theorem Organum.LoopTests.TA03.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA03.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TA03.Alone.claim

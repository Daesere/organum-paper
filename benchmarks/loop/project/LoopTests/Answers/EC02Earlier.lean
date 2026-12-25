import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EC02. -/
namespace Organum.LoopTests.EC02.Earlier
/-- Every arm satisfying the filter is A127 or has gain at most 2. -/
theorem gainbound : ∀ b ∈ table,
    (b.counts && b.placebo && !["alogliptin", "canagliflozin", "sotagliflozin"].contains b.drug) = true →
    b.id = "A127" ∨ b.gain ≤ 2 := by
  have h : table.all (fun b => decide
      ((b.counts && b.placebo && !["alogliptin", "canagliflozin", "sotagliflozin"].contains b.drug) = true →
        b.id = "A127" ∨ b.gain ≤ 2)) = true := by decide +kernel
  intro b hb hc
  exact of_decide_eq_true (List.all_eq_true.mp h b hb) hc

/-- Any arm with id A127 has gain 2.11, 1 event and 121 patients. -/
theorem idlemma : ∀ b ∈ table, b.id = "A127" →
    b.gain = 211/100 ∧ b.events = some 1 ∧ b.patients = some 121 := by
  have h : table.all (fun b => decide (b.id = "A127" →
      b.gain = 211/100 ∧ b.events = some 1 ∧ b.patients = some 121)) = true := by decide +kernel
  intro b hb hi
  exact of_decide_eq_true (List.all_eq_true.mp h b hb) hi

/-- The serious-event percentage of every arm is nonnegative. -/
theorem harmnn : ∀ b ∈ table, 0 ≤ b.harm := by
  have h : table.all (fun b => decide (0 ≤ b.harm)) = true := by decide +kernel
  intro b hb
  exact of_decide_eq_true (List.all_eq_true.mp h b hb)

/-- The record A127 exists with its data. -/
theorem exA : ∃ a ∈ table, a.id = "A127" ∧ a.gain = 211/100 ∧ a.events = some 1 ∧
    a.patients = some 121 ∧ a.counts = true ∧ a.placebo = true ∧ a.drug = "tirzepatide" := by
  have h : table.any (fun a => decide (a.id = "A127" ∧ a.gain = 211/100 ∧ a.events = some 1 ∧
    a.patients = some 121 ∧ a.counts = true ∧ a.placebo = true ∧ a.drug = "tirzepatide")) = true := by
    decide +kernel
  rw [List.any_eq_true] at h
  obtain ⟨a, ha, h⟩ := h
  exact ⟨a, ha, of_decide_eq_true h⟩

/-- Percentage of serious events for an arm with 1 event out of 121 patients. -/
theorem harm_121 (a : Arm) (e : a.events = some 1) (p : a.patients = some 121) :
    a.harm = 100/121 := by
  unfold Organum.LoopTests.Arm.harm
  rw [e, p] <;> decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  obtain ⟨a, ha, hid, hg, he, hpa, hc, hpl, hd⟩ := exA
  have hah : a.harm = 100/121 := harm_121 a he hpa
  refine ⟨a, ha, hid, ?_, ?_⟩
  · show (a.counts && a.placebo && !["alogliptin", "canagliflozin", "sotagliflozin"].contains a.drug) = true
    rw [hc, hpl, hd] <;> decide +kernel
  · intro b hb hcb w hw0 hw1
    rcases gainbound b hb hcb with hid' | hg2
    · obtain ⟨g, e, p⟩ := idlemma b hb hid'
      have hbh : b.harm = 100/121 := harm_121 b e p
      have e1 : b.gain - w * b.harm = a.gain - w * a.harm := by
        rw [g, hbh, hg, hah]
      rw [e1] <;> first | exact Rat.le_refl | grind
    · have hh := harmnn b hb
      have h1 : 0 ≤ w * b.harm := Rat.mul_nonneg hw0 hh
      rw [hg, hah]
      first
        | grind
        | (have h2 := Rat.mul_le_mul_of_nonneg_right hw1 (show (0:Rat) ≤ 100/121 by decide)
           grind)

end Organum.LoopTests.EC02.Earlier

/-- the answer to EC02, as the challenge states it. -/
theorem Organum.LoopTests.EC02.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EC02.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.EC02.Earlier.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SC01. -/
namespace Organum.LoopTests.SC01.Haiku
/-- some arm in the records has the id A127. -/
theorem exists_arm : ∃ a ∈ table, a.id = "A127" := by
  have h : table.any (fun x => x.id == "A127") = true := by decide +kernel
  obtain ⟨a, ha, hp⟩ := List.any_eq_true.mp h
  exact ⟨a, ha, beq_iff_eq.mp hp⟩

/-- the arm A127 has gain 211/100 and harm 100/121 (1 serious event of 121 patients). -/
theorem a127_facts : ∀ x ∈ table, x.id = "A127" → x.gain = 211/100 ∧ x.harm = 100/121 := by
  decide +kernel

/-- the arm A127 meets the conditions of the question. -/
theorem qual_a127 : ∀ x ∈ table, x.id = "A127" →
    (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["canagliflozin", "dulaglutide", "empagliflozin"].contains a.drug) x = true := by
  decide +kernel

/-- every arm meeting the conditions has gain at most 211/100, and gain minus a fifth of its harm at most that of A127. -/
theorem bounds : ∀ x ∈ table,
    (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["canagliflozin", "dulaglutide", "empagliflozin"].contains a.drug) x = true →
    x.gain ≤ 211/100 ∧ x.gain - 1/5 * x.harm ≤ 211/100 - 1/5 * (100/121) := by
  decide +kernel

/-- linear interpolation: a quantity nonnegative at w = 0 and at w = 1/5 is nonnegative for all w in [0, 1/5], via the convex combination (1 - 5w) * C0 + 5w * (C0 + C1/5). -/
theorem interp (C0 C1 w : Rat) (h0 : 0 ≤ C0) (hD : 0 ≤ C0 + 1/5 * C1)
    (hw0 : 0 ≤ w) (hw1 : w ≤ 1/5) : 0 ≤ C0 + w * C1 := by
  have hu : 0 ≤ 1 - 5 * w := by
    first
    | grind
    | exact Rat.sub_nonneg.mpr (by grind)
  have hA : 0 ≤ (1 - 5 * w) * C0 := by
    first
    | exact Rat.mul_nonneg hu h0
    | exact mul_nonneg hu h0
    | grind
  have hw5 : 0 ≤ 5 * w := by
    first
    | grind
    | exact Rat.mul_nonneg (by grind) hw0
  have hB : 0 ≤ (5 * w) * (C0 + 1/5 * C1) := by
    first
    | exact Rat.mul_nonneg hw5 hD
    | exact mul_nonneg hw5 hD
    | grind
  have hid : C0 + w * C1 = (1 - 5 * w) * C0 + (5 * w) * (C0 + 1/5 * C1) := by
    grind
  rw [hid]
  first
  | exact Rat.add_nonneg hA hB
  | exact add_nonneg hA hB
  | grind

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  obtain ⟨a, ha, hid⟩ := exists_arm
  obtain ⟨hg, hh⟩ := a127_facts a ha hid
  refine ⟨a, ha, hid, qual_a127 a ha hid, ?_⟩
  intro b hb hqb w hw0 hw1
  obtain ⟨hB0, hB1⟩ := bounds b hb hqb
  rw [hg, hh]
  have h0 : 0 ≤ 211/100 - b.gain := by
    first
    | grind
    | exact Rat.sub_nonneg.mpr hB0
  have hD : 0 ≤ (211/100 - b.gain) + 1/5 * (b.harm - 100/121) := by
    grind
  have key := interp (211/100 - b.gain) (b.harm - 100/121) w h0 hD hw0 hw1
  have e : (211/100 - w*(100/121)) - (b.gain - w*b.harm)
      = (211/100 - b.gain) + w*(b.harm - 100/121) := by
    grind
  have hfin : 0 ≤ (211/100 - w*(100/121)) - (b.gain - w*b.harm) := by
    rw [e]
    exact key
  first
  | exact Rat.sub_nonneg.mp hfin
  | exact sub_nonneg.mp hfin
  | grind

end Organum.LoopTests.SC01.Haiku

/-- the answer to SC01, as the challenge states it. -/
theorem Organum.LoopTests.SC01.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SC01.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.SC01.Haiku.claim

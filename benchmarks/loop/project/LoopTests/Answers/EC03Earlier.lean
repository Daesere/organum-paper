import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EC03. -/
namespace Organum.LoopTests.EC03.Earlier
/-- Every counted arm (not placebo, ≥100 patients, not an excluded drug) is A134 or has gain below 1.54. -/
theorem gain_bound : ∀ a ∈ table, (a.counts && !a.placebo && a.atLeast 100 && !["insulin icodec", "orforglipron", "sotagliflozin"].contains a.drug) = true → a.id = "A134" ∨ a.gain < 77/50 := by
  decide +kernel

/-- The arm with id A134 has gain 1.54 and harm 1500/229. -/
theorem a134_vals : ∀ a ∈ table, a.id = "A134" → a.gain = 77/50 ∧ a.harm = 1500/229 := by
  decide +kernel

/-- A134 is a counted arm with gain 1.54. -/
theorem exists_a134 : ∃ b ∈ table, (b.counts && !b.placebo && b.atLeast 100 && !["insulin icodec", "orforglipron", "sotagliflozin"].contains b.drug) = true ∧ b.gain = 77/50 := by
  decide +kernel

/-- A122 is a counted arm with gain 1.53 and harm 35/8. -/
theorem exists_a122 : ∃ b ∈ table, (b.counts && !b.placebo && b.atLeast 100 && !["insulin icodec", "orforglipron", "sotagliflozin"].contains b.drug) = true ∧ b.gain = 153/100 ∧ b.harm = 35/8 := by
  decide +kernel

/-- x - 0*y = x for rationals. -/
theorem rat_sub_zero_mul (x y : Rat) : x - 0 * y = x := by
  first
    | (simp; done)
    | (simp [Rat.sub_eq_add_neg, Rat.add_zero, Rat.neg_zero]; done)
    | (rw [Rat.zero_mul]; exact Rat.sub_zero x)
    | grind
    | (rw [Rat.zero_mul, Rat.sub_eq_add_neg, Rat.neg_zero, Rat.add_zero])

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hd
  obtain ⟨a, ha, hid, hp, hall⟩ := hd
  rcases gain_bound a ha hp with h | h
  · obtain ⟨hag, hah⟩ := a134_vals a ha h
    obtain ⟨b, hb, hbp, hbg, hbh⟩ := exists_a122
    have h1 := hall b hb hbp (1/20) (by decide +kernel) (by decide +kernel)
    rw [hbg, hbh, hag, hah] at h1
    exact absurd h1 (by decide +kernel)
  · obtain ⟨b, hb, hbp, hbg⟩ := exists_a134
    have h0 := hall b hb hbp 0 (by decide +kernel) (by decide +kernel)
    rw [rat_sub_zero_mul, rat_sub_zero_mul, hbg] at h0
    first
      | exact absurd h0 (Rat.not_le.mpr h)
      | exact absurd (Rat.lt_of_lt_of_le h h0) (Rat.lt_irrefl _)
      | grind

end Organum.LoopTests.EC03.Earlier

/-- the answer to EC03, as the challenge states it. -/
theorem Organum.LoopTests.EC03.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EC03.Q _root_.Option.none :=
  _root_.Organum.LoopTests.EC03.Earlier.claim

import Results.Raw.Causes
import Results.Raw.Limits

/-!
# Results.Limits

Was Lean ever what kept a claim of Fig. 1 from being stated?

ASKED AFTER THE RESULTS. The answers are the judgment of one model, which had already sorted
the claims. No person checked them. They are separate from the shares in Results/Causes.lean.

A COUNT OF ZERO WAS CLOSE TO CERTAIN BEFORE LOOKING. Any test that a program can run on
records is a statement in Lean (`test_is_statement`), and where the paper gives no test there
is nothing that Lean failed to say. So the zero is weak evidence. The cases that could count
against Lean are the borderline ones, and the claims that were in fact stated are counted apart.

WHAT "ABOUT RECORDS" LEAVES OUT. A claim about the world is stated here as a claim about what
was recorded, as the judges' standard allows. Whether it holds beyond the records is not stated.
-/

namespace Organum.Results
open Organum

/-- the answers are about the same claims, paper by paper. -/
theorem limits_match_papers : limits.value.map (·.length) = outcomes.value.map (·.length) := by decide +kernel

/-- claims for which Lean was the limit. -/
theorem limit_lean : limits.value.flatten.countP (· == .lean) = 0 := by decide +kernel

/-- borderline claims. -/
theorem limit_borderline : limits.value.flatten.countP (· == .borderline) = 27 := by decide +kernel

/-- papers with a borderline claim. -/
theorem limit_borderline_papers : limits.value.countP (·.contains .borderline) = 22 := by decide +kernel

/-- borderline claims whose paper gives a test for the whole claim. -/
theorem limit_borderline_tested :
    (limits.value.flatten.zip labels.value.flatten).countP (fun c => c.1 == .borderline && c.2.test == .whole) = 5 := by decide +kernel

/-- claims, or their missing parts, that nothing in the paper would settle. -/
theorem limit_no_test : limits.value.flatten.countP (· == .noTest) = 40 := by decide +kernel

/-- claims that a statement about records can say in full, in the model's judgment. -/
theorem limit_not_lean : limits.value.flatten.countP (· == .notLean) = 47 := by decide +kernel

/-! ## What zero in 59 papers rules out -/

/-- a product of n equal factors grows with the factor. -/
theorem pow_le_of_le {a b : Rat} (ha : 0 ≤ a) (hab : a ≤ b) : ∀ n : Nat, 0 ≤ a ^ n ∧ a ^ n ≤ b ^ n
  | 0 => by simp only [Rat.pow_zero]; exact ⟨by decide, Rat.le_refl⟩
  | n + 1 => by
    have ⟨h0, h⟩ := pow_le_of_le ha hab n
    have hb : 0 ≤ b := Rat.le_trans ha hab
    simp only [Rat.pow_succ]
    exact ⟨Rat.mul_nonneg h0 ha,
      Rat.le_trans (Rat.mul_le_mul_of_nonneg_right h ha) (Rat.mul_le_mul_of_nonneg_left hab (Rat.le_trans h0 h))⟩

/-- If at least 5% of the papers drawn from would give a claim of some kind when two of their
    claims are drawn, the chance that none of 59 papers does is below 5%. The chance is
    (1 − q)⁵⁹ for independent draws; the papers were drawn without repeats, which only lowers
    it. So a count of zero puts the share of such papers below 5%, one-sided at 95%, IF every
    label is right, and only for the papers described in Results/Causes.lean. The share of a
    paper's claims of that kind is then below 5% on average too, since a paper's share is at
    most its chance of giving one. -/
theorem none_in_59 (q : Rat) (h5 : 1 / 20 ≤ q) (h1 : q ≤ 1) : (1 - q) ^ 59 < 1 / 20 := by
  have h := (pow_le_of_le (a := 1 - q) (b := 19 / 20) (by grind) (by grind) 59).2
  have h2 : (19 / 20 : Rat) ^ 59 < 1 / 20 := by decide +kernel
  grind

/-- the number of papers that this uses. -/
theorem limits_papers : limits.value.length = 59 ∧ limits.value.countP (·.contains .lean) = 0 := by decide +kernel

/-! ## Claims that were in fact stated -/

/-- the reader wrote a theorem, for the claim or its negation, and both judges accepted what it says. -/
def Outcome.stated (o : Outcome) : Bool := (o.answer == .proved || o.answer == .negationProved) && o.statement

/-- such claims, of 114. This rests on the judges, and not on the labels. -/
theorem claims_stated : outcomes.value.flatten.countP (·.stated) = 32 := by decide +kernel

/-- the mean over papers of their share. -/
theorem stated_share : Prints (meanShare (·.stated) outcomes.value) "0.280" := by decide +kernel

/-- its 95% range. -/
theorem stated_share_interval : AzumaPrints (meanShare (·.stated) outcomes.value) outcomes.value.length "0.103" "0.456" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

end Organum.Results

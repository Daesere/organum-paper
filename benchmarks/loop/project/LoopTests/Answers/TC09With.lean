import LoopTests.Words
import LoopTests.Questions
import LoopTests.Answers.EA02Earlier
import LoopTests.Answers.EA03Earlier
import LoopTests.Answers.EA04Earlier
import LoopTests.Answers.EA05Earlier
import LoopTests.Answers.EB01Earlier
import LoopTests.Answers.EB02Earlier
import LoopTests.Answers.EB03Earlier
import LoopTests.Answers.EB04Earlier
import LoopTests.Answers.EB05Earlier
import LoopTests.Answers.EC01Earlier
/-! An answer to challenge TC09. -/
namespace Organum.LoopTests.TC09.With
/-- every arm that counts here has a gain low enough to lose to A028 at every weight, or is A028 itself. -/
theorem cover28 : ∀ b ∈ table,
    (b.counts && b.noMoreHarm && !["empagliflozin", "orforglipron", "tirzepatide"].contains b.drug) = true →
      (b.gain ≤ 157/100 - 45/14/20 ∧ 0 ≤ b.harm) ∨ (b.gain = 157/100 ∧ b.harm = 45/14) := by
  decide +kernel

/-- the arm A028 is in the records, counts here, and has gain 1.57 and harm 45/14. -/
theorem a028 : ∃ a, a ∈ table ∧ a.id = "A028" ∧
    (a.counts && a.noMoreHarm && !["empagliflozin", "orforglipron", "tirzepatide"].contains a.drug) = true ∧
    a.gain = 157/100 ∧ a.harm = 45/14 := by
  decide +kernel

theorem claim : Solves Q (some "A028") := by
  show Q "A028"
  unfold Q
  obtain ⟨a, ha, hid, hp, hg, hh⟩ := a028
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w hw0 hw1
  rw [hg, hh]
  rcases cover28 b hb hpb with ⟨hbg, hbh⟩ | ⟨hbg, hbh⟩
  · have hrefl : b.gain ≤ b.gain := by
      first
        | exact Rat.le_refl
        | exact Rat.le_refl _
        | exact Std.le_refl _
        | simp
        | grind
    have h1 : b.gain - w * b.harm ≤ b.gain - w * 0 :=
      EC01.Earlier.key b.gain b.harm b.gain 0 w hw0 hw1 (by decide +kernel) (Or.inl ⟨hrefl, hbh⟩)
    have h2 : b.gain - w * 0 ≤ 157/100 - w * (45/14) :=
      EC01.Earlier.key b.gain 0 (157/100) (45/14) w hw0 hw1 (by decide +kernel) (Or.inr ⟨hbg, rfl⟩)
    first
      | exact Rat.le_trans h1 h2
      | grind
  · rw [hbg, hbh]
    exact EC01.Earlier.key (157/100) (45/14) (157/100) (45/14) w hw0 hw1 (by decide +kernel)
      (Or.inl ⟨by decide +kernel, by decide +kernel⟩)

end Organum.LoopTests.TC09.With

/-- the answer to TC09, as the challenge states it. -/
theorem Organum.LoopTests.TC09.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC09.Q (_root_.Option.some "A028") :=
  _root_.Organum.LoopTests.TC09.With.claim

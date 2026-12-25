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
/-! An answer to challenge TC01. -/
namespace Organum.LoopTests.TC01.With
/-- every arm that qualifies either has gain at most 1.48 and harm at least 100/56, or gain at most 1.48 - (100/56)/20 and nonnegative harm -/
theorem cover67 : ∀ b ∈ table,
    (b.counts && b.placebo && decide (1/2 ≤ b.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains b.drug) = true →
    (b.gain ≤ (148/100 : Rat) ∧ (100/56 : Rat) ≤ b.harm) ∨
    (b.gain ≤ (148/100 : Rat) - (100/56 : Rat) / 20 ∧ (0 : Rat) ≤ b.harm) := by
  decide +kernel

/-- the arm A067 is in the table, qualifies, has gain 1.48 and harm 100/56 -/
theorem a067 : ∃ a ∈ table, a.id = "A067" ∧
    (a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) = true ∧
    a.gain = (148/100 : Rat) ∧ a.harm = (100/56 : Rat) := by
  decide +kernel

theorem claim : Solves Q (some "A067") := by
  obtain ⟨a, ha, hid, hc, hg, hh⟩ := a067
  refine ⟨a, ha, hid, hc, ?_⟩
  intro b hb hcb w hw0 hw1
  rw [hg, hh]
  rcases cover67 b hb hcb with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · exact EC01.Earlier.key b.gain b.harm (148/100) (100/56) w hw0 hw1 (by decide +kernel) (Or.inl ⟨h1, h2⟩)
  · have k1 := EC01.Earlier.key b.gain b.harm ((148/100 : Rat) - (100/56 : Rat) / 20) 0 w hw0 hw1
      (by decide +kernel) (Or.inl ⟨h1, h2⟩)
    have k2 := EC01.Earlier.key ((148/100 : Rat) - (100/56 : Rat) / 20) 0 (148/100) (100/56) w hw0 hw1
      (by decide +kernel) (Or.inr ⟨by decide +kernel, rfl⟩)
    first
      | exact Rat.le_trans k1 k2
      | grind

end Organum.LoopTests.TC01.With

/-- the answer to TC01, as the challenge states it. -/
theorem Organum.LoopTests.TC01.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC01.Q (_root_.Option.some "A067") :=
  _root_.Organum.LoopTests.TC01.With.claim

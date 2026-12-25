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
/-! An answer to challenge TC04. -/
namespace Organum.LoopTests.TC04.With
/-- arithmetic core: either the arm is dominated in both gain and harm, or it has less harm but its gain is too small to catch up at w = 1/20. -/
theorem key2 (g h G H w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/20)
    (hc : (g ≤ G ∧ H ≤ h) ∨ (h ≤ H ∧ g + (H - h)/20 ≤ G)) : g - w*h ≤ G - w*H := by
  rcases hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have := EC01.Earlier.mulnn w (h - H) hw0 (by grind)
    grind
  · have := EC01.Earlier.mulnn (1/20 - w) (H - h) (by grind) (by grind)
    grind

/-- every counted arm is bounded against A067's gain 37/25 and harm 25/14. -/
theorem cover : ∀ b ∈ table,
    (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["dulaglutide", "semaglutide", "tirzepatide"].contains a.drug) b = true →
    (b.gain ≤ 37/25 ∧ 25/14 ≤ b.harm) ∨ (b.harm ≤ 25/14 ∧ b.gain + (25/14 - b.harm)/20 ≤ 37/25) := by
  decide +kernel

/-- the arm A067 is in the table, counts, and has gain 37/25 and harm 25/14. -/
theorem a067 : ∃ a ∈ table, a.id = "A067" ∧
    (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["dulaglutide", "semaglutide", "tirzepatide"].contains a.drug) a = true ∧
    a.gain = 37/25 ∧ a.harm = 25/14 := by
  decide +kernel

theorem claim : Solves Q (some "A067") := by
  show Q "A067"
  unfold Q
  obtain ⟨a, ha, hid, hf, hg, hh⟩ := a067
  refine Exists.intro a ⟨ha, hid, hf, ?_⟩
  intro b hb hfb w hw0 hw1
  have hc := cover b hb hfb
  rw [hg, hh]
  exact key2 _ _ _ _ w hw0 hw1 hc

end Organum.LoopTests.TC04.With

/-- the answer to TC04, as the challenge states it. -/
theorem Organum.LoopTests.TC04.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC04.Q (_root_.Option.some "A067") :=
  _root_.Organum.LoopTests.TC04.With.claim

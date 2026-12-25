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
/-! An answer to challenge TC05. -/
namespace Organum.LoopTests.TC05.With
/-- linear in w: comparing at both ends w = 0 and w = 1/5 suffices. -/
theorem key5 (g h G H w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/5) (h1 : g ≤ G)
    (h2 : 5 * g - h ≤ 5 * G - H) : g - w * h ≤ G - w * H := by
  have e1 := EC01.Earlier.mulnn (1 - 5 * w) (G - g) (by grind) (by grind)
  have e2 := EC01.Earlier.mulnn w ((5 * G - H) - (5 * g - h)) hw0 (by grind)
  grind

/-- every counted arm has gain at most 1.57 and a score at w = 1/5 no higher than A028's. -/
theorem cover : ∀ b ∈ table,
    (b.counts && decide (1/2 ≤ b.gain) && b.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains b.drug) = true →
    b.gain ≤ 157/100 ∧ 5 * b.gain - b.harm ≤ 5 * (157/100) - 45/14 := by
  decide +kernel

/-- the arm A028 counts, with its gain and harm. -/
theorem a028 : ∃ a ∈ table, a.id = "A028" ∧
    (a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) = true ∧
    a.gain = 157/100 ∧ a.harm = 45/14 := by
  decide +kernel

theorem claim : Solves Q (some "A028") := by
  show Q "A028"
  unfold Q
  obtain ⟨a, ha, hid, hp, hg, hh⟩ := a028
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hpb w hw0 hw1
  obtain ⟨c1, c2⟩ := cover b hb hpb
  rw [hg, hh]
  exact key5 b.gain b.harm (157/100) (45/14) w hw0 hw1 c1 c2

end Organum.LoopTests.TC05.With

/-- the answer to TC05, as the challenge states it. -/
theorem Organum.LoopTests.TC05.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC05.Q (_root_.Option.some "A028") :=
  _root_.Organum.LoopTests.TC05.With.claim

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
/-! An answer to challenge TC10. -/
namespace Organum.LoopTests.TC10.With
/-- if one linear score beats another at both ends w = 0 and w = 1/20, it beats it for every w in between -/
theorem interp (g h G H w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/20)
    (h1 : g ≤ G) (h2 : g - h/20 ≤ G - H/20) : g - w*h ≤ G - w*H := by
  have p1 := EC01.Earlier.mulnn (1/20 - w) (G - g) (by grind) (by grind)
  have p2 := EC01.Earlier.mulnn w ((G - H/20) - (g - h/20)) hw0 (by grind)
  grind

/-- every arm that qualifies is beaten by A028 at both ends of the weight range -/
theorem cover : ∀ b ∈ table,
    (fun a : Arm => a.counts && true && !["insulin icodec", "semaglutide", "tirzepatide"].contains a.drug) b = true →
    b.gain ≤ 157/100 ∧ b.gain - b.harm/20 ≤ 157/100 - 45/14/20 := by
  decide +kernel

/-- the arm A028 is in the table, qualifies, and has gain 1.57 and harm 45/14 percent -/
theorem a028 : ∃ a ∈ table, a.id = "A028" ∧
    (fun a : Arm => a.counts && true && !["insulin icodec", "semaglutide", "tirzepatide"].contains a.drug) a = true ∧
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
  exact interp _ _ _ _ _ hw0 hw1 c1 c2

end Organum.LoopTests.TC10.With

/-- the answer to TC10, as the challenge states it. -/
theorem Organum.LoopTests.TC10.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC10.Q (_root_.Option.some "A028") :=
  _root_.Organum.LoopTests.TC10.With.claim

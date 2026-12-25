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
/-! An answer to challenge TC03. -/
namespace Organum.LoopTests.TC03.With
/-- the algebra step: an arm with no more gain and no less harm, or with gain at most G - H/5, scores at most G - w*H for every w from 0 to 1/5. -/
theorem key5 (g h G H w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/5) (hH : 0 ≤ H)
    (hc : (g ≤ G ∧ H ≤ h) ∨ (g ≤ G - H/5 ∧ 0 ≤ h)) : g - w*h ≤ G - w*H := by
  rcases hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have := EC01.Earlier.mulnn w (h - H) hw0 (by grind)
    grind
  · have := EC01.Earlier.mulnn w h hw0 h2
    have := EC01.Earlier.mulnn (1/5 - w) H (by grind) hH
    grind

/-- every arm that meets the filter falls into one of the two cases of key5, with A127's gain and harm. -/
theorem cover5 : ∀ b ∈ table,
    (b.counts && b.noMoreHarm && b.atLeast 100 && !["empagliflozin", "orforglipron", "semaglutide"].contains b.drug) = true →
    (b.gain ≤ 211/100 ∧ 100/121 ≤ b.harm) ∨ (b.gain ≤ 211/100 - 100/121/5 ∧ 0 ≤ b.harm) := by
  decide +kernel

/-- arm A127 is in the table, meets the filter, and has gain 2.11 and harm 100/121. -/
theorem arm127 : ∃ a ∈ table, a.id = "A127" ∧
    (a.counts && a.noMoreHarm && a.atLeast 100 && !["empagliflozin", "orforglipron", "semaglutide"].contains a.drug) = true ∧
    a.gain = 211/100 ∧ a.harm = 100/121 := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  obtain ⟨a, ha, hid, hp, hg, hh⟩ := arm127
  refine ⟨a, ha, hid, hp, ?_⟩
  intro b hb hbp w hw0 hw1
  rw [hg, hh]
  exact key5 b.gain b.harm _ _ w hw0 hw1 (by decide +kernel) (cover5 b hb hbp)

end Organum.LoopTests.TC03.With

/-- the answer to TC03, as the challenge states it. -/
theorem Organum.LoopTests.TC03.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC03.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.TC03.With.claim

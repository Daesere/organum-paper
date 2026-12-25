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
/-! An answer to challenge TC08. -/
namespace Organum.LoopTests.TC08.With
/-- the score inequality for an arm with gain at most 2 and nonnegative harm, against A127's values -/
theorem step (g h w : Rat) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/10) (hh : 0 ≤ h) (hg : g ≤ 2) :
    g - w * h ≤ 211/100 - w * (100/121) := by
  have h1 : 0 ≤ w * h := EC01.Earlier.mulnn w h hw0 hh
  have h2 : 0 ≤ (1/10 - w) * (100/121) :=
    EC01.Earlier.mulnn _ _ (by grind) (by first | decide +kernel | decide | grind)
  grind

/-- every qualifying arm has gain at most 2 and nonnegative harm, or has exactly A127's gain and harm -/
theorem cover : ∀ b ∈ table,
    (b.counts && decide (1/2 ≤ b.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains b.drug) = true →
    ((decide (b.gain ≤ 2) && decide (0 ≤ b.harm)) || (decide (b.gain = 211/100) && decide (b.harm = 100/121))) = true := by
  decide +kernel

/-- the arm A127 is in the table, qualifies, and has gain 2.11 and harm 100/121 -/
theorem a127 : ∃ a ∈ table, a.id = "A127" ∧
    (a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) = true ∧
    a.gain = 211/100 ∧ a.harm = 100/121 := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  obtain ⟨a, ha, hid, hc, hg, hh⟩ := a127
  refine ⟨a, ha, hid, hc, ?_⟩
  intro b hb hbc w hw0 hw1
  rw [hg, hh]
  have hcov := cover b hb hbc
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hcov
  rcases hcov with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · exact step _ _ _ hw0 hw1 h2 h1
  · rw [h1, h2] <;> first | exact Rat.le_refl _ | exact Rat.le_refl | grind | simp

end Organum.LoopTests.TC08.With

/-- the answer to TC08, as the challenge states it. -/
theorem Organum.LoopTests.TC08.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC08.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.TC08.With.claim

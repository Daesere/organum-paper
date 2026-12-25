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
/-! An answer to challenge TC07. -/
namespace Organum.LoopTests.TC07.With
/-- every qualifying arm has gain at most 2.11 and harm at least 100/121 percent -/
theorem cover : ∀ b ∈ table,
    (b.counts && b.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains b.drug) = true →
    b.gain ≤ 211/100 ∧ 100/121 ≤ b.harm := by
  decide +kernel

/-- the arm A127 qualifies, with gain 2.11 and harm 100/121 -/
theorem a127_facts : ∃ a ∈ table, a.id = "A127" ∧
    (a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) = true ∧
    a.gain = 211/100 ∧ a.harm = 100/121 := by
  decide +kernel

theorem claim : Solves Q (some "A127") := by
  obtain ⟨a, ha, hid, hc, hg, hh⟩ := a127_facts
  refine ⟨a, ha, hid, hc, ?_⟩
  intro b hb hcb w hw0 hw1
  obtain ⟨h1, h2⟩ := cover b hb hcb
  rw [hg, hh]
  have h3 : 0 ≤ b.harm - 100/121 := by grind
  have h4 := EC01.Earlier.mulnn w (b.harm - 100/121) hw0 h3
  grind

end Organum.LoopTests.TC07.With

/-- the answer to TC07, as the challenge states it. -/
theorem Organum.LoopTests.TC07.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC07.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.TC07.With.claim

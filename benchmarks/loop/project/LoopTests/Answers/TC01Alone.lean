import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TC01. -/
namespace Organum.LoopTests.TC01.Alone
/-- every qualifying arm has its (gain, harm) pair in this explicit list -/
theorem key : ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) b = true →
    ∃ p ∈ ([(54/100, 100*5/133), (57/100, 100*1/132), (57/100, 100*2/92), (54/100, 100*1/64),
      (70/100, 100*1/64), (73/100, 100*1/64), (57/100, 100*1/64), (92/100, 100*9/86),
      (100/100, 100*8/90), (99/100, 100*10/73), (99/100, 100*7/73), (64/100, 100*18/523),
      (62/100, 100*25/792), (69/100, 100*10/336), (58/100, 100*1/151), (61/100, 100*25/68),
      (65/100, 100*87/631), (57/100, 100*4/183), (65/100, 100*14/162), (52/100, 100*4/205),
      (148/100, 100*1/56), (136/100, 100*5/47), (144/100, 100*7/137), (111/100, 100*8/143),
      (130/100, 100*4/141), (128/100, 100*9/132), (77/100, 100*7/137), (113/100, 100*10/135),
      (90/100, 100*17/163), (110/100, 100*31/285), (140/100, 100*7/150), (69/100, 100*3/142),
      (76/100, 100*32/254)] : List (Rat × Rat)), b.gain = p.1 ∧ b.harm = p.2 := by
  decide +kernel

/-- each listed pair scores no more than A067 for every weight in range -/
theorem pairs : ∀ p ∈ ([(54/100, 100*5/133), (57/100, 100*1/132), (57/100, 100*2/92), (54/100, 100*1/64),
      (70/100, 100*1/64), (73/100, 100*1/64), (57/100, 100*1/64), (92/100, 100*9/86),
      (100/100, 100*8/90), (99/100, 100*10/73), (99/100, 100*7/73), (64/100, 100*18/523),
      (62/100, 100*25/792), (69/100, 100*10/336), (58/100, 100*1/151), (61/100, 100*25/68),
      (65/100, 100*87/631), (57/100, 100*4/183), (65/100, 100*14/162), (52/100, 100*4/205),
      (148/100, 100*1/56), (136/100, 100*5/47), (144/100, 100*7/137), (111/100, 100*8/143),
      (130/100, 100*4/141), (128/100, 100*9/132), (77/100, 100*7/137), (113/100, 100*10/135),
      (90/100, 100*17/163), (110/100, 100*31/285), (140/100, 100*7/150), (69/100, 100*3/142),
      (76/100, 100*32/254)] : List (Rat × Rat)),
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → p.1 - w * p.2 ≤ 37/25 - w * (100*1/56) := by
  repeat' (refine List.forall_mem_cons.2 ⟨?_, ?_⟩)
  all_goals first
    | (intro x hx; simp at hx)
    | (intro w h0 h1; try dsimp only; grind)

/-- the arm A067 qualifies, with its gain and harm -/
theorem pick : ∃ a ∈ table, a.id = "A067" ∧
    (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) a = true ∧
    a.gain = 37/25 ∧ a.harm = 100*1/56 := by
  decide +kernel

theorem claim : Solves Q (some "A067") := by
  show Q "A067"
  unfold Q
  obtain ⟨a, ha, hid, hP, hag, hah⟩ := pick
  refine ⟨a, ha, hid, hP, ?_⟩
  intro b hb hPb w h0 h1
  obtain ⟨p, hp, hbg, hbh⟩ := key b hb hPb
  have h := pairs p hp w h0 h1
  rw [hbg, hbh, hag, hah]
  exact h

end Organum.LoopTests.TC01.Alone

/-- the answer to TC01, as the challenge states it. -/
theorem Organum.LoopTests.TC01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TC01.Q (_root_.Option.some "A067") :=
  _root_.Organum.LoopTests.TC01.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RC01. -/
namespace Organum.LoopTests.RC01.Haiku
/-- Two-endpoint lemma: if the other arm's gain is at most this arm's gain, and its gain minus a tenth of its harm is at most this arm's gain minus a tenth of its harm, then for every w in [0, 1/10] its score gain - w * harm is at most this arm's score. The score is linear in w, so it is a convex combination of the two endpoint values. -/
theorem endpoint_le (gb ga hb ha w : Rat) (h0 : gb ≤ ga)
    (h1 : gb - 1/10 * hb ≤ ga - 1/10 * ha) (hw0 : 0 ≤ w) (hw1 : w ≤ 1/10) :
    gb - w * hb ≤ ga - w * ha := by
  have hA : 0 ≤ (1 - 10 * w) * (ga - gb) := by
    first
    | exact Rat.mul_nonneg (by grind) (by grind)
    | grind
  have hB : 0 ≤ (10 * w) * ((ga - 1/10 * ha) - (gb - 1/10 * hb)) := by
    first
    | exact Rat.mul_nonneg (by grind) (by grind)
    | grind
  grind

/-- Check by computation: every counted, non-excluded arm b is at most the arm A127 at both endpoints w = 0 and w = 1/10. -/
theorem endpoints_A127 : ∀ a' ∈ table, a'.id = "A127" →
    (a'.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains a'.drug) = true →
    ∀ b ∈ table, (b.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains b.drug) = true →
      b.gain ≤ a'.gain ∧ b.gain - 1/10 * b.harm ≤ a'.gain - 1/10 * a'.harm := by
  decide +kernel

/-- A127 meets the question: it is a counted, non-excluded arm, and it dominates every other such arm for all weights in [0, 1/10]. -/
theorem claim : Solves Q (some "A127") := by
  show Q "A127"
  unfold Q
  have hex : table.any (fun a => decide (a.id = "A127") &&
      (a.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains a.drug)) = true := by
    decide +kernel
  obtain ⟨x, hxmem, hx⟩ := List.any_eq_true.mp hex
  have hx' : (decide (x.id = "A127") &&
      (x.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains x.drug)) = true := hx
  rw [Bool.and_eq_true] at hx'
  have hid : x.id = "A127" := of_decide_eq_true hx'.1
  have hE : (x.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains x.drug) = true :=
    hx'.2
  have hC := endpoints_A127 x hxmem hid hE
  refine ⟨x, hxmem, hid, hE, ?_⟩
  intro b hb hEb w hw0 hw1
  obtain ⟨h0, h1⟩ := hC b hb hEb
  exact endpoint_le b.gain x.gain b.harm x.harm w h0 h1 hw0 hw1

end Organum.LoopTests.RC01.Haiku

/-- the answer to RC01, as the challenge states it. -/
theorem Organum.LoopTests.RC01.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RC01.Q (_root_.Option.some "A127") :=
  _root_.Organum.LoopTests.RC01.Haiku.claim

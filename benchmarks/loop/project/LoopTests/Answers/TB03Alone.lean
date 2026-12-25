import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB03. -/
namespace Organum.LoopTests.TB03.Alone
/-- every drug named in the records is one of these fifteen names -/
theorem drugs_in : ∀ x ∈ table, x.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- for each drug name in the records, alogliptin's share is no higher -/
theorem key : ∀ d ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    d ≠ "orforglipron" → 2 ≤ trials (fun a => a.placebo && decide (1/2 ≤ a.gain)) d →
    harmed (fun a => a.placebo && decide (1/2 ≤ a.gain)) "alogliptin" * atRisk (fun a => a.placebo && decide (1/2 ≤ a.gain)) d ≤ harmed (fun a => a.placebo && decide (1/2 ≤ a.gain)) d * atRisk (fun a => a.placebo && decide (1/2 ≤ a.gain)) "alogliptin" := by
  decide +kernel

theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h2
  cases hA : arms (fun a => a.placebo && decide (1/2 ≤ a.gain)) e with
  | nil =>
    rw [trials, hA] at h2
    exact absurd h2 (by decide +kernel)
  | cons a t =>
    have ha : a ∈ arms (fun a => a.placebo && decide (1/2 ≤ a.gain)) e := by
      rw [hA]; simp
    unfold arms at ha
    rw [List.mem_filter] at ha
    obtain ⟨hat, hp⟩ := ha
    have hd : a.drug = e := by
      simp only [Bool.and_eq_true, beq_iff_eq] at hp
      exact hp.1.1
    subst hd
    exact key a.drug (drugs_in a hat) he h2

end Organum.LoopTests.TB03.Alone

/-- the answer to TB03, as the challenge states it. -/
theorem Organum.LoopTests.TB03.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB03.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TB03.Alone.claim

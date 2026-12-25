import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB08. -/
namespace Organum.LoopTests.TB08.Alone
/-- every drug in the table is one of these fifteen names -/
theorem drugs_in : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- for each listed name with at least 3 trials, orforglipron's share is no larger -/
theorem names_ok : ∀ d ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    3 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) d →
    harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) "orforglipron" * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) d ≤ harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) d * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨by decide +kernel, ?_⟩
  intro e he
  cases h : arms (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e with
  | nil =>
    unfold trials at he
    rw [h] at he
    exact absurd he (by decide +kernel)
  | cons a rest =>
    have ha : a ∈ arms (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e := by
      rw [h]; exact List.Mem.head _
    unfold arms at ha
    rw [List.mem_filter] at ha
    simp only [Bool.and_eq_true, beq_iff_eq] at ha
    have hd : a.drug = e := ha.2.1.1
    subst hd
    exact names_ok a.drug (drugs_in a ha.1) he

end Organum.LoopTests.TB08.Alone

/-- the answer to TB08, as the challenge states it. -/
theorem Organum.LoopTests.TB08.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB08.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TB08.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB10. -/
namespace Organum.LoopTests.TB10.Alone
/-- every drug of the table is one of these names. -/
theorem drugs_in : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- a name with at least one counting trial is one of the table's drug names. -/
theorem mem_of_trials (P : Arm → Bool) (e : String) (h : 0 < trials P e) :
    e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  unfold trials at h
  cases hA : arms P e with
  | nil =>
    rw [hA] at h
    exact absurd h (by decide)
  | cons a rest =>
    have ha : a ∈ arms P e := by rw [hA]; exact List.mem_cons_self ..
    unfold arms at ha
    rw [List.mem_filter] at ha
    have h1 := drugs_in a ha.1
    have h3 := ha.2
    simp only [Bool.and_eq_true, beq_iff_eq] at h3
    rw [← h3.1.1]
    exact h1

theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h3
  have hm := mem_of_trials (fun a => !a.placebo) e (by omega)
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first
    | exact absurd rfl he
    | exact absurd h3 (by decide +kernel)
    | decide +kernel

end Organum.LoopTests.TB10.Alone

/-- the answer to TB10, as the challenge states it. -/
theorem Organum.LoopTests.TB10.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB10.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.TB10.Alone.claim

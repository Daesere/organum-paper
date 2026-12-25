import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB09. -/
namespace Organum.LoopTests.TB09.Alone
/-- every arm of the table belongs to one of the fifteen listed drugs -/
theorem drugs_listed : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide",
    "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart",
    "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
    "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- a name with at least 3 counted trials is one of the listed drugs -/
theorem trials_mem (e : String) (h : 3 ≤ trials (fun a => a.atLeast 100) e) :
    e ∈ ["alogliptin", "canagliflozin", "dulaglutide",
    "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart",
    "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
    "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  unfold trials at h
  cases hA : arms (fun a => a.atLeast 100) e with
  | nil =>
    rw [hA] at h
    exact absurd h (by decide +kernel)
  | cons a l =>
    have ha : a ∈ arms (fun a => a.atLeast 100) e := by rw [hA]; simp
    unfold arms at ha
    rw [List.mem_filter] at ha
    obtain ⟨hmem, hp⟩ := ha
    simp only [Bool.and_eq_true] at hp
    have hd : a.drug = e := by simpa using hp.1.1
    rw [← hd]
    exact drugs_listed a hmem

theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h3
  have hm := trials_mem e h3
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hm
  rcases hm with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    first
    | exact absurd rfl he
    | decide +kernel
    | exact absurd h3 (by decide +kernel)

end Organum.LoopTests.TB09.Alone

/-- the answer to TB09, as the challenge states it. -/
theorem Organum.LoopTests.TB09.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB09.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TB09.Alone.claim

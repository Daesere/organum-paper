import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EB01. -/
namespace Organum.LoopTests.EB01.Earlier
/-- A name that is not the drug of any row has no counted arms, hence `trials` is 0. -/
theorem trials_zero (e : String) (h : e ∉ table.map (·.drug)) :
    trials (fun a => true) e = 0 := by
  have h0 : arms (fun a => true) e = [] := by
    unfold arms
    rw [List.filter_eq_nil_iff]
    intro a ha hp
    have hp' : (a.drug == e && a.counts && true) = true := by
      simpa using hp
    apply h
    refine List.mem_map.2 ⟨a, ha, ?_⟩
    have h1 : (a.drug == e) = true := by
      revert hp'
      cases (a.drug == e) <;> simp
    exact eq_of_beq h1
  unfold trials
  rw [h0]
  rfl

/-- Every drug occurring in the table is one of the listed drug names. -/
theorem drug_mem : ∀ e ∈ table.map (·.drug),
    e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
      "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec",
      "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin",
      "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- For each listed drug (not teneligliptin) with at least 2 trials, alogliptin's share is no larger. -/
theorem bounded : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
      "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec",
      "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin",
      "teneligliptin", "tirzepatide"],
    e ≠ "teneligliptin" → 2 ≤ trials (fun a => true) e →
    harmed (fun a => true) "alogliptin" * atRisk (fun a => true) e ≤
      harmed (fun a => true) e * atRisk (fun a => true) "alogliptin" := by
  decide +kernel

/-- Alogliptin has the lowest share among all drugs other than teneligliptin with at least 2 trials. -/
theorem alogliptin_min (e : String) (hne : e ≠ "teneligliptin")
    (h2 : 2 ≤ trials (fun a => true) e) :
    harmed (fun a => true) "alogliptin" * atRisk (fun a => true) e ≤
      harmed (fun a => true) e * atRisk (fun a => true) "alogliptin" := by
  by_cases hm : e ∈ table.map (·.drug)
  · exact bounded e (drug_mem e hm) hne h2
  · rw [trials_zero e hm] at h2
    omega

theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h2
  exact alogliptin_min e hne h2

end Organum.LoopTests.EB01.Earlier

/-- the answer to EB01, as the challenge states it. -/
theorem Organum.LoopTests.EB01.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EB01.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.EB01.Earlier.claim

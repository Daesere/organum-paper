import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EB02. -/
namespace Organum.LoopTests.EB02.Earlier
/-- Every arm in `arms P d` is a record of the table whose drug is d. -/
theorem mem_arms {P d a} (h : a ∈ arms P d) : a ∈ table ∧ a.drug = d := by
  unfold arms at h
  rw [List.mem_filter] at h
  obtain ⟨h1, h2⟩ := h
  refine ⟨h1, ?_⟩
  simp only [Bool.and_eq_true, beq_iff_eq] at h2
  exact h2.1.1

/-- If a drug has arms in at least 3 trials, some record of the table has that drug. -/
theorem exists_of_trials {P e} (h3 : 3 ≤ trials P e) : ∃ a ∈ table, a.drug = e := by
  rcases h : arms P e with _ | ⟨a, t⟩
  · simp [trials, h] at h3
  · have hm : a ∈ arms P e := by rw [h]; simp
    exact ⟨a, (mem_arms hm).1, (mem_arms hm).2⟩

/-- Every drug occurring in the table is one of the fifteen listed names. -/
theorem drug_mem : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide",
    "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart",
    "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
    "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- The comparison of orforglipron with each listed drug. -/
theorem check : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide",
    "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart",
    "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron",
    "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "tirzepatide" → 3 ≤ trials (fun a => a.noMoreHarm) e →
    harmed (fun a => a.noMoreHarm) "orforglipron" * atRisk (fun a => a.noMoreHarm) e
      ≤ harmed (fun a => a.noMoreHarm) e * atRisk (fun a => a.noMoreHarm) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  refine ⟨by decide, by decide +kernel, ?_⟩
  intro e he h3
  obtain ⟨a, ha, hae⟩ := exists_of_trials h3
  have hh := drug_mem a ha
  rw [hae] at hh
  exact check e hh he h3

end Organum.LoopTests.EB02.Earlier

/-- the answer to EB02, as the challenge states it. -/
theorem Organum.LoopTests.EB02.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EB02.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.EB02.Earlier.claim

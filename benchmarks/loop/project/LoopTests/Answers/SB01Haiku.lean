import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SB01. -/
namespace Organum.LoopTests.SB01.Haiku
/-- an arm of `arms P e` is a record of the table whose drug is `e`. -/
theorem lt_arm_facts (P : Arm → Bool) (e : String) (a : Arm) (h : a ∈ arms P e) :
    a ∈ table ∧ a.drug = e := by
  unfold arms at h
  have h2 := List.mem_filter.mp h
  refine ⟨h2.1, ?_⟩
  have h3 := h2.2
  simp only [Bool.and_eq_true, beq_iff_eq] at h3
  first | exact h3.1.1 | exact h3.1

/-- a drug in at least two trials has at least one arm. -/
theorem lt_two_arm (P : Arm → Bool) (e : String) (h : 2 ≤ trials P e) :
    ∃ a, a ∈ arms P e := by
  cases hA : arms P e with
  | nil =>
    exfalso
    have h0 : trials P e = 0 := by
      unfold trials
      rw [hA]
      all_goals first | rfl | decide | simp
    omega
  | cons a rest => exact ⟨a, by simp [hA]⟩

/-- every record's drug is one of the fifteen drug names in the table. -/
theorem lt_table_drugs : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- a drug with at least two qualifying trials is one of the fifteen names. -/
theorem lt_names (e : String)
    (h : 2 ≤ trials (fun a => a.placebo && a.atLeast 100) e) :
    e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  obtain ⟨a, ha⟩ := lt_two_arm _ e h
  have hf := lt_arm_facts _ e a ha
  have hl := lt_table_drugs a hf.1
  rw [hf.2] at hl
  exact hl

/-- over the fifteen names, tirzepatide's share is no larger than any other qualifying drug's share (alogliptin excluded). -/
theorem lt_ratio : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "alogliptin" →
    2 ≤ trials (fun a => a.placebo && a.atLeast 100) e →
    harmed (fun a => a.placebo && a.atLeast 100) "tirzepatide" * atRisk (fun a => a.placebo && a.atLeast 100) e ≤
      harmed (fun a => a.placebo && a.atLeast 100) e * atRisk (fun a => a.placebo && a.atLeast 100) "tirzepatide" := by
  decide +kernel

theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h2
  exact lt_ratio e (lt_names e h2) hne h2

end Organum.LoopTests.SB01.Haiku

/-- the answer to SB01, as the challenge states it. -/
theorem Organum.LoopTests.SB01.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SB01.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.SB01.Haiku.claim

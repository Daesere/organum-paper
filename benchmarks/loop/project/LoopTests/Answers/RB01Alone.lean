import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RB01. -/
namespace Organum.LoopTests.RB01.Alone
/-- every record's drug is one of the listed drugs -/
theorem drug_cover : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- a drug with some counting arm is one of the listed drugs -/
theorem drug_mem (e : String) (h : trials (fun a => a.placebo && a.atLeast 100) e ≠ 0) :
    e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  cases hA : arms (fun a => a.placebo && a.atLeast 100) e with
  | nil => simp [trials, hA] at h
  | cons a l =>
    have hm : a ∈ arms (fun a => a.placebo && a.atLeast 100) e := by simp [hA]
    simp only [arms, List.mem_filter, Bool.and_eq_true, beq_iff_eq] at hm
    obtain ⟨hmem, ⟨hd, _⟩, _⟩ := hm
    rw [← hd]
    exact drug_cover a hmem

/-- for each listed drug, linagliptin's share is no larger -/
theorem drugs_ok : ∀ d ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    d ≠ "dulaglutide" → 3 ≤ trials (fun a => a.placebo && a.atLeast 100) d →
    harmed (fun a => a.placebo && a.atLeast 100) "linagliptin" * atRisk (fun a => a.placebo && a.atLeast 100) d ≤ harmed (fun a => a.placebo && a.atLeast 100) d * atRisk (fun a => a.placebo && a.atLeast 100) "linagliptin" := by
  decide +kernel

theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h3
  have hmem := drug_mem e (by omega)
  exact drugs_ok e hmem hne h3

end Organum.LoopTests.RB01.Alone

/-- the answer to RB01, as the challenge states it. -/
theorem Organum.LoopTests.RB01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RB01.Q (some "linagliptin") :=
  Organum.LoopTests.RB01.Alone.claim

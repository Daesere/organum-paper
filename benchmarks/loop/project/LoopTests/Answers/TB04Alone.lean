import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB04. -/
namespace Organum.LoopTests.TB04.Alone
/-- every arm of the table belongs to one of the listed drugs -/
theorem drugs_cover : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- a name outside the listed drugs has no arms, hence no trials -/
theorem trials_zero (P : Arm → Bool) (e : String)
    (h : e ∉ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"]) :
    trials P e = 0 := by
  have hn : arms P e = [] := by
    unfold arms
    rw [List.filter_eq_nil_iff]
    intro a ha hp
    apply h
    have hd := drugs_cover a ha
    have he : a.drug = e := by
      cases h1 : (a.drug == e) with
      | true => exact beq_iff_eq.mp h1
      | false => simp [h1] at hp
    rw [← he]; exact hd
  unfold trials; rw [hn]; rfl

/-- the comparison holds for every listed drug -/
theorem listed_ok : ∀ e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    e ≠ "semaglutide" → 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) e →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" * atRisk (fun a => a.noMoreHarm && a.atLeast 100) e ≤ harmed (fun a => a.noMoreHarm && a.atLeast 100) e * atRisk (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" := by
  decide +kernel

theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he ht
  by_cases hm : e ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"]
  · exact listed_ok e hm he ht
  · have h0 : trials (fun a => a.noMoreHarm && a.atLeast 100) e = 0 := trials_zero _ e hm
    omega

end Organum.LoopTests.TB04.Alone

/-- the answer to TB04, as the challenge states it. -/
theorem Organum.LoopTests.TB04.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB04.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.TB04.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA02. -/
namespace Organum.LoopTests.TA02.Alone
/-- every arm of the records belongs to one of these drugs. -/
theorem drug_listed : ∀ a ∈ table, a.drug ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"] := by
  decide +kernel

/-- none of the listed drugs meets the question. -/
theorem listed_fail : ∀ x ∈ ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec", "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec", "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin", "teneligliptin", "tirzepatide"],
    ¬ (2 ≤ trials (fun a => a.noMoreHarm) x ∧ 100 * harmed (fun a => a.noMoreHarm) x < 3 * atRisk (fun a => a.noMoreHarm) x ∧ (3/4 : Rat) ≤ meanGain (fun a => a.noMoreHarm) x) := by
  decide +kernel

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hq
  unfold Q at hq
  obtain ⟨h1, h2, h3⟩ := hq
  cases hA : arms (fun a => a.noMoreHarm) d with
  | nil =>
    unfold trials at h1
    rw [hA] at h1
    exact absurd h1 (by decide)
  | cons a t =>
    have hmem : a ∈ arms (fun a => a.noMoreHarm) d := by rw [hA]; simp
    unfold arms at hmem
    rw [List.mem_filter] at hmem
    obtain ⟨hmt, hp⟩ := hmem
    have hb : (a.drug == d) = true := by
      revert hp
      cases (a.drug == d) <;> simp
    have hd : a.drug = d := by simpa using hb
    subst hd
    exact listed_fail _ (drug_listed a hmt) ⟨h1, h2, h3⟩

end Organum.LoopTests.TA02.Alone

/-- the answer to TA02, as the challenge states it. -/
theorem Organum.LoopTests.TA02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA02.Q _root_.Option.none :=
  _root_.Organum.LoopTests.TA02.Alone.claim

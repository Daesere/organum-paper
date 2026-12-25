import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB05. -/
namespace Organum.LoopTests.TB05.Alone
/-- Filtering any list whose qualifying arms all belong to listed drugs, by an unlisted drug, gives nothing. -/
theorem filter_nil (e : String)
    (he : e ∉ ["alogliptin", "dulaglutide", "linagliptin", "orforglipron", "semaglutide",
      "sitagliptin", "sotagliflozin", "tirzepatide"]) :
    ∀ l : List Arm, (∀ a ∈ l, a.counts = true → a.placebo = true → a.atLeast 100 = true →
      a.drug ∈ ["alogliptin", "dulaglutide", "linagliptin", "orforglipron", "semaglutide",
      "sitagliptin", "sotagliflozin", "tirzepatide"]) →
    l.filter (fun a => a.drug == e && a.counts && (a.placebo && a.atLeast 100)) = [] := by
  intro l
  induction l with
  | nil => intro _; rfl
  | cons a t ih =>
    intro key
    rw [List.filter_cons]
    split
    · next hp =>
      exfalso
      simp only [Bool.and_eq_true, beq_iff_eq] at hp
      obtain ⟨⟨h1, h2⟩, h3, h4⟩ := hp
      have hm := key a (by simp) h2 h3 h4
      rw [h1] at hm
      exact he hm
    · exact ih (fun b hb => key b (by simp [hb]))

/-- Every qualifying record in the table belongs to one of the listed drugs. -/
theorem table_drugs : ∀ a ∈ table, a.counts = true → a.placebo = true → a.atLeast 100 = true →
      a.drug ∈ ["alogliptin", "dulaglutide", "linagliptin", "orforglipron", "semaglutide",
      "sitagliptin", "sotagliflozin", "tirzepatide"] := by
  decide +kernel

/-- An unlisted drug has no qualifying arms. -/
theorem arms_nil (e : String)
    (he : e ∉ ["alogliptin", "dulaglutide", "linagliptin", "orforglipron", "semaglutide",
      "sitagliptin", "sotagliflozin", "tirzepatide"]) :
    arms (fun a => a.placebo && a.atLeast 100) e = [] :=
  filter_nil e he table table_drugs

/-- An unlisted drug has qualifying arms in zero trials. -/
theorem trials_zero (e : String)
    (he : e ∉ ["alogliptin", "dulaglutide", "linagliptin", "orforglipron", "semaglutide",
      "sitagliptin", "sotagliflozin", "tirzepatide"]) :
    trials (fun a => a.placebo && a.atLeast 100) e = 0 := by
  unfold trials
  rw [arms_nil e he] <;> first | rfl | decide | simp

theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h2
  by_cases hL : e ∈ ["alogliptin", "dulaglutide", "linagliptin", "orforglipron", "semaglutide",
      "sitagliptin", "sotagliflozin", "tirzepatide"]
  · simp at hL
    revert h2
    rcases hL with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    all_goals first | exact absurd rfl hne | decide +kernel
  · have := trials_zero e hL
    omega

end Organum.LoopTests.TB05.Alone

/-- the answer to TB05, as the challenge states it. -/
theorem Organum.LoopTests.TB05.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB05.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.TB05.Alone.claim

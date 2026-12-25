import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EB05. -/
namespace Organum.LoopTests.EB05.Earlier
/-- Filtering any list of arms by a predicate that requires drug = d gives [] when d is not a drug of the list. -/
theorem filter_nil_of (P : Arm → Bool) (d : String) :
    ∀ L : List Arm, d ∉ L.map (·.drug) →
      L.filter (fun a => a.drug == d && a.counts && P a) = []
  | [], _ => rfl
  | a :: L, h => by
    have h1 : a.drug ≠ d := by
      intro e
      apply h
      rw [List.map_cons]
      exact List.mem_cons.2 (Or.inl e.symm)
    have h2 : d ∉ L.map (·.drug) := by
      intro e
      apply h
      rw [List.map_cons]
      exact List.mem_cons.2 (Or.inr e)
    have ih := filter_nil_of P d L h2
    simp [List.filter_cons, h1, ih]

/-- A name that is not the drug of any row has no arms. -/
theorem arms_nil (P : Arm → Bool) (d : String) (h : d ∉ table.map (·.drug)) :
    arms P d = [] := by
  unfold arms
  exact filter_nil_of P d table h

/-- A name that is not the drug of any row has no trials. -/
theorem trials_zero (P : Arm → Bool) (d : String) (h : d ∉ table.map (·.drug)) :
    trials P d = 0 := by
  unfold trials
  rw [arms_nil P d h]
  rfl

theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  have key : ∀ e ∈ table.map (·.drug), e ≠ "teneligliptin" →
      2 ≤ trials (fun a => a.noMoreHarm) e →
      harmed (fun a => a.noMoreHarm) "alogliptin" * atRisk (fun a => a.noMoreHarm) e
        ≤ harmed (fun a => a.noMoreHarm) e * atRisk (fun a => a.noMoreHarm) "alogliptin" := by
    decide +kernel
  refine ⟨by decide, by decide +kernel, ?_⟩
  intro e he1 he2
  by_cases h : e ∈ table.map (·.drug)
  · exact key e h he1 he2
  · exfalso
    have := trials_zero (fun a => a.noMoreHarm) e h
    omega

end Organum.LoopTests.EB05.Earlier

/-- the answer to EB05, as the challenge states it. -/
theorem Organum.LoopTests.EB05.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EB05.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.EB05.Earlier.claim

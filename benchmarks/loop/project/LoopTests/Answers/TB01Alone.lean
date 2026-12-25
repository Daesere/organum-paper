import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB01. -/
namespace Organum.LoopTests.TB01.Alone
/-- If a name is not the drug of any arm in a list, filtering that list for the drug's counting arms gives nothing. -/
theorem filter_nil (l : List Arm) (e : String) (P : Arm → Bool) :
    e ∉ l.map (·.drug) → l.filter (fun a => a.drug == e && a.counts && P a) = [] := by
  induction l with
  | nil => intro _; rfl
  | cons x xs ih =>
    intro h
    have h1 : e ≠ x.drug := fun h' => h (by simp [h'])
    have h2 : e ∉ xs.map (·.drug) := fun h' => h (List.mem_cons_of_mem _ h')
    have hx : (x.drug == e) = false := by
      cases hb : (x.drug == e) with
      | false => rfl
      | true => exact absurd (eq_of_beq hb).symm h1
    simpa [List.filter_cons, hx] using ih h2

/-- For every drug named in the table, alogliptin's share of serious events is no higher. -/
theorem table_ok : ∀ a ∈ table, a.drug ≠ "insulin icodec" →
    2 ≤ trials (fun a => a.placebo) a.drug →
    harmed (fun a => a.placebo) "alogliptin" * atRisk (fun a => a.placebo) a.drug ≤
      harmed (fun a => a.placebo) a.drug * atRisk (fun a => a.placebo) "alogliptin" := by
  decide +kernel

/-- A drug with no arms has no trials. -/
theorem empty_trials : ¬ (2 ≤ (((([] : List Arm)).map (·.trial)).eraseDups.length)) := by
  decide +kernel

theorem claim : Solves Q (some "alogliptin") := by
  refine ⟨by decide, by decide +kernel, ?_⟩
  intro e he ht
  by_cases hm : e ∈ table.map (·.drug)
  · obtain ⟨a, ha, rfl⟩ := List.mem_map.mp hm
    exact table_ok a ha he ht
  · have hnil : arms (fun a => a.placebo) e = [] := by
      unfold arms
      exact filter_nil table e _ hm
    unfold trials at ht
    rw [hnil] at ht
    exact absurd ht empty_trials

end Organum.LoopTests.TB01.Alone

/-- the answer to TB01, as the challenge states it. -/
theorem Organum.LoopTests.TB01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB01.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TB01.Alone.claim

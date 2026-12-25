import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EA05. -/
namespace Organum.LoopTests.EA05.Earlier
/-- A name that is not the drug of any row has no counted arms, whatever the condition P. -/
theorem arms_nil (P : Arm → Bool) (d : String) (h : d ∉ table.map (·.drug)) : arms P d = [] := by
  unfold arms
  apply List.filter_eq_nil_iff.mpr
  intro a ha hp
  simp only [Bool.and_eq_true] at hp
  obtain ⟨⟨h1, _⟩, _⟩ := hp
  have h1' : a.drug = d := by simpa using h1
  exact h (List.mem_map.mpr ⟨a, ha, h1'⟩)

/-- A name that is not the drug of any row appears in no trials, whatever the condition P. -/
theorem trials_nil (P : Arm → Bool) (d : String) (h : d ∉ table.map (·.drug)) : trials P d = 0 := by
  simp [trials, arms_nil P d h]

/-- For every drug occurring in the table, the question's condition fails. -/
theorem all_drugs : ∀ d ∈ table.map (·.drug),
    ¬ (3 ≤ trials (fun a => !a.placebo && a.atLeast 100) d ∧
       100 * harmed (fun a => !a.placebo && a.atLeast 100) d < 4 * atRisk (fun a => !a.placebo && a.atLeast 100) d ∧
       2/5 ≤ meanGain (fun a => !a.placebo && a.atLeast 100) d) := by
  decide +kernel

theorem claim : Solves Q none := by
  show ∀ d, ¬ Q d
  intro d hQ
  unfold Q at hQ
  by_cases h : d ∈ table.map (·.drug)
  · exact all_drugs d h hQ
  · have h0 : trials (fun a => !a.placebo && a.atLeast 100) d = 0 := trials_nil _ d h
    have h3 := hQ.1
    omega

end Organum.LoopTests.EA05.Earlier

/-- the answer to EA05, as the challenge states it. -/
theorem Organum.LoopTests.EA05.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EA05.Q _root_.Option.none :=
  _root_.Organum.LoopTests.EA05.Earlier.claim

import LoopTests.Words
import LoopTests.Questions
import LoopTests.Answers.EA02Earlier
import LoopTests.Answers.EA03Earlier
import LoopTests.Answers.EA04Earlier
import LoopTests.Answers.EA05Earlier
import LoopTests.Answers.EB01Earlier
import LoopTests.Answers.EB02Earlier
import LoopTests.Answers.EB03Earlier
import LoopTests.Answers.EB04Earlier
import LoopTests.Answers.EB05Earlier
import LoopTests.Answers.EC01Earlier
/-! An answer to challenge TB03. -/
namespace Organum.LoopTests.TB03.With
theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h2
  by_cases hm : e ∈ List.map (fun x => x.drug) table
  · have hl := EB01.Earlier.drug_mem e hm
    simp only [List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hl
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    all_goals first
      | (revert h2; decide +kernel)
      | exact absurd rfl he
  · rw [EB03.Earlier.trials_zero_of_not_mem _ e hm] at h2
    exact absurd h2 (by decide)

end Organum.LoopTests.TB03.With

/-- the answer to TB03, as the challenge states it. -/
theorem Organum.LoopTests.TB03.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB03.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TB03.With.claim

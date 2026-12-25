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
/-! An answer to challenge TB05. -/
namespace Organum.LoopTests.TB05.With
theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he h2
  by_cases hm : e ∈ List.map (fun x => x.drug) table
  · have hmem := EB01.Earlier.drug_mem e hm
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hmem
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      revert he h2 <;> decide +kernel
  · rw [EB05.Earlier.trials_zero _ e hm] at h2
    omega

end Organum.LoopTests.TB05.With

/-- the answer to TB05, as the challenge states it. -/
theorem Organum.LoopTests.TB05.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB05.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.TB05.With.claim

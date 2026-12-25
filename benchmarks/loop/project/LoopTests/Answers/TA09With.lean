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
/-! An answer to challenge TA09. -/
namespace Organum.LoopTests.TA09.With
theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

end Organum.LoopTests.TA09.With

/-- the answer to TA09, as the challenge states it. -/
theorem Organum.LoopTests.TA09.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA09.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TA09.With.claim

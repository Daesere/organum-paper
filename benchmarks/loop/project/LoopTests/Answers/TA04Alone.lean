import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA04. -/
namespace Organum.LoopTests.TA04.Alone
theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

end Organum.LoopTests.TA04.Alone

/-- the answer to TA04, as the challenge states it. -/
theorem Organum.LoopTests.TA04.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA04.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TA04.Alone.claim

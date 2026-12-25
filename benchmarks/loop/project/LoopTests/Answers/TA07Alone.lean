import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA07. -/
namespace Organum.LoopTests.TA07.Alone
theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

end Organum.LoopTests.TA07.Alone

/-- the answer to TA07, as the challenge states it. -/
theorem Organum.LoopTests.TA07.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA07.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TA07.Alone.claim

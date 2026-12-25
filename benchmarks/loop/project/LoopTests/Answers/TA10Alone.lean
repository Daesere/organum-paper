import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA10. -/
namespace Organum.LoopTests.TA10.Alone
theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

end Organum.LoopTests.TA10.Alone

/-- the answer to TA10, as the challenge states it. -/
theorem Organum.LoopTests.TA10.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA10.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TA10.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA05. -/
namespace Organum.LoopTests.TA05.Alone
theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  decide +kernel

end Organum.LoopTests.TA05.Alone

/-- the answer to TA05, as the challenge states it. -/
theorem Organum.LoopTests.TA05.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA05.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TA05.Alone.claim

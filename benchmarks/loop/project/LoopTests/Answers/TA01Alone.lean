import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA01. -/
namespace Organum.LoopTests.TA01.Alone
theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  decide +kernel

end Organum.LoopTests.TA01.Alone

/-- the answer to TA01, as the challenge states it. -/
theorem Organum.LoopTests.TA01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA01.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TA01.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA08. -/
namespace Organum.LoopTests.TA08.Alone
theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  decide +kernel

end Organum.LoopTests.TA08.Alone

/-- the answer to TA08, as the challenge states it. -/
theorem Organum.LoopTests.TA08.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA08.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TA08.Alone.claim

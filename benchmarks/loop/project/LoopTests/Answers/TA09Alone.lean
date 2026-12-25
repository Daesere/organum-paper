import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA09. -/
namespace Organum.LoopTests.TA09.Alone
theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  decide +kernel

end Organum.LoopTests.TA09.Alone

/-- the answer to TA09, as the challenge states it. -/
theorem Organum.LoopTests.TA09.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA09.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TA09.Alone.claim

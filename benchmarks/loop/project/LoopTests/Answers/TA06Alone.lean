import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TA06. -/
namespace Organum.LoopTests.TA06.Alone
theorem claim : Solves Q (some "linagliptin") := by
  unfold Solves Q
  decide +kernel

end Organum.LoopTests.TA06.Alone

/-- the answer to TA06, as the challenge states it. -/
theorem Organum.LoopTests.TA06.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA06.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.TA06.Alone.claim

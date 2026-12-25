import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SA02. -/
namespace Organum.LoopTests.SA02.Alone
theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  decide +kernel

end Organum.LoopTests.SA02.Alone

/-- the answer to SA02, as the challenge states it. -/
theorem Organum.LoopTests.SA02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SA02.Q (some "alogliptin") :=
  Organum.LoopTests.SA02.Alone.claim

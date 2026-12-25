import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SA02. -/
namespace Organum.LoopTests.SA02.Haiku
/-- Unfolds the answer for `alogliptin` to the three conditions of `Q`, which `decide +kernel` then checks over the records. -/
theorem claim : Solves Q (some "alogliptin") := by
  show Q "alogliptin"
  unfold Q
  decide +kernel

end Organum.LoopTests.SA02.Haiku

/-- the answer to SA02, as the challenge states it. -/
theorem Organum.LoopTests.SA02.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SA02.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.SA02.Haiku.claim

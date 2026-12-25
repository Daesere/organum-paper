import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SA01. -/
namespace Organum.LoopTests.SA01.Alone
theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

end Organum.LoopTests.SA01.Alone

/-- the answer to SA01, as the challenge states it. -/
theorem Organum.LoopTests.SA01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SA01.Q (some "orforglipron") :=
  Organum.LoopTests.SA01.Alone.claim

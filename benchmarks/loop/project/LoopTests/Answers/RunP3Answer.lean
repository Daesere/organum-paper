import LoopTests.Run3
import LoopTests.RunEntries
/-! An answer to challenge Run.P3. -/
namespace Organum.LoopTests.Run.P3.RunP3Answer
theorem claim : Q "dulaglutide" := by
  have _h := start_totals
  unfold Q
  decide +kernel

end Organum.LoopTests.Run.P3.RunP3Answer

/-- the answer to Run.P3, as the challenge states it. -/
theorem Organum.LoopTests.Run.P3.RunP3Answer.certified : _root_.Organum.LoopTests.Run.P3.Q "dulaglutide" :=
  _root_.Organum.LoopTests.Run.P3.RunP3Answer.claim

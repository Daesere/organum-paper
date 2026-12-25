import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY10. -/
namespace Organum.LoopTests.HY10.Lean
theorem claim : Q "ubrogepant" := by decide +kernel

end Organum.LoopTests.HY10.Lean

/-- the answer to HY10, as the challenge states it. -/
theorem Organum.LoopTests.HY10.Lean.certified : _root_.Organum.LoopTests.HY10.Q "ubrogepant" :=
  Organum.LoopTests.HY10.Lean.claim

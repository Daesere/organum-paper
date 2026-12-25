import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY05. -/
namespace Organum.LoopTests.HY05.Lean
theorem claim : Q "ubrogepant" := by decide +kernel

end Organum.LoopTests.HY05.Lean

/-- the answer to HY05, as the challenge states it. -/
theorem Organum.LoopTests.HY05.Lean.certified : _root_.Organum.LoopTests.HY05.Q "ubrogepant" :=
  Organum.LoopTests.HY05.Lean.claim

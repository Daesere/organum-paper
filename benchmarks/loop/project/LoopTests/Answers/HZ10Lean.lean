import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ10. -/
namespace Organum.LoopTests.HZ10.Lean
theorem claim : Q "ubrogepant" := by decide +kernel

end Organum.LoopTests.HZ10.Lean

/-- the answer to HZ10, as the challenge states it. -/
theorem Organum.LoopTests.HZ10.Lean.certified : _root_.Organum.LoopTests.HZ10.Q "ubrogepant" :=
  Organum.LoopTests.HZ10.Lean.claim

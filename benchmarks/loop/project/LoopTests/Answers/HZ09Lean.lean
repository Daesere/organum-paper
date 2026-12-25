import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ09. -/
namespace Organum.LoopTests.HZ09.Lean
theorem claim : Q "ubrogepant" := by decide +kernel

end Organum.LoopTests.HZ09.Lean

/-- the answer to HZ09, as the challenge states it. -/
theorem Organum.LoopTests.HZ09.Lean.certified : _root_.Organum.LoopTests.HZ09.Q "ubrogepant" :=
  Organum.LoopTests.HZ09.Lean.claim

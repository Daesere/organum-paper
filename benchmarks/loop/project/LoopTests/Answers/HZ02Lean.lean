import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ02. -/
namespace Organum.LoopTests.HZ02.Lean
theorem claim : Q "linagliptin" := by decide +kernel

end Organum.LoopTests.HZ02.Lean

/-- the answer to HZ02, as the challenge states it. -/
theorem Organum.LoopTests.HZ02.Lean.certified : _root_.Organum.LoopTests.HZ02.Q "linagliptin" :=
  Organum.LoopTests.HZ02.Lean.claim

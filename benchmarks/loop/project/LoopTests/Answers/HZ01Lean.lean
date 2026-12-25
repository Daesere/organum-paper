import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ01. -/
namespace Organum.LoopTests.HZ01.Lean
theorem claim : Q "rapastinel" := by decide +kernel

end Organum.LoopTests.HZ01.Lean

/-- the answer to HZ01, as the challenge states it. -/
theorem Organum.LoopTests.HZ01.Lean.certified : _root_.Organum.LoopTests.HZ01.Q "rapastinel" :=
  Organum.LoopTests.HZ01.Lean.claim

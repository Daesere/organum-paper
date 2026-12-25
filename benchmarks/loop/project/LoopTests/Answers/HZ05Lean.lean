import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ05. -/
namespace Organum.LoopTests.HZ05.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HZ05.Lean

/-- the answer to HZ05, as the challenge states it. -/
theorem Organum.LoopTests.HZ05.Lean.certified : _root_.Organum.LoopTests.HZ05.Q "sotagliflozin" :=
  Organum.LoopTests.HZ05.Lean.claim

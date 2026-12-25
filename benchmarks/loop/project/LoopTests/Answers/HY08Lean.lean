import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY08. -/
namespace Organum.LoopTests.HY08.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HY08.Lean

/-- the answer to HY08, as the challenge states it. -/
theorem Organum.LoopTests.HY08.Lean.certified : _root_.Organum.LoopTests.HY08.Q "sotagliflozin" :=
  Organum.LoopTests.HY08.Lean.claim

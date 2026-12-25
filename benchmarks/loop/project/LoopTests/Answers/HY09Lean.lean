import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY09. -/
namespace Organum.LoopTests.HY09.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HY09.Lean

/-- the answer to HY09, as the challenge states it. -/
theorem Organum.LoopTests.HY09.Lean.certified : _root_.Organum.LoopTests.HY09.Q "sotagliflozin" :=
  Organum.LoopTests.HY09.Lean.claim

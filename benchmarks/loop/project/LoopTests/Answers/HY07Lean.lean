import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY07. -/
namespace Organum.LoopTests.HY07.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HY07.Lean

/-- the answer to HY07, as the challenge states it. -/
theorem Organum.LoopTests.HY07.Lean.certified : _root_.Organum.LoopTests.HY07.Q "sotagliflozin" :=
  Organum.LoopTests.HY07.Lean.claim

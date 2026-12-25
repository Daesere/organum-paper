import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY06. -/
namespace Organum.LoopTests.HY06.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HY06.Lean

/-- the answer to HY06, as the challenge states it. -/
theorem Organum.LoopTests.HY06.Lean.certified : _root_.Organum.LoopTests.HY06.Q "sotagliflozin" :=
  Organum.LoopTests.HY06.Lean.claim

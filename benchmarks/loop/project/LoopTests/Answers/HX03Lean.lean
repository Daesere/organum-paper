import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX03. -/
namespace Organum.LoopTests.HX03.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HX03.Lean

/-- the answer to HX03, as the challenge states it. -/
theorem Organum.LoopTests.HX03.Lean.certified : _root_.Organum.LoopTests.HX03.Q "sotagliflozin" :=
  Organum.LoopTests.HX03.Lean.claim

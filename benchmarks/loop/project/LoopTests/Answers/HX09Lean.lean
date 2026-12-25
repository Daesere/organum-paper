import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX09. -/
namespace Organum.LoopTests.HX09.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HX09.Lean

/-- the answer to HX09, as the challenge states it. -/
theorem Organum.LoopTests.HX09.Lean.certified : _root_.Organum.LoopTests.HX09.Q "sotagliflozin" :=
  Organum.LoopTests.HX09.Lean.claim

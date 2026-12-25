import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX01. -/
namespace Organum.LoopTests.HX01.Lean
theorem claim : Q "vortioxetine" := by decide +kernel

end Organum.LoopTests.HX01.Lean

/-- the answer to HX01, as the challenge states it. -/
theorem Organum.LoopTests.HX01.Lean.certified : _root_.Organum.LoopTests.HX01.Q "vortioxetine" :=
  Organum.LoopTests.HX01.Lean.claim

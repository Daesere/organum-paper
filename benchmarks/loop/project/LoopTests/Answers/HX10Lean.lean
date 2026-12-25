import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX10. -/
namespace Organum.LoopTests.HX10.Lean
theorem claim : Q "vortioxetine" := by decide +kernel

end Organum.LoopTests.HX10.Lean

/-- the answer to HX10, as the challenge states it. -/
theorem Organum.LoopTests.HX10.Lean.certified : _root_.Organum.LoopTests.HX10.Q "vortioxetine" :=
  Organum.LoopTests.HX10.Lean.claim

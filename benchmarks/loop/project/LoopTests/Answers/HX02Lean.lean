import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX02. -/
namespace Organum.LoopTests.HX02.Lean
theorem claim : Q "linagliptin" := by decide +kernel

end Organum.LoopTests.HX02.Lean

/-- the answer to HX02, as the challenge states it. -/
theorem Organum.LoopTests.HX02.Lean.certified : _root_.Organum.LoopTests.HX02.Q "linagliptin" :=
  Organum.LoopTests.HX02.Lean.claim

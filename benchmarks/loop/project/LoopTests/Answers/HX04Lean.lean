import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX04. -/
namespace Organum.LoopTests.HX04.Lean
theorem claim : Q "sotagliflozin" := by decide +kernel

end Organum.LoopTests.HX04.Lean

/-- the answer to HX04, as the challenge states it. -/
theorem Organum.LoopTests.HX04.Lean.certified : _root_.Organum.LoopTests.HX04.Q "sotagliflozin" :=
  Organum.LoopTests.HX04.Lean.claim

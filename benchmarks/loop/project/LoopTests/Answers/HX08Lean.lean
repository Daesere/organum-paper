import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX08. -/
namespace Organum.LoopTests.HX08.Lean
theorem claim : Q "dulaglutide" := by decide +kernel

end Organum.LoopTests.HX08.Lean

/-- the answer to HX08, as the challenge states it. -/
theorem Organum.LoopTests.HX08.Lean.certified : _root_.Organum.LoopTests.HX08.Q "dulaglutide" :=
  Organum.LoopTests.HX08.Lean.claim

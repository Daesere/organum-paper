import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX07. -/
namespace Organum.LoopTests.HX07.Lean
theorem claim : Q "dulaglutide" := by decide +kernel

end Organum.LoopTests.HX07.Lean

/-- the answer to HX07, as the challenge states it. -/
theorem Organum.LoopTests.HX07.Lean.certified : _root_.Organum.LoopTests.HX07.Q "dulaglutide" :=
  Organum.LoopTests.HX07.Lean.claim

import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY04. -/
namespace Organum.LoopTests.HY04.Lean
theorem claim : Q "dulaglutide" := by decide +kernel

end Organum.LoopTests.HY04.Lean

/-- the answer to HY04, as the challenge states it. -/
theorem Organum.LoopTests.HY04.Lean.certified : _root_.Organum.LoopTests.HY04.Q "dulaglutide" :=
  Organum.LoopTests.HY04.Lean.claim

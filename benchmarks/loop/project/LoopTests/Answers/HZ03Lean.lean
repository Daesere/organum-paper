import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ03. -/
namespace Organum.LoopTests.HZ03.Lean
theorem claim : Q "semaglutide" := by decide +kernel

end Organum.LoopTests.HZ03.Lean

/-- the answer to HZ03, as the challenge states it. -/
theorem Organum.LoopTests.HZ03.Lean.certified : _root_.Organum.LoopTests.HZ03.Q "semaglutide" :=
  Organum.LoopTests.HZ03.Lean.claim

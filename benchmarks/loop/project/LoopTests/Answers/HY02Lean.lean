import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY02. -/
namespace Organum.LoopTests.HY02.Lean
theorem claim : Q "mk-1602+rescue medication" := by decide +kernel

end Organum.LoopTests.HY02.Lean

/-- the answer to HY02, as the challenge states it. -/
theorem Organum.LoopTests.HY02.Lean.certified : _root_.Organum.LoopTests.HY02.Q "mk-1602+rescue medication" :=
  Organum.LoopTests.HY02.Lean.claim

import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY03. -/
namespace Organum.LoopTests.HY03.Lean
theorem claim : Q "ubrogepant" := by decide +kernel

end Organum.LoopTests.HY03.Lean

/-- the answer to HY03, as the challenge states it. -/
theorem Organum.LoopTests.HY03.Lean.certified : _root_.Organum.LoopTests.HY03.Q "ubrogepant" :=
  Organum.LoopTests.HY03.Lean.claim

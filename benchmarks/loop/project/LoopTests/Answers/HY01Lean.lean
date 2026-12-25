import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HY01. -/
namespace Organum.LoopTests.HY01.Lean
theorem claim : Q "antidepressant therapy+cariprazine" := by decide +kernel

end Organum.LoopTests.HY01.Lean

/-- the answer to HY01, as the challenge states it. -/
theorem Organum.LoopTests.HY01.Lean.certified : _root_.Organum.LoopTests.HY01.Q "antidepressant therapy+cariprazine" :=
  Organum.LoopTests.HY01.Lean.claim

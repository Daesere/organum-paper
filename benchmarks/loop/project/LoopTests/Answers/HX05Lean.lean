import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX05. -/
namespace Organum.LoopTests.HX05.Lean
theorem claim : Q "azilsartan medoxomil" := by decide +kernel

end Organum.LoopTests.HX05.Lean

/-- the answer to HX05, as the challenge states it. -/
theorem Organum.LoopTests.HX05.Lean.certified : _root_.Organum.LoopTests.HX05.Q "azilsartan medoxomil" :=
  Organum.LoopTests.HX05.Lean.claim

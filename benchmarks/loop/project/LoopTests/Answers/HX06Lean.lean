import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HX06. -/
namespace Organum.LoopTests.HX06.Lean
theorem claim : Q "azilsartan medoxomil" := by decide +kernel

end Organum.LoopTests.HX06.Lean

/-- the answer to HX06, as the challenge states it. -/
theorem Organum.LoopTests.HX06.Lean.certified : _root_.Organum.LoopTests.HX06.Q "azilsartan medoxomil" :=
  Organum.LoopTests.HX06.Lean.claim

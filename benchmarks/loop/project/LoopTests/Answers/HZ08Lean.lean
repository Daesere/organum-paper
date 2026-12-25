import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ08. -/
namespace Organum.LoopTests.HZ08.Lean
theorem claim : Q "atezolizumab+tiragolumab" := by decide +kernel

end Organum.LoopTests.HZ08.Lean

/-- the answer to HZ08, as the challenge states it. -/
theorem Organum.LoopTests.HZ08.Lean.certified : _root_.Organum.LoopTests.HZ08.Q "atezolizumab+tiragolumab" :=
  Organum.LoopTests.HZ08.Lean.claim

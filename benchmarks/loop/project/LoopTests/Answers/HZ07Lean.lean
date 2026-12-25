import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ07. -/
namespace Organum.LoopTests.HZ07.Lean
theorem claim : Q "ceritinib" := by decide +kernel

end Organum.LoopTests.HZ07.Lean

/-- the answer to HZ07, as the challenge states it. -/
theorem Organum.LoopTests.HZ07.Lean.certified : _root_.Organum.LoopTests.HZ07.Q "ceritinib" :=
  Organum.LoopTests.HZ07.Lean.claim

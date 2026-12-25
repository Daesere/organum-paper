import LoopTests.All
import LoopTests.HaikuPractice
/-! An answer to challenge HZ04. -/
namespace Organum.LoopTests.HZ04.Lean
theorem claim : Q "linagliptin" := by decide +kernel

end Organum.LoopTests.HZ04.Lean

/-- the answer to HZ04, as the challenge states it. -/
theorem Organum.LoopTests.HZ04.Lean.certified : _root_.Organum.LoopTests.HZ04.Q "linagliptin" :=
  Organum.LoopTests.HZ04.Lean.claim

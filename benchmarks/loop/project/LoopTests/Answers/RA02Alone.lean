import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RA02. -/
namespace Organum.LoopTests.RA02.Alone
theorem claim : Solves Q (some "tirzepatide") := by
  unfold Solves Q
  refine ⟨?_, ?_, ?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel

end Organum.LoopTests.RA02.Alone

/-- the answer to RA02, as the challenge states it. -/
theorem Organum.LoopTests.RA02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RA02.Q (some "tirzepatide") :=
  Organum.LoopTests.RA02.Alone.claim

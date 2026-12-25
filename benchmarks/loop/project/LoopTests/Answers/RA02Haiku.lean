import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RA02. -/
namespace Organum.LoopTests.RA02.Haiku
/-- Unfold the answer for the name "tirzepatide" and let the kernel check the three conditions on the records. -/
theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  unfold Q
  decide +kernel

end Organum.LoopTests.RA02.Haiku

/-- the answer to RA02, as the challenge states it. -/
theorem Organum.LoopTests.RA02.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RA02.Q (_root_.Option.some "tirzepatide") :=
  _root_.Organum.LoopTests.RA02.Haiku.claim

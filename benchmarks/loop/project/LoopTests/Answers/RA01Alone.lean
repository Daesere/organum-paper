import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RA01. -/
namespace Organum.LoopTests.RA01.Alone
theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  decide +kernel

end Organum.LoopTests.RA01.Alone

/-- the answer to RA01, as the challenge states it. -/
theorem Organum.LoopTests.RA01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RA01.Q (some "dulaglutide") :=
  Organum.LoopTests.RA01.Alone.claim

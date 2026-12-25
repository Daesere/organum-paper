import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RA01. -/
namespace Organum.LoopTests.RA01.Haiku
/-- The claim: dulaglutide meets the question. Its qualifying arms are A028, A030, A032 and A033, from three trials (NCT01558271, NCT01644500, NCT02973100). They have 25 serious events in 679 patients (3.7%), and their mean gain is 3.96 / 4 = 0.99. -/
theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  decide +kernel

end Organum.LoopTests.RA01.Haiku

/-- the answer to RA01, as the challenge states it. -/
theorem Organum.LoopTests.RA01.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RA01.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.RA01.Haiku.claim

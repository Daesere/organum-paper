import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EA04. -/
namespace Organum.LoopTests.EA04.Earlier
/-- Dulaglutide meets the request: two trials, low serious-event share, mean gain at least 0.75. -/
theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  decide +kernel

end Organum.LoopTests.EA04.Earlier

/-- the answer to EA04, as the challenge states it. -/
theorem Organum.LoopTests.EA04.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EA04.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.EA04.Earlier.claim

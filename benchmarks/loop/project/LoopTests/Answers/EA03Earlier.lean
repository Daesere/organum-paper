import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EA03. -/
namespace Organum.LoopTests.EA03.Earlier
/-- linagliptin meets the request: 6 trials, 68 serious events among 1639 patients, mean gain about 0.578. -/
theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  unfold Q
  decide +kernel

end Organum.LoopTests.EA03.Earlier

/-- the answer to EA03, as the challenge states it. -/
theorem Organum.LoopTests.EA03.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EA03.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.EA03.Earlier.claim

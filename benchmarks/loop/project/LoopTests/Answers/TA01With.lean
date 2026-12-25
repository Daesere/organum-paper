import LoopTests.Words
import LoopTests.Questions
import LoopTests.Answers.EA02Earlier
import LoopTests.Answers.EA03Earlier
import LoopTests.Answers.EA04Earlier
import LoopTests.Answers.EA05Earlier
import LoopTests.Answers.EB01Earlier
import LoopTests.Answers.EB02Earlier
import LoopTests.Answers.EB03Earlier
import LoopTests.Answers.EB04Earlier
import LoopTests.Answers.EB05Earlier
import LoopTests.Answers.EC01Earlier
/-! An answer to challenge TA01. -/
namespace Organum.LoopTests.TA01.With
theorem claim : Solves Q (some "dulaglutide") := by
  show Q "dulaglutide"
  unfold Q
  decide +kernel

end Organum.LoopTests.TA01.With

/-- the answer to TA01, as the challenge states it. -/
theorem Organum.LoopTests.TA01.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA01.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TA01.With.claim

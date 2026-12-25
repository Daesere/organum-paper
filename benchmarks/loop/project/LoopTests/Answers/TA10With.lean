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
/-! An answer to challenge TA10. -/
namespace Organum.LoopTests.TA10.With
theorem claim : Solves Q (some "alogliptin") := by
  unfold Solves Q
  decide +kernel

end Organum.LoopTests.TA10.With

/-- the answer to TA10, as the challenge states it. -/
theorem Organum.LoopTests.TA10.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA10.Q (_root_.Option.some "alogliptin") :=
  _root_.Organum.LoopTests.TA10.With.claim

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
/-! An answer to challenge TA04. -/
namespace Organum.LoopTests.TA04.With
theorem claim : Solves Q (some "orforglipron") := by
  exact (by unfold Q; decide +kernel : Q "orforglipron")

end Organum.LoopTests.TA04.With

/-- the answer to TA04, as the challenge states it. -/
theorem Organum.LoopTests.TA04.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TA04.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.TA04.With.claim

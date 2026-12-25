import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EA02. -/
namespace Organum.LoopTests.EA02.Earlier
/-- Orforglipron meets the request: checked by direct computation on the records. -/
theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  decide +kernel

end Organum.LoopTests.EA02.Earlier

/-- the answer to EA02, as the challenge states it. -/
theorem Organum.LoopTests.EA02.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EA02.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.EA02.Earlier.claim

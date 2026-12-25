import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SA01. -/
namespace Organum.LoopTests.SA01.Haiku
/-- the trials of orforglipron with qualifying arms are NCT06045221 (A072) and NCT06192108 (A077, A078, A079): 2 trials. Their serious events total 53 of 1146 patients at risk (about 4.6%, under 5%). Their gains average (0.80 + 0.98 + 0.56 + 0.97) / 4 = 0.8275, at least 0.5. -/
theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  unfold Q
  decide +kernel

end Organum.LoopTests.SA01.Haiku

/-- the answer to SA01, as the challenge states it. -/
theorem Organum.LoopTests.SA01.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SA01.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.SA01.Haiku.claim

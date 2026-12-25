import LoopTests.RunWords
import LoopTests.Data.Run_start
/-! The question at phase 1. Written by `run.py`. -/
namespace Organum.LoopTests.Run

/-- the records held now. -/
def records1 : List Group := run_start.value

/-- the certified requirement on them. -/
def P1.Q (d : String) : Prop := Req records1 d

end Organum.LoopTests.Run

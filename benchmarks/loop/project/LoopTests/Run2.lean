import LoopTests.RunWords
import LoopTests.Data.Run_start
import LoopTests.Data.Run_fetched
/-! The question at phase 2. Written by `run.py`. -/
namespace Organum.LoopTests.Run

/-- the records held now. -/
def records2 : List Group := run_start.value ++ run_fetched.value

/-- the certified requirement on them. -/
def P2.Q (d : String) : Prop := Req records2 d

end Organum.LoopTests.Run

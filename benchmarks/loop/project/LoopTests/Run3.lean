import LoopTests.RunWords
import LoopTests.Data.Run_start
import LoopTests.Data.Run_fetched
import LoopTests.Data.Run_later
/-! The question at phase 3. Written by `run.py`. -/
namespace Organum.LoopTests.Run

/-- the records held now. -/
def records3 : List Group := (run_start.value ++ run_fetched.value) ++ run_later.value

/-- the certified requirement on them. -/
def P3.Q (d : String) : Prop := Req records3 d

end Organum.LoopTests.Run

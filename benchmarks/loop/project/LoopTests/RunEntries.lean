import LoopTests.Answers.Runev_append
import LoopTests.Answers.Runpa_append
import LoopTests.Answers.Runstart_totals
/-! The earlier entries of the full run, under their names. -/
namespace Organum.LoopTests.Run

/-- proved by claude-sonnet-5-5 before the run. -/
theorem ev_append : ∀ (s t : List Group) (d : String), ev (s ++ t) d = ev s d + ev t d := ev_append.claim

/-- proved by claude-sonnet-5-5 before the run. -/
theorem pa_append : ∀ (s t : List Group) (d : String), pa (s ++ t) d = pa s d + pa t d := pa_append.claim

/-- proved by claude-sonnet-5-5 before the run. -/
theorem start_totals : ev records1 "dulaglutide" = 147 ∧ pa records1 "dulaglutide" = 2696 ∧ ev records1 "linagliptin" = 218 ∧ pa records1 "linagliptin" = 3276 := start_totals.claim

end Organum.LoopTests.Run

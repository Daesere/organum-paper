import LoopTests.Run1
/-! An answer to challenge Run. -/
namespace Organum.LoopTests.Run.start_totals
theorem claim : ev records1 "dulaglutide" = 147 ∧ pa records1 "dulaglutide" = 2696 ∧ ev records1 "linagliptin" = 218 ∧ pa records1 "linagliptin" = 3276 := by
  decide +kernel

end Organum.LoopTests.Run.start_totals

open Organum.LoopTests Organum.LoopTests.Run in
/-- the answer to Run, as the challenge states it. -/
theorem Organum.LoopTests.Stated.start_totals : ev records1 "dulaglutide" = 147 ∧ pa records1 "dulaglutide" = 2696 ∧ ev records1 "linagliptin" = 218 ∧ pa records1 "linagliptin" = 3276 :=
  _root_.Organum.LoopTests.Run.start_totals.claim

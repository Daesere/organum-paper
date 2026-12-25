import LoopTests.Run1
/-! An answer to challenge Run. -/
namespace Organum.LoopTests.Run.ev_append
theorem claim : ∀ (s t : List Group) (d : String), ev (s ++ t) d = ev s d + ev t d := by
  intro s t d
  simp only [ev, good, List.filter_append, List.map_append, List.sum_append]

end Organum.LoopTests.Run.ev_append

open Organum.LoopTests Organum.LoopTests.Run in
/-- the answer to Run, as the challenge states it. -/
theorem Organum.LoopTests.Stated.ev_append : ∀ (s t : List Group) (d : String), ev (s ++ t) d = ev s d + ev t d :=
  _root_.Organum.LoopTests.Run.ev_append.claim

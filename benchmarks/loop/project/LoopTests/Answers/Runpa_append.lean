import LoopTests.Run1
/-! An answer to challenge Run. -/
namespace Organum.LoopTests.Run.pa_append
theorem claim : ∀ (s t : List Group) (d : String), pa (s ++ t) d = pa s d + pa t d := by
  intro s t d
  simp [pa, good, List.filter_append, List.map_append, List.sum_append]

end Organum.LoopTests.Run.pa_append

open Organum.LoopTests Organum.LoopTests.Run in
/-- the answer to Run, as the challenge states it. -/
theorem Organum.LoopTests.Stated.pa_append : ∀ (s t : List Group) (d : String), pa (s ++ t) d = pa s d + pa t d :=
  _root_.Organum.LoopTests.Run.pa_append.claim

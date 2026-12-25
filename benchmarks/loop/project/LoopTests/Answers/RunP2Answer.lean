import LoopTests.Run2
import LoopTests.RunEntries
/-! An answer to challenge Run.P2. -/
namespace Organum.LoopTests.Run.P2.RunP2Answer
/-- tirzepatide has the lowest share of serious adverse events in records2. -/
theorem claim : Q "tirzepatide" := by
  have hs := start_totals
  have d1 : ev records2 "dulaglutide" = 147 := by
    have h : ev records2 "dulaglutide" = ev records1 "dulaglutide" := by decide +kernel
    rw [h, hs.1]
  have d2 : pa records2 "dulaglutide" = 2696 := by
    have h : pa records2 "dulaglutide" = pa records1 "dulaglutide" := by decide +kernel
    rw [h, hs.2.1]
  have l1 : ev records2 "linagliptin" = 218 := by
    have h : ev records2 "linagliptin" = ev records1 "linagliptin" := by decide +kernel
    rw [h, hs.2.2.1]
  have l2 : pa records2 "linagliptin" = 3276 := by
    have h : pa records2 "linagliptin" = pa records1 "linagliptin" := by decide +kernel
    rw [h, hs.2.2.2]
  have t1 : ev records2 "tirzepatide" = 30 := by decide +kernel
  have t2 : pa records2 "tirzepatide" = 602 := by decide +kernel
  unfold Q Req
  refine ⟨by simp [options], by decide +kernel, ?_⟩
  intro e he hne
  simp [options] at he
  rcases he with rfl | rfl | rfl
  · rw [t1, t2, d1, d2]; decide
  · rw [t1, t2, l1, l2]; decide
  · exact absurd rfl hne

end Organum.LoopTests.Run.P2.RunP2Answer

/-- the answer to Run.P2, as the challenge states it. -/
theorem Organum.LoopTests.Run.P2.RunP2Answer.certified : _root_.Organum.LoopTests.Run.P2.Q "tirzepatide" :=
  _root_.Organum.LoopTests.Run.P2.RunP2Answer.claim

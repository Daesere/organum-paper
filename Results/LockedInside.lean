import Results.Locked
import Results.Inside

/-!
# Results.LockedInside

Fig. 2, exploratory: Opus 5.5's stated answers carried inside Organum on the 185
locked trials, each half fitted on the other.
-/

namespace Organum.Results
open Organum

/-- the frame of these answers: model, prompt, record, trials, outcome rule, and
    whether the model said it recognised the trial. -/
def frame55 (recognised : Bool) : StatedFrame :=
  ⟨"claude-opus-5-5 (claude CLI 2.1.353)",
   "fig2a/stated.md sha256 0d28d3a80d8f00d4",
   "arms.registration (anonymised registration record)",
   "Fig. 2(a) frame: completed interventional Phase 2-4, results first posted 2026-07-01..2026-12-18",
   "first primary two-group two-sided 95% CI excludes the null (extract.py)", recognised⟩

theorem frame55_eq : ∀ a b, (frame55 a == frame55 b) = (a == b) := by decide +kernel

/-- the model carried inside Organum, all trials as one frame. -/
def carriedOf : Case → Rat := carried locked
/-- the same with recognised and unrecognised trials as separate frames. -/
def framedOf : Case → Rat := inside frame55 locked

theorem carried_out : locked.map carriedOf = carriedLockedOut :=
  cells_out cellHalf (halfValue locked) 10
    ([(3, 23), (3, 20), (6, 9), (9, 12), (36, 38), (3, 23), (4, 21), (4, 12), (7, 10), (36, 37)].map ratio)
    (carried_value locked)
    (by have : locked.all (fun c => Nat.blt (cellHalf c) 10) = true := by decide +kernel
        intro c hc; simpa using List.all_eq_true.mp this c hc)
    (by decide +kernel) (by decide +kernel)

theorem framed_out : locked.map framedOf = framedLockedOut :=
  cells_out cellOf (cellValue locked) 20
    ([(2, 9), (2, 9), (5, 8), (7, 9), (8, 10), (2, 16), (2, 13), (2, 3), (3, 5), (29, 30), (2, 11), (4, 14), (1, 3), (4, 6), (7, 8), (2, 14), (1, 9), (4, 11), (4, 6), (30, 31)].map ratio)
    (inside_value frame55 frame55_eq locked)
    (by have : locked.all (fun c => Nat.blt (cellOf c) 20) = true := by decide +kernel
        intro c hc; simpa using List.all_eq_true.mp this c hc)
    (by decide +kernel) (by decide +kernel)

/-- Brier score of the carried model. -/
theorem carried_brier : Prints (meanBrier (score carriedOf locked)) "0.099" := by
  rw [score_all carried_out]; decide +kernel
/-- against the raw stated answers. -/
theorem carried_minus_stated :
    Prints (meanBrier (score carriedOf locked) - meanBrier (score stated locked)) "+0.008" := by
  rw [score_all carried_out]; decide +kernel
/-- against the corrected base rate. -/
theorem carried_minus_shrunk :
    Prints (meanBrier (score carriedOf locked) - meanBrier (score shrunkRateOf locked)) "-0.121" := by
  rw [score_all carried_out, score_all shrunk_out]; decide +kernel
/-- against the registry regression. -/
theorem carried_minus_registry :
    Prints (meanBrier (score carriedOf locked) - meanBrier (score registry locked)) "-0.112" := by
  rw [score_all carried_out]; decide +kernel
/-- Spiegelhalter's test of the carried model. -/
theorem carried_spiegelhalter : PValuePrints (spiegelhalter2 (score carriedOf locked)) "0.53" := by
  rw [score_all carried_out]; exact p_prints (by decide +kernel)
/-- the carried model on the 67 unrecognised trials, in their own frame. -/
theorem framed_brier_67 : Prints (meanBrier (score framedOf (locked.filter unrecognised))) "0.157" := by
  rw [score_out framed_out]; decide +kernel

end Organum.Results

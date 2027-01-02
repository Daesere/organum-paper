import Images.Readings
import Images.Linear0
import Images.Linear1
import Images.Linear2
import Images.Linear3

/-!
# Images.Claims

The counts and the bounds. Each bound is the paper's exact one-sided 97.5% bound: if a reader were right on
no more than that share of the frame, at most 1/40 of all draws of this size would show so many right.
Written by benchmarks/images/images.py; do not edit.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- 300 images were drawn. -/
theorem drawn_length : drawn.length = 300 := by decide +kernel

/-- claude-haiku-5-5 was right on 280 of the 300 draws. -/
theorem haiku_right : rightCount drawn haikuReadings = 280 := by
  decide +kernel

/-- 0 of its answers gave no single digit; they count as wrong. -/
theorem haiku_unreadable : unreadable haikuReadings = 0 := by decide +kernel

/-- claude-opus-5-5 was right on 298 of the 300 draws. -/
theorem opus_right : rightCount drawn opusReadings = 298 := by
  decide +kernel

/-- 0 of its answers gave no single digit; they count as wrong. -/
theorem opus_unreadable : unreadable opusReadings = 0 := by decide +kernel

/-- the classifier was right on 276 of the 300 draws: a fact about the pixels, the labels and the weights. -/
theorem linear_right : drawn.countP linearModel.value.right = 276 := by
  simp only [drawn, List.countP_append, linear_right0, linear_right1, linear_right2, linear_right3]

/-- 89.8% is the exact lower bound at 280 of 300, and 89.9% is not one. -/
theorem haiku_exact : ExactLowerAbove 300 280 898 1000 ∧ ¬ ExactLowerAbove 300 280 899 1000 := by
  rw [exactLower_quick, exactLower_quick]; decide +kernel

/-- 97.6% is the exact lower bound at 298 of 300, and 97.7% is not one. -/
theorem opus_exact : ExactLowerAbove 300 298 976 1000 ∧ ¬ ExactLowerAbove 300 298 977 1000 := by
  rw [exactLower_quick, exactLower_quick]; decide +kernel

/-- 88.3% is the exact lower bound at 276 of 300, and 88.4% is not one. -/
theorem linear_exact : ExactLowerAbove 300 276 883 1000 ∧ ¬ ExactLowerAbove 300 276 884 1000 := by
  rw [exactLower_quick, exactLower_quick]; decide +kernel

/-- For any frame and any fixed reading of it that is right on at most 89.8% of it, at most 1/40 of the ordered
    draws of 300 show as many right as claude-haiku-5-5 got here. Read of the MNIST test set, from which these were drawn:
    the reader's error rate on it is below 10.2%, by a method that is wrong at most 1 time in 40. -/
theorem haiku_bound {α : Type} (frame : List α) (right : α → Bool)
    (h : frame.countP right * 1000 ≤ 898 * frame.length) :
    (draws frame 300).countP (fun s => decide (rightCount drawn haikuReadings ≤ s.countP right)) * 40 ≤
      (draws frame 300).length := by
  rw [haiku_right]; exact exact_confidence frame right 300 280 898 1000 haiku_exact.1 h

/-- For any frame and any fixed reading of it that is right on at most 97.6% of it, at most 1/40 of the ordered
    draws of 300 show as many right as claude-opus-5-5 got here. Read of the MNIST test set, from which these were drawn:
    the reader's error rate on it is below 2.4%, by a method that is wrong at most 1 time in 40. -/
theorem opus_bound {α : Type} (frame : List α) (right : α → Bool)
    (h : frame.countP right * 1000 ≤ 976 * frame.length) :
    (draws frame 300).countP (fun s => decide (rightCount drawn opusReadings ≤ s.countP right)) * 40 ≤
      (draws frame 300).length := by
  rw [opus_right]; exact exact_confidence frame right 300 298 976 1000 opus_exact.1 h

/-- The same for the classifier, where being right is not recorded but worked out by Lean: for any frame of cases on
    which it is right on at most 88.3%, at most 1/40 of the draws show as many right as here. -/
theorem linear_bound (frame : List Case)
    (h : frame.countP linearModel.value.right * 1000 ≤ 883 * frame.length) :
    (draws frame 300).countP (fun s => decide
      (drawn.countP linearModel.value.right ≤ s.countP linearModel.value.right)) * 40 ≤
      (draws frame 300).length := by
  rw [linear_right]; exact exact_confidence frame _ 300 276 883 1000 linear_exact.1 h

end Organum.Images

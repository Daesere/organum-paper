import Images.Model
import Images.Images

/-!
# Images.Linear0

Lean runs the classifier on the pixels of part 1 of the draws.
Written by benchmarks/images/images.py; do not edit.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- the classifier is right on 66 of these 75 draws. -/
theorem linear_right0 : drawn0.countP linearModel.value.right = 66 := by decide +kernel

end Organum.Images

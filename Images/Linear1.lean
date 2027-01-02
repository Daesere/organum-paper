import Images.Model
import Images.Images

/-!
# Images.Linear1

Lean runs the classifier on the pixels of part 2 of the draws.
Written by benchmarks/images/images.py; do not edit.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- the classifier is right on 69 of these 75 draws. -/
theorem linear_right1 : drawn1.countP linearModel.value.right = 69 := by decide +kernel

end Organum.Images

import Images.Model
import Images.Images

/-!
# Images.Linear2

Lean runs the classifier on the pixels of part 3 of the draws.
Written by benchmarks/images/images.py; do not edit.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- the classifier is right on 69 of these 75 draws. -/
theorem linear_right2 : drawn2.countP linearModel.value.right = 69 := by decide +kernel

end Organum.Images

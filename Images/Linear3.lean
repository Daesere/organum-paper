import Images.Model
import Images.Images

/-!
# Images.Linear3

Lean runs the classifier on the pixels of part 4 of the draws.
Written by benchmarks/images/images.py; do not edit.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- the classifier is right on 72 of these 75 draws. -/
theorem linear_right3 : drawn3.countP linearModel.value.right = 72 := by decide +kernel

end Organum.Images

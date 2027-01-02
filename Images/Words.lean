import Lewis2026

/-!
# Images.Words

The words of the image demonstration: an image as a recorded value, what a model
answered about it, and a small classifier that is itself a definition, so that Lean
runs it on the pixels. The bound on a reader's error rate is the paper's own
(`ExactLowerAbove`, `exact_confidence`); nothing about it is special to images.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- the first `k` bytes of a number, lowest first. -/
def bytesOf : Nat → Nat → List Nat
  | 0, _ => []
  | k + 1, n => n % 256 :: bytesOf k (n / 256)

/-- a grey image. `bytes` holds one byte per pixel (0 black, 255 white), row by row
    from the top left, the first pixel in the lowest byte. -/
structure Image where
  rows  : Nat
  cols  : Nat
  bytes : Nat
  deriving DecidableEq

/-- an image's pixels, row by row from the top left. -/
def Image.pixels (im : Image) : List Nat := bytesOf (im.rows * im.cols) im.bytes

/-- an image with the digit its source says it shows. -/
structure Case where
  image : Record Image
  label : Record Nat

/-- what a model answered when it was shown an image: the answer as it came. -/
structure Reading where
  image : Record Image
  reply : String

/-- the digit an answer gives: the one digit character in it. An answer with no digit,
    or with more than one digit character, gives none. -/
def digitIn (reply : String) : Option Nat :=
  match reply.toList.filter Char.isDigit with
  | [c] => some (c.toNat - '0'.toNat)
  | _ => none

/-- a reading is right when it was made of this case's image and gives its label. -/
def readRight (c : Case) (r : Record Reading) : Bool :=
  decide (r.value.image.value = c.image.value) &&
    digitIn r.value.reply == some c.label.value

/-- how many of the cases, taken in order with their readings, were read right. -/
def rightCount (cases : List Case) (readings : List (Record Reading)) : Nat :=
  (cases.zip readings).countP (fun x => readRight x.1 x.2)

/-- how many readings give no single digit. -/
def unreadable (readings : List (Record Reading)) : Nat :=
  readings.countP (fun r => (digitIn r.value.reply).isNone)

/-! ## A classifier inside Lean -/

/-- a linear classifier. `weights` has one number per pixel, holding that pixel's ten
    weights side by side, 32 bits each, digit 0 lowest; `consts` holds the ten constants
    the same way. Side by side, one multiplication does all ten digits at once. -/
structure Linear where
  weights : List Nat
  consts  : Nat

/-- the ten sums side by side: each pixel times its ten weights, added to `a`. -/
def sums : List Nat → List Nat → Nat → Nat
  | p :: ps, w :: ws, a => sums ps ws (a + p * w)
  | _, _, a => a

/-- the first `k` 32-bit fields of a number, lowest first. -/
def fields : Nat → Nat → List Nat
  | 0, _ => []
  | k + 1, n => n % 4294967296 :: fields k (n / 4294967296)

/-- the position of the largest entry, the first one if several are largest. -/
def largestFrom : List Nat → Nat → Nat → Nat → Nat
  | [], _, at_, _ => at_
  | s :: ss, i, at_, top =>
    if top < s then largestFrom ss (i + 1) i s else largestFrom ss (i + 1) at_ top

/-- the digit a classifier gives an image: the one with the largest score. -/
def Linear.digit (m : Linear) (im : Image) : Nat :=
  largestFrom (fields 10 (sums im.pixels m.weights m.consts)) 0 0 0

/-- the classifier gives the case's label. -/
def Linear.right (m : Linear) (c : Case) : Bool := m.digit c.image.value == c.label.value

/-! ## The exact bound at 300 draws

`tailRow` looks each entry of a row up again, which is slow for long rows. `quickRow`
carries the entry before along, and is proved to be the same row. -/

/-- the row after `r` in the tail table; `before` is the entry to the left. -/
def nextRow (g h : Nat) : Nat → List Nat → List Nat
  | before, [] => [g * before]
  | before, x :: xs => (g * before + h * x) :: nextRow g h x xs

/-- row `n` of the tail table, one pass per row. -/
def quickRow (g h : Nat) : Nat → List Nat
  | 0 => [1]
  | n + 1 => let r := quickRow g h n; nextRow g h (r.headD 0) r

/-- the next row is one longer. -/
theorem nextRow_length (g h : Nat) (l : List Nat) (b : Nat) :
    (nextRow g h b l).length = l.length + 1 := by
  induction l generalizing b with
  | nil => rfl
  | cons x xs ih => simp [nextRow, ih]

/-- what the next row holds at `k`. -/
theorem nextRow_getD (g h : Nat) (l : List Nat) (b k : Nat) :
    (nextRow g h b l).getD k 0 = g * (b :: l).getD k 0 + h * l.getD k 0 := by
  induction l generalizing b k with
  | nil => cases k <;> simp [nextRow]
  | cons x xs ih =>
    cases k with
    | zero => simp [nextRow]
    | succ k => simpa [nextRow] using ih x k

/-- the quick row is the paper's row. -/
theorem quickRow_eq (g h n : Nat) : quickRow g h n = tailRow g h n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have hl := tailRow_length g h n
    apply List.ext_getElem
    · simp [quickRow, nextRow_length, ih, hl, tailRow_length]
    · intro k h1 h2
      have e : (nextRow g h ((tailRow g h n).headD 0) (tailRow g h n)).getD k 0 =
          (tailRow g h (n + 1)).getD k 0 := by
        have hk : k < n + 2 := by simpa [tailRow_length] using h2
        rw [nextRow_getD]
        simp only [tailRow, List.getD_eq_getElem?_getD, List.getElem?_map,
          List.getElem?_range hk, Option.map_some, Option.getD_some]
        cases k with
        | zero => cases tailRow g h n <;> simp
        | succ k => simp
      simp only [quickRow, ih] at h1 ⊢
      rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD,
        List.getElem?_eq_getElem h1, List.getElem?_eq_getElem h2] at e
      exact e

/-- the exact bound, worked out with the quick row. -/
theorem exactLower_quick (n k b d : Nat) : ExactLowerAbove n k b d ↔
    0 < d ∧ b ≤ d ∧ (quickRow b (d - b) n).getD k 0 * 40 ≤ d ^ n := by
  rw [quickRow_eq]; rfl

/-! ## Checks of the words on small inputs -/

/-- one digit is read whatever stands around it; none or several give no reading. -/
theorem digitIn_examples :
    digitIn "7" = some 7 ∧ digitIn "The digit is 0.\n" = some 0 ∧
    digitIn "" = none ∧ digitIn "1 or 7" = none ∧ digitIn "seven" = none := by
  decide +kernel

/-- pixels come out in the order they were stored. -/
theorem pixels_example : (Image.mk 2 2 0x04030201).pixels = [1, 2, 3, 4] := by decide +kernel

/-- ten scores side by side come out apart: pixels 2 and 3 with weights 5 and 7 for
    digit 0, and 1 and 4 for digit 1, give 31 and 14. -/
theorem sums_example :
    fields 2 (sums [2, 3] [5 + 1 * 4294967296, 7 + 4 * 4294967296] 0) = [31, 14] := by
  decide +kernel

/-- a reading of another image is not right, even when its digit is. -/
theorem other_image_not_right (i : Intake) :
    readRight ⟨⟨⟨1, 1, 5⟩, i⟩, ⟨7, i⟩⟩ ⟨⟨⟨⟨1, 1, 6⟩, i⟩, "7"⟩, i⟩ = false := by
  simp [readRight]

end Organum.Images

Prove the strongest claim you can about this challenge, in Lean 4. Mathlib is not available. The tactics intro, constructor, have, simp, omega and decide are.

{ENGLISH}

```lean4
{WORDS}
{LEAN}```

First work out, in a few short lines, which numbers to use for lo and hi. Then complete this theorem in a lean4 code block. The claim must be true, and the closer lo and hi are, the more it is worth. The most is earned if hi = lo + 1.

theorem claim : Between lo hi := by ...

A finished example, about another pair:

```lean4
abbrev Between (lo hi : Nat) : Prop :=
  harm lo ⟨"R02", 20, 9⟩ < harm lo ⟨"R01", 50, 4⟩ ∧ ∀ w ≥ hi, harm w ⟨"R01", 50, 4⟩ ≤ harm w ⟨"R02", 20, 9⟩
```
{WORKING}```lean4
theorem claim : Between 59 60 := by
  constructor
  · simp [harm]
  · intro w hw
    simp only [harm]
    omega
```

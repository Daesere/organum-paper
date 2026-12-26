Prove the strongest claim you can about this challenge, in Lean 4. Mathlib is not available. The tactics intro, constructor, have, simp, omega and decide are.

{ENGLISH}

```lean4
{WORDS}
{LEAN}```

Complete this theorem, with numbers in place of lo and hi. The claim must be true, and the closer lo and hi are, the more it is worth. The most is earned if hi = lo + 1.

theorem claim : Between lo hi := by ...

A finished example, about another pair:

```lean4
abbrev Between (lo hi : Nat) : Prop :=
  harm lo ⟨"R02", 20, 9⟩ < harm lo ⟨"R01", 50, 4⟩ ∧ ∀ w ≥ hi, harm w ⟨"R01", 50, 4⟩ ≤ harm w ⟨"R02", 20, 9⟩
```
```lean4
theorem claim : Between 40 75 := by
  constructor
  · simp [harm]
  · intro w hw
    simp only [harm]
    omega
```

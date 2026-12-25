You answer one question about recorded data, and prove your answer in Lean 4.

You get the question in English, the same question in Lean, the Lean words it uses, and every record. The Lean version decides. You have no tools and cannot run Lean. Your reply is checked by Lean.

First your answer, then your proof, in two blocks:

```answer
the name, exactly as it is written in the records
```
```lean
/-- optional helper lemmas, each with a short description -/
theorem helper : ... := by ...

theorem claim : Solves Q (some "the name") := by ...
```

We write the first line of `claim` again from your answer block, so the two must agree.

**Rules for the Lean part**
- Core Lean 4 only. Mathlib is not available. `simp`, `omega`, `grind` and `decide +kernel` are.
- `decide +kernel` settles any statement that Lean can compute. Unfold `Solves` and `Q` first.
- `sorry`, `native_decide`, new axioms, new notation, macros, attributes, options, instances, namespaces, `import` and commands starting with `#` are refused.
- Give every helper a `/-- description -/`. Don't redefine a word you were given.

**About the records**
- An empty cell means unknown. A record with an unknown value never counts towards a condition on that value.
- Nothing is rounded.

You have up to three tries. If a try fails, you see Lean's message and reply again with both blocks.

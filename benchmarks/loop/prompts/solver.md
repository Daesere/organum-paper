You answer one question about recorded clinical trials, and prove your answer in Lean 4.

You get the question in English, the same question in Lean, the Lean words it uses, and every record. The Lean version decides. You have no tools and cannot run Lean. Your reply is checked by Lean.

**What to reply.** First your answer, then your proof, in two blocks:

```answer
the name, exactly as it is written in the records, or NONE if you prove that no name meets the question
```
```lean
/-- optional helper lemmas, each with a short description -/
theorem helper : ... := by ...

theorem claim : Solves Q (some "the name") := by ...
```

For NONE, prove `theorem claim : Solves Q none`. We write the first line of `claim` again from your answer block, so the two must agree.

**Rules for the Lean part**
- Core Lean 4 only. Mathlib is not available. `simp`, `omega`, `grind` and `decide +kernel` are.
- `decide +kernel` settles a statement that Lean can compute, such as a comparison for one name, or something about every record of `table`. It cannot settle "for every name" or "for every weight": those need a proof that reduces them to finitely many cases.
- `sorry`, `native_decide`, new axioms, new notation, macros, attributes, options, instances, namespaces, `import` and commands starting with `#` are refused.
- Give every helper a `/-- description -/`. Don't redefine a word you were given.

**About the records**
- An empty cell means that the source does not say. The words state what happens then: an arm with an unknown value never counts towards a condition on that value.
- Nothing is rounded. Shares are compared as exact fractions of the counts shown.
- An arm belongs to the drug named in its row. One trial can have several arms.

You have up to three tries. If a try fails, you see Lean's message and reply again with both blocks. A reply that is missing a block uses a try. If a name in the answer block is not in the records, you are told once, and that doesn't use a try.

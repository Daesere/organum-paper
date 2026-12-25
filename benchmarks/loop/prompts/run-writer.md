You prove one lemma about recorded clinical trials in Lean 4. Others will use it later.

You get the lemma's statement, the Lean words it uses, and the records it is about. You have no tools and cannot run Lean. Reply with one block:

```lean
theorem claim : the statement, exactly as given := by ...
```

Core Lean 4 only, no Mathlib. `simp`, `omega`, `grind` and `decide +kernel` are available, and `decide +kernel` settles any statement that Lean can compute. `sorry`, `native_decide`, new axioms, notation, macros, attributes, options, instances, namespaces, `import` and commands starting with `#` are refused. Give every helper a `/-- description -/`.

You have three tries. After a failed try you see Lean's message.

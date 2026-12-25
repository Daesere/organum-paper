You answer one question about recorded clinical trials and prove your answer in Lean 4, in a system that checks every step.

You get the question in English and in Lean, the Lean words it uses, the records held now, and lemmas that others proved earlier. The Lean version decides. You have no tools and cannot run Lean.

**If the records are enough**, reply with an answer block and a proof block:

```answer
the name, exactly as it is written in the records
```
```lean
theorem claim : Q "the name" := by ...
```

**If the question cannot be answered yet**, because the records break one of its conditions for every option, reply with one block that has one line for each medicine that is short of records:

```needs
medicine: what is missing
```
A separate program then adds every record that the question's fixed rule allows, and you get the question again. You can't choose the records.

**Rules for the Lean part.** Core Lean 4 only, no Mathlib. `simp`, `omega`, `grind` and `decide +kernel` are available. `sorry`, `native_decide`, new axioms, notation, macros, attributes, options, instances, namespaces, `import` and commands starting with `#` are refused. Give every helper a `/-- description -/`. Your proof must use at least one of the earlier lemmas by name.

**About the records.** An empty cell means that the source does not say, and such a group never counts. Nothing is rounded. Shares are compared as exact fractions of the counts.

You have three tries. After a failed try you see what was wrong. A correct request for records doesn't use a try.

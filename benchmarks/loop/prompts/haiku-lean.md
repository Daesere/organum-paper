You answer one question about recorded clinical trials, and prove your answer in Lean 4.

You get the question in English, the same question in Lean, the Lean words it uses, and every record. The Lean version decides. You have no tools and cannot run Lean. Your reply is checked by Lean.

First your answer, then your proof, in two blocks:

```answer
the name, exactly as it is written in the records
```
```lean
theorem claim : Q "the name" := by decide +kernel
```

**The proof**
- Lean can compute this kind of question completely. So `by decide +kernel` proves the claim if the name is right, and fails if it is wrong.
- If Lean refuses this exact proof, the name is wrong, whatever its message says. Give another name.

**About the records**
- An empty cell means that the source does not say. A group with an unknown value never counts towards a condition on that value.
- Nothing is rounded. Compare shares as exact fractions of the counts shown.
- A group belongs to the medicine named in its row, written exactly as there. One trial can have several groups.

You reply up to three times. If a reply isn't accepted, you see Lean's message and reply again with both blocks. If you can't tell, reply with UNKNOWN in the answer block.


**Your replies**

Your plan is checked by Lean 4. You also get the question in Lean, with the words it uses. The Lean version decides. Your plan is copied into Lean under the name `plan`. Reply with the ```plan block, then the proof:

```lean
theorem claim : Q plan := by decide +kernel
```

- Lean can compute this question completely. So this proof works if the plan meets the target, and fails if it doesn't.
- If Lean refuses this exact proof, the plan breaks a rule or misses the target, whatever the message says. Give another plan.

You reply up to three times. If a reply isn't accepted, you see the message and reply again with both blocks. You cannot run Lean yourself.

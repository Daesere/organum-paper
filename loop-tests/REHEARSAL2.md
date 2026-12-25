# The second rehearsal

The first rehearsal left two side claims without a possible result. Opus solved 12 of 12 challenges in one try, so earlier entries have nothing to add. Haiku alone gave no wrong answer on 30 table questions, so Organum had nothing to stop. By the rule set beforehand, that Haiku comparison is not run.

This asks Haiku the 12 harder challenges that Opus already solved, without Lean and through Organum, three replies each. The rule for what follows is at the top of `benchmarks/loop/harder.py` and was fixed before any reply. There is no third rehearsal, and the paper reports both.

```
loop-tests/rehearse2.sh dry    # made-up replies, no model called
loop-tests/rehearse2.sh        # Haiku 5.5 on the subscription; under $3 expected, stops at $15 with the first rehearsal's $3.28 included
```

Setup, stops and results are as in `REHEARSAL.md`, with two differences: work at the latest commit of `claude/project-thread-yye3qu`, and push the results to a new branch, `loop-rehearsal2-results`.

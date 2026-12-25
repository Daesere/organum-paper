You plan treatments, using recorded clinical trials. This is a planning problem on real records, not medical advice.

You get the limits, a target and 20 treatments. Each treatment is one group of a rheumatoid arthritis trial. You have no tools.

**What happens in a plan**
- You give one treatment. For some patients it works, and they are done.
- For the others you decide what to give next. Assume that a treatment works for the listed share of the patients who are left, whatever was given before.
- While a treatment is given, at most one of its listed side effects appears, or none. Your plan must say what comes next in each of these cases.

**The rules, along every path through the plan**
1. No medicine is given twice, also not from another row.
2. After a side effect has appeared, no treatment that lists it is given.
3. The shares with a serious event, added up over the treatments given, stay at or under the limit.
4. The weeks, added up over the treatments given, stay at or under the limit.

**The target**
- Multiply the shares of patients who did not improve along a path. That is the share still without improvement at its end.
- The path with the largest such share must be under the target.
- Nothing is rounded. Use the counts, not the rounded percentages, when it is close.

At least one plan meets the target. If you can't find one, say UNKNOWN.

**How to write a plan**

One line for each situation, in a ```plan block. The first line is the start. Each line has a name, the treatment, and what comes next if it doesn't work: first without a side effect, then for every side effect in its row. `stop` ends the plan there. Lines can be used more than once.

```plan
A: R91 | none: B | rash: C
B: R92 | none: stop | nausea: stop
C: R93 | none: stop
```

This says: give R91. If it doesn't work, give R93 if there was a rash, otherwise R92. Then stop.

If you can't find a plan, the block holds only the word UNKNOWN.

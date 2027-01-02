# Was Lean ever the limit? Rules, written before looking

Asked on 2026-12-26, after the results of Fig. 1 and after the causes were sorted (`results.md`). Exploratory. The one who applies the
rules is the same model that made the labels (Claude Opus 5.6); no person checks it. It has seen every claim before.

**Question.** For each of the 114 claims: is there something that the claim says, that a careful person with the paper could check against
observations, and that no Lean statement about records can say?

Each claim gets one answer:

| Answer | Rule |
|---|---|
| **Lean** | The paper or the sentence says what observations would settle the claim (or a part of it), and that cannot be written as a Lean statement about records, however good the reader. |
| **borderline** | It can be written in Lean only with something that Organum v0.2.0 does not have or does not allow (mathematics missing from its library, a premise that is not a record, a kind of data it has no record for); or it is arguable whether a statement about records says what the sentence says (cause, possibility, what someone meant). |
| **no test** | Nothing in the sentence or the paper says what would settle the claim or the part that is missing, so a careful person could not settle it either. |
| **not the limit** | A Lean statement about records can say all that the claim says. |

- A claim with a missing part is sorted by that part.
- If two answers fit, the first in the table counts.
- *Demonstrated* is noted apart: the reader wrote a theorem and both judges accepted its statement. For all others, "not the limit" is an opinion about
  a statement that nobody has written.

**What a count of zero could show.** Any test that a program can run on records is a Lean statement, almost by definition (`test_is_statement`). So
a zero under **Lean** is close to certain from the start, and is no strong evidence. The borderline and "no test" cases, and the demonstrated ones, carry the information.

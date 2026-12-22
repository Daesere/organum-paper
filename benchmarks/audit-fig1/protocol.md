# Author audit of Fig. 1: protocol

Written and committed on 2026-12-22, after the run and its published totals, and before the sample was drawn,
the audit set was built, or any individual verdict was read for this audit.

**Status: post hoc.** This audit was not in the pre-registration (`targets.md` items 15 to 17 say "no human audit").
It was added after the Fig. 1 results were known, on the advice of an outside review. The locked primary result
(both-judges pass rate 0.246, 95% interval 0.069 to 0.423, 59 papers) stays as it is, and nothing here replaces it.

**Auditor.** Thomas Lewis, the paper's author. He is not an expert in most of the fields covered, he designed the
method being checked, and he has seen the totals. So this is an *author audit*: neither independent nor expert.

## Question

The two judges disagree widely (0.483 against 0.271 of papers' claims passed). On the claims where they disagree, which one
does the author side with? And what share of all frozen claims does the author find faithful?

## What is audited

Counts from the saved verdicts (`runs/fig1/papers/*/judge.json`, gate; `judge-headline.json`, headline):

| Stratum | Claims | Audited |
|---|---|---|
| Gate judge passes, headline judge does not | 28 | all 28 |
| Headline judge passes, gate judge does not | 3 | all 3 |
| Both pass | 28 | 5, at random |
| Neither passes | 51 | 9, at random |
| No file to judge | 4 | none |
| **Frozen claims** | **114** | **45** |

- The 4 claims with no verdict come from 2 papers whose file never compiled, so neither judge ruled on them and there
  is no theorem to audit. They stay failures, as in the locked result.
- The 14 agreements are split between the two kinds in proportion to their sizes.
- **Draw.** Seed `20261222`. In each agreement stratum, claims are sorted by paper id and then by their position in the
  frozen list, and `random.Random("20261222:<stratum>").sample` takes 5 or 9. The 45 are then shuffled with
  `random.Random("20261222:order")`. No item is replaced or dropped, whatever it looks like.

## Blinding

- The set never shows a verdict, a judge's reason, whether an item is a disagreement, or whether its file joined the
  library. Library words are shown without naming the file they come from, since only files the gate passed are there.
- The auditor knows from this protocol that 31 of the 45 are disagreements, but not which.
- No answer key is written. `score.py` recomputes the strata from the saved run. The key is therefore `runs/fig1/`:
  the auditor does not open that folder (nor `report.md` and `summary.md` in it) until every answer is in.
- The auditor may have met a verdict during the run. Each item asks this, and such items are counted in the report.
- Claude, which builds the set, writes the plain accounts from the Lean alone, without reading the verdicts of any item.

## What each item shows

The claim sentence; the paper's title, link and abstract; the passages the reader quoted for the records in question;
the theorem's statement with every definition and record it uses; the "not stated" marks, or the reader's reason where it
wrote no theorem; and a plain-language account of what the theorem states, labelled as machine-written. The account
describes the Lean and does not compare it with the claim. If the two differ, the Lean decides.

The passages were chosen by the reader, so they can miss what the reader missed. The paper itself is linked, and
the auditor opens it whenever the passages do not settle the item, always before accepting a "not stated".

## The standard

It is the judges' own (`reader/judge.md`). A claim is **faithful** only if all of these hold:

1. each record says exactly what the paper reports: value, unit, subject, condition, method and source, nothing added
   and nothing guessed;
2. no value taken from the paper appears in a word or in the theorem without being in a record (the claim
   sentence's own content, thresholds it states, helper strings and proof constants do not count);
3. the theorem says what the claim sentence says, no stronger and no weaker (a proved negation is faithful only if the
   records really refute the claim);
4. for each word marked "not stated", the paper gives no test for it, including a cited standard or reference range;
5. where there is no theorem, the paper gives no criterion by which the claim could be stated without changing its meaning.

**One difference in scope.** The judges ruled on every record in a paper's file, up to 80, and one bad record failed the
claim even if its theorem did not use it. The author checks only the records the theorem depends on (as listed by Lean),
and none for a claim with no theorem. The analysis reports the effect of this difference.

## Answers

One per item: **faithful**, **not faithful** or **can't tell**. "Not faithful" also takes at least one reason (a record is wrong;
paper value outside a record; theorem stronger; theorem weaker; theorem says something else; a "not stated" is wrong).
"Can't tell" says whether the field or access to the paper is the obstacle. Notes are free. Answers may be changed until the
set is scored; after that they are final. The auditor asks no model for an opinion on an item.

## Analysis

Fixed here and done by `score.py`:

1. **Disagreements (all 31, so no sampling error).** How often the author sides with the gate judge, with the headline judge,
   or can't tell; also split into the 28 and the 3.
2. **Author rate over the 114 frozen claims.** Disagreements are oversampled, so a raw share of the 45 is never reported as
   a rate. Each stratum is weighted to its real size:
   `(faithful among the 31 + 28 x share of the 5 + 51 x share of the 9 + 0 for the 4) / 114`.
   Given twice: every "can't tell" as not faithful, and every one as faithful. The same estimate on the paper scale of
   the primary result (mean paper score over 59 papers) is given beside it.
3. **Interval.** 95%, for the sampling of the two agreement strata only: an exact hypergeometric interval at 97.5% in each,
   combined by the union bound, from the low reading's lower end to the high reading's upper end. It covers what the author
   would have answered on all 110 judged claims. It does not cover the author's own errors, or other papers.
4. **Each judge, and the both-judges rule, against the author.** Weighted estimates of agreement, of claims passed that the
   author finds unfaithful, and of claims failed that the author finds faithful. "Can't tell" is left out and counted.
5. **Scope.** Among audited claims a judge failed, how many it failed only for records outside the theorem's own; and item 1
   again with each judge's verdict restricted to the records the author checked.
6. **Reasons** for "not faithful", as counts, and the number of items whose verdict the author had seen before.

If the audit stops early, unanswered disagreements count as "can't tell", the agreement strata use the items answered (the order
is random), and the report says it is incomplete. A stratum with no answer has no estimate and is given its full range.

There is no pass/fail threshold. The result is reported whichever judge it favours, including if it lowers the rate.

# Why claims failed in Fig. 1: rules for sorting the causes

Written and committed on 2026-12-23, before any individual verdict or judge's reason was read for this. The published totals were known,
and so was the Lean of the 45 claims in the author audit (`../audit-fig1`), for which Claude had written plain accounts.

**Status: post hoc and exploratory.** One sorter, a model (Claude Opus 5.6) of the same family as the reader and the gate judge. The locked result does not change.

**Question.** What failed in the claims that did not pass, what was the main reason, and does it limit what could be formalised?

**Sealed.** The author is doing a blind audit of 45 of these claims. No result of this sort (count, example or main reason) is written here, in the project's
files or in any message until the author's answers are exported. Only this file is public before that.

## What is sorted

Every frozen claim that did not pass both judges: 28 passed by the gate judge only, 3 by the headline judge only, 51 by neither, and 4 whose
paper has no file that compiles. 86 of 114. For each: the paper's text, the Lean, the reader's reasons, both judges' reasons.

## Step 1: each objection

An objection is one thing a judge ruled unfaithful, or one piece of data it listed as outside the records. The same objection from both judges counts once.
Each gets a kind, and a ruling checked against the paper's text and the Lean: **holds**, **mistaken** or **unclear**.

| Kind | Rule |
|---|---|
| not compiled | The paper has no file that compiles, so nothing was judged. |
| wrong "cannot be stated" | The reader wrote no theorem, and the objection is that the paper does give a criterion. |
| wrong "not stated" mark | There is a theorem, a word is marked "not stated", and the objection is that the paper gives a test for it. |
| data | A record is wrong (value, unit, subject, condition, method, source), or data from the paper is in no record. |
| theorem weaker | The theorem leaves out part of the claim, including a part lost to a "not stated" mark. |
| theorem stronger | The theorem says more than the claim. |
| theorem says something else | Neither weaker nor stronger: other subject, comparison or quantity; or a condition on what the authors wrote instead of what the sentence says. |
| definition | A word's definition does not match what the paper means by the term, and this is what makes the theorem or record wrong. |
| other | None of these; said in words. |

If two kinds fit, the first that applies of: definition, wrong mark, something else, stronger, weaker, data.

An objection is **mistaken** if the paper's text or the Lean contradicts it, or if the standard (`../reader/judge.md`) says it is not a violation.
It is **unclear** if both readings are defensible.

## Step 2: the claim's main cause

1. Not compiled, if it did not compile.
2. If no objection holds or is unclear: **judge mistaken**.
3. Otherwise the objections that hold; if none holds, the unclear ones. Among these, an objection to the theorem, to a mark or to "cannot be stated" comes before
   one to a record, because repairing the records would leave the claim failed. Among several to the theorem, the one whose repair changes the statement most.
4. A claim whose only standing objections are to records its theorem does not use is main cause **data**, flagged *outside the theorem*.

All standing causes are kept beside the main one, and both counts are reported.

## Step 3: what limits it

Two separate questions, because the standard lets a claim without a criterion pass, if the reader says so.

**Could a better reader have passed?** *Yes*: the paper's text holds what the repair needs, and the place is noted. *No*: it does not. *Unclear*.

**Does the claim have a precise criterion?**

- *yes*: the sentence, or the paper, says what observations would make it true or false (a comparison, number, test or defined term);
- *part*: the main statement has one, but at least one word that matters has no test in the sentence or the paper ("significant" without a test, "important");
- *no*: what it asserts is an evaluation, a recommendation, an aim, or a general or causal statement for which neither gives a test.

"No" is about this sentence in this paper. It does not say that nobody could give a criterion.

**Mark**, from the two: *reader* (a better reader could plausibly fix it, and the criterion is "yes"); *partly the claim* (criterion "part"); *the claim* (criterion "no");
*the paper* (criterion "yes", but data the theorem needs is not in the text); *pipeline* (not compiled, judge mistaken).
A pipeline case gets a criterion answer too, so that the second question is answered for all 86. The same question is answered for the 28 claims that passed,
because a claim can pass by saying that it has no criterion.

## Step 4: how sure

Each main cause and each criterion answer is **sure** (the text settles it), **likely** or **a guess**. After the first pass, every claim is sorted
again from the start without looking at the first answer, in another order, and the share that agrees is reported. Differences are settled on a third look, and are at most "likely".

## After the audit

Where the author answered an item, the author's answer decides over the judges and over this sort: *faithful* moves the claim to **judge mistaken**; *not faithful* keeps it failed, with the
author's reasons deciding between the kinds above; *can't tell* changes nothing. The counts are given before and after this, with the number that changed. An audited claim that both judges
passed and the author finds not faithful is added as a failure and sorted by the author's reasons.

## What this can and cannot show

It can show what held back these claims, with this reader and these judges. "Could in principle be formalised" is a wider statement than 114 sentences can settle, and a claim without a
criterion limits what a formal statement can say of it in any language, not only in Lean. The report says so.

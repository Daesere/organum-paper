# Fig. 1b audit: protocol

Fixed before the Fig. 1b run: its sha256 is in `../frozen-1b.json`, and `build.py` refuses to run if it changed.

**Auditor.** Thomas Lewis, the paper's author: not independent, not an expert in most of the fields covered.
Optional second auditor: anyone who has not seen the run, on the 15 items described below.

## The question

When Organum accepts a claim from this frame, how often is it faithful? And what share of claims does it accept?

## Accepted, decided by the pipeline before anyone looks

A scored (frozen) claim is **accepted** when its paper's file compiled, the claim has a theorem, and both the gate judge
(Sonnet) and the headline judge (GPT-6.3 Astra) pass it. The library's join gate uses the same judges: a file joins when
every scored claim of it passes both (`read.py --join both`). Everything else is not accepted and is counted on its own
line: a refusal, a file that did not compile, a claim with no theorem ("not stated", passed or not), and a claim rejected
by either judge.

## What is reported

- **Precision** (headline): the share of audited accepted claims the auditor finds faithful, with its exact two-sided 95%
  interval (Clopper-Pearson). "Can't tell" counts as not faithful, and the count is given.
- **Coverage** (beside it): accepted claims over all scored claims of the papers read, refused papers included.
- **On their own lines:** refusals, files that did not compile, "not stated" answers, rejections by each judge.
- **Secondary:** the both-judges pass rate with its Azuma-Hoeffding interval (Fig. 1's primary result), the share of the
  mixed-in rejected claims the auditor finds faithful, and, with a second auditor, raw agreement and Cohen's kappa.

## The sample

Seed `20261227`. Computed by `build.py` from the saved run, after the run and both judges have finished:

1. For each paper with at least one accepted claim, one of them by `random.Random("20261227:<paper id>").choice` over its
   accepted claims in frozen order. From these papers, 25 by `random.Random("20261227:accepted").sample` over the paper
   ids in sorted order. If fewer than 25 papers have one, all are taken.
2. Rejected claims to mix in: claims with a theorem in a compiled file, both verdicts present, and not accepted, from
   papers not already taken. One per paper (`random.Random("20261227:<paper id>:rejected").choice`), then 8 papers by
   `random.Random("20261227:rejected").sample`. If fewer than 8, all are taken.
3. The items are sorted by key and shuffled with `random.Random("20261227:order")`. None is replaced or dropped.

The auditor knows from this protocol that about three in four items are accepted, but not which.

## Blinding

The set shows no verdict, no judge's reason, nothing about acceptance, and nothing about the library's files: words
from the library are shown without the file they come from, and other papers' ids are replaced by "library". There is
no answer key file: `score.py` recomputes acceptance from the saved run, so the run folder is the key and the auditor
does not open it, nor `report.md`, until every answer is in.

## What each item shows

The claim; the paper's title, date, link and abstract; its full source text with the claim and the reader's quoted
passages marked; the theorem's statement with every definition and record it uses; the "not stated" marks, if any. The
standard is Fig. 1's audit standard (`../audit-fig1/protocol.md`, "The standard"), restricted, as there, to the records
the theorem uses. The auditor asks no model about an item. Answers: faithful, not faithful (with a reason) or can't tell.

## Second auditor (optional)

15 items, drawn from the set with `random.Random("20261227:second").sample`, in the same order and with the same page.
Thomas's answers stay the primary ones.

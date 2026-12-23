# Fig. 2(b) search pilot: a short request whose answer needs search (DRAFT, nothing built, locked or run)

Asked by Thomas on 2026-12-23: chaining that is *needed* to answer, not spelled out. On the same day he
ruled out DDInter, because the evidence must live inside Organum. **This draft now uses option B: only the
ClinicalTrials.gov records we already have.** Option A (FDA labels) was checked and is compared below. The
earlier DDInter version is kept at the end, for the record only.

## The task (option B)
A patient has N conditions. For each condition, the model must choose one of the listed trial arms so
that:
- every chosen arm's trial showed the drug works;
- no two chosen arms both list the **same non-serious side effect** in x% or more of patients (the
  "stacking" rule; x is 5%, 7.5% or 10%);
- the **sum of their serious side-effect shares** stays at or under a cap (5% to 20%);
- among the combinations that qualify, the **sum of shares with any non-serious side effect** is
  lowest.

If no combination qualifies, it must say so. Every fact used is a field of the trial records already in
Organum (`events`, `saeRate`, `otherAeRate`, `favours`). The two rules make the search necessary: one
clashes pairwise and the other caps the whole combination. Neither is spelled out as steps.

## Examples (plain English)
1. **Broad.** *A patient has type 2 diabetes, high blood pressure, depression and rheumatoid
   arthritis.* "For each condition, choose one of the listed arms whose trial showed the drug works.
   Don't choose two that both list the same side effect in 5% or more of patients. The serious
   side-effect shares of your choices must add up to at most 15%. Of the combinations that qualify,
   give the one whose shares of patients with any non-serious side effect add up to the least, or say
   that none qualifies." The model sees 36 arm records, 9 per condition.
2. **Narrow.** *A patient has migraine and depression.* The request is the same, but at 10% for the
   shared side effect and at most 10% in total for serious ones. The model sees 36 records, 18 per
   condition.

## Rebuilt on corrected records (2026-12-23)
The first build (runs/fig2b-combo) used arm records whose adverse-event group could be a follow-up,
extension or switched-over group (tables.py kept the last matching group). Thomas stopped that run;
it is discarded unscored. The pilot was rebuilt on fig2b/arms-v2.jsonl with a new seed (20261229) in
runs/fig2b-search2; the rules below are unchanged and its numbers are in runs/fig2b-search2/PILOT.md.

## Built (2026-12-23, offline only: no model calls, not locked; first build, superseded)
Code: `fig2b/combo.py` (tasks, Lean, plain English), `fig2b/combo_run.py` (the three arms and the score),
`fig2b/combo_test.py` (offline checks). Tasks: `runs/fig2b-combo/tasks.json` (60 tasks, 485 arm records
from the complexity test's table, seed 20261228).

**The shared side-effect rule says "both list".** Records name a non-serious event only at or above the
trial's reporting threshold, so a missing event is "not listed", never "zero". The request says so in
words, and the Lean word `stacks` is true only when both records list the event at x or more.

**Dead end, defined.** Run a depth-first search over the conditions in the order the task lists them, and
within a condition over its records in the order shown. Skip a record whose trial did not show the drug
works (not counted). Adding a record to the partial choice counts as one dead end when the choice then
breaks a rule: it both-lists an event at x or more with a record already chosen, or the serious shares so
far add up to more than the cap. A dead end is not extended. The search is exhaustive: it does not stop at
the first answer and does not prune on the total being minimised. The count therefore depends on the
shown order, which is fixed in tasks.json and is the order the model sees.

**Dead ends vary within a number of conditions as well as across it.** 2 sizes × 2 bands × 15 tasks:

| conditions | band | dead ends (min / median / max) | tasks with no answer |
|---|---|---|---|
| 3 | low (≤ 40) | 6 / 27 / 40 | 4 |
| 3 | high (≥ 200) | 206 / 288 / 560 | 4 |
| 4 | low (≤ 80) | 14 / 52 / 80 | 4 |
| 4 | high (≥ 400) | 413 / 516 / 1,244 | 4 |

Three conditions "high" has more dead ends than four conditions "low", so a later locked test can tell
the two apart. The bands were set from 150 random draws per size (quartiles 51 / 199 with three
conditions, 108 / 383 with four), not from any model. Overall span is 207-fold. Every task shows 36
records.

**Tasks fixed so the rules matter** (generator rules, no model): with an answer, picking the arm with the
fewest side effects in each condition must break a rule; rounding in the shown table can't change a
verdict (no listed share within 0.05 points of x, no combination's serious total at the cap, and the best
total beats the next by more than the shown rounding).

Measures saved per task: dead ends, search space (1,728 or 6,561), working space, qualifying
combinations, decoys and Z3 conflicts.

## Feasibility of option B (checked here on 300 random draws, no model)
- **Dead ends**: partial choices that break a rule, in a plain depth-first search in a fixed order.
  With 36 records shown, they range from 10 to 438 between the 10th and 90th percentiles, and they
  rise with the number of conditions (median 16, 72, 291 and 207 for 2, 3, 4 and 5 conditions). That
  is more than the two orders of magnitude we wanted.
- About 7% of draws have no qualifying combination. The generator will set 1 in 4 on purpose.
- **Z3 conflicts** (the ZebraLogic measure) stay tiny at this size, at most about 24. The solver's
  preprocessing resolves most of the search, so Z3 conflicts are reported but are not the main
  measure. **Dead ends are the branching number.**
- **Decoys**: whole combinations that score better than the answer but break exactly one rule. Most
  draws have none, and a few have hundreds, so the generator can vary them.
- **Realism**: "not two drugs that both commonly cause nausea, keep the total serious risk low, and
  the fewest everyday side effects" is a question a patient or doctor might ask. The one
  simplification is adding up shares from different trials. That is the stated requirement, and it
  is never presented as clinical advice.

## Option A (FDA labels) compared
- **Licence**: openFDA is CC0. The labels can be fetched here now. I fetched 36 labels for the
  approved drugs of these five conditions.
- **Coverage**: under the literal rule ("the interactions, contraindications, boxed warning or
  warnings section of A's label names B or B's listed class"), only **14 of 513 cross-condition pairs
  (2.7%)** clash. Labels mostly name classes in their own words, such as "NSAIDs", "serotonergic
  drugs" or "strong CYP3A4 inhibitors", and those don't match openFDA's class fields word for word.
  Reaching a useful density needs a mapping from label wording to drug classes. That is a
  formalisation step of its own, with its own measured faithfulness.
- **Records**: a search by name can return combination products (metformin returned a
  metformin–sitagliptin label), so each drug would need its label chosen by fixed rules.
- **Verdict**: A is possible but needs a reader we haven't built. B needs nothing new, so B comes
  first. A could follow once a label reader exists inside Organum.

## Measures, named in advance
These are the dead ends (primary), search space, Z3 conflicts, decoys, the number of conditions, and
the clashing pairs among qualifying arms. With 36 records shown every time, they vary through the
number of conditions, the share threshold and the cap.

## Lean (we write the requirement in advance)
These words are defined in the task file, so `Lewis2026.lean`, frozen by the 2(a) lock, is unchanged:
- `combos`: every choice of one arm per condition;
- `stacks x a b`: some event is listed at x or more in both arms;
- `okC`: no stacking pair, and the serious shares add up to at most the cap;
- `best`: the answer qualifies, and no qualifying combination has a lower total;
- `none`: no combination qualifies.

The kernel goes through every combination, using only the standard axioms. On test data it took 9 s for
7,776 combinations and 39 s for 32,768. Proving "none" costs the same. Tasks here go up to about 2,000
combinations.

## Arms (Haiku, 60 tasks, one answer per task)
1. **Alone**: one answer.
2. **Self-check**: asked twice more to recheck, with no feedback (3 attempts).
3. **Gated**: each answer is proved against the whole requirement. A failure gets only "not proved
   right", with up to 3 tries and then abstain.

The gate is expected to help most where dead ends and decoys are many.

## Go / no-go (fixed before the pilot runs; judged only on how often the model alone fails)
**GO** to a locked test if all three hold:
- (a) Haiku alone is wrong on 10 to 48 of the 60 tasks.
- (b) Every reference answer, best or none, is kernel-proved.
- (c) The source supports the branching: across the 60 tasks, dead ends span at least 100-fold, the
  high band of each size has at least 5 times the median dead ends of its low band, and at least 15
  tasks have no qualifying combination. (Met by construction: 207-fold, 10.7× and 9.9×, 16 tasks.)

Otherwise **NO-GO**: report it in one sentence. Whether more dead ends mean more slips is judged
only in a locked test.

## Cost
About 60 tasks × (1 + 3 + up to 3) calls at the locked run's Haiku rates comes to **about $3** at list
price, and under an hour.

---
## Earlier version (DDInter; ruled out by Thomas, kept for the record)
## The task
A patient has N conditions. For each condition, the model must choose one of the listed trial arms so
that:
- every chosen arm meets the evidence requirement;
- no two chosen drugs interact at the given level;
- the total serious side effects are as low as possible.

If no combination qualifies, it must say so. The request is three sentences long, but answering needs
search, backtracking, and an argument that the answer is best (or that no answer exists). The request
never lists steps.

## Examples (plain English)
1. *A 68-year-old has type 2 diabetes, high blood pressure and depression.* "For each condition,
   choose one of the listed arms. Its trial must have shown the drug works, measured the outcome
   within 26 weeks, and admitted patients aged 68. No two of the chosen drugs may have a moderate or
   major interaction in the interaction table. Of the combinations that qualify, give the one with
   the lowest total share of patients with a serious adverse event, or say that none qualifies."
   The model sees 24 arm records (8 per condition) and the interaction table for every pair of drugs
   among them.
2. *A 70-year-old has type 2 diabetes, high blood pressure, depression, rheumatoid arthritis and
   migraine.* The request is the same, with 24 records (about 5 per condition). This kind of task can
   be built so that no combination qualifies. For example, every migraine arm that qualifies could
   interact with the chosen arthritis drug or with every qualifying antidepressant. (The NSAID and
   methotrexate interaction and the serotonergic interactions are the kind meant; which pairs actually
   apply depends on the interaction table.)

## Data
- **Trial records**: the 2(b) table (673 arms with serious adverse event counts). Five conditions fit
  together as one patient: diabetes, high blood pressure, depression, rheumatoid arthritis and
  migraine. Leaving out investigational codes, which no interaction source covers, gives these
  approved regimens: diabetes 39, blood pressure 13, depression 7, arthritis 9, migraine 6. That is
  enough for 2 to 5 conditions with 4 to 8 candidates each, but the small conditions (migraine and
  depression) repeat across tasks.
- **Interactions**: DDInter 2.0 ([site](https://ddinter2.scbdd.com/); data under CC BY-NC-SA 4.0,
  per [the BioThings DDInter repo](https://github.com/biothings/DDInter)). It covers approved drugs,
  with levels Major, Moderate and Minor. The licence allows academic, non-commercial use, and the
  share-alike term applies to the interaction subset we publish. TWOSIDES
  ([tatonettilab.org/offsides](https://tatonettilab.org/offsides/)) holds mined statistical
  signals, not curated levels, so it is less suited. NLM's RxNav interaction API was retired in 2024.
- **Access**: ddinter2.scbdd.com is not on this container's network allowlist. Either Thomas
  downloads the CSV files once (they are small), or the host is added. The files are hashed and
  entered as observations.
- **How artificial it is**: it is a stylised prescribing task. A real choice weighs much more than
  one trial per drug. As a test of whether an answer meets a stated requirement it is fair, and it is
  never presented as clinical advice. The real unknown is the **interaction density** among these
  roughly 70 regimens. If it is too sparse, conflicts can't be varied without contrived picks. That
  can only be checked once the table is here.

## Complexity, varied while holding the records shown fixed (24 per task)
- **Measures named in advance**:
  - search space, the product of the candidates per condition;
  - **Z3 conflicts**, as in ZebraLogic ([arXiv 2502.01100](https://arxiv.org/abs/2502.01100)), which
    are the failed guesses the solver makes on a fixed encoding, with the seed fixed (z3-solver 5.5,
    installed here);
  - backtracks of a plain depth-first search in a fixed order;
  - the number of conditions;
  - interacting pairs among the qualifying candidates.
- **How they vary**: through the number of conditions (2 to 5), how many candidates qualify, and which
  interactions bind. The aim is conflicts spread over at least two orders of magnitude across the 60
  tasks, with 1 task in 4 having no qualifying combination.
- **Primary measure for the later locked test**: Z3 conflicts, the closest to Thomas's branching
  number. It is not judged on the pilot.

## Lean (we write the requirement in advance)
Each arm record carries the drugs of its regimen as numbers. The interaction table is a list of
pairs. The words are:
- `combos`: every choice of one arm per condition;
- `okC`: no interacting pair;
- `total`: the sum of serious adverse event shares;
- `best cs I ans`: ans is a combination, it qualifies, and no qualifying combination has a lower
  total;
- `none cs I`: no combination qualifies.

The kernel checks optimality or impossibility by going through every combination, using only the
standard axioms (propext, Classical.choice, Quot.sound). Timed here on test data:

| conditions × candidates | combinations | kernel time |
|---|---|---|
| 5 × 6 | 7,776 | 9 s |
| 6 × 6 | 46,656 | 25 s |
| 5 × 8 | 32,768 | 39 s |

Proving that no combination qualifies goes through the same combinations, so it takes the same time.

With 24 records shown, the largest search space is about 5^5 = 3,125, so every check takes seconds.

## Arms (Haiku, 60 tasks, one answer per task)
1. **Alone**: one answer.
2. **Self-check**: asked twice more to recheck, with no feedback (3 attempts).
3. **Gated**: each answer is proved against the whole requirement. A failure gets only "not proved
   right", with up to 3 tries and then abstain.

The gate is expected to help most where conflicts are many, because there a wrong combination looks
fine unless every alternative is checked.

## Go / no-go (fixed before the pilot runs; judged only on how often the model alone fails)
**GO** to a locked test if all three hold:
- (a) Haiku alone is wrong on 10 to 48 of the 60 tasks.
- (b) Every reference answer, best or impossible, is kernel-proved, and the conflicts span at least
  two orders of magnitude.
- (c) DDInter's licence and coverage hold: at least 30% of the candidate drug pairs across
  conditions are listed at Moderate or Major. If fewer are, the tasks can't vary conflicts honestly.

Otherwise **NO-GO**: report it in one sentence. The effect of conflicts is not judged on the pilot.

## Cost
About 60 tasks × (1 + 3 + up to 3) calls, at the locked run's Haiku rates, comes to **about $3** at list
price and under an hour, with the parallel runner (resumable, as before).

## To build after approval
The DDInter files (from Thomas), a task generator with the conflict measures, the Lean words above
with reference proofs, and a whole-task runner with alone, self-check and gated arms (a new file; the
locked runner stays unchanged).

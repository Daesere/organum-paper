# Fig. 2(b) search pilot: a short request whose answer needs search (DRAFT, nothing built, locked or run)

Asked by Thomas on 2026-12-23: chaining that is *needed* to answer, not spelled out. This replaces the
graph pilot (`runs/fig2b-graph`, paused), whose tasks wrote the steps out.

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

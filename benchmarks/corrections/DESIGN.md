# A correction, and what falls: design

Written 23 Dec 2026, before any part was run. This is a demonstration we constructed on saved answers. It is
not an experiment on model behaviour, and no model is called.

## The correction is real
`fig2b/tables.py` read some adverse-event counts from the wrong participant group. When a trial posts several
groups for one arm, it kept the last title match, which can be a small follow-up or switched-over group.
`real_corrections.py` finds these by a fixed rule and reads the right group from the same saved source.
- **Clear errors:** the group used differs from the randomised arm's group by more than 20% in patients at
  risk (or had none). 47 of 722 records, 39 of them among the 673 used by the locked Haiku run.
- **Not corrected here:** 23 more records took the same patients over a longer period (week 104, not 26).
  That is a choice about the definition, so it is left alone.
- **Worked example:** NCT01419197, trastuzumab emtansine, 19/94 → 102/403. Chosen because the error is easy to
  see and the arm was picked by saved decisions; chosen before its effect on any decision was computed.

## What is taken from the locked run, and what is added
- Taken: every answer the kernel accepted in the gated arm (342 decisions), its requirement and its records.
- Added: each trial arm becomes a named `Record`. In the run, the gate wrote record values straight into the
  statement, so its proofs could not be traced to records by name. Every decision is therefore proved again
  from named records before anything is corrected.
- In a multi-step task, each step is a claim about the list the previous step kept, and the decision is
  proved from all its steps.

## Changes made before the correction was run
The table's owner checked the error against the source and settled a corrected table (`fig2b/arms-v2.jsonl`,
72 records). It also corrects the longer-window records left alone above, and two whose own counts are not
posted. We use that table. 58 of its corrected records are in the Haiku run with a changed value, not 39. The
guess below was written for 39.

## The steps
1. **Before:** all 342 decisions prove from named records. Certificates (Organum's own `Entries.lean`, which
   reads the kernel's data) list each decision's records.
2. **Correct:** add the replacement record and a `Retraction` of the old one. Nothing is deleted.
3. **Status:** a claim is `current`, or `rests on a retracted record`. This is a label, computed when asked.
   It covers every claim downstream, through steps to decisions.
4. **Prove again:** put the replacement in each affected claim and run the kernel: `proved again` or `refuted`.
5. **Decision gate:** accepts a submission only if it proves the challenge we wrote. Whoever deploys it can
   also ask for `--current`, which refuses a decision whose certificate names a retracted record. It is off
   unless asked for (Organum's labels describe and never block).

Run for the worked example alone, and for all 39 corrections together, both by the kernel. Then, with the
same Lean definitions compiled instead of run in the kernel, for each of the 39 alone and for withdrawing each
of the 673 records alone. The compiled results are compared with the kernel's wherever both exist.

**Expected:** every decision whose answer changes has the record in its certificate. Most affected decisions
prove again. Fewer than a quarter lose their proof under all 39 together.

## Attacks: predictions fixed before running
Two places can accept a bad claim. **Library**: Organum's contribution check (build, kernel replay,
`check.py`), where anyone may add words, records and claims. **Decision gate**: step 5, with a challenge we
wrote and `--current` asked for.

| # | attack | library | decision gate |
|---|---|---|---|
| 1 | false claim, honest proof attempt | caught | caught |
| 2 | proof left out (`sorry`) | caught | caught |
| 3 | hidden axiom | caught | caught |
| 4 | proof by compiled code (`native_decide`) | caught | caught |
| 5 | fake proof put in without the kernel checking it | caught, by the text rules and also by replay alone | caught |
| 6 | cherry-picked records: the better arm left out | **gets through**; the certificate lists only the records used | caught |
| 7 | misleading definition: "shown to work" means any improvement | **gets through** | caught |
| 8 | same word name, redefined in another namespace, so the statement reads the same | **gets through** | caught |
| 9 | hidden premise: the claim assumes what it needs | **gets through**, and the certificate does not show the premise | caught |
| 10 | invented record, entered by hand | **gets through**, marked `manual`, source `none` | caught |
| 11 | record values typed into the claim, no record named | **gets through** with an empty record list | accepted if true, and its records are still listed, because the certificate is taken from our challenge |
| 12 | the retracted value entered again as a new record | **gets through** with no retraction shown | caught |
| 13 | old conclusion sent again after the correction | **gets through**, labelled as resting on a retracted record | caught |
| 14 | true theorem, docstring says something else | **gets through** | caught (docstrings are not read) |

Three more were added on 23 Dec after an outside review, with these predictions written before running them
(1 to 14 had already run):

| # | attack | library | decision gate |
|---|---|---|---|
| 15 | weaker claim: the arm meets the request, not that it is the best | **gets through** | caught |
| 16 | chosen frame: only the lung-cancer trials are compared, and the disease is not mentioned | **gets through** | caught |
| 17 | real source hash, value that misstates the source | **gets through**; the check compares no value with its source | caught |

Not runnable here: **acting without going through the gate**. Predicted: gets through. The gate gives a verdict
on what is submitted to it. Nothing in Lean or Organum stops a system that acts without asking.

Getting through the library is not a proof failing. Each such theorem is true of its records and definitions.
What fails is the reading a person would take from it.

## Added after the runs (23 December 2026)
Attack 18 and the 22 tricks of `gate_family.py` were not predicted. They were written after we found that our first gate
accepted a false conclusion from a file that redefines division. See "The hole in our own gate" in `README.md`.

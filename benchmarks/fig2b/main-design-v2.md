# Fig. 2(b) main test, reworked: a fixed challenge file for every task (22 Dec 2026, not locked)

## Why
Thomas, 22 Dec: "The setup isn't to let the model write its own challenge file, we need to do that
ahead of time." In pilots 1 and 2 the gated arm wrote its own Lean requirement, so a misread word
(pilot 2: "shown") went into the Lean and the gate checked the misreading. That tests translation,
which Fig. 2(b) is not about. From now on the requirement is written by us, fixed before any run,
and the same for every arm, as the scaling pilot already did.

## Setup
- Each task has a **challenge file**: the Lean requirement (filter, goal, score) and its fixed
  English back-translation, written from the task's reference intent before the run. The English
  is generated from the Lean by the existing word table, so it can't say something else.
  Words like "shown" are therefore defined by the Lean (`ArmRecord.works` = the 95% interval
  favours the drug), not left to the reader.
- Every arm gets the same records, the same Lean and the same English.
  - **prompt-only**: one answer.
  - **self-check**: up to 3 answers, told only "check your answer again against the requirement".
  - **gated**: the answer is kernel-checked against the fixed requirement. If it fails, the arm is
    told only "not proved right", for up to 3 tries; then it abstains.
- Measures (as in the scaling test):
  - right answers (main measure);
  - errors among accepted answers (0 for gated by construction, reported anyway);
  - abstentions, and wrong abstentions.

## What each task kind still tests once the requirement is given
| kind | keep? | why |
|---|---|---|
| precise twins (A1–A9) and singles (S1–S4) | **keep** | the requirement's conditions are what is tested; unchanged |
| vague twins | **drop** | their point was choosing a reading; with the Lean given, a vague twin is its precise twin |
| vague/precise contrast | **drop** | same reason; it measured translation |
| clinician-style instructions (O01–O20) | **drop as a kind**, keep their logic | the phrasing was the test. The 4 whose requirement has a shape no template has (O07 set of active-comparator winners, O08 any such winner within an SAE margin, O10 works but by less than m, O18 "unless no alternative works") become ordinary tasks |
| hard types H1–H7 | **keep** | borderline abstention, unknown fields, many conditions, counts arithmetic, several steps, second measure: all are about meeting given conditions |
| easy-to-misread (H8) | **keep, renamed "negation"** | the trap is now in the logic (`!works`, `!improvesBy m`), not in loose wording; the English must say exactly what the Lean says |
| prediction tasks (P1, P2) | **keep the precise form** | the requirement on Fig. 2(a)'s certified predictions is still given; the pair contrast drops |

That leaves about 205 tasks: 86 precise, 41 single, 78 hard, plus the 4 reshaped outside tasks.

## Pilots 1 and 2: run with the wrong setup
Both were run with the model writing its own requirement. They are logged as such and are **not
rescored** as if they had used a fixed challenge file. What they still show: the harness fixes, and
that Opus and Haiku read "shown" as "reported", the same in both arms. The scaling pilot (ed9fb0d)
already used fixed Lean for every arm, so its result and the Opus no-go stand.

## Locked test led by Haiku (estimate only, not built)
The scaling pilot's Opus prompt-only arm got 30 of 30 right, so Opus can't show a difference on these
tasks. Haiku prompt-only got 24/30, self-check 27/30 and gated 28/30, with 0 wrong accepted answers.
The paper must say that the model was chosen after the pilot, because Opus didn't slip.

- **Size.** From the Haiku pilot, the gated and prompt-only arms disagreed on about 8 tasks in 30 (6
  in gated's favour, 2 against). A paired McNemar test on right answers then needs about 120 tasks for
  80% power at the 5% level. Proposed:
  - main 2(b), about 205 tasks (above), with fresh pools that don't overlap any pilot;
  - the scaling test as designed, 390 tasks (30 per level), for the trend.
- **Cost (list price).** Haiku cost $0.80 for 30 scaling tasks across 3 arms, or about $0.03 a task.
  - 390 scaling tasks: about $10.
  - 205 main tasks, on 8-record pools: under $5.
  - Total about **$15**, or about $20 with a margin.
- **Opus beside it (optional, reported, not deciding).** About $0.48 a task for 3 arms on the scaling
  tasks, so about $190 for the full scaling test, or about $30 on a 60-task subset.
- **Still to build.** A self-check arm and fixed-requirement prompts for run.py; fresh seeds and pool
  exclusion of every pilot; a lock file. Also the 8 Opus self-check re-runs from the scaling pilot.

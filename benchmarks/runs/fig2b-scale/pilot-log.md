# Fig. 2(b) scaling test: pilot log

## Go/no-go rule (agreed by Thomas, 22 Dec 2026, before the scaling pilot runs)
- **Prompt-only rarely slips** (it is right on nearly every pilot task, at the hard end of every
  axis): the tasks cannot show anything either way. The full scaling test is dropped.
- **Prompt-only slips, but the gate does not give more right answers** (for example because it
  abstains too often): that is a finding about Organum. It is reported in the paper, even if the full
  test is skipped.
- **Otherwise** the full test (scale-design.md) is locked and run, and every locked level is
  reported.
- **Either way** the paper has one sentence saying the scaling pilot was run and what it showed.
- Tasks change only because they are too easy or do not test the idea, never until Organum wins.

## Pilots
| # | when | what | outcome | change after it |
|---|---|---|---|---|
| 1 | 22 Dec | 10 template tasks, Opus, both arms (9f96603) | 0 violations after 2 harness fixes; the arms made identical picks | too easy: Thomas asked for harder tasks (8 hard types) |
| 2 | 22 Dec | 39 hard + re-run tasks, Opus and Haiku (ids3.txt) | not yet pushed | |
| 3 | not run | scaling pilot: 30 tasks at the hard end of each axis (ids-pilot.txt), 3 arms | | |

The scaling pilot's tasks come from another seed (20261225) than the run (20261224), and none
repeats a run task: no pool with the same cut-offs, and no conflict task anchored on a run task's
right answer. At 194 records every task uses all the records, so only the cut-offs differ there.

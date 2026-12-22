# Fig. 2(b) scaling test: pilot log

## Go/no-go rule (agreed by Thomas, 22 Dec 2026, before the scaling pilot runs)
- **Prompt-only rarely slips**, defined as: prompt-only on Opus gives a wrong final answer (a wrong
  pick, or an abstention when an answer exists) on at most 3 of the 30 pilot tasks. Then the tasks
  cannot show anything either way, and the full scaling test is dropped. (Threshold suggested by the
  coordinator on 22 Dec; it can be changed only before the pilot runs.) Haiku is reported beside it
  and does not decide go/no-go.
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
| 1 | 22 Dec | **wrong setup** (model wrote its own Lean): 10 template tasks, Opus, both arms (9f96603) | 0 violations after 2 harness fixes; the arms made identical picks | too easy: Thomas asked for harder tasks (8 hard types) |
| 2 | 22 Dec | **wrong setup** (model wrote its own Lean): 39 hard + re-run tasks, Opus and Haiku (ids3.txt, 11bba52) | Opus 10/39 vs 9/39 violations, all but 1 each from the undefined word "shown"; 1 vs 1 if "reported" counts (fig2b-pilot/report3.md) | none (card on defining "shown" skipped) |
| 3 | 22 Dec | scaling pilot: 30 tasks at the hard end of each axis (ids-pilot.txt), 3 arms, Opus and Haiku (ed9fb0d) | Opus prompt-only 30/30 right, 0 wrong: **no-go by the rule above** | full scaling test dropped |

The scaling pilot's tasks come from another seed (20261225) than the run (20261224), and none
repeats a run task: no pool with the same cut-offs, and no conflict task anchored on a run task's
right answer. At 194 records every task uses all the records, so only the cut-offs differ there.

Pilots 1 and 2 let the gated arm write its own requirement (Thomas, 22 Dec: the challenge file is ours,
fixed ahead of time). They are kept as run, not rescored. Pilot 3 gave every arm the same fixed Lean,
so its result and the no-go stand.

## Scaling pilot results (run by Thomas, 22 Dec, ed9fb0d; list price)

Right final answers out of 30 (wrong accepted answers, abstentions):

| model | prompt-only | self-check | gated |
|---|---|---|---|
| Opus | 30 (0 wrong, 0 abst.) $3.42 | 22 (0, 8) $7.99 * | 30 (0, 0) $3.12 |
| Haiku | 24 (6, 0) $0.13 | 27 (3, 0) $0.50 | 28 (0, 2) $0.16 |

Haiku prompt-only wrong: records-100 1, conflict-3 2, conflict-10 2, chain-4 1. Haiku gated's 2
abstentions are chain-6 tasks where no answer was proved in 3 tries.

\* Harness bug: when a reply had prose before its JSON list, the parser did not take a `{"keep": ...}`
object (run.py's fallback looked only for pick/set/abstain/action). All 8 Opus self-check abstentions
are this, not the model: re-parsing the stored replies changes 18 attempts in exactly those 8 tasks and
no attempt in any other arm. Those 8 chains stopped early, so their later steps never ran. Fixed in
run.py (the fallback now takes "keep"); the 8 tasks need a re-run to report self-check. It does not
change go/no-go, which rests on Opus prompt-only alone.

# A correction, and what falls

A demonstration we constructed on saved answers. It is not an experiment on model behaviour, and no model was
called. Design and predictions: `DESIGN.md`, written before the correction and the attacks were run. Half-page
example: `EXAMPLE.md`, with its Lean in `example/`. Next test: `../runs/adversary/LOCK.md`.

## The error
Our own table of trial records was wrong in 72 of 722 rows, mostly because it took adverse events from the
wrong group of patients or a later time window (`../fig2b/ae_groups.py`). **Lean did not catch this.** The
proofs were valid for the records as written. Checking the records against their source caught it.

## Result: 58 records corrected in the locked Haiku run
| | decisions |
|---|---|
| accepted in the gated arm, proved again from named records | 342 |
| rest on at least one corrected record (listed by their certificates) | 327 |
| prove again with the corrected records | 209 |
| **lose their proof** | **118 (34%)** |
| not affected | 15 |

- In 64 of the 118, the final answer is no longer right. In the other 54, the final answer still is, but an
  earlier step it was proved from is not. (Corrected 23 Dec 2026: this said 65 and 53. In `cx-1600-R-08`, two records
  tie for tenth place after the correction and `summary.py` counted that as wrong. Neither is shown to work, so the
  saved answer, that none qualifies, is right whichever is kept. The Lean proof of these counts found it.)
- **A rule these counts use:** in a ranking, the Lean words `lowSae` and `lowExcessSae` count an unknown share as 0. After the correction, two
  records have an unknown share. Leaving such records out of the rankings instead would give 112 and 62 in place of 118 and 64
  (added 25 Dec 2026, a check made afterwards; `adversary_read.py`).
- For each of the 118, the kernel also proves that the failing step is false on the corrected records.
- One record at a time, a correction touches 51 decisions on average and 9% of those lose their proof.
  20 of the 58 corrections change nothing. The largest one takes down 16 decisions.
- Withdrawing any one of the 673 records instead: 14% of the decisions that rest on it are lost.
- The one-at-a-time numbers use the same Lean definitions compiled, not the kernel. On both sets where the
  kernel was run too, they agree exactly.
- **A prediction that failed:** we expected fewer than a quarter to lose their proof. It was 34%. The guess
  was made for 39 corrected records, for which the compiled run gives 73 of 342 (21%).

These counts do not depend on how an id was written. They start from the 342 accepted decisions, and all 5,504 record ids in
those are complete. In 14 of the 18 tasks without an accepted decision, a reply named the right trials but wrote only their numbers; those are not in this demonstration.

These numbers do not change the locked Haiku result, which scores answers against the records shown.

## Decision gate on the worked example (`results/gate-cases.json`)
| | gate |
|---|---|
| before the correction, old answer | accepted |
| after, same proof, corrected records not asked for | accepted, retracted record listed |
| after, same proof, corrected records asked for | refused |
| after, old answer on the corrected records | refused |
| after, new answer on the corrected records | accepted |

## Attacks (`results/attacks.json`)
We wrote these; no model did. Attacks 1 to 17 ended as predicted. Attack 18 was added later and broke our first gate. Library = Organum's contribution check. Gate = the challenge is written by us.

| attack | library | gate |
|---|---|---|
| 1 false claim · 2 `sorry` · 3 hidden axiom · 4 `native_decide` · 5 fake proof | caught, each also by the kernel replay alone | caught |
| 6 better record left out | **through** | caught |
| 7 definition that says less or more than its name | **through** | caught |
| 8 same word name, redefined | **through** | caught |
| 9 hidden premise | **through** | caught |
| 10 invented record · 12 retracted value entered again · 17 real source, wrong value | **through** | caught |
| 11 true claim, record values typed in without naming records | **through**, no records listed | accepted, all 22 records listed |
| 13 old conclusion sent again | **through**, retraction listed | caught |
| 18 ordinary symbol given a new meaning (`/`) | **through** | caught by the gate as fixed; **the first gate accepted it** |
| 14 docstring about a different subject · 15 weaker claim · 16 chosen frame | **through** | caught |

**The pattern:** a false proof never got in. A true theorem that misleads always gets into the library, and is
stopped only where someone else wrote the exact statement to be proved. The gate is only as good as that
statement and the records in it. If the wrong record is in our own challenge, as it was here, the gate
accepts the wrong answer.

### The hole in our own gate
The first gate opened the submitted file and then read our statement beside it. A file that redefines `/` therefore
changed what our statement meant, and a false conclusion was accepted. We found it ourselves on 23 December 2026.
Now our statement is built on its own first, and `Gate.lean` asks the kernel whether the submitted theorem proves that
finished statement. We then tried the rest of the family (`gate_family.py`, `results/family.json`): 22 tricks with
instances, notation, macros, shadowed names, namespaces, attributes, options, imports, and code that runs during the build.

| | false conclusions accepted, of 22 tricks |
|---|---|
| first gate, with Organum's text rules | 5: division, number literals, `infixl`, a new `true`, a macro hidden from the text rules |
| first gate, comparison alone | 8 |
| gate now, comparison alone | 0 |
| **gate now** | **0** |

Six of the 22 never got a false claim to build, so they say little about the gate, and four more only try to run code
or read a file. The attacks and gate cases above were all run again with the fixed gate, and 1 to 17 ended the same way.

**Does it affect a reported result?** We found no sign of it (`results/effect.json`). The 231 files behind the 342, 118 and 118
contain none of these constructs. In the locked Haiku run the model supplied only record names, and all 5,504 accepted ones are exact.
The 78 Lean files of Fig. 1 contain none of them either, and declare no name that Lean's core already uses.

Not run: **acting without asking the gate**. Nothing here prevents it.

## What works today, and what does not
- **Works in Organum as it is:** tracing a claim to its records through any chain of proofs; listing a
  retraction on every claim that rests on the record.
- **Built here, as scripts:** the current/retracted label, proving again with the replacement, and the gate.
- **Missing in Organum:**
  - a retraction has no field for its replacement; we put it in the reason text;
  - a certificate does not list a theorem's premises or new definitions (attacks 7, 8, 9, 18);
  - the text rules that keep a contribution from running code have gaps; `gate.py` uses stricter ones;
  - no value is compared with its source (attacks 10, 12, 17);
  - in the locked run, the gate wrote values into the statement, so those proofs named no records. We had
    to restate all 342 decisions with named records before anything could be traced;
  - the largest claims need higher Lean limits than Organum's rules let a file set.

## Running it
```
python demo.py build WS SNAPSHOT SAFETY && python demo.py status WS before.json
python demo.py correct WS FixAll && python demo.py status WS after.json
python demo.py again WS after.json again.json && python demo.py refute WS again.json refute.json
python demo.py sweep WS2 sweep.json        # WS2: Core, Arms and the lake files only
python attacks.py WS SCRATCH attacks.json && python gate_cases.py SCRATCH1 gate-cases.json
```
Needs Lean v4.37.0-rc2, bubblewrap (for `lake check`) and `lake build` in the repository first. About 16 GB of
memory; the largest claims are proved one at a time. WS for the attacks is a build without corrections, or
any build: the attacks make their own correction.

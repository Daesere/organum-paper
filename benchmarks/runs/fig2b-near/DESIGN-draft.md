# Fig. 2(b) follow-up: near misses at fixed total checks (DRAFT; designed after the pilots and after the lock)

**Label.** This follow-up was designed after the scaling pilot and after the complexity test was
locked (b83db37). The pilot suggested that near misses, not the number of checks, drove Haiku's
slips. It runs only after the locked Haiku results are in, and it is reported as a follow-up, not as
part of the locked test.

## Question
With the total checks held fixed, does the number of near misses change how often the model alone
is right, and does it change the gate's gain? A near miss is a record that would take the pick, or
end an abstention, if one of its condition checks flipped.

## Tasks (`cx_near.py`, built, not locked)
- **Size**: 240 tasks. All have C_all = 800 (within a factor of 1.15; means 783 to 784).
- **Near misses**: 0, 1, 2 or 4, with 60 tasks at each.
- **Mix at each near-miss level**:
  - 10 tasks of each of the 6 kinds;
  - 15 of the 60 with abstention as the right answer;
  - pools of 78 to 79 records on average.
- **Same setup as the locked test**: the kinds, words, rows, prompt and harness. `cx.py` is imported,
  not changed.
- **No overlap**: seed 20261227, and no task repeats a task of the complexity test or the scaling
  pilot or run.
- **References**: all 400 reference step checks pass the kernel (`decide +kernel`, checked 23 Dec).

## Analysis
- **Main**: right answers alone (prompt-only) against the near-miss count. This is a logistic
  regression on the count, plus a one-sided trend test.
- **Net effect**: gated minus alone, and gated minus self-check, at each near-miss level.
- **Also reported**: wrong accepted answers and abstentions.

## Cost and time (Haiku, 3 arms, list price)
- About 18,700 records shown in total, at about $0.00034 per record across 3 arms (from the scaling
  pilot), so **about $6**.
- About 1,250 model calls, which is about an hour with the parallel runner.

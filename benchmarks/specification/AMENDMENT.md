# Amendment to the test, December 26, 2026

**When.** Both attempts were final. `runs.py compare` had begun to use the first method on the hidden requests. No score had been opened, and nobody had read a hidden request.

**Why.** The test stopped because Claude Opus 5 had answered a question meant for Claude Opus 5.6. Claude Code does this when the safety filter of Opus 5.6 flags a question. Opus 5 is its stand-in for biology, so that is the likely reason here. The test allowed only Opus 5.6 and couldn't go on.

**The rule, the same for every attempt.**
1. If the filter hands a question to Opus 5, Opus 5.5 or Opus 4.8, that model's reply counts.
2. If the filter lets no model answer, the request counts as "no Lean", which is 10 mistakes, in every attempt.
3. The result also gives both scores without the requests that this touched in either attempt. The full score decides which attempt did better.

**What changed.** `evaluate.py` and `runs.py` follow this rule. Rule 4 in `Spec/Challenge.lean` states it. The run also goes on with the other requests when one stops, and says how many are written.

**What didn't change.** The hidden requests and their fingerprint, the instructions to the judges, the counting, the two methods, and the replies that were already written.

**What it does to the certificate.** The fingerprint of the test is part of the challenge, so the first certificate no longer fits, and a person has to certify the challenge again. The earlier files and certificate are kept in `before-amendment/`.

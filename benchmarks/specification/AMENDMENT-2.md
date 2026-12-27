# Second amendment to the test, December 27, 2026

**When.** Both attempts were final, and all their Lean was written. `runs.py compare` had begun to count the first attempt when it stopped. It had shown no score. Files with the counts of some requests of that attempt were already on the disk.

**Why.** The test makes a layout in Lean for every request: the names of the facts that an answer carries. For one request, Lean couldn't read the layout. A name in it is most likely a word that Lean keeps for itself. My list of such words had gaps, and the test never checked a layout in Lean when it made the requests. So this is a fault of the test, not of an attempt.

**The rule, the same for every attempt.**
1. In the files that are scored, every name of a layout is written as «name». To Lean this is the same name, so the counting stays as it was, and a method's Lean that says `a.name` works.
2. The test refuses Lean with certain words, such as `axiom`. If a layout itself has such a word as a name, using that name isn't held against a method.
3. A method's Lean stays as it was written. If it doesn't work with rule 1, the request counts as 10 mistakes for that attempt, as before.
4. All 50 layouts are checked in Lean before anything is scored. If Lean still can't read one, that request counts as 10 mistakes in every attempt.
5. The result also gives both scores without the requests whose layout had a fault. The full score decides which attempt did better.

**What changed.** `evaluate.py` and `runs.py` follow these rules, and rule 4 in `Spec/Challenge.lean` states them. The scores are now shown only when both attempts are counted and Lean has checked them, so a fault can't show one score without the other. The files of the scoring that stopped were deleted, and are written again.

**What didn't change.** The hidden requests and their fingerprint, the judged answers, the two methods, all replies, and how mistakes are counted.

**What it does to the certificate.** The fingerprint of the test is part of the challenge, so a person has to certify it again. The earlier files and certificate are kept in `before-amendment-2/`.

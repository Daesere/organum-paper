# One change after the lock

Thomas approved this change on December 25, 2026, before his record check and before any of the questions below was asked.

**What changed.** One rule in `kinds.py`, function `challenges`: how the four questions for each kind of data are picked. A question had to have 1 or 2 right answers. Now, if fewer than four questions of a kind fit, that kind allows one more right answer, and so on up to 5.

**Why.** For paper text, only 1 of the 10 possible questions fits the old rule, and the last step would stop. There are 34 papers and only 10 ways their three outcomes can go, so most questions have more than two right papers. With the published labels in place of the model's reading, only 2 would fit. The mistake was in the rule, not in the reading.

**What it does.** Paper text now allows 3 right answers. The other three kinds keep the old rule and the same questions. The draw, the seeds, the records, the possible questions, their order and every prompt are unchanged.

**What was known.** The models had finished reading the four kinds of data, and the number of questions that fit had been counted. None of these 16 questions had been asked to a model. The change creates the paper-text result, so it can decide whether the main claim holds. It changes no other result.

**The lock.** `lock-1.json` is the lock as Thomas certified it. `lock.json` differs from it only in the fingerprint of `kinds.py`. The paper reports this change.

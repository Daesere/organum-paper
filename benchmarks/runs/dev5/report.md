# Reader run dev5

Model claude-opus-5-5 via sub (claude CLI 2.1.353 (Claude Code)), effort high, tagger claude-sonnet-5-5, Organum v0.2.0 (grows) at 62853bade42e (leanprover/lean4:v4.37.0-rc2), reader prompt ba7184cc25aa, tagger prompt 5803d10efd49, code e331a4c61dbc (commit a374240cab54), claim seed 0, up to 3 tries. Dev run. Full setup: manifest.json.

| Outcome | Papers |
|---|---|
| proved | 6 |
| not stated | 3 |
| no claim | 1 |

Compiled: 9 of 9 papers read (100%).
Has theorem: 6 of 9 papers read (67%).
Unfetchable (no open full text by this method): 3. Not read for no claim: 1.
Tries of compiled files: {1: 7, 2: 1, 3: 1}.
Cost: $6.57 imputed at API list prices ($0.73 per paper read).

Per compiled file: 11.3 records, 11.9 new words, 2.1 library words used (beyond Core).
Word reuse: 19 library words used against 107 new words (15% reused); 5 of 9 files use at least one library word.

Most used library words: `ArmOutcomeCount` (4), `ArmedExperiment` (4), `ReportOrigin` (4), `ArmContrast` (2), `ArmSummary` (2), `CannibalismFate` (1), `ReportedSolvability` (1), `StatementOrigin` (1).

Growth: 7 of 9 compiled files passed the judge and joined the library.

**Headline faithful (both judges pass): 2 of 9 reads**; 0 without both verdicts.

Headline judge (openai/gpt-6.3-astra): 9 judged; faithful 2 of 9 reads, theorem (or 'not stated') faithful 4, all records faithful 7; 2 files with paper values outside records. Judge cost $1.85.

Gate judge (claude-sonnet-5-5): 9 judged; faithful 7 of 9 reads, theorem (or 'not stated') faithful 8, all records faithful 8; 1 files with paper values outside records. Judge cost $1.02.

| Paper | Outcome | Tries | $ | Gate | Headline judge | Claim |
|---|---|---|---|---|---|---|
| W2161813623 | proved | 3 | 1.29 | faithful | not faithful | inducible defenses in tadpole prey greatly intensify cannibalism in predatory larval salam |
| W2552238753 | proved | 1 | 0.67 | faithful | not faithful | ESD was more technically demanding in flexures for resecting large colorectal tumors |
| W3156691266 | proved | 1 | 0.60 | faithful | not faithful | Forest area in the European part of Russia for these forest regions is estimated at 181.13 |
| W4313895082 | proved | 1 | 0.67 | not faithful | not faithful | No difference in terms of adverse event rate was observed between the two groups. |
| W4408770370 | no claim | - | 0.00 | - | - |  |
| W4414615355 | not stated | 1 | 0.42 | faithful | not faithful | This presents challenges and threats for online/mobile banking, payment operations, and co |
| W7117981572 | proved | 1 | 0.83 | not faithful | not faithful | Electrochemical batteries are technically mature and well suited for short-term balancing, |
| W7136051770 | proved | 2 | 1.04 | faithful | not faithful | EFA revealed a five-factor model encompassing key aspects of hiring prediction, namely sof |
| W7155008355 | not stated | 1 | 0.46 | faithful | faithful | treatment response in breast cancer is primarily determined by tumor biology, including mo |
| W7171294218 | not stated | 1 | 0.59 | faithful | faithful | Students develop interpretative understanding beyond technical execution when aesthetic cu |

## DEV-5

Question: with the stricter theorem rule (commit a374240), how many of dev4's 9 papers are faithful under both judges?
**2 of 9** (dev4: 2 of 9). Same claims file, same texts (copied from the dev4 run), fresh v0.2.0 library.
Judges and judge prompt unchanged. No plants.

V = faithful under both, x = not. Faults are the headline judge's.

| Paper | dev4 | dev5 | dev5 reason | Records dev4 / dev5 |
|---|---|---|---|---|
| W2161813623 | x (theorem) | x | theorem too weak: leaves out "greatly" | 7 / 9 |
| W2552238753 | x (theorem, outside record) | x | theorem passes now; flexure sites and a location classification sit in a docstring, in no record | 11 / 13 |
| W3156691266 | x (theorem) | x | theorem too strong: still requires the regions to reconcile with the total | 2 / 16 |
| W4313895082 | V | x | theorem adds grade 3/4 events; a record holds a guessed reversed group assignment | 4 / 11 |
| W4414615355 | x (record) | x | "not stated" accepted; a cited title lacks its year | 4 / 6 |
| W7117981572 | x (theorem) | x | theorem still uses its own tests (majority of battery types) for "mature" and "well suited"; cost shown for Li-ion only; outside records | 9 / 15 |
| W7136051770 | x (theorem) | x | theorem too weak: leaves out "key" | 4 / 6 |
| W7155008355 | V (not stated) | V (not stated) | - | 8 / 18 |
| W7171294218 | x (theorem, records) | V (not stated) | - | 12 / 8 |

### "Not stated": 3 of 9

| Paper | Gate on "not stated" | Headline on "not stated" | Read faithful |
|---|---|---|---|
| W4414615355 | accepted | accepted | no (record) |
| W7155008355 | accepted | accepted | yes |
| W7171294218 | accepted | accepted | yes |

### Cost

Per paper read: $0.73 imputed Claude (lookup, reader, gate judge) and $0.21 OpenRouter (headline judge).
Totals: $6.57 imputed on the subscription; OpenRouter $1.85 of $3.

### For Thoma to decide (nothing changed)

- **Rule against judge.** rules.md now says "prove the weakest claim the paper supports"; judge.md still asks
  "no stronger and no weaker". W2161813623 and W7136051770 failed as too weak. The gate judge passed both.
- **The rule was not always followed.** W3156691266, W4313895082 and W7117981572 still add conditions or tests.
- **Number check.** It cannot read number words. In W2161813623 the quote says "three", so it rejected 3 twice;
  the reader then wrote `NumberWord.three.toNat`, which hides the number from the check.

### Records per file, 17.4 (dev3) to 6.8 (dev4)

Code only, over the saved files.

- Three dev3 files hold 122 of its 174 records (56, 36, 30). All three were "not stated" reads.
  dev3's files with a theorem averaged 6.3 records; dev4's averaged 7.0. Without the three, dev3 averages 7.4.
- dev4 records are bigger: 785 characters against 372. Numbers per record are about the same (3.2, 3.0).
  The three big dev3 files use one record per table row or finding.
- The mean is not stable: the same 9 papers gave 6.8 in dev4 and 11.3 in dev5.
- Not separated: different papers in dev3 and dev4, the dev4 rule changes, and read-to-read variation.

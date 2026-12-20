# Reader run dev4

Model claude-opus-5-5 via sub (claude CLI 2.1.353 (Claude Code)), effort high, tagger claude-sonnet-5-5, Organum v0.2.0 (grows) at 62853bade42e (leanprover/lean4:v4.37.0-rc2), reader prompt 54a01f71d2a2, tagger prompt 5803d10efd49, code a0b81904fa0a (commit 9649cd2d3ab4), claim seed 0, up to 3 tries. Dev run. Full setup: manifest.json.

| Outcome | Papers |
|---|---|
| proved | 7 |
| not stated | 2 |
| no claim | 1 |

Compiled: 9 of 9 papers read (100%).
Has theorem: 7 of 9 papers read (78%).
Unfetchable (no open full text by this method): 3. Not read for no claim: 1.
Tries of compiled files: {1: 7, 2: 2}.
Cost: $6.07 imputed at API list prices ($0.67 per paper read).

Per compiled file: 6.8 records, 13.8 new words, 2.4 library words used (beyond Core).
Word reuse: 22 library words used against 124 new words (15% reused); 8 of 9 files use at least one library word.

Most used library words: `StatedSource` (8), `BatteryComparison` (3), `ShareStatement` (3), `established` (3), `StatedAmount` (2), `ImpactAssessment` (1), `covers` (1), `DurationSpan` (1).

Growth: 6 of 9 compiled files passed the judge and joined the library.

**Headline faithful (both judges pass): 2 of 9 reads**; 0 without both verdicts.

Headline judge (openai/gpt-6.3-astra): 9 judged; faithful 2 of 9 reads, theorem (or 'not stated') faithful 3, all records faithful 8; 2 files with paper values outside records. Judge cost $1.68.

Gate judge (claude-sonnet-5-5): 9 judged; faithful 6 of 9 reads, theorem (or 'not stated') faithful 7, all records faithful 8; 1 files with paper values outside records. Judge cost $0.94.

| Paper | Outcome | Tries | $ | Gate | Headline judge | Claim |
|---|---|---|---|---|---|---|
| W2161813623 | proved | 2 | 1.06 | not faithful | not faithful | inducible defenses in tadpole prey greatly intensify cannibalism in predatory larval salam |
| W2552238753 | proved | 1 | 0.66 | not faithful | not faithful | ESD was more technically demanding in flexures for resecting large colorectal tumors |
| W3156691266 | proved | 1 | 0.48 | faithful | not faithful | Forest area in the European part of Russia for these forest regions is estimated at 181.13 |
| W4313895082 | proved | 1 | 0.54 | faithful | faithful | No difference in terms of adverse event rate was observed between the two groups. |
| W4408770370 | no claim | - | 0.00 | - | - |  |
| W4414615355 | not stated | 1 | 0.38 | faithful | not faithful | This presents challenges and threats for online/mobile banking, payment operations, and co |
| W7117981572 | proved | 2 | 1.17 | faithful | not faithful | Electrochemical batteries are technically mature and well suited for short-term balancing, |
| W7136051770 | proved | 1 | 0.65 | faithful | not faithful | EFA revealed a five-factor model encompassing key aspects of hiring prediction, namely sof |
| W7155008355 | not stated | 1 | 0.33 | faithful | faithful | treatment response in breast cancer is primarily determined by tumor biology, including mo |
| W7171294218 | proved | 1 | 0.80 | not faithful | not faithful | Students develop interpretative understanding beyond technical execution when aesthetic cu |

## DEV-4

Question: with the two reader-rule changes, what share of 10 new dev papers are faithful under both judges?
**2 of the 9 papers read** (10 drawn; one had no claim). Predicted 8 or more.

| Drawn | Skipped | Compiled | Has theorem | Not stated | Number-check retries | Gate pass | Headline pass | Combined faithful |
|---|---|---|---|---|---|---|---|---|
| 10 | 3 unfetchable, 1 no claim | 9 of 9 | 7 | 2 | 2 (both false alarms) | 6 of 9 | 2 of 9 | 2 of 9 |

The 3 unfetchable were passed over in the draw, so 10 were still drawn.

### Failures

| Paper | Failed by | Fault |
|---|---|---|
| W2161813623 | both | theorem: "greatly" became an exact ratio, and field survivorship was added |
| W2552238753 | both | headline: flexures must rank worst of all locations; gate: the list of which sites are flexures is in no record |
| W3156691266 | headline | theorem: also requires the table total and regional sum to agree |
| W4414615355 | headline | one record says the source gives no aim for the attackers, but it does; "not stated" itself was accepted |
| W7117981572 | headline | theorem: invented criteria for "mature", "well suited" and "significant" |
| W7136051770 | headline | theorem: the claim required of three separate model descriptions, not tied to hiring or to the EFA |
| W7171294218 | both | theorem: claim split into per-method checks plus an added necessity claim; gate also faulted 2 records |
| W4408770370 | not read | the tagger found no claim sentence |

Six of the seven theorems failed at least one judge. Only W4313895082 passed, with W7155008355 ("not stated").

### Cost and reuse

Per paper read: $0.67 imputed (lookup, reader, gate judge) and $0.19 OpenRouter (headline judge).
Totals: OpenRouter $1.68 of $4; Claude $6.07 imputed for the read and about $0.10 for claim tagging.
Library words used: 22 against 124 new words (15%; dev3 22%). Records per file: 6.8 (dev3 17.4).

### The number check had a bug

It read "F1,6" and "[56,60]" as single decimal numbers, so both retries were false alarms.
In W2161813623 the reader then dropped the degrees of freedom from two records and wrote that they were
"not transcribed here". In W7117981572 it added two reference-list entries as quotes and left the file
unchanged. Fixed after the run; neither read was repeated.

### Not separated by this run

The same judges gave dev3 7 of 10 combined. The drop could come from the new "not stated" wording
(the reader may now write a theorem where it used to decline), from the papers drawn, or from chance.
"Not stated" fell from 4 of 10 to 2 of 9.

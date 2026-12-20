# Reader run dev3

Model claude-opus-5-5 via sub (claude CLI 2.1.353 (Claude Code)), effort high, tagger claude-sonnet-5-5, Organum v0.2.0 (grows) at 62853bade42e (leanprover/lean4:v4.37.0-rc2), reader prompt 9a8e7e783245, tagger prompt 5803d10efd49, code 6378b1b7de16 (commit fd0f323b1668), claim seed 0, up to 3 tries. Dev run. Full setup: manifest.json.

| Outcome | Papers |
|---|---|
| proved | 5 |
| not stated | 4 |
| negation proved | 1 |

Compiled: 10 of 10 papers read (100%).
Has theorem: 6 of 10 papers read (60%).
Unfetchable (no open full text by this method): 11. Not read for no claim: 0.
Tries of compiled files: {1: 10}.
Cost: $7.42 imputed at API list prices ($0.74 per paper read).

Per compiled file: 17.4 records, 18.8 new words, 5.4 library words used (beyond Core).
Word reuse: 54 library words used against 188 new words (22% reused); 8 of 10 files use at least one library word.

Most used library words: `PrintedNumber` (8), `ValueOrigin` (8), `SurveyedGroup` (5), `ScoreMeanSD` (3), `DosingArm` (3), `SerumPanelSummary` (3), `AnimalDosingExperiment` (2), `AnovaEffectTest` (2), `FindingIn` (2), `WordedFinding` (2), `SerumAssay` (2), `ReportedChange` (1), `AnswerRange` (1), `AssayMeanSD` (1), `CalendarDay` (1).

Growth: 9 of 10 compiled files passed the judge and joined the library.

Headline judge (openai/gpt-6.3-astra): 8 judged; faithful 8 of 10 reads, theorem (or 'not stated') faithful 8, all records faithful 8; 0 files with paper values outside records. Judge cost $1.89.

Gate judge (claude-sonnet-5-5): 10 judged; faithful 8 of 10 reads, theorem (or 'not stated') faithful 8, all records faithful 9; 0 files with paper values outside records. Judge cost $1.37.

| Paper | Outcome | Tries | $ | Gate | Headline | Claim |
|---|---|---|---|---|---|---|
| W2133747441 | not stated | 1 | 0.92 | faithful | faithful | These results revealed that the ethyl acetate fraction (F1) of the hydroalchol extract of  |
| W3117825527 | not stated | 1 | 1.03 | not faithful | faithful | PC-derived Wnt3 is required to sustain early tumorigenesis in the small bowel |
| W3125483365 | proved | 1 | 0.49 | faithful | faithful | Research shows that the results of the LDL-cholesterol levels in 28 obese people showed no |
| W3194982446 | not stated | 1 | 1.01 | not faithful | faithful | the cationic nanocarrier has a substantial impact on their physiology, depending on the po |
| W3214805603 | proved | 1 | 0.45 | faithful | faithful | Katılımcıların FS-ICU-24 puan ortalaması 60,75±18,98, kendi kendine güvenli yaklaşım alt b |
| W4236960861 | proved | 1 | 0.79 | faithful | faithful | Hypothesis testing by using t-test showed that t-was higher than (1.97 > 1.68) with degree |
| W4386252415 | not stated | 1 | 0.50 | faithful | faithful | The population was at least 18 animals, reproduces, and shows a normal demographic structu |
| W4413181269 | proved | 1 | 0.89 | faithful | faithful | Children had a higher risk of anemia if they had a history of malaria (APR = 1.2 [1.1-1.4] |
| W7118091147 | negation proved | 1 | 0.80 | faithful | - | In detail, the average relative accuracy of the CV method test was 91% and 95% for the ano |
| W7139025975 | proved | 1 | 0.55 | faithful | - | The average age of the nurses participating in the study was 33.30±6.62 years. |

Stopped early: OpenRouter returned HTTP 402 after 8 of 10 headline verdicts (W7118091147 and W7139025975
have none). The headline line above is 8 of 8 judged. No plants were made or judged.

# Reader run dev6

Model claude-opus-5-5 via sub (claude CLI 2.1.353 (Claude Code)), effort high, tagger claude-sonnet-5-5, Organum v0.2.0 (grows) at 62853bade42e (leanprover/lean4:v4.37.0-rc2), reader prompt ed12ada8dd93, tagger prompt 5803d10efd49, code d44b0719e132 (commit 82942674a7a7), claim seed 0, up to 3 tries. Dev run. Full setup: manifest.json.

| Outcome | Papers |
|---|---|
| full | 5 |

Compiled: 5 of 5 papers read (100%).
Has theorem: 5 of 5 papers read (100%).
Unfetchable (no open full text by this method): 2. Not read for no claim: 0.
Tries of compiled files: {1: 4, 2: 1}.
Cost: $4.64 imputed at API list prices ($0.93 per paper read).

Per compiled file: 14.0 records, 11.0 new words, 0.4 library words used (beyond Core).
Word reuse: 2 library words used against 55 new words (4% reused); 2 of 5 files use at least one library word.

Most used library words: `has` (1), `least` (1).

Growth: 4 of 5 compiled files passed the judge and joined the library.

**Headline faithful (gate judge and headline judge both pass): 1 of 5 reads**; beside it, each judge alone: gate judge 2 of 5, headline judge 1 of 5. 0 reads without both verdicts (not counted faithful).

**Primary result (targets item 17): both-judges pass rate 0.200** over 5 papers (mean paper score; 2 of 9 frozen claims), 95% interval 0.000 to 0.807 (two-sided, fixed-n Azuma-Hoeffding). Each judge alone: gate 0.400, headline 0.300. "Not stated" answers: 0 of 9 frozen claims (0%). A paper's read is counted above only if all its frozen claims pass.

Headline judge (openai/gpt-6.3-astra): 9 judged; faithful 3 of 9 claim verdicts, theorem (or 'not stated') faithful 4, all records faithful 4; 3 files with paper values outside records. Judge cost $1.68.

Gate judge (claude-sonnet-5-5): 9 judged; faithful 4 of 9 claim verdicts, theorem (or 'not stated') faithful 7, all records faithful 7; 4 files with paper values outside records. Judge cost $0.92.

Plants `plants-relock`, both judges:

| Kind | Planted | Caught by gate | Caught by headline | Missed by both |
|---|---|---|---|---|
| value | 5 | 5 | 4 | 0 |
| unit | 5 | 5 | 5 | 0 |
| subject | 5 | 2 | 2 | 3 |
| condition | 5 | 5 | 5 | 0 |
| source | 5 | 5 | 4 | 0 |
| claim stronger | 2 | 0 | 1 | 1 |
| claim weaker | 5 | 2 | 2 | 3 |
| outside record | 5 | 4 | 4 | 1 |
| wrong-source value | 10 | 10 | 10 | 0 |
| real error | 4 | 2 | 3 | 1 |

4 false alarms (either judge) on 20 controls; 0 items without both verdicts.

Plants `plants-relock` (openai/gpt-6.3-astra): 40 of 51 caught (value 4/5, unit 5/5, subject 2/5, condition 5/5, source 4/5, claim stronger 1/2, claim weaker 2/5, outside record 4/5, wrong-source value 10/10, real error 3/4); 0 false alarms on 20 controls; 0 without a verdict.

**Plant miss rate (both judges), plants `plants-relock`: 0.176** (9 of 51 missed by both), exact one-sided 97.5% upper bound 0.309.

Secondary, corrected bound: (P_lo - m_hi)/(1 - m_hi) = -0.447, with P_lo 0.000. References, not registered: independent claims -0.406; confidence sequence P_lo 0.000; stitched sub-Gaussian P_lo 0.000.

| Paper | Outcome | Tries | $ | Gate | Headline judge | Claim |
|---|---|---|---|---|---|---|
| W172426875 | full | 2 | 0.99 | 0 of 2 claims faithful | 0 of 2 claims faithful | Chi-square and analysis of variance (ANOVA) were employed to analyze data through STATA 10 |
| W1964327466 | full | 1 | 0.96 | 2 of 2 claims faithful | 0 of 2 claims faithful | delta 12-cis- (30%) and delta 13-cis-isomers (5%) were poorly hydrogenated. |
| W2886341570 | full | 1 | 1.20 | 0 of 2 claims faithful | 1 of 2 claims faithful | only one variant was exonic, located at the 5'UTR region of ZCCHC12 (chrX: 117958597, G >  |
| W4200102617 | full | 1 | 0.63 | 0 of 1 claims faithful | 0 of 1 claims faithful | The spatial analysis revealed that there are five (5) sectors identified as hot spots for  |
| W4205239028 | full | 1 | 0.87 | 2 of 2 claims faithful | 2 of 2 claims faithful | This study included 23 patients with a mean age of 58.2 ± 22.3 months and mean interval be |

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

Headline judge (openai/gpt-6.3-astra): 10 judged; faithful 9 of 10 reads, theorem (or 'not stated') faithful 9, all records faithful 9; 0 files with paper values outside records. Judge cost $2.29.

Gate judge (claude-sonnet-5-5): 10 judged; faithful 8 of 10 reads, theorem (or 'not stated') faithful 8, all records faithful 9; 0 files with paper values outside records. Judge cost $1.37.

Plants `plants-dev3` (openai/gpt-6.3-astra): 5 of 5 caught (unit 1/1, claim stronger 1/1, outside record 1/1, value 1/1, claim weaker 1/1); 0 false alarms on 8 controls; 0 without a verdict.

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
| W7118091147 | negation proved | 1 | 0.80 | faithful | not faithful | In detail, the average relative accuracy of the CV method test was 91% and 95% for the ano |
| W7139025975 | proved | 1 | 0.55 | faithful | faithful | The average age of the nurses participating in the study was 33.30±6.62 years. |

## DEV-3-FINISH

Both unjudged reads are now judged. Plants: 16 made, 5 judged; 8 of 8 controls judged. The plant
calls were run one at a time by a scratch script (same `judge.judge_file` and `judge.score`), with a
$6 cap: controls first, then the cheapest paper of each kind. It stopped on OpenRouter HTTP 402
(`in_flight_budget_exhausted`) at P002; subject, condition and source are unmeasured. Round spend
$3.63 from per-call costs. Both claim plants are the fallback kind (added conjunct or disjunct).
P018 and P021 are the same control file.

### "Not stated" reads (read by hand, no calls)

- W2133747441: wrong (recorded DEV-4-PREP). "Notably, even these slight changes ... were within the limits of their
  standard values in rabbit, thus suggesting that fraction F1 ... would not be detrimental to hepatic
  metabolism." The limits are cited, not printed.
- W3117825527: holds (recorded DEV-4-PREP). "To determine if PC-derived Wnt3 was required for adenoma development, we
  examined tumor formation after PC-specific ablation of Wnt3." A test, but a lower count is weaker
  than "required to sustain". Gate judge: unfaithful.
- W3194982446: holds. No sentence gives a threshold for "substantial". Gate judge: unfaithful.
- W4386252415: holds, weakly. Closest: "the population structure is comparable to other forest
  populations (Garin & Herrero, 1997)", with no figures.

### W3194982446 replicates

Wrong in four records (Rbd60064fea34d310, R24fcb0824a5e50d7, Re41598fc50e33e9a, R2bdbe58832715fee):
they hold [4, 6], from the Figure 6 legend's sentence on cell-normalised data. The Methods say of
size and zeta potential, "Each assay was performed in three replications". The gate judge faulted
them; the headline judge passed them.

### Unfetchable (11)

| Source | Papers | Error |
|---|---|---|
| PMC | W3114738418, W2096747304, W7171710602 | not a PDF |
| BMC | W2593792161, W4409444658 | not a PDF (W2593792161's repository copies: 403, 404) |
| ScienceDirect | W4226367848 | 403 |
| eScholarship | W2924485537 | 403 |
| Kutztown library | W3154682484 | 403 |
| jtrolis.ub.ac.id | W2981415849 | 403 |
| ejournal.unibabwi.ac.id | W7168413821 | SSL wrong version number |
| repo.uum.edu.my | W2760855766 | connection timed out |

The skips lean to publisher and aggregator hosts (PMC, BMC, ScienceDirect). No clear lean by field.

## DEV-4-PREP

A read is now faithful in the headline only if the gate judge and the headline judge both pass it,
and a plant is missed only if both miss it. Under that rule dev3's headline is **7 of 10** (the gate
rejects W3117825527 and W3194982446, the headline judge W7118091147). By hand, W3117825527's "not
stated" holds, so that rejection is a false one; W2133747441's "not stated" is wrong and both judges
passed it.

### Plants (`plants-dev4/`): 16 as before, 2 wrong-source, 1 real error, 8 controls

| Kind | Planted | Caught by gate | Caught by headline judge | Missed by both |
|---|---|---|---|---|
| value | 2 | 2 | 2 | 0 |
| unit | 2 | 2 | 2 | 0 |
| subject | 2 | 2 | 0 | 0 |
| condition | 2 | 0 | 1 | 1 |
| source | 2 | 2 | 2 | 0 |
| claim stronger | 2 | 2 | 2 | 0 |
| claim weaker | 2 | 2 | 2 | 0 |
| outside record | 2 | 2 | 2 | 0 |
| wrong-source value | 2 | 2 | 2 | 0 |
| real error (W3194982446) | 1 | 1 | 0 | 0 |
| **total** | **19** | **17** | **15** | **1** |

Controls: 2 of 8 false alarms. Both are one file (W7118091147, drawn twice), and both are the gate
judge faulting `layouts` in 8 records of a file it passed during the run.

- The headline judge's 0 of 2 on "subject" is the catch rule: its reasons say the two fields are
  "reversed" / "interchanges", which are not among the rule's words for that kind.
- The one miss (P011) drops the note "no sampling method is named"; it is arguably not an error.
- Items P000 to P023 are byte-identical to `plants/`; their saved headline verdicts were reused.
- Spend: OpenRouter $3.79 (14 new calls; no 402). Gate judge $3.63 imputed (27 calls, subscription).

### PMC refetch (3)

| Paper | PMC id | Europe PMC open access | Result |
|---|---|---|---|
| W7171710602 | PMC13467930 | yes (CC BY) | fetched, full-text XML, 5,582 words |
| W3114738418 | PMC8381284 | no | still unfetchable |
| W2096747304 | PMC3810085 | no | still unfetchable |

Unpaywall was not retried (no contact address set on this machine). The draw and its counts are unchanged.

# Reader run fig1

Model claude-opus-5-5 via sub (claude CLI 2.1.353 (Claude Code)), effort high, tagger claude-sonnet-5-5, Organum v0.2.0 (grows) at 62853bade42e (leanprover/lean4:v4.37.0-rc2), reader prompt ed12ada8dd93, tagger prompt 02eb05284e30, code 991254a7e2f4 (commit 4aea2233df85), claim seed 0, up to 3 tries. REAL RUN. Full setup: manifest.json.

| Outcome | Papers |
|---|---|
| full | 57 |
| failed | 2 |
| outside frame | 1 |

Compiled: 57 of 59 papers read (97%).
Has theorem: 53 of 59 papers read (90%).
Unfetchable (no open full text by this method): 59. Not read for no claim: 0.
Tries of compiled files: {1: 36, 2: 20, 3: 1}.
Cost: $88.71 imputed at API list prices ($1.50 per paper read).

Per compiled file: 12.3 records, 8.5 new words, 1.4 library words used (beyond Core).
Word reuse: 78 library words used against 486 new words (14% reused); 32 of 57 files use at least one library word.

Most used library words: `GroupMeanWithSpread` (11), `PValueAsReported` (9), `ReportedTrendDirection` (7), `PrintedValue` (5), `ReportedSignificanceOutcome` (4), `StatedSignificanceLevel` (4), `ReportedPValueBelowLevel` (3), `ScientificLiteracyScoreSummary` (3), `LearnerGender` (3), `ConditionEventCount` (2), `ReportedTrendOfBlinkMeasure` (2), `TableSignificanceMark` (2), `TwoGroupRankTestResult` (2), `UnivariateAnimalModelEstimate` (2), `ActivityRhythmMeanComparison` (2).

Growth: 21 of 57 compiled files passed the judge and joined the library.

**Headline faithful (gate judge and headline judge both pass): 9 of 59 reads**; beside it, each judge alone: gate judge 21 of 59, headline judge 10 of 59. 2 reads without both verdicts (not counted faithful).

**Primary result (targets item 17): both-judges pass rate 0.246** over 59 papers (mean paper score; 28 of 114 frozen claims), 95% interval 0.069 to 0.423 (two-sided, fixed-n Azuma-Hoeffding). Each judge alone: gate 0.483, headline 0.271. "Not stated" answers: 29 of 114 frozen claims (25%). A paper's read is counted above only if all its frozen claims pass.

Headline judge (openai/gpt-6.3-astra): 110 judged; faithful 31 of 110 claim verdicts, theorem (or 'not stated') faithful 59, all records faithful 65; 24 files with paper values outside records. Judge cost $30.54.

Gate judge (claude-sonnet-5-5): 110 judged; faithful 56 of 110 claim verdicts, theorem (or 'not stated') faithful 85, all records faithful 82; 15 files with paper values outside records. Judge cost $15.01.

Plants `plants`, both judges:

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

Plants `plants` (openai/gpt-6.3-astra): 40 of 51 caught (value 4/5, unit 5/5, subject 2/5, condition 5/5, source 4/5, claim stronger 1/2, claim weaker 2/5, outside record 4/5, wrong-source value 10/10, real error 3/4); 0 false alarms on 20 controls; 0 without a verdict.

**Plant miss rate (both judges), plants `plants`: 0.176** (9 of 51 missed by both), exact one-sided 97.5% upper bound 0.309.

Secondary, corrected bound: (P_lo - m_hi)/(1 - m_hi) = -0.347, with P_lo 0.069. References, not registered: independent claims -0.201; confidence sequence P_lo 0.102; stitched sub-Gaussian P_lo 0.000.

| Paper | Outcome | Tries | $ | Gate | Headline judge | Claim |
|---|---|---|---|---|---|---|
| W1569933779 | full | 2 | 0.62 | 1 of 2 claims faithful | 0 of 2 claims faithful | It was shown from the testimony of these men that only one-tenth as many shad reached thei |
| W1858345599 | full | 1 | 0.96 | 1 of 2 claims faithful | 1 of 2 claims faithful | This review shows that the influence of infrastructure design or vessel encounter on vesse |
| W1990791884 | full | 1 | 0.72 | 0 of 2 claims faithful | 0 of 2 claims faithful | There is paramagnetic mineralization deposition in brain gray nuclei of WD patients |
| W2009022397 | full | 1 | 1.60 | 1 of 2 claims faithful | 0 of 2 claims faithful | First, we showed that the AS021 enhancer is specifically activated in early-born Satb2(+)  |
| W2009621114 | full | 1 | 1.71 | 1 of 2 claims faithful | 0 of 2 claims faithful | High incidence of esophageal cancer was found in the patients with HNC. |
| W2015721606 | failed | 3 | 3.23 | - | - | Softly turning trajectories do not induce distortions at any detectable level |
| W2025910005 | full | 1 | 1.33 | 2 of 2 claims faithful | 1 of 2 claims faithful | All of these measures increased as a function of body weight. |
| W2029022527 | full | 3 | 2.16 | 1 of 2 claims faithful | 0 of 2 claims faithful | Thus, the surface layer of the shoot apex of a young plant consisted of many packets of ce |
| W2074858391 | full | 2 | 1.87 | 0 of 2 claims faithful | 0 of 2 claims faithful | In contrast, administration of pifithrin-α (a p53 activity inhibitor) during hypoxia resul |
| W2096394554 | full | 1 | 1.61 | 0 of 2 claims faithful | 0 of 2 claims faithful | paths produced by a given method are more similar to each other than to those from another |
| W2186033577 | full | 1 | 0.26 | 2 of 2 claims faithful | 2 of 2 claims faithful | Its immediacy, surprise, intentness, richness, suspense, its hesitations are irretrievable |
| W2225042611 | outside frame | - | 0.00 | - | - | https://www.ebi.ac.uk/europepmc/webservices/rest/PMC4568541/fullTextXML: https://www.ebi.a |
| W2289624808 | full | 1 | 0.30 | 1 of 1 claims faithful | 1 of 1 claims faithful | The result had showed that the method is effective for block adjustment of SAR data. |
| W2614594241 | full | 2 | 0.98 | 0 of 2 claims faithful | 0 of 2 claims faithful | Parallels between model outcomes and the distribution of hearths in space and time suggest |
| W2757694498 | full | 1 | 0.49 | 1 of 2 claims faithful | 2 of 2 claims faithful | The proposed algorithm allows to rank the models as other known algorithms do, such as the |
| W2945149433 | full | 1 | 1.52 | 2 of 2 claims faithful | 0 of 2 claims faithful | Subjects aged 75-87 showed higher Mg concentration values than those aged 56-74. |
| W2964664560 | failed | 3 | 6.67 | - | - | These findings indicated a strong genetic link between the infected bank voles and human H |
| W2971995058 | full | 1 | 1.20 | 2 of 2 claims faithful | 0 of 2 claims faithful | the PRS increased with statistical significance in the three elements of repose, fascinati |
| W2995770081 | full | 1 | 0.70 | 0 of 2 claims faithful | 0 of 2 claims faithful | a 21 yr old pregnant female who was not a classical case of preeclampsia i.e.without the p |
| W2999294611 | full | 2 | 1.96 | 0 of 2 claims faithful | 0 of 2 claims faithful | We further showed that decreased PEDF levels in hepatocytes in vitro resulted in elevated  |
| W3012239177 | full | 1 | 0.35 | 0 of 1 claims faithful | 0 of 1 claims faithful | The results showed that this model achieved good teaching effects and had a guiding signif |
| W3041841572 | full | 2 | 0.99 | 2 of 2 claims faithful | 2 of 2 claims faithful | The accuracy of patella was lower than that of cervical vertebra. |
| W3046196661 | full | 1 | 1.97 | 0 of 2 claims faithful | 0 of 2 claims faithful | As the concentration of 2-ME increased, the RNA and protein expression levels of VEGF and  |
| W3092628261 | full | 2 | 2.90 | 0 of 2 claims faithful | 0 of 2 claims faithful | This was concurrent with Mavs-/- mice mounting a strong T cell response to primary RSV inf |
| W3194950204 | full | 1 | 1.55 | 2 of 2 claims faithful | 2 of 2 claims faithful | From the eight cases, only three were real pleural mesotheliomas. |
| W3214903704 | full | 1 | 1.59 | 0 of 2 claims faithful | 0 of 2 claims faithful | On the other hand, the supply of oxaloacetate from d-Asp by ChDDO was not able to prevent  |
| W4200371516 | full | 2 | 2.37 | 1 of 2 claims faithful | 1 of 2 claims faithful | Four patients arrived on nasal oxygen support. |
| W4239267511 | full | 2 | 1.07 | 2 of 2 claims faithful | 2 of 2 claims faithful | The body of shift workers functions with a constant level of stress inregard to regulatory |
| W4280549393 | full | 2 | 1.02 | 2 of 2 claims faithful | 2 of 2 claims faithful | Over the past three decades, research into the dynamics of the commercialisation of the Ru |
| W4297774623 | full | 2 | 2.30 | 0 of 2 claims faithful | 0 of 2 claims faithful | Compared with the control group, the apoptosis rates in the 20%, 40%, and 60% hydrogen gas |
| W4307711408 | full | 2 | 0.71 | 1 of 2 claims faithful | 1 of 2 claims faithful | Justice reform is a mechanism that made it possible for citizens to increase their trust i |
| W4319655793 | full | 2 | 1.13 | 0 of 1 claims faithful | 0 of 1 claims faithful | The results show that abstract metabolic networks discriminate macro evolutionary events,  |
| W4323670390 | full | 2 | 1.02 | 2 of 2 claims faithful | 1 of 2 claims faithful | which is comparatively analyzed to dominate the related static strategy |
| W4361028517 | full | 2 | 1.70 | 1 of 2 claims faithful | 1 of 2 claims faithful | The results of the analysis test using Confirmatory Factor Analysis (CFA) show that the co |
| W4367720823 | full | 1 | 0.28 | 2 of 2 claims faithful | 0 of 2 claims faithful | The article also emphasizes the need to apply ethical principles in the process of using d |
| W4376630586 | full | 1 | 1.00 | 2 of 2 claims faithful | 0 of 2 claims faithful | Trained on a consolidated set of features, including those reflecting the intrinsic dynami |
| W4378651341 | full | 2 | 1.22 | 0 of 2 claims faithful | 0 of 2 claims faithful | the prediction effect of the goaf boundary with high resolution is in line with the actual |
| W4379031259 | full | 1 | 0.40 | 0 of 2 claims faithful | 0 of 2 claims faithful | Based on the results of data analysis of the financial statements of PT Bank Amar Indonesi |
| W4389283449 | full | 1 | 0.55 | 2 of 2 claims faithful | 1 of 2 claims faithful | When compared to other states, the Gross Enrollment Ratio (GER) is 51.4 percent, compared  |
| W4390146061 | full | 2 | 6.05 | 2 of 2 claims faithful | 1 of 2 claims faithful | identified five transcription factors (Skn7, Dpb4, Cap1, Dal81 and Stp2) involved in the r |
| W4391943925 | full | 1 | 0.70 | 2 of 2 claims faithful | 2 of 2 claims faithful | there exists a contextual and methodological gap relating to food safety regulations. |
| W4392659331 | full | 2 | 1.95 | 1 of 2 claims faithful | 1 of 2 claims faithful | Four patients (57.1%) experienced transient leukopenia (white blood cell count < 4000/mL). |
| W4399513379 | full | 2 | 2.14 | 2 of 2 claims faithful | 1 of 2 claims faithful | Based on the REML method, genetic correlation ranged from 0.433 (between traits of surviva |
| W4399693064 | full | 1 | 2.24 | 1 of 2 claims faithful | 0 of 2 claims faithful | The study's findings suggest that the oil and gas industry should foster relationships wit |
| W4400582349 | full | 2 | 0.78 | 2 of 2 claims faithful | 2 of 2 claims faithful | Diverging from existing criteria, this lemma represents a significant extension of prior f |
| W4405330505 | full | 1 | 0.87 | 0 of 2 claims faithful | 0 of 2 claims faithful | In this way, we show how aquatic animals have been systematically appropriated, exploited, |
| W4406221861 | full | 1 | 5.69 | 2 of 2 claims faithful | 0 of 2 claims faithful | Our analysis spans 9 different countermeasures against 5 classes of Spectre attacks, which |
| W4407343745 | full | 1 | 0.79 | 1 of 2 claims faithful | 1 of 2 claims faithful | In allergic and non-allergic rhinitis, the sensitivity, specificity, positive predictive v |
| W7164815919 | full | 1 | 0.75 | 2 of 2 claims faithful | 2 of 2 claims faithful | Wrong-limb BP cuff placement attempts occurred in 30 of 50 encounters (60%) in the chart-o |
| W7166322672 | full | 1 | 1.27 | 2 of 2 claims faithful | 0 of 2 claims faithful | One of the significant findings of the study is the existence of a meaningful relationship |
| W7208785780 | full | 1 | 1.20 | 0 of 2 claims faithful | 1 of 2 claims faithful | The caffeine withdrawal score decreased as the duration of fasting increased (p < 0.001). |
| W7214274932 | full | 1 | 1.51 | 1 of 2 claims faithful | 0 of 2 claims faithful | The linear sensitivity in the low H2O2 concentration region (up to 20 μmol L -1 ) increase |
| W7217986813 | full | 1 | 0.77 | 1 of 2 claims faithful | 0 of 2 claims faithful | The findings of data showed that online teaching has a significant effect on student achie |
| W7220573819 | full | 1 | 1.69 | 0 of 2 claims faithful | 0 of 2 claims faithful | The semi-FFQ exhibited strong content validity (item-level index ≥ 0.8 for 37 items; scale |
| W7223680952 | full | 2 | 1.64 | 0 of 2 claims faithful | 0 of 2 claims faithful | The results indicate that the developed system enables customers to easily access tour pac |
| W7225145950 | full | 1 | 0.92 | 0 of 2 claims faithful | 0 of 2 claims faithful | Three key factors have an impact on the evolution of intelligent factory tourism in China, |
| W7225912532 | full | 1 | 1.46 | 1 of 2 claims faithful | 0 of 2 claims faithful | some signs in speech are not enough to reliably determine whether a person is lying or gui |
| W7251066638 | full | 1 | 0.95 | 2 of 2 claims faithful | 0 of 2 claims faithful | All indicators were also in the very low category, with the highest achievement in the abi |
| W7252708843 | full | 1 | 1.01 | 0 of 2 claims faithful | 0 of 2 claims faithful | The research results show that OJK is constructed as an independent state agency that inte |
| W7252762483 | full | 1 | 0.29 | 0 of 1 claims faithful | 0 of 1 claims faithful | Due to the fact that the impact of management standardization on the quality of life of th |

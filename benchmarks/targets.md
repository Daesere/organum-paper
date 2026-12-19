# Targets file (draft, to freeze after one dev run per experiment)

Fixed before the real run. Items marked ? need Thoma's value or a count from the pool.

## Global
- Hard cost stop $500 total; $5 per paper cap; 2(a) needs about 200 cheap calls.
- Dev papers/trials are excluded from the real draw. Everything below is frozen after the dev run (and, for 2(b), after the 10-task pilot).
- Model versions and prompt hashes recorded here before the run.

## 2(a) Calibration, clinical trials
1. Source: dated AACT snapshot ?(date, hash). Filter: completed interventional Phase 2–4, posted results, CI on the first primary outcome. Earlier = posted before the model's training cut-off; test = posted after. Count the pool first; draw 200 test trials by seed from a public beacon ?(round).
2. Classes: top-level MeSH tree for condition; registry intervention type plus first ATC level for drugs. "Similar" = same condition class and intervention class.
3. Favoured direction coded by a fixed rule on arm roles and measure title; unresolved trials dropped and counted.
4. Arms: Organum base rate; model-stated confidence (same model as 2(b), one frozen prompt, verbalised probability, temperature 0, registration record only); registry baseline (L2 logistic regression on phase, class, enrolment bin, sponsor type, masking, fit on all earlier trials).
5. 5 equal-mass bins; 90% conformal coverage.
6. Target: lower Brier than both baselines, paired permutation test at 5%. ?(minimum effect)

## 2(b) Alignment, clinical trials
7. About 8 templates over registry fields written by Thoma; a model from another family expands to 200 variants; all pre-registered.
8. Reference formalisations generated from template code; auditors check a random 40 plus every instruction they flag.
8b. Outside instructions: 20 more, not from templates, adapted from real trial eligibility or selection criteria or written by a volunteer who has not seen the templates; reference formalisations written by hand and audited like item 8; run through both arms and reported separately from the template tasks. ?(source of criteria, volunteer)
9. Gated arm: Opus formaliser, up to 3 attempts, one capped proof search per task, abstain on time-out. Prompt-only arm uses the same model. Abstention matching rule ?.
10. Human judges: 2 volunteers per task, a third on disagreement; agreement reported; authors do not judge tasks they wrote.
11. b = 0.9 with the exact upper bound on the held-out half; final margin fixed after the 10-task pilot gives the prompt-only rate.

## Fig. 1 OpenAlex
12. Pool: article, English, retrievable full text, abstract ≥ 150 words, dated snapshot ?(date, hash). Papers with unretrievable text are removed from the frame before the draw and the exclusion rate reported. n = 114, one claim each, beacon ?(round).
13. Reader: Opus, nine plain rules (MAT-READ-6a), library lookup; the textbook layer is 2–3 named open sources in fixed lookup order ?(sources); cap tries per claim and cost per paper; frozen tagger prompt.
14. Secondary comparison (Kimina, a frontier model) on 20 papers only.
15. Audit: 2 auditors per item, third on disagreement; ≥ 90% on 20 screening items; ≤ 60 items per auditor; no auditing own claims.
16. Plants: 40 plants plus 20 controls on a separate set; 50% real reader errors, 25% second family, 25% person-written.
17. Thresholds: compile ≥ 100/114 and faithful ≥ 95/114 (exact bounds 80% and 75%). Time-uniform betting confidence sequence at 5%, with sequence thresholds set from dev papers and fixed higher than the fixed-n ones ?(104 compile, 100 faithful as a starting guess).
18. Run order: 2(a), then the 10-task 2(b) pilot, then freeze reader and library policy, then Fig. 1 last.

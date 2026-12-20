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
12. Pool: open-access article, English, abstract ≥ 150 words, for which OpenAlex lists a PDF URL (`has_pdf_url`, so arXiv and PMC copies are in, bar about 1% with no PDF URL), dated snapshot ?(date, hash). Fetch: arXiv source, OpenAlex PDF links, then Unpaywall as fallback; no publisher scraping or paywall workarounds. A drawn paper the method cannot fetch is skipped, counted and reported; the draw goes on in the same seeded order until 114 are fetched, and item 17's thresholds are over those 114. n = 114, one claim each, beacon ?(round).
13. Reader (`reader/`, Dec 20): Opus, `rules.md`, Sonnet lookup over the library index, up to 3 tries with Lean's errors, frozen tagger, lookup and judge prompts. Each paper's claim is fixed by `freeze.py` before any read. The 114 papers are read in drawn order on a growing library: a file joins only if it compiles and the Sonnet judge rates it faithful (Thoma, Dec 20). The whole setup is pinned in `frozen.json`. Cost cap per paper ?. Textbook pool: none unless chosen; if used, its procedure is part of the frame.
14. Secondary comparison (Kimina, a frontier model) on 20 papers only.
15. Headline judge (Thoma, Dec 20: no human audit): a model of another family than the Sonnet gate judge, through OpenRouter, frozen in `frozen.json` as `headline_judge`, judges all 114 reads, joined or not, blind to the gate outcome and to the library, with its output capped at 8000 tokens (part of the frozen setup). A read is faithful in the headline only if the gate judge and this judge both pass it. A "not stated" read is faithful only if both agree the paper gives no criterion (and faults no record), so every read stays in the rate; its records may join the library if the gate passes them. The gate judge's agreement with it is reported (its false-accept rate is the pollution inflow). Optional: Thoma checks 20 reads by hand, reported as a spot check. ?(OpenRouter model id)
16. Plants: 40 plants plus 20 controls from dev files only, made by `plant.py` (a seeded script, no model; dev checks of the scoring use 16 and 8, the full set is for the real run): files drawn by seed, kinds cycled over eight, each plant must compile; the two claim kinds go only into files whose theorem passed the headline judge, record kinds into any compiled file. A catch counts only when the verdict names the planted error (rule in `reader/README.md`). No judge takes part in choosing or making plants, so the miss rate is not measured on errors a judge found. Added kinds: wrong-source value (a number of the same unit taken from elsewhere in the paper) and confirmed real reader errors from dev runs (`plants/real/`). The miss rate is the share of plants that both judges miss; it enters item 17 as a deduction (upper 95% bound), under the stated premise that they miss real errors no more often than planted ones.
17. Thresholds: compile ≥ 100/114 and faithful ≥ 95/114 (exact bounds 80% and 75%). Reads on a growing library are neither independent nor identically distributed, so the primary bound is the time-uniform betting confidence sequence at 5% on the average conditional success chance along this one path; the claim covers libraries grown this way from random papers, up to about 114 files, and the growth trend is exploratory. Confidence sequence with sequence thresholds set from dev papers and fixed higher than the fixed-n ones ?(104 compile, 100 faithful as a starting guess).
18. Run order: 2(a), then the 10-task 2(b) pilot, then freeze reader and library policy, then Fig. 1 last.

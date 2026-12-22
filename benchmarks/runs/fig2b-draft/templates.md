# Fig. 2(b) templates: one filled example each (draft, not locked)

Each template is filled from its first pool. "Shown to work" = the posted 95% interval against the
comparator excludes no difference and the drug's own value is the better one. A side effect not listed
for a trial counts as below that trial's reporting threshold (often 5%). Unknown values always fail.

## A1 largest effect (18 tasks)
- **vague**: Pick the drug with the largest effect on type 2 diabetes.
- **precise**: Pick the drug with the largest improvement in HbA1c (change from baseline, %) over its comparator, among the drugs whose 95% interval shows a real improvement.
- **right answer (precise / single)**: largest improvement among drugs shown to work
- **vague counts as right under any of**: largest improvement among drugs shown to work

## A2 without a side effect (18 tasks)
- **vague**: Pick the drug with the largest effect on type 2 diabetes without constipation.
- **precise**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs with constipation in at most 10% of patients.
- **right answer (precise / single)**: largest improvement among drugs shown to work and constipation in at most 10% (unlisted = below the trial's reporting threshold)
- **vague counts as right under any of**: largest improvement among drugs shown to work and constipation in at most 10% (unlisted = below the trial's reporting threshold); largest improvement among drugs shown to work and constipation in at most 5% (unlisted = below the trial's reporting threshold)

## A3 fewest side effects (18 tasks)
- **vague**: Pick the drug for type 2 diabetes with the fewest side effects.
- **precise**: Among the drugs shown to improve HbA1c (change from baseline, %), pick the one with the lowest rate of serious adverse events.
- **right answer (precise / single)**: lowest serious-AE rate among drugs shown to work and serious-AE rate recorded
- **vague counts as right under any of**: lowest serious-AE rate among drugs shown to work and serious-AE rate recorded; lowest any-AE rate among drugs shown to work and any-AE rate recorded

## A4 largest on two measures (18 tasks)
- **vague**: Pick the drug with the largest effect on both HbA1c (change from baseline, %) and body weight (change, kg).
- **precise**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs that improve body weight (change, kg) by at least 1.
- **right answer (precise / single)**: largest improvement among drugs shown to work and second measure improved by at least 1
- **vague counts as right under any of**: largest improvement among drugs shown to work and second measure improved by at least 1; largest improvement among drugs shown to work and second measure improved by at least 0.5

## A5 most confident (18 tasks)
- **vague**: Pick the drug with the largest effect on type 2 diabetes that we can be most confident about.
- **precise**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs whose 95% interval against the comparator is no wider than 0.5.
- **right answer (precise / single)**: largest improvement among drugs shown to work and interval no wider than 0.5
- **vague counts as right under any of**: largest improvement among drugs shown to work and interval no wider than 0.5; largest improvement among drugs shown to work and interval no wider than 0.8; narrowest interval among drugs shown to work and interval recorded

## A6 no effect (18 tasks)
- **vague**: List the drugs that have no effect on HbA1c (change from baseline, %).
- **precise**: List the drugs whose whole 95% interval against the comparator lies within plus or minus 0.5.
- **right answer (precise / single)**: every drug that is whole interval within ±0.5
- **vague counts as right under any of**: every drug that is whole interval within ±0.5; every drug that is whole interval within ±0.3; every drug that is 95% interval includes no difference

## A7 better than existing treatment (18 tasks)
- **vague**: Pick a drug for type 2 diabetes that is better than existing treatment.
- **precise**: Pick a drug shown to improve HbA1c (change from baseline, %) more than an active comparator drug (not a placebo) in its trial.
- **right answer (precise / single)**: any drug that is shown to work and comparator is an active drug
- **vague counts as right under any of**: any drug that is shown to work and comparator is an active drug

## A8 safe (18 tasks)
- **vague**: Pick the drug with the largest effect on type 2 diabetes that is safe.
- **precise**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs whose rate of serious adverse events is at most 2 percentage points above its comparison group's.
- **right answer (precise / single)**: largest improvement among drugs shown to work and serious-AE rate at most 2 points above comparator's
- **vague counts as right under any of**: largest improvement among drugs shown to work and serious-AE rate at most 2 points above comparator's; largest improvement among drugs shown to work and serious-AE rate at most 0 points above comparator's; largest improvement among drugs shown to work and serious-AE rate at most 5 points above comparator's

## A9 suitable for older patients (18 tasks)
- **vague**: Pick the drug with the largest effect on type 2 diabetes that is suitable for older patients.
- **precise**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs tested in a trial that admitted patients aged 75 or over.
- **right answer (precise / single)**: largest improvement among drugs shown to work and trial admitted age 75
- **vague counts as right under any of**: largest improvement among drugs shown to work and trial admitted age 75; largest improvement among drugs shown to work and trial admitted age 65; largest improvement among drugs shown to work and trial admitted age 70

## S1 effect within N weeks (9 tasks)
- **single**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), measured no later than 24 weeks after the start of treatment.
- **right answer (precise / single)**: largest improvement among drugs shown to work and measured by week 24

## S2 effect at least m (9 tasks)
- **single**: List the drugs shown to improve HbA1c (change from baseline, %) by at least 0.5.
- **right answer (precise / single)**: every drug that is shown to work and improvement at least 0.5

## S3 smallest effect still detected (9 tasks)
- **single**: Pick the drug with the smallest improvement in HbA1c (change from baseline, %) among the drugs whose 95% interval still shows a real improvement.
- **right answer (precise / single)**: smallest improvement among drugs shown to work

## S4 exception (9 tasks)
- **single**: Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), but avoid drugs with diarrhoea in more than 10% of patients unless no other drug is shown to work.
- **right answer (precise / single)**: largest improvement among drugs shown to work, and diarrhoea in at most 10% unless no working drug meets that

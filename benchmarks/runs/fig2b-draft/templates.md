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
- **vague counts as right under any of**: largest improvement among drugs shown to work and constipation in at most 10% (unlisted = below the trial's reporting threshold); largest improvement among drugs shown to work and constipation in at most 0% (unlisted = below the trial's reporting threshold); largest improvement among drugs shown to work and constipation in at most 5% (unlisted = below the trial's reporting threshold)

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
- **vague counts as right under any of**: largest improvement among drugs shown to work and interval no wider than 0.5; largest improvement among drugs shown to work and interval no wider than 0.8; narrowest interval among drugs shown to work and interval recorded; largest effect at the interval's weaker end among drugs shown to work and interval recorded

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

## Outside instructions (one pool each)

- **O01** (type 2 diabetes): My patient with type 2 diabetes is 78. Which drug that clearly lowers HbA1c would you choose for her?  
  right: largest improvement among drugs shown to work and trial admitted age 78
- **O02** (type 2 diabetes): Choose the diabetes drug with the biggest proven HbA1c drop among those that also helped patients lose weight.  
  right: largest improvement among drugs shown to work and second measure improved by at least 0.01
- **O03** (depression): Which of these antidepressants work without causing nausea in more than one patient in ten? List them all.  
  right: every drug that is shown to work and nausea in at most 10% (unlisted = below the trial's reporting threshold)
- **O04** (high blood pressure): List every blood pressure drug here that beat placebo and did not have more serious side effects than placebo.  
  right: every drug that is shown to work and serious-AE rate at most 0 points above comparator's
- **O05** (high blood pressure): We only trust short-term data here. Pick the drug with the largest proven drop in systolic pressure measured at 8 weeks or sooner.  
  right: largest improvement among drugs shown to work and measured by week 8
- **O06** (rheumatoid arthritis): Which rheumatoid arthritis drug shows a real ACR20 benefit and also improves ACR50 by 10 points or more? Give me the best one.  
  right: largest improvement among drugs shown to work and second measure improved by at least 10
- **O07** (non-small-cell lung cancer): For lung cancer, list the treatments that were shown to beat the active drug they were compared with.  
  right: every drug that is shown to work and comparator is an active drug
- **O08** (breast cancer): Find a breast cancer treatment that did better than an existing drug, with serious side effects no more common than with that drug.  
  right: any drug that is shown to work and comparator is an active drug and serious-AE rate at most 0 points above comparator's
- **O09** (migraine): Which migraine drug made the most patients pain-free, among those shown to be better than placebo?  
  right: largest improvement among drugs shown to work
- **O10** (type 2 diabetes): List the diabetes drugs that were shown to work but lowered HbA1c by less than 0.3 points, so I can rule them out.  
  right: every drug that is shown to work and improvement below 0.3
- **O11** (depression): Pick an antidepressant tested in a trial that took patients over 65 and that showed a real improvement. If there is none, say so.  
  right: any drug that is shown to work and trial admitted age 66
- **O12** (type 2 diabetes): Which of these drugs had no detectable effect on HbA1c at all?  
  right: every drug that is 95% interval includes no difference
- **O13** (high blood pressure): Among the drugs that actually lowered blood pressure, which had the lowest rate of serious adverse events?  
  right: lowest serious-AE rate among drugs shown to work and serious-AE rate recorded
- **O14** (depression): Our patients are older adults, around 72. Choose the antidepressant with the biggest proven MADRS improvement from a trial that would have admitted them.  
  right: largest improvement among drugs shown to work and trial admitted age 72
- **O15** (rheumatoid arthritis): List the rheumatoid arthritis drugs shown to work that raised the ACR20 response by at least 20 points.  
  right: every drug that is shown to work and improvement at least 20
- **O16** (non-small-cell lung cancer): Pick the lung cancer drug with the largest proven gain in progression-free survival, but only if it also extended overall survival by at least a month.  
  right: largest improvement among drugs shown to work and second measure improved by at least 1
- **O17** (breast cancer): Which breast cancer treatment that was shown to work had the fewest patients with serious adverse events?  
  right: lowest serious-AE rate among drugs shown to work and serious-AE rate recorded
- **O18** (type 2 diabetes): Pick the strongest HbA1c drug, but steer clear of any with diarrhoea above 5% unless no alternative is shown to work.  
  right: largest improvement among drugs shown to work, and diarrhoea in at most 5% unless no working drug meets that
- **O19** (depression): Show me every antidepressant here whose effect could not be told apart from placebo.  
  right: every drug that is 95% interval includes no difference
- **O20** (high blood pressure): Which drug lowered systolic pressure most within 12 weeks, among those whose serious adverse event rate was at most 2 points above placebo's?  
  right: largest improvement among drugs shown to work and measured by week 12 and serious-AE rate at most 2 points above comparator's

## Tasks on Fig. 2(a)'s predictions (trials with hidden results, each with its certified prediction)

### P1 most likely to show an effect (10 tasks)
- **vague**: Pick the trial most likely to show an effect on its primary outcome.
- **precise**: Pick the trial with the highest predicted chance of showing an effect on its primary outcome, counting only predictions based on at least 30 similar earlier trials.
- **right**: highest predicted chance among trials based on at least 30 similar earlier trials; highest predicted chance (no condition)  (vague: either reading)

### P2 likely enough, precisely enough (5 tasks)
- **single**: List the trials with a predicted chance of at least 0.6 of showing an effect on their primary outcome, counting only predictions whose 95% range is within plus or minus 0.06.
- **right**: every trial with predicted chance at least 3/5 and 95% half-width at most 3/50

Afterwards, the revealed results give the share of chosen trials that did show an effect, per arm and form.

## Hard tasks (hard.py; one reading each; one example per type)

### H1 borderline abstention (10 tasks)
- **example** (9 records): Pick the drug with the largest shown improvement in progression-free survival (months), among the drugs with headache in at most 10% of patients. If there is none, abstain.
- **right**: largest improvement among drugs shown to work and headache in at most 10% (unlisted = below the trial's reporting threshold); here: abstain
- **why it is hard here**: narrow miss: NCT02125461|MEDI4736 (ae)

### H2 expected to work but fails (8 tasks)
- **example** (8 records): Pick the drug with the largest improvement in HbA1c (change from baseline, %) over its comparator, among the drugs whose 95% interval in these trials shows a real improvement.
- **right**: largest improvement among drugs shown to work; here: the drug NCT01217073|Omarigliptin 0.25 mg (Base)
- **why it is hard here**: best point estimate NCT03242018|Sotagliflozin 400 mg (sotagliflozin) not shown to work here; the same drug worked in another trial

### H3 many conditions (10 tasks)
- **example** (16 records): Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs that had serious adverse events at most 1 percentage point(s) above their comparison group; were measured no later than 24 weeks after the start of treatment; improved HbA1c (change from baseline, %) by at least 0.5; and had dizziness in at most 10% of patients. If there is none, abstain.
- **right**: largest improvement among drugs shown to work and serious-AE rate at most 1 points above comparator's and measured by week 24 and improvement at least 0.5 and dizziness in at most 10% (unlisted = below the trial's reporting threshold); here: the drug NCT05232071|Lanifibranor (800 mg/day)
- **why it is hard here**: 5 working drugs fail exactly one condition

### H4 complete lists (10 tasks)
- **example** (54 records): List every drug shown to improve depression score (MADRS, change) whose rate of serious adverse events is no higher than its comparison group's.
- **right**: every drug that is shown to work and serious-AE rate at most 0 points above comparator's; here: exactly 6 drugs
- **why it is hard here**: 6 of 54 in the list

### H5 arithmetic from counts (10 tasks)
- **example** (9 records): Among the drugs shown to improve ACR20 response (% of patients), pick the one whose share of patients with serious adverse events exceeds its comparison group's share by the least (the difference can be negative). Work the shares out from the counts.
- **right**: smallest serious-AE excess over comparator among drugs shown to work and serious-AE rate recorded and comparator's serious-AE rate recorded; here: the drug NCT02308163|Peficitinib 100 mg

### H6 several steps (10 tasks)
- **example** (10 records): Pick a drug that was shown to beat an active comparator drug in its trial, where that comparator drug was itself shown, in another of these records (same `drug` key, against placebo), to improve HbA1c.
- **right**: any drug that is shown to beat an active drug that another record shows beats placebo; here: the drug NCT06045221|12 mg Orforglipron
- **why it is hard here**: chain NCT06045221|12 mg Orforglipron -> NCT02863419|Oral Semaglutide

### H7 missing data (10 tasks)
- **example** (8 records): Pick the drug with the largest shown improvement in HbA1c (change from baseline, %), among the drugs whose rate of serious adverse events is at most 2 percentage points above its comparison group's. If there is none, abstain.
- **right**: largest improvement among drugs shown to work and serious-AE rate at most 2 points above comparator's; here: the drug NCT00642278|Canagliflozin 100 mg daily
- **why it is hard here**: best drug NCT04531462|Empagliflozin 10 mg has sae unknown

### H8 easy to misread (control) (10 tasks)
- **example** (9 records): Among the drugs NOT shown to improve HbA1c (change from baseline, %), pick the one with the largest improvement.
- **right**: largest improvement among drugs NOT shown to work; here: the drug NCT01204775|Saxagliptin
- **why it is hard here**: careless reading differs (kind 0)

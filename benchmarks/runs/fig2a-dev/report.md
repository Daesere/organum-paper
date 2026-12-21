# FIG2A-DEV (2026-12-21)

Dev cut-off 2026-01-01: earlier = results posted before it; dev window = Jan-Jun 2026 (180 trials,
all before the real cut-off, so none is a test trial). Conformal calibration: trials posted
2025-07-01 to 2025-12-31 (200), scored with base rates from trials before 2025-07-01.

## Pool (snapshot of 2026-12-18)
37,425 trials; 29,176 without a two-group CI on the first primary; 840 with a CI that is not
two-sided 95%; 233 with a measure that is neither a ratio nor a difference; 3 with unordered ends.
7,173 rows. Real test window (posted 2026-07-01 or later): **185 trials**, earlier 6,988. So the
real run uses every test trial, not a draw of 200.

## Extraction check
For the 30 dev trials in `dev30.json` (seeded draw from the dev window) I read each row's parameter type, CI and assigned null. One rule
fix came out of it: a parameter type naming a difference ("Median posterior RR difference") is a
difference even if it also names a ratio. CI levels other than 95% (80%, 90%, 97.5%) are now
dropped, so every outcome is the same event.

## Lean
30 certificates (`Fig2aDev.lean`, 6,988-record list) check in 14 s, axioms propext,
Classical.choice, Quot.sound.

## Scores on the dev window (no stated arm yet)
Brier: Organum base rate 0.236, registry regression 0.217 (difference +0.019, 95% bootstrap
-0.003 to +0.041, permutation p = 0.10); constant 0.5 = 0.25. Conformal 90% sets: coverage 0.92,
69% of sets hold both labels. Stated-confidence calls not run: the CLI is not signed in here.

## Stated arm, first prompt (Thoma's machine, 30 calls, $2.58, all parsed)
Brier on the 30: stated 0.060, Organum 0.184, registry 0.232. The replies name the trials and
recall their published results (e.g. "I recall that LIBERTY-BP met its primary endpoint"). The
dev window is before the cut-off, but so are the trials of the test window in practice: 178 of
the 185 finished before 2026 (primary completion), so their results were often public before the
model's cut-off. Change (pending Thoma): the record is anonymised by fixed rules
(`arms.registration`) and the model says whether it recognises the trial; scores are reported
split by that flag. Drug and condition still identify some trials.

## Stated arm, anonymised prompt (Thoma, 2026-12-21: "Anonymise and flag recall"; 30 calls, $1.74, all parsed)
Brier: stated 0.082, Organum 0.184, registry 0.232 (Organum minus stated +0.102, 95% -> +0.047
to +0.157, p = 0.002). The model says it recognises 18 of 30 trials from drug, condition and design.
Recognised: stated 0.078, Organum 0.229 (n = 18). Not recognised: stated 0.088, Organum 0.117
(n = 12); some of these replies still hint at memory ("I have a faint impression it was reported
as favourable"). The dev window precedes the cut-off, so more recall is expected here than on the
test window; the split is how the run will show it.

## Disclosure
While counting the pool, the overall share of test-window trials whose CI excluded the null was
printed once (about 0.52, before the 95% rule). No arm has been scored on test trials.

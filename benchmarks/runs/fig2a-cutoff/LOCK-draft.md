# DRAFT, not locked (built 2026-12-23; nothing has called a model on these trials)

**Question.** Does a language model's lead over a no-recall registry rate shrink on trials that
completed after its training cutoff?

**Where this comes from.** The question was raised by an exploratory finding on Part B of the
past-trials test (`runs/fig2a-past/cutoff-explore.json`, commit 2317c00). There, Opus 4.6's stated
answers beat the registry rate by 0.091 Brier on the 412 trials that completed before its cutoff. On
the 48 that completed after, they beat it by only 0.003: a drop of 0.088 [0.014, 0.171]. With 48
trials, that finding is too thin to stand alone. This test asks the same question of a model with an
earlier cutoff, so that many more trials fall after it.

**What a result can say.** A drop shows the pattern for one language model (GPT-4o): its lead over a
no-recall rate is larger on trials it could have learned about. It does **not** show that Opus 4.6
itself recalled anything. No drop, after a passed lead check, would mean that this model's lead does
not depend on the cutoff.

## Model
- **Model.** OpenAI GPT-4o, snapshot `gpt-4o-2024-08-06`. Its knowledge cutoff is **1 Oct 2023**
  ([OpenAI model page](https://developers.openai.com/api/docs/models/gpt-4o)). It is deprecated and
  shuts down on **14 Jan 2027** ([deprecations](https://developers.openai.com/api/docs/deprecations)),
  so the run must finish before then.
- **Routing.** Calls go through OpenRouter as `openai/gpt-4o-2024-08-06`, with provider
  `{order: ["openai"], allow_fallbacks: false}`. Every call records the served model, the provider and
  the system fingerprint. The run stops if any call is served by another model or provider.
- **No web search.** No `:online` suffix and no web plugin are used. GPT-4o is not a reasoning model.
- **Settings.** Temperature 0, seed 20261224, at most 2,000 output tokens. A reply cut off by the token
  limit stops the run.
- **Prompt.** `fig2a/stated.md` v2, the same prompt Opus 4.6 had, sent as the system message. The user
  message holds the same anonymised record (`arms.registration`), and the reply carries the same
  recognition flag.

## Trials
- **Pool.** Every usable trial of the frozen 18 Dec rows (`fig2a/rows.jsonl`, sha256 c9ef9f54…) with
  results first posted from **2023-07-01 to 2026-12-18**, less the 30 prompt-development trials:
  **1,329 trials**. Every one has a primary completion date in the 18 Dec snapshot
  (`completion.json`).
- **Lead-check draw.** 100 trials, drawn with seed 20261224 from the 775 that completed before Oct
  2023 (`lead-draw.json`). They are **left out of the main test**.
- **Main test.** The other **1,229 trials**:
  - **Before the cutoff** (completed before Oct 2023): **675**.
  - **After the cutoff** (completed Oct 2023 or later): **554**.
- **Earlier use of these trials.** Every trial in the pool was scored before, by the registry rate
  (DEV2, retest) and, for those posted from 2025-09, by Opus 4.6 (Part B). No OpenAI model has been
  asked about any of them. The registry rate here is only the no-recall comparator; it is not what is
  tested.
- **Results posted after the cutoff.** 579 of the 675 before-cutoff trials posted their results only
  after Oct 2023, so their registry results were not public at GPT-4o's cutoff. A paper may still have
  been. This is one reason for the lead check, and the main result is also given split by posting
  date.

## Predictors
- **Registry rate (no recall).** `Lewis2026.shrunkRate`, M = 50, phase > condition > intervention, as
  frozen in the retest. It is fitted in rolling half-year windows on the trials posted before each
  window opens (7 windows). There is one `decide +kernel` certificate per trial
  (`lean/CutoffW0.lean` … `CutoffW6.lean`, written by `cutoff.py build` and not committed, like Part A's).
- **GPT-4o stated.** The `p` in its reply. A reply with no usable answer counts as 0.5, and these are
  counted.
- **GPT-4o inside Organum (secondary).** `Lewis2026.adjustedIn` (band of fifths, (k + 1)/(n + 2)),
  fitted within each recognition frame by a 2-fold cross-fit (seed 20261224) over the 1,229. There is
  one certificate per trial with a recognition answer.

## Lead check (before the main test, fixed now)
- **Measure.** On the 100 lead-check trials, the lead is the mean over trials of (registry squared
  error minus GPT-4o squared error). The 95% interval is a paired bootstrap (10,000 resamples).
- **Rule.** **Go** only if the lead is at least **0.04** (about half of Opus 4.6's 0.091) **and** its
  95% lower bound is above 0.
- **On stop.** The main test does not run with GPT-4o. We report that GPT-4o has no lead to lose
  before its cutoff, so the drop cannot be tested with it. The fallback rule below then applies.
- **Power.** At n = 100 the standard error is about 0.023. A lead like Opus 4.6's (0.09) passes with
  room to spare; a true lead of exactly 0.04 passes a bit under half the time (about 0.4).

## Fallback: GPT-4.1 (named now, its own rule)
- **When it runs.** GPT-4.1 runs **only** if one of these holds:
  - GPT-4o's lead check says stop; or
  - GPT-4o cannot be served by OpenAI on OpenRouter before any GPT-4o main call is made. Thomas then
    writes `GPT4O-UNAVAILABLE.md` with the error.
- **When it does not run.** It never runs because of the main test's result.
- **Model.** `openai/gpt-4.1-2025-04-14`. Its knowledge cutoff is **1 Jun 2024**
  ([OpenAI model page](https://developers.openai.com/api/docs/models/gpt-4.1)). It also shuts down on
  14 Jan 2027.
- **How it runs.** It uses the same 100 lead-check trials (all completed before Oct 2023, so before its
  cutoff too), the same lead rule, and, on go, the same 1,229 main trials split at Jun 2024: **876
  before and 353 after**.
- **If its lead check also says stop,** the test ends there and both stops are reported.
- **Enforcement.** The code refuses GPT-4.1 unless one of the two conditions holds, and refuses either
  model's main test unless its own lead check said go.

## Primary test
- **Measure.** For the model that runs the main test: the **drop** = mean lead on trials completed
  before the cutoff minus mean lead on trials completed after it, using the raw stated answers.
- **Interval and p.** The 95% interval is a bootstrap within groups (10,000). The p-value is a
  two-sided permutation p (10,000 shuffles of the before/after label).
- **Reading.** A drop with its interval above 0 at 5% confirms the pattern for this model. The drop
  and its interval are the result; the p-value is reported beside them.
- **Power.** Using the per-trial spread of the lead seen with Opus 4.6 (SD 0.225 before, 0.265 after):

  | model | before / after | drop of 0.088 | drop of 0.044 |
  |---|---|---|---|
  | GPT-4o | 675 / 554 | 1.00 | 0.87 |
  | GPT-4.1 (fallback) | 876 / 353 | 1.00 | 0.78 |

## Secondary (all reported)
1. The same drop for GPT-4o inside Organum.
2. The Brier score of each predictor before and after the cutoff, and the registry rate's own change
   (expected near 0).
3. The lead on before-cutoff trials whose results were posted before vs after the cutoff.
4. The lead and the Brier scores in four completion bands: more than 12 months before the cutoff, 0–12
   months before, 0–12 months after, and more than 12 months after. Also the Spearman correlation of
   each trial's lead with its completion month.
5. The lead on recognised and unrecognised trials, before and after the cutoff.
6. The outcome rate before and after, and calibration (Cox recalibration, Spiegelhalter, reliability)
   of each predictor in each group.

## Spend cap, cost and time
- **Cap.** $25 per model, over all its calls. The cap counts saved calls plus $0.03 for each call in
  flight. Hitting it stops the run, keeping every saved call.
- **Cost.**
  - GPT-4o list price is $2.50 in / $10 out per million tokens. At about 1,250 tokens in and 600 out,
    a call costs about **$0.009**, so the full run is **about $12** (100 + 1,229 calls).
  - The smoke check measures the real cost per call before the lock.
  - If the fallback runs, add about $10.
- **Time.** Under an hour on Thomas's machine (8 parallel calls).

## Order
1. **Here (done).** Records, completion dates, the lead draw, the registry rates and their
   certificates (`cutoff.py build`). A full stand-in run with simulated replies, described below.
2. **Thomas, before the lock.** Run `smoke_cutoff.sh`: 3 calls each to GPT-4o and GPT-4.1, on 3
   prompt-development trials that are not in the pool, about $0.06. This checks the key, the served
   snapshot, the provider and the cost per call. Push `calls/*-smoke`.
3. **Thomas says LOCKED.** `lock.sh` records the sha256 of the code, the prompt, the rows, the records,
   `completion.json`, `lead-draw.json`, `registry.json` and `run_cutoff.sh`.
4. **Thomas runs `run_cutoff.sh`.** This runs the lead check, then the main test or the fallback, as
   above. Push `runs/fig2a-cutoff`.
5. **Here.** `cutoff.py inside`, every certificate checked, then `cutoff.py score` once. It refuses
   unless LOCKED and unchanged.
6. **Report.** Every number above, whatever it is. Any change to a frozen file goes in a logged
   deviation.

## Stand-in run (done 2026-12-23, simulated replies, no network; `standin/`)
- **Certificates.** All 1,329 registry-rate certificates (7 files) were checked with `lake env lean`, with no errors, at about 5 minutes per file.
- **Full pipeline.** Simulated replies "recall" the outcome before the cutoff and guess after it. All
  1,329 calls were made, the lead check passed (stand-in), and inside Organum produced 1,222
  certificates. The scorer gave a stand-in drop of 0.146 [0.121, 0.170]. These numbers only show the
  code runs end to end; they say nothing about GPT-4o.
- **Stops checked.** Each of these stopped with the right message and kept the saved calls:
  - a wrong served model;
  - a provider other than OpenAI;
  - a reply cut at the token limit;
  - the spend cap;
  - no API key.
- **Refusals checked.**
  - The main test is refused before a go.
  - GPT-4.1 is refused while GPT-4o's lead check is missing or passed, and allowed after a stop or with
    `GPT4O-UNAVAILABLE.md`.
  - The scorer is refused without a lock.
- **Resume.** A resumed run gives answers identical to an uninterrupted one.
- **After a hard crash.** Any call file left empty or cut off, and any `.tmp` file, is moved to
  `calls/MODEL-crash-quarantine/` and logged there, never deleted. That call is then made again. A
  re-made call is a fresh call: at temperature 0 it is usually, but not certainly, the same reply. The
  count of re-made calls is reported. This was tested with an emptied call file and a stray `.tmp`.
- **Simulated "no lead".** GPT-4o's lead check says stop, and so does GPT-4.1's.

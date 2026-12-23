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
  before its cutoff, so the drop cannot be tested with it, and the test ends there (no fallback; below).
- **Power.** At n = 100 the standard error is about 0.023. A lead like Opus 4.6's (0.09) passes with
  room to spare; a true lead of exactly 0.04 passes a bit under half the time (about 0.4).

## No fallback (decided 2026-12-23, before the lock)
- **What changed.** An earlier draft named GPT-4.1 (`openai/gpt-4.1-2025-04-14`) as a fallback model. It
  is dropped.
- **Why.** In the smoke check on 2026-12-23, OpenRouter served GPT-4.1 under the undated name
  `openai/gpt-4.1`. The reply does not show which snapshot answered, so the pinned snapshot, and with it
  the knowledge cutoff, could not be confirmed. The script stopped there, as it should. GPT-4o's three
  smoke calls were each served as `openai/gpt-4o-2024-08-06` by OpenAI.
- **So.** If GPT-4o's lead check says stop, or GPT-4o cannot be served as the pinned snapshot by OpenAI,
  **the test ends there and is reported that way**. No other model is run.
- **Enforcement.** The code knows only GPT-4o and refuses the main test unless its lead check said go.

## Primary test
- **Measure.** For the model that runs the main test: the **drop** = mean lead on trials completed
  before the cutoff minus mean lead on trials completed after it, using the raw stated answers.
- **Interval and p.** The 95% interval is a bootstrap within groups (10,000). The p-value is a
  two-sided permutation p (10,000 shuffles of the before/after label).
- **Reading.** A drop with its interval above 0 at 5% confirms the pattern for this model. The drop
  and its interval are the result; the p-value is reported beside them.
- **Power.** Using the per-trial spread of the lead seen with Opus 4.6 (SD 0.225 before, 0.265 after),
  with 675 before and 554 after: 1.00 for a drop of 0.088, and 0.87 for a drop of 0.044.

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
- **Cap.** $25, over all GPT-4o calls. The cap counts saved calls plus $0.03 for each call in
  flight. Hitting it stops the run, keeping every saved call.
- **Cost.**
  - GPT-4o list price is $2.50 in / $10 out per million tokens.
  - **Measured in the smoke check (2026-12-23).** The 3 calls took 3,863–4,797 tokens in and 340–359
    out, at $0.013–0.015 each ($0.042 in all). That is about 4.25 characters per input token.
  - **Estimate from that.** Over the 1,329 records the mean is about 3,600 tokens in. With about 360 out,
    a call costs about **$0.0125**, so the full run is **about $17** (100 + 1,229 calls). The longest
    record is about 26,000 tokens in, about $0.07 for that call. The $25 cap leaves room for this.
  - The earlier estimate (1,250 tokens in, $12) was too low: the records are longer than assumed.
- **Time.** Under an hour on Thomas's machine (8 parallel calls).

## Order
1. **Here (done).** Records, completion dates, the lead draw, the registry rates and their
   certificates (`cutoff.py build`). A full stand-in run with simulated replies, described below.
2. **Thomas, before the lock (done 2026-12-23).** `smoke_cutoff.sh`: 3 calls to GPT-4o on 3
   prompt-development trials that are not in the pool, $0.042. Each was served as
   `openai/gpt-4o-2024-08-06` by OpenAI. (GPT-4.1 was then dropped; see "No fallback".)
3. **Thomas says LOCKED.** `lock.sh` records the sha256 of the code, the prompt, the rows, the records,
   `completion.json`, `lead-draw.json`, `registry.json` and `run_cutoff.sh`.
4. **Thomas runs `run_cutoff.sh`.** This runs the lead check, then the main test only on go, as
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
  - The scorer is refused without a lock.
- **Resume.** A resumed run gives answers identical to an uninterrupted one.
- **After a hard crash.** Any call file left empty or cut off, and any `.tmp` file, is moved to
  `calls/MODEL-crash-quarantine/` and logged there, never deleted. That call is then made again. A
  re-made call is a fresh call: at temperature 0 it is usually, but not certainly, the same reply. The
  count of re-made calls is reported. This was tested with an emptied call file and a stray `.tmp`.
- **Simulated "no lead".** GPT-4o's lead check says stop, and the run ends there. (The stand-in was run
  while GPT-4.1 was still named; GPT-4.1 has since been dropped, and run_cutoff.sh rechecked.)

# Cutoff test: stopped at the lead check (2026-12-23), as the lock specifies
- **Lock.** `LOCK.md`, locked by Thomas 2026-12-23T19:41Z (215014b). The frozen files still match
  `lock.json`, checked after the run.
- **What ran.** GPT-4o's lead check only: 100 calls on the lead-check draw (82bf6bc). Every call was
  served as `openai/gpt-4o-2024-08-06` by OpenAI. The cost was $1.24. There were no unreadable replies.
- **Result** (`lead-gpt-4o.json`, recomputed here from the saved calls with the same numbers):
  - **The lead** (registry squared error minus GPT-4o squared error) was **−0.0057 [−0.0368, 0.0258]**,
    on 100 trials.
  - **Brier:** GPT-4o 0.221, registry rate 0.215.
- **Rule.** Go only if the lead is at least 0.04 and its 95% lower bound is above 0. **It met neither.**
- **So, as the lock says:**
  - The main test did not run. GPT-4o has no lead over the no-recall registry rate on trials that
    completed before its cutoff, so there was no lead whose drop after the cutoff could be tested.
  - There is no fallback model ("No fallback"), and no other model will be tried.
  - The exploratory cutoff finding on Opus 4.6 (`runs/fig2a-past/cutoff-explore.json`) therefore stays
    exploratory and unconfirmed.
- **Described, not tested:**
  - GPT-4o recognised none of the 100 trials.
  - Its stated probabilities were few and coarse: 0.6 on 35 trials and 0.7 on 34.
  - The lead check does not say why GPT-4o had no lead. These two facts are only a description of its
    replies.

# FIG1-REAL deviations

The locked code and frozen.json are unchanged.

## W3092628261: lookup.json rebuilt by hand (2026-12-21, approved by Thomas)

- Reason: the run stopped after this paper's lookup. read.py overwrites the saved lookup reply with its own record of the chosen files, so on resume it failed with KeyError 'usd'.
- Change: lookup.json rebuilt in saved-reply form from the recorded names, so the paper gets the files its saved first read saw and no call is repeated. Library at the lookup: v0.2.0+18538653772d.
- papers/W3092628261/lookup.original.json sha256 51f94c13954d148cfed6d00145316953e8bc2a1109bbb40d4247d0fc2ffab0f4
- papers/W3092628261/lookup.rebuilt.json sha256 0c76bbc19bb687ef0bddb6f86cdd3051c3ccc746564a3bd1d3ee10df1a849138
- The lookup call's token count and imputed cost are lost (recorded as zero).

## W2225042611: unfetchable at read (locked rule, not retried or replaced)

- Europe PMC returned HTTP 500 for the full text and the PMC PDF link gave no PDF. The paper had been fetched at the draw. It is left out of the score and counted as unfetchable, so the primary result is over 59 papers.

## Line for the paper, next to Fig. 1

> Two deviations from the locked procedure: for one interrupted paper, a saved library-lookup record that a resume bug had overwritten was rebuilt by hand, so it read the same library files; and one drawn paper could not be fetched at read time (HTTP 500), leaving N = 59.

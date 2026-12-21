# FIG1-REAL summary

| Figure | Value |
|---|---|
| Primary: both-judges pass rate (59 papers, 28 of 114 frozen claims) | 0.246, 95% interval 0.069 to 0.423 |
| Plant miss rate (both judges; committed dev6 plant verdicts) | 9 of 51 = 0.176; m_hi 0.309 |
| Secondary corrected bound | -0.347 |
| Gate judge alone / headline judge alone | 0.483 / 0.271 |
| "Not stated" answers | 29 of 114 frozen claims (25%) |
| Compiled | 57 of 59 papers (97%) |
| Joined the library | 21 of 57 compiled |
| Unfetchable | 59 (58 at the draw, 1 at the read) |
| Skipped for no claim at the freeze | 4 |
| Reads (lookup, reader, gate judge), imputed at API prices | $88.71: $1.50 per paper, $0.78 per frozen claim |
| Claim freeze (tagger, 64 calls), imputed | $0.58 |
| Headline judge (OpenRouter), recorded per call | $30.55: $0.54 per paper judged, $0.28 per claim verdict |
| Headline judge, OpenRouter key usage over the run | $29.87 (ceiling $35) |
| All in, imputed reads plus recorded headline judge | $119.26: $2.02 per paper, $1.05 per frozen claim |

Not in these costs: the lookup call whose record was overwritten (see deviations.md), and one lookup call cut off when the reader was stopped after the resume error.

The run stopped once at the subscription's 5-hour limit and was resumed. Papers finished in drawn order. Paper texts and the library clone are not committed; each source.json holds the hashes.

Known bug, not fixed (locked code): `read.py` writes the lookup reply to `lookup.json` and then overwrites it with the chosen files, so a paper interrupted after its lookup cannot resume.

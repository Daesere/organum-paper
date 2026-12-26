# Fig. 1b result (scored Dec 26, 2026, after the audit was dropped)

Run data: branch `fig1b-real`, `benchmarks/runs/fig1b-DO-NOT-OPEN-BEFORE-SCORING/` (8e6eda8). Lock 7ca7b01, draw and
frozen claims 6570242. Scored with `reader/report.py --run fig1b --plants runs/dev6/plants` and `audit-fig1b/build.py`'s
`claims()` (the protocol's acceptance rule). Deviations: `fig1b-deviations.md` (1 lock withdrawn before any draw, 2 judge
spend cap raised $80 -> $90 mid-run, 3 human audit dropped).

Frame: 100 arXiv v1 papers, Nov 1 - Dec 18 2026, cond-mat.mtrl-sci 34 / astro-ph.EP 35 / hep-ex 31 read, LaTeX source,
181 frozen claims (numbers-or-comparisons rule). Library starts from Core; a file joins when both judges pass it.

| | Fig. 1b (arXiv) | Fig. 1 (OpenAlex) |
|---|---|---|
| Papers read | 100 (0 refused, 0 outside frame) | 59 (1 unfetchable) |
| Compiled | 99 | 57 |
| Has a theorem | 96 | 53 |
| **Both-judges pass rate** (mean paper score, Fig. 1's primary) | **0.235, 95% 0.099 to 0.371** (42 of 181 claims: 36 theorems, 6 "not stated") | 0.246, 95% 0.069 to 0.423 (28 of 114: 12 theorems, 16 "not stated") |
| Gate judge alone / headline judge alone | 0.905 / 0.245 | 0.483 / 0.271 |
| "Not stated" | 17 of 181 (9%) | 29 of 114 (25%) |
| Joined the library | 16 of 99 files | 21 of 57 (gate only) |
| Library words reused | 4% | 14% |
| Imputed reader cost | $2.62 per paper | $1.50 per paper |
| Judges' cost | $82.79 headline + $31.40 gate | $30.54 + $15.01 |

**Coverage** (registered beside the dropped precision): 36 of 181 scored claims accepted (0.199), on 26 papers.
Outcomes of claims with a theorem: accepted 36; rejected by the headline judge only 112; by both 14; by the gate only 0. Other claims: "not stated" with both
passing 6, rejected 11; file did not compile 2. Refused 0; calls served by another model 0.

Plants (Fig. 1's, reused): missed by both judges 9 of 51 (0.176), upper bound 0.309; corrected bound -0.303.

Not registered, descriptive: mean paper score by category, hep-ex 0.371, cond-mat.mtrl-sci 0.191, astro-ph.EP 0.157.

**Precision of accepted claims: not measured** (deviation 3).

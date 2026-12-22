# Author audit of Fig. 1

A post hoc check of 45 of the 114 frozen claims by the paper's author. `protocol.md` fixes it and was committed before the
sample was drawn. **Auditor: do not open `../runs/fig1/` or run `score.py` until every answer is in.** They show the judges' verdicts.

```
protocol.md     what is audited, the standard, the blinding, the analysis
build.py        draws the 45 and gathers what each item shows -> set/items.json, set/examples.json
accounts.json   the machine-written plain account of each theorem
examples.json   the two worked examples, from development papers
set/            the audit page (index.html) and its data; the auditor uses the published copy, which saves the answers
score.py        python3 score.py answers.json -> report.md
test_audit.py   the draw, the blinding and the scoring, on made-up answers
```

There is no answer key file: `score.py` recomputes each item's stratum from the saved run.

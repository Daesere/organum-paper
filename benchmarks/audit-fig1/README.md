# Author audit of Fig. 1

**Not done.** On 2026-12-25 the author decided not to do it (`changes.md` gives the reason). The set is kept for someone else.

A post hoc check of 45 of the 114 frozen claims by the paper's author. `protocol.md` fixes it and was committed before the
sample was drawn. **Auditor: do not open `../runs/fig1/` or run `score.py` until every answer is in.** They show the judges' verdicts.

```
protocol.md     what is audited, the standard, the blinding, the analysis
build.py        draws the 45 and gathers what each item shows -> set/items.json, set/examples.json
accounts.json   the machine-written plain account of each theorem
examples.json   the two worked examples, from development papers
set/            the items and what the page needs; index.html is the first, hosted page (replaced by the offline one)
offline.py      builds the audit as one HTML file that needs no network (its docstring gives the inputs), from offline.html
parts.py        the plain reading of each part of a theorem
changes.md      what changed since the protocol
split.py        cuts the export of a page with two sets into one answers file for each set
score.py        python3 score.py answers.json -> report.md
test_audit.py   the draw, the blinding and the scoring, on made-up answers
test_offline.py the offline page: places, readings, export, and the blinding of a built page
```

There is no answer key file: `score.py` recomputes each item's stratum from the saved run.

Another audit can use the same page: write a set folder (`set.json` with its own id, `items.json` in `build.item`'s format,
`examples.json`, `parts.json`) and run `offline.py` on it. `--with SET RUN PAPERS` puts another set in the same page. The two keep
separate ids, answers and numbering; cut their export with `split.py`, then run each audit's own `score.py` on its own file. The built file holds full papers, so it is not committed.

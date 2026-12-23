# Fig. 1b audit

The blind audit of accepted claims from the Fig. 1b run (`protocol.md`, fixed in `../frozen-1b.json` before the run).
**Auditor: do not open the run folder, `report.md` or `score.py`'s output until every answer is in.** They show the
pipeline's decisions.

```
protocol.md    what is audited, accepted, the sample, the blinding, what is reported
build.py       draws 25 accepted + 8 rejected claims (one per paper) -> set/ (set.json, items.json, examples.json, second.json)
score.py       precision with its exact interval, coverage, the other outcomes, the second auditor's agreement
test_audit.py  the draw, the outcomes and the scoring on a made-up run
```

After the run and both judges have finished (on the machine that holds the run):

```
python3 build.py --run ~/organum-data/reader/fig1b
python3 ../audit-fig1/offline.py ...     # the Fig. 1 audit's one-file page generator, on set/ and the run folder
```

`build.py` uses the Fig. 1 audit's `item()`, so each item shows the same things on the same page. The page works
offline; answers are exported as `{"answers": {"<paper>:<pos>": {"verdict": ...}}}` and scored with
`python3 score.py --run ~/organum-data/reader/fig1b answers.json`.

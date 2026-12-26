# Fig. 1b audit

**Not done.** On 2026-12-25, before any answer was received, the author decided not to do it (`../audit-fig1/changes.md`, last entry, gives the
reason). `protocol.md` is unchanged, and the set is kept for someone else.

The blind audit of accepted claims from the Fig. 1b run (`protocol.md`, fixed in `../frozen-1b.json` before the run).
**Auditor: do not open the run folder, `report.md` or `score.py`'s output until every answer is in.** They show the
pipeline's decisions.

```
protocol.md    what is audited, accepted, the sample, the blinding, what is reported
build.py       draws 25 accepted + 8 rejected claims (one per paper) -> set/ (set.json, items.json, examples.json, second.json)
parts_todo.py  lists the theorem parts that need a plain reading before offline.py
pdfs.py        fetches the v1 PDF of each audited paper into <run>/pdf/ for the page's PDF pane
score.py       precision with its exact interval, coverage, the other outcomes, the second auditor's agreement
test_audit.py  the draw, the outcomes and the scoring on a made-up run
```

After the run and both judges have finished, on the machine that holds the run, from a checkout with PR 22
(`../audit-fig1/offline.py`) and PR 23 merged:

```
python3 build.py --run ~/organum-data/reader/fig1b --lock <the fig1b-real worktree>/benchmarks/frozen-1b.json
python3 pdfs.py --run ~/organum-data/reader/fig1b          # v1 PDFs for the PDF pane (Fig. 1b was read from LaTeX)
python3 parts_todo.py set set-second                         # theorem parts with no reading by rule -> parts-todo.json
#   write each reading into set/parts.json and set-second/parts.json, then run parts_todo.py again until it exits 0
python3 ../audit-fig1/offline.py set --run ~/organum-data/reader/fig1b --papers ~/organum-data/reader/fig1b -o fig1b-audit.html
python3 ../audit-fig1/offline.py set-second --run ~/organum-data/reader/fig1b --papers ~/organum-data/reader/fig1b -o fig1b-audit-second.html
```

The author's page holds this set beside the Fig. 1 audit's, so that one offline file has every claim to
check. EXPORT is the folder `export.py` wrote (`papers/`, `pdf/`; not committed here). `set/` is its set folder, with `about.txt` (what the set
is for, shown in the guide) and the plain readings in `parts.json`: Claude (Opus 5.6) wrote 74 from the set folder alone, before
seeing any verdict of this run. From `../audit-fig1`:

```
python3 offline.py set --run ../runs/fig1 --papers DIR --with ../audit-fig1b/set EXPORT EXPORT \
  --title "Organum audits" -o fig1-audit.html
python3 split.py organum-audits-answers-....json      # -> fig1.json and fig1b-audit-20261227.json, each for its own score.py
```

`build.py` writes `set/` (33 items) and `set-second/` (the 15 for a second auditor, under their own set id so the
answers never mix). `offline.py` stops on a theorem part with no reading, so `parts_todo.py` lists them first; the
readings say what the Lean states and are written from the set folder alone, which holds no verdict. The two worked examples are the Fig. 1 audit's, from
development papers, as the page's guide says. Each HTML file holds everything (texts, PDFs, items) and needs no network.

`build.py` uses the Fig. 1 audit's `item()`, so each item shows the same things on the same page. The page works
offline; answers are exported as `{"answers": {"<paper>:<pos>": {"verdict": ...}}}` and scored with
`python3 score.py --run ~/organum-data/reader/fig1b answers.json`.

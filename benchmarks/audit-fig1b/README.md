# Fig. 1b audit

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

`build.py` writes `set/` (33 items) and `set-second/` (the 15 for a second auditor, under their own set id so the
answers never mix). `offline.py` stops on a theorem part with no reading, so `parts_todo.py` lists them first; the
readings say what the Lean states and are written from the set folder alone, which holds no verdict. The two worked examples are the Fig. 1 audit's, from
development papers, as the page's guide says. Each HTML file holds everything (texts, PDFs, items) and needs no network.

`build.py` uses the Fig. 1 audit's `item()`, so each item shows the same things on the same page. The page works
offline; answers are exported as `{"answers": {"<paper>:<pos>": {"verdict": ...}}}` and scored with
`python3 score.py --run ~/organum-data/reader/fig1b answers.json`.

## Blind export (as run, Dec 24)

The page is built elsewhere from an export that holds no outcome; the machine with the run only builds the set:

```
python3 run_status.py --run RUN --log RUN.log --supervisor SUPERVISOR.log   # the run, without verdicts
python3 build.py --run RUN --lock FROZEN-1B --out set && python3 pdfs.py --run RUN --set set
python3 export.py --run RUN --set set --out export --lock-commit L --claims-commit C
git checkout -b fig1b-audit-set && git add -f benchmarks/audit-fig1b/export && git commit && git push -u origin fig1b-audit-set
python3 check_page.py fig1-audit.html --set set --run RUN                   # on the built page: pass or fail only
```

- `.gitignore` ignores `*.pdf`, so the export needs `git add -f`, or the PDFs are silently left out; and
  `git rm` of a pushed export leaves its PDFs behind (remove the folder before the next `export.py`).
- **`fig1b-audit-set` (and `fig1b-audit-set-dev`) hold the papers' PDFs: never merge them, and delete both
  branches before the repository goes public.**
- Never report `build.py`'s or `export.py`'s item counts to the auditor: fewer than 33 items hints at how many
  claims were accepted.
- Score only after the auditor's answers are committed; `score.py` and `report.py` read the verdicts.

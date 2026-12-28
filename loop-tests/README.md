# The loop tests

Lean decides every claim. The scripts only draw, ask, save replies and write down what came back.

## Before you start

- Both rehearsals are over, and their results are in `benchmarks/loop/results`. Opus solved 12 of 12 challenges in one try, so the reasoning test gives one try. Haiku alone was never wrong (30 table questions, 12 harder ones), so by the rules fixed beforehand no Haiku test is run, and the script skips it.
- `lake` works, Python is 3.10 or newer, and the Organum tool is installed:
  `uv tool install --python 3.11 "git+https://github.com/organum-lean/organum-tool@d12b471"`
  The tool has no `--version`. This prints the commit that is installed, which must start with `d12b471`:
  `$(head -1 "$(command -v organum)" | cut -c3-) -c "import importlib.metadata as m, json; print(json.loads(m.distribution('organum').read_text('direct_url.json'))['vcs_info']['commit_id'])"`
- The pinned `claude` 2.1.353 is at `/home/thoma/organum-data/claude-2.1.353/claude`, or `READER_CLAUDE` says where. The subscription is used, never an API key.
- `OPENROUTER_API_KEY` is set, for the 100 sounds only (under $2).

## The five steps

| Command | What happens | Who |
|---|---|---|
| `loop-tests/start.sh draw` | draws every question, writes `loop-tests/CERTIFY.md` | no model |
| `loop-tests/start.sh certify` | locks every file | after you have read `CERTIFY.md` |
| `loop-tests/start.sh run` | reasoning, full run, the readers for the kinds of data | unattended |
| `loop-tests/start.sh person` | the record check and the differences, on local pages, no internet | you |
| `loop-tests/start.sh finish` | shows the last 16 questions to certify, asks them, then every result through Lean | you, 15 minutes, then unattended |

Commit and push `benchmarks/loop` and `loop-tests` after `draw`, before `certify`, and after each later step. A stopped step goes on with the same command. The spending limit is $180 at list price for everything together (`LOOP_BUDGET`).

If a step says that a file changed since the lock, stop. Nothing may be edited after the lock.

## Checks that call no model

Run these in a copy of the repository: `python3 attacks.py` and `python3 rules.py` in `benchmarks/loop` (what a reply can't do, and how each kind of reply is counted). `./trial.sh pass` and `./trial.sh fail` make their own copy and run everything with made-up replies.

## Your part without a server

`loop-tests/page/build.py OUT.html` puts both parts of `start.sh person` in one HTML file that works without internet, on any computer. `python3 loop-tests/page/take.py EXPORT.json` turns the exported answers into the files that `start.sh finish` reads. In a fresh clone, run `lake build` in `benchmarks/loop/project` before `finish`.

## The shorter record check

Since `benchmarks/loop/AMENDMENT-2.md` the page draws 10 trials for the person beside those already started, asks an AI to read all 83 (the person pastes an OpenRouter key), and lists only what differs. Import the answers exported from the older page first. `take.py` accepts only an export of the new page.

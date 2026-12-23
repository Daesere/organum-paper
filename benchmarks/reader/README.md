# The reader

One paper in, one Organum contribution out: `Organum/<Id>.lean`, written against
Organum's Core (`Intake`, `Record α`) and checked exactly as Organum's CI checks an entry.

```
draw.py     draw papers from OpenAlex with a seed (the Fig. 1 frame)
draw_arxiv.py  draw fresh arXiv papers by category and window with a seed (the Fig. 1b frame)
freeze.py   fix each paper's claim before any read
read.py     fetch, look up the library, write the file, build and check it, gate growth
judge.py    the headline judge: another model family (OpenRouter) judges every read and the plants
plant.py    plants one error per file in dev files (a seeded script: no model, no judge)
report.py   outcomes, tries, cost, word reuse, growth, judged faithfulness, plant scores
fetch.py    the fetch rule: source bytes to text
seeds.py    fetch extra sources (e.g. textbooks) from pinned URLs, checking their sha256
llm.py      model calls; --route sub (claude CLI, subscription) or api, nothing else differs
rules.md    the reader's prompt (its sha256 is part of every record's route)
tagger.md   lists the claim sentences of an abstract
lookup.md   picks the library entries a read may need
judge.md    the judge's prompt (gate and headline)
```

## What one paper goes through

1. **Text.** arXiv LaTeX source where there is one; for a PMC paper, Europe PMC's open-access
   full-text XML where it has it; else a PDF's text (`fetch.py`): the draw's
   OpenAlex PDF links, then OpenAlex's current `best_oa_location` and open locations, then
   Unpaywall (contact address from env `UNPAYWALL_EMAIL`). No publisher pages are scraped and
   no paywall is worked around. **The frame** is what `draw.py` queries: English open-access
   articles for which OpenAlex lists a PDF URL (`has_pdf_url`; this takes in arXiv and PMC
   copies, bar about 1% that carry no PDF URL), with an abstract of at least 150 words. The draw
   goes on in the seeded order until n papers are fetched. One that none of these methods gets
   is **unfetchable**: skipped, listed, counted and reported. A paper that was fetchable at
   the draw and is not at the read is counted the same way. The text's sha256 is the entry's
   `source`; the downloaded bytes and their sha256 are kept too.
2. **Claim.** Fixed before any read by `freeze.py`: the tagger lists the abstract's claim
   sentences, only those found verbatim are kept, and one is drawn with
   `random.Random("<seed>:<id>")`. The reader never picks its own claim. (A list without
   fixed claims is tagged during the read the same way; fine for dev runs only.)
3. **Lookup.** When the library holds more than Core, a model (`lookup.md`) sees the
   library's index (one line per entry: name, kind, file, first line, docstring), the
   paper and the claim, and names the entries it may need. The reader gets those files
   and every file they import. Sending the whole library would not scale.
4. **File.** The model gets `rules.md` with Core, the looked-up files, the paper, the
   claim and the file's `Intake`. It writes records of whatever type fits, its own words
   where the library has none, and one theorem `<Id>_claim` (or its negation, or no
   theorem with a reason).
5. **Checks.** Every quoted passage in the reply must be word for word in the fetched text
   (spacing, ligatures and line-end hyphens aside). Then, in a checkout of Organum at the tag: `lake build`, `check.py name` (records
   get their hash names), `lake build`, `check.py check`, every record's intake must be the
   file's, and every declaration's axioms must be within `propext`, `Classical.choice`,
   `Quot.sound`. Any failure goes back to the model with Lean's messages, up to `--tries`.
6. **Growth gate** (`--grow`). Papers are read one at a time in list order. A file joins
   the library only if it compiled **and** the judge rates every record and the theorem
   faithful, with no paper value outside a record (a file with no theorem joins on its records
   alone). The judge sees the paper, the claim
   and the final file, never the reader's notes. Every read is kept and judged by the headline judge,
   joined or not.

Each record's route is `formaliser:<model>+<rules.md hash>+organum@<library label>`: the
setup, and the library that read saw.

## Fig. 1: 60 papers on a growing library

60 random OpenAlex papers are read in their drawn order, each on the library grown from the papers before it,
through the same gate production will use. Each read is a full read (`--full`): one file for all the claim
sentences of the abstract. `freeze.py` fixes 2 of them per paper before any read, and those are judged and
scored. Reads are not independent, so the unit is the paper and the bound is targets item 17. The claim covers
libraries grown this way from random papers, up to about 60 files; beyond that, or for papers people choose,
it is a stated premise.

### Judges, and how circularity is kept out

| role | model | sees | feeds |
|---|---|---|---|
| reader | Opus | paper, claim, library entries | the file |
| gate judge | Sonnet | paper, claim, file | whether the file joins the library |
| headline judge | another family: `openai/gpt-6.3-astra` via OpenRouter (`judge.py --route openrouter`), effort high, cap 8000 | paper, claim, file | the headline, with the gate judge |
| plant maker | `plant.py`, no model | a compiled dev file, a kind of error, a seed | planted files |

- A read counts as faithful in the headline only if the gate judge **and** the headline judge
  both pass it, over all reads, joined or not. A read with no theorem ("not stated") is
  faithful only if both agree the paper gives no criterion for the claim (and fault no record):
  every read stays in the rate. Where the reader proves the part of a claim the paper supports and
  marks a word with no test in the paper "not stated" (a `not stated: <word>: <why>` line in the theorem's
  docstring), each judge rules on each mark and the read is faithful only if both accept every mark.
  The report gives each judge's rate alone beside the headline rate. `judge.py` refuses a headline model of the gate judge's family.
- A judge call with no parseable verdict is retried once; then it is a failure for a read and a miss for a plant.
- The miss rate is the share of plants that **both** judges miss. It is measured on plants: dev files with one error put in by
  script, cycling eight kinds (value, unit, subject, condition, source, stronger claim,
  weaker claim, value outside a record), made by editing the file's structure (fields, literals, constructors, the theorem's statement;
  never a list of a file's own words) and checked to still compile with its proof (an edit that
  does not is discarded), plus unchanged
  controls. `--wrong-source` adds a number taken from elsewhere in the paper with the same unit,
  and `--real` adds the reader errors confirmed by hand in dev runs (`benchmarks/plants/real/`),
  each with the paper's sentence that shows it. The two claim kinds go only into files whose theorem passed both judges;
  the others into any compiled file. Files and edits are set by the run's seed, not by any model, so no judge picks
  the errors it is scored on. Plants come only from dev runs, never test papers. A script
  plants plainer errors than a fallible reader makes; this limits the premise below.
- **Catch rule** (`judge.py`). The base verdict is the same judge's verdict on the unchanged
  file. A plant is caught only if the verdict faults the planted place (the record, the theorem,
  or the outside-records list) and its reason names the error: it quotes the old or new word or
  number, or uses a word of the plant's kind. A subject plant is caught only if the reason names a swapped field and the kind of fault; condition plants
  never drop a note about what the paper omits. Where the base verdict already faulted that place,
  only the old or new word or number counts, and only if the base reason lacks it. A control is
  a false alarm only for a fault at a place the base verdict did not fault. So judge the run
  before its plants.
- The primary result is the both-judges pass rate over the papers (mean paper score) with a two-sided 95% fixed-n
  Azuma-Hoeffding interval, beside the plant miss rate and its exact 97.5% upper bound, each judge's rate alone and
  the share of "not stated" answers. The corrected bound (P_lo - m_hi)/(1 - m_hi) is secondary and printed even if
  negative (targets item 17). No pass/fail threshold. The premise of the corrected bound, stated in the paper: the two
  judges together miss real reader errors no more often than planted ones.
- The gate judge's agreement with the headline judge is reported (its false-accept rate is
  the rate at which pollution enters).

```
# dev check of the scoring: 16 plants, 8 controls (the real run's plants: `plant.py --run dev6 --out DIR --final`,
# which takes 40 plants, 10 wrong-source, the real-error templates, 20 controls and the seed from frozen.json)
python3 plant.py --run dev1 --out ~/organum-data/reader/plants2 --n 16 --controls 8 --wrong-source 2 --real
python3 judge.py --plants ~/organum-data/reader/plants2 --route sub --model claude-sonnet-5-5 --name gate --jobs 1
OPENROUTER_API_KEY=... python3 judge.py --run dev1 --route openrouter
OPENROUTER_API_KEY=... python3 judge.py --plants ~/organum-data/reader/plants2 --route openrouter --jobs 1
python3 judge.py --plants ~/organum-data/reader/plants2 --combine
python3 report.py --run dev1 --plants ~/organum-data/reader/plants2
```

Needs Python 3.10+, `pip install -r requirements.txt` (pinned versions),
[elan](https://github.com/leanprover/elan) (Organum's toolchain is fetched on the first
build), git, and for the subscription route the `claude` CLI signed in.

```
cd benchmarks/reader
# dev: papers drawn apart from any later test draw, read on the subscription
export UNPAYWALL_EMAIL=<your address>
python3 draw.py --seed <dev seed> --n 10 --out ../dev.json
env -u ANTHROPIC_API_KEY python3 freeze.py --papers ../dev.json --out ../dev-claims.json --route sub
env -u ANTHROPIC_API_KEY python3 read.py --run dev1 --papers ../dev-claims.json --route sub --grow
python3 report.py --run dev1

# real: frozen.json is committed first (python3 lock.py ...). Then draw with its seed, excluding every
# earlier list, fix the claims, commit test.json, read
python3 draw.py --seed <draw.seed in frozen.json> --n 90 --out ../test-drawn.json --exclude ../dev*.json
python3 freeze.py --papers ../test-drawn.json --out ../test.json --route sub --n-claims 2 --n-papers 60
#   commit ../test.json (a clean checkout is required), then:
python3 read.py --run fig1 --papers ../test.json --route sub --grow --full --real
python3 report.py --run fig1
```

Everything goes to `~/organum-data/reader/<run>/`. Each paper's folder holds the text,
source.json, the claim, the lookup, every reply, Lean's errors per try, the final file,
judge.json and result.json. Saved replies are never asked again, so a run stopped by the
usage limit (exit 2) resumes when the same command runs again. Accepted files are also
copied to `<run>/accepted/`; another run can start from them with `--add`.

`seeds.py` fetches other sources (textbooks, say) from pinned URLs and hashes, for a pool
grown before a run with `--grow` and then passed with `--add`; if used for Fig. 1, that
procedure is part of the frame.

## Fig. 1b: a narrower frame (draft, not locked)

Beside Fig. 1's broad frame, a narrow one where claims are more likely to be translatable: fresh arXiv
papers (v1 in a fixed window) in a few empirical categories, with LaTeX source, scored only on claims a
fixed code rule keeps (a numeral or a comparison word, `freeze.py --claim-rule numbers-or-comparisons`).
The reader, both judges, the prompts and the scoring are Fig. 1's; the library starts at the tag and grows.
Every rule runs before any read, and `report.py` prints what each removed (the draw's funnel by category,
the claim rule's counts). Its own lock, `frozen-1b.json`, leaves Fig. 1's `frozen.json` as it is.

```
python3 draw_arxiv.py --seed S --n 150 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex \
    --window 2026-12-01 2026-12-21 --out ../test-1b-drawn.json
python3 freeze.py --papers ../test-1b-drawn.json --out ../test-1b.json --route sub --n-claims 2 \
    --n-papers 100 --claim-rule numbers-or-comparisons --seed S2
python3 read.py --run fig1b --papers ../test-1b.json --route sub --grow --full --real --frozen ../frozen-1b.json
```

**Dev check (10 papers, not scored, no lock).** The window Oct 1 to 31, 2026 keeps dev papers out of the
proposed test window (Nov 1 to Dec 18, 2026). Nine commands, each run from this folder with the pinned CLI and no
API key (each line sets what it needs, so each can run in a fresh shell):

```
# 1. the CLI takes the flag setting and serves the model asked for (prints OK and ['claude-opus-5-5'])
env -i HOME="$HOME" USER="$USER" PATH=/usr/local/bin:/usr/bin:/bin DISABLE_AUTOUPDATER=1 ~/organum-data/claude-2.1.353/claude -p \
  --model claude-opus-5-5 --tools "" --setting-sources "" --strict-mcp-config \
  --settings '{"switchModelsOnFlag": false}' --output-format json --no-session-persistence "Reply OK" \
  | python3 -c "import json,sys; j=json.load(sys.stdin); print(j.get('result'), sorted(j.get('modelUsage') or {}))"
# 2. draw
python3 draw_arxiv.py --seed 524871 --n 20 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex \
  --window 2026-10-01 2026-10-31 --out ../dev1b.json
# 3. freeze
env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE="$HOME"/organum-data/claude-2.1.353/claude python3 freeze.py \
  --papers ../dev1b.json --out ../dev1b-claims.json --route sub --n-claims 2 --n-papers 10 --claim-rule numbers-or-comparisons
# 4. read, gate judge only (Fig. 1's join rule)
env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE="$HOME"/organum-data/claude-2.1.353/claude python3 read.py \
  --run dev1b --papers ../dev1b-claims.json --route sub --grow --full
# 5. headline judge after the read, capped at $10 (needs OPENROUTER_API_KEY in the environment)
python3 judge.py --run dev1b --route openrouter --model openai/gpt-6.3-astra --max-usd 10
# 6. report
python3 report.py --run dev1b
# 7. Fig. 1b's join rule (both judges inside the read) on 3 of the same papers, in a new run: about $3
env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE="$HOME"/organum-data/claude-2.1.353/claude python3 read.py \
  --run dev1b-join --papers ../dev1b-claims.json --route sub --grow --full --join both --headline-max-usd 5 \
  --only $(python3 -c "import json; print(*[p['id'] for p in json.load(open('../dev1b-claims.json'))['papers'][:3]])")
# 8. report
python3 report.py --run dev1b-join
# 9. the lock's dry run: writes a lock to /tmp only, makes no model call, and must print the setup without error
env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN READER_CLAUDE="$HOME"/organum-data/claude-2.1.353/claude python3 lock.py \
  --figure 1b --draw-seed 7714093 --library-dir ~/organum-data/reader/dev1b-join/library --headline-run dev1b-join \
  --n 100 --drawn 180 --categories cond-mat.mtrl-sci astro-ph.EP hep-ex --window 2026-11-01 2026-12-18 \
  --claim-rule numbers-or-comparisons --out /tmp/frozen-1b-dry.json
```

The reports' "served by any other model too" lines must read 0 and no run may stop on a mismatch. A flagged
request is rare (3 of 85 reader calls in Fig. 1), so 10 papers may not show one: step 1 shows the CLI takes the
setting, and the stop remains the guarantee. Commands 7 to 9 need this commit or later.

**Crashes and resuming.** Run the same command again: a crash (a killed process, WSL going down) loses no saved
work and changes no saved read. Every reply, verdict and result is written whole or not at all; each call is marked
before it is sent, so a call the crash cut short is asked once more and listed under `interrupted_calls` in the
paper's result; the library is rebuilt from `accepted/` so that a paper is read again on the library it first had.
Any error ends the run with exit 1 (a growing run stops at the first, since papers are read in drawn order).
`resume_check/run.sh` kills the reader at each of 194 points of a 3-paper run with real Lean and stand-in models,
resumes, and compares with a run never killed (all 194 pass).

**Served model.** Every call is checked against the model it asked for (the CLI's `modelUsage`, the API's
and OpenRouter's `model`). A call served wholly or partly by another model stops the run at once, is
written to `served-mismatch.jsonl` in the run (or plants, or freeze) folder, and nothing starts again
until someone records it as a deviation and moves the file aside. In Fig. 1, 3 of 85 reader calls listed
`claude-opus-5` beside `claude-opus-5-5`: Claude Code re-runs a request its safety classifiers flag on a
fallback model unless `switchModelsOnFlag` is false ([model config](https://code.claude.com/docs/en/model-config)).
The sub route now passes `--settings '{"switchModelsOnFlag": false}'`, so such a request ends in a refusal,
which is recorded as the paper's outcome (score 0) as on the API route; the stop stays as a backstop.
Fig. 1 handled those calls differently (they were switched and kept); the Fig. 1b lock says so.

## What is pinned

Every run writes `manifest.json`. Its `setup` decides what a read is. A run keeps one setup:
resuming with any change is refused, and `--real` refuses unless every key in
`benchmarks/frozen.json` matches.

| In `setup` | What it pins |
|---|---|
| `model`, `tagger_model`, `lookup_model`, `judge_model` | model IDs; the model the server reports is also saved with each call |
| `route`, `call_settings` | sub or api, thinking, effort, max_tokens, sampling, system prompt, tools |
| `reader_prompt`, `tagger_prompt`, `lookup_prompt`, `judge_prompt` | sha256 of `rules.md`, `tagger.md`, `lookup.md`, `judge.md` |
| `code_sha256` | sha256 of this folder's `.py` files: the fetch rule, checks and prompt assembly |
| `library`, `library_commit`, `library_label`, `add_files` | Organum tag and commit at the start, and the sha256 of every added file; in a `--grow` run each read also records the library label it saw |
| `toolchain`, `pypdf` | Lean toolchain, and the PDF extractor's version |
| `papers_sha256` | the paper list, i.e. the draw |
| `claim_seed`, `tries` | which claim is drawn, and how many tries |

Each launch also appends its environment to `sessions`: the git commit and whether the
checkout was modified, the client's version (claude CLI or anthropic SDK), Python and Lean.
Each paper's `source.json` records the URL fetched, the date, the tier, and the sha256 of
the bytes (kept under `lake/`). Its records' `Intake.source` is the sha256 of the text read.

What cannot be pinned, and how it is handled:
- **Sampling.** These models take no temperature, so two reads of one paper can differ.
  That variation is part of the method, and it is what the 60 drawn reads measure.
- **The subscription route.** The CLI chooses its own output limit and may wrap the
  prompt. `route` is part of the setup, and a real read must use the route `frozen.json` pins.
- **The CLI version.** A standalone binary (`READER_CLAUDE`, path in `frozen.json` `client_path`) with auto-update off. It is
  recorded for each session, and for the real run it is enforced: `--real` refuses another version.
- **OpenAlex's live API.** The same seed on another day can draw other papers, so the draw
  is the written list, with a sha256 of each API page. A dated snapshot would need
  OpenAlex's full data dump.
- **arXiv revisions.** An e-print is fetched without a version, so a later fetch can give
  other bytes. The bytes and their hash are kept, and the record cites the text it read.

When the test papers are drawn, pass every earlier list to `draw.py --exclude`, so no test
paper was ever read before measurement. Dev runs refuse papers in `test.json`, and every run
refuses `--add` files read from a test paper.

## Locking the real run

`benchmarks/test.json` holds the drawn papers with their fixed claims, and
`benchmarks/frozen.json` the pre-registration, written by `lock.py` from the committed code. It holds
`setup` (models, effort, call settings, prompts, judge model, code hash, library commit, toolchain,
pypdf, `real: true`), the pinned client (claude CLI version), Python and Lean versions, `draw` (seed
and n), `plants` (run, seed, counts) and `library_start_files` (Core alone: no dev files). `--real`
refuses unless every one of these matches (the paper list is checked by its draw seed, size and
frozen claims) and the checkout has no uncommitted changes, so the gate judge, the lookup step and
every prompt are frozen with it. `frozen.json` also holds
`headline_judge` (model, route, effort, output cap of 8000 tokens, `judge.md` hash); `judge.py` refuses a real run
whose headline judge differs.

On the API, a refusal is recorded as the paper's outcome. It is not retried on another
model, so a run measures exactly one setup.

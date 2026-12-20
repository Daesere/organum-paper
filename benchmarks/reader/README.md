# The reader

One paper in, one Organum contribution out: `Organum/<Id>.lean`, written against
Organum's Core (`Intake`, `Record α`) and checked exactly as Organum's CI checks an entry.

```
draw.py     draw papers from OpenAlex with a seed (the Fig. 1 frame)
seeds.py    fetch the seed sources from pinned URLs, checking their sha256
fetch.py    the fetch rule: source bytes to text
read.py     fetch, pick one claim, write the file, build and check it
judge.py    dev only: a model judges faithfulness (the real run is audited by people)
report.py   outcomes, tries, cost, word reuse, judged faithfulness
llm.py      model calls; --route sub (claude CLI, subscription) or api, nothing else differs
rules.md    the reader's prompt (its sha256 is part of every record's route)
tagger.md   lists the claim sentences of an abstract
judge.md    the dev judge's prompt
```

## What one paper goes through

1. **Text.** arXiv LaTeX source where there is one, else the PDF's text. A paper with
   no retrievable text is counted, not read. The text's sha256 is the entry's `source`.
2. **Claim.** `tagger.md` lists the abstract's claim sentences. Only sentences found
   verbatim in the abstract are kept, and one is drawn with `random.Random("<seed>:<id>")`.
   The reader never picks its own claim.
3. **File.** The model gets `rules.md`, the whole library at the pinned tag, the paper,
   the claim, and the file's `Intake`. It writes records of whatever type fits, its own
   words where the library has none, and one theorem `<Id>_claim` (or its negation, or
   no theorem with a reason).
4. **Checks**, in a checkout of Organum at the tag: `lake build`, `check.py name` (records
   get their hash names), `lake build`, `check.py check`, then the claim's axioms must be
   within `propext`, `Classical.choice`, `Quot.sound`. Any failure goes back to the
   model with Lean's messages, up to `--tries` (default 3).

Each record's route is `formaliser:<model>+<rules.md hash>+organum@<library>`: the setup
that faithfulness is measured for.

## Dev run (subscription)

Needs Python 3.10+, `pip install -r requirements.txt` (pinned versions), [elan](https://github.com/leanprover/elan)
(Organum's toolchain is fetched on the first build), git, and the `claude` CLI signed in to
the subscription.

Three steps: a seed run grows the library from a few open sources, then the dev papers
are read against that library.

```
cd benchmarks/reader
# 0. seed texts, from pinned URLs and hashes
python3 seeds.py --sources ../seed-sources.json --out ../seeds.json
# 1. seed: read the sources in order; each accepted file joins the library
env -u ANTHROPIC_API_KEY python3 read.py --run seed1 --papers ../seeds.json --route sub --grow
# 2. dev papers, drawn away from any test list, read against the seed library
python3 draw.py --seed <dev seed> --n 10 --out ../dev.json
env -u ANTHROPIC_API_KEY python3 read.py --run dev1 --papers ../dev.json --route sub \
    --add ~/organum-data/reader/seed1/accepted
# 3. dev judge and report
env -u ANTHROPIC_API_KEY python3 judge.py --run dev1 --route sub
python3 report.py --run dev1
```

The seed sources are pinned in `benchmarks/seed-sources.json` (targets item 13: 2–3 named
open sources, not chosen yet). Each source gives a fixed URL of one edition, the sha256 of
its bytes, the pages read and the claims to read in it (or an `"abstract"` passage for the
tagger). List one source several times under different ids to read more claims in it.
`python3 seeds.py --sources ../seed-sources.json --out ../seeds.json` downloads them, refuses
any whose bytes changed, and converts them with the same rule as papers. The first time, add
`--pin` to record the hashes, and check the editions before committing the file.
A `--grow` run reads
one source at a time, in list order. Each accepted file is added to the run's library, so
the next source sees its words, and is copied to `<run>/accepted/`. Later runs take that
folder with `--add`, and their library label becomes `<tag>+<hash of the added files>`.

`report.py` gives word reuse: library words a file uses (beyond Core) against the new
words it defines, and which library words are used most.

Everything goes to `~/organum-data/reader/dev1/`. Each paper's folder holds the text,
the claims and the one drawn, every reply, Lean's errors per try, the final file and
`result.json`. Saved replies are never asked again, so a run stopped by the usage limit
(exit 2) resumes when the same command runs again. A run name is tied to its setup: change
the model, the prompt or the library and the script asks for a new name.

## What is pinned

Every run writes `manifest.json`. Its `setup` decides what a read is. A run keeps one setup:
resuming with any change is refused, and `--real` refuses unless every key in
`benchmarks/frozen.json` matches.

| In `setup` | What it pins |
|---|---|
| `model`, `tagger_model` | model IDs; the model the server reports is also saved with each call |
| `route`, `call_settings` | sub or api, thinking, effort, max_tokens, sampling, system prompt, tools |
| `reader_prompt`, `tagger_prompt` | sha256 of `rules.md`, `tagger.md` |
| `code_sha256` | sha256 of this folder's `.py` files: the fetch rule, checks and prompt assembly |
| `library`, `library_commit`, `library_label`, `add_files` | Organum tag and commit, and the sha256 of every added file |
| `toolchain`, `pypdf` | Lean toolchain, and the PDF extractor's version |
| `papers_sha256` | the paper list, i.e. the draw |
| `claim_seed`, `tries` | which claim is drawn, and how many tries |

Each launch also appends its environment to `sessions`: the git commit and whether the
checkout was modified, the client's version (claude CLI or anthropic SDK), Python and Lean.
Each paper's `source.json` records the URL fetched, the date, the tier, and the sha256 of
the bytes (kept under `lake/`). Its records' `Intake.source` is the sha256 of the text read.

What cannot be pinned, and how it is handled:
- **Sampling.** These models take no temperature, so two reads of one paper can differ.
  That variation is part of the method, and it is what the 114 drawn reads measure.
- **The subscription route.** The CLI chooses its own output limit and may wrap the
  prompt. `route` is part of the setup, so dev reads (sub) never count as real reads (api).
- **The CLI version.** It updates itself. It is recorded for each session, not enforced:
  this affects only dev runs.
- **OpenAlex's live API.** The same seed on another day can draw other papers, so the draw
  is the written list, with a sha256 of each API page. A dated snapshot would need
  OpenAlex's full data dump.
- **arXiv revisions.** An e-print is fetched without a version, so a later fetch can give
  other bytes. The bytes and their hash are kept, and the record cites the text it read.

When the test papers are drawn, pass every earlier list to `draw.py --exclude` (dev, seed,
growth), so no test paper was ever read before measurement. Dev runs refuse papers in
`test.json`, and every run refuses `--add` files read from a test paper.

## Real run (API)

`--route api` with an API key or `ant auth login`. The test papers and the setup are
locked first: `benchmarks/test.json` (the drawn papers) and `benchmarks/frozen.json` (a
copy of the `setup` of a dev run on the API route, with `papers_sha256` set to `test.json`'s
and `real` set to true). The checkout must have no uncommitted changes. Until then `--real` refuses to run, and dev runs refuse any paper in
`test.json`. The judge refuses real runs.

On the API, a refusal is recorded as the paper's outcome. It is not retried on another
model, so a run measures exactly one setup.

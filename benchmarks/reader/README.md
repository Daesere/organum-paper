# The reader

One paper in, one Organum contribution out: `Organum/<Id>.lean`, written against
Organum's Core (`Intake`, `Record α`) and checked exactly as Organum's CI checks an entry.

```
draw.py     draw papers from OpenAlex with a seed (the Fig. 1 frame)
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

Needs Python 3.10+, `pip install pypdf anthropic`, [elan](https://github.com/leanprover/elan)
(Organum's toolchain is fetched on the first build), git, and the `claude` CLI signed in to
the subscription.

Three steps: a seed run grows the library from a few open sources, then the dev papers
are read against that library.

```
cd benchmarks/reader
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

`seeds.json` lists the seed sources (targets item 13: 2–3 named open sources, not chosen
yet), each as `{"id": "...", "text_path": "<a local text file>", "claims": ["..."]}`.
Give `"abstract"` instead of `"claims"` to let the tagger list them. For more words from one
source, list it several times under different ids, each with its own claim. A `--grow` run reads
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

## Real run (API)

`--route api` with an API key or `ant auth login`. The test papers and the setup are
locked first: `benchmarks/test.json` (the drawn papers) and `benchmarks/frozen.json`
(`model`, `tagger_model`, `effort`, `library`, `library_label`, `seed`, and the sha256 of
`rules.md` and `tagger.md`). Until then `--real` refuses to run, and dev runs refuse any paper in
`test.json`. The judge refuses real runs.

On the API, a refusal is recorded as the paper's outcome. It is not retried on another
model, so a run measures exactly one setup.

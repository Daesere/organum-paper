"""Packs the code and the challenges into one Kaggle notebook: python make_notebook.py check|real|first|second|setups|third|fourth CHALLENGES_DIR OUT.ipynb"""
import base64, io, json, sys, tarfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
PIP = "trl==1.20.0 transformers==5.27.1 peft==0.22.0 accelerate==1.16.0 datasets==5.2.0 zstandard"

LEAN = """import glob, os, tarfile, urllib.request, zstandard
name = 'lean-4.37.0-rc2-linux'
if not os.path.exists('/kaggle/tmp/lean/' + name):
    urllib.request.urlretrieve(f'https://github.com/leanprover/lean4/releases/download/v4.37.0-rc2/{name}.tar.zst', '/kaggle/tmp/lean.tar.zst')
    with open('/kaggle/tmp/lean.tar.zst', 'rb') as f, zstandard.ZstdDecompressor().stream_reader(f) as z:
        tarfile.open(fileobj=z, mode='r|').extractall('/kaggle/tmp/lean', filter='tar')
os.environ['LEAN'] = f'/kaggle/tmp/lean/{name}/bin/lean'
!$LEAN --version"""


def main(which, qdir, out):
    names = ["train.py", "check.py", "challenges.py", "lean_check.py", "settings.json", "prompt.md", "examples.md"] \
        + {"check": [], "real": ["real.py", "lock.json"], "first": ["first.py", "score.py", "fixed.py", "solve.py"],
           "setups": ["prompt-change.md", "prompt-work.md", "setups.py", "first.py", "second.py", "score.py", "fixed.py", "solve.py"],
           "third": ["prompt-work.md", "levels.py", "third.py", "first.py", "second.py", "score.py", "fixed.py", "solve.py", "posthoc.py"],
           "fourth": ["prompt-question.md", "questions.py", "asking.py", "answers.py", "levels.py", "fourth.py", "first.py", "score.py", "fixed.py", "solve.py"],
           "second": ["prompt-change.md", "second.py", "first.py", "score.py", "fixed.py", "solve.py"]}[which]
    questions = sorted(Path(qdir).glob("*.json"))
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:xz") as t:
        for n in names:
            t.add(HERE / n, n)
        for q in questions:
            t.add(q, f"questions/{q.name}")
    data = base64.b85encode(buf.getvalue()).decode()
    title = {"check": "Training on open challenges: the short check before the lock", "real": "Training on open challenges: the real run",
             "first": "Training on open challenges: a first, exploratory training",
             "second": "Training on open challenges: a second, exploratory training",
             "third": "Training on open challenges: levels, a matchmaker and steep partial rewards",
             "fourth": "Training on questions about trial records: four kinds practised, three kinds never practised",
             "setups": "Which setup can use the table? A short check without training"}[which]
    cells = [("markdown", f"# {title}\n\nSettings on the right: **Accelerator = GPU T4 x2**, **Internet = on**. Then **Save Version > Save & Run All**."
                          " The results are in the version's Output tab. If a run stops early, run it again."),
             ("code", "import subprocess\ngpus = subprocess.run(['nvidia-smi', '-L'], capture_output=True, text=True).stdout\nprint(gpus)\n"
                      "assert gpus.count('GPU ') == 2, 'Set the accelerator to GPU T4 x2 first'"),
             ("code", f"!pip install -q {PIP}"),
             ("code", "import base64, io, tarfile\n"
                      f"data = {data!r}\n"
                      "tarfile.open(fileobj=io.BytesIO(base64.b85decode(data)), mode='r:xz').extractall('/kaggle/tmp/reward', filter='data')"),
             ("code", LEAN),
             ("code", {**{n: ("import glob\nearlier = [p.rsplit('/', 1)[0] for p in glob.glob('/kaggle/input/**/NAME/started.json', recursive=True)][:1]\n"
                                "!cd /kaggle/tmp/reward && python NAME.py questions /kaggle/working/NAME {' '.join(earlier)}").replace("NAME", n)
                          for n in ("first", "second", "setups", "third", "fourth")},
                       "check": "!cd /kaggle/tmp/reward && python check.py questions /kaggle/working/check",
                       "real": "import glob\nearlier = [p.rsplit('/', 1)[0] for p in glob.glob('/kaggle/input/**/real/before.jsonl', recursive=True)][:1]\n"
                               "!cd /kaggle/tmp/reward && python real.py questions /kaggle/working/real {' '.join(earlier)}"}[which])]
    nb = {"nbformat": 4, "nbformat_minor": 5, "metadata": {"kernelspec": {"name": "python3", "display_name": "Python 3", "language": "python"},
                                                           "language_info": {"name": "python"}},
          "cells": [{"cell_type": k, "id": f"c{i}", "metadata": {}, "source": s, **({"outputs": [], "execution_count": None} if k == "code" else {})}
                    for i, (k, s) in enumerate(cells)]}
    Path(out).write_text(json.dumps(nb))
    print(out, round(Path(out).stat().st_size / 1e6, 2), "MB")


if __name__ == "__main__":
    main(*sys.argv[1:])

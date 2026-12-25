"""Packs the code and the questions into one Kaggle notebook: python make_notebook.py check|real QUESTIONS_DIR OUT.ipynb"""
import base64, io, json, sys, tarfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
PIP = "trl==1.20.0 transformers==5.27.1 peft==0.22.0 accelerate==1.16.0 datasets==5.2.0 bitsandbytes==0.51.0"


def main(which, qdir, out):
    names = ["train.py", "check.py", "settings.json", "judge-prompt.md"] + (["real.py", "lock.json"] if which == "real" else [])
    questions = sorted(Path(qdir).glob("*.json"))
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:xz") as t:
        for n in names:
            t.add(HERE / n, n)
        for q in questions:
            t.add(q, f"questions/{q.name}")
    data = base64.b85encode(buf.getvalue()).decode()
    title = {"check": "Training reward test: the two checks before the lock", "real": "Training reward test: the real run"}[which]
    cells = [("markdown", f"# {title}\n\nSettings on the right: **Accelerator = GPU T4 x2**, **Internet = on**. Then **Save Version > Save & Run All**."
                          " The results are in the version's Output tab. If a run stops early, run it again."),
             ("code", "import subprocess\ngpus = subprocess.run(['nvidia-smi', '-L'], capture_output=True, text=True).stdout\nprint(gpus)\n"
                      "assert gpus.count('GPU ') == 2, 'Set the accelerator to GPU T4 x2 first'"),
             ("code", f"!pip install -q {PIP}"),
             ("code", "import base64, io, tarfile\n"
                      f"data = {data!r}\n"
                      "tarfile.open(fileobj=io.BytesIO(base64.b85decode(data)), mode='r:xz').extractall('/kaggle/tmp/reward', filter='data')"),
             ("code", {"check": "!cd /kaggle/tmp/reward && python check.py questions /kaggle/working/check",
                       "real": "import glob\nearlier = [p.rsplit('/', 1)[0] for p in glob.glob('/kaggle/input/**/real/untrained.jsonl', recursive=True)][:1]\n"
                               "!cd /kaggle/tmp/reward && python real.py questions /kaggle/working/real {' '.join(earlier)}"}[which])]
    nb = {"nbformat": 4, "nbformat_minor": 5, "metadata": {"kernelspec": {"name": "python3", "display_name": "Python 3", "language": "python"},
                                                           "language_info": {"name": "python"}},
          "cells": [{"cell_type": k, "id": f"c{i}", "metadata": {}, "source": s, **({"outputs": [], "execution_count": None} if k == "code" else {})}
                    for i, (k, s) in enumerate(cells)]}
    Path(out).write_text(json.dumps(nb))
    print(out, round(Path(out).stat().st_size / 1e6, 2), "MB")


if __name__ == "__main__":
    main(*sys.argv[1:])

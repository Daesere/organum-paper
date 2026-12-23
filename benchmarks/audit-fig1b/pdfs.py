"""Fetch the v1 PDF of each audited paper, for the audit page's PDF pane.

  python3 pdfs.py --run ~/organum-data/reader/fig1b [--set set]

Fig. 1b papers were read from their LaTeX source, so the run's lake holds the source archive, not a PDF. offline.py
looks for DIR/pdf/<id>.pdf; this writes <run>/pdf/<id>.pdf from https://arxiv.org/pdf/<arXiv id>v1 (the version that
was read), one request per 3 seconds, and records each file's sha256 in <set>/pdfs.json. The PDF is only a view of the
paper: the text the reader and the judges had is papers/<id>/text.txt, which offline.py checks against its hash.
A paper already fetched is kept. It reads nothing about the pipeline's decisions.
"""
import argparse
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
import fetch     # noqa: E402


def wanted(folders):
    keys = set()
    for f in folders:
        if (f / "items.json").exists():
            keys |= {i["key"].split(":")[0] for i in json.loads((f / "items.json").read_text())}
    return sorted(keys)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("--set", default=str(HERE / "set"))
    a = ap.parse_args()
    run, sets = Path(a.run).expanduser(), Path(a.set)
    folders = [sets, Path(str(sets) + "-second")]
    out = run / "pdf"
    out.mkdir(exist_ok=True)
    got, failed = {}, []
    for pid in wanted(folders):
        f = out / f"{pid}.pdf"
        if not f.exists():
            aid = pid.removeprefix("arXiv_").replace("_", ".", 1)    # arXiv_2611_01234 -> 2611.01234
            try:
                b = fetch.get(f"https://arxiv.org/pdf/{aid}v1")
            except RuntimeError as e:
                failed.append(f"{pid}: {e}")
                continue
            if not b.startswith(b"%PDF"):
                failed.append(f"{pid}: not a PDF")
                continue
            f.write_bytes(b)
        got[pid] = {"file": f"pdf/{pid}.pdf", "sha256": hashlib.sha256(f.read_bytes()).hexdigest()}
    (sets / "pdfs.json").write_text(json.dumps(got, indent=1) + "\n")
    print(f"{len(got)} PDFs in {out}" + (f"; {len(failed)} failed:\n" + "\n".join(failed) if failed else ""))
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    main()

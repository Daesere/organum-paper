"""MAT-READ-7a: the 10 Ning dev papers' texts, from arXiv. LaTeX source where arXiv has it, else the PDF's text.
Code only. Nothing of Ning's annotation is read here.

  <venv>/bin/python -I fetch7a.py DATA_DIR"""
import gzip, io, json, re, sys, tarfile, time
from pathlib import Path

import requests
from pypdf import PdfReader

HERE = Path(__file__).resolve().parent
UA = {"User-Agent": "research-corpus-fetch/0.1"}


def get(url):
    for wait in (0, 20, 60):
        time.sleep(wait)
        r = requests.get(url, headers=UA, timeout=180)
        if r.status_code == 200:
            return r.content
    raise RuntimeError(f"{url}: {r.status_code}")


def main(out):
    out = Path(out) / "papers"
    rows = [ln.split("\t") for ln in (HERE.parent / "MAT-READ-4" / "ning_dev.tsv").read_text().split("\n")[1:] if ln]
    for index, doi, arxiv in rows:
        d = out / arxiv
        (d / "src").mkdir(parents=True, exist_ok=True)
        if not (d / "paper.pdf").exists():
            (d / "paper.pdf").write_bytes(get(f"https://arxiv.org/pdf/{arxiv}"))
            time.sleep(3)
        if not (d / "eprint").exists():
            (d / "eprint").write_bytes(get(f"https://arxiv.org/e-print/{arxiv}"))
            time.sleep(3)
        raw = (d / "eprint").read_bytes()
        kind = "pdf-only"
        if raw[:4] != b"%PDF":
            body = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
            try:
                with tarfile.open(fileobj=io.BytesIO(body)) as t:
                    for m in t.getmembers():
                        if m.isfile() and m.name.lower().endswith((".tex", ".bbl")):     # text files only, flat names kept inside src
                            p = (d / "src" / m.name).resolve()
                            if p.is_relative_to((d / "src").resolve()):
                                p.parent.mkdir(parents=True, exist_ok=True)
                                p.write_bytes(t.extractfile(m).read())
                kind = "tex"
            except tarfile.ReadError:
                (d / "src" / "main.tex").write_bytes(body)
                kind = "tex"
        text = "\n".join((p.extract_text() or "") for p in PdfReader(d / "paper.pdf").pages)
        (d / "pdf.txt").write_text(text.encode("utf-8", "replace").decode())
        print(index, arxiv, kind, "pdf chars", len(text), "tex files", len(list((d / "src").rglob("*.tex"))), flush=True)


if __name__ == "__main__":
    main(sys.argv[1])

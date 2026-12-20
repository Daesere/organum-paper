"""The fetch rule: how a source's bytes become the text a reader sees. Deterministic given the
bytes, the code commit and the pypdf version, all recorded in the run's manifest.

1. A paper with an arXiv id: its e-print, https://arxiv.org/e-print/<id>. If that is LaTeX
   source (a gzip or tar archive, or one .tex file), the text is every .tex file, the one with
   \\documentclass first, the rest by path. If it is a PDF, the text is pypdf's, page by page.
2. Otherwise, each of OpenAlex's pdf_url values in order; the first PDF whose text has more
   than 500 words is used.
3. Otherwise the paper has no retrievable text; it is counted, not read.

The arXiv id carries no version, so a paper revised after the draw would give other bytes:
every fetch records the URL, the date and the sha256 of the bytes, and keeps the bytes.
"""
import datetime
import gzip
import hashlib
import io
import tarfile
import threading
import time
import urllib.request

MIN_PDF_WORDS = 500


def sha(b):
    return hashlib.sha256(b).hexdigest()


ARXIV_GAP = 3.0                 # arXiv asks automated clients for one request per 3 seconds
_arxiv = {"lock": threading.Lock(), "last": 0.0}


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": "organum-reader/0.1"})
    last = None
    for wait in (0, 20, 60):
        time.sleep(wait)
        if "arxiv.org" in url:
            with _arxiv["lock"]:
                time.sleep(max(0.0, _arxiv["last"] + ARXIV_GAP - time.time()))
                _arxiv["last"] = time.time()
        try:
            return urllib.request.urlopen(req, timeout=180).read()
        except Exception as e:      # noqa: BLE001 - any failure is retried, then reported
            last = e
    raise RuntimeError(f"{url}: {last}")


def latex_text(raw):
    """The .tex files of an e-print, the one with \\documentclass first, then by path; None if none."""
    body = gzip.decompress(raw) if raw[:2] == b"\x1f\x8b" else raw
    try:
        tf = tarfile.open(fileobj=io.BytesIO(body))
        files = {m.name: tf.extractfile(m).read().decode("utf-8", "replace")
                 for m in tf.getmembers() if m.isfile() and m.name.endswith(".tex")}
    except tarfile.TarError:                       # a single .tex file, not an archive
        text = body.decode("utf-8", "replace")
        files = {"main.tex": text} if "\\begin{document}" in text or "\\section" in text else {}
    if not files:
        return None
    order = sorted(files, key=lambda n: ("\\documentclass" not in files[n], n))
    return "\n\n".join(f"% ---- file {n}\n{files[n]}" for n in order)


def pdf_text(raw, pages=None):
    """pypdf's text of every page, or of pages [first, last] counted from 1."""
    from pypdf import PdfReader
    ps = PdfReader(io.BytesIO(raw)).pages
    if pages:
        ps = ps[pages[0] - 1:pages[1]]
    return "\n".join(p.extract_text() or "" for p in ps)


def to_text(raw, pages=None):
    """(text, tier) for any source's bytes: PDF, LaTeX source, or plain UTF-8 text."""
    if raw[:4] == b"%PDF":
        return pdf_text(raw, pages), "pdfConverted"
    t = latex_text(raw)
    if t:
        return t, "latexSource"
    return raw.decode("utf-8"), "text"


def fetch_paper(paper, lake):
    """(text, info). info records the URL, date, tier and the bytes' sha256; the bytes go to
    lake/<sha256>. text is None when nothing could be fetched (info["reason"] says why)."""
    tried = []
    urls = ([f"https://arxiv.org/e-print/{paper['arxiv']}"] if paper.get("arxiv") else []) + list(paper.get("pdf_urls", []))
    for i, url in enumerate(urls):
        try:
            raw = get(url)
            arxiv = i == 0 and paper.get("arxiv")
            if not arxiv and raw[:4] != b"%PDF":
                tried.append(f"{url}: not a PDF")
                continue
            text, tier = to_text(raw)
            if tier == "text" or (tier == "pdfConverted" and not arxiv and len(text.split()) <= MIN_PDF_WORDS):
                tried.append(f"{url}: {tier}, {len(text.split())} words")
                continue
            (lake / sha(raw)).write_bytes(raw)
            return text, {"url": url, "fetched": datetime.date.today().isoformat(), "tier": tier,
                          "raw_sha256": sha(raw), "tried": tried}
        except Exception as e:      # noqa: BLE001
            tried.append(f"{url}: {e}")
    return None, {"reason": "; ".join(tried) or "no arXiv id and no PDF URL", "tried": tried}

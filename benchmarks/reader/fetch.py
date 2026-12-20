"""The fetch rule: how a source's bytes become the text a reader sees. Deterministic given the
bytes, the code commit and the pypdf version, all recorded in the run's manifest.

1. A paper with an arXiv id: its e-print, https://arxiv.org/e-print/<id>. If that is LaTeX
   source (a gzip or tar archive, or one .tex file), the text is every .tex file, the one with
   \\documentclass first, the rest by path. If it is a PDF, the text is pypdf's, page by page.
   A PMC paper (a PDF link on PMC names its PMC id): before that link is tried, its full-text XML
   from Europe PMC's open-access service, which serves the open-access subset only.
2. Otherwise, each of the draw's OpenAlex pdf_url values in order; the first PDF whose text
   has more than 500 words is used.
3. Otherwise OpenAlex's record of the work as it is now: the pdf_url of best_oa_location, then
   of each open-access location, in the order given.
4. Otherwise Unpaywall's record of the DOI: url_for_pdf of best_oa_location, then of each of
   oa_locations. Unpaywall asks for a contact address: env UNPAYWALL_EMAIL, never written down.
5. Otherwise there is no open full text by this method: the paper is outside the frame, and
   counted as such. Only PDF links that these services give are fetched; no landing page is
   scraped and no paywall is worked around.

The arXiv id carries no version, so a paper revised after the draw would give other bytes:
every fetch records the URL, the date and the sha256 of the bytes, and keeps the bytes.
"""
import datetime
import gzip
import hashlib
import io
import json
import os
import re
import tarfile
import threading
import time
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET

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


EUROPEPMC = "https://www.ebi.ac.uk/europepmc/webservices/rest/{}/fullTextXML"
PMC_LINK = re.compile(r"(?:ncbi\.nlm\.nih\.gov|europepmc\.org)/\S*?(PMC\d+)")
BLOCKS = {"p", "title", "article-title", "tr", "caption", "label", "sec", "abstract", "list-item", "table-wrap", "fig"}


def jats_text(raw):
    """Title, abstract, body, floats and back matter (reference list left out) of a JATS article;
    None if it has no body."""
    root = ET.fromstring(raw)
    if root.find("body") is None:
        return None

    def walk(e):
        if e.tag in ("ref-list", "object-id", "journal-meta"):
            return ""
        s = (e.text or "") + "".join(walk(c) + (c.tail or "") for c in e)
        return s + "\n" if e.tag in BLOCKS else s + " " if e.tag in ("td", "th") else s

    parts = root.findall("front/article-meta/title-group/article-title") + root.findall("front/article-meta/abstract")
    parts += [x for x in (root.find(t) for t in ("body", "floats-group", "back")) if x is not None]
    return re.sub(r"\n\s*\n+", "\n\n", "\n".join(walk(x) for x in parts)).strip()


def to_text(raw, pages=None):
    """(text, tier) for any source's bytes: PDF, LaTeX source, or plain UTF-8 text."""
    if raw[:4] == b"%PDF":
        return pdf_text(raw, pages), "pdfConverted"
    if raw.lstrip()[:1] == b"<" and b"<article" in raw[:2000]:
        t = jats_text(raw)
        if t:
            return t, "jatsXML"
    t = latex_text(raw)
    if t:
        return t, "latexSource"
    return raw.decode("utf-8"), "text"


def openalex_urls(paper):
    w = json.loads(get(f"https://api.openalex.org/works/{paper['id']}?select=best_oa_location,locations"))
    locs = [w.get("best_oa_location")] + [l for l in w.get("locations") or [] if l.get("is_oa")]
    return [l["pdf_url"] for l in locs if l and l.get("pdf_url")]


def unpaywall_urls(paper):
    email = os.environ.get("UNPAYWALL_EMAIL")
    if not email:
        raise RuntimeError("not tried: UNPAYWALL_EMAIL is not set")
    doi = re.sub(r"^https?://(dx\.)?doi\.org/", "", paper["doi"])
    try:
        w = json.loads(get(f"https://api.unpaywall.org/v2/{urllib.parse.quote(doi)}?" +
                           urllib.parse.urlencode({"email": email})))
    except RuntimeError as e:                       # the error quotes the URL, which holds the address
        raise RuntimeError(str(e).replace(urllib.parse.quote_plus(email), "<email>").replace(email, "<email>")) from None
    locs = [w.get("best_oa_location")] + (w.get("oa_locations") or [])
    return [l["url_for_pdf"] for l in locs if l and l.get("url_for_pdf")]


def sources(paper, tried):
    """(method, url) in the fixed order, each URL once; the services are asked only when reached."""
    seen = set()

    def new(method, urls):
        for u in urls:
            pmc = PMC_LINK.search(u)
            if pmc and (x := EUROPEPMC.format(pmc.group(1))) not in seen:
                seen.add(x)
                yield "europepmc", x
            if u not in seen:
                seen.add(u)
                yield method, u

    if paper.get("arxiv"):
        yield from new("arxiv", [f"https://arxiv.org/e-print/{paper['arxiv']}"])
    yield from new("draw", paper.get("pdf_urls", []))
    for method, ask, key in (("openalex", openalex_urls, "id"), ("unpaywall", unpaywall_urls, "doi")):
        if not paper.get(key):
            continue
        try:
            yield from new(method, ask(paper))
        except Exception as e:      # noqa: BLE001
            tried.append(f"{method}: {e}")


def fetch_paper(paper, lake):
    """(text, info). info records the URL, method, date, tier and the bytes' sha256; the bytes go to
    lake/<sha256>. text is None when nothing could be fetched (info["reason"] says why)."""
    tried = []
    for method, url in sources(paper, tried):
        try:
            raw = get(url)
            arxiv = method == "arxiv"
            if not arxiv and method != "europepmc" and raw[:4] != b"%PDF":
                tried.append(f"{url}: not a PDF")
                continue
            text, tier = to_text(raw)
            if (tier == "text" or (tier in ("pdfConverted", "jatsXML") and not arxiv and len(text.split()) <= MIN_PDF_WORDS)
                    or (method == "europepmc" and tier != "jatsXML")):
                tried.append(f"{url}: {tier}, {len(text.split())} words")
                continue
            (lake / sha(raw)).write_bytes(raw)
            return text, {"url": url, "method": method, "fetched": datetime.date.today().isoformat(), "tier": tier,
                          "raw_sha256": sha(raw), "tried": tried}
        except Exception as e:      # noqa: BLE001
            tried.append(f"{url}: {e}")
    return None, {"reason": "; ".join(tried) or "no arXiv id and no open PDF URL", "tried": tried}

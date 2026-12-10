"""MAT-READ-0 step 2: a corpus of open-licence arXiv cond-mat.mtrl-sci papers submitted before
2025-01-01, as text.

Count: the arXiv API gives the exact number of papers listed under cond-mat.mtrl-sci (primary or
cross-list) submitted before 2025. "Open access" is read as: the paper's arXiv licence is a
Creative Commons licence (CC BY, CC BY-SA, CC BY-NC, CC BY-NC-SA, CC BY-NC-ND, CC0), which the OAI
record states. The OAI records cannot be filtered by category on the server, so records are harvested
for seeded random days and filtered here; the licence share of that sample estimates the open count.

Usage: python3 -I corpus.py OUT_DIR [N=300] [SEED=0]     (needs pypdf; stdlib + requests otherwise)
Writes OUT_DIR/papers/<id>.txt, OUT_DIR/manifest.json (id, title, created, license, chars, sha256),
OUT_DIR/counts.json.  Waits 3 s between requests to arXiv.
"""
import hashlib, io, json, random, re, sys, time, datetime
import xml.etree.ElementTree as ET
import requests
from pypdf import PdfReader

OAI = "https://export.arxiv.org/oai2"
NS = {"o": "http://www.openarchives.org/OAI/2.0/", "a": "http://arxiv.org/OAI/arXiv/"}
CAT = "cond-mat.mtrl-sci"
CUTOFF = "2025-01-01"
UA = {"User-Agent": "research-corpus-fetch/0.1"}
_last = [0.0]


def get(url, **kw):
    for attempt in range(5):
        wait = 3.0 - (time.time() - _last[0])
        if wait > 0: time.sleep(wait)
        _last[0] = time.time()
        r = requests.get(url, headers=UA, timeout=120, **kw)
        if r.status_code in (429, 503):
            time.sleep(int(r.headers.get("Retry-After", 10))); continue
        r.raise_for_status(); return r
    raise RuntimeError(url)


def total_count():
    r = get("https://export.arxiv.org/api/query", params={
        "search_query": f"cat:{CAT} AND submittedDate:[199101010000 TO 202412312359]", "max_results": 1})
    return int(re.search(r"<opensearch:totalResults[^>]*>(\d+)<", r.text).group(1))


def harvest_day(day):
    """All cond-mat OAI records with datestamp `day`; yields dicts for mtrl-sci ones created < CUTOFF."""
    params = {"verb": "ListRecords", "metadataPrefix": "arXiv", "set": "physics:cond-mat",
              "from": day, "until": day}
    seen = kept = 0
    while True:
        root = ET.fromstring(get(OAI, params=params).content)
        for rec in root.iterfind(".//o:record", NS):
            m = rec.find("o:metadata/a:arXiv", NS)
            if m is None: continue
            seen += 1
            g = lambda t: (m.findtext(f"a:{t}", "", NS) or "").strip()
            cats = g("categories").split()
            if CAT in cats and g("created") < CUTOFF:
                kept += 1
                yield {"id": g("id"), "title": " ".join(g("title").split()), "created": g("created"),
                       "license": g("license"), "categories": cats}
        tok = root.find(".//o:resumptionToken", NS)
        if tok is None or not (tok.text or "").strip(): return
        params = {"verb": "ListRecords", "resumptionToken": tok.text.strip()}


def pdf_text(arxiv_id):
    r = get(f"https://arxiv.org/pdf/{arxiv_id}")
    pages = [(p.extract_text() or "") for p in PdfReader(io.BytesIO(r.content)).pages]
    return "\n".join(pages)


def main(out, n=300, seed=0):
    from pathlib import Path
    out = Path(out); (out / "papers").mkdir(parents=True, exist_ok=True)
    rng = random.Random(seed)
    days = [datetime.date(2021, 1, 1) + datetime.timedelta(d) for d in range(0, 4 * 365)]
    days = [d for d in days if d.weekday() < 5]; rng.shuffle(days)
    total = total_count()
    sample = []      # every mtrl-sci record seen, with licence
    cc = []
    manifest = []
    for day in days:
        for rec in harvest_day(day.isoformat()):
            sample.append(rec)
            if rec["license"].startswith("http://creativecommons.org/") and rec not in cc: cc.append(rec)
        have = len(cc)
        print(day, "sample", len(sample), "open", have, flush=True)
        if have >= n * 1.25: break
    rng.shuffle(cc)
    for rec in cc:
        if len(manifest) >= n: break
        try: txt = pdf_text(rec["id"])
        except Exception as e:
            print("skip", rec["id"], type(e).__name__, flush=True); continue
        if len(txt) < 5000: print("skip short", rec["id"]); continue
        (out / "papers" / f"{rec['id'].replace('/', '_')}.txt").write_text(txt)
        manifest.append({**rec, "chars": len(txt), "sha256": hashlib.sha256(txt.encode()).hexdigest()})
        print(len(manifest), rec["id"], flush=True)
    share = len(cc) / max(1, len(sample))
    (out / "manifest.json").write_text(json.dumps(manifest, indent=1) + "\n")
    (out / "counts.json").write_text(json.dumps({
        "listed under cond-mat.mtrl-sci, submitted before 2025": total,
        "sampled mtrl-sci records (seeded random days, 2021-2024 datestamps)": len(sample),
        "of which CC-licensed": len(cc), "open share": share,
        "estimated open-licence papers": round(total * share), "fetched as text": len(manifest)}, indent=1) + "\n")


if __name__ == "__main__":
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 300, int(sys.argv[3]) if len(sys.argv) > 3 else 0)

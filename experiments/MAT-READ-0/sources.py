"""MAT-READ-0 step 2(a): the defining sources, fetched as text. The list is chosen by hand from
OpenAlex searches (open-access, Creative Commons licence) for the vocabulary of band gap, formation
energy and magnetism and the Materials Project methods; it is data here, not computed.

Usage: python3 -I sources.py OUT_DIR   (needs pypdf, requests). Writes OUT_DIR/sources/<key>.txt and
OUT_DIR/sources.json (key, openalex id, title, year, licence, url, chars or the failure)."""
import hashlib, html, io, json, re, subprocess, sys, time
from pathlib import Path
import requests
from pypdf import PdfReader

SOURCES = [  # (key, role, OpenAlex work id or DOI)
    ("dft-solid-state-2014", "band gap", "W2155173831"),   # publisher blocks bots; full text from PMC (HTML)
    ("gga-band-gap-benchmark-2020", "GGA band-gap underestimation", "W3041926054"),
    ("collinear-magnetic-order-2019", "collinear spin-polarised moments", "W2949074671"),
    ("practical-intro-dft-2020", "band gap", "W3103689494"),
    ("periodic-systems-basics-2019", "band gap", "W2912505772"),
    ("birds-eye-dft-2006", "band gap", "W2100944415"),
    ("dft-plus-u-2018", "formation energy, GGA+U", "W2803169884"),
    ("oqmd-accuracy-2015", "formation energy", "W2278970271"),
    ("energy-corrections-mp2020-2021", "formation energy; MP method", "W3163995736"),
    ("mixing-scheme-2022", "formation energy; MP method", "doi:10.1038/s41524-022-00881-w"),
    ("ht-magnetic-materials-2021", "magnetism", "W3082238948"),
    ("electrons-magnetism-lectures-2024", "magnetism", "W4405425545"),
]
# Sources whose PDF the publisher withholds from scripts; the open full text is an HTML page elsewhere.
HTML = {"dft-solid-state-2014": "https://pmc.ncbi.nlm.nih.gov/articles/PMC3928868/"}
# Dropped (publisher blocks scripts; no HTML copy or arXiv version reachable):
#   Understanding DFT and completing it in practice (2014, W2050390172)
#   The Materials Project, APL Materials commentary (2013, doi:10.1063/1.4812323)
UA = {"User-Agent": "research-corpus-fetch/0.1"}


def main(out):
    out = Path(out); (out / "sources").mkdir(parents=True, exist_ok=True)
    rec = []
    for key, role, wid in SOURCES:
        ref = wid if wid.startswith("doi:") else wid
        meta = requests.get(f"https://api.openalex.org/works/{ref if ref.startswith('doi:') else ref}",
                            params={"select": "id,doi,title,publication_year,primary_location,open_access,locations"},
                            headers=UA, timeout=60).json()
        loc = meta.get("primary_location") or {}
        urls = [u for u in [(meta.get("open_access") or {}).get("oa_url"), loc.get("pdf_url")] + [l.get("pdf_url") for l in meta.get("locations", [])] if u]
        r = {"key": key, "role": role, "openalex": meta["id"].rsplit("/", 1)[1], "doi": meta.get("doi"),
             "title": meta["title"], "year": meta["publication_year"], "license": loc.get("license")}
        txt = None
        if key in HTML:
            # PMC answers python-requests with an interstitial page but serves curl with the same
            # identifying User-Agent, so curl is used for this one page.
            page = subprocess.run(["curl", "-sL", "-m", "90", "-A", UA["User-Agent"], HTML[key]],
                                  capture_output=True, text=True).stdout
            body = re.sub(r"<(script|style|nav|header|footer)\b[\s\S]*?</\1>", "", page)
            txt = re.sub(r"[ \t]+", " ", html.unescape(re.sub(r"<[^>]+>", "\n", body)))
            txt = re.sub(r"\n\s*\n+", "\n", txt); r["url"] = HTML[key]
        for u in ([] if txt else dict.fromkeys(urls)):
            try:
                resp = requests.get(u, headers=UA, timeout=120)
                if resp.content[:4] != b"%PDF": r.setdefault("tried", []).append(f"{u}: not a PDF"); continue
                txt = "\n".join((p.extract_text() or "") for p in PdfReader(io.BytesIO(resp.content)).pages)
                r["url"] = u; break
            except Exception as e:
                r.setdefault("tried", []).append(f"{u}: {type(e).__name__}")
        if txt and len(txt) > 5000:
            (out / "sources" / f"{key}.txt").write_text(txt)
            r.update(chars=len(txt), sha256=hashlib.sha256(txt.encode()).hexdigest())
        else:
            r["failed"] = True
        print(key, r.get("chars") or r.get("tried"), flush=True); rec.append(r); time.sleep(1)
    (out / "sources.json").write_text(json.dumps(rec, indent=1) + "\n")


if __name__ == "__main__":
    main(sys.argv[1])

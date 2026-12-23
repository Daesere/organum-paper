"""Adverse-event tables and participant flow for the trials of the 2(b) families, from the
ClinicalTrials.gov API v2 (the Fig. 2(a) snapshot holds outcome measures only). Saved gzipped
with a sha256 manifest, dated by the API's dataTimestamp.

    python fetch_safety.py SNAP_DIR OUT_DIR
"""
import gzip, hashlib, json, sys, time, urllib.parse, urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from families import family_of  # noqa: E402

API = "https://clinicaltrials.gov/api/v2"
FIELDS = "protocolSection.identificationModule|resultsSection.adverseEventsModule|resultsSection.participantFlowModule"


def get(url):
    for i in range(5):
        try:
            with urllib.request.urlopen(url, timeout=180) as r:
                return r.read()
        except Exception as e:
            if i == 4:
                raise
            time.sleep(5 * 2 ** i)


def main(snap, out):
    snap, out = Path(snap), Path(out)
    out.mkdir(parents=True, exist_ok=True)
    ids = []
    for pg in json.loads((snap / "manifest.json").read_text())["pages"]:
        for s in json.loads(gzip.decompress((snap / "pages" / pg["file"]).read_bytes()))["studies"]:
            if family_of(s)[0]:
                ids.append(s["protocolSection"]["identificationModule"]["nctId"])
    ids.sort()
    version = json.loads(get(API + "/version"))
    pages = []
    for i in range(0, len(ids), 100):
        q = {"filter.ids": ",".join(ids[i:i + 100]), "fields": FIELDS, "pageSize": "100", "format": "json"}
        raw = get(API + "/studies?" + urllib.parse.urlencode(q))
        f = out / f"{len(pages):04d}.json.gz"
        f.write_bytes(gzip.compress(raw, mtime=0))
        pages.append({"file": f.name, "sha256": hashlib.sha256(raw).hexdigest(),
                      "studies": len(json.loads(raw)["studies"])})
    (out / "manifest.json").write_text(json.dumps({"api": API, "fields": FIELDS, "version": version,
                                                   "trials": len(ids), "pages": pages}, indent=1))
    print(len(ids), sum(p["studies"] for p in pages))


if __name__ == "__main__":
    main(*sys.argv[1:3])

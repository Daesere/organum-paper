"""Fig. 2(a) snapshot: completed interventional Phase 2-4 trials with posted results, from the
ClinicalTrials.gov API v2 (public, no login). The API is live, not versioned, so the snapshot is
dated by the API's dataTimestamp and every page is saved gzipped with its sha256 in manifest.json.

    python fetch.py OUT_DIR            # all pages (about 75 of 500 studies)
"""
import gzip, hashlib, json, sys, time, urllib.parse, urllib.request
from pathlib import Path

API = "https://clinicaltrials.gov/api/v2"
FILTER = ("AREA[StudyType]INTERVENTIONAL AND AREA[OverallStatus]COMPLETED AND "
          "(AREA[Phase]PHASE2 OR AREA[Phase]PHASE3 OR AREA[Phase]PHASE4) AND AREA[HasResults]true")
FIELDS = "protocolSection|resultsSection.outcomeMeasuresModule|derivedSection.conditionBrowseModule"


def get(url, tries=5):
    for i in range(tries):
        try:
            with urllib.request.urlopen(url, timeout=180) as r:
                return r.read()
        except Exception as e:  # network errors: back off and retry
            if i == tries - 1:
                raise
            print("retry", e, file=sys.stderr)
            time.sleep(2 ** i * 5)


def main(out):
    out = Path(out)
    (out / "pages").mkdir(parents=True, exist_ok=True)
    version = json.loads(get(API + "/version"))
    pages, token, n = [], None, 0
    while True:
        q = {"filter.advanced": FILTER, "fields": FIELDS, "pageSize": "500", "format": "json"}
        if token:
            q["pageToken"] = token
        raw = get(API + "/studies?" + urllib.parse.urlencode(q))
        d = json.loads(raw)
        f = out / "pages" / f"{len(pages):04d}.json.gz"
        f.write_bytes(gzip.compress(raw, mtime=0))
        n += len(d["studies"])
        pages.append({"file": f.name, "sha256": hashlib.sha256(raw).hexdigest(), "studies": len(d["studies"])})
        print(len(pages), n, file=sys.stderr)
        token = d.get("nextPageToken")
        if not token:
            break
    again = json.loads(get(API + "/version"))
    (out / "manifest.json").write_text(json.dumps(
        {"api": API, "filter": FILTER, "fields": FIELDS, "version_before": version, "version_after": again,
         "studies": n, "pages": pages}, indent=1))
    if version["dataTimestamp"] != again["dataTimestamp"]:
        print("WARNING: the API data changed during the fetch; fetch again", file=sys.stderr)


if __name__ == "__main__":
    main(sys.argv[1])

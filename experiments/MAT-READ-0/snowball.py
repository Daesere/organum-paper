"""MAT-READ-0 step 2(b): select papers by snowballing outward from the defining sources.

A paper is selected when (a) its text reports or uses the band gap, formation energy or magnetic
moment of specific compounds (a fixed rule, below; no model), and (b) it cites a defining source or
an already selected paper (OpenAlex references). It must be an arXiv paper listed under
cond-mat.mtrl-sci, created before 2025-01-01, with a Creative Commons licence (arXiv OAI record).
A paper's layer is 1 + the smallest layer of the set members it cites (defining sources are layer 0).
Candidates are taken in order of (layer, most set members cited, earlier date, id), the list being
rebuilt after every 25 selections.

Rule (a): the text has a sentence that holds a property term (band gap, bandgap, formation energy,
magnetic moment) and a number with an energy or moment unit (eV, meV, eV/atom, mu_B), and names at
least 3 distinct compounds (a formula token that is a whole run of element symbols and digits with
at least 2 symbols).

Usage: python3 snowball.py WORKDIR [N=300]. WORKDIR holds sources.json (from sources.py); writes
WORKDIR/papers/<id>.txt, WORKDIR/state.json (every candidate tried and why kept or dropped; resumable),
WORKDIR/selected.json.
"""
import json, re, sys, time
from pathlib import Path
import xml.etree.ElementTree as ET
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import corpus  # noqa: E402  (get, pdf_text, OAI, NS, CAT, CUTOFF)
import requests
from textrules import formulas  # noqa: E402

OA = "https://api.openalex.org/works"
ARXIV_SRC = "S4306400194"
PROP = re.compile(r"band[\s-]?gap|formation energ|magnetic moment", re.I)
NUM = re.compile(r"\d\s*(?:m?eV|eV\s*/\s*atom|μ\s?B|µ\s?B|mu_?B|\\mu_?B)", re.I)


def rule_a(text):
    sents = re.split(r"(?<=[.;])\s+|\n\s*\n", text)
    hit = any(PROP.search(s) and NUM.search(s) for s in sents)
    n = len(formulas(text))
    return hit and n >= 3, {"property_sentence": hit, "formulas": n}


def oa_get(params):
    for _ in range(4):
        r = requests.get(OA, params=params, timeout=60, headers=corpus.UA)
        if r.status_code == 200: return r.json()
        time.sleep(5)
    raise RuntimeError(r.text[:200])


def citing(ids):
    """Works on arXiv, to 2024-12-31, that reference any of `ids` (OpenAlex ids)."""
    out = {}
    for i in range(0, len(ids), 40):
        page = 1
        while True:
            d = oa_get({"filter": f"referenced_works:{'|'.join(ids[i:i+40])},locations.source.id:{ARXIV_SRC},"
                                  "to_publication_date:2024-12-31", "per-page": 200, "page": page,
                        "select": "id,title,publication_date,locations,referenced_works"})
            for w in d["results"]:
                ax = next((re.search(r"arxiv\.org/abs/(.+)$", l["landing_page_url"]).group(1) for l in w["locations"]
                           if l.get("landing_page_url") and "arxiv.org/abs/" in l["landing_page_url"]), None)
                if ax:
                    ax = re.sub(r"v\d+$", "", ax)
                    out[w["id"].rsplit("/", 1)[1]] = {"arxiv": ax, "title": w["title"], "date": w["publication_date"],
                                                      "refs": [r.rsplit("/", 1)[1] for r in w["referenced_works"]]}
            if page * 200 >= d["meta"]["count"]: break
            page += 1
    return out


def categories(arxiv_ids):
    """Categories of many papers per request (arXiv API), to skip other fields before the slower
    per-paper licence lookup. Returns {id: [categories]} for the ids the API knows."""
    out = {}
    for i in range(0, len(arxiv_ids), 100):
        chunk = arxiv_ids[i:i + 100]
        root = ET.fromstring(corpus.get("https://export.arxiv.org/api/query", params={
            "id_list": ",".join(chunk), "max_results": len(chunk)}).content)
        A = "{http://www.w3.org/2005/Atom}"
        for e in root.iterfind(A + "entry"):
            aid = re.sub(r"v\d+$", "", e.findtext(A + "id").split("/abs/", 1)[1])
            out[aid] = [c.get("term") for c in e.iterfind(A + "category")]
    return out


def oai_record(ax):
    root = ET.fromstring(corpus.get(corpus.OAI, params={"verb": "GetRecord", "metadataPrefix": "arXiv",
                                                         "identifier": f"oai:arXiv.org:{ax}"}).content)
    m = root.find(".//a:arXiv", corpus.NS)
    if m is None: return None
    g = lambda t: (m.findtext(f"a:{t}", "", corpus.NS) or "").strip()
    return {"categories": g("categories").split(), "created": g("created"), "license": g("license")}


def main(work, n=300):
    work = Path(work); (work / "papers").mkdir(exist_ok=True)
    sp = work / "state.json"
    state = json.loads(sp.read_text()) if sp.exists() else {"tried": {}, "selected": []}
    seeds = [r["openalex"] for r in json.loads((work / "sources.json").read_text()) if not r.get("failed")]
    save = lambda: sp.write_text(json.dumps(state, indent=1) + "\n")
    while len(state["selected"]) < n:
        inset = set(seeds) | {s["openalex"] for s in state["selected"]}
        depth = {i: 0 for i in seeds} | {s["openalex"]: s["layer"] for s in state["selected"]}
        cands = {k: v for k, v in citing(sorted(inset)).items() if k not in state["tried"] and k not in inset}
        if not cands:
            print("graph ran out", flush=True); state["ran_out"] = True; break
        cats = categories(sorted({c["arxiv"] for c in cands.values()}))
        for k in [k for k, c in cands.items() if c["arxiv"] in cats and corpus.CAT not in cats[c["arxiv"]]]:
            state["tried"][k] = "not cond-mat.mtrl-sci"; del cands[k]
        save()
        for c in cands.values():
            c["depth"] = 1 + min(depth[r] for r in c["refs"] if r in depth)
        order = sorted(cands.items(), key=lambda kv: (kv[1]["depth"], -len(set(kv[1]["refs"]) & inset),
                                                     kv[1]["date"], kv[0]))
        print(f"{len(order)} candidates, {len(state['selected'])} selected", flush=True)
        target = len(state["selected"]) + 25
        for k, c in order:
            if len(state["selected"]) >= min(n, target): break
            layer = c["depth"]
            why = None
            try:
                rec = oai_record(c["arxiv"])
                if rec is None: why = "no OAI record"
                elif corpus.CAT not in rec["categories"]: why = "not cond-mat.mtrl-sci"
                elif rec["created"] >= corpus.CUTOFF: why = "created after cutoff"
                elif not rec["license"].startswith("http://creativecommons.org/"): why = "no Creative Commons licence"
                else:
                    txt = corpus.pdf_text(c["arxiv"])
                    ok, info = rule_a(txt)
                    if len(txt) < 5000: why = "text too short"
                    elif not ok: why = f"rule (a) fails {info}"
                    else:
                        cited = sorted(set(c["refs"]) & inset)
                        (work / "papers" / f"{c['arxiv'].replace('/', '_')}.txt").write_text(txt)
                        state["selected"].append({"openalex": k, "arxiv": c["arxiv"], "title": c["title"],
                                                  "date": c["date"], "created": rec["created"], "license": rec["license"],
                                                  "layer": layer, "cites_in_set_when_selected": cited, "refs": c["refs"],
                                                  "chars": len(txt), **info})
                        print(len(state["selected"]), c["arxiv"], flush=True)
            except Exception as e:
                why = f"error {type(e).__name__}"
            state["tried"][k] = why or "selected"
            if len(state["tried"]) % 10 == 0: save()
        save()
    save()
    (work / "selected.json").write_text(json.dumps(state["selected"], indent=1) + "\n")
    print("done", len(state["selected"]), flush=True)


if __name__ == "__main__":
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 300)

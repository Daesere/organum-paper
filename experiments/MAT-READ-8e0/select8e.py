"""MAT-READ-8e0 follow-up: draw from more papers. Walk the committed reading order (MAT-READ-0/order.json) past the papers that have a
module in the frozen library (their records would leak); fetch each paper's text from arXiv; Haiku copies the abstract sentences, tags the
findings and says if the paper is a review; code checks the sentences against the text. The first 3 research papers with >= 3 findings are
taken, 3 claims drawn from each (seed 8501). Run with the venv that has pypdf:
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub ~/organum-data/mat-read-0/v/bin/python -u select8e.py"""
import json, random, re, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "MAT-READ-0")]
import corpus, lib8e
from organum_harness import llm

SEED, PAPERS, PER = 8501, 3, 3
SYS = "You copy and label the sentences of a paper's abstract."
TASK = """The text above is the start of a paper, extracted from its PDF. Copy the sentences of its abstract, verbatim and in order (join words split by a line break). Tag each: true if it states a finding of the paper (a result, a comparison, or a quantity it reports), false if it is background, method, motivation or an outline. A sentence that both says what is proposed and reports how it performs is a finding. Also say whether the paper is a review or perspective (it surveys work and reports no results of its own).
Reply with one ```json block: {"review": true|false, "sentences": [{"text": "...", "finding": true|false, "why": "<at most 8 words>"}]}."""

squash = lambda s: re.sub(r"[^a-z0-9]", "", s.lower())


def main():
    order = json.loads((HERE.parent / "MAT-READ-0/order.json").read_text())
    frozen = {e["module"][1:].replace("_", ".") for e in json.loads((Path.home() / "organum-data/mat-read-1d/frozen/order.json").read_text()) if e["module"].startswith("P")}
    td = lib8e.OUT / "text"; td.mkdir(exist_ok=True)
    rng, log = random.Random(SEED), {"seed": SEED, "papers": {}, "skipped": []}
    for p in order:
        if len(log["papers"]) == PAPERS: break
        if p["kind"] == "source": continue
        key = p["key"]
        if key in frozen: continue
        f = td / f"{key}.txt"
        if not f.exists(): f.write_text(corpus.pdf_text(key))
        text = f.read_text()
        j = lib8e.call("C", key, llm.HAIKU, SYS, None, f"<paper_start>\n{text[:7000]}\n</paper_start>\n\n{TASK}")
        r = llm.parse_json(j["result"])
        s = [x["text"] for x in r["sentences"]]
        cand = [i + 1 for i, x in enumerate(r["sentences"]) if x["finding"]]
        missing = [i + 1 for i, t in enumerate(s) if squash(t) not in squash(text)]
        rec = {"rank": p["rank"], "title": p["title"], "review": r["review"], "candidates": cand, "not_verbatim": missing}
        if r["review"] or len(cand) < PER:
            log["skipped"].append({"key": key, **rec}); print("skip", key, rec); continue
        drawn = sorted(rng.sample(cand, PER))
        log["papers"][key] = {**rec, "sentences": s, "tags": r["sentences"], "drawn": drawn, "chars": len(text)}
        print(key, rec, "drawn", drawn, "chars", len(text))
        for n in drawn: print("    ", n, s[n - 1])
    (lib8e.OUT / "claims2.json").write_text(json.dumps(log, indent=1, ensure_ascii=False))

main()

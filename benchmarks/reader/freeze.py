"""Fix each paper's claims before any read: run the tagger once, keep claim sentences found
verbatim in the abstract, draw --n-claims (default 1) by seed, and write the list back with those
claims. "claims_all" keeps every claim sentence found (the full read formalises all of them; the
frozen "claims" are the ones scored).

  python3 freeze.py --papers ../test-drawn.json --out ../test.json --route sub|api [--seed 0] [--n-claims 2]

A paper whose abstract gives no claim keeps "claims": [] and is counted, not read. With --n-papers N
(the real run) such a paper is instead skipped and replaced by the next paper of the draw: the papers
are tagged in drawn order until N have a claim, those N are written, the skipped ones are listed under
"skipped_no_claim" with their count, and a draw with fewer than N is refused. The tagger's
replies are kept under ~/organum-data/reader/freeze/<sha256 of the input list>/.
"""
import argparse
import hashlib
import json
import random
from pathlib import Path

import llm

HERE = Path(__file__).resolve().parent


def take(papers, claims_of, n):
    """The replacement rule: (the first n papers in drawn order with at least one claim, each with its claims;
    the ids skipped before the n-th). claims_of(paper) is asked in drawn order and not past the n-th."""
    kept, skipped = [], []
    for p in papers:
        if len(kept) == n:
            break
        claims = claims_of(p)
        if claims:
            kept.append((p, claims))
        else:
            skipped.append(p["id"])
    if len(kept) < n:
        raise ValueError(f"only {len(kept)} of {len(papers)} drawn papers have a claim, {n} needed: draw more")
    return kept, skipped


def freeze(p, claims, seed, n_claims):
    """Fix a paper's claims by seed: all of them if fewer than n_claims are listed."""
    if n_claims == 1:       # as before: the same draw as the single-claim runs
        p["claims"] = [random.Random(f"{seed}:{p['id']}").choice(claims)] if claims else []
    else:
        picked = random.Random(f"{seed}:{p['id']}").sample(range(len(claims)), min(n_claims, len(claims)))
        p["claims"] = [claims[i] for i in sorted(picked)]
    p["claims_all"] = claims
    p["claims_listed"] = len(claims)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--papers", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--route", choices=["sub", "api"], required=True)
    ap.add_argument("--model", default="claude-sonnet-5-5")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--seed", type=int, default=0)
    ap.add_argument("--n-claims", type=int, default=1, help="claims frozen per paper (all of them if fewer are listed)")
    ap.add_argument("--n-papers", type=int, help="take the first N papers with a claim; skip and replace the others")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader" / "freeze"))
    a = ap.parse_args()
    raw = Path(a.papers).read_bytes()
    spec = json.loads(raw)
    prompt = (HERE / "tagger.md").read_text()
    keep = Path(a.data) / hashlib.sha256(raw).hexdigest()[:16]
    keep.mkdir(parents=True, exist_ok=True)
    client = llm.LLM(a.route, effort=a.effort)
    def claims_of(p):
        f = keep / f"{p['id']}.json"
        if not f.exists():
            text, usage = client.call(a.model, prompt, [{"role": "user", "content": "## Abstract\n\n" + p["abstract"]}])
            f.write_text(json.dumps({"text": text, "usage": usage}))
        try:
            claims = llm.parse_json(json.loads(f.read_text())["text"])["claims"]
        except (ValueError, KeyError, TypeError):
            claims = []
        flat = " ".join(p["abstract"].split())
        return [c for c in claims if isinstance(c, str) and " ".join(c.split()) in flat]

    drawn = len(spec["papers"])
    if a.n_papers:
        try:
            kept, skipped = take(spec["papers"], claims_of, a.n_papers)
        except ValueError as e:
            raise SystemExit(str(e))
        spec["skipped_no_claim"], spec["skipped_no_claim_count"] = skipped, len(skipped)
    else:
        kept = [(p, claims_of(p)) for p in spec["papers"]]
    for p, claims in kept:
        freeze(p, claims, a.seed, a.n_claims)
    spec["papers"] = [p for p, _ in kept]
    spec["claims_frozen"] = {"tagger_model": a.model, "tagger_prompt": hashlib.sha256(prompt.encode()).hexdigest(),
                             "seed": a.seed, "route": a.route, "n_claims": a.n_claims,
                             "n_papers": a.n_papers, "n_drawn": drawn}
    json.dump(spec, open(a.out, "w"), indent=1, ensure_ascii=False)
    print(f"{sum(bool(p['claims']) for p in spec['papers'])} of {len(spec['papers'])} papers have a claim, "
          f"{len(spec.get('skipped_no_claim', []))} skipped for none -> {a.out}")


if __name__ == "__main__":
    main()

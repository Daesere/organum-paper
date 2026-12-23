"""Draw the Fig. 1b audit sample (protocol.md) and write the set folder for the offline audit page.

  python3 build.py --run ~/organum-data/reader/fig1b        writes set/ (set.json, items.json, examples.json)
  python3 ../audit-fig1/offline.py ...                      then makes the one-file page from set/ (see README.md)

Verdicts are read only to decide acceptance, which is the pipeline's, not the auditor's. Nothing written or printed
says whether an item is accepted. The items use the Fig. 1 audit's item() (../audit-fig1/build.py), so the page is the same.
"""
import argparse
import hashlib
import importlib.util
import json
import random
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
BENCH = HERE.parent
SEED = "20261227"
N_ACCEPTED, N_REJECTED, N_SECOND = 25, 8, 15
SET_ID = "fig1b-audit-20261227"


def fig1_build():
    f = BENCH / "audit-fig1" / "build.py"
    if not f.exists():
        sys.exit("needs ../audit-fig1/build.py (the Fig. 1 audit, PR 22)")
    spec = importlib.util.spec_from_file_location("fig1_audit_build", f)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def load(f):
    return json.loads(f.read_text())


def norm(s):
    return " ".join(str(s).split())


def papers_file(run):
    m = load(run / "manifest.json")
    return (run / m["sessions"][-1]["papers_file"]).resolve()


def protocol_ok(lock=BENCH / "frozen-1b.json"):
    """The protocol is the one the lock fixed before the run."""
    want = load(lock).get("audit_protocol_sha256") if lock.exists() else None
    have = hashlib.sha256((HERE / "protocol.md").read_bytes()).hexdigest()
    if want != have:
        sys.exit(f"protocol.md ({have[:12]}) is not the one in frozen-1b.json ({str(want)[:12]})")


def claims(run):
    """Every scored claim of the run, in drawn order: {paper, pos, claim, entry, result, test, gate, headline, outcome}."""
    test = {p["id"]: p for p in load(papers_file(run))["papers"]}
    out = []
    for pid, p in test.items():
        d = run / "papers" / pid
        if not (d / "result.json").exists():
            continue
        r = load(d / "result.json")
        js = {}
        for who, name in (("gate", "judge.json"), ("headline", "judge-headline.json")):
            js[who] = {norm(c["claim"]): c for c in load(d / name)["claims"]} if (d / name).exists() else {}
        cmap = {norm(e["claim"]): e for e in r.get("claim_map") or []}
        compiled = r["status"] == "full" and (d / f"{r['key']}.lean").exists()
        for pos, c in enumerate(p["claims"]):
            x = {"paper": pid, "pos": pos, "claim": c, "entry": cmap.get(norm(c)), "result": r, "test": p, "run": run,
                 "gate": js["gate"].get(norm(c)), "headline": js["headline"].get(norm(c))}
            x["outcome"] = outcome(x, compiled)
            out.append(x)
    return out


def outcome(x, compiled):
    """The pipeline's decision on a scored claim: accepted, or why not."""
    r, e = x["result"], x["entry"]
    if r["status"] == "refused":
        return "refused"
    if not compiled:
        return "did not compile"
    if e is None:
        return "not mapped"
    g, h = (bool(j and j.get("verdict") and j.get("passes")) for j in (x["gate"], x["headline"]))
    if not e.get("theorem"):
        return "not stated, both pass" if g and h else "not stated, rejected"
    if not (x["gate"] and x["headline"] and x["gate"].get("verdict") and x["headline"].get("verdict")):
        return "no verdict"
    if g and h:
        return "accepted"
    return "rejected by both" if not (g or h) else "rejected by gate" if not g else "rejected by headline"


def draw(cs):
    by_paper = {}
    for x in cs:
        by_paper.setdefault(x["paper"], []).append(x)
    acc = {p: [x for x in xs if x["outcome"] == "accepted"] for p, xs in by_paper.items()}
    acc = {p: random.Random(f"{SEED}:{p}").choice(v) for p, v in sorted(acc.items()) if v}
    keys = sorted(acc)
    took = random.Random(f"{SEED}:accepted").sample(keys, min(N_ACCEPTED, len(keys)))
    rej = {p: [x for x in xs if x["outcome"].startswith("rejected by")] for p, xs in by_paper.items() if p not in took}
    rej = {p: random.Random(f"{SEED}:{p}:rejected").choice(v) for p, v in sorted(rej.items()) if v}
    rkeys = sorted(rej)
    rtook = random.Random(f"{SEED}:rejected").sample(rkeys, min(N_REJECTED, len(rkeys)))
    items = sorted([acc[p] for p in took] + [rej[p] for p in rtook], key=lambda x: (x["paper"], x["pos"]))
    random.Random(f"{SEED}:order").shuffle(items)
    return items


def second(items):
    keys = sorted(f"{x['paper']}:{x['pos']}" for x in items)
    return sorted(random.Random(f"{SEED}:second").sample(keys, min(N_SECOND, len(keys))))


ARXIV = re.compile(r"(?<![A-Za-z0-9])arXiv_\d{4}_\d{4,5}(?!\d)")


def scrub(item, own):
    """Other papers' ids say that their files joined the library: shown as "library", as in the Fig. 1 audit."""
    txt = json.dumps(item, ensure_ascii=False)
    txt = ARXIV.sub(lambda m: m[0] if m[0] == own else "library", txt)
    return json.loads(txt)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("--out", default=str(HERE / "set"))
    ap.add_argument("--lock", default=str(BENCH / "frozen-1b.json"), help="the lock that fixed protocol.md")
    ap.add_argument("--no-lock-check", action="store_true", help="dev runs only")
    a = ap.parse_args()
    run = Path(a.run).expanduser()
    real = load(run / "manifest.json")["setup"].get("real")
    if real or not a.no_lock_check:
        protocol_ok(Path(a.lock).expanduser())
    b = fig1_build()
    b.RUN = run                         # item() and its helpers read this run
    items = []
    for n, x in enumerate(draw(claims(run)), 1):
        i = b.item(x, {})
        items.append(scrub({"n": n, **i}, x["result"]["key"]))
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    (out / "set.json").write_text(json.dumps({"id": SET_ID if real else SET_ID + "-dev", "title": "Fig. 1b audit"}, indent=1) + "\n")
    b.write(out / "items.json", items)
    ex = BENCH / "audit-fig1" / "set" / "examples.json"
    if ex.exists():
        (out / "examples.json").write_text(ex.read_text())
    # the worked examples' theorem readings, from the Fig. 1 audit; parts_todo.py lists what the items still need
    readings = load(BENCH / "audit-fig1" / "set" / "parts.json") if (BENCH / "audit-fig1" / "set" / "parts.json").exists() else {}
    shown = {e["key"] for e in json.loads(ex.read_text())} if ex.exists() else set()
    for f in (out, Path(str(out) + "-second")):
        f.mkdir(parents=True, exist_ok=True)
        old = load(f / "parts.json") if (f / "parts.json").exists() else {}
        (f / "parts.json").write_text(json.dumps({**{k: v for k, v in readings.items() if k in shown}, **old}, indent=1, ensure_ascii=False) + "\n")
    keys = second(draw(claims(run)))
    (out / "second.json").write_text(json.dumps({"keys": keys}, indent=1) + "\n")
    # the second auditor's set: the same items, numbered again, under its own id so answers never mix
    two = Path(str(out) + "-second")
    two.mkdir(parents=True, exist_ok=True)
    (two / "set.json").write_text(json.dumps({"id": (SET_ID if real else SET_ID + "-dev") + "-second",
                                              "title": "Fig. 1b audit (second auditor)"}, indent=1) + "\n")
    b.write(two / "items.json", [{**i, "n": n} for n, i in enumerate((i for i in items if i["key"] in keys), 1)])
    if ex.exists():
        (two / "examples.json").write_text(ex.read_text())
    print(f"{len(items)} items -> {out}; {len(keys)} for the second auditor -> {two}")


if __name__ == "__main__":
    main()

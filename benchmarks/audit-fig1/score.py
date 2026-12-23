"""Score the author audit of Fig. 1, as fixed in protocol.md ("Analysis").

  python3 score.py answers.json            prints the report and writes report.md
  python3 score.py answers.json --out F    writes it to F

answers.json is what the audit page exports: {"answers": {"<paper>:<pos>": {"verdict": "faithful" | "not faithful" |
"cant tell", "reasons": [...], "obstacle": ..., "note": ..., "seen": bool}}}.
Do not run this before every answer is in: it opens the judges' verdicts.
"""
import argparse
import collections
import json
from math import comb
from pathlib import Path

import build

HERE = Path(__file__).resolve().parent
VERDICTS = ("faithful", "not faithful", "cant tell")
DISAGREE = ("gate only", "headline only")
AGREE = ("both pass", "neither passes")


def hyper_interval(k, n, N, alpha):
    """Every K (faithful claims among N) that a two-sided exact test at `alpha` does not reject, seeing k of n: (min, max)."""
    if n == 0:
        return 0, N
    p = lambda K, x: comb(K, x) * comb(N - K, n - x) / comb(N, n)
    keep = [K for K in range(k, N - (n - k) + 1)
            if sum(p(K, x) for x in range(k, n + 1)) > alpha / 2 and sum(p(K, x) for x in range(k + 1)) > alpha / 2]
    return min(keep), max(keep)


def scoped_pass(claim, records):
    """The judge's own verdict, counting only the records the author checked."""
    v = claim["verdict"]
    mine = [r for r in v["records"] if r["name"].split(".")[-1] in records]
    return build_pass({**v, "records": mine})


def build_pass(v):              # reader/judge.py `passes`, on a verdict that exists
    return (all(r["faithful"] is True for r in v["records"]) and v["theorem"]["faithful"] is True
            and all(m["faithful"] is True for m in v.get("not_stated_marks") or []) and not v.get("outside_records"))


def rows_for(answers):
    """One row per audited claim, and the size of every stratum."""
    claims = build.judged()
    sizes = collections.Counter(build.stratum(x) for x in claims)
    per_paper = collections.Counter(x["paper"] for x in claims)
    rows = []
    for x in build.draw(claims):
        key = f"{x['paper']}:{x['pos']}"
        a = answers.get(key) or {}
        if a.get("verdict") not in VERDICTS + (None,):
            raise SystemExit(f"{key}: unknown verdict {a['verdict']!r}")
        records = {d["name"] for d in build.lean_for(x)[1] if build.is_record(d)}
        rows.append({"key": key, "stratum": build.stratum(x), "answer": a.get("verdict"), "a": a, "claims_in_paper": per_paper[x["paper"]],
                     "gate": x["gate"]["passes"], "headline": x["headline"]["passes"],
                     "gate_scoped": scoped_pass(x["gate"], records), "headline_scoped": scoped_pass(x["headline"], records)})
    unknown = set(answers) - {r["key"] for r in rows}
    if unknown:
        raise SystemExit(f"answers for claims that are not in the set: {sorted(unknown)[:3]}")
    return rows, sizes, len(per_paper)


def estimate(rows, sizes, papers):
    """The author rate over all frozen claims: {"low", "high"} (can't tell as not faithful, as faithful), and the interval."""
    total = sum(sizes.values())
    out = {}
    for reading, yes in (("low", ("faithful",)), ("high", ("faithful", "cant tell"))):
        count = paper = 0.0
        ends = [0, 0]
        for s in DISAGREE + AGREE:
            rs = [r for r in rows if r["stratum"] == s]
            if s in DISAGREE:                              # all taken: an unanswered one counts as can't tell
                rs = [{**r, "answer": r["answer"] or "cant tell"} for r in rs]
            else:
                rs = [r for r in rs if r["answer"]]
            hits = [r for r in rs if r["answer"] in yes]
            if s in AGREE and not rs:                      # nothing answered: its full range
                full = 0 if reading == "low" else sizes[s]
                count += full
                paper = None
                ends = [ends[0], ends[1] + sizes[s]]
                continue
            w = sizes[s] / len(rs)
            count += w * len(hits)
            if paper is not None:
                paper += sum(w / r["claims_in_paper"] for r in hits)
            lo, hi = (len(hits),) * 2 if s in DISAGREE else hyper_interval(len(hits), len(rs), sizes[s], 0.025)
            ends = [ends[0] + lo, ends[1] + hi]
        out[reading] = {"rate": count / total, "paper_scale": None if paper is None else paper / papers, "ends": [e / total for e in ends]}
    out["interval"] = [out["low"]["ends"][0], out["high"]["ends"][1]]
    return out


def against_author(rows, sizes, passes):
    """Weighted estimates of a judge (or rule) against the author, over the judged claims the author decided."""
    n = collections.defaultdict(float)
    for s in DISAGREE + AGREE:
        rs = [r for r in rows if r["stratum"] == s and r["answer"]]
        for r in rs:
            if r["answer"] != "cant tell":
                n[(bool(passes(r)), r["answer"] == "faithful")] += sizes[s] / len(rs)
    tot = sum(n.values())
    share = lambda a, b: a / b if b else None
    return {"agree": share(n[1, 1] + n[0, 0], tot), "passed_unfaithful": share(n[1, 0], n[1, 0] + n[1, 1]),
            "failed_faithful": share(n[0, 1], n[0, 1] + n[0, 0])}


def sides(rows, gate="gate", headline="headline"):
    """Of the claims on which the two verdicts differ: with the gate judge, with the headline judge, can't tell or unanswered."""
    c = collections.Counter()
    for r in rows:
        if r[gate] == r[headline]:
            continue
        if r["answer"] in (None, "cant tell"):
            c["cant tell"] += 1
        else:
            c["gate" if (r["answer"] == "faithful") == r[gate] else "headline"] += 1
    return c


def pct(x):
    return "no estimate" if x is None else f"{x:.3f}"


def report(rows, sizes, papers):
    done = sum(bool(r["answer"]) for r in rows)
    dis = [r for r in rows if r["stratum"] in DISAGREE]
    e = estimate(rows, sizes, papers)
    out = ["# Author audit of Fig. 1: result", "",
           "Post hoc; not part of the pre-registration. Audited by the paper's author, who is not an expert in most of the fields "
           "and is not independent. The locked primary result (0.246, 95% interval 0.069 to 0.423) is unchanged.", ""]
    if done < len(rows):
        out += [f"**INCOMPLETE: {done} of {len(rows)} items answered.** Unanswered disagreements count as can't tell.", ""]
    out += [f"## 1. The {len(dis)} disagreements", "", "| | With the gate judge | With the headline judge | Can't tell |", "|---|---|---|---|"]
    for name, rs in ((f"All {len(dis)}", dis), *((f"{ {'gate only': 'Gate judge passed', 'headline only': 'Headline judge passed'}[s] } ({sizes[s]})",
                                                  [r for r in dis if r["stratum"] == s]) for s in DISAGREE)):
        c = sides(rs)
        out.append(f"| {name} | {c['gate']} | {c['headline']} | {c['cant tell']} |")
    out += ["", "## 2 and 3. Author rate over the 114 frozen claims" if sum(sizes.values()) == 114 else "## 2 and 3. Author rate", "",
            "| \"Can't tell\" counted as | Share of claims faithful | Mean paper score |", "|---|---|---|",
            f"| not faithful | {e['low']['rate']:.3f} | {pct(e['low']['paper_scale'])} |",
            f"| faithful | {e['high']['rate']:.3f} | {pct(e['high']['paper_scale'])} |", "",
            f"95% interval for the sampling of the agreements: {e['interval'][0]:.3f} to {e['interval'][1]:.3f}. It covers what the author would have "
            "answered on every judged claim, not the author's own errors or other papers.", "",
            "| Stratum | Claims | Answered | Faithful | Not faithful | Can't tell |", "|---|---|---|---|---|---|"]
    for s in DISAGREE + AGREE:
        c = collections.Counter(r["answer"] for r in rows if r["stratum"] == s)
        out.append(f"| {s} | {sizes[s]} | {sum(v for k, v in c.items() if k)} | {c['faithful']} | {c['not faithful']} | {c['cant tell']} |")
    out += [f"| no file | {sizes['no file']} | not audited | 0 | {sizes['no file']} | 0 |", "",
            "## 4. Each judge against the author (weighted; can't tell left out)", "",
            "| | Agrees with the author | Of claims it passed, unfaithful | Of claims it failed, faithful |", "|---|---|---|---|"]
    for name, f in (("Gate judge", lambda r: r["gate"]), ("Headline judge", lambda r: r["headline"]),
                    ("Both must pass (the locked rule)", lambda r: r["gate"] and r["headline"])):
        g = against_author(rows, sizes, f)
        out.append(f"| {name} | {pct(g['agree'])} | {pct(g['passed_unfaithful'])} | {pct(g['failed_faithful'])} |")
    out += ["", "## 5. Effect of the narrower scope", ""]
    for who, name in (("gate", "Gate judge"), ("headline", "Headline judge")):
        failed = [r for r in rows if not r[who]]
        out.append(f"- {name}: of {len(failed)} audited claims it failed, {sum(r[who + '_scoped'] for r in failed)} failed only for records outside the theorem's own.")
    c = sides(rows, "gate_scoped", "headline_scoped")
    out += [f"- With both verdicts restricted to the records the author checked, the judges differ on {sum(c.values())} audited claims: the author sides with "
            f"the gate judge on {c['gate']}, with the headline judge on {c['headline']}, and can't tell on {c['cant tell']}.", "",
            "## 6. Reasons", ""]
    why = collections.Counter(w for r in rows if r["answer"] == "not faithful" for w in r["a"].get("reasons") or ["no reason given"])
    out += [f"- {w}: {k}" for w, k in why.most_common()] or ["- none"]
    obstacle = collections.Counter(r["a"].get("obstacle") or "not said" for r in rows if r["answer"] == "cant tell")
    out += [f"- Can't tell, because of {w}: {k}" for w, k in obstacle.most_common()]
    out += ["", f"The author had seen a verdict before on {sum(bool(r['a'].get('seen')) for r in rows)} of the {done} answered items."]
    return "\n".join(out) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("answers")
    ap.add_argument("--out", default=str(HERE / "report.md"))
    a = ap.parse_args()
    text = report(*rows_for(json.loads(Path(a.answers).read_text())["answers"]))
    Path(a.out).write_text(text)
    print(text)


if __name__ == "__main__":
    main()

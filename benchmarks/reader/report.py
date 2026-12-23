"""Summary of a run: outcomes, tries, cost, word reuse, judged faithfulness and plant scores.

  python3 report.py --run NAME [--plants DIR ...] [--headline headline]
                                      writes <run>/report.md and prints it
"""
import argparse
import collections
import json
from pathlib import Path

import bound
import judge

NOT_READ = ("outside frame", "unretrievable", "no claim", "tagger failed")     # "unretrievable": older runs


def load(f):
    return json.loads(f.read_text()) if f.exists() else None


def verdict_counts(rows, which):
    """(files judged, theorem faithful, all records faithful, passing, files with outside values)."""
    vs = [v for r in rows for v in verdicts(r[which])]
    thm = [bool(v["theorem"]["faithful"]) for v in vs]
    rec = [all(x["faithful"] for x in v["records"]) for v in vs]
    out = [bool(v.get("outside_records")) for v in vs]
    marks = [all(m["faithful"] is True for m in v.get("not_stated_marks") or []) for v in vs]
    return len(vs), sum(thm), sum(rec), sum(t and r and m and not o for t, r, m, o in zip(thm, rec, marks, out)), sum(out)


def verdicts(j):
    """The verdicts of a judge file: one for a single-claim read, one per frozen claim for a full read."""
    if not j:
        return []
    return [v for v in ([c.get("verdict") for c in j["claims"]] if "claims" in j else [j["verdict"]]) if v]


def complete(j):
    """A verdict on everything this judge had to rule on."""
    return bool(j) and len(verdicts(j)) == (len(j["claims"]) if "claims" in j else 1)


def both(gate, head):
    """The headline verdict: faithful only if both judges pass the read."""
    return bool(gate["passes"] and head["passes"]) if complete(gate) and complete(head) else None


def cell(r, which):
    j = r[which]
    if j and "claims" in j:
        return f"{sum(bool(c.get('passes')) for c in j['claims'])} of {len(j['claims'])} claims faithful"
    return "-" if not j else "no verdict" if not j["verdict"] else "faithful" if j["passes"] else "not faithful"


def frame_lines(data, last):
    """The draw's funnel by category (an arXiv draw) and what the claim rule removed, from the run's paper list."""
    f = (data / last.get("papers_file", "")).resolve() if last.get("papers_file") else None
    spec = load(f) if f and f.is_file() else None
    if not spec:
        return []
    out = []
    if spec.get("funnel"):
        cols = ["listed", "primary_elsewhere", "outside_window", "already_used", "withdrawn", "short_abstract",
                "no_latex", "unfetchable", "not_reached", "drawn"]
        out += [f"Draw: {spec.get('script')}, window {' to '.join(spec.get('window', []))}, seed {spec.get('seed')}.", "",
                "| Category | " + " | ".join(cols) + " |", "|---" * (len(cols) + 1) + "|"]
        for c, v in spec["funnel"].items():
            out.append(f"| {c} | " + " | ".join(str(v.get(k, 0)) for k in cols) + " |")
        out.append("")
    cf = spec.get("claims_frozen") or {}
    if cf.get("claim_rule"):
        out += [f"Claim rule {cf['claim_rule']}: {cf['claims_kept_by_rule']} of {cf['claims_listed']} listed claim sentences kept "
                f"over {cf['papers_tagged']} papers tagged; {cf['papers_with_none_kept']} papers had claims but none kept, "
                f"{cf['papers_with_none_listed']} had none listed; {spec.get('skipped_no_claim_count', 0)} papers skipped "
                f"and replaced for no scorable claim. Rule: {cf['claim_rule_text']}.", ""]
    return out


def served_lines(data):
    """Calls served by a model other than the one asked for (usage metadata only)."""
    asked = collections.Counter()
    other = []
    for f in sorted((data / "papers").glob("*/*.json")):
        try:
            j = json.loads(f.read_text())
        except ValueError:
            continue
        if isinstance(j, dict) and isinstance(j.get("usage"), dict) and j.get("model") and "served_model" in j["usage"]:
            s = j["usage"]["served_model"]
            s = sorted(s) if isinstance(s, list) else [s]
            asked[j["model"]] += 1
            if s != [j["model"]]:
                other.append(f"{f.parent.name}/{f.name}: asked {j['model']}, served {s}")
    if not asked:
        return []
    return [f"Calls with a recorded served model: {dict(asked)}; served by any other model too: {len(other)}."
            + ("".join(f"\n- {x}" for x in other)), ""]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    ap.add_argument("--plants", nargs="*", default=[], help="folders of plants judged by judge.py --plants")
    ap.add_argument("--headline", default="headline", help="the --name given to judge.py")
    a = ap.parse_args()
    data = Path(a.data) / a.run
    m = json.loads((data / "manifest.json").read_text())
    cfg, last = m["setup"], m["sessions"][-1]
    rows = []
    for d in sorted((data / "papers").iterdir()):
        if (d / "result.json").exists():
            r = json.loads((d / "result.json").read_text())
            r["gate"] = load(judge.gate_file(d))
            r["headline"] = load(d / f"judge-{a.headline}.json")
            r["compiled"] = (d / f"{r['key']}.lean").exists()
            rows.append(r)
    n = len(rows)
    status = collections.Counter(r["status"] for r in rows)
    compiled = [r for r in rows if r["compiled"]]
    theorem = [r for r in rows if r["status"] in ("proved", "negation proved")
               or any(e.get("theorem") for e in r.get("claim_map") or [])]      # a full read: any claim's theorem
    read = [r for r in rows if r["status"] not in NOT_READ]
    outside = sum(r["status"] in ("outside frame", "unretrievable") for r in rows) + m.get("unfetchable_at_draw", m.get("outside_frame_at_draw", 0))
    usd = sum(r["usd"] for r in rows)
    out = [f"# Reader run {a.run}", "",
           f"Model {cfg['model']} via {cfg['route']} ({last['client']}), effort {cfg['call_settings']['effort']}, "
           f"tagger {cfg['tagger_model']}, Organum {cfg['library_label']} at {cfg['library_commit'][:12]} "
           f"({cfg['toolchain']}), reader prompt {cfg['reader_prompt'][:12]}, tagger prompt {cfg['tagger_prompt'][:12]}, "
           f"code {cfg['code_sha256'][:12]} (commit {last['code_commit'][:12]}{', modified' if last['code_dirty'] else ''}), "
           f"claim seed {cfg['claim_seed']}, up to {cfg['tries']} tries. {'REAL RUN.' if cfg['real'] else 'Dev run.'} "
           f"Full setup: manifest.json.", "",
           "| Outcome | Papers |", "|---|---|"]
    out += [f"| {s} | {c} |" for s, c in status.most_common()]
    out += ["", f"Compiled: {len(compiled)} of {len(read)} papers read ({len(compiled) / max(1, len(read)):.0%}).",
            f"Has theorem: {len(theorem)} of {len(read)} papers read ({len(theorem) / max(1, len(read)):.0%}).",
            f"Unfetchable (no open full text by this method): {outside}. "
            f"Not read for no claim: {sum(r['status'] in ('no claim', 'tagger failed') for r in rows)}.",
            f"Tries of compiled files: {dict(sorted(collections.Counter(r['tries'] for r in compiled).items()))}.",
            f"Cost: ${usd:.2f} imputed at API list prices (${usd / max(1, len(read)):.2f} per paper read).", ""]
    out += frame_lines(data, last) + served_lines(data)
    if compiled:
        words = [r.get("kinds", {}).get("word", 0) for r in compiled]
        reused = [len(r.get("reused_words", [])) for r in compiled]
        recs = [r.get("kinds", {}).get("record", 0) for r in compiled]
        using = sum(1 for x in reused if x)
        out += [f"Per compiled file: {sum(recs) / len(compiled):.1f} records, {sum(words) / len(compiled):.1f} new words, "
                f"{sum(reused) / len(compiled):.1f} library words used (beyond Core).",
                f"Word reuse: {sum(reused)} library words used against {sum(words)} new words "
                f"({sum(reused) / max(1, sum(reused) + sum(words)):.0%} reused); {using} of {len(compiled)} files "
                f"use at least one library word.", ""]
        top = collections.Counter(w for r in compiled for w in r.get("reused_words", []))
        if top:
            out += ["Most used library words: " + ", ".join(f"`{w}` ({c})" for w, c in top.most_common(15)) + ".", ""]
    if cfg.get("grow"):
        joined = sum(1 for r in compiled if r.get("joined"))
        out += [f"Growth: {joined} of {len(compiled)} compiled files passed the judge and joined the library.", ""]
    combined = [both(r["gate"], r["headline"]) for r in read]
    alone = {w: sum(1 for r in read if complete(r[w]) and r[w]["passes"]) for w in ("gate", "headline")}
    out += [f"**Headline faithful (gate judge and headline judge both pass): {sum(c is True for c in combined)} of "
            f"{len(read)} reads**; beside it, each judge alone: gate judge {alone['gate']} of {len(read)}, "
            f"headline judge {alone['headline']} of {len(read)}. {sum(c is None for c in combined)} reads without both "
            f"verdicts (not counted faithful).", ""]
    if cfg.get("full"):
        per = bound.full_results(data, a.headline)
        first = bound.primary([k / c for _, k, c in per])
        ns, total = bound.not_stated(data)
        if per:
            out += [f"**Primary result (targets item 17): both-judges pass rate {first['pass_rate']:.3f}** over {first['papers']} "
                    f"papers (mean paper score; {sum(k for _, k, _ in per)} of {sum(c for _, _, c in per)} frozen claims), "
                    f"95% interval {first['interval_95'][0]:.3f} to {first['interval_95'][1]:.3f} (two-sided, fixed-n "
                    f"Azuma-Hoeffding). Each judge alone: gate {bound.alone(data, 'gate', a.headline):.3f}, headline "
                    f"{bound.alone(data, 'headline', a.headline):.3f}. \"Not stated\" answers: {ns} of {total} frozen claims "
                    f"({ns / max(1, total):.0%}). A paper's read is counted above only if all its frozen claims pass.", ""]
    for which, title in (("headline", "Headline judge"), ("gate", "Gate judge")):
        judged, thm, allrec, passing, outs = verdict_counts(read, which)
        if not judged:
            out += [f"{title}: no verdicts.", ""]
            continue
        js = [r[which] for r in read if r[which]]
        total = f"{judged} claim verdicts" if cfg.get("full") else f"{len(read)} reads"
        out += [f"{title} ({js[0]['model']}): {judged} judged; faithful {passing} of {total}, theorem (or 'not stated') faithful {thm}, "
                f"all records faithful {allrec}; {outs} files with paper values outside records. "
                f"Judge cost ${sum(j['usd'] for j in js):.2f}.", ""]
    for p in a.plants:
        c = load(Path(p) / "score-combined.json")
        if c:
            out += [f"Plants `{Path(p).name}`, both judges:", "",
                    "| Kind | Planted | Caught by gate | Caught by headline | Missed by both |", "|---|---|---|---|---|"]
            out += [f"| {k} | {v['planted']} | {v['gate']} | {v['headline']} | {v['missed_by_both']} |"
                    for k, v in c["by_kind"].items()]
            out += ["", f"{c['false_alarms']} false alarms (either judge) on {c['controls']} controls; "
                        f"{len(c['no_verdict'])} items without both verdicts.", ""]
        s = load(Path(p) / f"score-{a.headline}.json")
        if not s or "no_verdict" not in s:
            out += [f"Plants `{Path(p).name}`: not scored.", ""]
            continue
        kinds = ", ".join(f"{k} {c}/{t}" for k, (c, t) in s["by_kind"].items())
        out += [f"Plants `{Path(p).name}` ({s['model']}): {s['caught']} of {s['planted']} caught ({kinds}); "
                f"{s['false_alarms']} false alarms on {s['controls']} controls; "
                f"{len(s['no_verdict'])} without a verdict.", ""]
    for p in a.plants:
        if (Path(p) / "score-combined.json").exists():
            xs = bound.pass_sequence(data, a.headline)
            missed, judged = bound.plant_counts(Path(p))
            m = bound.primary(xs, missed, judged)
            b = bound.summary(xs, missed, judged, bound.claim_counts(data, a.headline))
            out += [f"**Plant miss rate (both judges), plants `{Path(p).name}`: {m['miss_rate']:.3f}** ({missed} of {judged} "
                    f"missed by both), exact one-sided 97.5% upper bound {m['m_hi']:.3f}.", "",
                    f"Secondary, corrected bound: (P_lo - m_hi)/(1 - m_hi) = {b['bound']:.3f}, with P_lo "
                    f"{b['P_lo_azuma_hoeffding']:.3f}. References, not registered: independent claims "
                    f"{b['bound_if_claims_independent']:.3f}; confidence sequence P_lo {b['P_lo_confidence_sequence_reference']:.3f}; "
                    f"stitched sub-Gaussian P_lo {b['P_lo_stitched_reference']:.3f}.", ""]
    out += ["| Paper | Outcome | Tries | $ | Gate | Headline judge | Claim |", "|---|---|---|---|---|---|---|"]
    for r in rows:
        claim = (r.get("claim") or (r.get("frozen") or [""])[0] or r.get("reason") or "").replace("|", "/")[:90]
        out.append(f"| {r['id']} | {r['status']} | {r.get('tries', '-')} | {r['usd']:.2f} | {cell(r, 'gate')} | "
                   f"{cell(r, 'headline')} | {claim} |")
    text = "\n".join(out) + "\n"
    (data / "report.md").write_text(text)
    print(text)


if __name__ == "__main__":
    main()

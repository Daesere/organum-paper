"""Summary of a run: outcomes, tries, cost, word reuse and (dev) judged faithfulness.

  python3 report.py --run NAME        writes <run>/report.md and prints it
"""
import argparse
import collections
import json
from pathlib import Path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True)
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    data = Path(a.data) / a.run
    m = json.loads((data / "manifest.json").read_text())
    cfg, last = m["setup"], m["sessions"][-1]
    rows = []
    for d in sorted((data / "papers").iterdir()):
        if (d / "result.json").exists():
            r = json.loads((d / "result.json").read_text())
            j = d / "judge.json"
            r["judge"] = json.loads(j.read_text()) if j.exists() else None
            rows.append(r)
    n = len(rows)
    status = collections.Counter(r["status"] for r in rows)
    compiled = [r for r in rows if r["status"] in ("proved", "negation proved")]
    read = [r for r in rows if r["status"] not in ("unretrievable", "no claim", "tagger failed")]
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
    out += ["", f"Compiled: {len(compiled)} of {len(read)} papers read ({len(compiled) / max(1, len(read)):.0%}); "
            f"{n - len(read)} not read (no text or no claim).",
            f"Tries of compiled files: {dict(sorted(collections.Counter(r['tries'] for r in compiled).items()))}.",
            f"Cost: ${usd:.2f} imputed at API list prices (${usd / max(1, len(read)):.2f} per paper read).", ""]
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
        out += [f"Growth: {joined} of {len(compiled)} compiled files passed the judge and joined the library "
                f"(the last read saw {compiled[-1].get('library', '?') if compiled else '?'}).", ""]
    judged = [r for r in compiled if r["judge"] and r["judge"]["verdict"]]
    if judged:
        thm = sum(bool(r["judge"]["verdict"]["theorem"]["faithful"]) for r in judged)
        allrec = sum(all(x["faithful"] for x in r["judge"]["verdict"]["records"]) for r in judged)
        both = sum(bool(r["judge"]["verdict"]["theorem"]["faithful"]) and not r["judge"]["verdict"].get("outside_records")
                   and all(x["faithful"] for x in r["judge"]["verdict"]["records"]) for r in judged)
        jusd = sum(r["judge"]["usd"] for r in judged)
        outside = sum(1 for r in judged if r["judge"]["verdict"].get("outside_records"))
        out += [f"Judged ({judged[0]['judge']['model']}; not the headline, which is the human audit): {len(judged)} files; theorem faithful {thm}, "
                f"all records faithful {allrec}, both {both}; {outside} files with paper values outside records. "
                f"Judge cost ${jusd:.2f}.", ""]
    out += ["| Paper | Outcome | Tries | $ | Claim |", "|---|---|---|---|---|"]
    for r in rows:
        claim = (r.get("claim") or r.get("reason") or "").replace("|", "/")[:90]
        out.append(f"| {r['id']} | {r['status']} | {r.get('tries', '-')} | {r['usd']:.2f} | {claim} |")
    text = "\n".join(out) + "\n"
    (data / "report.md").write_text(text)
    print(text)


if __name__ == "__main__":
    main()

"""Finds the records of fig2b/arms.jsonl whose adverse-event counts were read from the wrong participant
group, and writes the corrected values from the same posted source. No model is used.

    python real_corrections.py SNAPSHOT_DIR SAFETY_DIR OUT.json

The error: a trial often posts several adverse-event groups for one arm (treatment period, follow-up, second
course, patients who switched over). fig2b/tables.py matches groups to arms by title and keeps the LAST match,
so a small follow-up group can stand in for the randomised arm.

The correction rule: among the groups that match the arm and have patients at risk, drop those whose title
names a later or other phase (OTHER_PHASE), if any are left without it; of the rest, take the one whose number
at risk is nearest the number analysed for the outcome (the first listed on a tie).
"""
import glob, gzip, json, re, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "fig2b"))
from families import AE_ALIAS, NAMED_AES, norm  # noqa: E402
from tables import match, num, pages  # noqa: E402

OTHER_PHASE = re.compile(r"follow[- ]?up|\bFU\b|taper|extension|extended|second course|switch|cross-?over|rescue|\bOL\b|"
                         r"open[- ]label|pre-randomized|non-randomized|DC phase|lead-in|post[- ]treatment|pre-treatment|\bto\b", re.I)
ARMS = HERE.parent / "fig2b" / "arms.jsonl"


def labels(job):
    path, want = job
    studies = json.loads(gzip.decompress(Path(path).read_bytes()))["studies"]
    out = {}
    for s in studies:
        n = s["protocolSection"]["identificationModule"]["nctId"]
        if n in want:
            out[n] = [a["label"] for a in s["protocolSection"].get("armsInterventionsModule", {}).get("armGroups") or []]
    return out


def choose(groups, n):
    live = [g for g in groups if num(g.get("seriousNumAtRisk")) and num(g.get("seriousNumAffected")) is not None]
    main = [g for g in live if not OTHER_PHASE.search(g.get("title") or "")] or live
    return min(main, key=lambda g: abs(num(g["seriousNumAtRisk"]) - n)) if main and n else (main[0] if main else None)


def named(ae, gid):
    out = {}
    for e in ae.get("otherEvents") or []:
        t = (e.get("term") or "").lower().strip()
        t = AE_ALIAS.get(t, t)
        if t in NAMED_AES:
            for st in e.get("stats") or []:
                n, k = num(st.get("numAtRisk")), num(st.get("numAffected"))
                if st["groupId"] == gid and n and k is not None:
                    out[t] = max(out.get(t, 0), round(k / n, 6))
    return dict(sorted(out.items()))


def main(snap, safety_dir, out):
    rows = [json.loads(l) for l in open(ARMS)]
    want = {r["nct"] for r in rows}
    safety = {s["protocolSection"]["identificationModule"]["nctId"]: s for s in pages(safety_dir)}
    lab = {}
    with ProcessPoolExecutor(4) as ex:
        for d in ex.map(labels, [(f, want) for f in sorted(glob.glob(str(Path(snap) / "pages" / "*.gz")))]):
            lab.update(d)
    fixes = {}
    for r in rows:
        ae = safety.get(r["nct"], {}).get("resultsSection", {}).get("adverseEventsModule") or {}
        arms = {norm(x): x for x in lab[r["nct"]]}
        new, why = dict(r), {}
        for role, label, n, k in (("arm", r["arm"], r["n"], "sae"), ("comparator", r["comparator"], r["comparator_n"], "comparator_sae")):
            gs = [g for g in ae.get("eventGroups") or [] if match(g.get("title"), arms) == norm(label)]
            if len(gs) < 2:
                continue
            old, g = gs[-1], choose(gs, n)
            if g is None or g["id"] == old["id"]:
                continue
            a, b = int(num(g["seriousNumAffected"])), int(num(g["seriousNumAtRisk"]))
            new[k + "_counts"], new[k + "_rate"] = [a, b], a / b
            why[role] = {"analysed": n, "was_group": old["title"], "was": r[k + "_counts"], "now_group": g["title"], "now": [a, b]}
            if role == "arm":
                on, ok = num(g.get("otherNumAtRisk")), num(g.get("otherNumAffected"))
                new["other_ae_rate"] = ok / on if on and ok is not None else None
                new["named_aes"] = named(ae, g["id"])
        if why:
            fixes[f'{r["nct"]}|{r["arm"]}'] = {"why": why, "record": new}
    Path(out).write_text(json.dumps(fixes, indent=1))
    print(len(fixes), "records in", len({k.split("|")[0] for k in fixes}), "trials")


if __name__ == "__main__":
    main(*sys.argv[1:])

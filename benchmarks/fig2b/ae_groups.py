"""Corrected adverse-event fields for the Fig. 2(b) arm table (2026-12-23). tables.py and arms.jsonl are left
as they are (the locked complexity run used them); this writes a new table, arms-v2.jsonl.

    python ae_groups.py SNAP_DIR SAFETY_DIR arms.jsonl arms-v2.jsonl changes.json

The error in tables.py: a trial can post several adverse-event groups for one arm (treatment period,
follow-up, extension, second course, patients who switched over). tables.py matched groups to arms by title
and kept the LAST match, so a later or smaller group could stand in for the randomised arm. That changed
sae_counts / sae_rate, other_ae_rate, named_aes and deaths of the drug arm, and comparator_sae_counts /
comparator_sae_rate of the comparator. No other field uses event groups: outcome groups that match an arm
twice were already dropped.

The rule (one rule for every record, agreed with the corrections thread; theirs plus a tie-break):
 1. the candidates are the event groups whose title matches the arm (tables.match), leaving out a group whose title names a pool (POOLED: "All ...", "Any ...", "pooled", "total",
    "overall", "combined") when the arm's own label does not: such a group adds patients who joined the
    drug later (found in NCT00106535, "All Tocilizumab 8 mg/kg", 1,054 at risk for a 398-patient arm);
 2. drop those whose title names a later or other phase (OTHER_PHASE), if any candidates remain;
 3. take the one whose number at risk (for serious events, else other events; a group posting neither
    counts as farthest) is nearest the number analysed for the outcome;
 4. on a tie, the one whose title names a time (weeks.weeks) nearest the outcome's own time frame, a title
    with no time counting as farthest;
 5. then the first listed.
Every field above is then read from that one group. When no group matches, the fields stay unknown.
"""
import glob, gzip, json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from families import AE_ALIAS, NAMED_AES, norm  # noqa: E402
from tables import match, num, pages, weeks  # noqa: E402

OTHER_PHASE = re.compile(r"follow[- ]?up|\bFU\b|taper|extension|extended|second course|switch|cross-?over|rescue|\bOL\b|"
                         r"open[- ]label|pre-randomi[sz]ed|non-randomi[sz]ed|DC phase|lead-in|post[- ]treatment|"
                         r"pre-treatment|\bto\b", re.I)


def at_risk(g):
    """The group's number at risk: for serious events, else for other events (some groups post only those)."""
    return num(g.get("seriousNumAtRisk")) or num(g.get("otherNumAtRisk"))


POOLED = re.compile(r"\b(all|any|pooled|total|overall|combined)\b", re.I)


def choose(groups, n, wk, label=""):
    live = [g for g in groups if (POOLED.search(label) or not POOLED.search(g.get("title") or ""))]
    main = [g for g in live if not OTHER_PHASE.search(g.get("title") or "")] or live
    if not main:
        return None
    if not n or len(main) == 1:
        return main[0]
    def key(ix_g):
        i, g = ix_g
        gw = weeks(g.get("title") or "")
        return (abs(at_risk(g) - n) if at_risk(g) else float("inf"), abs(gw - wk) if (gw is not None and wk is not None) else float("inf"), i)
    return min(enumerate(main), key=key)[1]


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


def counts(g, key):
    n, k = num(g.get(key + "NumAtRisk")), num(g.get(key + "NumAffected"))
    return [int(k), int(n)] if n and k is not None else None


def rate(g, key):
    n, k = num(g.get(key + "NumAtRisk")), num(g.get(key + "NumAffected"))
    return k / n if n and k is not None else None


AE_FIELDS = ("sae_rate", "sae_counts", "other_ae_rate", "named_aes", "deaths", "comparator_sae_rate", "comparator_sae_counts")


def main(snap, safety_dir, arms_in, arms_out, changes_out):
    rows = [json.loads(l) for l in open(arms_in)]
    want = {r["nct"] for r in rows}
    safety = {s["protocolSection"]["identificationModule"]["nctId"]: s for s in pages(safety_dir)}
    lab = {}
    for s in pages(snap):
        n = s["protocolSection"]["identificationModule"]["nctId"]
        if n in want:
            lab[n] = [a["label"] for a in s["protocolSection"].get("armsInterventionsModule", {}).get("armGroups") or []]
    out, changes, single_far = [], {}, []
    for r in rows:
        ae = safety.get(r["nct"], {}).get("resultsSection", {}).get("adverseEventsModule") or {}
        arms = {norm(x): x for x in lab[r["nct"]]}
        new, why = dict(r), {}
        for role, label, n in (("arm", r["arm"], r["n"]), ("comparator", r["comparator"], r["comparator_n"])):
            gs = [g for g in ae.get("eventGroups") or [] if match(g.get("title"), arms) == norm(label)]
            g = choose(gs, n, r["weeks"], label)
            if g is None:
                if gs:   # only pooled groups: the arm's own events are not posted, so they are unknown
                    if role == "arm":
                        new.update(sae_rate=None, sae_counts=None, other_ae_rate=None, named_aes=None, deaths=None)
                    else:
                        new.update(comparator_sae_rate=None, comparator_sae_counts=None)
                    why[role] = {"groups": [x["title"] for x in gs], "chosen": None}
                continue
            if len(gs) == 1 and n and at_risk(g) and abs(at_risk(g) - n) > 0.2 * n:
                single_far.append({"record": f'{r["nct"]}|{r["arm"]}', "role": role, "analysed": n, "group": g["title"],
                                   "at_risk": at_risk(g)})
            if role == "arm":
                new.update(sae_rate=rate(g, "serious"), sae_counts=counts(g, "serious"), other_ae_rate=rate(g, "other"),
                           named_aes=named(ae, g["id"]), deaths=num(g.get("deathsNumAffected")))
            else:
                new.update(comparator_sae_rate=rate(g, "serious"), comparator_sae_counts=counts(g, "serious"))
            if len(gs) > 1:
                why[role] = {"groups": [x["title"] for x in gs], "chosen": g["title"]}
        diff = [f for f in AE_FIELDS if new[f] != r[f]]
        if diff:
            changes[f'{r["nct"]}|{r["arm"]}'] = {"fields": diff, "why": why,
                                                 "old": {f: r[f] for f in diff}, "new": {f: new[f] for f in diff}}
        out.append(new)
    with open(arms_out, "w") as f:
        for r in out:
            f.write(json.dumps(r) + "\n")
    Path(changes_out).write_text(json.dumps({"changed": changes, "single_group_far_from_analysed_n": single_far}, indent=1))
    print(len(changes), "records changed in", len({k.split("|")[0] for k in changes}), "trials;",
          len(single_far), "single-group matches more than 20% from the analysed n")


if __name__ == "__main__":
    main(*sys.argv[1:])

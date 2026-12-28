"""Real results tables for the fifth run, from ClinicalTrials.gov and arXiv.

    python sources.py registry OUT.jsonl.gz       the results of trials posted in 140 random three-day windows
    python sources.py papers OUT.jsonl            the tables of papers from ten arXiv categories
    python sources.py tables REGISTRY PAPERS OUT  sorts both into the shapes that kinds.py asks about

Only numbers and short titles are kept. No question is written here, and nothing is chosen by its answer.
"""
import collections, datetime, gzip, hashlib, html, json, lzma, random, re, sys, time, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

SEED = "fifth-2026-12-28"
CATEGORIES = ("cs.LG", "physics.ao-ph", "q-bio.QM", "eess.IV", "cond-mat.mtrl-sci", "physics.chem-ph", "cs.CL", "eess.SP", "stat.AP", "cs.CV")


def half(source):
    return "test" if int(hashlib.sha256(source.encode()).hexdigest(), 16) % 2 else "train"


def get(url):
    for wait in (3, 6, 12, 0):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "research-script"}), timeout=90) as r:
                return r.read().decode("utf8", "ignore")
        except OSError as e:
            error = e
            time.sleep(wait)
    raise error


def registry(out):
    def window(day):
        q = {"filter.advanced": f"AREA[ResultsFirstPostDate]RANGE[{day},{day + datetime.timedelta(days=2)}]", "pageSize": "60",
             "fields": "NCTId|OutcomeMeasuresModule|AdverseEventsModule|ParticipantFlowModule|Condition"}
        return json.loads(get("https://clinicaltrials.gov/api/v2/studies?" + urllib.parse.urlencode(q)))["studies"]
    days = [datetime.date(2010, 1, 4) + datetime.timedelta(days=3 * i) for i in range(2000)]
    random.Random(SEED).shuffle(days)
    with ThreadPoolExecutor(3) as pool, gzip.open(out, "wt") as f:
        for studies in pool.map(window, days[:140]):
            f.writelines(json.dumps(s) + "\n" for s in studies)


def clean(x):
    x = re.sub(r"<annotation(-xml)?.*?</annotation(-xml)?>", "", x, flags=re.S)
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", " ", x))).strip()


def papers(out):
    g, ids = random.Random(SEED), []
    for c in CATEGORIES:
        for month in ("2025-11", "2025-06", "2025-03"):
            page = get(f"https://arxiv.org/list/{c}/{month}?skip={g.choice([0, 50, 100])}&show=50")
            ids += [(c, i) for i in dict.fromkeys(re.findall(r"arXiv:(\d{4}\.\d{5})", page))][:50]
            time.sleep(3)
    g.shuffle(ids)
    with open(out, "w") as f:
        for i, c in {i: c for c, i in ids[:600]}.items():
            time.sleep(2.5)
            try:
                page = get("https://arxiv.org/html/" + i)
            except OSError:                          # not every paper has a web version
                continue
            T = []
            for fig in re.findall(r"<figure[^>]*ltx_table.*?</figure>", page, re.S):
                cap = re.search(r"<figcaption.*?</figcaption>", fig, re.S)
                for t in re.findall(r"<table[^>]*ltx_tabular.*?</table>", fig, re.S)[:2]:
                    rows = [[clean(c) for c in re.findall(r"<t[dh][^>]*>(.*?)</t[dh]>", r, re.S)] for r in re.findall(r"<tr.*?</tr>", t, re.S)]
                    if 4 <= len(rows) <= 30:
                        T.append({"caption": clean(cap[0])[:300] if cap else "", "rows": rows})
            f.write(json.dumps({"id": i, "cat": c, "tables": T}) + "\n")


NUMBER = re.compile(r"-?\d+(\.\d+)?")
number = lambda x: bool(NUMBER.fullmatch(str(x if x is not None else "").strip().replace("−", "-")))
decimals = lambda x: len(str(x).split(".")[1]) if "." in str(x) else 0
TIME = re.compile(r"(week|day|month|hour|year)s? ?(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?) ?-?(week|day|month|hour|year|min)", re.I)
HOURS = {"min": 1 / 60, "hour": 1, "day": 24, "week": 168, "month": 730, "year": 8766}
DOSE = re.compile(r"(\d+(?:\.\d+)?) ?(mg|mcg|µg|ug)\b(?!/)")
RATIO = re.compile(r"ratio", re.I)
short = lambda x: re.sub(r"\s+", " ", x).strip()[:110]


def scaled(rows):
    """Numbers as whole numbers, all with the same power of ten; None if they need more than three decimals."""
    d = max(decimals(x) for r in rows for x in r)
    return None if d > 3 else (d, [[round(float(str(x).replace("−", "-")) * 10 ** d) for x in r] for r in rows])


def of_trial(s, add):
    nct, R = s["protocolSection"]["identificationModule"]["nctId"], s.get("resultsSection", {})
    seen_p, started = [], {}
    P = R.get("participantFlowModule", {})
    for m in (P.get("periods") or [{}])[0].get("milestones", []):
        if m["type"] == "STARTED":
            name = {g["id"]: g.get("title") for g in P.get("groups", [])}
            started = {name.get(a["groupId"]): int(a["numSubjects"]) for a in m.get("achievements", []) if number(a.get("numSubjects"))}
    for o in R.get("outcomeMeasuresModule", {}).get("outcomeMeasures", []):
        groups, title = o.get("groups", []), short(o.get("title", ""))
        ids, names = [g["id"] for g in groups], [short(g.get("title", "")) for g in groups]
        n = {c["groupId"]: c["value"] for d in o.get("denoms", [])[:1] for c in d.get("counts", [])}
        rows = []
        for cl in o.get("classes", []):
            for cat in cl.get("categories", []):
                at = {m["groupId"]: m.get("value") for m in cat.get("measurements", [])}
                if all(number(at.get(i)) for i in ids):
                    rows.append((f'{cl.get("title", "")} {cat.get("title", "")}'.strip(), [at[i] for i in ids]))
        if not rows or not ids:
            continue
        N = [int(n[i]) for i in ids] if all(number(n.get(i)) for i in ids) else None
        kind, base = o.get("paramType") or "", {"id": nct, "title": title, "groups": names}
        first, people = rows[0][1], kind == "COUNT_OF_PARTICIPANTS"
        if people and N and len(rows) == 1 and len(ids) >= 2 and all(0 <= int(float(e)) <= k and k for e, k in zip(first, N)):
            E = [int(float(e)) for e in first]
            if any(E):
                add("counts", {**base, "rows": list(zip(E, N))})
            before = [started.get(g.get("title")) for g in groups[:2]]
            if any(E) and all(before) and all(b >= k for b, k in zip(before, N)) and before != N[:2]:
                add("missing", {**base, "rows": [(e, k, b) for e, k, b in zip(E, N, before)]})
        if "MEAN" in kind and "GEOMETRIC" not in kind and len(rows) >= 3 and len(ids) >= 2:
            when = [TIME.search(r[0]) for r in rows]
            t = [float(m[2] or m[3]) * HOURS[(m[1] or m[4]).lower()] if m else None for m in when]
            if None not in t and all(a < b for a, b in zip(t, t[1:])) and (v := scaled([r[1] for r in rows])):
                add("series", {**base, "unit": short(o.get("unitOfMeasure") or ""), "decimals": v[0], "times": [m[0] for m in when], "rows": v[1]})
        if len(rows) >= 3 and len(ids) >= 3 and kind != "COUNT_OF_PARTICIPANTS" and (v := scaled([r[1] for r in rows])):
            add("many", {**base, "names": [short(r[0]) for r in rows], "decimals": v[0], "rows": v[1]})
        if kind == "NUMBER" and N and len(rows) == 1 and re.search("percent", o.get("unitOfMeasure") or "", re.I) and max(map(decimals, first)) == 1 and all(0 <= float(x) <= 100 for x in first) and all(N):
            add("percent", {**base, "rows": [(round(10 * float(x)), k) for x, k in zip(first, N)]})
        dose = [DOSE.findall(x) for x in names]
        D = sorted({float(d[0][0]) * (1 if d[0][1] == "mg" else .001): i for i, d in enumerate(dose) if len(d) == 1}.items())
        if len(D) >= 3:
            shown = [f"{d:g}" for d, _ in D]
            if people and N and len(rows) == 1 and all(N):
                add("doses", {**base, "rows": [(int(round(1000 * d)), int(float(first[i])), N[i]) for d, i in D], "shown": shown})
            elif "MEAN" in kind and len(rows) == 1 and all(float(first[i]) > 0 for _, i in D) and (v := scaled([[first[i] for _, i in D]])):
                add("exposure", {**base, "rows": [(int(round(1000 * d)), x) for (d, _), x in zip(D, v[1][0])], "shown": shown})
        A = o.get("analyses", [])
        ci = [a for a in A if number(a.get("ciLowerLimit")) and number(a.get("ciUpperLimit")) and RATIO.search(a.get("paramType") or "")]
        ci = [(round(100 * float(a["ciLowerLimit"])), round(100 * float(a["ciUpperLimit"]))) for a in ci if .1 <= float(a["ciLowerLimit"]) < float(a["ciUpperLimit"]) <= 10]
        if len(ci) >= 3:
            add("ratios", {**base, "rows": ci})
        for a in A:
            p = str(a.get("pValue") or "").strip()
            if re.fullmatch(r"0?\.\d{2,4}", p):
                seen_p.append(round(10000 * float(p)))
    if len(seen_p) >= 5:
        add("pvalues", {"id": nct, "rows": seen_p})
    A = R.get("adverseEventsModule", {})
    G = [g.get("title", "") for g in A.get("eventGroups", [])]
    plain = [i for i, x in enumerate(G) if re.search(r"placebo|control", x, re.I)]
    treated = [i for i, x in enumerate(G) if not re.search(r"placebo|control|total|all", x, re.I)]
    if len(plain) == 1 and treated:
        i, j, rows = treated[0], plain[0], []
        for e in A.get("otherEvents", []):
            x = e.get("stats", [])
            if len(x) == len(G) and e.get("term") and all("numAffected" in x[k] and x[k].get("numAtRisk") for k in (i, j)):
                rows.append((short(e["term"]), x[i]["numAffected"], x[i]["numAtRisk"], x[j]["numAffected"], x[j]["numAtRisk"]))
        if len(rows) >= 4:
            add("side effects", {"id": nct, "groups": [short(G[i]), short(G[j])], "rows": rows})


LOWER = re.compile(r"↓|\b(n?mae|n?r?mse|mape|errors?|wer|cer|fid|loss|lpips|nll|time|latency|params|flops|rmsd|rmsf|brier|ece|crps)\b", re.I)
HIGHER = re.compile(r"↑|\b(acc|accuracy|f1|f1-score|auc|auroc|auprc|roc-auc|precision|recall|r2|psnr|ssim|m?iou|m?ap|bleu|dice|dsc|sensitivity|specificity|mcc|ndcg|rouge-?\w?)\b", re.I)
VALUE = re.compile(r"(\d+(?:\.\d+)?) ?%?(?: ?(?:±|\\pm) ?[\d.]+ ?%?| ?\([^)]*\))? ?[*†‡]*")


def of_paper(p, add):
    """Tables with one row of column names, of which some are measures known to be better when higher or lower, and a number per method."""
    for t in p["tables"]:
        head, *rest = t["rows"]
        cols = [j for j, h in enumerate(head) if j and bool(LOWER.search(h)) != bool(HIGHER.search(h))]
        rows = [(r[0], [VALUE.fullmatch(r[j]) for j in cols]) for r in rest if len(r) == len(head)]
        cols_ok = [k for k in range(len(cols)) if sum(bool(v[k]) for _, v in rows) >= 4]
        rows = [(n, [v[k][1] for k in cols_ok]) for n, v in rows if n and number(n) is False and all(v[k] for k in cols_ok)]
        rows = list(dict(rows).items())
        if len(cols_ok) < 2 or len(rows) < 4:
            continue
        S = [scaled([[v[k]] for _, v in rows]) for k in range(len(cols_ok))]
        if None in S:
            continue
        add("methods", {"id": p["id"], "title": re.sub(r"^Table [^:.]*[:.] ?", "", t["caption"])[:110], "columns": [short(re.sub("[↑↓()]", "", head[cols[k]])) for k in cols_ok],
                        "up": [bool(HIGHER.search(head[cols[k]])) for k in cols_ok], "names": [short(n) for n, _ in rows], "rows": [[s[1][i][0] for s in S] for i in range(len(rows))]})


def tables(reg, pap, out):
    found, seen = collections.defaultdict(list), set()

    def add(shape, x):
        key = json.dumps([shape, x["rows"]])
        if key not in seen:
            seen.add(key)
            found[shape].append(x)
    for line in gzip.open(reg, "rt"):
        of_trial(json.loads(line), add)
    for line in open(pap):
        of_paper(json.loads(line), add)
    with lzma.open(out, "wt") as f:
        json.dump(found, f, ensure_ascii=False)
    for k, v in found.items():
        print(k, {h: (sum(half(x["id"]) == h for x in v), len({x["id"] for x in v if half(x["id"]) == h})) for h in ("train", "test")})


if __name__ == "__main__":
    {"registry": registry, "papers": papers, "tables": tables}[sys.argv[1]](*sys.argv[2:])

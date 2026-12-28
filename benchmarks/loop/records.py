"""The record check (SPEC.md, section 2): a person fills in every record from its archived source, without seeing ours.

  records.py extract SNAPSHOT SAFETY   once: copies the posted tables of the trials used into sources/
  records.py serve                     the page, at http://localhost:8765 ; every answer is saved as it is given
  records.py score                     after the last answer: results/checked.json and project/data/arms_checked.csv

The page says how many answers are missing and never shows our value until the last one is in. Then it lists the
differences, and the person says which side is right. The first answers stay in the log.

Since AMENDMENT-2.md an AI fills every box, and the person a part of them: see "the shorter check"."""
import csv
import gzip
import hashlib
import html
import http.server
import json
import math
import random
import re
import sys
import time
from decimal import Decimal, InvalidOperation

import loop
import table
from loop import HERE, PROJECT, RESULTS, read, save

SOURCES, DIR = HERE / "sources", RESULTS / "records"
FIELDS = ["drug", "placebo", "better", "gain", "events", "patients", "compEvents", "compPatients"]
CANT, NOT_POSTED = "can't tell", "not posted"
ARM = [("drug", "Which medicine does this group test? Its name or code, as the page gives it", "text"), ("change", "Change in HbA1c", "number"),
       ("events", "Patients with a serious adverse event", "number"), ("patients", "Patients at risk for those", "number")]
COMP = [("placebo", "Is it a placebo?", "yes/no")] + ARM[1:]
PAIR = [("better", "Does the posted 95% interval for the difference show that the group did better than the comparison group?", "yes/no")]


def rows():
    raw = {(r["nct"], r["arm"]): r for r in map(json.loads, open(HERE.parent / "fig2b/arms-v2.jsonl"))}
    return [{**r, "comparator": raw[r["trial"], r["arm"]]["comparator"], "outcome": raw[r["trial"], r["arm"]]["outcome"]} for r in table.table()]


# --- the sources ------------------------------------------------------------------------------------------------------

def pages(folder):
    for f in sorted(folder.glob("**/*.json.gz")):
        raw = gzip.decompress(f.read_bytes())
        yield f.name, hashlib.sha256(raw).hexdigest(), json.loads(raw)["studies"]


def extract(snapshot, safety):
    want = {r["trial"]: r["outcome"] for r in rows()}
    out = {n: {"trial": n} for n in want}
    for kind, folder in (("results", snapshot), ("safety", safety)):
        for name, sha, studies in pages(loop.Path(folder)):
            for s in studies:
                p, r = s["protocolSection"], s.get("resultsSection", {})
                t = out.get(p["identificationModule"]["nctId"])
                if t is None:
                    continue
                t[kind + "_from"] = {"file": name, "sha256": sha}
                if kind == "results":
                    t.update(title=p["identificationModule"].get("briefTitle"), arms=p["armsInterventionsModule"].get("armGroups"),
                             medicines=p["armsInterventionsModule"].get("interventions"),
                             outcome=next(o for o in r["outcomeMeasuresModule"]["outcomeMeasures"] if o["title"] == want[t["trial"]]))
                else:
                    ae = r.get("adverseEventsModule") or {}
                    t.update(event_groups=ae.get("eventGroups") or [], event_time=ae.get("timeFrame"))
    for n, t in out.items():
        if len(t) < 9:
            sys.exit(f"{n}: something is missing: {sorted(t)}")
        save(SOURCES / f"{n}.json", t)
    print(len(out), "trials")


def esc(x):
    return html.escape(str(x if x is not None else ""))


def tab(head, body):
    line = lambda cells, tag: "<tr>" + "".join(f"<{tag}>{esc(c)}</{tag}>" for c in cells) + "</tr>"
    return "<div class=scroll><table>" + line(head, "th") + "".join(line(r, "td") for r in body) + "</table></div>"


def source_page(t):
    """The posted tables, whole and in the registry's order. Nothing of ours is marked."""
    o, names = t["outcome"], {g["id"]: g["title"] for g in t["outcome"]["groups"]}
    out = [f"<h3>Groups of the trial</h3>", tab(["Group", "Kind", "Gets", "Description"], [
        [a.get("label"), (a.get("type") or "").replace("_", " ").lower(), "; ".join(a.get("interventionNames") or []), a.get("description")] for a in t["arms"] or []])]
    if t["medicines"]:
        out += ["<details><summary>What the trial calls its medicines</summary>", tab(["Name", "Other names", "Description"], [
            [m.get("name"), "; ".join(m.get("otherNames") or []), m.get("description")] for m in t["medicines"]]), "</details>"]
    out += [f"<h3>{esc(o['title'])}</h3><p>{esc(o.get('timeFrame'))}. {esc(o.get('paramType'))}, {esc(o.get('unitOfMeasure'))}.</p>"]
    body = []
    for d in o.get("denoms") or []:
        got = {c["groupId"]: c["value"] for c in d["counts"]}
        body.append([d.get("units")] + [got.get(g) for g in names])
    for cl in o.get("classes") or []:
        for cat in cl.get("categories") or []:
            got = {m["groupId"]: f"{m.get('value')}" + (f" ({m['spread']})" if m.get("spread") else "") for m in cat.get("measurements") or []}
            body.append([" ".join(x for x in (cl.get("title"), cat.get("title")) if x) or o.get("paramType")] + [got.get(g) for g in names])
    out += [tab([""] + list(names.values()), body), "<h3>Posted comparisons</h3>", tab(["Between", "What", "Value", "Interval", "From", "To", "P"], [
        [" and ".join(names.get(g, g) for g in a.get("groupIds") or []), a.get("paramType"), a.get("paramValue"),
         f"{a.get('ciPctValue') or '?'}%, {(a.get('ciNumSides') or '').replace('_', ' ').lower()}", a.get("ciLowerLimit"), a.get("ciUpperLimit"), a.get("pValue")]
        for a in o.get("analyses") or []]) if o.get("analyses") else "<p>None.</p>"]
    out += [f"<h3>Serious adverse events</h3><p>{esc(t['event_time'])}</p>", tab(["Group", "Description", "Patients affected", "Patients at risk"], [
        [g.get("title"), g.get("description"), g.get("seriousNumAffected"), g.get("seriousNumAtRisk")] for g in t["event_groups"]])]
    f = t["results_from"], t["safety_from"]
    out += ["<p class=small>Archived from ClinicalTrials.gov: " + "; ".join(f"{x['file']}, SHA-256 {x['sha256'][:16]}" for x in f) + "</p>"]
    return "\n".join(out)


# --- the answers ------------------------------------------------------------------------------------------------------

def asked(rs):
    """Every box, once: {key: (trial, row or None, question, kind)}. A comparison group used by two rows is asked once."""
    boxes = {}
    for r in rs:
        for f, q, k in COMP:
            boxes[f"{r['trial']}|{r['comparator']}|comp|{f}"] = (q, k)
        for f, q, k in ARM:
            boxes[f"{r['trial']}|{r['arm']}|arm|{f}"] = (q, k)
        for f, q, k in PAIR:
            boxes[f"{r['trial']}|{r['arm']}|pair|{f}"] = (q, k)
    return boxes


def log(name):
    path = DIR / f"{name}.jsonl"
    return {j["key"]: j for j in map(json.loads, path.read_text(encoding="utf-8").splitlines())} if path.exists() else {}


def add(name, entry):
    DIR.mkdir(parents=True, exist_ok=True)
    with open(DIR / f"{name}.jsonl", "a", encoding="utf-8") as f:
        f.write(json.dumps({**entry, "at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())}, ensure_ascii=False) + "\n")
        f.flush()
        loop.os.fsync(f.fileno())


def number(x):
    try:
        return Decimal(str(x).replace(",", "").replace("−", "-").replace(" ", ""))
    except InvalidOperation:
        return None


def said(r, f, a):
    """What the person's boxes give for one field of one row, in our terms; CANT if a box needed for it can't be told."""
    get = lambda role, name: a[f"{r['trial']}|{r['comparator' if role == 'comp' else 'arm']}|{role}|{name}"]["value"]
    if f == "gain":
        both = get("arm", "change"), get("comp", "change")
        return CANT if CANT in both else None if NOT_POSTED in both else number(both[1]) - number(both[0])
    role, name = {"placebo": ("comp", "placebo"), "better": ("pair", "better"), "compEvents": ("comp", "events"),
                  "compPatients": ("comp", "patients")}.get(f, ("arm", f))
    v = get(role, name)
    if v in (CANT, NOT_POSTED):
        return CANT if v == CANT else None
    return v == "yes" if f in ("placebo", "better") else table.ALIAS.get(n := " ".join(v.lower().split()), n) if f == "drug" else number(v)


def same(r, f, v):
    ours = r[f]
    return ours is None if v is None else ours is not None and (ours == v if f in ("placebo", "better", "drug") else number(ours) == v)


def differences(rs, a):
    return [(r, f, v) for r in rs for f in FIELDS if (v := said(r, f, a)) != CANT and not same(r, f, v)]


# --- the page ---------------------------------------------------------------------------------------------------------

STYLE = """body{font:16px/1.5 system-ui;margin:0 auto;max-width:1100px;padding:16px}table{border-collapse:collapse;margin:8px 0}
td,th{border:1px solid #bbb;padding:4px 8px;text-align:left;vertical-align:top}.scroll{overflow-x:auto}.small{font-size:13px;color:#555}
fieldset{margin:16px 0;border:2px solid #357}label{display:block;margin:8px 0}input[type=text]{font-size:16px;width:14em}.ok{color:#175}
button{font-size:16px;padding:6px 14px}nav{margin:12px 0}"""
SCRIPT = """document.querySelectorAll('[data-key]').forEach(b=>{const send=v=>fetch('/save',{method:'POST',headers:{'X-Loop':'1'},body:JSON.stringify({key:b.dataset.key,value:v})})
.then(async r=>{const t=await r.text();b.querySelector('.state').textContent=t;if(!r.ok)alert(t)}).catch(()=>alert('Not saved. Is the program still running?'));
b.querySelectorAll('input[type=text]').forEach(i=>i.onchange=()=>{b.querySelectorAll('input[type=radio]').forEach(x=>x.checked=false);if(i.value.trim())send(i.value)});
b.querySelectorAll('input[type=radio]').forEach(i=>i.onchange=()=>{b.querySelectorAll('input[type=text]').forEach(x=>x.value='');send(i.value)})})"""


def shell(title, body):
    return f"<!doctype html><meta charset=utf-8><meta name=viewport content='width=device-width'><title>{esc(title)}</title><style>{STYLE}</style><h1>{esc(title)}</h1>{body}<script>{SCRIPT}</script>"


def box(key, q, kind, a, choices=None):
    old = a.get(key, {}).get("value")
    choices = choices or (["yes", "no"] if kind == "yes/no" else []) + ([] if key.endswith(("placebo", "drug")) else [NOT_POSTED]) + [CANT]
    text = "" if kind == "yes/no" else f"<input type=text value='{esc('' if old in choices else old)}'> "
    return (f"<label data-key='{esc(key)}' for=''>{esc(q)}<br>{text}" + " ".join(
        f"<span><input type=radio name='{esc(key)}' value=\"{esc(c)}\"{' checked' if old == c else ''}> {esc(c)}</span>" for c in choices)
            + f" <span class='state ok'>{'saved' if old is not None else ''}</span></label>")


def trial_page(n, rs, a):
    trials = sorted({r["trial"] for r in rs})
    i, mine = trials.index(n), [r for r in rs if r["trial"] == n]
    t = read(SOURCES / f"{n}.json")
    forms = []
    for comp in dict.fromkeys(r["comparator"] for r in mine):
        forms.append(f"<fieldset><legend>Comparison group: {esc(comp)}</legend>" + "".join(box(f"{n}|{comp}|comp|{f}", q, k, a) for f, q, k in COMP) + "</fieldset>")
        for r in [r for r in mine if r["comparator"] == comp]:
            forms.append(f"<fieldset><legend>Group: {esc(r['arm'])}</legend>" + "".join(box(f"{n}|{r['arm']}|arm|{f}", q, k, a) for f, q, k in ARM)
                         + "".join(box(f"{n}|{r['arm']}|pair|{f}", q, k, a) for f, q, k in PAIR) + "</fieldset>")
    nav = "<nav><a href=/>All trials</a>" + (f" · <a href=/{trials[i + 1]}>Next trial</a>" if i + 1 < len(trials) else "") + "</nav>"
    hint = ("<p>Type each number as it is posted, with its minus sign. If several serious-event groups fit, use the one for the main treatment period, "
            "whose patients at risk are closest to the number analysed. If you still can't choose, take <i>can't tell</i>.</p>")
    return shell(f"Trial {i + 1} of {len(trials)}: {n}", f"<p>{esc(t['title'])}</p>{nav}{source_page(t)}<h2>What the page says</h2>{hint}{''.join(forms)}{nav}")


def home(rs):
    a, boxes = log("answers"), asked(rs)
    left = [k for k in boxes if k not in a]
    if left:
        n = {t: sum(k.startswith(t + "|") for k in left) for t in sorted({r["trial"] for r in rs})}
        return shell("Record check", f"<p>{len(boxes) - len(left)} of {len(boxes)} boxes filled. Our values are shown only when all are.</p><ol>" + "".join(
            f"<li><a href=/{t}>{t}</a>: {'done' if not x else f'{x} left'}</li>" for t, x in n.items()) + "</ol>")
    judged, out = log("judged"), []
    for r, f, v in differences(rs, a):
        key = f"{r['id']}|{f}"
        out.append(f"<fieldset><legend>{r['id']}, {f}: <a href=/{r['trial']} target=_blank>{r['trial']}</a>, {esc(r['arm'])}</legend><p>You: <b>{esc(NOT_POSTED if v is None else v)}</b><br>"
                   f"Our record: <b>{esc(NOT_POSTED if r[f] is None else r[f])}</b></p>" + box(key, "Which one does the source support?", "yes/no", judged, ["mine", "our record", CANT]) + "</fieldset>")
    return shell("Differences", f"<p>All boxes are filled. {len(out)} differences.</p>" + "".join(out) + "<p>When every one is judged, stop the program and run <code>records.py score</code>.</p>")


def serve():
    rs = rows()
    boxes, trials = asked(rs), {r["trial"] for r in rs}

    class Page(http.server.BaseHTTPRequestHandler):
        def send(self, code, text, kind="text/html"):
            self.send_response(code)
            self.send_header("Content-Type", kind + "; charset=utf-8")
            self.end_headers()
            self.wfile.write(text.encode())

        def do_GET(self):
            n = self.path.strip("/")
            self.send(200, home(rs)) if not n else self.send(200, trial_page(n, rs, log("answers"))) if n in trials else self.send(404, "")

        def do_POST(self):
            j = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
            key, value, a = j["key"], str(j["value"]).strip(), log("answers")
            if self.headers.get("X-Loop") != "1":              # another web page cannot send this header
                return self.send(403, "refused", "text/plain")
            if key in boxes:
                if all(k in a for k in boxes):
                    return self.send(409, "All boxes are filled, so the first answers can't change any more.", "text/plain")
                if boxes[key][1] == "number" and value not in (CANT, NOT_POSTED) and number(value) is None:
                    return self.send(400, "That isn't a number.", "text/plain")
                add("answers", {"key": key, "value": value})
            elif all(k in a for k in boxes) and value in ("mine", "our record", CANT):
                add("judged", {"key": key, "value": value})
            else:
                return self.send(400, "unknown box", "text/plain")
            self.send(200, "saved", "text/plain")

        def log_message(self, *_):
            pass
    print("Open http://localhost:8765 . Press Ctrl+C to stop; every answer is saved.", flush=True)
    try:
        http.server.HTTPServer(("127.0.0.1", 8765), Page).serve_forever()
    except KeyboardInterrupt:
        print()


# --- the shorter check (AMENDMENT-2.md): an AI fills every box, the person a part of them, and settles what differs -----------

SEED, DRAWN, TRIES, MISSES = "20261228", 10, 3, 1
READER = {"model": "openai/gpt-6.3-astra", "reasoning": {"effort": "medium"}, "seed": int(SEED), "max_tokens": 8000,
          "usage": {"include": True}, "provider": {"allow_fallbacks": False}}


def options(key, kind):
    """The answers that a box offers beside a typed one."""
    return (["yes", "no"] if kind == "yes/no" else []) + ([] if key.endswith(("|placebo", "|drug")) else [NOT_POSTED]) + [CANT]


def form(rs, n):
    """The boxes of one trial in the page's order: [(heading, [(key, question, kind)])]."""
    mine, out = [r for r in rs if r["trial"] == n], []
    for comp in dict.fromkeys(r["comparator"] for r in mine):
        out.append((f"Comparison group: {comp}", [(f"{n}|{comp}|comp|{f}", q, k) for f, q, k in COMP]))
        out += [(f"Group: {r['arm']}", [(f"{n}|{r['arm']}|arm|{f}", q, k) for f, q, k in ARM] + [(f"{n}|{r['arm']}|pair|{f}", q, k) for f, q, k in PAIR])
                for r in mine if r["comparator"] == comp]
    return out


def prompt(rs, n):
    """What the AI is sent for one trial: the page and the questions, and nothing of ours."""
    t, lines, i = read(SOURCES / f"{n}.json"), [], 0
    for heading, boxes in form(rs, n):
        lines.append(f"\n{heading}")
        for key, q, k in boxes:
            i += 1
            may = ", ".join(json.dumps(x) for x in options(key, k))
            lines.append(f"{i}. {q}{'' if q.endswith('?') else '.'} Answer {may}." if k == "yes/no" else f"{i}. {q}. Answer with the {'number' if k == 'number' else 'name'}, or {may}.".replace("?.", "?"))
    return ((HERE / "prompts/record-reader.md").read_text(encoding="utf-8").replace("{form}", "\n".join(lines).strip())
            .replace("{page}", f"<h2>{esc(t['title'])}</h2>\n{source_page(t)}"))


def readable(rs, n, text):
    """The answers of one reply, {key: value}, or None if it isn't a complete form."""
    boxes = [b for _, bs in form(rs, n) for b in bs]
    try:
        got = json.loads(text[text.index("{"):text.rindex("}") + 1])
    except ValueError:
        return None
    if not isinstance(got, dict) or set(got) != {str(i + 1) for i in range(len(boxes))} or not all(isinstance(v, str) for v in got.values()):
        return None
    out = {}
    for i, (key, _, kind) in enumerate(boxes):
        v = got[str(i + 1)].strip().replace("’", "'")
        low = v.lower()
        if low in options(key, kind):
            v = low
        elif not v or kind == "yes/no" or low in (NOT_POSTED, CANT) or kind == "number" and not re.fullmatch(r"\+?[0-9]+" if key.endswith(("|events", "|patients")) else r"[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)", re.sub(r"[,\s]", "", v).replace("−", "-")):
            return None
        out[key] = v
    return out


def by_ai(rs, replies):
    """The AI's answer for every box, from its replies {trial: [text]}: the first readable one, or "can't tell" after the last try."""
    out = {}
    for n in sorted({r["trial"] for r in rs}):
        texts = replies.get(n, [])[:TRIES]
        got = next((x for t in texts if (x := readable(rs, n, t))), None)
        if got is None and len(texts) < TRIES:
            sys.exit(f"{n}: the AI hasn't read this trial")
        out.update({k: {"value": v} for k, v in (got or {key: CANT for _, bs in form(rs, n) for key, _, _ in bs}).items()})
    return out


def order(rs):
    return sorted({r["trial"] for r in rs}, key=lambda n: hashlib.sha256(f"{SEED}|{n}".encode()).hexdigest())


def draw(rs, started):
    """The 10 trials that the person fills beside those already started."""
    return [n for n in order(rs) if n not in started][:DRAWN]


def words(f, v):
    """One way of writing a value, so that two can be compared and shown."""
    if v is None or v == CANT:
        return NOT_POSTED if v is None else CANT
    if f in ("placebo", "better"):
        return "yes" if v else "no"
    if f == "drug":
        return v
    d = number(v)
    return "0" if d == 0 else format(d.normalize(), "f")


def back(f, w):
    """The value that `words` wrote, or that the person typed."""
    if w in (CANT, NOT_POSTED):
        return CANT if w == CANT else None
    return w == "yes" if f in ("placebo", "better") else table.ALIAS.get(n := " ".join(w.lower().split()), n) if f == "drug" else number(w)


def needs(r, f):
    """The boxes behind one field."""
    comp, arm = f"{r['trial']}|{r['comparator']}|comp|", f"{r['trial']}|{r['arm']}|"
    return {"gain": [arm + "arm|change", comp + "change"], "placebo": [comp + "placebo"], "better": [arm + "pair|better"],
            "compEvents": [comp + "events"], "compPatients": [comp + "patients"]}.get(f, [f"{arm}arm|{f}"])


def compared(rs, person, ai):
    """Every field: our value, the reading, the AI's, whether the person read it in full, and the values to settle, if any."""
    both, out = {**ai, **person}, []
    for r in rs:
        for f in FIELDS:
            ours, first, second = words(f, r[f]), words(f, said(r, f, both)), words(f, said(r, f, ai))
            full = all(k in person for k in needs(r, f))
            values = sorted({ours, first, second} - {CANT})
            settle = values if (not full if first == CANT else len(values) > 1) else None   # never empty: ours is always there
            out.append({"r": r, "f": f, "ours": ours, "first": first, "ai": second, "full": full, "settle": settle})
    return out


def upper(k, n):
    """The exact one-sided 95% upper limit for k of n."""
    lo, hi = k / n, 1.0
    for _ in range(60):
        p = (lo + hi) / 2
        lo, hi = (p, hi) if sum(math.comb(n, i) * p**i * (1 - p)**(n - i) for i in range(k + 1)) > 0.05 else (lo, p)
    return hi


def shorter():
    """The score of the shorter check. The files come from loop-tests/page/take.py."""
    rs, person, settled = rows(), log("answers"), log("settled")
    replies = {}
    for j in map(json.loads, (DIR / "ai.jsonl").read_text(encoding="utf-8").splitlines()):
        replies.setdefault(j["trial"], []).append(j["text"])
    drawn = read(DIR / "drawn.json")["trials"]
    all_ = compared(rs, person, by_ai(rs, replies))
    for x in all_:
        key = f"{x['r']['id']}|{x['f']}"
        if x["settle"] and key not in settled:
            sys.exit("not finished: some differences are not settled")
        x["final"] = words(x["f"], back(x["f"], settled[key]["value"])) if x["settle"] else x["first"]
    told = [x for x in all_ if x["full"] and x["final"] != CANT]
    missed = lambda x: x["ai"] == x["ours"] != x["final"]
    trusted = sum(map(missed, told)) <= MISSES
    checked, fixed, full = [], [], []
    for r in rs:
        mine, new, marks = [x for x in all_ if x["r"] is r], dict(r), []
        for x in mine:
            f, v = x["f"], x["final"]
            ok = None if v == CANT or not trusted and not x["full"] and not x["settle"] else v == x["ours"]
            marks.append([f, ok])
            if ok is False:
                v = back(f, v)
                new[f] = v if v is None or f in ("drug", "placebo", "better") else float(v) if f == "gain" else int(v)
        checked.append({"record": r["id"], "fields": marks})
        fixed.append(new)
        full += [r["id"]] if all(x["full"] for x in mine) else []
    write(checked, fixed)

    def level(xs):
        n, m = len(xs), sum(map(missed, xs))
        return {"trials": len({x["r"]["trial"] for x in xs}), "fields": n, "ai_could_not_tell": sum(x["ai"] == CANT for x in xs),
                "ai_wrong": sum(x["ai"] not in (CANT, x["final"]) for x in xs), "missed": m, "missed_at_most": round(upper(m, n), 4) if n else None}
    save(RESULTS / "readers.json", {"read_in_full_by_a_person": full, "fields": len(all_), "fields_read_by_a_person": sum(x["full"] for x in all_),
                                    "fields_settled": sum(bool(x["settle"]) for x in all_), "ai_trusted": trusted,
                                    "ai_on_drawn_trials": level([x for x in told if x["r"]["trial"] in drawn]),
                                    "ai_on_earlier_trials": level([x for x in told if x["r"]["trial"] not in drawn])})


# --- the score --------------------------------------------------------------------------------------------------------

def write(checked, fixed):
    save(RESULTS / "checked.json", checked)
    with open(PROJECT / "data/arms_checked.csv", "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerows([table.COLUMNS] + [[table.cell(r[c]) for c in table.COLUMNS] for r in fixed])
    wrong = sum(any(m[1] is False for m in c["fields"]) for c in checked)
    print(f"{len(checked)} records: {wrong} wrong, {sum(any(m[1] is None for m in c['fields']) and all(m[1] is not False for m in c['fields']) for c in checked)} unclear")


def score():
    if (DIR / "ai.jsonl").exists():
        return shorter()
    rs = rows()
    a, judged = log("answers"), log("judged")
    left = [k for k in asked(rs) if k not in a]
    open_ = [] if left else [k for r, f, _ in differences(rs, a) if (k := f"{r['id']}|{f}") not in judged]
    if left or open_:
        sys.exit(f"not finished: {len(left)} boxes empty, {len(open_)} differences not judged")
    checked, fixed = [], []
    for r in rs:
        new, marks = dict(r), []
        for f in FIELDS:
            v, verdict = said(r, f, a), judged.get(f"{r['id']}|{f}", {}).get("value")
            ok = None if v == CANT else True if same(r, f, v) or verdict == "our record" else None if verdict == CANT else False
            marks.append([f, ok])
            if ok is False:
                new[f] = v if v is None or f in ("drug", "placebo", "better") else float(v) if f == "gain" else int(v)
        checked.append({"record": r["id"], "fields": marks})
        fixed.append(new)
    write(checked, fixed)


if __name__ == "__main__":
    {"extract": extract, "serve": serve, "score": score}[sys.argv[1]](*sys.argv[2:])

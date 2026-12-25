"""Other kinds of data (SPEC.md, section 9): planets from a table, facts from paper text, cells in pictures, sounds.

  kinds.py draw practice   3 items of each kind, never used in the test, to see that the readers work
  kinds.py draw test       100 or more items of each kind, with a new seed; downloads them and notes their fingerprints
  kinds.py enter SET       a simple reader enters every item as a record
  kinds.py judge           a page for a person: every item where the reader and the label differ
  kinds.py show            prints the challenges, for the person to certify
  kinds.py ask             four challenges a kind, drawn by rule from the entered records, and the solver's attempts
  kinds.py score           writes LoopTests/Results/Kinds.lean, where Lean decides the claim

A challenge is about the recorded list itself, so a proof is about the records and typed-in values can't replace them."""
import base64
import collections
import csv
import http.server
import io
import itertools
import json
import math
import random
import re
import secrets
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as xml
from fractions import Fraction as F

import loop
import records
from loop import HERE, NS, PROJECT, RESULTS, read, save

DATA, DIR, RAW = HERE / "kinds-data", RESULTS / "kinds", "https://raw.githubusercontent.com/"
EI, ESC, BCCD = "jayded/evidence-inference/master/annotations/", "karolpiczak/ESC-50/master/", "Shenggan/BCCD_Dataset/master/BCCD/"
OEC = "OpenExoplanetCatalogue/oec_tables/master/comma_separated/open_exoplanet_catalogue.txt"
SIZE = {"practice": {"papers": 1, "tables": 3, "images": 3, "sound": 3}, "test": {"papers": 34, "tables": 50, "images": 100, "sound": 100}}
SHOWN = {"4608626", "BloodImage_00001", "4-152995-A-24.wav"}    # the published examples
LABEL = {"significantly increased": "increased", "significantly decreased": "decreased", "no significant difference": "no difference"}
SOUND_MODEL, LIMIT = "google/gemini-helium", 20.0               # dollars for each kind
KINDS = {"planet table": "planets", "paper text": "findings", "images": "pictures", "sound": "clips"}
SHAPE = {"planets": "Planet", "findings": "Finding", "pictures": "Picture", "clips": "Clip"}
COLUMNS = {"planets": "id mass radius period distance", "findings": "id paper said", "pictures": "id batch platelets white", "clips": "id sound"}
NAME = {"planets": "id", "findings": "paper", "pictures": "batch", "clips": "sound"}       # what a question on the kind asks for
FIELDS = {k: [c for c in v.split() if c not in ("id", "paper", "batch")] for k, v in COLUMNS.items()}


# --- the items --------------------------------------------------------------------------------------------------------

def get(path, files):
    """A public file, downloaded once. Its fingerprint goes into the draw, and a changed file stops the run."""
    f = DATA / path
    if not f.exists():
        f.parent.mkdir(parents=True, exist_ok=True)
        for wait in (15, 30, 60, 120, 240, None):               # GitHub limits how fast files can be fetched
            try:
                with urllib.request.urlopen(RAW + urllib.parse.quote(path), timeout=120) as r:
                    data = r.read()
                break
            except (urllib.error.URLError, TimeoutError) as e:
                if getattr(e, "code", 429) == 404:              # not in the set: the draw passes over it
                    raise
                if wait is None or getattr(e, "code", 429) not in (429, 500, 502, 503, 504):
                    raise loop.Stop(f"could not fetch {path}: {e}. The same command goes on from here")
                time.sleep(wait)
        part = f.with_name(f.name + ".part")
        part.write_bytes(data)
        part.replace(f)
    if files.setdefault(path, loop.sha(f)) != loop.sha(f):
        raise loop.Stop(f"{path} is not the file that was drawn")
    return f


def table(path, files):
    return list(csv.DictReader(io.StringIO(get(path, files).read_text(encoding="utf-8"))))


def text_questions(files):
    """{paper: questions} for those where two or more annotators agree and that the data set does not flag; whether a quote has a tab."""
    flagged = set(re.findall(r"\d+", get(EI + "README.md", files).read_text(encoding="utf-8").split("### Incorrect")[1].split("\n#")[0]))
    rest = get(EI + "README.md", files).read_text(encoding="utf-8")
    for part in ("### Questionable", "### Somewhat malformed"):
        flagged |= set(re.findall(r"\d+", rest.split(part)[1].split("\n#")[0]))
    marks = collections.defaultdict(list)
    for a in table(EI + "annotations_merged.csv", files):
        if a["Valid Label"] == "True" and a["Label"] in LABEL:
            marks[a["PromptID"]].append((a["UserID"], LABEL[a["Label"]], "\t" in a["Annotations"]))
    out = {False: collections.defaultdict(list), True: collections.defaultdict(list)}
    for p in table(EI + "prompts_merged.csv", files):
        m = marks[p["PromptID"]]
        if len({u for u, _, _ in m}) >= 2 and len({x for _, x, _ in m}) == 1 and p["PromptID"] not in flagged and all(p[k].strip() for k in ("Outcome", "Intervention", "Comparator")):
            out[any(t for _, _, t in m)][p["PMCID"]].append({"id": "T" + p["PromptID"], "paper": "PMC" + p["PMCID"], "outcome": p["Outcome"].strip(),
                                                             "treatment": p["Intervention"].strip(), "comparison": p["Comparator"].strip(), "said": m[0][1]})
    return out


def draw():
    name, out = sys.argv[2], HERE / f"drawn/kinds-{sys.argv[2]}.json"
    if out.exists():
        sys.exit("already drawn")
    first = HERE / f"drawn/kinds-{name}-seed.json"              # saved first, so that a stop can't lead to another draw
    if not first.exists():
        save(first, {"seed": secrets.randbits(64)})
    seed, files, n = read(first)["seed"], {}, SIZE[name]
    rng, before = random.Random(seed), read(HERE / "drawn/kinds-practice.json") if name == "test" else {}
    used = SHOWN | {x for k in ("findings", "tables", "pictures", "clips") for r in before.get(k, []) for x in (r["id"], r.get("paper", "")[3:])}
    d = {"seed": seed}
    rows = {r["name"]: r for r in table(OEC, files) if r["discoverymethod"] == "transit" and r["list"].startswith("Confirmed")
            and all(r[k] for k in ("mass", "radius", "period", "system_distance")) and F(r["system_distance"]) <= 50}
    d["planets"] = [{"id": k, "mass": r["mass"], "radius": r["radius"], "period": r["period"], "distance": r["system_distance"]} for k, r in sorted(rows.items())]
    text, tabs = (text_questions(files)[t] for t in (False, True))

    def papers(pool, many, each):
        got = []
        order = sorted(p for p in pool if len(pool[p]) >= each and p not in used)
        rng.shuffle(order)
        for p in order:
            if len(got) == many:
                return [q for qs in got for q in qs]
            try:
                full = get(f"{EI}txt_files/PMC{p}.txt", files).stat().st_size > 2000
            except urllib.error.HTTPError:
                full = False
            if full:
                got.append(rng.sample(pool[p], each))
                used.add(p)
        sys.exit("not enough papers")
    d["findings"], d["tables"] = papers(text, n["papers"], 3), papers(tabs, n["tables"], 1)
    names = [i for i in (f"BloodImage_{i:05d}" for i in range(411)) if i not in used]
    rng.shuffle(names)
    d["pictures"] = []
    for i in names:
        if len(d["pictures"]) == n["images"]:
            break
        try:
            marks = xml.parse(get(f"{BCCD}Annotations/{i}.xml", files)).getroot()
            get(f"{BCCD}JPEGImages/{i}.jpg", files)
        except urllib.error.HTTPError:                          # the numbering has gaps
            continue
        c = collections.Counter(o.find("name").text for o in marks.iter("object"))
        d["pictures"].append({"id": i, "batch": f"batch {len(d['pictures']) // 10 + 1}", "platelets": c["Platelets"], "white": c["WBC"]})
    all_ = sorted(table(ESC + "meta/esc50.csv", files), key=lambda r: r["filename"])
    d["groups"] = {}
    for r in all_:
        g = d["groups"].setdefault(["animals", "nature and weather", "people", "indoors", "outdoors"][int(r["target"]) // 10], [])
        if (s := r["category"].replace("_", " ")) not in g:
            g.append(s)
    pick = rng.sample([r for r in all_ if r["filename"] not in used], n["sound"])
    d["clips"] = [{"id": r["filename"], "sound": r["category"].replace("_", " ")} for r in pick]
    for r in pick:
        get(f"{ESC}audio/{r['filename']}", files)
    save(out, {**d, "files": files})
    print(f"{name}: {len(d['planets'])} planets, {len(d['findings'])} text facts, {len(d['tables'])} facts from tables in papers, {len(d['pictures'])} pictures, {len(d['clips'])} sounds")


# --- the readers ------------------------------------------------------------------------------------------------------

def item_message(kind, r, d):
    """(model, the parts of the one message)"""
    prompt = (HERE / f"prompts/kinds-{ {'findings': 'text', 'tables': 'text', 'pictures': 'image', 'clips': 'sound'}[kind]}.md").read_text(encoding="utf-8").strip()
    b64 = lambda path: base64.b64encode(get(path, d["files"]).read_bytes()).decode()
    if kind == "pictures":
        return loop.OPUS, [{"type": "text", "text": prompt}, {"type": "image", "source": {"type": "base64", "media_type": "image/jpeg", "data": b64(f"{BCCD}JPEGImages/{r['id']}.jpg")}}]
    if kind == "clips":
        names = ", ".join(sorted(x for g in d["groups"].values() for x in g))
        return SOUND_MODEL, [{"type": "text", "text": prompt.replace("NAMES", names)}, {"type": "input_audio", "input_audio": {"format": "wav", "data": b64(f"{ESC}audio/{r['id']}")}}]
    q = prompt.replace("OUTCOME", r["outcome"]).replace("TREATMENT", r["treatment"]).replace("COMPARISON", r["comparison"])
    return loop.OPUS, [{"type": "text", "text": q + "\n\nThe article:\n\n" + get(f"{EI}txt_files/{r['paper']}.txt", d["files"]).read_text(encoding="utf-8")}]


def parse(kind, text, d):
    """The record's fields, or None if the reply doesn't follow the format."""
    line = next((x for x in text.strip().splitlines() if x.strip()), "").strip().strip("`*. ").lower()
    if kind == "pictures":
        m = re.fullmatch(r"platelets:? (\d+|unknown),? white cells:? (\d+|unknown)", line)
        return m and {k: None if v == "unknown" else int(v) for k, v in zip(("platelets", "white"), m.groups())}
    if kind == "clips":
        known = {x for g in d["groups"].values() for x in g}
        line = line.replace("_", " ")
        return {"sound": None if line == "unknown" else line} if line in known | {"unknown"} else None
    m = re.match(r"(increased|decreased|no difference|unknown)\b", line)
    return m and {"said": None if m.group(1) == "unknown" else m.group(1)}


def read_item(who, folder, kind, r, d):
    path = folder / kind / f"{r['id']}.json"
    s = read(path) if path.exists() else {"id": r["id"], "replies": [], "done": False}
    while not s["done"]:
        if s["replies"] and (got := parse(kind, s["replies"][-1]["text"], d)):
            s.update(done=True, entered=got)
        elif len(s["replies"]) == 2 or s.get("refused"):
            s.update(done=True, entered={f: None for f in FIELDS.get(kind, ["said"])})
        else:
            model, parts = item_message(kind, r, d)
            if sum(x["usd"] for f in (folder / kind).glob("*.json") for x in read(f)["replies"]) > LIMIT - 1:
                raise loop.Stop(f"{kind} has reached its limit of ${LIMIT:.0f}")
            if s["replies"]:
                parts = [{"type": "text", "text": "Your last reply didn't follow the format. Begin with the one line that is asked for."}] + parts
            try:
                text, usage = loop.call(who[model], model, "Answer in the format that is asked for.", parts)
                s["replies"].append({"text": text, "usage": usage, "usd": loop.usd(model, usage)})
            except loop.Refused as e:
                s["refused"] = str(e)
        save(path, s)
    return s


def drawn(name="test"):
    return read(HERE / f"drawn/kinds-{name}.json")


def enter():
    name = sys.argv[2]
    d, folder = drawn(name), DIR if name == "test" else RESULTS / "kinds-practice"
    claude = loop.client()
    who = {loop.OPUS: claude, SOUND_MODEL: claude if loop.os.environ.get("LOOP_FAKE") else loop.OpenRouter()}
    for kind in ("findings", "tables", "pictures", "clips"):
        loop.run([lambda r=r, kind=kind: read_item(who, folder, kind, r, d) for r in d[kind]], kind)
    if name == "practice":
        for kind in ("findings", "tables", "pictures", "clips"):
            for r in d[kind]:
                got = read(folder / kind / f"{r['id']}.json")
                print(kind, r["id"], "entered", got["entered"], "label", {f: r[f] for f in got["entered"]}, f"{len(got['replies'])} replies")
        return
    for t in SHAPE:
        record(f"{t}_data", t, entered(t), "Entered by a simple reader: one " + SHAPE[t].lower())
    print("entered. Next: kinds.py judge")


def entered(t):
    d = drawn()
    return d["planets"] if t == "planets" else [{**r, **read(DIR / t / f"{r['id']}.json")["entered"]} for r in d[t]]


def record(name, t, rows, about):
    with open(PROJECT / f"data/{name}.csv", "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerows([COLUMNS[t].split()] + [["" if r[c] is None else r[c] for c in COLUMNS[t].split()] for r in rows])
    known = f'name = "{name}"' in (PROJECT / "organum.toml").read_text(encoding="utf-8")
    cmd = [] if known else [f"data/{name}.csv", "--name", name, "--about", about, "--from", "program", "--detail", "benchmarks/loop/kinds.py", "--shape", SHAPE[t]]
    r = subprocess.run(["organum", "record", *cmd], cwd=PROJECT, capture_output=True, text=True)
    if r.returncode:
        raise loop.Stop("organum record failed: " + (r.stdout + r.stderr)[-800:])


# --- where the reader and the label differ ----------------------------------------------------------------------------

def disputes():
    d = drawn()
    return [(t, r, f, e[f]) for t in ("findings", "pictures", "clips") for r, e in zip(d[t], entered(t)) for f in FIELDS[t] if e[f] is not None and e[f] != r[f]]


def judged():
    f = DIR / "judged.jsonl"
    return {j["key"]: j["value"] for j in map(json.loads, f.read_text(encoding="utf-8").splitlines())} if f.exists() else {}


def judge():
    d, todo = drawn(), disputes()
    rng, esc, boxes = random.Random(d["seed"] + 1), records.esc, []
    for t, r, f, e in todo:
        two = [str(r[f]), str(e)]
        rng.shuffle(two)
        item = {"pictures": f"<img src='/{BCCD}JPEGImages/{r['id']}.jpg' width=640>", "clips": f"<audio controls src='/{ESC}audio/{r['id']}'></audio>",
                "findings": f"<p>What happened to <b>{esc(r.get('outcome'))}</b> with <b>{esc(r.get('treatment'))}</b> compared with <b>{esc(r.get('comparison'))}</b>? Count only a statistically significant change.</p>"
                            f"<p><a target=_blank href='/{EI}txt_files/{r.get('paper')}.txt'>The article</a></p>"}[t]
        boxes.append((f"{t}|{r['id']}|{f}", item, {"platelets": "How many platelets?", "white": "How many white cells?", "sound": "Which sound?", "said": ""}[f], two))
    keys = {b[0] for b in boxes}

    class Page(http.server.BaseHTTPRequestHandler):
        def reply(self, code, body, kind="text/html; charset=utf-8"):
            self.send_response(code)
            self.send_header("Content-Type", kind)
            self.end_headers()
            self.wfile.write(body if isinstance(body, bytes) else body.encode())

        def do_GET(self):
            path = self.path.strip("/")
            if path in d["files"]:
                return self.reply(200, get(path, d["files"]).read_bytes(), {"jpg": "image/jpeg", "wav": "audio/wav"}.get(path[-3:], "text/plain; charset=utf-8"))
            a = {k: {"value": v} for k, v in judged().items()}
            self.reply(200, records.shell("Which answer is right?", f"<p>{len(a)} of {len(boxes)} done. The two answers are in random order. If both are wrong, type the right one.</p>"
                                          + "".join(f"<fieldset>{item}{records.box(k, q, 'text', a, two + [records.CANT])}</fieldset>" for k, item, q, two in boxes)))

        def do_POST(self):
            j = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
            if self.headers.get("X-Loop") != "1" or j["key"] not in keys:
                return self.reply(403, "refused")
            with open(DIR / "judged.jsonl", "a", encoding="utf-8") as f:
                f.write(json.dumps({"key": j["key"], "value": str(j["value"]).strip()}) + "\n")
            self.reply(200, "saved")

        def log_message(self, *_):
            pass
    print(f"{len(boxes)} items. Open http://localhost:8765 . Press Ctrl+C when all are done.", flush=True)
    try:
        http.server.HTTPServer(("127.0.0.1", 8765), Page).serve_forever()
    except KeyboardInterrupt:
        print()


def truth(t):
    """The labels after the person's judgement, and the fields that nobody could tell."""
    a, out, unclear = judged(), [], set()
    for r in drawn()[t]:
        r = dict(r)
        for f in FIELDS[t]:
            v = a.get(f"{t}|{r['id']}|{f}")
            if v == records.CANT:
                unclear.add((r["id"], f))
            elif v is not None:
                r[f] = int(v) if t == "pictures" else v.lower()
        out.append(r)
    return out, unclear


# --- the challenges ---------------------------------------------------------------------------------------------------

def rules(t, groups):
    """Every challenge the rule allows for a kind: (English, Lean with TABLE for the records, how to find (right, compared))."""
    def best(rows, name, ok, value, least=False):
        g = {name(r): value(r) for r in rows if ok(r)}
        top = (min if least else max)(g.values(), default=None)
        return [n for n, v in g.items() if v == top], len(g)
    out = []
    if t == "planets":
        limits = [("period", "≥", x, f"a year of at least {x} days") for x in (5, 10, 20)] + [("distance", "≤", x, f"within {x} parsecs") for x in (15, 25, 40)] \
            + [("radius", "≤", x, f"at most {x} times as wide as Jupiter") for x in ("0.1", "0.2", "0.3")] + [("radius", "≥", "0.3", "at least 0.3 times as wide as Jupiter")]
        density = lambda r: F(r["mass"]) / F(r["radius"]) ** 3
        for (f, sign, x, words), (goal, value, least, lean) in itertools.product(limits, [
                ("has the lowest mass for its volume", density, True, "a.mass * (b.radius * b.radius * b.radius) ≤ b.mass * (a.radius * a.radius * a.radius)"),
                ("has the highest mass for its volume", density, False, "b.mass * (a.radius * a.radius * a.radius) ≤ a.mass * (b.radius * b.radius * b.radius)"),
                ("has the longest year", lambda r: F(r["period"]), False, "b.period ≤ a.period"), ("is the heaviest", lambda r: F(r["mass"]), False, "b.mass ≤ a.mass")]):
            ok = lambda r, f=f, sign=sign, x=x: F(r[f]) >= F(x) if sign == "≥" else F(r[f]) <= F(x)
            out.append((f"Among the recorded planets with {words}, which one {goal}?" if words[0] == "a" and words[1] == " " else f"Among the recorded planets that are {words}, which one {goal}?",
                        f"∃ a ∈ TABLE, a.id = n ∧ a.{f} {sign} {x} ∧ ∀ b ∈ TABLE, b.{f} {sign} {x} → {lean}", lambda rows, ok=ok, v=value, l=least: best(rows, lambda r: r["id"], ok, v, l)))
    if t == "findings":
        def exact(rows, want):
            by = collections.defaultdict(collections.Counter)
            for r in rows:
                by[r["paper"]][r["said"]] += 1
            return [p for p, c in by.items() if all(c[w] == k for w, k in want.items())], len(by)
        for i, j in itertools.product(range(4), range(4)):
            if i + j <= 3:
                want = {"increased": i, "decreased": j, "no difference": 3 - i - j}
                out.append((f"Which paper reports exactly {i} of its three outcomes as increased, {j} as decreased and {3 - i - j} as no different?",
                            "n ∈ papers TABLE ∧ " + " ∧ ".join(f"outcomes TABLE n {json.dumps(w)} = {k}" for w, k in want.items()), lambda rows, want=want: exact(rows, want)))
    if t == "pictures":
        known = lambda r: None not in (r["platelets"], r["white"])
        for (words, value, lean), least in itertools.product([
                ("platelets", lambda r: r["platelets"], "x.p"), ("white cells", lambda r: r["white"], "x.w"),
                ("platelets in its pictures with exactly 1 white cell", lambda r: r["platelets"] * (r["white"] == 1), "if x.w = 1 then x.p else 0"),
                ("pictures without a platelet", lambda r: int(r["platelets"] == 0), "if x.p = 0 then 1 else 0"),
                ("pictures with at least 2 platelets", lambda r: int(r["platelets"] >= 2), "if 2 ≤ x.p then 1 else 0"),
                ("pictures with exactly 1 platelet", lambda r: int(r["platelets"] == 1), "if x.p = 1 then 1 else 0"),
                ("cells of both kinds together", lambda r: r["platelets"] + r["white"], "x.p + x.w")], (False, True)):
            def add(rows, value=value, least=least):
                g = {b: sum(value(r) for r in rows if r["batch"] == b and known(r)) for b in dict.fromkeys(r["batch"] for r in rows)}
                return [b for b in g if g[b] == (min if least else max)(g.values())], len(g)
            V = lambda b: f"total TABLE (fun x => {lean}) {b}"
            out.append((f"The pictures come in batches of ten. Which batch has the {'fewest' if least else 'most'} {words}? Leave out pictures with an unknown count.",
                        f"n ∈ batches TABLE ∧ ∀ m ∈ batches TABLE, {V('n' if least else 'm')} ≤ {V('m' if least else 'n')}", add))
    if t == "clips":
        for k in (1, 2):
            for gs in itertools.combinations(sorted(groups), k):
                names = [x for g in gs for x in groups[g]]
                lst = "[" + ", ".join(map(json.dumps, names)) + "]"
                for least in (False, True):
                    def count(rows, names=names, least=least):
                        c = collections.Counter(r["sound"] for r in rows if r["sound"] in names)
                        top = (min if least else max)(c.values(), default=None)
                        return [n for n in c if c[n] == top], len(c)
                    out.append((f"Of these sounds, which one was heard in the {'fewest recordings, but at least one' if least else 'most recordings'}: {', '.join(names)}?",
                                f"n ∈ {lst} ∧ 0 < times TABLE n ∧ ∀ m ∈ {lst}, 0 < times TABLE m → times TABLE {'n' if least else 'm'} ≤ times TABLE {'m' if least else 'n'}", count))
    return out


def challenges():
    """Four a kind, by the seed of the draw, on the records as entered: 3 or more compared, 1 or 2 right answers. One whose
    answer is already taken comes last. If fewer than four of a kind fit, that kind allows one more right answer, and so on
    up to 5 (AMENDMENT.md)."""
    d, out = drawn(), {}
    for t in SHAPE:
        pool = rules(t, d["groups"])
        random.Random(f"{d['seed']} {t}").shuffle(pool)
        rows = entered(t)
        for most in (2, 3, 4, 5):
            fit, seen = [], []
            for en, lean, find in pool:
                right, compared = find(rows)
                if compared >= 3 and 1 <= len(right) <= most:
                    fit.append((sorted(right) in seen, len(fit), {"english": en, "lean": lean, "find": find, "right": right}))
                    seen.append(sorted(right))
            if len(fit) >= 4:
                break
        got = [{"id": f"K{t[:2].upper()}{i}", **c} for i, (_, _, c) in enumerate(sorted(fit, key=lambda x: x[:2])[:4], 1)]
        if len(got) < 4:
            sys.exit(f"{t}: only {len(got)} challenges fit the rule. Stop here and tell Thomas.")
        out[t] = got
    return out


def module(t, suffix):
    return f"LoopTests.Data.{t.capitalize()}_{suffix}"


def questions(cs, suffix, space, name):
    """The challenges on the entered records, or once more on the labels."""
    save(PROJECT / f"LoopTests/{name}.lean", "import LoopTests.KindsWords\n" + "".join(f"import {module(t, suffix)}\n" for t in SHAPE)
         + f"/-! Challenges on other kinds of data. Written by `kinds.py`. -/\nnamespace {space}\n\n" + "\n".join(
             f"/-- {c['english']} -/\ndef {c['id']}.Q (n : String) : Prop :=\n  {c['lean'].replace('TABLE', f'{t}_{suffix}.value')}\n"
             f"instance {c['id']}.dec (n : String) : Decidable ({c['id']}.Q n) := by unfold {c['id']}.Q; infer_instance\n" for t in cs for c in cs[t]) + f"\nend {space}\n")


def show():
    cs = challenges()
    questions(cs, "data", NS, "KindsQuestions")
    print((PROJECT / "LoopTests/KindsWords.lean").read_text(encoding="utf-8") + "\n" + "\n".join(f"{c['id']}. {c['english']}\n    {c['lean'].replace('TABLE', t)}\n" for t in cs for c in cs[t]))


def ask():
    left = len({f"{t}|{r['id']}|{f}" for t, r, f, _ in disputes()} - set(judged()))
    if left:
        sys.exit(f"{left} differences are not judged yet: kinds.py judge")
    cs = challenges()
    questions(cs, "data", NS, "KindsQuestions")
    loop.build("LoopTests.KindsQuestions")
    who, system, jobs = loop.client(), (HERE / "prompts/kinds-solver.md").read_text(encoding="utf-8"), []
    words = "".join((PROJECT / f"LoopTests/{f}.lean").read_text(encoding="utf-8").split("-/\n", 1)[1] for f in ("KindsWords",))
    for t in cs:
        rows, cols = entered(t), COLUMNS[t].split()
        body = "\n".join([",".join(cols)] + [",".join("" if r[c] is None else str(r[c]) for c in cols) for r in rows])
        names = sorted({r[NAME[t]] for r in rows}) if t != "clips" else sorted({x for g in drawn()["groups"].values() for x in g})
        for c in cs[t]:
            q = c["lean"].replace("TABLE", f"{t}_data.value")
            msg = (f"## The question\n{c['english']}\n\n```lean\n/-- the question, for a name n. -/\ndef Q (n : String) : Prop :=\n  {q}\n\n/-- an answer: a name that meets the request. -/\n"
                   f"def Solves (Meets : String → Prop) : Option String → Prop\n  | some d => Meets d\n  | none => ∀ d, ¬ Meets d\n```\n\n## The words\n```lean\n{words}```\n\n## The records\n`{t}_data.value` holds these rows, in this order.\n```\n{body}\n```")
            jobs.append(lambda c=c, msg=msg, names=names: loop.attempt(who, f"kinds/answers/{c['id']}", loop.OPUS, system, msg, c, names, ["LoopTests.KindsQuestions"], f"LoopTests.Answers.{c['id']}Kind", 3))
    loop.run(jobs, "challenges on other kinds of data")


# --- the score --------------------------------------------------------------------------------------------------------

def method(kind):
    import results
    prompt, model = {"paper text": ("text", loop.OPUS), "images": ("image", loop.OPUS), "sound": ("sound", SOUND_MODEL)}.get(kind, (None, None))
    if not prompt:
        return results.method(kind, None, [], 1, None, {"kinds.py": ("get", "table", "draw")}, runner=False)
    return results.method(kind, model, [f"kinds-{prompt}.md"], 2, int(LIMIT * 100), {"kinds.py": ("get", "item_message", "parse", "read_item", "enter")})


def score():
    import results
    cs, lit, opt = challenges(), results.lit, results.opt
    questions(cs, "data", NS, "KindsQuestions")
    say = lambda x: json.dumps(str(x), ensure_ascii=False)
    kinds, lemmas, scored, imports, levels = [], [], [], [], []
    for kind, t in KINDS.items():
        real, unclear = truth(t)
        record(f"{t}_labels", t, real, "What the source shows, after a person's check: one " + SHAPE[t].lower())
        mine = entered(t)
        items = [(f"{r['id']} {f}", say(r[f]), "none" if e[f] is None else f"(some {say(e[f])})", e[f] is not None and e[f] != r[f], e[f] is None) for r, e in zip(real, mine) for f in FIELDS[t]]
        attempts = []
        for c in cs[t]:
            s = read(DIR / f"answers/{c['id']}.json")
            a = {"accepted": s["accepted"], "used": [], "tries": sum(not r["free"] for r in s["replies"]), "cents": math.ceil(100 * sum(r["usd"] for r in s["replies"]) - 1e-9), "holds": None}
            name, recs = s.get("answer"), []
            if s["accepted"]:
                ok = lambda rows: name in c["find"](rows)[0]
                other = [[{**r, f: e[f]} if (r["id"], f) == u else r for r, e in zip(real, mine)] for u in unclear for f in [u[1]]]
                a["holds"] = None if any(ok(x) != ok(real) for x in other) else ok(real)
                key = NAME[t]
                recs = [f"⟨{say(r['id'])}, [" + ", ".join(f"({say(f)}, {opt(None if (r['id'], f) in unclear else e[f] == r[f])})" for f in FIELDS[t]) + "]⟩" for r, e in zip(real, mine) if name in (r[key], e[key])]
            text = f"⟨{lit(a['accepted'])}, [], {a['tries']}, {a['cents']}, [{', '.join(recs)}], {opt(a['holds'])}⟩"
            attempts.append(text)
            if not s["accepted"]:
                scored.append(f"unsolved {text} rfl")
                continue
            imports.append(f"LoopTests.Answers.{c['id']}Kind")
            own, fit = f"(some {json.dumps(name)})", f"Labels.{c['id']}.held"
            if a["holds"] is not None:
                lemmas.append(f"theorem {fit} : {'' if a['holds'] else '¬ '}Solves Labels.{c['id']}.Q {own} := by\n  show {'' if a['holds'] else '¬ '}Labels.{c['id']}.Q {json.dumps(name)}\n  decide +kernel\n")
            no = "fun h => (by cases h)"
            back = {True: f"fun _ => {fit}, {no}", False: f"{no}, fun _ => {fit}", None: f"{no}, {no}"}[a["holds"]]
            scored.append(f"⟨{text},\n    Solves {c['id']}.Q {own}, Solves Labels.{c['id']}.Q {own}, fun _ => ⟨{c['id']}.Kind.certified, {back}⟩⟩")
        kinds.append(f"⟨{say(kind)}, [" + ",\n    ".join(f"⟨{say(i)}, {x}, {y}⟩" for i, x, y, _, _ in items) + f"],\n   {method(kind)},\n   [" + ",\n    ".join(attempts) + "]⟩")
        wrong, blank = sum(i[3] for i in items), sum(i[4] for i in items)
        levels.append((f"level_{t}", f"{kind}: how many values were entered wrongly, and how many as unknown.", f"LevelItems (itemsOf {say(kind)}) {wrong} {blank}"))
    d = drawn()
    tabs = [(r, read(DIR / "tables" / f"{r['id']}.json")["entered"]["said"]) for r in d["tables"]]
    levels.append(("level_tables", "Facts from tables inside papers, entered only: wrong, and unknown.",
                   f"LevelItems tablesInPapers {sum(e is not None and e != r['said'] for r, e in tabs)} {sum(e is None for _, e in tabs)}"))
    questions(cs, "labels", f"{NS}.Labels", "KindsLabels")
    head = ("import LoopTests.Scored\nimport LoopTests.KindsQuestions\nimport LoopTests.KindsLabels\n" + "".join(f"import {i}\n" for i in imports)
            + f"/-! Results of the test on other kinds of data. Written by `kinds.py score`; every line is checked by Lean. -/\nnamespace {NS}.KindsResults\nopen PaperClaims\n\n"
            + "\n".join(lemmas) + "\n/-- each kind: every value entered beside what its source shows, the reader, and the four attempts. -/\ndef kinds : List KindResult :=\n  [" + ",\n   ".join(kinds) + "]\n\n"
            "/-- the values entered for one kind. -/\ndef itemsOf (k : String) : List Item := (kinds.filter (·.kind == k)).flatMap (·.items)\n\n"
            "/-- facts from tables inside papers; no challenge rests on them. -/\ndef tablesInPapers : List Item :=\n  [" + ", ".join(f"⟨{say(r['id'])}, {say(r['said'])}, {'none' if e is None else f'(some {say(e)})'}⟩" for r, e in tabs) + "]\n\n"
            "/-- every attempt with its challenge and the proof of its outcome. -/\ndef scored : List Scored :=\n  [" + ",\n   ".join(scored) + "]\n\n"
            "/-- the results are exactly the attempts that carry such a proof. -/\ntheorem all_backed : scored.map (·.attempt) = kinds.flatMap (·.attempts) := rfl\n\n")
    path, lines, told = PROJECT / "LoopTests/Results/Kinds.lean", [], {}
    save(path, head + f"end {NS}.KindsResults\n")
    loop.build("LoopTests.Results.Kinds")
    for key, about, claim in [("fits", "Each named kind is there once, with at least 100 values and 4 challenges.", "FitsKinds kinds"),
                              ("each_kind_answers", "Every named kind of data, entered by a simple reader, led to an answer that is right to its source.", "EachKindAnswers kinds")] + levels:
        told[key], line = results.decide(key, about, claim, "LoopTests.Results.Kinds", f"{NS}.KindsResults")
        lines.append(line)
        print(f"{'holds' if told[key] else 'FAILS'}: {about}")
    save(path, head + "\n".join(lines) + f"end {NS}.KindsResults\n")
    loop.build("LoopTests.Results.Kinds")
    save(RESULTS / "kinds-claims.json", told)


if __name__ == "__main__":
    held = loop.alone()
    try:
        {"draw": draw, "enter": enter, "judge": judge, "show": show, "ask": ask, "score": score}[sys.argv[1]]()
    except loop.Stop as e:
        sys.exit(f"Stopped: {e}\nNothing is lost. The same command goes on from here.")

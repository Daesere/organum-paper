"""MAT-READ-6b step 5, code only: the measures for the four reads. No model call.

  python3 score6b.py cand     the candidate records of the 25 drawn numbers, per read (match6b.json is picked from this by hand)
  python3 score6b.py words    every new word of every read with its definition (classes6b.json is written from this by hand)
  python3 score6b.py score    every measure, to ~/organum-data/mat-read-5/6b/scores.json, and the paired disagreements
Reads records.json (records6b.py), the replies, compile_*.json, match6b.json and classes6b.json."""
import collections
import difflib
import json
import re
import sys
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "harness"))
from organum_harness import libindex  # noqa: E402

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6b"
READS = ["O1", "O2", "S1", "S2"]
P1, P2 = "2104.10991", "2103.17110"
SLOTS = ("subject", "property", "conditions", "method")
TYPES = dict(zip(SLOTS, "SPCM"))
PROMPTS = json.loads((OUT / "prompts.json").read_text())
KEYS = [x["key"] for x in PROMPTS]
PAPER = {x["key"]: x["paper"] for x in PROMPTS}
L0 = json.loads((OUT / "l0.json").read_text())
BENCH = json.loads((HERE / "bench5a.json").read_text())
NUMS = {(n["paper"], n["id"]): n for n in BENCH["numbers"]}
LIVE = {ln.split(" | ")[1] for ln in BENCH["index"].splitlines()} - set(L0["removed"])
LIVE |= set(L0["unit_words_left"])
REFS = {k: set(v["keys"]) for k, v in L0["papers"].items()}
DRAWN = json.loads((HERE / "draw5i.json").read_text())["numbers"]
SECTION_OF = {i: x["key"] for x in PROMPTS for i in x["ids"]}
TEXT = {(k, i): next(it for it in json.loads((DATA / "5f" / "read_r1" / f"{k}.json").read_text())["items"] if it["id"] == i)["values"][0]["text"]
        for k, i in ((n["paper"], n["id"]) for n in DRAWN)}


def blocks(text, lang):
    found = re.findall(r"^```" + lang + r"[^\n]*\n(.*?)^```", text, re.S | re.M)
    return max(found, key=len) if found else ""


def replies(tag, key):
    return [json.loads(f.read_text()) for f in sorted((OUT / "replies").glob(f"{tag}_{key}.[12].json"))]


def reply_json(tag, key) -> dict:
    js = [b for b in (blocks(j["result"], "json") for j in replies(tag, key)) if b][-1]
    try:
        return json.loads(js)
    except ValueError:
        return json.loads(re.sub(r'\\(?![\\"/bfnrtu])', r"\\\\", js), strict=False)      # LaTeX backslashes in quotes


def letters(s):
    s = re.sub(r"\\(cite|ref|eqref|label)\{[^}]*\}|\\[A-Za-z]+", " ", str(s))
    return re.sub(r"[^a-z]", "", s.lower())


def tokens(s):
    return set(re.findall(r"[a-z]+|\d+", str(s).lower()))


def dec(value, unit) -> Decimal:
    m = re.search(r"Int\.(ofNat|negSucc) (\d+)", value)
    v = int(m[2]) if m[1] == "ofNat" else -(int(m[2]) + 1)
    e = re.search(r"(-?\d+)\)?\s*$", unit)
    return Decimal(v).scaleb(int(e[1]) if e and " " in unit else 0)


def digits(x) -> str:
    """A number's significant digits: the same whatever the unit's scale or the sign."""
    return re.sub(r"[^0-9]", "", str(x)).strip("0")


def parts_of(name) -> list[str]:
    return [x for x in re.split(r"[.\s]+", str(name).strip()) if x]


def entry_for(name: str, entries: list) -> tuple[int | None, bool]:
    """The reply's JSON entry that stands for a Lean record: the one whose `record` is a run of the record's name components (a row
    or pair definition is named by the reply as a whole, its records by field), the longest and latest run first."""
    got = parts_of(name)
    best = None
    for n, e in enumerate(entries):
        want = parts_of(e.get("record", ""))
        for cut in range(len(want)):                          # the reply may spell a namespace the file does not, or leave one out
            w = want[cut:]
            hits = [i for i in range(len(got) - len(w) + 1) if got[i:i + len(w)] == w]
            if hits:
                score = (len(w), hits[-1] + len(w), -cut)
                if best is None or score > best[0]:
                    best = (score, n)
                break
    if not best:
        return None, False
    return best[1], best[0][1] == len(got)                    # exact: the entry's name runs to the end of the record's


def numbers_in(entry) -> set:
    return {digits(x) for x in re.findall(r"\d+(?:\.\d+)?", str((entry.get("fields") or {}).get("value", "")))} - {""}


def entry_match(records: list, entries: list) -> list:
    """For each record its JSON entry: by name where an entry is named as the record; otherwise the first unclaimed entry holding
    the record's number (rows and pairs, whose records the reply names by something else); otherwise the longest run of the name."""
    found = [entry_for(r["name"], entries) for r in records]
    out = [n if exact else None for n, exact in found]
    used = {n for n in out if n is not None}
    for x, r in enumerate(records):
        if out[x] is not None or "Int." not in r["value"]:
            continue
        want = digits(format(abs(dec(r["value"], r["unit"])), "f"))
        mine = tokens(r["name"])
        hits = [n for n, e in enumerate(entries) if n not in used and want in numbers_in(e)]
        if hits:
            out[x] = max(hits, key=lambda n: (len(mine & tokens(entries[n].get("record", ""))), -n))
            used.add(out[x])
    return [n if n is not None else found[x][0] for x, n in enumerate(out)]


def load(tag):
    """{section: [observation]}: each record with the JSON entry that names it."""
    records = json.loads((OUT / "records.json").read_text())[tag]
    out = {}
    for key in KEYS:
        entries = reply_json(tag, key).get("observations") or []
        got = []
        for r, n in zip(records[key], entry_match(records[key], entries)):
            o = entries[n] if n is not None else {}
            v = dec(r["value"], r["unit"]) if "Int." in r["value"] else None
            got.append({"r": r, "o": o, "entry": n, "f": o.get("fields") or {}, "quote": str(o.get("quote", "")), "v": v, "section": key,
                        "digits": digits(format(abs(v), "f")) if v is not None else ""})
        out[key] = got
    return out


def reply_side(tag, obs):
    """The reply's own observation list: how many entries, how many are held by a library record, and the distinct numbers in it."""
    n = held = 0
    numbers = set()
    for key in KEYS:
        entries = reply_json(tag, key).get("observations") or []
        n += len(entries)
        held += len({o["entry"] for o in obs[key] if o["entry"] is not None})
        for e in entries:
            v = str((e.get("fields") or {}).get("value", ""))
            for x in re.findall(r"\d+(?:\.\d+)?", v):
                numbers.add((key, x, letters(e.get("quote", "")) + str(e.get("quote", ""))))
    return {"entries": n, "entries held by a library record": held, "numbers in entry values": len(numbers)}


def new_words(tag) -> dict:
    """{word: (section, the word's text)}"""
    out = {}
    for key in KEYS:
        res = json.loads((OUT / f"compile_{tag}_{key}.json").read_text())
        for w in res["new_words"]:
            out[w] = key
    return out


def word(type_text: str) -> str:
    t = str(type_text).strip()
    if t.startswith("PUnit") or t in ("", "Unit"):
        return "none"
    toks = re.findall(r"[\w']+(?:\.[\w']+)*", t)
    if toks[0] in LIVE:
        return toks[0]
    if toks[0] in ("Prod", "List", "Option", "Sum") or "×" in t:
        hit = [x for x in toks if x in LIVE]
        if hit:
            return hit[0]
    return "new:" + toks[-1 if toks[0] in ("Prod", "List", "Option", "Sum") else 0]


def unit_word(u: str) -> str:
    head = str(u).split(" ")[0].lstrip("(")
    head = "Organum." + head if head.startswith("Materials.") else head
    return head if head in LIVE else "new:" + head


def classes():
    """{"<read>|<new word>": class name}; written by hand: two new words of one class have the same definition."""
    f = HERE / "classes6b.json"
    d = json.loads(f.read_text()) if f.exists() else {}
    return {w: c for c, ws in d.items() for w in ws}


def shown_word(w, tag, cls):
    return "new:" + cls.get(f"{tag}|{w[4:]}", f"{tag}|{w[4:]}") if w.startswith("new:") else w


def candidates(obs, k, i):
    want = digits(TEXT[k, i])
    return [o for o in obs[SECTION_OF[i]] if o["digits"] == want and want]


def cand():
    for tag in READS:
        obs = load(tag)
        print(f"===== {tag}")
        for n in DRAWN:
            k, i = n["paper"], n["id"]
            c = candidates(obs, k, i)
            print(f"{i} \"{TEXT[k, i]}\": {len(c)}")
            for o in c[:12] if len(c) > 1 else []:
                print(f"    {o['r']['name']} | {o['r']['subject'][:60]} | {o['r']['conditions'][:60]} | {o['quote'][:70]}")


def words():
    for tag in READS:
        for key in KEYS:
            res = json.loads((OUT / f"compile_{tag}_{key}.json").read_text())
            if not res["new_words"]:
                continue
            lean = (OUT / f"{tag}_{key}.lean").read_text()
            lines = lean.splitlines()
            import run6b
            spans = {d["name"]: d for d in run6b.libindex.merge.spans(lean)}
            for w in res["new_words"]:
                d = spans.get(w)
                if d is None:
                    print(tag, key, w, "(no span)")
                    continue
                text = "\n".join(lines[d["start"]:d["end"]])
                doc = " ".join(re.findall(r"/--(.*?)-/", text, re.S)).split()
                body = re.sub(r"/-.*?-/|--[^\n]*", "", text, flags=re.S)
                body = re.split(r"\bderiving\b|^instance|^end|^namespace", body, flags=re.M)[0]
                print(f"{tag}|{w} [{key}] :: {' '.join(doc[:22])} :: {' '.join(body.split())[:170]}")


def source_of(o, k):
    """(class of the JSON source field, the reference keys it names)"""
    s = str(o["f"].get("source", "")).strip()
    if not s or re.fullmatch(r"(?i)(this (paper|work|review|article)|present (work|study|paper)|here|(jana|arora)2021|" + re.escape(k) + r"|arxiv:\s*" + re.escape(k) + r")[.]?", s):
        return "own", []
    hit = [t for t in re.split(r"[\s,;\[\]()]+", s) if t.rstrip(".") in REFS[k]]
    hit = [t.rstrip(".") for t in hit]
    if not hit:
        return ("own" if re.match(r"(?i)this (paper|work|review)", s) else "no key"), []
    rest = s
    for h in hit:
        rest = rest.replace(h, " ")
    if len(set(hit)) == 1 and not re.sub(r"[\s,;\[\]().]+", "", rest):
        return "one key", hit[:1]
    return ("one key and text" if len(set(hit)) == 1 else "several keys"), sorted(set(hit))


def pairs(a, b):
    """Observations of two reads of one section matched by value and quote, one to one, best first."""
    scored = []
    for n, x in enumerate(a):
        for m, y in enumerate(b):
            if not x["digits"] == y["digits"] or x["v"] is None:
                continue
            tx, ty = tokens(x["quote"]), tokens(y["quote"])
            lx, ly = letters(x["quote"]), letters(y["quote"])
            j = len(tx & ty) / len(tx | ty) if tx | ty else 0
            if not (j >= 0.25 or (lx and ly and (lx in ly or ly in lx))):
                continue
            about = lambda o: tokens(f"{o['r']['subject']} {o['r']['conditions']} {o['r']['property']} {o['f'].get('about', '')} {o['f'].get('state', '')}")
            p, q = about(x), about(y)
            sim = len(p & q) / len(p | q) if p | q else 0
            scored.append((j + 2 * sim + difflib.SequenceMatcher(None, x["quote"], y["quote"], autojunk=False).ratio(), n, m))
    used_a, used_b, out = set(), set(), []
    for _, n, m in sorted(scored, key=lambda t: (-t[0], t[1], t[2])):
        if n not in used_a and m not in used_b:
            used_a.add(n)
            used_b.add(m)
            out.append((a[n], b[m]))
    return out


FIELDS = (*SLOTS, "unit", "kind", "source key")


def fields_of(o, tag, cls):
    k = PAPER[o["section"]]
    out = {s: shown_word(word(o["r"][TYPES[s]]), tag, cls) for s in SLOTS}
    out["unit"] = o["r"]["si"]                                 # the unit itself (dimension and scale), not its word
    out["kind"] = o["r"]["kind"].split(".")[-1]
    kind, keys = source_of(o, k)
    out["source key"] = "own" if kind == "own" else ",".join(keys) or "no key"
    return out


def agreement(a, b, ta, tb, cls):
    n1 = n2 = matched = 0
    same = collections.Counter()
    for key in KEYS:
        p = pairs(a[key], b[key])
        n1, n2, matched = n1 + len(a[key]), n2 + len(b[key]), matched + len(p)
        for x, y in p:
            fx, fy = fields_of(x, ta, cls), fields_of(y, tb, cls)
            same.update(f for f in FIELDS if fx[f] == fy[f])
    return {"observations": [n1, n2], "matched": matched, "matched share": 2 * matched / (n1 + n2),
            "same": {f: same[f] / matched for f in FIELDS}}


def numbers_recorded(obs):
    total = 0
    for key in KEYS:
        mine, ends = set(), 0
        for o in obs[key]:
            if o["v"] is None:
                continue
            mine.add((abs(o["v"]).normalize(), letters(o["quote"]) + o["quote"]))
            ends += "range" in o["r"]["extent"]
        total += len(mine) + ends
    return total


def cost(tag):
    """As run, and per whole paper: the paper's first call holds the cache write once; the rest scales with the body text."""
    per, tot = {}, collections.Counter()
    for x in PROMPTS:
        for j in replies(tag, x["key"]):
            u = j.get("usage") or {}
            c = per.setdefault(x["paper"], collections.Counter())
            for name, v in (("usd", j.get("total_cost_usd", 0)), ("output", u.get("output_tokens", 0)), ("write", u.get("cache_creation_input_tokens", 0)),
                            ("read", u.get("cache_read_input_tokens", 0)), ("seconds", j.get("seconds", 0)), ("calls", 1)):
                c[name] += v
                tot[name] += v
    return {"total": dict(tot), "by paper": {k: dict(v) for k, v in per.items()}}


def projection(tag):
    """A whole paper's body by one read: the constant part written to the cache once, and everything else scaled by characters of
    text (the formalised sections against the whole body). The write rate is the CLI's (one-hour cache: twice the input price)."""
    rate = {"O": 8e-6, "S": 4e-6}[tag[0]]
    out = {}
    for k in (P1, P2):
        xs = [x for x in PROMPTS if x["paper"] == k]
        text = re.search(r"<paper>\n(.*?)\n</paper>", xs[0]["head"], re.S).group(1)
        if k == P1:
            body = text[re.search(r"^\\section", text, re.M).start():].split(r"\begin{thebibliography}")[0]
        else:
            body = text[text.index("1. INTRO"):text.index("Acknowledgements.")]
        done = sum(len(x["section"]) for x in xs)
        js = [j for x in xs for j in replies(tag, x["key"])]
        head = max(j["usage"].get("cache_creation_input_tokens", 0) for j in js)
        rest = sum(j.get("total_cost_usd", 0) - rate * j["usage"].get("cache_creation_input_tokens", 0) for j in js)
        out[k] = {"body chars": len(body), "formalised chars": done, "usd": head * rate + rest * len(body) / done}
    return out


def kinds_of_words(tag, obs):
    """The read's new declarations by what they are: a unit alias (a library or earlier unit at a scale: not a word), a unit, a record
    type or row container of its own (it holds a source, a record id or records), a word that fills a slot of a record, or a helper."""
    slot = {word(o["r"][TYPES[s]])[4:] for v in obs.values() for o in v for s in SLOTS if word(o["r"][TYPES[s]]).startswith("new:")}
    out = collections.defaultdict(list)
    for key in KEYS:
        res = json.loads((OUT / f"compile_{tag}_{key}.json").read_text())
        lean = (OUT / f"{tag}_{key}.lean").read_text()
        lines = lean.splitlines()
        spans = {d["name"]: d for d in libindex.merge.spans(lean)}
        for w in res["new_words"]:
            d = spans.get(w)
            text = "\n".join(lines[d["start"]:d["end"]]) if d else ""
            body = re.sub(r"/-.*?-/|--[^\n]*", "", text, flags=re.S)
            body = re.split(r"\bderiving\b|^instance|^end|^namespace", body, flags=re.M)[0]
            unit = re.search(r":\s*(Organum\.)?U\b\s*:=", body)
            if unit and "⟨" not in body.split(":=", 1)[1]:
                kind = "unit alias"
            elif unit:
                kind = "unit"
            elif w in slot:
                kind = "slot word"
            elif re.search(r"\b(Source|ObsId|Obs|ErrObs|GObs|ExptObs|CalcObs|SizeObs|GapObs)\b|^structure (Row|TwoReadings|UnitReadings|SourceReadings|Readings|QuantityOrder|OrderOfMagnitude)\b", body, re.M):
                kind = "own record type or container"
            else:
                kind = "helper"
            out[kind].append(w)
    return dict(out)


def score():
    cls = classes()
    match = json.loads((HERE / "match6b.json").read_text())
    obs = {t: load(t) for t in READS}
    out = {"reads": {}}
    for tag in READS:
        rows, tally = [], {s: collections.Counter() for s in SLOTS}
        for n in DRAWN:
            k, i = n["paper"], n["id"]
            c = candidates(obs[tag], k, i)
            pick = match[tag].get(i, c[0]["r"]["name"] if len(c) == 1 else None)
            assert pick or not c, (tag, i, "pick one in match6b.json", [o["r"]["name"] for o in c])
            o = next((o for o in obs[tag][SECTION_OF[i]] if o["r"]["name"] == pick), None)
            assert o or not pick, (tag, i, pick)
            row = {"id": i, "record": pick}
            for s in SLOTS:
                acc = NUMS[k, i]["acceptable"][s]
                w = word(o["r"][TYPES[s]]) if o else None
                ok = bool(o) and ("new" if w.startswith("new:") else w) in acc
                reach = any(a in LIVE or a in ("none", "new") for a in acc)
                row[s] = [w, ok, reach]
                tally[s].update(ok=ok, n=1, reach=reach, ok_reach=ok and reach)
            rows.append(row)
        cited = collections.Counter()
        by_key = collections.defaultdict(set)
        by_id = collections.defaultdict(set)
        for key in KEYS:
            for o in obs[tag][key]:
                kind, keys = source_of(o, PAPER[key])
                cited[kind] += 1
                sid = re.search(r"\d+", o["r"]["source"])
                if kind in ("one key", "one key and text") and sid:
                    by_key[PAPER[key], keys[0]].add(int(sid[0]))
                    by_id[PAPER[key], int(sid[0])].add(keys[0])
        nw = new_words(tag)
        comp = [json.loads((OUT / f"compile_{tag}_{key}.json").read_text()) for key in KEYS]
        out["reads"][tag] = {
            "drawn": rows, "tally": {s: dict(v) for s, v in tally.items()}, "drawn recorded": sum(bool(r["record"]) for r in rows),
            "reply": reply_side(tag, obs[tag]), "numbers": numbers_recorded(obs[tag]), "observations": sum(len(v) for v in obs[tag].values()),
            "cited": dict(cited), "keys": len(by_key), "keys with one Lean source": sum(len(v) == 1 for v in by_key.values()),
            "Lean sources": len(by_id), "Lean sources with one key": sum(len(v) == 1 for v in by_id.values()),
            "new words": kinds_of_words(tag, obs[tag]),
            "first compile ok": sum(c["first_ok"] for c in comp), "final compile ok": sum(c["first_ok"] or bool(c["repaired"]) for c in comp),
            "cost": cost(tag), "projection": projection(tag)}
    out["agreement"] = {arm: agreement(obs[f"{arm}1"], obs[f"{arm}2"], f"{arm}1", f"{arm}2", cls) for arm in "OS"}
    out["agreement, new words never equal"] = {arm: agreement(obs[f"{arm}1"], obs[f"{arm}2"], f"{arm}1", f"{arm}2", {}) for arm in "OS"}
    out["O1 vs S1"] = agreement(obs["O1"], obs["S1"], "O1", "S1", cls)
    diffs = []
    for key in KEYS:
        for x, y in pairs(obs["O1"][key], obs["S1"][key]):
            fx, fy = fields_of(x, "O1", cls), fields_of(y, "S1", cls)
            d = [f for f in FIELDS if fx[f] != fy[f]]
            if d:
                side = lambda o: {"record": o["r"]["name"], "quote": o["quote"], "value": str(o["v"]), **{f: o["r"][TYPES[f]] for f in SLOTS},
                                  "subject value": o["r"]["subject"], "conditions value": o["r"]["conditions"], "method value": o["r"]["method"],
                                  "unit": o["r"]["unit"], "kind": o["r"]["kind"], "source": o["f"].get("source", ""), "extent": o["r"]["extent"]}
                diffs.append({"section": key, "differ": d, "O": side(x), "S": side(y)})
    (OUT / "scores.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))
    (OUT / "disagreements.json").write_text(json.dumps(diffs, indent=1, ensure_ascii=False))
    for tag, r in out["reads"].items():
        print(tag, {a: b for a, b in r.items() if a not in ("drawn", "new words", "cost")})
        print("   new words", {a: len(b) for a, b in r["new words"].items()})
    print(json.dumps(out["agreement"], indent=1))
    print(json.dumps(out["agreement, new words never equal"]))
    print("O1 vs S1", out["O1 vs S1"])
    print(len(diffs), "matched pairs differ")


if __name__ == "__main__":
    {"cand": cand, "words": words, "score": score}[sys.argv[1]]()

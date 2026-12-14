"""MAT-READ-6d steps 5: 6c's field judge and same-meaning judge (Sonnet, prompts unchanged) on the two 6d reads, and every measure.

  python3 -u judge6d.py cand       the candidate records of the 25 drawn numbers (match6d.json is picked from this by hand)
  python3 -u judge6d.py prep       code only: each sampled observation's judge input (6d/items.json)
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge6d.py run    the judge calls
  python3 -u judge6d.py score      code only: 6d/scores.json, the table's numbers and the subject disagreements
The sample is 6c's: the same 25 drawn numbers and 75 observations of 6a. A read's record of a sampled 6a observation is its
partner under 6b's pairing (by number and quote); of a drawn number, the hand pick. 6b-Opus figures come from 6c's saved
verdicts and 6b's records."""
import collections
import json
import os
import random
import re
import sys
from pathlib import Path

import judge6c as J
import score6b

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6d"
READS = ["R1", "R2"]
KEYS, DRAWN, SECTION_OF = score6b.KEYS, score6b.DRAWN, score6b.SECTION_OF


def saved(name):
    return json.loads((OUT / name).read_text())


def replies(tag, key):
    return [json.loads(f.read_text()) for f in sorted((OUT / "replies").glob(f"{tag}_{key}.[12].json"))]


def entries_of(tag, key) -> list:
    js = [b for b in (score6b.blocks(j["result"], "json") for j in replies(tag, key)) if b][-1]
    try:
        d = json.loads(js)
    except ValueError:
        d = json.loads(re.sub(r'\\(?![\\"/bfnrtu])', r"\\\\", js), strict=False)
    return d.get("observations") or []


def load() -> dict:
    records, out = saved("records.json"), {}
    for tag in READS:
        out[tag] = {}
        for key in KEYS:
            entries, got = entries_of(tag, key), []
            for x, (r, n) in enumerate(zip(records[tag][key], score6b.entry_match(records[tag][key], entries))):
                o = entries[n] if n is not None else {}
                v = score6b.dec(r["value"], r["unit"]) if r["value"] else None
                got.append({"r": r, "o": o, "entry": n, "f": o.get("fields") or {}, "quote": str(o.get("quote", "")), "v": v, "section": key,
                            "n": x, "digits": score6b.digits(format(abs(v), "f")) if v is not None else ""})
            out[tag][key] = got
    return out


def cand():
    obs = load()
    for tag in READS:
        print(f"===== {tag}")
        for n in DRAWN:
            k, i = n["paper"], n["id"]
            c = score6b.candidates(obs[tag], k, i)
            print(f"{i} \"{score6b.TEXT[k, i]}\": {len(c)}")
            for o in c[:14] if len(c) > 1 else []:
                print(f"    {o['r']['name']} | {o['r']['subject'][20:110]} | {o['r']['conditions'][:70]} | {o['r']['property'][:30]} | {o['quote'][:70]}")


def drawn_record(obs, tag, n):
    k, i = n["paper"], n["id"]
    c = score6b.candidates(obs[tag], k, i)
    pick = json.loads((HERE / "match6d.json").read_text())[tag].get(i, c[0]["r"]["name"] if len(c) == 1 else None)
    assert pick or not c, (tag, i, "pick one in match6d.json")
    o = next((o for o in obs[tag][SECTION_OF[i]] if o["r"]["name"] == pick), None)
    assert o or not pick, (tag, i, pick)
    return o


def prep():
    obs, a, defs = load(), J.load()["A"], saved("words.json")
    sids = dict.fromkeys(v["sid"] for v in json.loads((J.OUT / "items.json").read_text()).values())
    drawn = {n["id"]: n for n in DRAWN}
    items, missing = {}, collections.Counter()
    partner = {(t, key, x["n"]): y for t in READS for key in KEYS for x, y in score6b.pairs(a[key], obs[t][key])}
    for sid in sids:
        for tag in READS:
            if sid.startswith("drawn:"):
                o = drawn_record(obs, tag, drawn[sid.split(":", 1)[1]])
            else:
                _, key, n = sid.split(":")
                o = partner.get((tag, key, int(n)))
            if o is None or not o["quote"]:
                missing[tag] += 1
                continue
            text, cover = J.item({**o, "r": {**o["r"], "value": o["r"]["full"]}}, tag, defs[tag])
            items[f"{tag}|{sid}"] = {"tag": tag, "sid": sid, "section": o["section"], "name": o["r"]["name"], "text": text, "cover": cover}
    (OUT / "items.json").write_text(json.dumps(items, indent=1, ensure_ascii=False))
    print("sample", len(sids), "| records", collections.Counter(v["tag"] for v in items.values()), "| missing", dict(missing))


def judged():
    """Both judges, from saved replies where there are any."""
    six_c = J.OUT
    J.OUT, J.REPLIES = OUT, OUT / "judge"
    J.REPLIES.mkdir(parents=True, exist_ok=True)
    J.llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    got = J.field_judge(list(saved("items.json")))
    rows, words, asked = J.agreement(load(), saved("words.json"), "R1", "R2")
    J.OUT = six_c                                                  # 6c's records and verdicts are read after this
    return got, rows, words, asked


def run():
    got, rows, _, asked = judged()
    print("field verdicts", len(got), "| pairs", len(rows), "| word pairs asked", asked)


def norm(s: str) -> str:
    s = re.sub(r"\\(mathrm|text|rm|mathbf)\b|[$_{}\\^~]", "", s)
    return re.sub(r"[^a-z0-9]", "", s.lower().replace("₂", "2").replace("₃", "3").replace("₄", "4"))


def content(subject: str) -> frozenset:
    """What identifies a subject, from its value as Lean shows it: its strings and its constructors, the entity's number left out."""
    s = re.sub(r"\bid := \{ id := \d+ \},?", "", subject)
    strings = [norm(x) for x in re.findall(r'"((?:[^"\\]|\\.)*)"', s)]
    rest = re.sub(r'"(?:[^"\\]|\\.)*"', " ", s)
    ctors = [x.split(".")[-1].lower() for x in re.findall(r"(?<![\w:])(?:[\w']+\.)+[a-zA-Z][\w']*", rest)]
    ctors += [x.lower() for x in re.findall(r":=\s*(?:some\s+)?\.?([a-z][\w']*)", rest) if x not in ("none", "some")]
    return frozenset(x for x in strings + ctors if x and x not in ("none", "unstated", "notstated", "unit", "int", "ofnat"))


def same_entity(a: frozenset, b: frozenset) -> str:
    return "same" if a == b else "one more specific" if a and b and (a < b or b < a) else "different"


def measures(obs, rows, a: str, b: str) -> dict:
    """Agreement of two reads over their paired observations; `rows` are the judges' rows, in the pairing's order."""
    pairs = [p for key in KEYS for p in score6b.pairs(obs[a][key], obs[b][key])]
    assert [(x["r"]["name"], y["r"]["name"]) for x, y in pairs] == [(r["a"], r["b"]) for r in rows]
    ent = [same_entity(content(x["r"]["subject"]), content(y["r"]["subject"])) for x, y in pairs]
    ok = ("same", "one more specific", True)
    core = sum(all(r[f] in ok for f in J.CORE) for r in rows)
    strict = sum(all(r[f] in ("same", True) for f in J.CORE) for r in rows)
    return {"observations": [sum(map(len, obs[t].values())) for t in (a, b)],
            "without a number": [sum(o["v"] is None for v in obs[t].values() for o in v) for t in (a, b)], "paired": len(rows),
            "subject": collections.Counter(r["subject"] for r in rows), "entity": collections.Counter(ent),
            "property": collections.Counter(r["property"] for r in rows), "value": sum(r["value"] for r in rows),
            "unit": sum(r["unit"] for r in rows), "core": core, "core strict": strict,
            "core and entity": sum(all(r[f] in ok for f in J.CORE) and e != "different" for r, e in zip(rows, ent))}


def declared(entities: dict, tag: str) -> dict:
    """Per paper, the distinct identifying contents of the entities of a read: those declared by name and those that are a record's
    subject (some are built by a helper inside a record or a list)."""
    out, records = collections.defaultdict(dict), saved("records.json")
    for key in KEYS:
        for e in entities[tag][key] + [r for r in records[tag][key] if r["old"] != "true"]:
            c = frozenset(norm(e[f]) for f in ("formula", "phase", "label") if e[f])
            if c:
                out[score6b.PAPER[key]][c] = None
    return {k: list(v) for k, v in out.items()}


def matched_entities(entities) -> dict:
    """Entities of R1 and R2 matched one to one within a paper: first those with the same content, then those where one holds the
    other's."""
    a, b = declared(entities, "R1"), declared(entities, "R2")
    exact = part = 0
    for k in a:
        left = list(b[k])
        rest = []
        for x in a[k]:
            if x in left:
                left.remove(x)
                exact += 1
            else:
                rest.append(x)
        for x in rest:
            y = next((y for y in left if same_entity(x, y) == "one more specific"), None)
            if y is not None:
                left.remove(y)
                part += 1
    return {"declared": [sum(map(len, a.values())), sum(map(len, b.values()))], "matched, same content": exact,
            "matched, one holds the other": part}


def usd(tag_replies) -> dict:
    c = collections.Counter()
    for j in tag_replies:
        u = j.get("usage") or {}
        c.update({"usd": j.get("total_cost_usd", 0), "calls": 1, "output": u.get("output_tokens", 0), "seconds": j.get("seconds", 0),
                  "write": u.get("cache_creation_input_tokens", 0), "read": u.get("cache_read_input_tokens", 0)})
    return dict(c)


def score():
    got, rows, words, _ = judged()
    obs, items = load(), saved("items.json")
    by = {t: [i for i, v in items.items() if v["tag"] == t] for t in READS}
    old = json.loads((J.OUT / "step4.json").read_text())
    out = {"accuracy": {t: J.accuracy(got, by[t]) for t in READS} | {t: old["accuracy"][t] for t in ("O1", "O2")}}
    old_rows = old["agreement"]["O"]["pairs"]
    out["agreement"] = {"6b": measures(J.load(), old_rows, "O1", "O2"), "6d": measures(obs, rows, "R1", "R2")}
    out["entities"] = matched_entities(saved("entities.json"))
    out["shapes"] = {t: collections.Counter(o["r"]["shape"] for v in obs[t].values() for o in v) for t in READS}
    out["written as Obs"] = {t: sum(o["r"]["old"] == "true" for v in obs[t].values() for o in v) for t in READS}
    rel = saved("relations.json")
    out["relations"] = {t: collections.Counter(re.findall(r"Relation\.(\w+)", " ".join(x for v in rel[t].values() for x in v))) for t in READS}
    comp = {t: [saved(f"compile_{t}_{k}.json") for k in KEYS] for t in READS}
    out["new words"] = {t: sum(len(c["new_words"]) for c in comp[t]) for t in READS}
    out["entities declared"] = {t: sum(len(c["entities"]) for c in comp[t]) for t in READS}
    out["compiled first"] = {t: sum(c["first_ok"] for c in comp[t]) for t in READS}
    out["compiled after repair"] = {t: sum(c["first_ok"] or bool(c["repaired"]) for c in comp[t]) for t in READS}
    out["cost"] = {t: usd([j for k in KEYS for j in replies(t, k)]) for t in READS}
    out["judge cost"] = usd([json.loads(f.read_text()) for f in (OUT / "judge").glob("*.json")])
    out["judged word pairs"] = words
    (OUT / "scores.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))
    for k, v in out.items():
        if k != "judged word pairs":
            print(k, json.dumps(v))
    pairs = [p for key in KEYS for p in score6b.pairs(obs["R1"][key], obs["R2"][key])]
    differ = [(r, x, y) for r, (x, y) in zip(rows, pairs) if r["subject"] == "different"]
    loose = [(r, x, y) for r, (x, y) in zip(rows, pairs) if r["subject"] != "different"
             and same_entity(content(x["r"]["subject"]), content(y["r"]["subject"])) == "different"]
    show = random.Random(0).sample(differ, min(10, len(differ)))
    show += random.Random(0).sample(loose, min(10 - len(show), len(loose)))
    print(f"subject word differs {len(differ)}; word agrees but identifying content differs {len(loose)}")
    for r, x, y in show:
        print(f"--- {r['section']} | \"{x['quote'][:90]}\" | subject {r['subject']}")
        for o in (x, y):
            print(f"    {o['r']['S']} {re.sub(r'id := . id := [0-9]+ .,? ?', '', o['r']['subject'])[:230]}")


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) == 2 else ""
    if mode not in ("cand", "prep", "run", "score"):
        sys.exit(__doc__)
    if mode in ("run", "score") and os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("6d runs on the subscription route only (ORG_ROUTE=sub)")
    {"cand": cand, "prep": prep, "run": run, "score": score}[mode]()

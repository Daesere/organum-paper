"""MAT-READ-7a step 7: records as Lean elaborates them, left/right consistency, vocabulary agreement, core accuracy (6c's field
judge, Sonnet, prompt unchanged) on 30 records per layer, new words and cost.

  python3 -u measure7a.py records            code only: every saved section's records
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u measure7a.py judge [layer ...]   the judge calls, then scores.json
A layer is measured once all its sections are saved. Saved judge replies are not asked again."""
import collections
import json
import os
import random
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal, getcontext
from pathlib import Path

import run7a
import records6d
import run6d
import score6b
import judge6c as J
from organum_harness import llm

getcontext().prec = 50
DATA = run7a.DATA
RECORDS = DATA / "records"
run6d.WORK = run7a.WORK
J.REPLIES = DATA / "judge"
PAPERS = json.loads((DATA / "papers.json").read_text())

LIST = records6d.LIST.replace('row := row.push ("words", ← addWords roots)', '''unless old do
      row := row.push ("block", ← shown e `block)
    row := row.push ("words", ← addWords roots)''').replace('''  if head? == some ``Organum.Relation then''', '''  if head? == some ``Organum.DataBlock then
    let mut row : Array (String × String) := #[("name", name)]
    for f in [`id, `generation, `assignment, `frame] do
      row := row.push (f.toString, ← shown e f)
    emit "BLOCK" row
    return
  if head? == some ``Organum.Relation then''')
assert LIST.count("BLOCK") == 1 and 'push ("block"' in LIST
TEXTS = records6d.TEXTS.replace("m == `Organum.Core.Entity", "m == `Organum.Core.Entity || m == `Organum.Core.Provenance")
assert TEXTS != records6d.TEXTS
records6d.TEXTS = TEXTS


def listing(name: str) -> dict:
    f = RECORDS / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    lean = (run7a.FILES / f"{name}.lean").read_text()
    records6d.LIST = LIST
    blocks = []
    old_check = run7a.WORK.check

    class Tap:                                  # records6d.rows keeps records, entities and relations; blocks are read off too
        @staticmethod
        def check(src, timeout=900):
            ok, out = old_check(src, timeout=timeout)
            blocks.extend(json.loads(m) for m in re.findall(r"@@BLOCK (\{.*?\})@@", out, re.S))
            return ok, out

    import types
    rows = types.FunctionType(records6d.rows.__code__, {**records6d.__dict__, "run6d": types.SimpleNamespace(WORK=Tap)})
    records, entities, relations, words = rows(lean)
    got = {"records": records, "entities": entities, "relations": relations, "words": words, "blocks": blocks}
    f.write_text(json.dumps(got, indent=1, ensure_ascii=False))
    return got


def sections_of(tag: str, key: str) -> list:
    p = PAPERS[key]
    return [f"{tag}_{p['id']}_{i:02d}" for i in range(len(p["sections"]))]


def done(layer: int) -> bool:
    tags = ["L"] if layer == 0 else ["L", "R"]
    return all((run7a.STATE / f"{n}.json").exists() for k, p in PAPERS.items() if p["layer"] == layer for t in tags
               for n in sections_of(t, k))


def reply_json(name: str) -> dict:
    for attempt in (2, 1):
        f = run7a.REPLIES / f"{name}.{attempt}.json"
        if not f.exists():
            continue
        js = score6b.blocks(json.loads(f.read_text())["result"], "json")
        for text in (js, re.sub(r'\\(?![\\"/bfnrtu])', r"\\\\", js)):
            try:
                d = json.loads(text, strict=False)
                if isinstance(d, dict):
                    return d
            except ValueError:
                pass
    return {}


def amounts(r: dict) -> tuple:
    """(dimension, the value's numbers in SI), whatever the unit's scale; a value with no number is its shape and words."""
    si = " ".join(r["si"].split())
    m = re.search(r"mantissa := (\d+)", si)
    e = re.search(r"exp10 := Int\.(ofNat|negSucc) (\d+)", si)
    d = re.search(r"dim := \{(.*?)\}", si)
    exp = (int(e[2]) if e[1] == "ofNat" else -(int(e[2]) + 1)) if e else 0
    nums = [int(n) if s == "ofNat" else -(int(n) + 1) for s, n in re.findall(r"Int\.(ofNat|negSucc) (\d+)", r["full"])]
    if not nums or r["shape"] in ("trend", "category"):
        return ("words", r["shape"], tuple(re.findall(r"[a-z0-9]+", r["full"].lower().replace("organum.value.", ""))))
    if abs(exp) > 1000:                                # an exponent no number could be scaled by: kept beside the value
        return (d[1] if d else si, ("e", exp, *nums))
    scale = Decimal(int(m[1]) if m else 1).scaleb(exp)
    return (d[1] if d else si, tuple((Decimal(n) * scale).normalize() for n in nums))


def plain(s: str) -> str:
    s = re.sub(r"\\(mathrm|text|rm|mathbf|ce)\b", "", s)
    return s.translate(str.maketrans("₀₁₂₃₄₅₆₇₈₉", "0123456789"))


def identity(r: dict) -> tuple:
    return (re.sub(r"[^A-Za-z0-9]", "", plain(r.get("formula", ""))),
            frozenset(re.findall(r"[a-z0-9]+", plain(r.get("phase", "") + " " + r.get("label", "")).lower())))


def same_entity(a: tuple, b: tuple) -> str:
    """'same', 'nest' (one says more) or 'different', from the identifying fields."""
    (f, s), (g, t) = a, b
    if f != g or not (f or (s and t)):
        return "different"
    if s == t:
        return "same"
    return "nest" if (s <= t or t <= s) and (f or (s and t)) else "different"


def load(tag: str, key: str) -> list:
    out = []
    for i, name in enumerate(sections_of(tag, key)):
        got = listing(name)
        entries = reply_json(name).get("observations") or []
        entries = [e for e in entries if isinstance(e, dict)]
        for r, n in zip(got["records"], match_entries(got["records"], entries)):
            o = entries[n] if n is not None else {}
            out.append({"r": r, "quote": str(o.get("quote", "")), "f": o.get("fields") or {}, "entry": n, "section": i, "key": key,
                        "name": name, "amount": amounts(r), "who": identity(r), "defs": got["words"]})
    return out


def match_entries(records: list, entries: list) -> list:
    """6b's matching of records to the reply's JSON entries; a value without a number is matched by name alone."""
    rs = []
    for r in records:
        num = "Int." in r["value"]
        rs.append(r if num else {**r, "value": "", "unit": r.get("unit", "")})
    try:
        return score6b.entry_match(rs, entries)
    except (TypeError, ValueError, ArithmeticError, IndexError):
        return [score6b.entry_for(r["name"], entries)[0] for r in records]


# ---- words
def word_of(type_text: str) -> str:
    t = " ".join(str(type_text).split())
    return "" if t.startswith("PUnit") or t in ("", "Unit") else t


def definitions(type_text: str, defs: dict) -> str:
    seen, todo = [], re.findall(r"[\w']+(?:\.[\w']+)*", type_text)
    while todo:
        n = todo.pop(0)
        if n in defs and n not in seen:
            seen.append(n)
            todo += re.findall(r"[\w']+(?:\.[\w']+)*", re.sub(r"/-.*?-/", " ", defs[n], flags=re.S))
    return "\n\n".join(defs[n] for n in seen)


def judge_call(system: str, user: str, want: str) -> dict:
    j = J.call(system, user)
    p = j["parsed"]
    assert want in p, (want, p)
    return p


def property_verdict(x: dict, y: dict) -> str:
    s, t = word_of(x["r"]["P"]), word_of(y["r"]["P"])
    a, b = definitions(s, x["defs"]), definitions(t, y["defs"])
    if s == t and a == b:
        return "same"
    if not s or not t:
        return "different"
    text = f"## Word A: `{s}`\n\n```lean\n{a}\n```\n\n## Word B: `{t}`\n\n```lean\n{b}\n```\n"
    return judge_call(J.PAIR_PROMPT, text, "verdict")["verdict"]


def pair_up(left: list, right: list) -> list:
    """One-to-one pairs with the same value and unit; the closest first (entity, then property word, then section)."""
    def closeness(x, y):
        return ({"same": 3, "nest": 2, "different": 0}[same_entity(x["who"], y["who"])], word_of(x["r"]["P"]) == word_of(y["r"]["P"]),
                x["section"] == y["section"], len(set(x["quote"].split()) & set(y["quote"].split())))
    by = collections.defaultdict(list)
    for j, y in enumerate(right):
        by[y["amount"]].append(j)
    cands = sorted(((closeness(x, right[j]), i, j) for i, x in enumerate(left) for j in by.get(x["amount"], [])), reverse=True)
    used_l, used_r, out = set(), set(), []
    for c, i, j in cands:
        if i not in used_l and j not in used_r and (c[0] or c[1] or c[2]):
            used_l.add(i)
            used_r.add(j)
            out.append((left[i], right[j]))
    return out


SLOTS = {"entity kind": "S", "property": "P", "conditions": "C", "method": "M"}


def consistency(layer: int) -> dict:
    keys = [k for k, p in PAPERS.items() if p["layer"] == layer]
    pairs, n, per = [], [0, 0], {}
    for k in keys:
        left, right = load("L", k), load("R", k)
        got = pair_up(left, right)
        n[0] += len(left)
        n[1] += len(right)
        pairs += got
        per[k] = {"left": len(left), "right": len(right), "paired": len(got), "pairs_from": len(pairs) - len(got)}
    with ThreadPoolExecutor(8) as ex:
        quantity = list(ex.map(lambda p: property_verdict(*p), pairs))
    rows = []
    for (x, y), q in zip(pairs, quantity):
        row = {"paper": x["key"], "a": x["r"]["name"], "b": y["r"]["name"], "entity": same_entity(x["who"], y["who"]), "quantity": q}
        for slot, f in SLOTS.items():
            s, t = word_of(x["r"][f]), word_of(y["r"][f])
            row[slot] = s == t and definitions(s, x["defs"]) == definitions(t, y["defs"])
        row["unit word"] = x["r"]["unit"] == y["r"]["unit"]
        row["consistent"] = row["entity"] != "different" and q != "different"
        rows.append(row)
    total = sum(n)
    share = lambda c: round(2 * c / total, 3) if total else None
    res = {"records": n, "paired": len(rows), "content consistency": share(sum(r["consistent"] for r in rows)),
           "content consistency, identical entity fields": share(sum(r["consistent"] and r["entity"] == "same" for r in rows)),
           "same value and unit": share(len(rows)),
           "of pairs: entity": collections.Counter(r["entity"] for r in rows),
           "of pairs: quantity": collections.Counter(r["quantity"] for r in rows),
           "of pairs: identical word": {s: round(sum(r[s] for r in rows) / max(1, len(rows)), 3) for s in [*SLOTS, "unit word"]},
           "rows": rows}
    for k, v in per.items():
        mine = rows[v["pairs_from"]:v["pairs_from"] + v["paired"]]
        v["content consistency"] = round(2 * sum(r["consistent"] for r in mine) / max(1, v["left"] + v["right"]), 3)
    res["papers"] = per
    return res


# ---- accuracy
def context(quote: str, section: str) -> str:
    """The stretch of the section around the quote; where the quote is not there word for word, the window sharing most with it."""
    flat = lambda s: re.sub(r"\s+", "", s)
    lines = section.split("\n")
    blocks = ["\n".join(lines[i:i + 24]) for i in range(0, max(1, len(lines) - 12), 8)]
    want = set(J.toks(quote))
    nums = {t for t in want if t[0].isdigit()}

    def score(b):
        have = set(J.toks(b))
        return (flat(quote) in flat(b), len(nums & have) / max(1, len(nums)) + len(want & have) / max(1, len(want)))

    return max(blocks, key=score)


def item(o: dict) -> str:
    r, p = o["r"], PAPERS[o["key"]]
    rec = [f"subject : {r['S']} = {r['subject']}", f"property : {r['P']} = {r['property']}", f"value : {r['full']}", f"unit : {r['unit']}",
           f"method : {r['M']} = {r['method']}", f"conditions : {r['C']} = {r['conditions']}",
           f"source : {o['f'].get('source') or r['source']}", f"(not judged: kind {r['kind']}, extent {r['extent']})"]
    used = "\n\n".join(o["defs"][n] for n in r["words"].split() if n in o["defs"])
    return (f"## The paper ({o['key']})\n\nQuote: {o['quote']}\n\nThe paragraph or table it stands in:\n<context>\n"
            f"{context(o['quote'], p['sections'][o['section']])}\n</context>\n\n## The record\n\n" + "\n".join(rec)
            + f"\n\n## The words the record uses\n\n```lean\n{used}\n```\n")


def numeric(o: dict) -> bool:
    return o["amount"][0] != "words" and bool(o["quote"])


def field_judge(obs: list) -> list:
    def one(o):
        p = judge_call(J.FIELD_PROMPT, item(o), "value")
        return {f: (p.get(f) or {}).get("verdict") for f in J.FIELDS}
    with ThreadPoolExecutor(8) as ex:
        return list(ex.map(one, obs))


def core_right(v: dict) -> bool:
    return all(v[f] in ("right", "empty-ok") for f in J.CORE)


def summarise(verdicts: list) -> dict:
    return {"judged": len(verdicts), "core right": sum(map(core_right, verdicts)),
            "right or empty-ok by field": {f: sum(v[f] in ("right", "empty-ok") for v in verdicts) for f in J.FIELDS},
            "empty but stated": {f: sum(v[f] == "empty-but-stated" for v in verdicts) for f in J.FIELDS}}


def accuracy(layer: int) -> dict:
    pool = [o for k, p in PAPERS.items() if p["layer"] == layer for o in load("L", k) if numeric(o)]
    sample = random.Random(0).sample(pool, min(30, len(pool)))
    verdicts = field_judge(sample)
    return {**summarise(verdicts), "pool": len(pool),
            "sample": [{"paper": o["key"], "name": o["r"]["name"], "quote": o["quote"][:200], "verdicts": v}
                       for o, v in zip(sample, verdicts)]}


def facts(layer: int) -> dict:
    """What needs no judge: cost, calls, compiles, words."""
    keys = [k for k, p in PAPERS.items() if p["layer"] == layer]
    out = {"papers": {}, "cost": 0.0, "calls": 0, "output tokens": 0, "sections": 0, "first ok": 0, "repaired": 0, "failed": 0,
           "claims": 0, "new words": 0, "left records": 0, "blocks": 0}
    for k in keys:
        one = {}
        for t in ["L"] if layer == 0 else ["L", "R"]:
            x = {"cost": 0.0, "output tokens": 0, "calls": 0, "records": 0, "new words": 0, "sections": len(PAPERS[k]["sections"])}
            for name in sections_of(t, k):
                for f in run7a.REPLIES.glob(f"{name}.[12].json"):
                    j = json.loads(f.read_text())
                    x["cost"] += j.get("total_cost_usd", 0)
                    x["output tokens"] += (j.get("usage") or {}).get("output_tokens", 0)
                    x["calls"] += 1
                s = json.loads((run7a.STATE / f"{name}.json").read_text())
                x["new words"] += len(s["new_words"])
                got = listing(name)
                x["records"] += len(got["records"])
                out["blocks"] += len(got["blocks"])
                out["sections"] += 1
                out["first ok"] += bool(s["first_ok"])
                out["repaired"] += bool(s["repaired"])
                out["failed"] += not s["ok"]
                out["claims"] += s["claims"] or 0
            out["cost"] += x["cost"]
            out["calls"] += x["calls"]
            out["output tokens"] += x["output tokens"]
            if t == "L":
                out["new words"] += x["new words"]
                out["left records"] += x["records"]
            one[t] = x
        out["papers"][k] = one
    return out


def main(mode: str, layers: list):
    RECORDS.mkdir(exist_ok=True)
    J.REPLIES.mkdir(exist_ok=True)
    layers = layers or [n for n in sorted({p["layer"] for p in PAPERS.values()}) if done(n)]
    names = [n for k, p in PAPERS.items() if p["layer"] in layers for t in (["L"] if p["layer"] == 0 else ["L", "R"])
             for n in sections_of(t, k)]
    with ThreadPoolExecutor(6) as ex:
        list(ex.map(listing, names))
    print("listed", len(names), "sections")
    if mode != "judge":
        return
    llm.SUB_LOG["path"] = str(DATA / "sub_command.log")
    f = DATA / "scores.json"
    scores = json.loads(f.read_text()) if f.exists() else {}
    for n in layers:
        x = {"facts": facts(n), "accuracy": accuracy(n)}
        if n:
            x["consistency"] = consistency(n)
        scores[str(n)] = x
        f.write_text(json.dumps(scores, indent=1, ensure_ascii=False, default=str))
        print("layer", n, json.dumps({k: v for k, v in x["facts"].items() if k != "papers"}))
        print("layer", n, "accuracy", {k: x["accuracy"][k] for k in ("judged", "core right", "pool")})
        if n:
            print("layer", n, {k: v for k, v in x["consistency"].items() if k not in ("rows",)})


if __name__ == "__main__":
    if sys.argv[1:2] == ["judge"] and os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("the judge runs on the subscription route only (ORG_ROUTE=sub)")
    main(sys.argv[1] if len(sys.argv) > 1 else "records", [int(a) for a in sys.argv[2:]])

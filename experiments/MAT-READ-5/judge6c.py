"""MAT-READ-6c: a field judge (Sonnet) that sees every word's definition, on records of 6a and of the four 6b reads.

  python3 -u judge6c.py prep       code only: the sample and each record's judge input (6c/items.json)
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge6c.py step2      judge the drawn numbers of 6a, compare with the bench key
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u judge6c.py step4      the whole sample, and every differing R1/R2 word pair
Step 2 ended below the brief's 85% bar; planted6c.py (step 2') replaced it and passed, and step 4 followed.
Models are plain callers (llm.sub_command: no tools, empty temp dir). A saved call is never made again."""
import collections
import hashlib
import json
import os
import random
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from decimal import Decimal
from pathlib import Path

import compare6a
import score6b
from organum_harness import llm

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6c"
REPLIES = OUT / "replies"
ARMS = ["A", "O1", "O2", "S1", "S2"]            # A is 6a
FIELDS = ("subject", "property", "value", "unit", "method", "conditions", "source")
VERDICTS = ("right", "wrong", "empty-but-stated", "empty-ok")

FIELD_PROMPT = """You check one record of a materials database against the paper it was taken from.

A record stores one number. Its subject, property, conditions and method are typed values; the types are Lean declarations ("words"), whose definitions and docs are given. Its value is an integer counting the given unit (a unit such as `eV (-2)` is 10^-2 eV, so value 153 means 1.53 eV). Its source says where the paper takes the number from.

Judge seven fields, each against the quote and the paragraph or table it stands in:
- subject: what the number is about.
- property: the quantity the number is.
- value: the integer together with the unit's power of ten gives the paper's number, sign included.
- unit: the physical unit (apart from the power of ten) is the one the paper gives for this number; a plain number has a factor-1 unit.
- method: how the number was obtained.
- conditions: the circumstances under which the number holds.
- source: the paper itself, or the reference the number is taken from.

Judge what the record says, read through the words' definitions, not how you would have named it. Any word, old or new, simple or composite, is right if its definition and the values filled in say what the paper states. Information held in another field of the same record counts: do not fault a field for lacking what another field holds.

Verdicts:
- "right": filled, and what it says is true of this number as the paper states it.
- "wrong": filled, but something it says is false or not supported by the paper, or it leaves out a stated part without which the number's meaning changes.
- "empty-but-stated": the field is empty although the paper states something that belongs in it.
- "empty-ok": the field is empty and the paper states nothing that belongs in it.
A field is empty when its type is PUnit, or when every entry in it is none, an empty string or "unstated". A word type with no entries, shown as `{ }`, is filled: the word itself is the content.

Reply with one JSON object and nothing else:
{"subject": {"verdict": "...", "why": "one line"}, "property": {...}, "value": {...}, "unit": {...}, "method": {...}, "conditions": {...}, "source": {...}}"""

PAIR_PROMPT = """Two readers of the same paper each chose a word (a Lean type, with its doc) to fill the same slot of a record about the same number. Below are word A and word B with their definitions.

Judge whether the two words mean the same kind of thing, going by definitions and docs, not names:
- "same": they stand for the same content; either could replace the other without loss.
- "one more specific": everything one says is something the other can also mean, but one is narrower.
- "different": otherwise.

Reply with one JSON object and nothing else: {"verdict": "same" | "one more specific" | "different", "why": "one line"}"""


def records():
    return json.loads((OUT / "records.json").read_text())


def entries_of(tag, key) -> list:
    if tag != "A":
        return score6b.reply_json(tag, key).get("observations") or []
    return json.loads((DATA / "6a" / f"{key}.json").read_text()).get("observations") or []


def load():
    """score6b.load for all five reads, from 6c's records."""
    out = {}
    for tag, secs in records().items():
        out[tag] = {}
        for key in score6b.KEYS:
            entries = entries_of(tag, key)
            got = []
            for x, (r, n) in enumerate(zip(secs[key], score6b.entry_match(secs[key], entries))):
                o = entries[n] if n is not None else {}
                v = score6b.dec(r["value"], r["unit"]) if "Int." in r["value"] else None
                got.append({"r": r, "o": o, "f": o.get("fields") or {}, "quote": str(o.get("quote", "")), "v": v, "section": key, "n": x,
                            "digits": score6b.digits(format(abs(v), "f")) if v is not None else ""})
            out[tag][key] = got
    return out


def paper_text(k) -> str:
    head = next(x["head"] for x in score6b.PROMPTS if x["paper"] == k)
    return re.search(r"<paper>\n(.*?)\n</paper>", head, re.S).group(1)


def reference_list(k) -> dict:
    head = next(x["head"] for x in score6b.PROMPTS if x["paper"] == k)
    block = re.search(r"<references>\n(.*?)\n</references>", head, re.S).group(1)
    return dict(ln.split(" | ", 1) for ln in block.splitlines() if " | " in ln)


def toks(s) -> list:
    return re.findall(r"[a-z]+|\d+(?:\.\d+)?", str(s).lower().replace("{,}", ""))


def context(k: str, quote: str, section: str) -> tuple[str, float]:
    """(the table or paragraph of the paper that holds the quote, the share of the quote's tokens found in it). Where two fit equally, the
    one in the record's own section: a row such as "MARE (%) 10.5" stands in more than one table."""
    text = paper_text(k)
    want = set(toks(quote))
    nums = {t for t in want if t[0].isdigit()}

    def score(part):
        have = set(toks(part))
        return (len(nums & have) / max(1, len(nums))) + len(want & have) / max(1, len(want))

    if k == "2104.10991":
        blocks, last = [], 0
        for m in re.finditer(r"\\begin\{(table\*?)\}.*?\\end\{\1\}", text, re.S):
            blocks += re.split(r"\n\s*\n", text[last:m.start()]) + [m.group(0)]
            last = m.end()
        blocks += re.split(r"\n\s*\n", text[last:])
        blocks = [b.strip() for b in blocks if b.strip()]
    else:                                   # PDF text: no paragraph marks, so windows of lines, from a table's caption if one is near
        lines = text.splitlines()
        blocks = ["\n".join(lines[i:i + 24]) for i in range(0, len(lines), 6)]
    flat = lambda s: re.sub(r"\s+", "", s)
    best = max(blocks, key=lambda b: (flat(quote) in flat(b), score(b), flat(b) in flat(section), -len(b)))
    if k != "2104.10991":
        at = text.find(best)
        caps = [m.start() for m in re.finditer(r"(?m)^Table \d+\.? ", text[:at + len(best) // 2])]
        if caps and at - caps[-1] < 3000:
            best = text[caps[-1]:at + len(best)]
    return best, len(want & set(toks(best))) / max(1, len(want))


def item(o: dict, tag: str, defs: dict) -> tuple[str, float]:
    k = score6b.PAPER[o["section"]]
    r = o["r"]
    ctx, cover = context(k, o["quote"], next(x["section"] for x in score6b.PROMPTS if x["key"] == o["section"]))
    stated = str(o["f"].get("source", "")) or "(none)"
    refs = reference_list(k)
    cited = [c.strip() for m in re.findall(r"\\cite\{([^}]*)\}", ctx) for c in m.split(",")]
    named = [t.rstrip(".") for t in re.split(r"[\s,;\[\]()]+", stated) if t.rstrip(".") in refs]
    listed = [f"{c} | {refs[c]}" for c in dict.fromkeys(named + cited) if c in refs]
    rec = [f"subject : {r['S']} = {r['subject']}", f"property : {r['P']} = {r['property']}", f"value : {r['value']}", f"unit : {r['unit']}",
           f"method : {r['M']} = {r['method']}", f"conditions : {r['C']} = {r['conditions']}", f"source : {stated}",
           f"(not judged: kind {r['kind']}, extent {r['extent']})"]
    used = "\n\n".join(defs[n] for n in r["words"].split() if n in defs)
    text = (f"## The paper (arXiv {k})\n\nQuote: {o['quote']}\n\nThe paragraph or table it stands in:\n<context>\n{ctx}\n</context>\n\n"
            + (f"Reference list entries named above:\n" + "\n".join(listed) + "\n\n" if listed else "")
            + "## The record\n\n" + "\n".join(rec) + f"\n\n## The words the record uses\n\n```lean\n{used}\n```\n")
    return text, cover


def drawn_record(obs, tag, n):
    """The observation that stands for a drawn number in a read, or None."""
    k, i = n["paper"], n["id"]
    sec = score6b.SECTION_OF[i]
    if tag == "A":
        name = compare6a.MATCH[i]
        return next((o for o in obs[tag][sec] if o["r"]["name"].split(".")[-1] == name), None) if name else None
    c = score6b.candidates(obs[tag], k, i)
    pick = json.loads((HERE / "match6b.json").read_text())[tag].get(i, c[0]["r"]["name"] if len(c) == 1 else None)
    return next((o for o in obs[tag][sec] if o["r"]["name"] == pick), None)


def prep():
    obs, defs = load(), json.loads((OUT / "words.json").read_text())
    drawn = {}
    for n in score6b.DRAWN:
        drawn[n["id"]] = {tag: drawn_record(obs, tag, n) for tag in ARMS}
    taken = {(d["A"]["section"], d["A"]["n"]) for d in drawn.values() if d["A"]}
    pool = [o for key in score6b.KEYS for o in obs["A"][key] if o["quote"] and o["v"] is not None and (key, o["n"]) not in taken]
    partner = {}
    for tag in ARMS[1:]:
        for key in score6b.KEYS:
            for x, y in score6b.pairs(obs["A"][key], obs[tag][key]):
                partner[tag, key, x["n"]] = y
    sample = {f"drawn:{i}": d for i, d in drawn.items()}
    for x in random.Random(0).sample(pool, 75):
        sample[f"rand:{x['section']}:{x['n']}"] = {"A": x, **{t: partner.get((t, x["section"], x["n"])) for t in ARMS[1:]}}
    items, covers = {}, []
    for sid, by in sample.items():
        for tag, o in by.items():
            if o is None or not o["quote"]:
                continue
            text, cover = item(o, tag, defs[tag])
            covers.append(cover)
            items[f"{tag}|{sid}"] = {"tag": tag, "sid": sid, "section": o["section"], "name": o["r"]["name"], "text": text, "cover": cover}
    (OUT / "items.json").write_text(json.dumps(items, indent=1, ensure_ascii=False))
    for tag in ARMS:
        print(tag, "records in sample:", sum(v["tag"] == tag for v in items.values()))
    print("pool", len(pool), "| quote tokens found in context: all", sum(c == 1 for c in covers), "under 0.8:", sum(c < 0.8 for c in covers), "of", len(covers))
    print("input chars", sum(len(v["text"]) for v in items.values()))


def call(system: str, user: str, run: str = "") -> dict:
    """`run` names a separate asking of the same text: its reply is saved apart, so it is a fresh call."""
    f = REPLIES / (hashlib.sha1(((run + "\0" if run else "") + system + "\0" + user).encode()).hexdigest()[:20] + ".json")
    if f.exists():
        return json.loads(f.read_text())
    if llm.STOP.is_set():
        raise RuntimeError("stopped by an earlier limit")
    env = llm.child_env()
    for attempt in (1, 2):
        with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
            sf = Path(sd) / "system.txt"
            sf.write_text(llm.SUB_SYSTEM + "\n\n" + system)
            cmd = llm.sub_command(llm.SONNET, str(sf))
            llm._log_command_once(cmd)
            r = subprocess.run(cmd, input=user, cwd=d, env=env, capture_output=True, text=True, timeout=1200)
        try:
            j = json.loads(r.stdout)
        except ValueError:
            raise RuntimeError(f"no JSON reply (exit {r.returncode}): {(r.stderr or r.stdout)[:500]}")
        if j.get("is_error") or not j.get("result") or llm.LIMIT.search(str(j.get("result"))[:200]):
            llm.STOP.set()
            raise RuntimeError(f"STOPPED: {json.dumps(j)[:700]}")
        try:
            j["parsed"] = llm.parse_json(j["result"])
        except ValueError:
            (REPLIES / f"{f.stem}.bad{attempt}.json").write_text(json.dumps(j, ensure_ascii=False))
            continue
        f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
        return j
    raise RuntimeError(f"two unreadable replies for {f.stem}")


def field_judge(ids: list) -> dict:
    items = json.loads((OUT / "items.json").read_text())
    with ThreadPoolExecutor(8) as ex:
        got = dict(zip(ids, ex.map(lambda i: call(FIELD_PROMPT, items[i]["text"]), ids)))
    out = {}
    for i, j in got.items():
        p = j["parsed"]
        bad = [f for f in FIELDS if p.get(f, {}).get("verdict") not in VERDICTS]
        assert not bad, (i, bad, p)
        out[i] = p
    return out


def step2():
    items = json.loads((OUT / "items.json").read_text())
    ids = [i for i, v in items.items() if v["tag"] == "A" and v["sid"].startswith("drawn:")]
    got = field_judge(ids)
    obs = load()
    cells, table = [], {s: [0, 0] for s in score6b.SLOTS}
    for n in score6b.DRAWN:
        o = drawn_record(obs, "A", n)
        i = f"A|drawn:{n['id']}"
        if o is None or i not in got:
            continue
        for s in score6b.SLOTS:
            w = compare6a.opus_word(o["r"][score6b.TYPES[s]])
            key = compare6a.build5i.key_ok((n["paper"], n["id"]), s, w)
            v = got[i][s]
            judge = v["verdict"] in ("right", "empty-ok")
            table[s][0] += judge == key
            table[s][1] += 1
            cells.append({"id": n["id"], "slot": s, "word": w, "key accepts": key, "judge": v["verdict"], "why": v["why"],
                          "acceptable": score6b.NUMS[n["paper"], n["id"]]["acceptable"][s], "agree": judge == key})
    total = [sum(a for a, _ in table.values()), sum(b for _, b in table.values())]
    (OUT / "step2.json").write_text(json.dumps({"by slot": table, "total": total, "cells": cells}, indent=1, ensure_ascii=False))
    print(table, "total", total, f"{total[0] / total[1]:.1%}")
    for c in cells:
        if not c["agree"]:
            print(f"{c['id']:11} {c['slot']:10} key {'yes' if c['key accepts'] else 'no '} judge {c['judge']:16} {c['word']} :: {c['why']}")


CORE = ("subject", "property", "value", "unit")
AGREE = ("subject", "property", "conditions", "method", "value", "unit", "source")


def is_empty(t: str) -> bool:
    return t.startswith("PUnit") or t in ("Unit", "")


def definitions(type_text: str, defs: dict) -> str:
    """The definitions of every word named in a slot's type, and of the words those definitions name."""
    seen, todo = [], re.findall(r"[\w']+(?:\.[\w']+)+", type_text)
    while todo:
        n = todo.pop(0)
        if n in defs and n not in seen:
            seen.append(n)
            code = re.sub(r"/-.*?-/", " ", defs[n], flags=re.S)
            todo += re.findall(r"[\w']+(?:\.[\w']+)+", code)
    return "\n\n".join(defs[n] for n in seen)


def quantity(r: dict) -> tuple:
    """((dimension, mantissa), the number in SI) of a record: the unit apart from its power of ten, and the value with it."""
    si = " ".join(r["si"].split())
    m = re.search(r"mantissa := (\d+)", si)
    e = re.search(r"exp10 := Int\.(ofNat|negSucc) (\d+)", si)
    exp = (int(e[2]) if e[1] == "ofNat" else -(int(e[2]) + 1)) if e else 0
    v = re.search(r"Int\.(ofNat|negSucc) (\d+)", r["value"])
    n = int(v[2]) if v[1] == "ofNat" else -(int(v[2]) + 1)
    mantissa = int(m[1]) if m else 1
    return (re.search(r"dim := \{(.*?)\}", si)[1], mantissa), Decimal(n * mantissa).scaleb(exp)


def pair_text(type_a, type_b, defs_a, defs_b) -> str:
    one = lambda name, t, d: f"## Word {name}: `{t}`\n\n```lean\n{definitions(t, d)}\n```\n"
    return one("A", type_a, defs_a) + "\n" + one("B", type_b, defs_b)


def agreement(obs, defs, a, b) -> list:
    """For each paired observation of two reads, each field: True/False for code-decided ones, a verdict for judged words."""
    rows, asks = [], {}
    for key in score6b.KEYS:
        for x, y in score6b.pairs(obs[a][key], obs[b][key]):
            row = {"section": key, "a": x["r"]["name"], "b": y["r"]["name"]}
            for slot in score6b.SLOTS:
                s, t = x["r"][score6b.TYPES[slot]], y["r"][score6b.TYPES[slot]]
                if is_empty(s) or is_empty(t):
                    row[slot] = "same" if is_empty(s) and is_empty(t) else "different"
                elif s == t and definitions(s, defs[a]) == definitions(t, defs[b]):
                    row[slot] = "same"
                else:
                    text = pair_text(s, t, defs[a], defs[b])
                    asks[text] = None
                    row[slot] = ("ask", text, s, t)
            (ux, vx), (uy, vy) = quantity(x["r"]), quantity(y["r"])
            row["unit"], row["value"] = ux == uy, vx == vy
            row["source"] = score6b.fields_of(x, a, {})["source key"] == score6b.fields_of(y, b, {})["source key"]
            rows.append(row)
    texts = list(asks)
    with ThreadPoolExecutor(8) as ex:
        replies = list(ex.map(lambda t: call(PAIR_PROMPT, t)["parsed"], texts))
    said = dict(zip(texts, replies))
    pairs_out = []
    for row in rows:
        for slot in score6b.SLOTS:
            if isinstance(row[slot], tuple):
                _, text, s, t = row[slot]
                p = said[text]
                assert p["verdict"] in ("same", "one more specific", "different"), p
                pairs_out.append({"slot": slot, "a": s, "b": t, "verdict": p["verdict"], "why": p["why"]})
                row[slot] = p["verdict"]
    return rows, list({(p["slot"], p["a"], p["b"], p["verdict"], p["why"]): p for p in pairs_out}.values()), len(texts)


def accuracy(got: dict, ids: list) -> dict:
    n = len(ids)
    out = {"records": n}
    for f in FIELDS:
        c = collections.Counter(got[i][f]["verdict"] for i in ids)
        out[f] = {v: c[v] for v in VERDICTS}
    out["core record"] = sum(all(got[i][f]["verdict"] in ("right", "empty-ok") for f in CORE) for i in ids)
    out["all fields"] = sum(all(got[i][f]["verdict"] in ("right", "empty-ok") for f in FIELDS) for i in ids)
    return out


def step4():
    items = json.loads((OUT / "items.json").read_text())
    got = field_judge(list(items))
    by = {t: [i for i, v in items.items() if v["tag"] == t] for t in ARMS}
    common = set.intersection(*[{items[i]["sid"] for i in by[t]} for t in ARMS])
    res = {"verdicts": got, "accuracy": {t: accuracy(got, by[t]) for t in ARMS},
           "common": {t: accuracy(got, [i for i in by[t] if items[i]["sid"] in common]) for t in ARMS}, "agreement": {}}
    obs, defs = load(), json.loads((OUT / "words.json").read_text())
    for arm in "OS":
        rows, judged, asked = agreement(obs, defs, f"{arm}1", f"{arm}2")
        res["agreement"][arm] = {"pairs": rows, "judged words": judged, "asked": asked}
    (OUT / "step4.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
    for t in ARMS:
        a = res["accuracy"][t]
        print(t, a["records"], "core", a["core record"], {f: a[f] for f in FIELDS})
    for arm, x in res["agreement"].items():
        rows = x["pairs"]
        print(arm, len(rows), "asked", x["asked"], {f: collections.Counter(r[f] for r in rows) for f in AGREE})


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) == 2 else ""
    if mode not in ("prep", "step2", "step4"):
        sys.exit(__doc__)
    if mode != "prep" and os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("6c runs on the subscription route only (ORG_ROUTE=sub)")
    REPLIES.mkdir(parents=True, exist_ok=True)
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    {"prep": prep, "step2": step2, "step4": step4}[mode]()

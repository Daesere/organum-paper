"""MAT-READ-6c step 2': the field judge validated by planted errors.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u planted6c.py pick     judge 6a records in seed-0 order until 40 are all-right
  python3 -u planted6c.py make                                             code only: the 40 copies from planted6c.json (by hand)
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u planted6c.py run       fresh calls on the 40 originals and 40 copies, scored
Pass: at least 90% of planted errors flagged in the right field, and at most 10% of originals flagged in any field. The judge
prompt is judge6c.FIELD_PROMPT, unchanged. A call sees one record and nothing that says which kind it is."""
import collections
import json
import os
import random
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import judge6c as J
import score6b
from organum_harness import llm

HERE = Path(__file__).resolve().parent
OUT = J.OUT
# Which verdicts count as catching each kind, fixed before the run. The functional is held in `conditions` in these records.
# A scale error may be flagged under unit or value: the prompt puts the power of ten under value.
TARGET = {"subject": ["subject"], "property": ["property"], "functional or method": ["conditions", "method"], "unit or scale": ["unit", "value"],
          "condition": ["conditions"], "source key": ["source"], "value digit": ["value"]}
KINDS = tuple(TARGET)
FLAG = ("wrong", "empty-but-stated")


def flagged(p: dict) -> list:
    return [f for f in J.FIELDS if p[f]["verdict"] in FLAG]


def pick():
    obs, defs = J.load(), json.loads((OUT / "words.json").read_text())
    pool = [o for key in score6b.KEYS for o in obs["A"][key] if o["quote"] and o["v"] is not None]
    random.Random(0).shuffle(pool)
    got, asked = [], 0
    while len(got) < 40:
        batch = pool[asked:asked + 8]
        texts = [J.item(o, "A", defs["A"])[0] for o in batch]
        with ThreadPoolExecutor(8) as ex:
            replies = list(ex.map(lambda t: J.call(J.FIELD_PROMPT, t)["parsed"], texts))
        for o, t, p in zip(batch, texts, replies):
            asked += 1
            if len(got) < 40 and not flagged(p):
                got.append({"id": f"{o['section']}:{o['n']}", "name": o["r"]["name"], "words": o["r"]["words"].split(), "text": t, "asked": asked})
    (OUT / "picked.json").write_text(json.dumps(got, indent=1, ensure_ascii=False))
    print(len(got), "all-right after", got[-1]["asked"], "records in seed order (pool", len(pool), ")")


def make():
    """planted6c.json: {id: {"kind", "edits": [[old, new]], "add": [words], "drop": [words]}}. An edit
    replaces text in "## The record" only; add and drop change which definitions are shown."""
    picked = json.loads((OUT / "picked.json").read_text())
    plan = json.loads((HERE / "planted6c.json").read_text())
    defs = json.loads((OUT / "words.json").read_text())["A"]
    assert set(plan) == {x["id"] for x in picked}, "one edit per picked record"
    copies = {}
    for x in picked:
        e = plan[x["id"]]
        head, rest = x["text"].split("## The record\n", 1)
        rec, words = rest.split("\n## The words the record uses", 1)
        for old, new in e["edits"]:
            assert rec.count(old) == 1, (x["id"], old, rec)
            rec = rec.replace(old, new)
        if e.get("add") or e.get("drop"):
            names = [n for n in x["words"] if n not in e.get("drop", [])] + e.get("add", [])
            words = "\n\n```lean\n" + "\n\n".join(defs[n] for n in names if n in defs) + "\n```\n"
        copies[x["id"]] = head + "## The record\n" + rec + "\n## The words the record uses" + words
        assert copies[x["id"]] != x["text"]
    (OUT / "copies.json").write_text(json.dumps(copies, indent=1, ensure_ascii=False))
    print(collections.Counter(e["kind"] for e in plan.values()))


def run():
    picked = json.loads((OUT / "picked.json").read_text())
    plan = json.loads((HERE / "planted6c.json").read_text())
    copies = json.loads((OUT / "copies.json").read_text())
    jobs = [("original", x["id"], x["text"]) for x in picked] + [("copy", i, t) for i, t in copies.items()]
    random.Random(0).shuffle(jobs)
    with ThreadPoolExecutor(8) as ex:
        got = list(ex.map(lambda j: J.call(J.FIELD_PROMPT, j[2], run="planted")["parsed"], jobs))
    out = {"copies": [], "originals": []}
    for (which, i, _), p in zip(jobs, got):
        if which == "original":
            out["originals"].append({"id": i, "flagged": {f: p[f] for f in flagged(p)}})
        else:
            e = plan[i]
            out["copies"].append({"id": i, "kind": e["kind"], "edits": e["edits"],
                                  "caught": any(f in TARGET[e["kind"]] for f in flagged(p)), "flagged": {f: p[f] for f in flagged(p)},
                                  "target": {f: p[f] for f in TARGET[e["kind"]]}})
    (OUT / "planted.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))
    for k in KINDS:
        x = [c for c in out["copies"] if c["kind"] == k]
        print(f"{k:22} {sum(c['caught'] for c in x)}/{len(x)}")
    caught = sum(c["caught"] for c in out["copies"])
    flags = [o for o in out["originals"] if o["flagged"]]
    print("caught", caught, "of 40 | originals flagged", len(flags), "of 40 |", "PASS" if caught >= 36 and len(flags) <= 4 else "FAIL")
    for c in out["copies"]:
        if not c["caught"]:
            print("MISSED", c["id"], c["kind"], c["edits"], c["target"])
    for o in flags:
        print("FLAGGED original", o["id"], o["flagged"])


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) == 2 else ""
    if mode not in ("pick", "make", "run"):
        sys.exit(__doc__)
    if mode != "make" and os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("6c runs on the subscription route only (ORG_ROUTE=sub)")
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    {"pick": pick, "make": make, "run": run}[mode]()

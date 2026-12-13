"""MAT-READ-5a, code only (no model call): 4d's stage 2 run again from its saved replies, so that each number has the raw words of
stage 2 (before the definition pass rewrote them), the words each of the three block samples gives it, and the text the model saw.

Every rebuilt prompt is checked against the hash of the prompt 4d sent. Writes ~/organum-data/mat-read-5/5a/stage2_4d.json."""
import copy
import hashlib
import json
import os
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data"
D4D, OUT = DATA / "mat-read-4" / "4d", DATA / "mat-read-5" / "5a"
os.environ["ORG3D_D"] = tempfile.mkdtemp(prefix="replay5a-")
sys.path.insert(0, str(HERE.parent / "MAT-READ-4"))
import run4d  # noqa: E402  (4d's reader class, labels and retired words; puts the harness on sys.path)
from run4c import run3d, run3p  # noqa: E402
from organum_harness import libindex, llm, staged_4b  # noqa: E402

SLOTS = staged_4b.SLOTS
PROMPTS: dict[str, str] = {}             # every prompt rebuilt, for bench5a.py's check that its frozen parts are the sent ones


def replies():
    out = [json.loads(x) for x in (D4D / "replies.jsonl").read_text().splitlines()]
    s2 = [x for x in out if x["stage"] == "s2"]
    numbers = []
    for x in s2:
        try:
            j = llm.parse_json(x["reply"])
        except ValueError:
            continue
        numbers += [o for o in (j.get("numbers") or []) if isinstance(j, dict) and isinstance(o, dict)] if isinstance(j, dict) else []
    return {x["prompt_sha"] for x in s2}, numbers


def sample_words(r, it, sample: dict) -> dict:
    """The slot words one block sample gives a number: its row or column label's word, else the block's method or conditions."""
    base = r.block_id(it["unit"])
    ent = staged_4b.entries_of(sample, base)
    own = str((it.get("block") or {}).get("id") or "")
    b = next((x for x in ent if str(x["block"]) == own), ent[0] if ent else {})
    w = {s: b.get(s) for s in ("method", "conditions")}
    for axis, key, part in staged_4b.AXES:
        slot = staged_4b.norm(b.get(axis))
        found = r.named_cell(it["cells"][0]) if slot in SLOTS and it["cells"] else None
        if found and found[0].get(part):
            word = staged_4b.lookup(b.get(key), found[0][part])
            if word:
                w[slot] = word
    return w


def replay(run_, k, L, known, shas, numbers):
    saved = json.loads((D4D / f"read_{run_}" / f"{k}.before_judge.json").read_text())
    r = run3p.reader(k, run_, libindex.Work(run3d.FROZEN, Path(os.environ["ORG3D_D"]) / run_ / k), run3d.labels_of(run_, k), known=known)
    run3d.adopt_all(r, L)
    votes = saved["log"]["block_votes"]
    was = {i["id"]: i for i in saved["items"]}
    sent, state = [], {"i": 0, "bases": []}
    raw: dict[str, dict] = {}

    def fake(stage, model, prompt):
        sha = hashlib.sha256(prompt.encode()).hexdigest()[:16]
        PROMPTS[sha] = prompt
        sent.append((sha in shas, model, "numbers" if '"numbers": [' in prompt[-600:] else "blocks", len(prompt)))
        ids = [x for x in was if f"\n  {x}: \"" in prompt]
        if sent[-1][2] == "blocks":
            bases = list(dict.fromkeys(r.block_id(was[x]["unit"]) for x in ids))
            i = state["i"] % 3
            state["i"] += 1
            return {"blocks": [e for b in bases if b in votes for e in votes[b]["samples"][i]]}
        out = []
        for x in ids:
            what = was[x].get("what")
            hit = next((o for o in numbers if o.get("item") == x and str(o.get("what") or "")[:300] == what), None)
            if hit is not None and "s2" in was[x]:
                raw[x] = copy.deepcopy(hit)
                out.append(copy.deepcopy(hit))
        return {"numbers": out}

    r.m.json = fake
    r.stage2()
    items = {}
    for it in r.items:
        if it["kind"] != "data" or it["id"] not in raw:
            continue
        u, base = r.units[it["unit"]], r.block_id(it["unit"])
        items[it["id"]] = {
            "unit": it["unit"], "block": base, "table": u["kind"] == "row", "cells": it["cells"], "value": it["values"][0]["text"],
            "role": str(it["s2"].get("role") or "observation"), "what": it["what"],
            "final": {s: (it["s2"].get("words") or {}).get(s) for s in SLOTS},
            "samples": [sample_words(r, it, {str(x["block"]): x for x in votes[base]["samples"][i]}) for i in range(3)] if base in votes else [],
            "context": r.unit_context(it["unit"]), "caption": r._caption_of(it["unit"]), "number_line": r.number_line(it)}
    return r, {"items": items, "sent": sent}


def main():
    shas, numbers = replies()
    L, known = run3d.layer()
    out = {"reads": {}, "methods": {}, "labels": {}}
    for run_ in run3d.RUNS:
        for k in run3d.PAPERS:
            r, res = replay(run_, k, L, known, shas, numbers)
            out["reads"][f"{k}/{run_}"] = res
            out["methods"][k] = r.methods
            out["labels"][f"{k}/{run_}"] = run3d.labels_of(run_, k)
            n = len(res["sent"])
            print(k, run_, f"{sum(x[0] for x in res['sent'])} of {n} prompts as sent;", len(res["items"]), "numbers with a raw answer; models", {x[1] for x in res["sent"]})
    out["index"], out["unit_block"] = r.work.index_lines(members=r.members), r.unit_block()
    out["words"] = {q: {"doc": d["doc"], "module": d["module"]} for q, d in r.work.words().items()}
    out["retired"] = dict(libindex.RETIRED)
    lines = out["index"].splitlines()
    print("index lines", len(lines), "chars", len(out["index"]))
    (OUT / "prompts.json").write_text(json.dumps(PROMPTS, ensure_ascii=False) + "\n")
    (OUT / "stage2_4d.json").write_text(json.dumps(out, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()

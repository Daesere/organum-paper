"""MAT-READ-3r, code only (no model call): what stage 2 would be shown with the 15 nearest index lines per number and slot, on
3q's reads. For each call: items, estimated prompt tokens, index lines. Recall: of the library words 3q's stage 2 chose (the
words in the index; before widening), how many are still shown to the call holding that number.

  python3 -u check3r.py [n lines per slot, default 15]"""
import json
import os
import sys
import tempfile
from pathlib import Path

H = Path.home() / "organum-data" / "mat-read-3"
os.environ["ORG3D_D"] = tempfile.mkdtemp(prefix="check3r-")

import run3p  # noqa: E402  (also puts the harness on sys.path)
from run3p import run3d  # noqa: E402

N = int(sys.argv[1]) if len(sys.argv) > 1 else 15
PAPER = "2104.10991"
run3d.labels_of = lambda run_, k: json.loads((H / "3p" / f"labels_{run_}" / f"{k}.json").read_text())["labels"]
SLOTS = ("subject", "property", "conditions", "method")

L, known = run3d.layer()
for run_ in run3d.RUNS:
    r = run3p.reader(PAPER, run_, L, run3d.labels_of(run_, PAPER), known=known)
    r.index_n, r.batch_tokens, r.batch_items = N, 30000, 50
    idx = r.work.index_lines(members=r.members)
    names = {x.split(" | ")[1] for x in idx.splitlines()}
    old = {i["id"]: i for i in json.loads((H / "3q" / f"read_{run_}" / f"{PAPER}.json").read_text())["items"]}
    pending = [it for it in r.items if it["kind"] == "data" and it["status"] is None]
    total = {s: [0, 0] for s in SLOTS}
    missed: dict[str, int] = {}
    print(run_, "whole index:", len(idx.splitlines()), "lines,", len(idx), "chars;", len(pending), "numbers")
    while pending:
        b = r.next_batch(pending, "", idx)
        pending = pending[len(b):]
        shown = {x.split(" | ")[1] for x in r.index_for(b, idx).splitlines()}
        print(f"  call: {len(b)} numbers, {len(shown)} index lines, ~{len(r.stage2_prompt('', b, idx)) / r.CHARS_PER_TOKEN:.0f} tokens")
        for it in b:
            o = old.get(it["id"]) or {}
            words = dict((o.get("s2") or {}).get("words") or {})
            if o.get("widened"):
                words[o["widened"]["slot"]] = o["widened"]["old"]
            for s in SLOTS:
                if words.get(s) in names:
                    total[s][0] += words[s] in shown
                    total[s][1] += 1
                    if words[s] not in shown:
                        missed[f"{s} {words[s]}"] = missed.get(f"{s} {words[s]}", 0) + 1
    print("  3q's library word still shown:", ", ".join(f"{s} {a}/{b_}" for s, (a, b_) in total.items()))
    print("  missed:", dict(sorted(missed.items(), key=lambda x: -x[1])))

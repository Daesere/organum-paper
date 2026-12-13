"""MAT-READ-3p step 5: 3l's setup (run3d with field lists on and one shared definition pass) from stage 1, on the LaTeX source
where arXiv has one and on the PDF text where it has none.

  python3 -u run3p.py prompts     code only: the first table's blocks of the stage-1 and stage-2 prompts
  ORG_ROUTE=sub python3 -u run3p.py run     stage 1 (3 votes per candidate, Haiku), then run3d's round
Outputs in ~/organum-data/mat-read-3/3p/ (ORG3D_D). Stage-1 labels are saved per read and reused on a resume.
"""
import json
import os
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

D3P = Path.home() / "organum-data" / "mat-read-3" / "3p"
os.environ.setdefault("ORG3D_D", str(D3P))
os.environ.setdefault("ORG3D_CEILING", "1000")                  # 3l's setting: subscription, no projected-cost stop

import run3d  # noqa: E402  (also puts the harness on sys.path)
from step4_3p import latex_of  # noqa: E402
from organum_harness import libindex, llm, staged_3d  # noqa: E402

D = run3d.D
LATEX = {k: latex_of(k) for k in run3d.PAPERS}


def reader(k, run_, work, labels, client=None, known=None):
    return staged_3d.Reader3d(k, run3d.text(k), llm.LLM(client, route=run3d.ROUTE), work, tag=f"S3d{run_}", run=run_,
                              known=dict(known or {}), labels=labels, latex=LATEX[k])


def labels_path(run_, k):
    return D / f"labels_{run_}" / f"{k}.json"


def stage1(run_, k):
    """3 votes per candidate with the broad stage-1 prompt (the one 3l's labels came from)."""
    out = labels_path(run_, k)
    if out.exists():
        return
    r = reader(k, run_, None, {})
    r.items = []
    r.stage1()
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({"labels": {c["id"]: {"label": c["label"], "votes": c["votes"]} for c in r.cands},
                               "stats": r.log["stage1"], "notes": r.log["notes"], "input": "latex" if LATEX[k] else "pdf",
                               "tokens": r.m.snapshot(), "cost_usd": round(r.m.cost(), 4)}) + "\n")
    print("stage1", run_, k, r.log["stage1"], f"${r.m.cost():.3f}", flush=True)


def make_readers(client, L, known, keys, runs):
    def prep(arg):
        run_, k = arg
        work = libindex.Work(run3d.FROZEN, D / "work" / run_ / k)
        r = reader(k, run_, work, run3d.labels_of(run_, k), client, known)
        run3d.adopt_all(r, L)
        return (run_, k), r
    with ThreadPoolExecutor(4) as ex:
        return dict(ex.map(prep, [(r_, k) for r_ in runs for k in keys]))


run3d.labels_of = lambda run_, k: json.loads(labels_path(run_, k).read_text())["labels"]
run3d.make_readers = make_readers


def prompts():
    for k in run3d.PAPERS:
        r = reader(k, "r1", None, {})
        if LATEX[k] is None:
            print(k, "no LaTeX source: PDF path")
            continue
        rows = [c for c in r.cands if c["kind"] == "cell"]
        for uid in ("T3r11", "T5r2"):
            cs = [c for c in rows if c["unit"] == uid]
            chunk = [r.units[uid]]
            units, cl = r._chunk_text(chunk, {uid: cs})
            its = [{"id": f"{c['id']}.v1", "kind": "data", "values": [c["values"][0]], "cells": [c["id"]], "unit": uid,
                    "what": "w", "s2": {"words": {}}} for c in cs[:2]]
            print(f"--- {k} {uid} stage 1\n{units}\n{cl}\n--- stage 2\n[{uid}] {r.unit_context(uid)[:900]}\n{r._caption_of(uid)[:200]}numbers:")
            print("\n".join(r.number_line(it) for it in its))
            print("--- stage 4\n" + "\n".join(r._words_line(it) for it in its[:1]))
        print("methods:", r.methods[:200])


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "prompts":
        prompts()
    elif cmd == "run":
        if run3d.ROUTE != "sub":
            sys.exit("3p runs on the subscription route only (ORG_ROUTE=sub)")
        D.mkdir(parents=True, exist_ok=True)
        llm.SUB_LOG["path"] = str(D / "sub_command.log")
        try:
            with ThreadPoolExecutor(4) as ex:
                list(ex.map(lambda a: stage1(*a), [(r_, k) for r_ in run3d.RUNS for k in run3d.PAPERS]))
        except llm.UsageLimit as e:
            sys.exit(f"USAGE LIMIT in stage 1 ({e}); the labels saved are reused: run the same command again")
        run3d.run(run3d.PAPERS, run3d.RUNS)
    else:
        sys.exit(__doc__)

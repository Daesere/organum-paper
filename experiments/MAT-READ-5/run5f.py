"""MAT-READ-5f: stages 4-6 again on 5e's saved stage 2 and words (2104.10991 and 2103.17110, r1 and r2), with the two 5f changes:
the block unit re-voted from the saved samples (staged_4b.vote) and stage 4's definitions whole, a batch split where they are long
(staged_3d.by_definitions). No stage-2, unit-word or definition-pass call; stage 4's widening runs, as it did in 5e.

A number whose unit the re-vote gives back had no word request of its own in 5e (it was stopped before). It takes the word 5e's
pass made for the same request name in the other read of its paper; with none, it ends "word not definable".

  python3 -u run5f.py check      code only: everything up to stage 4
  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub CLAUDE_CODE_MAX_OUTPUT_TOKENS=64000 python3 -u run5f.py run
Outputs in ~/organum-data/mat-read-5/5f/ (ORG3D_D)."""
import json
import os
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
CHECK = sys.argv[1:] == ["check"]
os.environ.setdefault("ORG3D_D", tempfile.mkdtemp(prefix="check5f-") if CHECK else str(Path.home() / "organum-data" / "mat-read-5" / "5f"))
sys.path.insert(0, str(HERE.parent / "MAT-READ-4"))

import run4d  # noqa: E402  (4c's labels and runner, 4d's retired words; puts the harness on sys.path)
from run4c import labels_of, run3d, run3p  # noqa: E402
from organum_harness import llm, staged_3c, staged_3d, staged_4b, staged_5b  # noqa: E402

E = Path.home() / "organum-data" / "mat-read-5" / "5e"


class Reader5f(staged_5b.Reader5b):
    def __init__(self, key, text, model, work, *, run, **kw):
        super().__init__(key, text, model, work, run=run, **kw)
        self.judge_path = run3d.D / f"judge_{run}" / f"{key}.json"


staged_3d.Reader3d = Reader5f                                    # run3p.reader builds this class


def revote(r, saved) -> list[str]:
    """The block units of 5e's saved samples under 5f's rule, written into the decisions and into the numbers that took the block's."""
    changed = []
    for base, v in saved["log"]["block_votes"].items():
        new, _ = staged_4b.vote([{str(x["block"]): x for x in s} for s in v["samples"]], base)
        for old, d in zip(v["voted"], new):
            if staged_4b.norm(old.get("unit")) == staged_4b.norm(d.get("unit")):
                continue
            bid, n = str(d["block"]), 0
            for it in r.items:
                o = it.get("s2")
                if o and it.get("block", {}).get("id") == bid and staged_4b.norm(o.get("unit")) == staged_4b.norm(old.get("unit")):
                    o.update(unit=d.get("unit"), symbol=d.get("symbol"), unit_from=d.get("unit_from"))
                    if str(d.get("unit_from") or "").lower() == "text":
                        it["unit_from"] = "text"
                    n += 1
            r.decisions[bid].update(unit=d.get("unit"), symbol=d.get("symbol"), unit_from=d.get("unit_from"))
            changed.append(f"{r.key}/{r.run} {bid}: {old.get('unit')} -> {d.get('unit')} ({n} numbers)")
    return changed


def load(r):
    saved = json.loads((E / f"s2_{r.run}" / f"{r.key}.json").read_text())
    r.items, r.new_words, r.decisions, r.log = saved["items"], saved["new_words"], saved["decisions"], saved["log"]
    r.m.tally = {(s, m): t for s, m, t in saved["tally"]}
    changed = revote(r, saved)
    r.propose()
    return changed


def prepare():
    """The readers as 5e had them before stage 4, from its files. Code only."""
    L, known = run3d.layer()
    readers = run3d.make_readers(None, L, known, run3d.PAPERS, run3d.RUNS)
    for r in readers.values():
        for line in load(r):
            print("unit re-voted:", line, flush=True)
    ulog = json.loads((E / "units.json").read_text())
    words = json.loads((E / "words.json").read_text())
    for c, src in [(c, c.get("lean")) for c in ulog["concepts"]] + [(c, c.get("src")) for c in words["concepts"] if not c.get("reuse")]:
        if c.get("ok"):
            ok, out = L.build(c["module"], src)
            if not ok:
                sys.exit(f"5e word {c['concept']} does not compile again: {out[:300]}")
    units3 = [c for f in ("units.json", "units_new.json") if (run3d.C / f).exists() for c in json.loads((run3d.C / f).read_text())["concepts"]]
    known = staged_3c.known_units([{"concepts": units3 + ulog["concepts"]}])
    ucmap = {pid: c["qname"] for c in ulog["concepts"] if c.get("ok") for pid in c["members"]}
    cmap = {pid: (c["qname"] if c["ok"] else None) for c in words["concepts"] for pid in c["members"]}
    borrowed, missing = [], []
    for (run_, k), r in readers.items():
        other = "r2" if run_ == "r1" else "r1"
        for pid, p in r.word_proposals.items():
            if pid not in cmap:
                alt = f"{k}/{other}|{p['name']}"
                (borrowed if cmap.get(alt) else missing).append(pid)
                cmap[pid] = cmap.get(alt)
        r.known = known
        r.apply_units(ucmap)
        run3d.adopt_all(r, L)
        r.apply_words(cmap)
    probe = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in L.own))
    if not probe[0]:
        sys.exit("PROBE FAILED: " + probe[1][:600])
    print(f"words: {len(borrowed)} requests new in 5f take the other read's word, {len(missing)} have none", flush=True)
    return L, readers


def check():
    L, readers = prepare()
    for (run_, k), r in readers.items():
        was = json.loads((E / f"read_{run_}" / f"{k}.json").read_text())
        new, gone = set(r.word_proposals) - set(was["word_proposals"]), set(was["word_proposals"]) - set(r.word_proposals)
        cand = [it for it in r.items if it["kind"] == "data" and it["status"] is None and "s2" in it and not it.get("condition_of")]
        batches = r.batches(cand, size=30)
        parts = [r.by_definitions(b, r.slot_words) for b in batches]
        sizes = [len(r.defs_text(sorted(set().union(*map(r.slot_words, p))))) for ps in parts for p in ps]
        print(k, run_, "word requests: new", len(new), "gone", len(gone), "| records to write", len(cand), "(5e:", len(was["records"]), "written)",
              "| stage-4 calls", len(batches), "->", len(sizes), "| longest definitions", max(sizes))


def run():
    run3d.D.mkdir(parents=True, exist_ok=True)
    llm.CALL_LOG["path"] = str(run3d.D / "calls.jsonl")
    llm.SUB_LOG["path"] = str(run3d.D / "sub_command.log")
    run4d.save_replies(run3d.D / "replies.jsonl")
    mpass, readers, phase = llm.LLM(None, route="sub"), {}, "start"
    try:
        L, readers = prepare()
        phase = "stage 4 (writing)"
        with ThreadPoolExecutor(4) as ex:
            list(ex.map(lambda r: r.write_records(), readers.values()))
        phase = "widening"
        core = next(iter(readers.values())).core_text()
        wide = staged_3d.widen(list(readers.values()), mpass, L, run3d.NS, core, run3d.adopt_all, state=run3d.D / "widen_state.json")
        wide["probe_ok"], wide["probe_out"] = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in L.own))
        (run3d.D / "widen.json").write_text(json.dumps(wide, indent=1, ensure_ascii=False) + "\n")
        if not wide["probe_ok"]:
            sys.exit("PROBE FAILED after widening: " + wide["probe_out"][:600])
        phase = "stages 4-6"
        run3d.finish_all(readers, written=True)
        phase = "done"
    except llm.UsageLimit as e:
        sys.exit(f"USAGE LIMIT ({e}) in {phase}")
    finally:
        total = mpass.cost() + sum(r.m.cost() for r in readers.values())
        (run3d.D / "spend.json").write_text(json.dumps({"route": "sub", "total": 0.0, "pass": round(mpass.cost(), 4), "phase": phase,
                                                        "imputed_with_5e_stage2": round(total, 4)}) + "\n")
        (run3d.D / "pass_tokens.json").write_text(json.dumps({"tokens": mpass.snapshot(), "cost_usd": mpass.cost()}) + "\n")
        print("phase reached:", phase, flush=True)


if __name__ == "__main__":
    if CHECK:
        check()
    elif sys.argv[1:] != ["run"]:
        sys.exit(__doc__)
    elif run3d.ROUTE != "sub":
        sys.exit("5f runs on the subscription route only (ORG_ROUTE=sub)")
    else:
        run()

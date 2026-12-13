"""MAT-READ-3d: the number as the unit (staged_3d.Reader3d), on the 2 papers that lost most in 3c, read twice.

  python3 -u run3d.py dry        code only: build the readers from 3c's labels, print numbers per paper, methods text found, glued cells
  python3 -u run3d.py run        the whole round (one process): stage 2, unit words, one definition pass, stages 4-6, ledger
Haiku 5.5 for stages 2, 4 and 5; Sonnet for definitions, grouping and the judge. 3c's stage-1 labels are reused (no relabelling).
The library is 3b's frozen layer plus 3c's unit words and pass-2 words; 3d's new words go in namespace W3n.
Stop check after the grouping call, before any per-concept definition call: projected total > CEILING stops the run.
Outputs in ~/organum-data/mat-read-3/3d/.
"""
import json
import os
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import libindex, llm, staged_3c, staged_3d, staged_new  # noqa: E402

H = Path.home() / "organum-data"
D3 = H / "mat-read-3"
B = D3 / "3b"
C = D3 / "3c"
D = Path(os.environ["ORG3D_D"]) if os.environ.get("ORG3D_D") else D3 / "3d"
FROZEN = H / "mat-read-1d" / "frozen"
TEXTS = H / "mat-read-1" / "papers"
PAPERS = ["2104.10991", "2103.17110"]          # the 2 papers of 3c's five with the most stage 4-5 losses
RUNS = ("r1", "r2")
NS = "W3n"
CEILING = float(os.environ.get("ORG3D_CEILING", "4.0"))     # projected total at the stop check (imputed $)
HARD = float(os.environ.get("ORG3D_HARD", "5.0"))           # the guard: no call past this
PER_CONCEPT = 0.02                             # imputed $ per Sonnet definition call (3c: 0.0176 plus repairs)
REUSE = bool(os.environ.get("ORG3D_REUSE"))      # stage 2 and the definitions from the earlier run in D; outputs go to D/rerun
OUT = D / "rerun" if REUSE else D
ROUTE = os.environ.get("ORG_ROUTE", "api")                 # read once: "api" (default) or "sub" (claude -p on the subscription); fixed for the run
if ROUTE not in ("api", "sub"):
    sys.exit(f"ORG_ROUTE must be api or sub, not {ROUTE!r}")
RESUME = bool(os.environ.get("ORG3D_RESUME"))                # skip reads already saved in OUT (same route only)
PER_ITEM = float(os.environ.get("ORG3D_PER_ITEM", "0.003"))                              # imputed $ per number or claim for stages 4-6 (3c: $5.18 over about 1,560 items)


def text(k):
    return (TEXTS / f"{k}.txt").read_text()


def labels_of(run_, k):
    res = json.loads((C / f"read_{run_}" / f"{k}.json").read_text())
    return {c["id"]: {"label": c.get("label"), "votes": c.get("votes")} for c in res["cands"]}


def adopt_all(r, layer):
    for f in sorted((layer.work / "Reading").iterdir()):
        if f.name.startswith("W3"):
            link = r.work.work / "Reading" / f.name
            if not link.exists() and not link.is_symlink():
                link.symlink_to(f.resolve())
    r.work.own = list(layer.own)


def layer():
    """3b's frozen layer plus 3c's unit words (first attempt and rerun) and 3c's pass-2 words, as 3c left them."""
    lj3b = json.loads((B / "layer.json").read_text())
    units = json.loads((C / "units.json").read_text())
    units_new = json.loads((C / "units_new.json").read_text()) if (C / "units_new.json").exists() else {"concepts": []}
    pass2 = json.loads((C / "pass2.json").read_text())
    shutil.rmtree(D / "layer_work", ignore_errors=True)
    L = libindex.Work(FROZEN, D / "layer_work")
    for f in sorted((B / "layer_work" / "Reading").glob("W3b*")):
        link = L.work / "Reading" / f.name
        if not link.exists():
            link.symlink_to(f.resolve())
    L.own = list(lj3b["modules"])
    old = C / "layer_work" / "Reading"
    for c, src in [(c, c.get("lean")) for c in units["concepts"] + units_new["concepts"]] + [(c, c.get("src")) for c in pass2["concepts"]]:
        if not c.get("ok"):
            continue
        mod = c["module"]
        if (old / f"{mod}.olean").exists() and (old / f"{mod}.lean").exists():        # as 3c left it: linked, not rebuilt
            for ext in (".lean", ".olean"):
                link = L.work / "Reading" / f"{mod}{ext}"
                if not link.exists():
                    link.symlink_to((old / f"{mod}{ext}").resolve())
            L.own.append(mod)
        else:
            ok, out = L.build(mod, src)
            if not ok:
                sys.exit(f"3c word {c['concept']} does not compile again: {out[:300]}")
    extra = []
    if REUSE:                                       # the earlier run's own unit words and words, rebuilt (no model call)
        ou = json.loads((D / "units.json").read_text())["concepts"] if (D / "units.json").exists() else []
        ow = json.loads((D / "words.json").read_text())["concepts"] if (D / "words.json").exists() else []
        for c, src in [(c, c.get("lean")) for c in ou] + [(c, c.get("src")) for c in ow]:
            if c.get("ok"):
                ok, out = L.build(c["module"], src)
                if not ok:
                    sys.exit(f"3d word {c['concept']} does not compile again: {out[:300]}")
        extra = ou
    known = staged_3c.known_units([{"concepts": units["concepts"] + units_new["concepts"] + extra}])
    return L, known


def make_readers(client, L, known, keys, runs):
    def prep(arg):
        run_, k = arg
        work = libindex.Work(FROZEN, D / "work" / run_ / k)
        r = staged_3d.Reader3d(k, text(k), llm.LLM(client, route=ROUTE), work, tag=f"S3d{run_}", run=run_, known=dict(known),
                               labels=labels_of(run_, k))
        adopt_all(r, L)
        return (run_, k), r
    with ThreadPoolExecutor(4) as ex:
        return dict(ex.map(prep, [(r_, k) for r_ in runs for k in keys]))


def dry(keys, runs):
    """No model: build the readers (needs Lean for the layer), print what the round would read."""
    D.mkdir(parents=True, exist_ok=True)
    L, known = layer()
    rs = make_readers(None, L, known, keys, runs)
    out = {}
    for (run_, k), r in rs.items():
        st = {}
        for it in r.items:
            st[it["kind"] + ":" + str(it["status"])] = st.get(it["kind"] + ":" + str(it["status"]), 0) + 1
        out[f"{k}/{run_}"] = {"numbers": r.log["counts"]["numbers"], "claims": r.log["counts"]["claims"], "labels_missing": r.log["labels_missing"],
                              "methods_chars": r.log["methods_chars"], "glued_cells": len(r.glued), "items_by_kind_status": st}
    (D / "dry.json").write_text(json.dumps(out, indent=1) + "\n")
    print(json.dumps(out, indent=1))


def saved_reads():
    return sorted(str(f.relative_to(OUT)) for f in OUT.glob("read_*/*.json")) if OUT.exists() else []


def pause(phase, keys, runs, why):
    """Usage limit reached: STATUS.md and RESUME.md in the output folder; the reads already saved stay saved."""
    OUT.mkdir(parents=True, exist_ok=True)
    saved = saved_reads()
    (OUT / "STATUS.md").write_text(
        f"# MAT-READ-3d paused at the usage limit\n\n- route: {ROUTE}\n- phase: {phase}\n- reads finished and saved ({len(saved)}): "
        f"{', '.join(saved) or 'none'}\n- saved in {OUT}: the reads above; units.json / words.json / words_state.json if their phase finished\n"
        f"- not saved: anything in progress in the phase above (stage 2 and the definitions are not saved before they finish)\n- limit notice: {why}\n")
    (OUT / "RESUME.md").write_text(
        "# Continue after the reset\n\nSame folder, same route; saved reads are skipped:\n\n```\n"
        f"cd {ROOT} && ORG_ROUTE={ROUTE} ORG3D_RESUME=1 " + (f"ORG3D_D={D} " if os.environ.get("ORG3D_D") else "") +
        f"python3 -u experiments/MAT-READ-3/run3d.py run {','.join(keys)} {','.join(runs)}\n```\n")
    print("USAGE LIMIT: stopped cleanly; see", OUT / "STATUS.md", flush=True)


def run(keys, runs):
    D.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    rt = OUT / "route.txt"
    have = rt.read_text().strip() if rt.exists() else ("api" if saved_reads() else ROUTE)      # reads saved before route.txt existed are API reads
    if have != ROUTE:
        sys.exit(f"{OUT} holds reads from route {have}; this run is {ROUTE}. No mixing in one folder.")
    rt.write_text(ROUTE + "\n")
    done = {(f.parent.name[5:], f.stem) for f in OUT.glob("read_*/*.json")} if RESUME else set()
    if RESUME and all((r_, k) in done for r_ in runs for k in keys):
        return print("nothing to resume: every read is saved")
    readers = {}
    llm.GUARD["limit"], llm.GUARD["spent"] = HARD, 0.0
    if ROUTE == "sub":
        client = None
        llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    else:
        import anthropic
        client = anthropic.Anthropic(max_retries=8)
    mpass = llm.LLM(client, route=ROUTE)
    L, known = layer()
    readers = {rk: r for rk, r in make_readers(client, L, known, keys, runs).items() if (rk[0], rk[1]) not in done}
    phase = "start"
    if REUSE:
        return rerun(readers, mpass)
    try:
        phase = "stage2"
        with ThreadPoolExecutor(4) as ex:
            list(ex.map(lambda r: r.stage2(), readers.values()))
        for r in readers.values():
            r.propose()
        items = {(f"{r.key}/{r.run}", it["id"]): it for r in readers.values() for it in r.items}
        wprops = [p for r in readers.values() for p in r.word_proposals.values()]
        uprops = [p for r in readers.values() for p in r.unit_proposals.values()]
        live = sum(1 for r in readers.values() for it in r.items if it["status"] is None and it["kind"] in ("data", "claim"))
        pre = {"spent_so_far": round(llm.GUARD["spent"], 3), "word_proposals": len(wprops), "unit_proposals": len(uprops), "live_items": live,
               "numbers": {f"{r.key}/{r.run}": r.log["counts"]["numbers"] for r in readers.values()},
               "roles": {f"{r.key}/{r.run}": r.log.get("roles") for r in readers.values()}}
        pre["projected_upper"] = round(pre["spent_so_far"] + (len(wprops) + len(uprops)) * PER_CONCEPT + live * PER_ITEM, 2)
        (D / "precheck.json").write_text(json.dumps(pre, indent=1) + "\n")
        print("PRECHECK", pre, flush=True)

        # ---- unit words (few; one grouping call and one call per unit concept)
        phase = "units"

        def usites(pid):
            p = next(x for x in uprops if x["pid"] == pid)
            return [(p["paper"], iid, items[(p["paper"], iid)]["quote"], items[(p["paper"], iid)]["what"]) for iid in p["sites"]]
        taken = {q.split(".")[-1] for q in L.words()}
        ulog = staged_3c.define_units(uprops, usites, mpass, L, NS, taken) if uprops else {"proposals": 0, "concepts": []}
        ulog["defined"] = sum(bool(c.get("ok")) for c in ulog["concepts"])
        (D / "units.json").write_text(json.dumps(ulog, indent=1, ensure_ascii=False) + "\n")
        units = json.loads((C / "units.json").read_text())["concepts"]
        units_new = json.loads((C / "units_new.json").read_text())["concepts"] if (C / "units_new.json").exists() else []
        known = staged_3c.known_units([{"concepts": units + units_new + ulog["concepts"]}])
        ucmap = {pid: c["qname"] for c in ulog["concepts"] if c.get("ok") for pid in c["members"]}
        for r in readers.values():
            r.known = known
            r.apply_units(ucmap)

        # ---- words: one synchronised definition pass, with the stop check after the grouping call
        phase = "words"

        def sites_of(pid):
            p = next(x for x in wprops if x["pid"] == pid)
            out = []
            for iid in p["sites"]:
                it = items[(p["paper"], iid)]
                libw = [w for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str) and w != "PUnit" and not w.startswith("@")]
                out.append((p["paper"], iid, it["quote"], it["what"], libw, readers[(p["paper"].split("/")[1], p["paper"].split("/")[0])].site_context(it["unit"])))
            return out

        def project(n_new, n_all):
            spent = llm.GUARD["spent"]
            proj = {"concepts_to_define": n_new, "concepts_total": n_all, "per_concept": PER_CONCEPT, "spent_so_far": round(spent, 3),
                    "stages_4_6": round(live * PER_ITEM, 2), "ceiling": CEILING}
            proj["total_projected"] = round(spent + n_new * PER_CONCEPT + live * PER_ITEM, 2)
            proj["go"] = proj["total_projected"] <= CEILING
            (D / "projection.json").write_text(json.dumps(proj, indent=1) + "\n")
            print("PROJECTION", proj, flush=True)
            if not proj["go"]:
                sys.exit("STOPPED BEFORE THE DEFINITIONS: projected total $%.2f passes the ceiling $%.1f (see 3d/projection.json)" % (proj["total_projected"], CEILING))

        core = next(iter(readers.values())).core_text()
        wlog = staged_new.group_and_define(wprops, sites_of, mpass, L, NS, core, state=D / "words_state.json", project=project) if wprops else {"proposals": 0, "concepts": []}
        wlog["probe_ok"], wlog["probe_out"] = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in L.own))
        (D / "words.json").write_text(json.dumps(wlog, indent=1, ensure_ascii=False) + "\n")
        if not wlog["probe_ok"]:
            sys.exit("PROBE FAILED after the definition pass: " + wlog["probe_out"][:600])
        wcmap = {pid: (c["qname"] if c["ok"] else None) for c in wlog["concepts"] for pid in c["members"]}
        for r in readers.values():
            adopt_all(r, L)
            r.apply_words(wcmap)

        # ---- stages 4-6 and the ledger, per read
        phase = "stage 4 (writing)"
        with ThreadPoolExecutor(4) as ex:
            list(ex.map(lambda r: r.write_records(), readers.values()))
        phase = "widening"
        spent = lambda: mpass.cost() + sum(r.m.cost() for r in readers.values())
        before = spent()
        wide = staged_3d.widen(list(readers.values()), mpass, L, NS, core, adopt_all, state=D / "widen_state.json")
        wide["probe_ok"], wide["probe_out"] = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in L.own))
        wide["cost_usd"] = round(spent() - before, 4)
        (D / "widen.json").write_text(json.dumps(wide, indent=1, ensure_ascii=False) + "\n")
        if not wide["probe_ok"]:
            sys.exit("PROBE FAILED after widening: " + wide["probe_out"][:600])
        phase = "stages 4-6"
        finish_all(readers, written=True)
        phase = "done"
    except llm.UsageLimit as e:
        pause(phase, keys, runs, str(e))
    finally:
        sp = {"route": ROUTE, "total": round(llm.GUARD["spent"], 4), "pass": round(mpass.cost(), 4), "phase": phase}
        if ROUTE == "sub":
            sp["imputed_subscription"] = round(mpass.cost() + sum(r.m.cost() for r in readers.values()), 4)
        (D / "spend.json").write_text(json.dumps(sp) + "\n")
        (D / "pass_tokens.json").write_text(json.dumps({"tokens": mpass.snapshot(), "cost_usd": mpass.cost()}) + "\n")
        print("phase reached:", phase, "spend:", sp, flush=True)
        shutil.rmtree(D / "work", ignore_errors=True)


def finish_all(readers, written=False):
    def finish(r):
        r.build_records() if written else r.stage4()
        r.stage5()
        (OUT / f"read_{r.run}").mkdir(parents=True, exist_ok=True)       # checkpoint before the judge (Sonnet, the costly part)
        (OUT / f"read_{r.run}" / f"{r.key}.before_judge.json").write_text(json.dumps(r.result(), indent=1, ensure_ascii=False) + "\n")
        r.stage6()
        r.ledger()
        (OUT / f"read_{r.run}").mkdir(parents=True, exist_ok=True)
        (OUT / f"read_{r.run}" / f"{r.key}.json").write_text(json.dumps(r.result(), indent=1, ensure_ascii=False) + "\n")
        led = r.log["ledger"]
        print("done", r.run, r.key, "numbers", led["numbers"], led["numbers_by_status"], f"${r.m.cost():.3f}", flush=True)
    with ThreadPoolExecutor(4) as ex:
        list(ex.map(finish, readers.values()))


def rerun(readers, mpass):
    """Stages 4-6 again on the earlier run's stage 2 and words (ORG3D_REUSE): no stage-2 or definition call."""
    phase = "stages 4-6 (reuse)"
    try:
        for r in readers.values():
            prev = json.loads((D / f"read_{r.run}" / f"{r.key}.json").read_text())
            r.load_s2(prev)
            print("reused stage 2 for", r.key, r.run, r.log["s2_reused"], "numbers", flush=True)
        live = sum(1 for r in readers.values() for it in r.items if it["status"] is None and it["kind"] in ("data", "claim"))
        proj = {"live_items": live, "projected": round(live * PER_ITEM, 2), "ceiling": CEILING}
        OUT.mkdir(parents=True, exist_ok=True)
        (OUT / "projection.json").write_text(json.dumps(proj, indent=1) + "\n")
        print("PROJECTION", proj, flush=True)
        if proj["projected"] > CEILING:
            sys.exit("STOPPED: projected $%.2f passes the ceiling $%.2f" % (proj["projected"], CEILING))
        finish_all(readers)
        phase = "done"
    except llm.UsageLimit as e:
        pause(phase, sorted({r.key for r in readers.values()}), sorted({r.run for r in readers.values()}), str(e))
    finally:
        sp = {"route": ROUTE, "total": round(llm.GUARD["spent"], 4), "pass": 0.0, "phase": phase}
        OUT.mkdir(parents=True, exist_ok=True)
        (OUT / "spend.json").write_text(json.dumps(sp) + "\n")
        print("phase reached:", phase, "spend:", sp, flush=True)
        shutil.rmtree(D / "work", ignore_errors=True)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    keys = sys.argv[2].split(",") if len(sys.argv) > 2 else PAPERS
    runs = tuple(sys.argv[3].split(",")) if len(sys.argv) > 3 else RUNS
    if cmd == "dry":
        dry(keys, runs)
    elif cmd == "run":
        if ROUTE == "api" and not os.environ.get("ANTHROPIC_API_KEY"):
            sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
        run(keys, runs)
    else:
        sys.exit(__doc__)

"""MAT-READ-3c: four changes against 3b Haiku, on the 5 papers of 3b's Sonnet comparison, read twice.

  python3 -u run3c.py parser     code only: tables the parser missed, recovered (all 20 papers) -> 3c/parser.json
  python3 -u run3c.py run        the whole round on the 5 papers, both reads (one process; checkpoints after each pass)
Ceiling $6 imputed (guard). Haiku 5.5 for stages 1-5, Sonnet for definitions, grouping and the judge. 3b's cached stage-1 labels and
stage-2 words are reused; only the recovered tables' cells are labelled anew. Spend in 3c/spend.json.
"""
import json, os, shutil, sys, traceback
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
for p in ("harness", "experiments/MAT-READ-1", "experiments/MAT-READ-1d"):
    sys.path.insert(0, str(ROOT / p))
from organum_harness import llm, staged, staged_new, staged_3c, libindex, paperparse, candidates  # noqa: E402
from organum_harness.llm import HAIKU  # noqa: E402

H = Path.home() / "organum-data"
D3 = H / "mat-read-3"
B = D3 / "3b"
D0 = D3 / "3c"
D = Path(os.environ["ORG3C_D"]) if os.environ.get("ORG3C_D") else D0       # a smoke test writes elsewhere
FROZEN = H / "mat-read-1d" / "frozen"
TEXTS = H / "mat-read-1" / "papers"
ORDER = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
PAPERS = [e["key"] for e in ORDER if e["kind"] == "paper" and 13 <= e["rank"] <= 32]
CEILING = 12.0                                   # the rerun's own spend (the stopped first attempt cost $6.04, in spend.json)
PROJ_PER_CONCEPT = 0.02                          # imputed $ per Sonnet concept call, measured in the first attempt (3.75/213 calls = 0.0176, plus repairs)
RESERVE = 1.6                                    # estimated cost of the rerun of stages 4-5, the judge, the retry and its judge
RUNS = ("r1", "r2")


def text(k):
    return (TEXTS / f"{k}.txt").read_text()


def parser():
    out = {}
    tot = {}
    for k in PAPERS:
        t = text(k)
        p = paperparse.parse(t)
        q, log = paperparse.recover(t, p)
        c0, c1 = candidates.candidates_broad(p), candidates.candidates_broad(q)
        ids0 = {c["id"] for c in c0}
        log.update(cands_before=len(c0), cands_after=len(c1), new_candidates=len([c for c in c1 if c["id"] not in ids0]),
                   missed_before=candidates.missed_tables(t, p), missed_after=candidates.missed_tables(t, q) if False else None)
        out[k] = log
        for a, b in log.items():
            if isinstance(b, int):
                tot[a] = tot.get(a, 0) + b
    D.mkdir(parents=True, exist_ok=True)
    (D / "parser.json").write_text(json.dumps({"per_paper": out, "total": tot}, indent=1, ensure_ascii=False) + "\n")
    print(tot)


def spend_load():
    f = D / "spend2.json"
    return json.loads(f.read_text()) if f.exists() else {}


def adopt_all(r, layer):
    for f in sorted((layer.work / "Reading").iterdir()):
        if f.name.startswith("W3"):
            link = r.work.work / "Reading" / f.name
            if not link.exists() and not link.is_symlink():
                link.symlink_to(f)
    r.work.own = list(layer.own)


def run(keys_arg=None, runs_arg=None):
    import anthropic
    global RUNS
    if runs_arg:
        RUNS = tuple(runs_arg)
    D.mkdir(parents=True, exist_ok=True)
    sp = spend_load()
    llm.GUARD["limit"], llm.GUARD["spent"] = CEILING, sum(sp.values())
    base = llm.GUARD["spent"]
    client = anthropic.Anthropic(max_retries=8)
    keys = keys_arg or json.loads((B / "sonnet_papers.json").read_text())["chosen"]
    lj3b = json.loads((B / "layer.json").read_text())
    l3b = libindex.Work(FROZEN, B / "layer_work")
    l3b.own = list(lj3b["modules"])
    shutil.rmtree(D / "layer_work", ignore_errors=True)
    L = libindex.Work(FROZEN, D / "layer_work")                      # 3b's frozen layer plus 3c's unit words and second-pass words
    for f in sorted((B / "layer_work" / "Reading").glob("W3b*")):
        link = L.work / "Reading" / f.name
        if not link.exists():
            link.symlink_to(f)
    L.own = list(lj3b["modules"])
    saved_units = json.loads((D0 / "units.json").read_text())         # the first attempt's unit pass, reused
    for c in saved_units["concepts"]:
        if c.get("ok"):
            good, outp = L.build(c["module"], c["lean"])
            if not good:
                sys.exit(f"saved unit word {c['concept']} does not compile again: {outp[:300]}")
    known0 = staged_3c.known_units([saved_units])
    mpass = llm.LLM(client)
    readers: dict = {}
    phase = "start"
    try:
        # ---- prepare: cached labels, recovered tables, new cells, unit choice
        def prep(arg):
            run_, k = arg
            pre = json.loads((B / f"read_{run_}_pre" / f"{k}.json").read_text())
            work = libindex.Work(FROZEN, D / "work" / run_ / k)
            r = staged_3c.Reader3c(k, text(k), llm.LLM(client), work, tag=f"S3c{run_}", run=run_, known=dict(known0))
            adopt_all(r, L)
            r.load_pre(pre)
            r.read_new()
            r.propose()
            r.stage2_units()
            r.reject_dimless()
            return (run_, k), r

        phase = "prep"
        with ThreadPoolExecutor(6) as ex:
            readers = dict(ex.map(prep, [(r_, k) for r_ in RUNS for k in keys]))
        print("prep done:", {f"{a}/{b}": (len(r.items), len(r.new_cands)) for (a, b), r in readers.items()}, flush=True)

        # ---- pass 1: unit words, one definition pass for both reads
        phase = "units"
        uprops = [p for r in readers.values() for p in r.unit_proposals.values()]
        items = {(f"{r.key}/{r.run}", it["id"]): it for r in readers.values() for it in r.items}

        def usites(pid):
            p = next(x for x in uprops if x["pid"] == pid)
            return [(p["paper"], iid, items[(p["paper"], iid)]["quote"], items[(p["paper"], iid)]["what"]) for iid in p["sites"]]

        taken = {q.split(".")[-1] for q in L.words()}
        ulog = staged_3c.define_units(uprops, usites, mpass, L, "W3d", taken) if uprops else {"proposals": 0, "concepts": []}
        ulog["defined"] = sum(bool(c.get("ok")) for c in ulog["concepts"])
        (D / "units_new.json").write_text(json.dumps(ulog, indent=1, ensure_ascii=False) + "\n")
        allu = {"concepts": saved_units["concepts"] + ulog["concepts"]}
        known = staged_3c.known_units([allu])
        cmap = {pid: c["qname"] for c in ulog["concepts"] if c.get("ok") for pid in c["members"]}
        for r in readers.values():
            r.known = known
            r.apply_units(cmap)
            r.reject_dimless()
            adopt_all(r, L)
        print("units: saved", len(saved_units["concepts"]), "concepts reused; new proposals", ulog["proposals"], "new concepts", len(ulog["concepts"]),
              "defined", ulog.get("defined"), "dimless rejections", sum(len(getattr(r, "dimless_rejected", [])) for r in readers.values()), flush=True)

        # ---- stages 4-5
        phase = "stage45"

        def s45(r):
            r.stage4()
            r.stage5()

        with ThreadPoolExecutor(6) as ex:
            list(ex.map(s45, readers.values()))
        for r in readers.values():
            r.hist["after45"] = {it["id"]: it["status"] for it in r.items}
        for r in readers.values():
            (D / "work_ckpt").mkdir(exist_ok=True)
            (D / "work_ckpt" / f"{r.run}_{r.key}.json").write_text(json.dumps({"after45": r.hist["after45"], "missing": r.missing, "claims_missing": r.claims_missing,
                                                                               "dimless_rejected": getattr(r, "dimless_rejected", [])}, ensure_ascii=False))
        print("stage 4-5 done; missing reports:", sum(len(r.missing) + len(r.claims_missing) for r in readers.values()), flush=True)

        # ---- pass 2: the words stages 4 and 5 report missing
        phase = "pass2"
        props = {}
        for r in readers.values():
            pap = f"{r.key}/{r.run}"
            for iid, ms in list(r.missing.items()) + list(r.claims_missing.items()):
                for slot, name, desc in ms:
                    pid = f"{pap}|{name}"
                    p = props.setdefault(pid, {"pid": pid, "paper": pap, "name": name, "slot": slot or "other", "description": desc, "depends_on": [], "sites": []})
                    if iid not in p["sites"]:
                        p["sites"].append(iid)
        proposals = list(props.values())

        def sites_of(pid):
            p = props[pid]
            out = []
            for iid in p["sites"]:
                it = items[(p["paper"], iid)]
                libw = [w for w in ((it.get("s2") or {}).get("words") or {}).values() if isinstance(w, str) and w not in ("PUnit", "none") and not w.startswith("@")]
                out.append((p["paper"], iid, it["quote"], it["what"], libw))
            return out

        def project(n_new, n_all):
            spent = llm.GUARD["spent"]
            proj = {"concepts_to_define": n_new, "concepts_total": n_all, "per_concept": PROJ_PER_CONCEPT, "pass2_projected": round(n_new * PROJ_PER_CONCEPT, 2),
                    "spent_so_far": round(spent, 2), "reserve": RESERVE, "ceiling": CEILING}
            proj["total_projected"] = round(spent + proj["pass2_projected"] + RESERVE, 2)
            proj["go"] = proj["total_projected"] <= CEILING
            (D / "projection.json").write_text(json.dumps(proj, indent=1) + "\n")
            print("PROJECTION", proj, flush=True)
            if not proj["go"]:
                sys.exit("STOPPED BEFORE PASS 2: projected total $%.2f passes the ceiling $%.1f; no definition call made (see 3c/projection.json)" % (proj["total_projected"], CEILING))

        plog = staged_new.group_and_define(proposals, sites_of, mpass, L, "W3c", next(iter(readers.values())).core_text(), state=D / "pass2_state.json", project=project)
        plog["probe_ok"], plog["probe_out"] = L.check("import Organum\n" + "".join(f"import Reading.{x}\n" for x in [m_ for m_ in L.own]))
        (D / "pass2.json").write_text(json.dumps(plog, indent=1, ensure_ascii=False) + "\n")
        if not plog["probe_ok"]:
            sys.exit("PROBE FAILED after the second pass: " + plog["probe_out"][:600])
        pmap = {pid: c["qname"] if c["ok"] else None for c in plog["concepts"] for pid in c["members"]}
        print("pass 2:", plog["proposals"], "proposals,", len(plog["concepts"]), "concepts,", plog.get("defined"), "defined", flush=True)

        # ---- rerun stages 4-5 on the affected items only
        phase = "rerun"

        def rerun(r):
            pap = f"{r.key}/{r.run}"
            adopt_all(r, L)
            aff_d, aff_c = [], []
            for iid, ms in list(r.missing.items()) + list(r.claims_missing.items()):
                it = next(x for x in r.items if x["id"] == iid)
                ok = True
                for slot, name, desc in ms:
                    q = pmap.get(f"{pap}|{name}")
                    if q:
                        it["s2"]["words"][slot or "other"] = q
                    else:
                        ok = False
                it["rescue2"] = True
                if ok:
                    it["status"] = None
                    (aff_d if it["kind"] == "data" else aff_c).append(it["id"])
            r.hist["affected"] = aff_d + aff_c
            if aff_d:
                r.stage4(only=set(aff_d))
            if aff_c:
                keep = {x["id"]: x["status"] for x in r.items if x["kind"] == "claim" and x["id"] not in aff_c}
                for iid in keep:
                    next(x for x in r.items if x["id"] == iid)["status"] = "__skip__"
                old = [c for c in r.claims if c["item"] not in aff_c]
                r.claims = []
                r.stage5()
                r.claims = old + r.claims
                for iid, s in keep.items():
                    next(x for x in r.items if x["id"] == iid)["status"] = s

        with ThreadPoolExecutor(6) as ex:
            list(ex.map(rerun, readers.values()))

        # ---- stage 6, judge retry, ledger
        phase = "stage6"

        def finish(r):
            r.stage6()
            first = {}
            for rec in r.records:
                first.setdefault(rec["item"], []).append(r.flagged(rec))
            r.hist["flagged_first"] = sorted(i for i, f in first.items() if all(f))
            diff = {}
            for rec in r.records:
                if rec.get("verdict") == "different":
                    diff.setdefault(rec["item"], []).append(rec.get("why", ""))
            r.hist["retried"] = sorted(diff)
            if diff:
                its = {x["id"]: x for x in r.items}
                for iid in diff:
                    its[iid]["retry"] = True
                reasons = {iid: " ".join(w for w in ws if w)[:600] for iid, ws in diff.items()}
                for iid in diff:
                    its[iid]["status"] = None
                r.stage4(only=set(diff), reasons=reasons)
                r.stage6()
            import collections
            uc = collections.Counter()
            for rec in r.records:
                sp_, hd_ = r.span_of(rec)
                try:
                    uc[staged_3c.unit_error(rec, sp_, hd_, known)] += 1
                except Exception:
                    uc["unchecked"] += 1
            r.hist["unit_check_records_written"] = dict(uc)
            r.ledger()
            res = r.result()
            res.update({"run": r.run, "hist": r.hist, "missing": r.missing, "claims_missing": r.claims_missing, "recovery": r.recovery,
                        "new_cands": r.new_cands, "unit_proposals": r.unit_proposals, "tokens": r.m.snapshot(), "cost_usd": r.m.cost(),
                        "labels_new": r.log.get("labels_new"), "known_units": {k: v for k, v in known.items()}})
            (D / f"read_{r.run}").mkdir(exist_ok=True)
            (D / f"read_{r.run}" / f"{r.key}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False) + "\n")
            led = r.log.get("ledger", {})
            print("done", r.run, r.key, "items", led.get("items_in"), "rec", led.get("record"), "closes", led.get("closes"), f"${r.m.cost():.3f}", flush=True)

        with ThreadPoolExecutor(6) as ex:
            list(ex.map(finish, readers.values()))
    finally:
        sp = spend_load()
        sp["run"] = round(sp.get("run", 0) + llm.GUARD["spent"] - base, 4)
        (D / "spend2.json").write_text(json.dumps(sp) + "\n")
        (D / "pass_tokens.json").write_text(json.dumps({"tokens": mpass.snapshot(), "cost_usd": mpass.cost()}) + "\n")
        print("phase reached:", phase, "spend:", sp, flush=True)
        shutil.rmtree(D / "work", ignore_errors=True)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "parser":
        parser()
    elif cmd == "run":
        if not os.environ.get("ANTHROPIC_API_KEY"):
            sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
        run(sys.argv[2].split(",") if len(sys.argv) > 2 else None, sys.argv[3].split(",") if len(sys.argv) > 3 else None)
    else:
        sys.exit(__doc__)

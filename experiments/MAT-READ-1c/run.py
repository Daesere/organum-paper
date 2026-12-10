"""MAT-READ-1c: as 1b, with the library shown as an index (and a lookup tool), reuse-first sources, papers that must use library words,
and a stricter merge gate.

Usage: python3 -I run.py STAGE with STAGE one of
  sources   the 12 defining sources in order (redacted texts), one at a time, each seeing the earlier ones;
            then merge, then the coverage call (which of the seven topics have a definition)
  layers    the 20 papers, layer by layer (up to 8 at once), a merge after each layer
  rerun     papers 13, 17, 21, 25, 29 again on the library each saw the first time (snapshots)
Needs `anthropic`, ANTHROPIC_API_KEY, lake. Everything under ~/organum-data/mat-read-1b/.
"""
import json, os, re, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness")); sys.path.insert(0, str(HERE)); sys.path.insert(0, str(ROOT / "experiments" / "MAT-READ-1"))
from organum_harness import formalise, reader, records  # noqa: E402
import datacheck, grounding, merge  # noqa: E402
from lib import Lib  # noqa: E402

D1b = Path.home() / "organum-data" / "mat-read-1c"
DSRC = Path.home() / "organum-data" / "mat-read-1b" / "screen" / "sources_redacted"
D1 = Path.home() / "organum-data" / "mat-read-1"
ORDER_ALL = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
SOURCES = [e for e in ORDER_ALL if e["kind"] == "source"]
PAPERS = [e for e in ORDER_ALL if e["kind"] == "paper" and 13 <= e["rank"] <= 32]
RERUN = [13, 17, 21, 25, 29]
SNAP = {0: D1b / "snap_after_sources", 1: D1b / "snap_after_layer1", 2: D1b / "snap_after_layer2"}


def smod(e):
    return f"S{e['rank']:02d}_" + re.sub(r"\W", "_", e["key"])


def pmod(e):
    return "P" + e["key"].replace(".", "_")


def usage_sum(us):
    return {k: sum(u[k] for u in us) for k in ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")}


def merge_stage(name, client, lib):
    groups, use, dropped = merge.detect(client, lib)
    rows, uses = merge.apply(client, lib, groups, ROOT, D1b / "work_backup")
    out = {"stage": name, "groups_proposed": len(groups), "groups_dropped_invalid": len(dropped), "merges": rows,
           "tokens": usage_sum([use] + uses), "cost_usd": formalise.cost([use] + uses)}
    (D1b / "merges").mkdir(exist_ok=True)
    (D1b / "merges" / f"{name}.json").write_text(json.dumps(out, indent=1) + "\n")
    n_ok = sum(r["status"] == "merged" for row in rows for r in row["replaced"])
    print(f"merge after {name}: {len(groups)} groups, {n_ok} files' definitions merged, ${out['cost_usd']:.4f}", flush=True)
    for row in rows:
        print("  ", row["concept"], "| kept", row["kept"], "|", [(r["member"], r["status"]) for r in row["replaced"]], flush=True)
    return out


def do_sources(client, base):
    lib = Lib(D1b / "lib", ROOT)
    out = D1b / "runs_sources"; out.mkdir(exist_ok=True)
    for e in SOURCES:
        f = out / f"{e['key']}.json"
        if f.exists():
            continue
        text = (DSRC / f"{e['key']}.txt").read_text()
        r = formalise.formalise(text, base, ROOT, client, lean_path=str(lib.root), instruction=formalise.WORDS_INSTRUCTION_1C,
                                words=True, index_text=merge.index_lines(lib, 1), tool_fn=merge.definition_fn(lib, 1))
        rec = {"rank": e["rank"], "source": e["key"], "module": smod(e), "compiled": r["ok"], "repairs": r["repairs"],
               "truncations": r["truncations"], "tokens": usage_sum(r["attempts"]), "cost_usd": formalise.cost(r["attempts"]),
               "not_fitting": r["attempts"][-1].get("not_fitting", []), "final_lean": r["final_lean"],
               "declarations": merge.decls(r["final_lean"]) if r["final_lean"] else [],
               "attempts": [{k: v for k, v in a.items() if k != "reply"} for a in r["attempts"]]}
        if r["ok"]:
            ok, msg = lib.add({"module": smod(e), "kind": "source", "key": e["key"], "rank": e["rank"], "layer": 0}, r["final_lean"])
            rec["added"] = ok
            used = records.reuse(r["final_lean"], ROOT, str(lib.root)) if ok else []
            own_types = {n for n, _ in merge.decls(r["final_lean"])}
            reused = set()
            for m, n in used:       # a constructor or projection counts as its type
                parent = n.rsplit(".", 1)[0]
                declared = {q for q, _ in merge.decls(lib.text(m.removeprefix("Reading.")))}
                reused.add((m, parent if parent in declared else n))
            rec["imports"] = re.findall(r"^import Reading\.(\w+)", r["final_lean"], re.M)
            rec["new_words"] = len([1 for n, k in merge.decls(r["final_lean"]) if k in ("structure", "inductive", "class", "def", "abbrev")])
            rec["new_with_reason"] = r["final_lean"].count("New because:")
            rec["reused_words"] = len(reused)
            rec["lookups"] = sum(a.get("lookups", 0) for a in r["attempts"])
        f.write_text(json.dumps(rec, indent=1) + "\n")
        print(e["rank"], e["key"], "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], "new", rec.get("new_words"), "withreason", rec.get("new_with_reason"), "reused", rec.get("reused_words"), "lookups", rec.get("lookups"),
              "notfit", len(rec["not_fitting"]), f"${rec['cost_usd']:.4f}", flush=True)
    m = merge_stage("sources", client, lib)
    lib.backup(SNAP[0])
    text, use = formalise.ask(client, formalise.COVERAGE_INSTRUCTION, merge.files_text(lib, trimmed=False))
    cov = formalise._json_block(text)
    norm = lambda n: re.sub(r"\.lean$", "", n.removeprefix("Reading/").removeprefix("Reading."))
    cov = {t: [norm(n).split(":", 1)[-1] for n in v] for t, v in (cov or {}).items()}
    have = {n for m in lib.modules() for n, _ in merge.decls(lib.text(m))}
    bad = {t: [n for n in v if n not in have] for t, v in (cov or {}).items()}
    (D1b / "coverage.json").write_text(json.dumps({"coverage": cov, "names_not_found": bad, "tokens": use, "cost_usd": formalise.cost([use])}, indent=1) + "\n")
    print("coverage:", {t: len(v) for t, v in (cov or {}).items()}, "names not found:", {t: len(v) for t, v in bad.items() if v}, flush=True)


def one(e, client, store, base, lib, outdir, lean_lib):
    text = (D1 / "papers" / f"{e['key']}.txt").read_text()
    libtext = base
    index = merge.index_lines(lean_lib, e["layer"])
    r = formalise.formalise(text, libtext, ROOT, client, lean_path=str(lean_lib.root), instruction=formalise.INSTRUCTION_1C,
                            index_text=index, tool_fn=merge.definition_fn(lean_lib, e["layer"]))
    rec = {"rank": e["rank"], "layer": e["layer"], "paper": e["key"], "title": e["title"], "compiled": r["ok"], "repairs": r["repairs"],
           "truncations": r["truncations"], "tokens": usage_sum(r["attempts"]), "cost_usd": formalise.cost(r["attempts"]),
           "library_chars": len(libtext) + len(index), "index_lines": index.count("\n") + 1, "lookups": sum(a.get("lookups", 0) for a in r["attempts"]), "not_fitting": r["attempts"][-1].get("not_fitting", []),
           "source_failures": r["source_failures"], "final_lean": r["final_lean"],
           "records": (r["records"] or {}).get("obs"), "sources": (r["records"] or {}).get("sources"),
           "extract_error": (r["records"] or {}).get("error"),
           "attempts": [{k: v for k, v in a.items() if k != "reply"} | {"reply_chars": len(a["reply"])} for a in r["attempts"]]}
    if r["ok"]:
        ti = records.type_info(r["final_lean"], ROOT, str(lean_lib.root))
        rec["imports"] = re.findall(r"^import Reading\.(\w+)", r["final_lean"], re.M)
        mat = re.compile(r"material|compound|composition|crystal|structure|site|alloy|lattice|cell", re.I)
        per = []
        for o in rec["records"]:
            t = ti.get(re.sub(r"\[\d+\]$", "", o["name"]), {"reading": [], "own": []})
            per.append({"name": o["name"], "reading": t["reading"], "uses_library": bool(t["reading"]),
                        "material_word": any(mat.search(x.rsplit(".", 1)[-1]) for x in t["reading"])})
        rec["library_use"] = {"records": len(per), "uses_library": sum(p["uses_library"] for p in per),
                              "material_word": sum(p["material_word"] for p in per), "detail": per}
        rec["datacheck"] = datacheck.check_paper(store, rec["records"])
        rec["grounding"] = grounding.check_paper(text, rec["sources"], rec["records"])
    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / f"{e['key']}.json").write_text(json.dumps(rec, indent=1) + "\n")
    d, g = rec.get("datacheck", {}), rec.get("grounding", {})
    print(e["rank"], e["key"], "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], "records", d.get("records"), "named", d.get("named"),
          "checkable", d.get("checkable"), "matched", d.get("matched"), "grounded", g.get("grounded"),
          "srcfail", len(r["source_failures"] or []), f"${rec['cost_usd']:.4f}", flush=True)


def do_layers(client, base, store):
    lib = Lib(D1b / "lib", ROOT)
    out = D1b / "runs"
    for L in (1, 2):
        grp = [e for e in PAPERS if e["layer"] == L]
        todo = [e for e in grp if not (out / f"{e['key']}.json").exists()]
        with ThreadPoolExecutor(8) as ex:
            for f in [ex.submit(one, e, client, store, base, lib, out, lib) for e in todo]:
                f.result()
        for e in sorted(grp, key=lambda e: e["rank"]):
            rec = json.loads((out / f"{e['key']}.json").read_text())
            if rec["compiled"] and pmod(e) not in lib.modules():
                ok, msg = lib.add({"module": pmod(e), "kind": "paper", "key": e["key"], "rank": e["rank"], "layer": L}, rec["final_lean"])
                if not ok:
                    print("could not build module for", e["key"], msg[:300])
        if not SNAP[L].exists() or not (D1b / "merges" / f"layer{L}.json").exists():
            merge_stage(f"layer{L}", client, lib)
            lib.backup(SNAP[L])


def do_rerun(client, base, store):
    out = D1b / "reruns"
    for e in [e for e in PAPERS if e["rank"] in RERUN]:
        pass
    libs = {L: Lib(SNAP[L - 1], ROOT) for L in (1, 2)}
    todo = [e for e in PAPERS if e["rank"] in RERUN and not (out / f"{e['key']}.json").exists()]
    with ThreadPoolExecutor(8) as ex:
        for f in [ex.submit(one, e, client, store, base, None, out, libs[e["layer"]]) for e in todo]:
            f.result()


def main(stage):
    if not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
    import anthropic
    client = anthropic.Anthropic()
    base = reader.public_library(ROOT)
    if stage == "sources":
        do_sources(client, base)
    elif stage == "layers":
        do_layers(client, base, datacheck.Store())
    elif stage == "rerun":
        do_rerun(client, base, datacheck.Store())
    else:
        sys.exit(__doc__)


main(sys.argv[1] if len(sys.argv) > 1 else "")

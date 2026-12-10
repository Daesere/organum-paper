"""MAT-READ-1d: the 1c library (12 sources) grows by the 20 papers, layer by layer (reuse first), with a words-only
merge after each layer; then it is frozen and each paper is read twice on it.

Usage: python3 -I -u run.py STAGE with STAGE one of
  layers    layer 1 then layer 2 (up to 8 papers at once; a paper may add words), merge after each layer, freeze
  papers    each of the 20 papers twice on the frozen library, up to 8 calls at once
Needs `anthropic`, ANTHROPIC_API_KEY, lake. Everything under ~/organum-data/mat-read-1d/.
"""
import json, os, re, shutil, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness")); sys.path.insert(0, str(ROOT / "experiments" / "MAT-READ-1")); sys.path.insert(0, str(HERE))
from organum_harness import formalise, reader, records  # noqa: E402
import datacheck, grounding, merge  # noqa: E402
from lib import Lib  # noqa: E402

H = Path.home() / "organum-data"
D, D1, D1C = H / "mat-read-1d", H / "mat-read-1", H / "mat-read-1c"
ORDER_ALL = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
PAPERS = [e for e in ORDER_ALL if e["kind"] == "paper" and 13 <= e["rank"] <= 32]
FROZEN = D / "frozen"
WORD_KINDS = ("structure", "inductive", "class", "def", "abbrev")
NOT_WORD = re.compile(r"\bObs\b|SourceEntry")


def pmod(e):
    return "P" + e["key"].replace(".", "_")


def usage_sum(us):
    return {k: sum(u[k] for u in us) for k in ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")}


def paper_words(src, lib):
    """Words a paper adds (types, and defs that are not records or source tables), new against reused."""
    lines = src.splitlines()
    sp = merge.spans(src)
    words = [d for d in sp if d["kind"] in WORD_KINDS and not NOT_WORD.search(d["sig"])]
    def doc(d):
        out = []
        for l in lines[d["start"]:d["end"]]:
            if re.match(r"(structure|inductive|class|def|abbrev|@\[|private|noncomputable)", l):
                break
            out.append(l)
        return " ".join(" ".join(out).split())
    reasons = {d["name"]: doc(d) for d in words}
    used = records.reuse(src, ROOT, str(lib.root))
    reused = set()
    for m, n in used:
        parent = n.rsplit(".", 1)[0]
        declared = {q for q, _ in merge.decls(lib.text(m.removeprefix("Reading.")))}
        reused.add((m, parent if parent in declared else n))
    slot_of = {t: s for s, t in records.slot_words(src, ROOT, str(lib.root))}
    types = [d["name"] for d in words if d["kind"] in ("structure", "inductive", "class")]
    return {"new_words": len(words), "new_types": len(types), "new_defs": len(words) - len(types),
            "new_with_reason": sum("New because:" in reasons[d["name"]] for d in words),
            "new_without_reason": [d["name"] for d in words if "New because:" not in reasons[d["name"]]],
            "reasons": {n: r[-220:] for n, r in reasons.items() if "New because:" in r},
            "slot_types": {t: slot_of[t] for t in types if t in slot_of}, "types_without_slot": [t for t in types if t not in slot_of],
            "reused_words": len(reused), "reused": sorted(f"{m}:{n}" for m, n in reused),
            "imports": re.findall(r"^import Reading\.(\w+)", src, re.M)}


def merge_stage(name, client, lib):
    groups, use, dropped = merge.detect(client, lib)
    rows, uses = merge.apply(client, lib, groups, ROOT, D / "work_backup")
    out = {"stage": name, "groups_proposed": len(groups), "groups_dropped": len(dropped), "dropped": dropped, "merges": rows,
           "tokens": usage_sum([use] + uses), "cost_usd": formalise.cost([use] + uses)}
    (D / "merges").mkdir(exist_ok=True)
    (D / "merges" / f"{name}.json").write_text(json.dumps(out, indent=1) + "\n")
    n_ok = sum(r["status"] == "merged" for row in rows for r in row["replaced"])
    print(f"merge after {name}: {len(groups)} groups, {len(dropped)} dropped, {n_ok} merged, ${out['cost_usd']:.4f}", flush=True)
    for row in rows:
        for r in row["replaced"]:
            print("  ", row["concept"], "|", row["kept"], "<-", r["member"], "|", r["status"], "|", row["reason"], flush=True)


def read(e, k, client, store, base, lib, layer, instruction, outdir, adding):
    text = (D1 / "papers" / f"{e['key']}.txt").read_text()
    index = merge.index_lines(lib, layer)
    r = formalise.formalise(text, base, ROOT, client, lean_path=str(lib.root), instruction=instruction,
                            index_text=index, tool_fn=merge.definition_fn(lib, layer))
    rec = {"rank": e["rank"], "layer": e["layer"], "paper": e["key"], "reading": k, "compiled": r["ok"], "repairs": r["repairs"],
           "truncations": r["truncations"], "tokens": usage_sum(r["attempts"]), "cost_usd": formalise.cost(r["attempts"]),
           "index_lines": index.count("\n") + 1, "lookups": sum(a.get("lookups", 0) for a in r["attempts"]),
           "not_fitting": r["attempts"][-1].get("not_fitting", []), "source_failures": r["source_failures"], "final_lean": r["final_lean"],
           "records": (r["records"] or {}).get("obs"), "sources": (r["records"] or {}).get("sources"),
           "extract_error": (r["records"] or {}).get("error"),
           "attempts": [{k_: v for k_, v in a.items() if k_ != "reply"} for a in r["attempts"]]}
    if r["ok"]:
        st = records.slot_types(r["final_lean"], ROOT, str(lib.root))
        rec["own_types"] = [n for n, kd in merge.decls(r["final_lean"]) if kd in ("structure", "inductive", "class", "abbrev")]
        per = []
        for o in rec["records"]:
            t = st.get(re.sub(r"\[\d+\]$", "", o["name"]), {})
            per.append({"name": o["name"], "slots": t,
                        "library": {s: t.get(s, "?").startswith("Reading.") for s in "SPCM"},
                        "own": {s: t.get(s, "?").startswith("own:") for s in "SPCM"},
                        "empty": {s: t.get(s, "").endswith(":PUnit") for s in "SPCM"}})
        rec["slots"] = {"records": len(per), "library_subject": sum(p["library"]["S"] for p in per),
                        "library_conditions": sum(p["library"]["C"] for p in per),
                        "both": sum(p["library"]["S"] and p["library"]["C"] for p in per),
                        "own_subject": sum(p["own"]["S"] for p in per), "own_conditions": sum(p["own"]["C"] for p in per),
                        "conditions_empty": sum(p["empty"]["C"] for p in per), "detail": per}
        if adding:
            rec["words"] = paper_words(r["final_lean"], lib)
        rec["datacheck"] = datacheck.check_paper(store, rec["records"])
        rec["grounding"] = grounding.check_paper(text, rec["sources"], rec["records"])
    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / f"{e['key']}_{k}.json").write_text(json.dumps(rec, indent=1) + "\n")
    s, d, g, w = rec.get("slots", {}), rec.get("datacheck", {}), rec.get("grounding", {}), rec.get("words", {})
    print(e["rank"], e["key"], k, "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], "records", s.get("records"),
          "lib-subj", s.get("library_subject"), "own-subj", s.get("own_subject"), "lib-cond", s.get("library_conditions"), "own-cond", s.get("own_conditions"),
          "grounded", g.get("grounded"), "new-words", w.get("new_words"), "reused", w.get("reused_words"), "srcfail", len(r["source_failures"] or []),
          "lookups", rec["lookups"], f"${rec['cost_usd']:.4f}", flush=True)


def do_layers(client, base, store):
    if not (D / "lib").exists():
        shutil.copytree(D1C / "frozen", D / "lib")
    lib = Lib(D / "lib", ROOT)
    out = D / "runs_layers"
    for L in (1, 2):
        grp = [e for e in PAPERS if e["layer"] == L]
        todo = [e for e in grp if not (out / f"{e['key']}_1.json").exists()]
        snap_L = D / f"snap_after_layer{L}"
        with ThreadPoolExecutor(8) as ex:
            for f in [ex.submit(read, e, 1, client, store, base, lib, L, formalise.INSTRUCTION_1D, out, True) for e in todo]:
                f.result()
        for e in sorted(grp, key=lambda e: e["rank"]):
            rec = json.loads((out / f"{e['key']}_1.json").read_text())
            if rec["compiled"] and pmod(e) not in lib.modules():
                ok, msg = lib.add({"module": pmod(e), "kind": "paper", "key": e["key"], "rank": e["rank"], "layer": L,
                                   "slots": rec["words"]["slot_types"]}, rec["final_lean"])
                if not ok:
                    print("could not add", e["key"], msg[:300], flush=True)
        if not (D / "merges" / f"layer{L}.json").exists():
            merge_stage(f"layer{L}", client, lib)
        lib.backup(snap_L)
    if not FROZEN.exists():
        lib.backup(FROZEN)
        print("library frozen:", len(lib.modules()), "files", flush=True)


def do_papers(client, base, store):
    lib = Lib(FROZEN, ROOT)
    out = D / "runs"
    jobs = [(e, k) for e in PAPERS for k in (1, 2) if not (out / f"{e['key']}_{k}.json").exists()]
    with ThreadPoolExecutor(8) as ex:
        for f in [ex.submit(read, e, k, client, store, base, lib, 9, formalise.INSTRUCTION_1C, out, False) for e, k in jobs]:
            f.result()


def main(stage):
    if not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
    import anthropic
    client = anthropic.Anthropic()
    base = reader.public_library(ROOT)
    if stage == "layers":
        do_layers(client, base, datacheck.Store())
    elif stage == "papers":
        do_papers(client, base, datacheck.Store())
    else:
        sys.exit(__doc__)


main(sys.argv[1] if len(sys.argv) > 1 else "")

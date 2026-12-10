"""MAT-READ-1c: a library of slot words from the 12 defining sources, merged (words only), frozen, then each of
the 20 papers read twice on it.

Usage: python3 -I -u run.py STAGE with STAGE one of
  sources   the 12 defining sources (redacted texts) one at a time, each seeing the earlier ones as an index;
            then the merge of duplicate words (never types); then the library is frozen (snapshot)
  papers    each of the 20 papers twice (readings 1 and 2) on the frozen library, up to 8 calls at once
Needs `anthropic`, ANTHROPIC_API_KEY, lake. Everything under ~/organum-data/mat-read-1c/.
"""
import json, os, re, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness")); sys.path.insert(0, str(ROOT / "experiments" / "MAT-READ-1")); sys.path.insert(0, str(HERE))
from organum_harness import formalise, reader, records  # noqa: E402
import datacheck, grounding, merge  # noqa: E402
from lib import Lib  # noqa: E402

D = Path.home() / "organum-data" / "mat-read-1c"
D1 = Path.home() / "organum-data" / "mat-read-1"
DSRC = Path.home() / "organum-data" / "mat-read-1b" / "screen" / "sources_redacted"
ORDER_ALL = json.loads((ROOT / "experiments/MAT-READ-0/order.json").read_text())
SOURCES = [e for e in ORDER_ALL if e["kind"] == "source"]
PAPERS = [e for e in ORDER_ALL if e["kind"] == "paper" and 13 <= e["rank"] <= 32]
FROZEN = D / "frozen"
WORD_KINDS = ("structure", "inductive", "class", "def", "abbrev")


def smod(e):
    return f"S{e['rank']:02d}_" + re.sub(r"\W", "_", e["key"])


def usage_sum(us):
    return {k: sum(u[k] for u in us) for k in ("input_tokens", "output_tokens", "cache_write_tokens", "cache_read_tokens")}


def source_report(src, lib, entry_slots):
    """Words, new against reused, for one compiled source file (before it is added to the library)."""
    decl = merge.decls(src)
    words = [(n, k) for n, k in decl if k in WORD_KINDS]
    types = {n for n, k in words if k in ("structure", "inductive", "class")}
    slot_of = {}
    for slot, t in records.slot_words(src, ROOT, str(lib.root)):
        slot_of[t] = slot
    earlier = {}                       # slot -> number of types in the library already filling it
    for e in lib.entries:
        for t, sl in (e.get("slots") or {}).items():
            earlier[sl] = earlier.get(sl, 0) + 1
    used = records.reuse(src, ROOT, str(lib.root))
    reused = set()
    for m, n in used:
        parent = n.rsplit(".", 1)[0]
        declared = {q for q, _ in merge.decls(lib.text(m.removeprefix("Reading.")))}
        reused.add((m, parent if parent in declared else n))
    slot_types_new = {t: s for t, s in slot_of.items() if t in types}
    return {"words": len(words), "types": len(types), "defs": len(words) - len(types),
            "new_slot_types": slot_types_new, "types_without_slot": sorted(types - set(slot_of)),
            "new_in_taken_slot": sum(1 for t, s in slot_types_new.items() if earlier.get(s)),
            "new_because": src.count("New because:"), "extends": len(re.findall(r"\bextends\b", src)),
            "imports": re.findall(r"^import Reading\.(\w+)", src, re.M), "reused_words": len(reused),
            "reused": sorted(f"{m}:{n}" for m, n in reused)}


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


def do_sources(client, base):
    lib = Lib(D / "lib", ROOT)
    out = D / "runs_sources"; out.mkdir(exist_ok=True)
    for e in SOURCES:
        f = out / f"{e['key']}.json"
        if f.exists():
            continue
        text = (DSRC / f"{e['key']}.txt").read_text()
        r = formalise.formalise(text, base, ROOT, client, lean_path=str(lib.root), instruction=formalise.WORDS_INSTRUCTION_1C,
                                words=True, index_text=merge.index_lines(lib, 1), tool_fn=merge.definition_fn(lib, 1))
        rec = {"rank": e["rank"], "source": e["key"], "module": smod(e), "compiled": r["ok"], "repairs": r["repairs"],
               "truncations": r["truncations"], "tokens": usage_sum(r["attempts"]), "cost_usd": formalise.cost(r["attempts"]),
               "lookups": sum(a.get("lookups", 0) for a in r["attempts"]), "not_fitting": r["attempts"][-1].get("not_fitting", []),
               "final_lean": r["final_lean"], "attempts": [{k: v for k, v in a.items() if k != "reply"} for a in r["attempts"]]}
        if r["ok"]:
            rec["report"] = source_report(r["final_lean"], lib, None)
            ok, msg = lib.add({"module": smod(e), "kind": "source", "key": e["key"], "rank": e["rank"], "layer": 0,
                               "slots": {t: s for t, s in rec["report"]["new_slot_types"].items()}}, r["final_lean"])
            rec["added"] = ok
            if not ok:
                rec["add_error"] = msg[:1500]
        f.write_text(json.dumps(rec, indent=1) + "\n")
        w = rec.get("report", {})
        print(e["rank"], e["key"], "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], "words", w.get("words"), "types", w.get("types"),
              "new-slot-types", len(w.get("new_slot_types", {})), "reused", w.get("reused_words"), "new-in-taken-slot", w.get("new_in_taken_slot"),
              "because", w.get("new_because"), "lookups", rec["lookups"], f"${rec['cost_usd']:.4f}", flush=True)
    if not (D / "merges" / "sources.json").exists():
        merge_stage("sources", client, lib)
    if not FROZEN.exists():
        lib.backup(FROZEN)
        print("library frozen:", len(lib.modules()), "files", flush=True)


def one(e, k, client, store, base, lib, outdir):
    text = (D1 / "papers" / f"{e['key']}.txt").read_text()
    index = merge.index_lines(lib, 1)
    r = formalise.formalise(text, base, ROOT, client, lean_path=str(lib.root), instruction=formalise.INSTRUCTION_1C,
                            index_text=index, tool_fn=merge.definition_fn(lib, 1))
    rec = {"rank": e["rank"], "paper": e["key"], "reading": k, "compiled": r["ok"], "repairs": r["repairs"], "truncations": r["truncations"],
           "tokens": usage_sum(r["attempts"]), "cost_usd": formalise.cost(r["attempts"]), "index_lines": index.count("\n") + 1,
           "lookups": sum(a.get("lookups", 0) for a in r["attempts"]), "not_fitting": r["attempts"][-1].get("not_fitting", []),
           "source_failures": r["source_failures"], "final_lean": r["final_lean"],
           "records": (r["records"] or {}).get("obs"), "sources": (r["records"] or {}).get("sources"),
           "extract_error": (r["records"] or {}).get("error"),
           "attempts": [{k_: v for k_, v in a.items() if k_ != "reply"} for a in r["attempts"]]}
    if r["ok"]:
        st = records.slot_types(r["final_lean"], ROOT, str(lib.root))
        rec["imports"] = re.findall(r"^import Reading\.(\w+)", r["final_lean"], re.M)
        rec["own_types"] = [n for n, kd in merge.decls(r["final_lean"]) if kd in ("structure", "inductive", "class", "abbrev")]
        per = []
        for o in rec["records"]:
            t = st.get(re.sub(r"\[\d+\]$", "", o["name"]), {})
            lib_ = {s: t.get(s, "?").startswith("Reading.") for s in "SPCM"}
            per.append({"name": o["name"], "slots": t, "library": lib_, "empty": {s: t.get(s, "").endswith(":PUnit") for s in "SPCM"}})
        rec["slots"] = {"records": len(per), "library_subject": sum(p["library"]["S"] for p in per),
                        "library_conditions": sum(p["library"]["C"] for p in per),
                        "both": sum(p["library"]["S"] and p["library"]["C"] for p in per),
                        "conditions_empty": sum(p["empty"]["C"] for p in per), "library_property": sum(p["library"]["P"] for p in per),
                        "library_method": sum(p["library"]["M"] for p in per), "detail": per}
        rec["datacheck"] = datacheck.check_paper(store, rec["records"])
        rec["grounding"] = grounding.check_paper(text, rec["sources"], rec["records"])
    outdir.mkdir(parents=True, exist_ok=True)
    (outdir / f"{e['key']}_{k}.json").write_text(json.dumps(rec, indent=1) + "\n")
    s, d, g = rec.get("slots", {}), rec.get("datacheck", {}), rec.get("grounding", {})
    print(e["rank"], e["key"], k, "compiled" if r["ok"] else "FAILED", "repairs", r["repairs"], "records", s.get("records"), "lib-subject", s.get("library_subject"),
          "lib-cond", s.get("library_conditions"), "grounded", g.get("grounded"), "named", d.get("named"), "srcfail", len(r["source_failures"] or []),
          "lookups", rec["lookups"], f"${rec['cost_usd']:.4f}", flush=True)


def do_papers(client, base, store):
    lib = Lib(FROZEN, ROOT)
    out = D / "runs"
    jobs = [(e, k) for e in PAPERS for k in (1, 2) if not (out / f"{e['key']}_{k}.json").exists()]
    with ThreadPoolExecutor(8) as ex:
        for f in [ex.submit(one, e, k, client, store, base, lib, out) for e, k in jobs]:
            f.result()


def main(stage):
    if not os.environ.get("ANTHROPIC_API_KEY"):
        sys.exit("ANTHROPIC_API_KEY is not set; no call made.")
    import anthropic
    client = anthropic.Anthropic()
    base = reader.public_library(ROOT)
    if stage == "sources":
        do_sources(client, base)
    elif stage == "papers":
        do_papers(client, base, datacheck.Store())
    else:
        sys.exit(__doc__)


main(sys.argv[1] if len(sys.argv) > 1 else "")

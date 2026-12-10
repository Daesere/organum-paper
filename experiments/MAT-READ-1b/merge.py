"""Merging duplicate definitions across the reading library files.

The model (through `formalise`) proposes groups of definitions in different files that define the same thing.
Code decides the rest: the kept definition is the one in the earliest file of the library order; every other
member's file is rewritten by the model to delete its own definition and use the kept one. A rewrite is
accepted only if the file compiles against the library, none of the replaced definitions is left in it, and its
observation records (id, value, unit, source, kind, derived-from) are exactly those it had; the files that import
it must still compile. A rewrite that fails is dropped and reported; the library is left as it was.
"""
import json, re, shutil, sys
from collections import defaultdict
from pathlib import Path
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import formalise, records  # noqa: E402

_DECL = re.compile(r"^\s*(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable|partial|unsafe)\s+)*"
                   r"(structure|inductive|class|def|abbrev|instance|theorem|lemma)\s+([^\s:({\[]+)", re.M)


def decls(text):
    """(qualified name, kind) of every named declaration, tracking `namespace` / `end`."""
    ns, out = [], []
    for line in text.splitlines():
        m = re.match(r"\s*namespace\s+(\S+)", line)
        if m:
            ns.append(m.group(1)); continue
        m = re.match(r"\s*end\s+(\S+)", line)
        if m and ns and m.group(1) == ns[-1]:
            ns.pop(); continue
        d = _DECL.match(line)
        if d and d.group(1) != "instance":
            out.append((".".join(ns + [d.group(2)]), d.group(1)))
    return out


def trim(text, keep=14, limit=40):
    """Cut very long declarations (data lists) to their first lines, for the duplicate search."""
    blocks, cur = [], []
    for line in text.splitlines():
        if re.match(r"(def|theorem|lemma|instance|structure|inductive|abbrev|/--|/-!|namespace|end|open)\b", line) and cur:
            blocks.append(cur); cur = []
        cur.append(line)
    blocks.append(cur)
    out = []
    for b in blocks:
        out += b if len(b) <= limit else b[:keep] + [f"  -- ({len(b) - keep} more lines omitted)"]
    return "\n".join(out)


def files_text(lib, trimmed=True):
    return "\n\n".join(f"-- FILE: Reading/{m}.lean\n{trim(lib.text(m)) if trimmed else lib.text(m)}" for m in lib.modules())


def detect(client, lib):
    """Groups the model proposes, validated against the files. Returns (groups, usage, dropped)."""
    text, use = formalise.ask(client, formalise.DETECT_INSTRUCTION, files_text(lib))
    raw = formalise._json_block(text) or []
    have = {m: [n for n, _ in decls(lib.text(m))] for m in lib.modules()}
    groups, dropped = [], []
    for g in raw:
        mem = []
        for s in g.get("members", []):
            mod, _, name = s.partition(":")
            mod = re.sub(r"\.lean$", "", mod.strip().removeprefix("Reading/").removeprefix("Reading."))
            cand = [n for n in have.get(mod, []) if n == name] or [n for n in have.get(mod, []) if n.endswith("." + name)]
            if len(cand) == 1:
                mem.append((mod, cand[0]))
        mem = list(dict.fromkeys(mem))
        if len({m for m, _ in mem}) >= 2:
            groups.append({"concept": g.get("concept", ""), "reason": g.get("reason", ""), "members": mem})
        else:
            dropped.append(g)
    return groups, use, dropped


def _sig(src, lib, package):
    x = records.extract(src, package, str(lib.root))
    return sorted((o["id"], o["v"], o["mant"], o["exp"], o["source"], o["kind"], tuple(o["derived"])) for o in x["obs"])


def apply(client, lib, groups, package, work):
    """Rewrite the files of the non-kept members. Returns (report rows, usages)."""
    order = lib.order()
    plan, rows, uses = defaultdict(list), [], []
    for g in groups:
        keep = min(g["members"], key=lambda mn: order[mn[0]])
        row = {"concept": g["concept"], "reason": g["reason"], "kept": f"{keep[0]}:{keep[1]}", "replaced": []}
        rows.append(row)
        for mod, name in g["members"]:
            if mod == keep[0]:
                if (mod, name) != keep:
                    row["replaced"].append({"member": f"{mod}:{name}", "status": "not merged: same file as the kept one"})
                continue
            r = {"member": f"{mod}:{name}", "status": None}
            row["replaced"].append(r)
            plan[mod].append((name, keep, r))
    for mod in sorted(plan, key=order.get):
        items = plan[mod]
        src0 = lib.text(mod)
        had = _sig(src0, lib, package) if "Organum.Obs" in src0 or "Obs " in src0 else None
        kept_mods = sorted({k[0] for _, k, _ in items}, key=order.get)
        merges = "\n".join(f"- delete `{n}` (this file) and use `{k[1]}` from module `{k[0]}`" for n, k, _ in items)
        first = (f"{formalise.REWRITE_INSTRUCTION}\n\n<file module=\"{mod}\">\n{src0}\n</file>\n\nMerges:\n{merges}\n\n" +
                 "\n\n".join(f"<kept module=\"{m}\">\n{lib.text(m)}\n</kept>" for m in kept_mods))

        def check(src, items=items, had=had):
            ok, msg = formalise.compile_lean(src, package, lean_path=str(lib.root))
            if not ok:
                return "The compiler reported:\n\n" + msg[:6000]
            left = [n for n, _, _ in items if n in {d for d, _ in decls(src)}]
            if left:
                return f"These definitions are still in the file and must be deleted: {left}"
            if had is not None:
                now = _sig(src, lib, package)
                if now != had:
                    return f"The observation records changed ({len(had)} before, {len(now)} now); they must stay exactly as they were."
            return None

        src, ok, u = formalise.repair_loop(client, first, check)
        uses += u
        if not ok:
            for _, _, r in items:
                r["status"] = "not merged: rewrite did not pass (compile, definitions removed, records unchanged)"
            continue
        shutil.rmtree(work, ignore_errors=True); lib.backup(work)
        lib.path(mod).write_text(src)
        good, msg = lib.build(mod)
        bad = None
        if good:
            for d in lib.dependents(mod):
                good, msg = lib.build(d)
                if not good:
                    bad = d; break
        if not good:
            lib.restore(work)
            for _, _, r in items:
                r["status"] = f"not merged: file {bad or mod} does not compile after the rewrite"
        else:
            for _, _, r in items:
                r["status"] = "merged"
    return rows, uses

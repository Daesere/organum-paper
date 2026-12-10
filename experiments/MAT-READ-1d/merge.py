"""MAT-READ-1c/1d: merging duplicate WORDS (values and functions, never types) across the reading library files, with a stricter gate than 1b.

A member is replaced only if (1) the model gave a one-line reason that the group means one thing, (2) the member has
exactly the same type as the kept definition (Lean's printed type, or the constructors' types for a structure or
inductive, with each file's own namespace removed), and (3) the pair is not on the review blocklist.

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


def spans(text):
    """Top-level declarations with their line span, doc comment, and header: dicts."""
    lines = text.splitlines()
    ns, out, doc_start, i = [], [], None, 0
    starts = re.compile(r"(/--|/-!|namespace\b|end\b|section\b|open\b|variable\b|@\[|private\b|protected\b|noncomputable\b|"
                        r"structure\b|inductive\b|class\b|def\b|abbrev\b|instance\b|theorem\b|lemma\b|example\b|set_option\b)")
    while i < len(lines):
        line = lines[i]
        m = re.match(r"namespace\s+(\S+)", line)
        if m:
            ns.append(m.group(1)); doc_start = None; i += 1; continue
        m = re.match(r"end\s+(\S+)", line)
        if m:
            if ns and m.group(1) == ns[-1]:
                ns.pop()
            doc_start = None; i += 1; continue
        if line.startswith("/--"):
            doc_start = i
            while "-/" not in lines[i] and i + 1 < len(lines):
                i += 1
            i += 1; continue
        d = _DECL.match(line) if line and not line[0].isspace() else None
        if d and d.group(1) != "instance":
            j = i + 1
            while j < len(lines) and not (lines[j] and not lines[j][0].isspace() and starts.match(lines[j])):
                j += 1
            hdr = " ".join(lines[i:min(j, i + 4)])
            hdr = re.split(r":=|\bwhere\b", hdr)[0]
            after = hdr.split(d.group(2), 1)[-1]
            doc = " ".join(" ".join(lines[doc_start:i]).replace("/--", "").replace("-/", "").split()) if doc_start is not None else ""
            first = doc if len(doc) <= 140 else doc[:140].rsplit(" ", 1)[0] + " …"
            out.append({"name": ".".join(ns + [d.group(2)]), "kind": d.group(1), "start": doc_start if doc_start is not None else i,
                        "end": j, "sig": " ".join(after.split())[:170], "doc": first})
            doc_start = None; i = j; continue
        if line.strip() and not line.startswith("--"):
            doc_start = None
        i += 1
    return out


def index_lines(lib, layer):
    """The index shown to the model: module | name | kind | type | one-line doc, for the files of earlier layers."""
    rows = []
    for e in lib.entries:
        if e["layer"] >= layer:
            continue
        for d in spans(lib.text(e["module"])):
            if d["kind"] in ("theorem", "lemma") or re.search(r"\bObs\b|SourceEntry", d["sig"]):
                continue
            sig = d["sig"] if d["kind"] not in ("structure", "inductive", "class") else "Type"
            slot = (e.get("slots") or {}).get(d["name"])
            kind = d["kind"] + (f" [fills {slot}]" if slot else "")
            rows.append(f"Reading.{e['module']} | {d['name']} | {kind} | {sig} | {d['doc']}")
    return "\n".join(rows)


def definition_fn(lib, layer, cap=40000):
    """The `get_definitions` tool: full text of the named definitions among the files of earlier layers."""
    table = {}
    for e in lib.entries:
        if e["layer"] < layer:
            lines = lib.text(e["module"]).splitlines()
            for d in spans(lib.text(e["module"])):
                table.setdefault(d["name"], []).append((e["module"], "\n".join(lines[d["start"]:d["end"]]).rstrip()))

    def fn(names):
        out = []
        for n in names:
            hit = table.get(n) or [h for k, v in table.items() if k.endswith("." + n) for h in v]
            if not hit:
                out.append(f"-- {n}: not found in the index")
            for mod, body in hit[:3]:
                out.append(f"-- import Reading.{mod}\n{body}")
        return "\n\n".join(out)[:cap] or "no names given"
    return fn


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
    text, use = formalise.ask(client, formalise.DETECT_INSTRUCTION_1C, files_text(lib))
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
        kinds = {n: k for m_ in lib.modules() for n, k in decls(lib.text(m_))}
        sigs = {d["name"]: d["sig"] for m_ in lib.modules() for d in spans(lib.text(m_))}
        if any(re.search(r"\bObs\b|SourceEntry", sigs.get(n, "")) for _, n in mem):
            dropped.append({**g, "why dropped": "names observation records or a source table"}); continue
        if any(kinds.get(n) in ("structure", "inductive", "class") or (kinds.get(n) == "abbrev" and "Type" in sigs.get(n, ""))
               for _, n in mem):
            dropped.append({**g, "why dropped": "names a type"}); continue
        if len({m for m, _ in mem}) >= 2 and str(g.get("reason", "")).strip():
            groups.append({"concept": g.get("concept", ""), "reason": g.get("reason", ""), "members": mem})
        else:
            dropped.append(g)
    return groups, use, dropped


def _sig(src, lib, package):
    x = records.extract(src, package, str(lib.root))
    return sorted((o["id"], o["v"], o["mant"], o["exp"], o["source"], o["kind"], tuple(o["derived"])) for o in x["obs"])


BLOCKLIST = {("PredictedLatticeConstant", "IsGroundState"), ("IsReferenceState", "IsGroundState"),
             ("predictedResidual", "weightedSum")}      # the three merges flagged in review of MAT-READ-1b


def _sig_norm(lib, module, name, package):
    sg = records.signatures(lib.text(module), [name], package, str(lib.root)).get(name, ["MISSING"])
    prefix = name.rsplit(".", 1)[0] + "." if "." in name else ""
    own = re.escape(name.split(".")[0] + ".")
    return sorted(re.sub(r"\b" + own, "", re.sub(r"^" + re.escape(name) + r"\b", "", x)) for x in sg)


def same_type(lib, a, b, package):
    """(ok, detail): the two (module, name) have the same printed type once each file's own namespace is removed."""
    sa, sb = _sig_norm(lib, a[0], a[1], package), _sig_norm(lib, b[0], b[1], package)
    return sa == sb and sa != ["MISSING"], {"kept": sa, "other": sb}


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
            if (name.rsplit(".", 1)[-1], keep[1].rsplit(".", 1)[-1]) in BLOCKLIST:
                r["status"] = "not merged: on the blocklist (flagged in review of 1b)"; continue
            same, detail = same_type(lib, keep, (mod, name), package)
            r["types"] = detail
            if not same:
                r["status"] = "not merged: types differ"; continue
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

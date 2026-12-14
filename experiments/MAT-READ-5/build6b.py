"""MAT-READ-6b steps 1-3, code only: the library L0, the reference lists, the spec and the constant parts of the prompts.
No model call.

  python3 -u build6b.py
Writes experiments/MAT-READ-5/task6b.md and, under ~/organum-data/mat-read-5/6b/: work/ (Reading.All6b imports every kept module),
l0.json (what was removed and why), prompts.json (per section: constant part and section text).

L0 is 6a's library text (same core, unit words, index and definitions) with entries taken out:
  words first introduced by formalising the two target papers: every word of their frozen modules, and every W3 word or unit whose
  proposers (the layer passes' `members`) are only those two papers;
  words that need one of those;
  records of any paper, record builders, record types and source constants, by elaborated type;
  retired duplicates."""
import json
import re
import shutil
import sys
from pathlib import Path

import build6a

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import latexparse, libindex  # noqa: E402

DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6b"
OLD = DATA / "6a"
FROZEN = build6a.FROZEN
FIVE = DATA / "5f" / "layer_work" / "Reading"
LAYERS = DATA.parent / "mat-read-3"
TARGETS = {build6a.P1, build6a.P2}
TARGET_MODULES = {"P2104_10991", "P2103_17110"}
SOURCE_RULE = "A value taken from another paper is that paper's observation: its source is that paper's reference key, the same key every time."
SECTIONS = {k: [(key, h, [i for i in ids if i != "S179.v7"]) for key, h, ids in ss if key != "P2-2.1.2"] for k, ss in build6a.SECTIONS.items()}
SECTIONS[build6a.P2] = [(key, h, ids + (["S179.v7"] if key == "P2-2.1.1" else [])) for key, h, ids in SECTIONS[build6a.P2]]

# Every constant of the list whose type is (or returns, or holds) a record or a source, following the type abbreviations it names.
CLASSIFY = r'''
open Lean Meta Elab Command in
def banned : List Name := [``Organum.Obs, ``Organum.SourceEntry, ``Organum.Source, ``Organum.ObsId]

open Lean in
partial def holds (env : Environment) (c : Name) (seen : NameSet) : Bool := Id.run do
  let some ci := env.find? c | return false
  let mut used := ci.type.getUsedConstants
  -- a type-valued definition (an abbreviation): what it unfolds to counts too
  if ci.type.getForallBody.isSort then
    if let some v := ci.value? then used := used ++ v.getUsedConstants
  for d in used do
    if banned.contains d then return true
    if seen.contains d then continue
    if let some di := env.find? d then
      if di.type.getForallBody.isSort && di.value?.isSome then
        if holds env d (seen.insert d) then return true
  return false

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  for n in names do
    if env.find? n |>.isNone then logInfo m!"@@MISSING {n}@@"
    else
      let structural := match env.find? n with
        | some (.inductInfo _) => true
        | _ => false
      if !structural && holds env n {} then logInfo m!"@@REC {n}@@"
'''


def provenance() -> dict[str, set]:
    """W3 module -> the papers that proposed its word."""
    out = {}
    concepts = json.loads((LAYERS / "3b" / "layer.json").read_text())["log"]["concepts"]
    concepts += json.loads((LAYERS / "3c" / "pass2.json").read_text())["concepts"]
    for c in concepts:
        out[c["module"]] = {x.split("|")[0].split("/")[0] for x in c["members"]}
    for c in json.loads((LAYERS / "3c" / "units.json").read_text())["concepts"]:
        out[c["qname"]] = {x.split("|")[0].split("/")[0] for x in c["members"]}      # units: by word, their module is found below
    return out


def module_file(m: str) -> Path:
    f = FIVE / f"{m}.lean"
    return f if f.exists() else FROZEN / "Reading" / f"{m}.lean"


def code_of(text: str) -> str:
    return re.sub(r"--[^\n]*", "", re.sub(r"/-.*?-/", "", text, flags=re.S))


def imports_of(m: str) -> list[str]:
    return re.findall(r"^import Reading\.(\S+)", module_file(m).read_text(), re.M)


def strip_to_words(m: str, gone_modules: set, gone_names: set) -> str:
    """The module's text without imports of removed modules and without every declaration that names something removed."""
    text = module_file(m).read_text()
    lines = text.splitlines()
    spans = libindex.merge.spans(text)
    bad_ns = {n.split(".")[0] for n in gone_names if "." in n}
    dead, names = set(), set()
    changed = True
    while changed:
        changed = False
        for n, d in enumerate(spans):
            if n in dead:
                continue
            body = code_of("\n".join(lines[d["start"]:d["end"]]))
            if any(re.search(rf"\b{re.escape(ns)}\.", body) for ns in bad_ns) or any(re.search(rf"(?<![\w.]){re.escape(x)}(?![\w'])", body) for x in names):
                dead.add(n)
                names.add(d["name"].split(".")[-1])
                changed = True
    drop = {i for n in dead for i in range(spans[n]["start"], spans[n]["end"])}
    kept = [ln for i, ln in enumerate(lines) if i not in drop]
    out = "\n".join(ln for ln in kept if not (ln.startswith("import Reading.") and ln.split(".", 1)[1].strip() in gone_modules))
    for ns in bad_ns:                                    # anonymous instances are not declarations with a name: cut them by line
        out = re.sub(rf"(?m)^(?:/--(?:(?!-/)[\s\S])*-/\n)?instance[^\n]*\b{ns}\.[^\n]*\n?", "", out)
    return out + "\n"


def entry_name(e: str) -> str:
    return e[3:].split(":")[0]


def parse_head(head: str) -> dict:
    a, b = head.index("## The library's core"), head.index("## Unit words")
    c, d = head.index("## The unit words' definitions"), head.index("## The library index")
    e, f = head.index("## The definition of every"), head.index("## The paper (arXiv")
    return {"core": head[a:b].rstrip(), "units": head[b:c].rstrip(), "unit_defs": head[c:d].rstrip(), "index": head[d:e].rstrip(),
            "defs": head[e:f].rstrip()}


def references(k: str) -> tuple[list[tuple[str, str]], str]:
    """(reference list as (key, text), the paper's text without its own reference list)."""
    text = build6a.paper_text(k)
    if k == build6a.P1:
        body, bbl = text.split("\n\n% ---- the reference list (.bbl) ----\n")
        refs = []
        for item in re.split(r"(?m)^\\bibitem\b", bbl.split(r"\end{thebibliography}")[0])[1:]:
            m = re.search(r"\{([^{}\s]+)\}%\s*\n\s*\\BibitemOpen", item)
            key, rest = m.group(1), item[m.end():]
            rest = re.sub(r"\\(BibitemOpen|BibitemShut|href@noop|EOS|space)\b|\{(NoStop|Stop)\}", " ", rest)
            rest = re.sub(r"\\(href|Eprint)\s*(@base )?\{[^{}]*\}", " ", rest)
            rest = re.sub(r"\\(bibinfo|bibfield)\s*\{\w+\}", " ", rest)
            rest = rest.replace("~", " ").replace("\\ ", " ").replace("\\&", "&")
            rest = re.sub(r"\\['\"`^~=.uvHc]\s*", "", rest)
            rest = re.sub(r"\\[A-Za-z@]+\*?", " ", rest)
            rest = " ".join(re.sub(r"[{}%]", "", rest).split())
            refs.append((key, rest.strip(" .")))
        assert len(refs) == bbl.count("\n\\bibitem ") and len({r[0] for r in refs}) == len(refs), len(refs)
        cited = {x.strip() for c in re.findall(r"\\cite\w*(?:\[[^\]]*\])?\{([^}]*)\}", body) for x in c.split(",")}
        assert cited <= {r[0] for r in refs}, sorted(cited - {r[0] for r in refs})[:5]
        return refs, body
    body, tail = text.split("References. \n", 1)
    tail = re.sub(r"(?m)^ *\n^ *\nJournal accepted version[^\n]*\n *\n *\d+ *\n", "", tail)
    starts, pos, n = [], 0, 1
    while m := re.compile(rf"^{n} ", re.M).search(tail, pos):
        starts.append(m)
        pos, n = m.end(), n + 1
    refs = [(f"ref{i + 1}", " ".join(tail[s.end():(starts[i + 1].start() if i + 1 < len(starts) else len(tail))].split()))
            for i, s in enumerate(starts)]
    assert len(refs) == 301 and max(len(t) for _, t in refs) < 900, (len(refs), max(len(t) for _, t in refs))
    return refs, body.rstrip()


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    bench = build6a.BENCH
    old = json.loads((OLD / "prompts.json").read_text())
    parts = parse_head(old[0]["head"])

    # ---- which modules
    lines = [ln.split(" | ") for ln in bench["index"].splitlines()]
    words_of: dict[str, list] = {}
    for x in lines:
        words_of.setdefault(x[0].removeprefix("Reading."), []).append(x[1])
    unit_mod = {}
    for f in sorted(FIVE.glob("W3*U*.lean")):
        text = f.read_text()
        ns = re.findall(r"^namespace (\w+)", text, re.M)[0]
        unit_mod |= {f"{ns}.{n}": f.stem for n in re.findall(r"^def (\w+)", text, re.M)}
    unit_names = [ln.split(" | ")[0] for ln in parts["units"].splitlines() if ln.startswith("W3")]
    all_mods = sorted(set(words_of) | {unit_mod[u] for u in unit_names})
    prov = provenance()
    why: dict[str, str] = {}
    mixed = []
    for m in all_mods:
        if m in TARGET_MODULES:
            why[m] = "a target paper's own module"
        elif m.startswith("W3"):
            ps = prov.get(m) or prov[next(u for u, um in unit_mod.items() if um == m)]
            if ps <= TARGETS:
                why[m] = "proposed only by the target papers"
            elif ps & TARGETS:
                mixed.append(m)
    gone_names = {w for m in why for w in words_of.get(m, [])} | {u for u, m in unit_mod.items() if m in why}
    gone_names |= {f"Jana2021.{n}" for n, _ in libindex.merge.decls(module_file("P2104_10991").read_text())}

    # ---- modules that import a removed one: need it (then out too) or not (then rewritten without the import)
    patched = {}
    changed = True
    while changed:
        changed = False
        for m in all_mods:
            if m in why or not (set(imports_of(m)) & set(why)):
                continue
            if m.startswith("W3"):
                body = code_of(module_file(m).read_text())
                used = sorted(n for n in gone_names if re.search(rf"(?<![\w.]){re.escape(n)}(?![\w'])", body))
                if used:
                    why[m] = f"needs {used[0]}"
                    gone_names |= set(words_of.get(m, []))
                    patched.pop(m, None)
                    changed = True
                    continue
            patched[m] = strip_to_words(m, set(why), gone_names)
    kept = [m for m in all_mods if m not in why]

    # ---- compile L0
    work = libindex.Work(FROZEN, OUT / "work")
    rd = work.work / "Reading"
    for m in kept:
        if m.startswith("W3"):
            for suffix in (".lean", ".olean"):
                if not (rd / f"{m}{suffix}").exists():
                    shutil.copy((FIVE / f"{m}{suffix}").resolve(), rd / f"{m}{suffix}")
    for m in why:                                       # nothing can import a removed module (unlink only: never write the frozen files)
        for suffix in (".lean", ".olean"):
            (rd / f"{m}{suffix}").unlink(missing_ok=True)
    order = sorted(patched, key=lambda m: (not m.startswith("P"), m))
    for m in order:
        for suffix in (".lean", ".olean"):
            (rd / f"{m}{suffix}").unlink(missing_ok=True)      # a link to the frozen file must go before writing
        (rd / f"{m}.lean").write_text(patched[m])
    todo = list(order)
    while todo:
        failed = {}
        for m in todo:
            ok, out = work.build(m, patched[m])
            if not ok:
                failed[m] = out
        assert len(failed) < len(todo), {m: o[:1500] for m, o in list(failed.items())[:3]}
        todo = list(failed)
    assert not any(set(imports_of(m)) & set(why) for m in kept if m not in patched)
    ok, out = work.build("All6b", "import Organum\n" + "".join(f"import Reading.{m}\n" for m in kept))
    assert ok, out[:3000]

    # ---- records, record types and sources, by elaborated type
    candidates = [w for m in kept for w in words_of.get(m, [])]
    src = ("import Lean.Elab.Command\nimport Reading.All6b\n\ndef names : List Lean.Name := [" +
           ", ".join("`" + n for n in candidates) + "]\n" + CLASSIFY)
    ok, out = work.check(src)
    assert ok, out[:3000]
    records = set(re.findall(r"@@REC (\S+?)@@", out))
    missing = set(re.findall(r"@@MISSING (\S+?)@@", out))          # decls stripped from the patched modules
    retired = set(bench["retired"])
    drop = gone_names | records | missing | retired
    live = {w for w in candidates if w not in drop}
    why_word = {}
    for w in (x[1] for x in lines):
        m = next(m for m, ws in words_of.items() if w in ws)
        why_word[w] = (why.get(m) if m in why else "record, record type, builder or source" if w in records or w in missing
                       else "retired duplicate" if w in retired else None)
    removed = {w: r for w, r in why_word.items() if r}

    # ---- the text
    unit_lines = [ln for ln in parts["units"].splitlines() if not (ln.startswith("W3") and ln.split(" | ")[0] in drop)]
    blocks = re.split(r"(?m)^(?=-- W3\w+\.\w+)", parts["unit_defs"])
    unit_defs = blocks[0] + "".join(b for b in blocks[1:] if not set(re.findall(r"[\w.]+", b.split("\n")[0])) & (gone_names | retired))
    ix = [ln for ln in parts["index"].splitlines() if not (ln.startswith("Reading.") and (ln.split(" | ")[1] not in live))]
    entries = re.split(r"(?m)^(?=-- \S+: write it in full)", parts["defs"])
    defs = entries[0] + "".join(e for e in entries[1:] if entry_name(e) in live)
    head_ix = {ln.split(" | ")[1] for ln in ix if ln.startswith("Reading.")}
    head_defs = {entry_name(e) for e in entries[1:] if entry_name(e) in live}
    assert head_ix <= live
    library = "\n\n".join([parts["core"], "\n".join(unit_lines).rstrip(), unit_defs.rstrip(), "\n".join(ix).rstrip(), defs.rstrip()])
    assert " : Organum.Obs " not in defs.replace("Organum.Obs σ", ""), "a record type is left in the definitions"

    # ---- spec and prompts
    spec = (HERE / "task5i.md").read_text().rstrip()
    rule2 = next(ln for ln in spec.splitlines() if ln.startswith("2. "))
    spec6b = spec.replace(rule2, rule2 + "\n" + SOURCE_RULE)
    (HERE / "task6b.md").write_text(spec6b + "\n")
    fmt = build6a.FORMAT.replace("Reading.All6a", "Reading.All6b")
    drawn = json.loads((HERE / "draw5i.json").read_text())["numbers"]
    assert sorted((n["paper"], n["id"]) for n in drawn) == sorted((k, i) for k, ss in SECTIONS.items() for _, _, ids in ss for i in ids)
    prompts, info = [], {}
    for k, sections in SECTIONS.items():
        refs, text = references(k)
        items = {i["id"]: i for i in json.loads((DATA / "5f" / "read_r1" / f"{k}.json").read_text())["items"]}
        head = (f"{spec6b}\n\n{fmt}\n\n{library}\n\n## The paper (arXiv {k})\n\n<paper>\n{text}\n</paper>\n\n"
                "## The paper's reference list (key | reference)\n\n<references>\n" + "\n".join(f"{a} | {b}" for a, b in refs) + "\n</references>\n")
        info[k] = {"references": len(refs), "head_chars": len(head), "6a_head_chars": len(next(x["head"] for x in old if x["paper"] == k)),
                   "paper_chars": len(text), "keys": [a for a, _ in refs]}
        for key, heading, ids in sections:
            part = build6a.cut(k, text if k == build6a.P2 else build6a.paper_text(k), heading)
            for i in ids:                                   # the material can bear on the task: each drawn value is in its section
                v = items[i]["values"][0]["text"].lstrip("+-−")
                assert v in part, (key, i, v)
            prompts.append({"key": key, "paper": k, "heading": heading, "ids": ids, "section": part, "head": head})
    (OUT / "prompts.json").write_text(json.dumps(prompts, ensure_ascii=False))
    targets_left = sorted({ln.split(" | ")[1] for ln in ix if ln.startswith("Reading.") and re.search(r"210[34]\.(17110|10991)", ln)})
    summary = {"modules": {"6a": len(all_mods), "kept": len(kept), "removed": len(why), "rewritten": sorted(patched)}, "why_module": why,
               "mixed_provenance_kept": [words_of.get(m, [m])[0] for m in mixed],
               "index_words": {"bench": len(lines), "6a": sum(ln.startswith("Reading.") for ln in parts["index"].splitlines()), "L0": len(head_ix),
                               "L0_definitions": len(head_defs)},
               "removed": removed, "unit_words_removed": sorted(u for u in unit_names if u in gone_names or u in retired),
               "unit_words_left": [ln.split(" | ")[0] for ln in unit_lines if " | " in ln and not ln.startswith("#")],
               "library_chars": {"6a": sum(len(v) for v in parts.values()), "L0": len(library)}, "papers": info,
               "lines_naming_a_target_paper": targets_left}
    (OUT / "l0.json").write_text(json.dumps(summary, indent=1, ensure_ascii=False))
    print(json.dumps({a: b for a, b in summary.items() if a not in ("removed", "why_module", "papers")}, indent=1, ensure_ascii=False))
    import collections
    print(collections.Counter(re.sub(r"needs .*", "needs a removed word", r) for r in removed.values()))
    print({k: {a: b for a, b in v.items() if a != "keys"} for k, v in info.items()})


if __name__ == "__main__":
    main()

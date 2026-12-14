"""MAT-READ-6c step 0, code only: every observation record of 6a and of the four 6b reads, as Lean elaborates it, with the doc and
definition of every word it uses. No model call.

  python3 -u records6c.py
Writes ~/organum-data/mat-read-5/6c/records.json: {"<read>": {"<section>": [record]}} and words.json: {"<read>": {name: text}}."""
import json
import re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import records6b
import run6a
import run6b

OUT = Path.home() / "organum-data" / "mat-read-5" / "6c"

# records6b's walk, with the words each record uses (types, and constants of its reduced fields, closed over definitions) and each
# word's text rebuilt from the environment: doc, fields or constructors with their docs, or type and value.
WORDS = r'''
open Lean Meta Elab Command in
def isWord (env : Environment) (n : Name) : Bool :=
  match env.getModuleIdxFor? n with
  | none => true
  | some i =>
    let m := env.header.moduleNames[i.toNat]!
    m.getRoot == `Reading || n.toString.startsWith "Organum.Materials"

open Lean Meta Elab Command in
def docOf (n : Name) : MetaM String := do
  return match ← findDocString? (← getEnv) n with
    | some d => s!"/-- {d.trimAscii} -/\n"
    | none => ""

open Lean Meta Elab Command in
def wordText (n : Name) : MetaM (String × Array Name) := do
  let env ← getEnv
  let some ci := env.find? n | return ("", #[])
  let mut used := ci.type.getUsedConstants
  match ci with
  | .inductInfo i =>
    if isStructure env n then
      let mut s := s!"{← docOf n}structure {n} where\n"
      for f in getStructureFields env n do
        let some p := getProjFnForField? env n f | continue
        let some pi := env.find? p | continue
        used := used ++ pi.type.getUsedConstants
        let ty ← forallTelescope pi.type fun _ b => do return toString (← ppExpr b)
        let dflt := match env.find? (n ++ f ++ `_default) with
          | some d => d.value?
          | none => none
        let ds ← match dflt with
          | some v => do used := used ++ v.getUsedConstants; pure s!" := {← ppExpr v}"
          | none => pure ""
        let d ← docOf p
        s := s ++ s!"  {d}  {f} : {ty}{ds}\n"
      return (s, used)
    else
      let mut s := s!"{← docOf n}inductive {n} where\n"
      for c in i.ctors do
        let some cinfo := env.find? c | continue
        used := used ++ cinfo.type.getUsedConstants
        let args ← forallTelescope cinfo.type fun xs _ => do
          let mut a := ""
          for x in xs do
            a := a ++ s!" ({← x.fvarId!.getUserName} : {← ppExpr (← inferType x)})"
          pure a
        let d ← docOf c
        s := s ++ s!"  {d}  | {c.getString!}{args}\n"
      return (s, used)
  | .defnInfo d =>
    used := used ++ d.value.getUsedConstants
    return (s!"{← docOf n}def {n} : {← ppExpr ci.type} := {← ppExpr d.value}\n", used)
  | _ => return ("", used)

open Lean Meta Elab Command in
partial def closure (roots : Array Name) : MetaM (Array Name × Array (Name × String)) := do
  let env ← getEnv
  let mut todo := roots.toList
  let mut seen : NameSet := {}
  let mut out : Array (Name × String) := #[]
  while !todo.isEmpty do
    let mut n := todo.head!
    todo := todo.tail!
    if let some (.ctorInfo c) := env.find? n then n := c.induct
    if let some p := env.getProjectionFnInfo? n then
      if let some (.ctorInfo c) := env.find? p.ctorName then n := c.induct
    if seen.contains n || !isWord env n then continue
    seen := seen.insert n
    if n.isInternalDetail then continue
    let (s, used) ← wordText n
    if s != "" then out := out.push (n, s)
    todo := todo ++ used.toList
  return (out.map (·.1), out)

'''


def lister() -> str:
    """records6b's listing, extended: each row also carries the record's words; each word's text is logged once."""
    src = records6b.LIST
    src = src.replace('logInfo m!"@@ROW', '''let mut roots : Array Name := #[]
    for x in [a[0]!, a[1]!, a[2]!, a[3]!, a[a.size - 1]!] do
      roots := roots ++ x.getUsedConstants ++ (← whnfR x).getUsedConstants
    for f in [`subject, `property, `conditions, `method] do
      try roots := roots ++ (← reduce (← mkProjection e f)).getUsedConstants
      catch _ => pure ()
    let (names, texts) ← closure roots
    for (n, s) in texts do
      logInfo m!"@@DEF {n}@@{s}@@END"
    row := row.push ("words", " ".intercalate (names.toList.map toString))
    logInfo m!"@@ROW''')
    return WORDS + src


def rows(work, lean: str) -> tuple[list, dict]:
    src = "import Lean.Elab.Command\n" + lean + "\nset_option pp.fullNames true\nset_option format.width 100000\n" + lister()
    _, out = work.check(src, timeout=1800)
    defs = {n: s.strip() for n, s in re.findall(r"@@DEF (\S+?)@@(.*?)@@END", out, re.S)}
    got, seen = [], set()
    for m in re.findall(r"@@ROW (.*?)@@", out, re.S):
        r = json.loads(m)
        same = tuple(r[f] for f in ("id", "subject", "property", "conditions", "method", "value", "unit", "source", "kind", "extent", "P"))
        if same not in seen:
            seen.add(same)
            got.append(r)
    if not got:
        print(out[:3000])
    return got, defs


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    jobs = {}
    for x in json.loads((run6a.OUT / "prompts.json").read_text()):
        jobs["A", x["key"]] = (run6a.WORK, (run6a.OUT / f"{x['key']}.lean").read_text())
    for x in json.loads((run6b.OUT / "prompts.json").read_text()):
        for t in run6b.READS:
            jobs[t, x["key"]] = (run6b.WORK, (run6b.OUT / f"{t}_{x['key']}.lean").read_text())
    with ThreadPoolExecutor(4) as ex:
        done = dict(zip(jobs, ex.map(lambda j: rows(*j), jobs.values())))
    records, words = {}, {}
    for (t, k), (got, defs) in done.items():
        records.setdefault(t, {})[k] = got
        words.setdefault(t, {}).update(defs)
    (OUT / "records.json").write_text(json.dumps(records, indent=1, ensure_ascii=False))
    (OUT / "words.json").write_text(json.dumps(words, indent=1, ensure_ascii=False))
    old = json.loads((run6a.OUT / "records.json").read_text())
    new = json.loads((run6b.OUT / "records.json").read_text())
    for t in records:
        before = old if t == "A" else new[t]
        print(t, "records", sum(map(len, records[t].values())), "before", sum(map(len, before.values())), "words", len(words[t]))


if __name__ == "__main__":
    main()

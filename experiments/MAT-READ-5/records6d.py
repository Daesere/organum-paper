"""MAT-READ-6d step 5, code only: every report, entity and relation of each read's Lean files, as Lean elaborates them, with the doc
and definition of every word used. No model call.

  python3 -u records6d.py
Writes ~/organum-data/mat-read-5/6d/records.json ({"<read>": {"<section>": [record]}}), entities.json, relations.json, words.json.
A record has 6c's keys, so the 6b pairing and the 6c judges read it: `value` holds the value's first number ("" if it has none),
`full` the whole value with its shape, `shape` the shape's name, `old` whether it was written as `Organum.Obs`."""
import json
import re
from concurrent.futures import ThreadPoolExecutor

import records6c
import run6d

LIST = r'''
open Lean Meta Elab Command in
def emit (tag : String) (row : Array (String × String)) : MetaM Unit :=
  logInfo m!"@@{tag} {(Json.mkObj (row.toList.map fun (k, v) => (k, Json.str v))).compress}@@"

open Lean Meta Elab Command in
def shown (e : Expr) (f : Name) : MetaM String := do
  try return toString (← ppExpr (← reduce (← mkProjection e f)))
  catch _ => return "?"

open Lean Meta Elab Command in
def addWords (roots : Array Name) : MetaM String := do
  let (names, texts) ← closure roots
  for (n, s) in texts do
    logInfo m!"@@DEF {n}@@{s}@@END"
  return " ".intercalate (names.toList.map toString)

open Lean Meta Elab Command in
partial def walk (name : String) (e : Expr) (depth : Nat) : MetaM Unit := do
  let t ← whnfR (← inferType e)
  let a := t.getAppArgs
  let head? := t.getAppFn.constName?
  if head? == some ``Organum.Report || head? == some ``Organum.Obs then
    let old := head? == some ``Organum.Obs
    let mut row : Array (String × String) := #[("name", name), ("old", toString old)]
    for (k, x) in [("S", a[0]!), ("P", a[1]!), ("C", a[2]!), ("M", a[3]!)] do
      row := row.push (k, toString (← ppExpr (← whnfR x)))
    row := row.push ("unit", toString (← ppExpr (← whnfR a[a.size - 1]!)))
    row := row.push ("si", toString (← ppExpr (← reduce a[a.size - 1]!)))
    for f in [`id, `subject, `property, `conditions, `method, `value, `source, `kind] do
      row := row.push (f.toString, ← shown e f)
    if old then
      row := row.push ("extent", ← shown e `extent)
    else
      let s ← mkProjection e `subject
      for (k, f) in [("eid", `id), ("formula", `formula), ("phase", `phase), ("label", `label)] do
        row := row.push (k, ← shown s f)
    let mut roots : Array Name := #[]
    for x in [a[0]!, a[1]!, a[2]!, a[3]!, a[a.size - 1]!] do
      roots := roots ++ x.getUsedConstants ++ (← whnfR x).getUsedConstants
    for f in [`subject, `property, `conditions, `method, `value] do
      try roots := roots ++ (← reduce (← mkProjection e f)).getUsedConstants
      catch _ => pure ()
    unless old do
      roots := roots ++ #[``Organum.Entity, ``Organum.Value]
    row := row.push ("words", ← addWords roots)
    emit "ROW" row
    return
  if head? == some ``Organum.Entity then
    let mut row : Array (String × String) := #[("name", name), ("S", toString (← ppExpr (← whnfR a[0]!)))]
    for (k, f) in [("eid", `id), ("kind", `kind), ("formula", `formula), ("phase", `phase), ("label", `label)] do
      row := row.push (k, ← shown e f)
    emit "ENTITY" row
    return
  if head? == some ``Organum.Relation then
    emit "RELATION" #[("name", name), ("value", toString (← ppExpr (← reduce e)))]
    return
  if depth ≥ 4 then return
  let some head := head? | return
  if head == ``List || head == ``Array then
    let mut cur ← if head == ``Array then mkAppM ``Array.toList #[e] else pure e
    let mut i := 0
    while i < 500 do
      cur ← whnf cur
      unless cur.isAppOfArity ``List.cons 3 do break
      walk s!"{name}[{i}]" (cur.getArg! 1) (depth + 1)
      cur := cur.getArg! 2
      i := i + 1
    return
  if isStructure (← getEnv) head && !(head.toString.startsWith "Organum.") then
    for f in getStructureFields (← getEnv) head do
      try
        let x ← mkProjection e f
        let v ← whnfR x
        let v ← if v.isProj || (v.getAppFn.constName?.map (·.getString! == f.toString)).getD false then
            (do let w ← whnf x; pure w) else pure v
        walk s!"{name}.{f}" v (depth + 1)
      catch _ => pure ()

open Lean Meta Elab Command in
run_cmd liftTermElabM do
  let env ← getEnv
  let mut todo : Array Name := #[]
  for (n, _) in env.constants.map₂.toList do
    unless n.isInternalDetail do todo := todo.push n
  for n in todo.qsort Name.lt do
    let some ci := env.find? n | continue
    if ci.type.isForall then continue
    match ci with
    | .defnInfo _ => try walk (toString n) (mkConst n (ci.levelParams.map mkLevelParam)) 0 catch _ => pure ()
    | _ => pure ()
'''

# 6c's word texts, with the new core file's words shown as well.
TEXTS = records6c.WORDS.replace('n.toString.startsWith "Organum.Materials"',
                                'n.toString.startsWith "Organum.Materials" || m == `Organum.Core.Entity')
assert TEXTS != records6c.WORDS
STRING = re.compile(r'"((?:[^"\\]|\\.)*)"')


def text_of(shown: str) -> str:
    m = STRING.fullmatch(shown.strip())
    return json.loads(m.group(0)) if m else ("" if shown in ('""', "?") else shown)


def finish(r: dict) -> dict:
    """6c's record keys from a row."""
    r["full"] = r["value"]
    if r["old"] == "true":
        r["shape"] = "range" if "range" in r["extent"] else "bound" if re.search(r"below|above", r["extent"]) else "point"
    else:
        m = re.search(r"Organum\.Value\.(\w+)", r["full"]) or re.match(r"\.?(\w+)", r["full"])
        r["shape"], r["extent"] = m[1], m[1]
        for f in ("formula", "phase", "label"):
            r[f] = text_of(r[f])
    number = re.search(r"Int\.(?:ofNat|negSucc) \d+", r["full"])
    # trend and category have no number of their own; a series point's first number is its value, not the setting
    r["value"] = number[0] if number and r["shape"] not in ("trend", "category") else ""
    return r


def rows(lean: str) -> tuple[list, list, list, dict]:
    src = ("import Lean.Elab.Command\n" + lean + "\nset_option pp.fullNames true\nset_option format.width 100000\nset_option maxRecDepth 1000000\n"
           "set_option maxHeartbeats 0\n" + TEXTS + LIST)
    _, out = run6d.WORK.check(src, timeout=1800)
    defs = {n: s.strip() for n, s in re.findall(r"@@DEF (\S+?)@@(.*?)@@END", out, re.S)}
    got = {t: [json.loads(m) for m in re.findall(rf"@@{t} (\{{.*?\}})@@", out, re.S)] for t in ("ROW", "ENTITY", "RELATION")}
    records, seen = [], set()
    for r in got["ROW"]:
        same = tuple(r.get(f) for f in ("id", "subject", "property", "conditions", "method", "value", "unit", "source", "kind", "extent", "P"))
        if same not in seen:
            seen.add(same)
            records.append(finish(r))
    entities = {}
    for e in got["ENTITY"]:
        for f in ("formula", "phase", "label"):
            e[f] = text_of(e[f])
        entities[e["eid"], e["S"], e["formula"], e["phase"], e["label"]] = e
    relations = list(dict.fromkeys(x["value"] for x in got["RELATION"]))
    if errors := re.findall(r"(?m)^Check\.lean:\d+:\d+: error.*(?:\n.*){0,3}", out):
        print("LISTING ERROR", len(errors), errors[:2])
    return records, list(entities.values()), relations, defs


def main():
    keys = [x["key"] for x in json.loads((run6d.OUT / "prompts.json").read_text())]
    names = [(t, k) for t in run6d.READS for k in keys]
    with ThreadPoolExecutor(4) as ex:
        done = dict(zip(names, ex.map(lambda n: rows((run6d.OUT / f"{n[0]}_{n[1]}.lean").read_text()), names)))
    records, entities, relations, words = {}, {}, {}, {}
    for (t, k), (r, e, x, d) in done.items():
        records.setdefault(t, {})[k] = r
        # an entity declared by an earlier section is imported, not local: each is listed by the section that declares it
        entities.setdefault(t, {})[k] = e
        relations.setdefault(t, {})[k] = x
        words.setdefault(t, {}).update(d)
        print(t, k, "records", len(r), "| entities", len(e), "| relations", len(x))
    for name, v in (("records", records), ("entities", entities), ("relations", relations), ("words", words)):
        (run6d.OUT / f"{name}.json").write_text(json.dumps(v, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()

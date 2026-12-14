"""MAT-READ-6b step 5, code only: every observation record of each read's Lean files, as Lean elaborates it: 6a's listing, walking
also into the structures, pairs and lists that hold records (Sonnet writes table rows as one definition). The same record reached
twice (a list that collects records already defined) is listed once.

  python3 -u records6b.py
Writes ~/organum-data/mat-read-5/6b/records.json: {"<read>": {"<section>": [record, ...]}}."""
import json
import re
from concurrent.futures import ThreadPoolExecutor

import run6b

LIST = r'''
open Lean Meta Elab Command in
partial def walk (name : String) (e : Expr) (depth : Nat) : MetaM Unit := do
  let t ← whnfR (← inferType e)
  if t.getAppFn.constName? == some ``Organum.Obs then
    let a := t.getAppArgs
    let field (f : Name) : MetaM String := do
      try
        let x ← reduce (← mkProjection e f)
        return toString (← ppExpr x)
      catch _ => return "?"
    let mut row : Array (String × String) := #[("name", name)]
    for (k, x) in [("S", a[0]!), ("P", a[1]!), ("C", a[2]!), ("M", a[3]!)] do
      row := row.push (k, toString (← ppExpr (← whnfR x)))
    row := row.push ("unit", toString (← ppExpr (← whnfR a[a.size - 1]!)))
    row := row.push ("si", toString (← ppExpr (← reduce a[a.size - 1]!)))
    for f in [`id, `subject, `property, `conditions, `method, `value, `source, `kind, `extent, `derivedFrom] do
      row := row.push (f.toString, ← field f)
    logInfo m!"@@ROW {(Json.mkObj (row.toList.map fun (k, v) => (k, Json.str v))).compress}@@"
    return
  if depth ≥ 4 then return
  let some head := t.getAppFn.constName? | return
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


def rows(name: str) -> list[dict]:
    lean = (run6b.OUT / f"{name}.lean").read_text()
    src = "import Lean.Elab.Command\n" + lean + "\nset_option pp.fullNames true\nset_option format.width 100000\n" + LIST
    _, out = run6b.WORK.check(src, timeout=1800)
    got, seen = [], set()
    for m in re.findall(r"@@ROW (.*?)@@", out, re.S):
        r = json.loads(m)
        same = tuple(r[f] for f in ("id", "subject", "property", "conditions", "method", "value", "unit", "source", "kind", "extent", "P"))
        if same not in seen:
            seen.add(same)
            got.append(r)
    print(name, len(got), flush=True)
    if not got:
        print(out[:1500])
    return got


def main():
    keys = [x["key"] for x in json.loads((run6b.OUT / "prompts.json").read_text())]
    names = [f"{t}_{k}" for t in run6b.READS for k in keys]
    with ThreadPoolExecutor(4) as ex:
        got = dict(zip(names, ex.map(rows, names)))
    out = {t: {k: got[f"{t}_{k}"] for k in keys} for t in run6b.READS}
    (run6b.OUT / "records.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()

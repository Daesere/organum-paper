"""MAT-READ-6a, code only: every observation record a section's Lean file declares, with its slot types and values, as Lean
elaborates them. Reads a copy of the file with a listing command appended; Opus's file is not changed.

  python3 -u obs6a.py"""
import json
import re

import run6a

LIST = r'''
open Lean Meta Elab Command in
run_cmd liftTermElabM do
  let env ← getEnv
  for (n, ci) in env.constants.map₂.toList do
    if n.isInternalDetail then continue
    let t ← whnfR ci.type
    unless t.getAppFn.constName? == some ``Organum.Obs do continue
    let a := t.getAppArgs
    let c := mkConst n
    let field (f : Name) : MetaM String := do
      try
        let e ← reduce (← mkProjection c f)
        return toString (← ppExpr e)
      catch _ => return "?"
    let mut row : Array (String × String) := #[("name", toString n)]
    for (k, e) in [("S", a[0]!), ("P", a[1]!), ("C", a[2]!), ("M", a[3]!)] do
      row := row.push (k, toString (← ppExpr (← whnfR e)))
    row := row.push ("unit", toString (← ppExpr (← whnfR a[a.size - 1]!)))
    for f in [`subject, `property, `conditions, `method, `value, `source, `kind, `extent, `derivedFrom] do
      row := row.push (f.toString, ← field f)
    logInfo m!"@@ROW {(Json.mkObj (row.toList.map fun (k, v) => (k, Json.str v))).compress}@@"
'''


def rows(key: str) -> list[dict]:
    lean = (run6a.OUT / f"{key}.lean").read_text()
    src = "import Lean.Elab.Command\n" + re.sub(r"\A", "", lean) + "\nset_option format.width 100000 in\n" + LIST
    ok, out = run6a.compile_(src)
    got = [json.loads(m) for m in re.findall(r"@@ROW (.*?)@@", out, re.S)]
    if not got:
        print(key, "no rows; compiler said:", out[:1500])
    return got


def main():
    out = {}
    for x in json.loads((run6a.OUT / "prompts.json").read_text()):
        out[x["key"]] = rows(x["key"])
        print(x["key"], "records:", len(out[x["key"]]))
    (run6a.OUT / "records.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()

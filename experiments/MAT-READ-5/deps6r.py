"""MAT-READ-6r, code only, no model call: library constants each 6a section file uses, as Lean elaborates them.
  python3 -u deps6r.py   (order: deps6r, slots6r, rank6r, defs6r, reach6r, cost6r)"""
import os
from pathlib import Path
OUT6R = Path.home() / 'organum-data' / 'mat-read-5' / '6r'
OUT6R.mkdir(parents=True, exist_ok=True)
os.chdir(OUT6R)
import json,re,sys
from pathlib import Path
sys.path.insert(0,'/home/thoma/Organum/experiments/MAT-READ-5'); sys.path.insert(0,'/home/thoma/Organum/harness')
import run6a
LIST=r'''
open Lean Elab Command in
run_cmd liftTermElabM do
  let env ← getEnv
  let modOf (n : Name) : String := match env.getModuleIdxFor? n with
    | some i => toString env.header.moduleNames[i.toNat]!
    | none => "LOCAL"
  for (n, ci) in env.constants.map₂.toList do
    let mut cs : Array Name := ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then cs := cs ++ v.getUsedConstants
    if let .inductInfo ii := ci then cs := cs ++ ii.ctors.toArray
    let ds := cs.toList.eraseDups.map fun c =>
      let kind := match env.find? c with
        | some (.ctorInfo k) => "ctor:" ++ toString k.induct ++ ":" ++ toString k.numFields
        | some (.inductInfo _) => "type"
        | some _ => if env.isProjectionFn c then "proj:" ++ toString c.getPrefix else "def"
        | none => "?"
      Json.arr #[Json.str (toString c), Json.str (modOf c), Json.str kind]
    logInfo m!"@@D {(Json.mkObj [("n", Json.str (toString n)), ("d", Json.arr ds.toArray)]).compress}@@"
'''
out={}
for x in json.loads((run6a.OUT/'prompts.json').read_text()):
    lean=(run6a.OUT/f"{x['key']}.lean").read_text()
    ok,o=run6a.compile_("import Lean.Elab.Command\n"+lean+"\nset_option format.width 1000000 in\n"+LIST)
    rows=[json.loads(m) for m in re.findall(r"@@D (.*?)@@",o,re.S)]
    print(x['key'],ok,len(rows),'' if rows else o[:2000])
    out[x['key']]={r['n']:r['d'] for r in rows}
Path('deps.json').write_text(json.dumps(out))

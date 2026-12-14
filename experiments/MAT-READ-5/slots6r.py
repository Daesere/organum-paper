"""MAT-READ-6r, code only, no model call: the slot instances the library declares.
  python3 -u slots6r.py   (order: deps6r, slots6r, rank6r, defs6r, reach6r, cost6r)"""
import os
from pathlib import Path
OUT6R = Path.home() / 'organum-data' / 'mat-read-5' / '6r'
OUT6R.mkdir(parents=True, exist_ok=True)
os.chdir(OUT6R)
import json,re,sys
sys.path.insert(0,'/home/thoma/Organum/experiments/MAT-READ-5'); sys.path.insert(0,'/home/thoma/Organum/harness')
import run6a
src=r'''import Lean.Elab.Command
import Reading.All6a
open Lean Meta Elab Command in
run_cmd liftTermElabM do
  let env ← getEnv
  for (n, ci) in env.constants.map₁.toList do
    let some i := env.getModuleIdxFor? n | continue
    unless (toString env.header.moduleNames[i.toNat]!).startsWith "Reading." do continue
    forallTelescope ci.type fun _ b => do
      let some h := b.getAppFn.constName? | return
      if h == ``Organum.Subject || h == ``Organum.Property || h == ``Organum.Conditions || h == ``Organum.ObsMethod then
        if let some t := (b.getAppArgs[0]!).getAppFn.constName? then logInfo m!"@@S {h} {t}@@"
'''
ok,o=run6a.compile_(src)
s={}
for h,t in re.findall(r"@@S (\S+) (\S+)@@",o): s.setdefault(t,set()).add({'ObsMethod':'method'}.get(h.split('.')[-1],h.split('.')[-1].lower()))
print(ok,len(s),o[:500] if not s else '')
json.dump({k:sorted(v) for k,v in s.items()},open('slots.json','w'))

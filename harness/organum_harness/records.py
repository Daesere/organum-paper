"""Read the observation records and source tables out of a compiled model-written Lean file.

The file is compiled once more with a short check appended (never shown to the model): a meta command
lists every constant of type `Organum.Obs _ _` and `List Organum.SourceEntry` in the file, and one
`#eval` per constant prints it as a line of JSON. Nothing is parsed from the model's text except the
doc comment above a definition, which is returned as `doc`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

_LIST = """

open Lean Elab Command in
run_cmd do
  for (n, ci) in (← getEnv).constants.map₂.toList do
    if n.isInternal then continue
    if ci.type.getAppFn.isConstOf ``Organum.Obs then
      logInfo m!"OBSNAME {n}"
    else if ci.type.isAppOf ``List && ci.type.getAppArgs[0]!.isConstOf ``Organum.SourceEntry then
      logInfo m!"SRCNAME {n}"
    else if ci.type.isAppOf ``List && ci.type.getAppArgs[0]!.getAppFn.isConstOf ``Organum.Obs then
      logInfo m!"OBSLIST {n}"
"""

_HELPERS = """

namespace OrganumCheck
class MR (α : Type) where r : α → String
instance (priority := low) {α : Type} : MR α := ⟨fun _ => "?"⟩
instance {α : Type} [Repr α] : MR α := ⟨fun a => toString (repr a)⟩
def dumpObs {α : Type} {u : Organum.U} [MR α] (name : String) (o : Organum.Obs α u) : IO Unit :=
  IO.println (Lean.Json.compress (Lean.Json.mkObj [("t", "obs"), ("name", name), ("id", o.id.id),
    ("feat", MR.r o.feat), ("v", Lean.toJson o.value.v), ("mant", Lean.toJson u.mantissa), ("exp", Lean.toJson u.exp10),
    ("dim", toString (repr u.dim)), ("source", o.source.id), ("kind", toString (repr o.kind)),
    ("derived", Lean.toJson (o.derivedFrom.map (·.id)))]))
def dumpObsList {α : Type} {u : Organum.U} [MR α] (name : String) (l : List (Organum.Obs α u)) : IO Unit :=
  (List.range l.length).forM fun i => match l[i]? with
    | some o => dumpObs (name ++ "[" ++ toString i ++ "]") o
    | none => pure ()
def dumpSrc (name : String) (l : List Organum.SourceEntry) : IO Unit :=
  for e in l do
    IO.println (Lean.Json.compress (Lean.Json.mkObj [("t", "src"), ("name", name), ("id", e.source.id),
      ("entry_name", e.name), ("locator", e.locator)]))
end OrganumCheck
"""


def _lean(src: str, package: Path, lean_path: str | None, timeout: int) -> str:
    env = dict(os.environ)
    if lean_path:
        env["LEAN_PATH"] = lean_path + (":" + env["LEAN_PATH"] if env.get("LEAN_PATH") else "")
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "Check.lean"
        f.write_text(src)
        p = subprocess.run(["lake", "env", "lean", str(f)], cwd=package, capture_output=True, text=True,
                           timeout=timeout, env=env)
    return p.stdout + p.stderr


def _doc(src: str, name: str) -> str:
    name = re.sub(r"\[\d+\]$", "", name)
    last = re.escape(name.rsplit(".", 1)[-1].strip("«»"))
    m = re.search(r"/--((?:(?!-/).)*)-/\s*(?:@\[[^\]]*\]\s*)?(?:(?:private|noncomputable|protected|abbrev)\s+)*(?:def|abbrev)\s+"
                  + last + r"\b", src, re.S)
    return " ".join(m.group(1).split()) if m else ""


def extract(src: str, package: Path, lean_path: str | None = None, timeout: int = 600) -> dict:
    """`{"obs": [...], "sources": [...], "error": str | None}` for a Lean file that compiles."""
    out = _lean(src + _LIST, package, lean_path, timeout)
    obs = re.findall(r"OBSNAME (\S+)", out)
    srcs = re.findall(r"SRCNAME (\S+)", out)
    lists = re.findall(r"OBSLIST (\S+)", out)
    if not obs and not srcs and not lists:
        err = None if "error" not in out else out[:2000]
        return {"obs": [], "sources": [], "error": err}
    evals = "".join(f"\n#eval OrganumCheck.dumpObs {json.dumps(n)} {n}" for n in obs) + \
            "".join(f"\n#eval OrganumCheck.dumpObsList {json.dumps(n)} {n}" for n in lists) + \
            "".join(f"\n#eval OrganumCheck.dumpSrc {json.dumps(n)} {n}" for n in srcs)
    out = _lean(src + _HELPERS + evals, package, lean_path, timeout)
    recs, srcrecs = [], []
    for line in out.splitlines():
        if not line.startswith("{"):
            continue
        try:
            d = json.loads(line)
        except ValueError:
            continue
        if d.get("t") == "obs":
            d["doc"] = _doc(src, d["name"])
            recs.append(d)
        elif d.get("t") == "src":
            srcrecs.append(d)
    err = out[:2000] if "error" in out and not recs and not srcrecs else None
    return {"obs": recs, "sources": srcrecs, "error": err}

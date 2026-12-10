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
def dumpObs {σ π γ μ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ]
    [Organum.ObsMethod μ] {u : Organum.U} [MR σ] [MR π] [MR γ] [MR μ] (name : String)
    (o : Organum.Obs σ π γ μ u) : IO Unit :=
  IO.println (Lean.Json.compress (Lean.Json.mkObj [("t", "obs"), ("name", name), ("id", o.id.id),
    ("subject", MR.r o.subject), ("property", MR.r o.property), ("conditions", MR.r o.conditions),
    ("method", MR.r o.method),
    ("feat", MR.r o.subject ++ " | " ++ MR.r o.property ++ " | " ++ MR.r o.conditions ++ " | " ++ MR.r o.method),
    ("v", Lean.toJson o.value.v), ("mant", Lean.toJson u.mantissa), ("exp", Lean.toJson u.exp10),
    ("dim", toString (repr u.dim)), ("source", o.source.id), ("kind", toString (repr o.kind)),
    ("derived", Lean.toJson (o.derivedFrom.map (·.id)))]))
def dumpObsList {σ π γ μ : Type} [Organum.Subject σ] [Organum.Property π] [Organum.Conditions γ]
    [Organum.ObsMethod μ] {u : Organum.U} [MR σ] [MR π] [MR γ] [MR μ] (name : String)
    (l : List (Organum.Obs σ π γ μ u)) : IO Unit :=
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


_TYPEINFO = """

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  for (n, ci) in env.constants.map₂.toList do
    if n.isInternal then continue
    let isObs := ci.type.getAppFn.isConstOf ``Organum.Obs
    let isList := ci.type.isAppOf ``List && ci.type.getAppArgs[0]!.getAppFn.isConstOf ``Organum.Obs
    if isObs || isList then
      let obsT := if isObs then ci.type else ci.type.getAppArgs[0]!
      let alpha := obsT.getAppArgs[0]!
      let mut work : Array Name := alpha.getUsedConstants
      let mut seen : Array Name := #[]
      let mut fuel := 400
      while !work.isEmpty && fuel > 0 do
        fuel := fuel - 1
        let c := work.back!
        work := work.pop
        if seen.contains c then continue
        seen := seen.push c
        if (env.getModuleIdxFor? c).isNone then
          match env.find? c with
          | some (.inductInfo iv) =>
            for k in iv.ctors do
              if let some ki := env.find? k then work := work ++ ki.type.getUsedConstants
          | some (.defnInfo dv) => work := work ++ dv.value.getUsedConstants ++ dv.type.getUsedConstants
          | _ => pure ()
      let rd := seen.filter fun c => match env.getModuleIdxFor? c with
        | some i => (`Reading).isPrefixOf (env.header.moduleNames[i.toNat]!)
        | none => false
      let own := seen.filter fun c => (env.getModuleIdxFor? c).isNone
      logInfo m!"OBSTYPE {n} R: {rd.toList} O: {own.toList}"
"""

_REUSE = """

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let mut used : Array Name := #[]
  for (n, ci) in env.constants.map₂.toList do
    if n.isInternal then continue
    let cs := ci.type.getUsedConstants ++ (ci.value?.map (·.getUsedConstants)).getD #[]
    for c in cs do
      if let some i := env.getModuleIdxFor? c then
        let m := env.header.moduleNames[i.toNat]!
        if (`Reading).isPrefixOf m && !used.contains c then used := used.push c
  for c in used.toList do
    let m := env.header.moduleNames[(env.getModuleIdxFor? c).get!.toNat]!
    logInfo m!"REUSE {m} {c}"
"""


def type_info(src: str, package: Path, lean_path: str | None = None, timeout: int = 600) -> dict:
    """For each observation constant (or list of them) of a compiled file: the constants of the Reading library
    and the file's own constants that its conditions type reaches (own structures are expanded to their fields)."""
    out = _lean(src + _TYPEINFO, package, lean_path, timeout)
    res = {}
    for m in re.finditer(r"OBSTYPE (\S+) R: \[(.*?)\] O: \[(.*?)\]", out, re.S):
        split = lambda t: [x.strip() for x in t.split(",") if x.strip()]
        res[m.group(1)] = {"reading": split(m.group(2)), "own": split(m.group(3))}
    return res


def reuse(src: str, package: Path, lean_path: str | None = None, timeout: int = 600) -> list[tuple[str, str]]:
    """(module, constant) of every Reading-library constant that the file's own declarations use."""
    out = _lean(src + _REUSE, package, lean_path, timeout)
    return sorted(set(re.findall(r"REUSE (\S+) (\S+)", out)))


def signatures(src: str, names: list[str], package: Path, lean_path: str | None = None, timeout: int = 600) -> dict:
    """The type of each named constant (for an inductive or structure: its constructors' types), as printed by Lean."""
    lst = ", ".join("`" + n for n in names)
    code = f"""

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  for n in [{lst}] do
    match env.find? n with
    | some (.inductInfo iv) =>
      for k in iv.ctors do
        if let some ki := env.find? k then logInfo m!"SIG {{n}} ::: {{k}} : {{ki.type.dbgToString}}"
    | some ci => logInfo m!"SIG {{n}} ::: : {{ci.type.dbgToString}}"
    | none => logInfo m!"SIG {{n}} ::: MISSING"
"""
    out = _lean(src + code, package, lean_path, timeout)
    res: dict = {}
    for m in re.finditer(r"SIG (\S+) ::: ([^\n]*)", out):
        res.setdefault(m.group(1), []).append(m.group(2).strip())
    return res


_SLOTS = """

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let tag (e : Expr) : String :=
    match e.getAppFn with
    | .const c _ =>
      match env.getModuleIdxFor? c with
      | some i => s!"{env.header.moduleNames[i.toNat]!}:{c}"
      | none => s!"own:{c}"
    | _ => "?"
  for (n, ci) in env.constants.map₂.toList do
    if n.isInternal then continue
    let isObs := ci.type.getAppFn.isConstOf ``Organum.Obs
    let isList := ci.type.isAppOf ``List && ci.type.getAppArgs[0]!.getAppFn.isConstOf ``Organum.Obs
    if isObs || isList then
      let t := if isObs then ci.type else ci.type.getAppArgs[0]!
      let a := t.getAppArgs
      logInfo m!"SLOTS {n} S={tag a[0]!} P={tag a[1]!} C={tag a[2]!} M={tag a[3]!}"
"""

_SLOTWORDS = """

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  for (n, ci) in env.constants.map₂.toList do
    if n.isInternal then continue
    for (cls, nm) in [(``Organum.Subject, "subject"), (``Organum.Property, "property"),
                      (``Organum.Conditions, "conditions"), (``Organum.ObsMethod, "method")] do
      if ci.type.getAppFn.isConstOf cls then
        match ci.type.getAppArgs[0]!.getAppFn with
        | .const c _ => logInfo m!"SLOTWORD {nm} {c}"
        | _ => pure ()
"""


def slot_types(src: str, package: Path, lean_path: str | None = None, timeout: int = 600) -> dict:
    """For each observation constant (or list of them): where the type of each slot comes from, as
    `own:<name>` (declared in the file), `Reading.<module>:<name>` (the reading library) or
    `<other module>:<name>` (the core library)."""
    out = _lean(src + _SLOTS, package, lean_path, timeout)
    res = {}
    for m in re.finditer(r"SLOTS (\S+) S=(\S+) P=(\S+) C=(\S+) M=(\S+)", out):
        res[m.group(1)] = dict(zip("SPCM", m.groups()[1:]))
    return res


def slot_words(src: str, package: Path, lean_path: str | None = None, timeout: int = 600) -> list[tuple[str, str]]:
    """(slot, type) for every instance of a slot class declared in the file."""
    out = _lean(src + _SLOTWORDS, package, lean_path, timeout)
    return sorted(set(re.findall(r"SLOTWORD (\w+) (\S+)", out)))

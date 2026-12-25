/-  lake env lean --run uses.lean MODULE THEOREM PREFIX
Prints the axioms of a theorem, then every constant under PREFIX that its proof uses, read from the compiled file.
It looks inside the module's own helpers and stops at anything from another module. -/
import Lean
open Lean

partial def visit (env : Environment) (home : Name) (pre : Name) : List Name → NameSet → List Name → List Name
  | [], _, out => out
  | n :: rest, seen, out =>
    if seen.contains n then visit env home pre rest seen out else
    let seen := seen.insert n
    let out := if pre.isPrefixOf n then n :: out else out
    let inside := match env.getModuleIdxFor? n with
      | some i => env.header.moduleNames[i.toNat]! == home
      | none => true
    match inside, env.find? n with
    | true, some c =>
      let used := c.type.getUsedConstants ++ ((c.value? (allowOpaque := true)).map (·.getUsedConstants)).getD #[]
      visit env home pre (used.toList ++ rest) seen out
    | _, _ => visit env home pre rest seen out

def main (args : List String) : IO UInt32 := do
  let [m, t, p] := args | return 1
  initSearchPath (← findSysroot)
  let env ← importModules #[{ module := m.toName }] {}
  for n in visit env m.toName p.toName [t.toName] {} [] do IO.println s!"{n}"
  return 0

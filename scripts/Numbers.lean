import Lean
open Lean

/-! Lists every theorem of the Results modules that states a number, one per line:
`module theorem axiom,axiom,... number|number|...`. The numbers are the quoted strings in
its statement (`Prints x "0.246"`), or the whole number it says a count equals.
Usage: `lake env lean --run scripts/Numbers.lean Results.Gate Results.PartB ...` -/

/-- the quoted strings of a statement. -/
partial def strings : Expr → Array String
  | .lit (.strVal s) => #[s]
  | .app f a => strings f ++ strings a
  | .lam _ t b _ | .forallE _ t b _ => strings t ++ strings b
  | .letE _ t v b _ => strings t ++ strings v ++ strings b
  | .mdata _ e | .proj _ _ e => strings e
  | _ => #[]

/-- the whole numbers of a list written out in full. -/
partial def listed (e : Expr) : Option (Array String) :=
  if e.isAppOfArity ``List.cons 3 then do
    let n ← e.appFn!.appArg!.nat?
    return #[toString n] ++ (← listed e.appArg!)
  else if e.isAppOfArity ``List.nil 1 then some #[] else none

/-- the number a statement `count = n` gives, or the numbers of `counts = [n, m, ...]`. -/
def equals (e : Expr) : Array String :=
  if e.isAppOfArity ``Eq 3 then
    match e.appArg!.nat? with
    | some n => #[toString n]
    | none => (listed e.appArg!).getD #[]
  else #[]

def main (mods : List String) : IO Unit := do
  initSearchPath (← findSysroot)
  let names := mods.map String.toName
  let env ← importModules (names.map (fun m => { module := m })).toArray {}
  for mod in names do
    let some idx := env.getModuleIdx? mod | throw <| IO.userError s!"no module {mod}"
    for n in env.header.moduleData[idx.toNat]!.constNames do
      if n.isInternal then continue
      let some (.thmInfo i) := env.find? n | continue
      let found := let s := strings i.type; if s.isEmpty then equals i.type else s
      let (axs, _) ← (collectAxioms n : CoreM _).toIO { fileName := "", fileMap := default } { env }
      IO.println s!"{mod}\t{n}\t{",".intercalate (axs.toList.map toString)}\t{"|".intercalate found.toList}"

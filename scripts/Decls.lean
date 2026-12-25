import Lean
open Lean

/-! Lists the paper's declarations and Organum.Core's, one per line:
`name kind axiom,axiom,...`, where kind is `theorem` or `def`.
Usage: `lake env lean --run scripts/Decls.lean` -/

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let env ← importModules #[{ module := `Lewis2026 }, { module := `PaperClaims }] {}
  for mod in [`Lewis2026, `PaperClaims, `Organum.Core] do
    let some idx := env.getModuleIdx? mod | throw <| IO.userError s!"no module {mod}"
    for n in env.header.moduleData[idx.toNat]!.constNames do
      if n.isInternal then continue
      let some ci := env.find? n | continue
      let kind := match ci with | .thmInfo _ => "theorem" | _ => "def"
      let (axs, _) ← (collectAxioms n : CoreM _).toIO { fileName := "", fileMap := default } { env }
      IO.println s!"{n} {kind} {",".intercalate (axs.toList.map toString)}"

import Lean
open Lean

/-! The decision gate's comparison. Usage:
`lake env lean --run Gate.lean Organum.<challenge module> Organum.<submission module> <challenge> <theorem>`

Our challenge was elaborated in its own module, before the submission existed. Here both compiled files are
loaded as data: no code, notation, instance or option of the submission runs. The kernel is then asked one
question: does the submitted theorem prove that challenge? Nothing is parsed or elaborated beside the
submission, so it cannot change what the challenge says.

Prints one JSON line: `ok`, `why`, `axioms` and `records` (reached from the challenge or the proof). -/

partial def reach (env : Environment) (n : Name) : StateM NameSet Unit := do
  if (← get).contains n then return
  modify (·.insert n)
  let some ci := env.find? n | return
  for m in ci.type.getUsedConstants ++ ((ci.value? (allowOpaque := true)).map Expr.getUsedConstants |>.getD #[]) do
    reach env m

def names (l : List Name) : Json := toJson (l.map toString)

def answer (ok : Bool) (why : String) (more : List (String × Json) := []) : IO Unit :=
  IO.println (Json.mkObj ([("ok", toJson ok), ("why", toJson why)] ++ more)).compress

def main (args : List String) : IO Unit := do
  let [cm, sm, c, t] := args.map String.toName | throw <| IO.userError "four names"
  initSearchPath (← findSysroot)
  -- the challenge as it was built, with only our own files loaded
  let clean ← importModules #[{module := cm}] {} (loadExts := false)
  let some (.defnInfo want) := clean.find? c | throw <| IO.userError "no challenge"
  -- a file that declares a name we already use cannot be loaded beside ours
  let env ← try importModules #[{module := cm}, {module := sm}] {} (loadExts := false)
    catch e => return ← answer false s!"cannot be loaded beside the challenge: {e}"
  let some (.defnInfo got) := env.find? c | return ← answer false "the challenge is gone"
  unless got.value == want.value && got.type == want.type do return ← answer false "the challenge changed"
  let some (.thmInfo thm) := env.find? t | return ← answer false s!"no theorem {t}"
  unless thm.levelParams.isEmpty do return ← answer false "the theorem has universe parameters"
  let d := Declaration.thmDecl { name := `Accepted, levelParams := [], type := mkConst c, value := mkConst t }
  match env.toKernelEnv.addDecl {} d with
  | .error _ => answer false "does not prove the challenge"
  | .ok _ =>
    let ((), seen) := (do reach env c; reach env t : StateM NameSet Unit).run {}
    let all := seen.toList
    let ax := all.filter fun n => (env.find? n).any (· matches .axiomInfo _)
    let recs := all.filter fun n => (env.find? n).any (·.type.isAppOf `Organum.Record)
    answer true "" [("axioms", names ax), ("records", names recs)]

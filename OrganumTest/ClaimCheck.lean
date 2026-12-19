import Organum
import Lean.Elab.Command

/-!
# The check on claims

`#check_claims` looks at every declaration of the current file. It fails when

* a declaration is an axiom, or depends on an axiom other than `propext`, `Classical.choice` and
  `Quot.sound` (so also on `sorry`); or
* a claim (a declaration whose type ends in `Organum.Outcome`) takes a hypothesis that is not a
  named `Organum.Premise`.
-/

open Lean Meta Elab Command

/-- Fail unless the current file assumes nothing silently. -/
elab "#check_claims" : command => do
  let env ← getEnv
  let ok : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut claims := 0
  for (name, info) in env.constants.map₂.toList do
    if info matches .axiomInfo _ then throwError "{name} is an axiom"
    for a in ← collectAxioms name do
      unless ok.contains a do throwError "{name} depends on {a}"
    if name.isInternalDetail then continue
    let bad ← liftTermElabM <| forallTelescopeReducing info.type fun xs body => do
      unless body.getAppFn.isConstOf ``Organum.Outcome do return (none : Option MessageData)
      for x in xs do
        let decl ← x.fvarId!.getDecl
        if ← isProp decl.type then
          unless decl.type.getAppFn.isConstOf ``Organum.Premise do
            return some m!"claim {name}: hypothesis `{decl.userName}` is not a Premise"
          if decl.userName.hasMacroScopes then
            return some m!"claim {name}: a premise is not named"
      return some m!""
    match bad with
    | none => pure ()
    | some msg =>
      let s ← msg.toString
      if s == "" then claims := claims + 1 else throwError msg
  logInfo m!"@@CLAIMS {claims}@@"

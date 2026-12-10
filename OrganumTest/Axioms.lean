/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum

/-!
# Axiom checks

Run at build time. The build fails when

* any declaration in an `Organum` module is an axiom, or depends on an axiom other than
  `propext`, `Classical.choice` and `Quot.sound` (this catches `sorry`, which is the axiom
  `sorryAx`, and `native_decide`, which rests on `Lean.ofReduceBool`); or
* the two ported theorems depend on other axioms than they did at their tags, or the level
  coverage theorem and the conformal route on others than the ported coverage theorem.
-/

open Lean Elab Command

/-- The axioms of Lean's standard library. -/
def standardAxioms : List Name := [``propext, ``Classical.choice, ``Quot.sound]

/-- Fail unless every declaration in an `Organum` module rests only on `standardAxioms`. -/
elab "#check_organum_axioms" : command => do
  let env ← getEnv
  let mut n := 0
  for (name, info) in env.constants.map₁.toList do
    let some idx := env.getModuleIdxFor? name | continue
    unless (`Organum).isPrefixOf env.header.moduleNames[idx.toNat]! do continue
    if info matches .axiomInfo _ then throwError "{name} is an axiom"
    for a in ← collectAxioms name do
      unless standardAxioms.contains a do throwError "{name} depends on {a}"
    n := n + 1
  if n == 0 then throwError "no Organum declarations found"

#check_organum_axioms

/-- info: 'Organum.Conformal.coverage' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Organum.Conformal.coverage

/-- info: 'Organum.sae_blocks' does not depend on any axioms -/
#guard_msgs in #print axioms Organum.sae_blocks

/-- info: 'Organum.Conformal.coverageAt' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Organum.Conformal.coverageAt

/-- info: 'Organum.Conformal.band_valid' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Organum.Conformal.band_valid

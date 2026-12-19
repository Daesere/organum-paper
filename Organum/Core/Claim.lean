/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/

/-!
# Premises and claims

A claim is a statement over records, and where it stands. What a claim takes without proving it
is written as a premise: a named parameter of the claim, with a warrant that says why it is taken.
Nothing is assumed in any other way: there is no `axiom` and no `sorry`.

A claim that needs no premise:

`def larger : Outcome (a < b) := .proved (by decide)`

A claim resting on a premise, named in its signature and used as `sameSample.holds`:

`def equal (sameSample : Premise .asserted (a = b)) : Outcome (a = b) := .proved sameSample.holds`

## Main definitions

* `Organum.Warrant`: constructed, derived, tested or asserted.
* `Organum.Premise`: a statement taken as a hypothesis, with its warrant.
* `Organum.Outcome`: proved, disproved, open or not identified.
-/

namespace Organum

/-- Why a premise is taken. -/
inductive Warrant where
  /-- true by how the data or the objects were made -/
  | constructed
  /-- follows from other things the paper establishes -/
  | derived
  /-- the paper checked it against data -/
  | tested
  /-- the paper states it without support -/
  | asserted
  deriving DecidableEq, Repr

/-- A premise: the statement `statement`, taken with the warrant `warrant`. A claim takes it as a
named parameter. -/
structure Premise (warrant : Warrant) (statement : Prop) : Prop where
  /-- the statement itself -/
  holds : statement

/-- Where the claim `statement` stands. -/
inductive Outcome (statement : Prop) : Type where
  /-- the statement is proved -/
  | proved (proof : statement)
  /-- its negation is proved -/
  | disproved (refutation : ¬ statement)
  /-- neither yet -/
  | «open»
  /-- the data cannot settle it: more than one answer is compatible with them -/
  | notIdentified

end Organum

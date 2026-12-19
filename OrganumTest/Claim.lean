/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import OrganumTest.ClaimCheck

/-!
# Blocks, premises and claims

One block of data and a report in it, a claim of each outcome, and the check that a claim's
premises are named parameters and that nothing is assumed by `axiom` or `sorry`.
-/

namespace OrganumTest.ClaimTest

open Organum

/-- A computed block. -/
def runs : DataBlock := { id := ⟨1⟩, generation := some .computed, frame := "41 solids" }

/-- A block the paper says nothing about. -/
def unknown : DataBlock := { id := ⟨2⟩ }

example : unknown.generation = none := rfl

example : (6 : Nat) = [Generation.observational, .randomized, .instrumented, .timeOrdered,
    .panel, .computed].length := rfl

/-- A kind word for the test. -/
structure Sample where
  deriving DecidableEq, Repr

instance : Subject Sample := ⟨⟩

/-- A report that names its block. -/
def report : Report Sample PUnit PUnit PUnit U.one :=
  { id := ⟨1⟩, subject := { id := ⟨1⟩, kind := {} }, property := ⟨⟩, conditions := ⟨⟩,
    method := ⟨⟩, value := .point ⟨3⟩, source := ⟨0⟩, kind := .simulation, block := some runs.id }

/-- A claim proved with no premise. -/
def proved : Outcome ((1 : Nat) < 2) := .proved (by decide)

/-- A claim disproved. -/
def disproved : Outcome ((2 : Nat) < 1) := .disproved (by decide)

/-- A claim left open. -/
def stillOpen : Outcome (∀ n : Nat, 0 ≤ n) := .«open»

/-- A claim the data cannot settle. -/
def notSettled : Outcome ((0 : Nat) = 1) := .notIdentified

/-- A claim resting on a named premise. -/
def resting (a b : Nat) (sameSample : Premise .asserted (a = b)) : Outcome (b = a) :=
  .proved sameSample.holds.symm

/-- info: @@CLAIMS 5@@ -/
#guard_msgs in #check_claims

end OrganumTest.ClaimTest

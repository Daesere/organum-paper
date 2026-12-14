/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum

/-!
# Entities, value shapes and relations

One entity declared once, a report of it in each value shape, and one relation of each kind.
-/

namespace OrganumTest.EntityTest

open Organum

/-- A kind word for the tests. -/
structure Crystal where
  deriving DecidableEq, Repr

instance : Subject Crystal := ⟨⟩

/-- Gallium arsenide. -/
def gaas : Entity Crystal := { id := ⟨1⟩, kind := {}, formula := "GaAs", phase := "zinc blende" }

/-- A report of `gaas` with a given value. -/
def report (n : Nat) (v : Value U.one) : Report Crystal PUnit PUnit PUnit U.one :=
  { id := ⟨n⟩, subject := gaas, property := ⟨⟩, conditions := ⟨⟩, method := ⟨⟩, value := v,
    source := ⟨0⟩, kind := .measurement }

/-- One value of every shape. -/
def shapes : List (Value U.one) :=
  [.point ⟨1⟩, .point ⟨1⟩ (some ⟨1⟩), .interval ⟨1⟩ ⟨2⟩, .bound .below ⟨3⟩, .category "direct",
    .count ⟨9⟩ (some 10), .statistic ⟨4⟩ (some 20), .comparison .ratio ⟨1⟩ ⟨2⟩,
    .parameter ⟨5⟩, .trend "temperature" .decreasing,
    .seriesPoint ⟨6⟩ ⟨"magnetic field", U.one, 15⟩]

example : shapes.length = 11 := rfl

example : (report 1 (.point ⟨1⟩)).subject.formula = "GaAs" := rfl

example : (report 1 (.point ⟨1⟩)).subject.label = "" := rfl

example : (Value.point ⟨1⟩ : Value U.one) ≠ .statistic ⟨1⟩ := by decide

/-- One relation of every kind. -/
def relations : List Relation :=
  [.sameEntity ⟨1⟩ ⟨2⟩, .repeats ⟨2⟩ ⟨1⟩, .derivedFrom ⟨3⟩ [⟨1⟩, ⟨2⟩], .comparedWith ⟨1⟩ ⟨2⟩,
    .partOf ⟨1⟩ ⟨3⟩, .seriesOf [⟨1⟩, ⟨2⟩]]

example : relations.Nodup := by decide

/-- info: 'OrganumTest.EntityTest.relations' does not depend on any axioms -/
#guard_msgs in #print axioms relations

end OrganumTest.EntityTest

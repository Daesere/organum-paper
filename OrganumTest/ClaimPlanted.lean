/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import OrganumTest.ClaimCheck

/-!
# The check on claims refuses what it should

A hypothesis that is not a `Premise`, and an axiom.
-/

namespace OrganumTest.ClaimPlanted

open Organum

/-- A claim that takes a bare hypothesis. -/
def bare (a b : Nat) (h : a = b) : Outcome (b = a) := .proved h.symm

/--
error: claim OrganumTest.ClaimPlanted.bare: hypothesis `h` is not a Premise
-/
#guard_msgs in #check_claims

end OrganumTest.ClaimPlanted

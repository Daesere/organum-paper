/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Observation

/-!
# How the environment drew the hidden results

A challenge states, as Lean data, how its hidden results were drawn, so that a likelihood can
take the draw as its premise.

## Main definitions

* `Organum.GroupDraw`: one group's membership: its revealed cases and how many are withheld.
* `Organum.Draw`: the groups, fixed first, then the draw from a seed.
* `Organum.Draw.WellFormed`: every group keeps at least one case revealed.

## Implementation notes

The environment fixes the groups, records their digest (which commits to every group's members),
and only then draws. In each group it splits the cases into a fitting part, revealed in the
challenge, and a withheld part, of which it shows only the number. It then hides one withheld
case, each equally likely; the other withheld cases are the calibration cases. Both choices are
made by a generator seeded with the digest and `seed`. The challenge file states the hypothesis
this gives (`Organum.DrawHypothesis.uniformAmongWithheld`); the answer cannot state its own.
-/

namespace Organum

/-- One group's part of a draw. -/
structure GroupDraw where
  /-- the group's values of the grouping features, as written by the environment -/
  key : String
  /-- the ids of the group's revealed cases: the fitting part -/
  revealed : List Nat
  /-- how many of the group's cases are withheld: the calibration cases and the hidden one -/
  withheld : Nat
  deriving DecidableEq, Repr

/-- A draw: groups fixed before it, then each group split into revealed and withheld cases. -/
structure Draw where
  /-- the digest of the fixed groups, computed before the draw -/
  groupsDigest : String
  /-- the seed, with the digest, of the random choices -/
  seed : Nat
  /-- each group's membership -/
  groups : List GroupDraw
  deriving Repr

namespace Draw

/-- Every group keeps at least one case revealed. -/
def WellFormed (d : Draw) : Prop := ∀ g ∈ d.groups, g.revealed ≠ []

instance (d : Draw) : Decidable d.WellFormed := by
  unfold WellFormed; infer_instance

/-- How many cases were hidden in all: one in each group with a withheld case. -/
def hiddenCount (d : Draw) : Nat := (d.groups.filter (0 < ·.withheld)).length

theorem hiddenCount_nil (s : String) (n : Nat) : hiddenCount ⟨s, n, []⟩ = 0 := rfl

end Draw

end Organum

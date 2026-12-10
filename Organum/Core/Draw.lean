/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Observation

/-!
# How the environment drew the hidden results

A challenge states, as Lean data, how its hidden results were drawn, so that a likelihood an
answer states can take the draw as its premise.

## Main definitions

* `Organum.GroupDraw`: one group's size and how many of its cases were hidden.
* `Organum.Draw`: the groups, fixed first, then the draw from a seed.
* `Organum.Draw.WellFormed`: every group keeps at least one case revealed.

## Implementation notes

The environment fixes the groups, records their digest, and only then draws: in each group it
hides `hidden` of `size` cases, chosen uniformly at random without replacement by a generator
seeded with the digest and `seed`.
-/

namespace Organum

/-- One group's part of a draw. -/
structure GroupDraw where
  /-- how many cases the group has -/
  size : Nat
  /-- how many of them were hidden -/
  hidden : Nat
  deriving DecidableEq, Repr

/-- A draw: groups fixed before it, then hidden cases chosen in each group. -/
structure Draw where
  /-- the digest of the fixed groups, computed before the draw -/
  groupsDigest : String
  /-- the seed, with the digest, of the random choice -/
  seed : Nat
  /-- each group's size and number hidden -/
  groups : List GroupDraw
  deriving Repr

namespace Draw

/-- Every group keeps at least one case revealed. -/
def WellFormed (d : Draw) : Prop := ∀ g ∈ d.groups, g.hidden < g.size

instance (d : Draw) : Decidable d.WellFormed := by
  unfold WellFormed; infer_instance

/-- How many cases were hidden in all. -/
def hiddenCount (d : Draw) : Nat := (d.groups.map GroupDraw.hidden).sum

theorem hiddenCount_nil (s : String) (n : Nat) : hiddenCount ⟨s, n, []⟩ = 0 := rfl

end Draw

end Organum

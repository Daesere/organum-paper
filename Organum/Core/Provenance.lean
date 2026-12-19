/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/

/-!
# Where a block of data comes from

A block of data is a set of observations that were generated together: one experiment, one survey,
one panel, one batch of computations. How it was generated, how any assignment was made and what
population or sampling frame it stands for are recorded once per block, and each report names its
block.

## Main definitions

* `Organum.Generation`: observational, randomized, instrumented, time-ordered, panel or computed.
* `Organum.DataBlock`: a block's number, generation, assignment and sampling frame.
-/

namespace Organum

/-- How a block of data was generated. -/
inductive Generation where
  /-- observed as it occurred, with nothing assigned -/
  | observational
  /-- treatments assigned at random -/
  | randomized
  /-- variation from an instrument outside the units' own choice -/
  | instrumented
  /-- observations ordered in time -/
  | timeOrdered
  /-- the same units observed repeatedly -/
  | panel
  /-- produced by running a computation or a simulation -/
  | computed
  deriving DecidableEq, Repr

/-- A block's number within its paper. -/
structure BlockId where
  /-- the block's number -/
  id : Nat
  deriving DecidableEq, Repr

/-- A block of data, declared once. A field the paper does not give is left empty. -/
structure DataBlock where
  /-- the block's number -/
  id : BlockId
  /-- how the data were generated, if the paper says -/
  generation : Option Generation := none
  /-- how any assignment was made, as the paper says it -/
  assignment : String := ""
  /-- the population or sampling frame -/
  frame : String := ""
  deriving DecidableEq, Repr

end Organum

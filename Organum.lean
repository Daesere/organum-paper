/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Unit
import Organum.Core.Observation
import Organum.Core.Block
import Organum.Core.Draw
import Organum.Core.Coverage
import Organum.Core.CoverageAt
import Organum.Core.Likelihood
import Organum.Core.Band
import Organum.Core.Quantity
import Organum.Core.Conditions
import Organum.Core.Provenance
import Organum.Core.Claim
import Organum.Core.Entity
import Organum.Materials.Units
import Organum.Materials.Words

/-!
# Organum

Lean used as it stands, extended from mathematics to empirical claims by what is put in the
files. This root module imports the core: units in the type, the observation record and its source
table, the error sum with the block lemma, the record of a draw, the finite coverage theorem
for the split-conformal interval, the same theorem at any level and for any score, the likelihood
statement an accepted band must have, the conformal band that is its first proved route,
quantities in any unit with proved conversions, and the kinds of condition: numbers, labels and
finite sets of labels; and the entities of a paper, the shapes a reported value can take and the
kinds of relation between observations; where each block of data comes from; and premises and
claims.
-/

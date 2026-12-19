/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import OrganumTest.ClaimCheck

/-!
# The check on claims refuses an axiom
-/

namespace OrganumTest.ClaimPlantedAxiom

/-- A planted axiom. -/
axiom assumed : (1 : Nat) = 2

/-- error: OrganumTest.ClaimPlantedAxiom.assumed is an axiom -/
#guard_msgs in #check_claims

end OrganumTest.ClaimPlantedAxiom

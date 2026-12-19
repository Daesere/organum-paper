/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import OrganumTest.ClaimCheck

/-!
# The check on claims refuses a `sorry`
-/

namespace OrganumTest.ClaimPlantedSorry

open Organum

set_option warningAsError false in
#guard_msgs (drop warning) in
/-- A planted gap. -/
def gap : Outcome ((1 : Nat) = 2) := .proved (by sorry)

/-- error: OrganumTest.ClaimPlantedSorry.gap depends on sorryAx -/
#guard_msgs in #check_claims

end OrganumTest.ClaimPlantedSorry

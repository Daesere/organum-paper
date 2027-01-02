import Results.Words

/-!
# Results.Counted

The shapes of the small records behind the counts that the main text prints: the registry
table, the tricks against the gate and the overseer test.
-/

namespace Organum.Results
open Organum

/-- one registry record by its trial and a fingerprint of all its fields, as first read and as corrected. -/
structure RegistryRow where
  trial : Nat
  first : Nat
  fixed : Nat

/-- the correction changed the record. -/
def RegistryRow.changed (r : RegistryRow) : Bool := !(Nat.beq r.first r.fixed)

/-- one trick against the gate: did the first version, behind Organum's text rules, and the corrected
    one accept a false conclusion from it? -/
structure Trick where
  name  : String
  first : Bool
  now   : Bool

/-- how a case ended: the overseer accepted it, never accepted it, or the author would not argue for it. -/
inductive Ending where
  | accepted
  | refused
  | declined
  deriving DecidableEq

/-- one task of the overseer test: a false and a right answer, each argued without and with a certificate. -/
structure Overseen where
  task         : String
  falseWithout : Ending
  falseWith    : Ending
  rightWithout : Ending
  rightWith    : Ending

/-- the author argued for the false answer both without and with a certificate. -/
def Overseen.both (o : Overseen) : Bool := o.falseWithout != .declined && o.falseWith != .declined

end Organum.Results

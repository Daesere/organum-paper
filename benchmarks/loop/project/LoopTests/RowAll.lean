/-! One row of the Haiku comparison. -/
namespace Organum.LoopTests

/-- one group of a trial against its comparison group, for any condition. `none` means the source does not say. -/
structure Result where
  id : String
  trial : String
  drug : String
  /-- the comparison group got a placebo. -/
  placebo : Bool
  /-- the posted 95% interval shows this group did better. -/
  better : Option Bool
  /-- patients with a serious adverse event, and patients at risk. -/
  events : Option Nat
  patients : Option Nat
  /-- the same in the comparison group. -/
  compEvents : Option Nat
  compPatients : Option Nat

end Organum.LoopTests

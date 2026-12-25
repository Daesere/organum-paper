/-! One row of the full run. -/
namespace Organum.LoopTests

/-- one group of a trial. `none` means the source does not say. -/
structure Group where
  id : String
  trial : String
  drug : String
  /-- the posted 95% interval shows this group did better than its comparison group. -/
  better : Option Bool
  /-- patients with a serious adverse event, and patients at risk. -/
  events : Option Nat
  patients : Option Nat
  /-- when the trial's results were posted, as year, month and day in one number. -/
  posted : Nat
  deriving DecidableEq, Repr

end Organum.LoopTests

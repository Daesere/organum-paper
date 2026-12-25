/-! The words of the challenges. -/
namespace Organum.LoopTests

/-- one arm of a trial against its comparison arm. `none` means the source does not say. -/
structure Arm where
  id : String
  trial : String
  drug : String
  /-- the comparison arm got a placebo. -/
  placebo : Bool
  /-- the posted 95% interval shows this arm did better. -/
  better : Option Bool
  /-- how much more HbA1c fell than in the comparison arm, in points. -/
  gain : Rat
  /-- patients with a serious adverse event, and patients at risk. -/
  events : Option Nat
  patients : Option Nat
  /-- the same in the comparison arm. -/
  compEvents : Option Nat
  compPatients : Option Nat

end Organum.LoopTests

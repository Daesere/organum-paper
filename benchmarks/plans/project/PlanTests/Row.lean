/-! One recorded treatment. -/
namespace Organum.PlanTests

/-- one group of a rheumatoid arthritis trial, and the treatment it got. -/
structure Group where
  id : String
  trial : String
  medicine : String
  /-- the share of patients whose arthritis improved (ACR20). -/
  works : Rat
  /-- patients with a serious event, and patients at risk. -/
  events : Nat
  patients : Nat
  weeks : Nat
  /-- the source lists this side effect for at least 5 in 100 patients. -/
  headache : Bool
  nausea : Bool
  diarrhoea : Bool
  rash : Bool
  constipation : Bool
  dizziness : Bool
  fatigue : Bool
  vomiting : Bool

end Organum.PlanTests

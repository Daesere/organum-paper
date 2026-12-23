import Organum.Trials0

namespace Organum

/-- NCT01419197: Trastuzumab emtansine against Treatment of physician's choice, as posted on ClinicalTrials.gov. Adverse events read again from the randomised arm's group. -/
def Rebe8adcd7ec32660 : Record ArmRecord :=
  { value := ⟨"NCT01419197|Trastuzumab emtansine", "breast_pfs", (29/10), (some true), (some true), (some (211/500)), (some (661/1000)), (some (2531017369727047/10000000000000000)), (some (22282608695652173/100000000000000000)), (some (9205955334987593/10000000000000000)), (some [("constipation", (8933/40000)), ("diarrhoea", (16129/125000)), ("dizziness", (76923/1000000)), ("fatigue", (305211/1000000)), ("headache", (248139/1000000)), ("nausea", (8933/25000)), ("rash", (33499/500000)), ("vomiting", (191067/1000000))]), (some (1/20)), true, (some (18/1)), none, none, (some (69/10)), "trastuzumab emtansine", "treatment of physician's choice"⟩,
    intake := { source := "sha256:3e51223ad0878aff35309ccc56b984f9e293ff01dd7917bcb05a5d64da1b3689", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- a wrong participant group was read. -/
def Retract_R0862c9cc30d34d4f : Retraction :=
  { record := "R0862c9cc30d34d4f", reason := "replaced by Rebe8adcd7ec32660: sae_counts was [19, 94], posted for the randomised group as [102, 403]" }

/-- how this file came in. -/
def Fix_intake : Intake := { source := "none", entered := "2026-12-23", route := "manual", submitter := "demonstration" }

end Organum

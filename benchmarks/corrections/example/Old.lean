import Organum.Trials0

namespace Organum

/-- the records task cx-200-N-07 was given. -/
def cx_200_N_07_list1 : List ArmRecord :=
  [Ref031fad0df9e0a5.value, Rfc41f66d1ad965bf.value, R3d804bfed84bca58.value, R8323a3b9452ec67d.value, R0862c9cc30d34d4f.value, R31306afdc6f0be1a.value, Rbcbbe121dbf0e149.value, Rfa7a6dc022a52db3.value, Rcccac8183e1913d8.value, Rf05945331d7f3e2c.value, Rcd722bc448c83e8d.value, R46d3cd3d637bdbf0.value, Rc478af212332cfe9.value, Re6bd8e490d447626.value, Rfebb6078390c307e.value, R06852b13e1395ad3.value, Re815b7abf2a47751.value, R9ead9bc3ea0c2ab4.value, Reb672a5e69432155.value, R847d716f69734c13.value, R1e542762a00dc57f.value, R9b131f4de89288b0.value]

/-- the saved answer to step 1 meets its requirement. -/
theorem cx_200_N_07_step1 : pickBestId cx_200_N_07_list1 (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "constipation" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (65/1) a)) ArmRecord.lowSae "NCT02657434|Arm A (Atezolizumab + Carboplatin or Cisplatin + Pemetrexed" = true := by decide +kernel

/-- the decision of task cx-200-N-07, from all its steps. -/
theorem cx_200_N_07_decision :
    (pickBestId cx_200_N_07_list1 (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "constipation" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (65/1) a)) ArmRecord.lowSae "NCT02657434|Arm A (Atezolizumab + Carboplatin or Cisplatin + Pemetrexed" = true) :=
  cx_200_N_07_step1

/-- how this file came in. -/
def Old_intake : Intake := { source := "none", entered := "2026-12-23", route := "manual", submitter := "demonstration" }

end Organum

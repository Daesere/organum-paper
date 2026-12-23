import Organum.Arms

namespace Organum

/-- NCT00968812: Canagliflozin 300 mg against Glimepiride, as posted on ClinicalTrials.gov. -/
def Ref031fad0df9e0a5 : Record ArmRecord :=
  { value := ⟨"NCT00968812|Canagliflozin 300 mg", "t2d_hba1c", (3/25), (some true), (some true), (some (-217/1000)), (some (-23/1000)), (some (1211340206185567/12500000000000000)), (some (2863070539419087/20000000000000000)), (some (42061855670103093/100000000000000000)), (some [("diarrhoea", (20103/250000)), ("headache", (29897/500000)), ("nausea", (5567/100000))]), (some (1/20)), true, (some (18/1)), (some (80/1)), (some (52/1)), none, "canagliflozin+metformin", "glimepiride+metformin"⟩,
    intake := { source := "sha256:e3181a7f9766101f0fb912b406e1cb37c6f39324629af9302299588138e202d8", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00545077: Arm B: ET with Bevacizumab (ET-B) against Arm A: Endocrine Therapy (ET), as posted on ClinicalTrials.gov. -/
def Rfc41f66d1ad965bf : Record ArmRecord :=
  { value := ⟨"NCT00545077|Arm B: ET with Bevacizumab (ET-B)", "breast_pfs", (49/10), none, none, none, none, (some (3368421052631579/10000000000000000)), (some (11413043478260869/100000000000000000)), (some (1/1)), (some [("diarrhoea", (28421/200000)), ("fatigue", (531579/1000000)), ("nausea", (1/5)), ("vomiting", (121053/1000000))]), (some (0/1)), true, (some (18/1)), none, none, (some (3/10)), "bevacizumab+fulvestrant+letrozole", "fulvestrant+letrozole"⟩,
    intake := { source := "sha256:38f3de00d4d4ca52c916e5d49c9316f45ad70975075a5760fa2fd36d24963d18", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT03117049: ONO-4538 group against Placebo group, as posted on ClinicalTrials.gov. -/
def R3d804bfed84bca58 : Record ArmRecord :=
  { value := ⟨"NCT03117049|ONO-4538 group", "nsclc_pfs", (4/1), none, none, none, none, (some (5641025641025641/10000000000000000)), (some (4290909090909091/10000000000000000)), (some (9926739926739927/10000000000000000)), (some [("constipation", (549451/1000000)), ("diarrhoea", (296703/1000000)), ("dizziness", (3663/100000)), ("fatigue", (10989/125000)), ("headache", (25641/200000)), ("nausea", (157509/500000)), ("rash", (10989/31250)), ("vomiting", (3663/31250))]), (some (1/50)), false, (some (20/1)), none, none, (some (7/10)), "bevacizumab+carboplatin+ono-4538+paclitaxel", "bevacizumab+carboplatin+paclitaxel"⟩,
    intake := { source := "sha256:db0b6184a803172cc0ee92d5e8e5f788b1c42a32ec918c0da88a5c9f7f711f53", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00865020: Aliskiren 300 mg against Telmisartan 80 mg, as posted on ClinicalTrials.gov. -/
def R8323a3b9452ec67d : Record ArmRecord :=
  { value := ⟨"NCT00865020|Aliskiren 300 mg", "htn_sbp", (381/100), none, none, none, none, (some (14598540145985401/2000000000000000000)), (some (620347394540943/50000000000000000)), (some (72992700729927/2000000000000000)), (some [("headache", (2281/62500))]), (some (1/20)), true, (some (18/1)), none, (some (13/1)), (some (53/25)), "aliskiren", "telmisartan"⟩,
    intake := { source := "sha256:73916cc59f06699c7382b4e9937bb1cd5fd122804cfe8d6475cd26ad953cacdd", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT01419197: Trastuzumab emtansine against Treatment of physician's choice, as posted on ClinicalTrials.gov. -/
def R0862c9cc30d34d4f : Record ArmRecord :=
  { value := ⟨"NCT01419197|Trastuzumab emtansine", "breast_pfs", (29/10), (some true), (some true), (some (211/500)), (some (661/1000)), (some (20212765957446807/100000000000000000)), (some (22282608695652173/100000000000000000)), (some (1574468085106383/2000000000000000)), (some [("constipation", (18617/250000)), ("diarrhoea", (106383/1000000)), ("dizziness", (6383/100000)), ("fatigue", (106383/1000000)), ("headache", (170213/1000000)), ("nausea", (170213/1000000)), ("rash", (0/1)), ("vomiting", (106383/1000000))]), (some (1/20)), true, (some (18/1)), none, none, (some (69/10)), "trastuzumab emtansine", "treatment of physician's choice"⟩,
    intake := { source := "sha256:3e51223ad0878aff35309ccc56b984f9e293ff01dd7917bcb05a5d64da1b3689", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT02045446: Stereotactic Body Radiation Therapy against Maintenance chemotherapy, as posted on ClinicalTrials.gov. -/
def R31306afdc6f0be1a : Record ArmRecord :=
  { value := ⟨"NCT02045446|Stereotactic Body Radiation Therapy", "nsclc_pfs", (31/5), (some true), (some true), (some (113/1000)), (some (163/200)), (some (2857142857142857/5000000000000000)), (some (2/5)), (some (1/1)), (some [("constipation", (428571/1000000)), ("diarrhoea", (142857/1000000)), ("dizziness", (357143/1000000)), ("fatigue", (571429/1000000)), ("headache", (142857/1000000)), ("nausea", (642857/1000000)), ("rash", (71429/1000000)), ("vomiting", (142857/500000))]), (some (0/1)), true, (some (18/1)), (some (99/1)), (some (2609/10)), none, "maintenance chemotherapy+stereotactic body radiation therapy", "maintenance chemotherapy"⟩,
    intake := { source := "sha256:14fca05b343e5f8f998852ffc266837491ad509c4f3ae55c210704deb2307026", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT03066830: Sotagliflozin 400 mg against Placebo, as posted on ClinicalTrials.gov. -/
def Rbcbbe121dbf0e149 : Record ArmRecord :=
  { value := ⟨"NCT03066830|Sotagliflozin 400 mg", "t2d_hba1c", (19/25), (some true), (some true), (some (-473/500)), (some (-287/500)), (some (6299212598425197/50000000000000000)), (some (7905138339920949/50000000000000000)), (some (2795275590551181/10000000000000000)), (some [("diarrhoea", (43307/500000))]), (some (1/20)), false, (some (18/1)), none, (some (26/1)), (some (141/100)), "sotagliflozin", "metformin+sulfonylurea"⟩,
    intake := { source := "sha256:8127dbb5b3baeb2cedf8811ee0605f1de5c5db45ef06fcaed17496478e726ff5", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT01473381: Vilazodone 20 mg/day against Placebo, as posted on ClinicalTrials.gov. -/
def Rfa7a6dc022a52db3 : Record ArmRecord :=
  { value := ⟨"NCT01473381|Vilazodone 20 mg/day", "mdd_scale", (257/100), (some true), (some true), (some (-43/10)), (some (-21/25)), (some (1736111111111111/125000000000000000)), (some (5338078291814947/500000000000000000)), (some (2916666666666667/5000000000000000)), (some [("diarrhoea", (260417/1000000)), ("dizziness", (1/16)), ("fatigue", (19097/500000)), ("headache", (145833/1000000)), ("nausea", (107639/500000)), ("vomiting", (19097/500000))]), (some (1/20)), false, (some (18/1)), (some (70/1)), (some (10/1)), none, "vilazodone", ""⟩,
    intake := { source := "sha256:2c4fd5f0303c7c23057f89c77fe354d35d45e0c07a076dc61311e26fb9a85efc", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT05454410: MIJ821 10 mg against Placebo, as posted on ClinicalTrials.gov. -/
def Rcccac8183e1913d8 : Record ArmRecord :=
  { value := ⟨"NCT05454410|MIJ821 10 mg", "mdd_scale", (26/5), none, none, none, none, (some (0/1)), (some (0/1)), (some (3333333333333333/5000000000000000)), (some [("dizziness", (66667/1000000)), ("headache", (1/5)), ("nausea", (0/1))]), (some (1/20)), false, (some (18/1)), (some (65/1)), (some (142857/1000000)), none, "mij821 subcutaneous injection", ""⟩,
    intake := { source := "sha256:26dbf98e8f10631d5a7115ed00d940e32a6f3e6e631d7b28542d3a348b66f53a", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT01582451: LY2605541 against Insulin glargine, as posted on ClinicalTrials.gov. -/
def Rf05945331d7f3e2c : Record ArmRecord :=
  { value := ⟨"NCT01582451|LY2605541", "t2d_hba1c", (53/100), none, none, none, none, (some (1180327868852459/10000000000000000)), (some (13836477987421383/100000000000000000)), (some (3655737704918033/5000000000000000)), (some [("diarrhoea", (12459/200000)), ("dizziness", (22951/1000000)), ("headache", (2459/50000)), ("nausea", (2459/62500)), ("rash", (32787/1000000))]), (some (3/100)), true, (some (18/1)), none, (some (26/1)), (some (11/25)), "ly2605541", "insulin glargine"⟩,
    intake := { source := "sha256:9304abde17f214316ec3468c956b628fd6efdb7b7fa1c240e5b8f38538a07cac", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT02066389: Upadacitinib 12 mg BID against Placebo, as posted on ClinicalTrials.gov. -/
def Rcd722bc448c83e8d : Record ArmRecord :=
  { value := ⟨"NCT02066389|Upadacitinib 12 mg BID", "ra_acr20", (158/5), none, none, none, none, (some (1/50)), (some (0/1)), (some (17/50)), (some [("diarrhoea", (3/50)), ("headache", (3/50))]), (some (1/20)), false, (some (18/1)), (some (100/1)), (some (12/1)), (some (152/5)), "upadacitinib", ""⟩,
    intake := { source := "sha256:ab150d17b47048bdfe3141f4c5e0389cbc7dbf0f2199e6d44888b8baf2d592d0", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00758836: Telcagepant 280 mg +APAP 1000 mg against Placebo, as posted on ClinicalTrials.gov. -/
def R46d3cd3d637bdbf0 : Record ArmRecord :=
  { value := ⟨"NCT00758836|Telcagepant 280 mg +APAP 1000 mg", "migraine_painfree", (137/5), none, none, none, none, (some (0/1)), (some (0/1)), (some (3007518796992481/25000000000000000)), (some [("fatigue", (6579/125000)), ("nausea", (18797/500000))]), (some (0/1)), false, (some (18/1)), none, (some (2381/200000)), (some (393/10)), "acetominophen+telcagepant", ""⟩,
    intake := { source := "sha256:707aabe67e97ef2943547e6853d71a93959567cc6112fdd1c68edf9b4e83ad28", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT01157078: TC-5214 against Placebo, as posted on ClinicalTrials.gov. -/
def Rc478af212332cfe9 : Record ArmRecord :=
  { value := ⟨"NCT01157078|TC-5214", "mdd_scale", (1/1), (some false), (some false), (some (-157/50)), (some (111/100)), (some (6369426751592357/1000000000000000000)), (some (0/1)), (some (1019108280254777/2000000000000000)), (some [("constipation", (121019/1000000)), ("diarrhoea", (95541/1000000)), ("dizziness", (22293/500000)), ("fatigue", (2293/40000)), ("headache", (121019/1000000)), ("nausea", (76433/1000000)), ("vomiting", (12739/500000))]), (some (1/50)), false, (some (18/1)), (some (65/1)), (some (16/1)), (some (2/5)), "tc-5214", ""⟩,
    intake := { source := "sha256:49792cb8ef577ff910dd050900ba3f9b34188160253a1331a536681f7dd593c5", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00856284: Metformin + Alogliptin 12.5 mg against Metformin + Glipizide, as posted on ClinicalTrials.gov. -/
def Re6bd8e490d447626 : Record ArmRecord :=
  { value := ⟨"NCT00856284|Metformin + Alogliptin 12.5 mg", "t2d_hba1c", (2/25), none, none, none, none, (some (1970217640320733/20000000000000000)), (some (291283084004603/3125000000000000)), (some (1970217640320733/2500000000000000)), (some [("diarrhoea", (68729/1000000)), ("dizziness", (27491/1000000)), ("fatigue", (2291/100000)), ("headache", (25773/500000)), ("nausea", (32073/1000000))]), (some (3/100)), true, (some (18/1)), (some (80/1)), (some (52/1)), (some (61/50)), "alogliptin+metformin", "glipizide+metformin"⟩,
    intake := { source := "sha256:94c7611ea5780caddf8d96cc652b77478757c35d56c7ce72a1efa5b493fddb55", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00804986: 0.5 mg LY2428757 against Placebo, as posted on ClinicalTrials.gov. -/
def Rfebb6078390c307e : Record ArmRecord :=
  { value := ⟨"NCT00804986|0.5 mg LY2428757", "t2d_hba1c", (47/100), (some true), (some true), (some (-83/100)), (some (-11/100)), (some (1736111111111111/62500000000000000)), (some (0/1)), (some (2638888888888889/5000000000000000)), (some [("constipation", (0/1)), ("diarrhoea", (83333/1000000)), ("dizziness", (13889/500000)), ("fatigue", (0/1)), ("headache", (13889/250000)), ("nausea", (13889/500000)), ("rash", (0/1)), ("vomiting", (0/1))]), (some (1/50)), false, (some (18/1)), (some (70/1)), (some (12/1)), none, "ly2428757", ""⟩,
    intake := { source := "sha256:1cc1742f5feb585312aa7696f1f98d86615f9755f099005a0fcb4ae1f3259144", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00430495: Atacicept 150 mg against Placebo, as posted on ClinicalTrials.gov. -/
def R06852b13e1395ad3 : Record ArmRecord :=
  { value := ⟨"NCT00430495|Atacicept 150 mg", "ra_acr20", (101/10), none, none, none, none, (some (5/64)), (some (967741935483871/20000000000000000)), (some (13/32)), (some [("constipation", (1/32)), ("diarrhoea", (5/64)), ("headache", (3/64)), ("nausea", (1/64))]), (some (1/20)), false, (some (18/1)), none, (some (26/1)), (some (22/5)), "atacicept", ""⟩,
    intake := { source := "sha256:7eb51a8779f7eeea87f64bdb3a1f94ad172a6dd7780a5f3eefff6d0fbf168571", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00094757: Sitagliptin 200 mg against Placebo/Pioglitazone, as posted on ClinicalTrials.gov. -/
def Re815b7abf2a47751 : Record ArmRecord :=
  { value := ⟨"NCT00094757|Sitagliptin 200 mg", "t2d_hba1c", (12/25), (some true), (some true), (some (-7/10)), (some (-13/50)), (some (2912621359223301/50000000000000000)), (some (9090909090909091/100000000000000000)), (some (2669902912621359/10000000000000000)), (some [("headache", (26699/500000))]), (some (1/20)), false, (some (18/1)), (some (75/1)), (some (18/1)), none, "comparator: sitagliptin", "comparator: pioglitazone"⟩,
    intake := { source := "sha256:5f7154f169549a6f6a0eade032909a7b7304e8ac7c6fea2e5d67916de32952d5", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT02657434: Arm A (Atezolizumab + Carboplatin or Cisplatin + Pemetrexed against Arm B (Carboplatin or Cisplatin + Pemetrexed), as posted on ClinicalTrials.gov. -/
def R9ead9bc3ea0c2ab4 : Record ArmRecord :=
  { value := ⟨"NCT02657434|Arm A (Atezolizumab + Carboplatin or Cisplatin + Pemetrexed", "nsclc_pfs", (5/2), (some true), (some true), (some (471/1000)), (some (671/1000)), (some (5120274914089347/10000000000000000)), (some (33211678832116787/100000000000000000)), (some (4725085910652921/5000000000000000)), (some [("constipation", (316151/1000000)), ("diarrhoea", (103093/500000)), ("dizziness", (16323/250000)), ("fatigue", (121993/500000)), ("headache", (4811/40000)), ("nausea", (4811/12500)), ("rash", (140893/1000000)), ("vomiting", (199313/1000000))]), (some (1/20)), true, (some (18/1)), none, none, (some (39/10)), "atezolizumab+carboplatin+cisplatin+pemetrexed", "carboplatin+cisplatin+pemetrexed"⟩,
    intake := { source := "sha256:0e007730238e915cf230adc165d1c6f7e076312fdbeae0a67ee501ba0ea1d11b", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT02589639: empagliflozin 25 mg against placebo, as posted on ClinicalTrials.gov. -/
def Reb672a5e69432155 : Record ArmRecord :=
  { value := ⟨"NCT02589639|empagliflozin 25 mg", "t2d_hba1c", (1/1), (some true), (some true), (some (-59/50)), (some (-41/50)), (some (8888888888888889/100000000000000000)), (some (6666666666666667/100000000000000000)), (some (5333333333333333/10000000000000000)), (some []), (some (1/20)), false, (some (20/1)), (some (74/1)), (some (16/1)), none, "empagliflozin", ""⟩,
    intake := { source := "sha256:bdad3de6e734cdb61ca801ae2ce8b605461c103901b93d06bd92bc1a4d534638", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT00760214: Azilsartan Medoxomil 40 mg QD against Ramipril 10 mg QD, as posted on ClinicalTrials.gov. -/
def R847d716f69734c13 : Record ArmRecord :=
  { value := ⟨"NCT00760214|Azilsartan Medoxomil 40 mg QD", "htn_sbp", (841/100), (some true), (some true), (some (-276/25)), (some (-289/50)), (some (3401360544217687/125000000000000000)), (some (10238907849829351/500000000000000000)), (some (116921768707483/1562500000000000)), (some []), (some (1/20)), true, (some (18/1)), none, (some (24/1)), (some (531/100)), "azilsartan medoxomil", "ramipril"⟩,
    intake := { source := "sha256:b2b5a242a6789b55dc313837849a122d8614f7d02367eba1f237fcf7af475060", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT04233801: Empagliflozin 10 mg against Placebo, as posted on ClinicalTrials.gov. -/
def R1e542762a00dc57f : Record ArmRecord :=
  { value := ⟨"NCT04233801|Empagliflozin 10 mg", "t2d_hba1c", (99/100), (some true), (some true), (some (-32/25)), (some (-71/100)), (some (136986301369863/1000000000000000)), (some (410958904109589/5000000000000000)), (some (3698630136986301/10000000000000000)), (some []), (some (1/20)), false, (some (18/1)), (some (75/1)), (some (24/1)), (some (2/1)), "empagliflozin", ""⟩,
    intake := { source := "sha256:331c3a2284ce9e636896e0edcf2e95e8c8245ea035654fd79d34999a92bedd3a", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- NCT06280235: 5 mg BI 1569912 against Placebo, as posted on ClinicalTrials.gov. -/
def R9b131f4de89288b0 : Record ArmRecord :=
  { value := ⟨"NCT06280235|5 mg BI 1569912", "mdd_scale", (-21/5), (some false), (some true), (some (3/10)), (some (81/10)), (some (0/1)), (some (6329113924050633/500000000000000000)), (some (1/5)), (some [("dizziness", (1/40)), ("headache", (3/40))]), (some (1/20)), false, (some (18/1)), (some (65/1)), (some (6/1)), none, "bi 1569912", ""⟩,
    intake := { source := "sha256:251290470cf06cb378dbc605b6923878c39df29d0f2585ee96d794fce8f2590e", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

end Organum

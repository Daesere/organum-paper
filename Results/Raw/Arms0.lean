import Results.Raw.ArmIntake

/-!
# Results.Raw.Arms0

Trial arms with posted serious adverse event counts.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- NCT00022672: trastuzumab + anastrozole. -/
def arm0 : Arm :=
  ⟨0, 22672, ⟨⟨"NCT00022672|trastuzumab + anastrozole", "breast_pfs", (12/5), none, none, none, none, (some (25/103)), (some (4/29)), (some (4320388349514563/5000000000000000)), (some [("constipation", (26699/250000)), ("diarrhoea", (7767/40000)), ("dizziness", (97087/1000000)), ("fatigue", (26699/125000)), ("headache", (67961/500000)), ("nausea", (145631/1000000)), ("rash", (14563/250000)), ("vomiting", (203883/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (23/5)), "anastrazole+trastuzumab", "anastrazole"⟩, armIntake⟩,
    some ⟨⟨"NCT00022672|trastuzumab + anastrozole", "breast_pfs", (12/5), none, none, none, none, (some (25/103)), (some (3/52)), (some (4320388349514563/5000000000000000)), (some [("constipation", (26699/250000)), ("diarrhoea", (7767/40000)), ("dizziness", (97087/1000000)), ("fatigue", (26699/125000)), ("headache", (67961/500000)), ("nausea", (145631/1000000)), ("rash", (14563/250000)), ("vomiting", (203883/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (23/5)), "anastrazole+trastuzumab", "anastrazole"⟩, fixedIntake⟩⟩

/-- NCT00071812: Belimumab 1 mg/kg plus SOC. -/
def arm1 : Arm :=
  ⟨1, 71812, ⟨⟨"NCT00071812|Belimumab 1 mg/kg plus SOC", "ra_acr20", (94/5), (some true), (some true), (some (24/5)), (some (164/5)), (some (5/72)), (some (5/69)), (some (3263888888888889/5000000000000000)), (some [("diarrhoea", (83333/1000000)), ("dizziness", (13889/500000)), ("fatigue", (17361/250000)), ("headache", (48611/500000)), ("nausea", (13889/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (24)), (some (27/5)), "belimumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT00071812: Belimumab 10 mg/kg plus SOC. -/
def arm2 : Arm :=
  ⟨2, 71812, ⟨⟨"NCT00071812|Belimumab 10 mg/kg plus SOC", "ra_acr20", (123/10), (some false), (some false), (some (-13/10)), (some (129/5)), (some (6/71)), (some (5/69)), (some (7605633802816901/10000000000000000)), (some [("diarrhoea", (28169/250000)), ("dizziness", (28169/500000)), ("fatigue", (3081/31250)), ("headache", (28169/250000)), ("nausea", (21127/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (24)), (some (49/5)), "belimumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT00071812: Belimumab 4 mg/kg plus SOC. -/
def arm3 : Arm :=
  ⟨3, 71812, ⟨⟨"NCT00071812|Belimumab 4 mg/kg plus SOC", "ra_acr20", (19/2), (some false), (some false), (some (-39/10)), (some (227/10)), (some (5/71)), (some (5/69)), (some (676056338028169/1000000000000000)), (some [("diarrhoea", (28169/1000000)), ("dizziness", (28169/1000000)), ("fatigue", (84507/1000000)), ("headache", (70423/1000000)), ("nausea", (84507/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (24)), (some (21/5)), "belimumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT00085839: Erlotinib. -/
def arm4 : Arm :=
  ⟨4, 85839, ⟨⟨"NCT00085839|Erlotinib", "nsclc_pfs", (-161/100), none, none, none, none, (some (6/13)), (some (13/51)), (some (9807692307692307/10000000000000000)), (some [("constipation", (105769/500000)), ("diarrhoea", (230769/500000)), ("dizziness", (173077/1000000)), ("fatigue", (73077/200000)), ("headache", (48077/500000)), ("nausea", (173077/500000)), ("rash", (230769/1000000)), ("vomiting", (230769/1000000))]), (some (3/100)), true, (some (18)), none, none, (some (-74/25)), "tarceva", "combination carboplatin and paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT00086515: Sitagliptin 100 mg. -/
def arm5 : Arm :=
  ⟨5, 86515, ⟨⟨"NCT00086515|Sitagliptin 100 mg", "t2d_hba1c", (13/20), (some true), (some true), (some (-77/100)), (some (-53/100)), (some (27/232)), (some (7/79)), (some (4525862068965517/10000000000000000)), (some [("diarrhoea", (12069/200000)), ("headache", (43103/1000000))]), (some (1/20)), false, (some (18)), (some (78)), (some (24)), none, "metformin+pioglitazone+sitagliptin", "metformin+pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00094757: Sitagliptin 100 mg. -/
def arm6 : Arm :=
  ⟨6, 94757, ⟨⟨"NCT00094757|Sitagliptin 100 mg", "t2d_hba1c", (3/5), (some true), (some true), (some (-41/50)), (some (-39/100)), (some (3/41)), (some (1/11)), (some (34146341463414637/100000000000000000)), (some [("headache", (12683/200000))]), (some (1/20)), false, (some (18)), (some (75)), (some (18)), none, "comparator: sitagliptin", "comparator: pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00094757: Sitagliptin 200 mg. -/
def arm7 : Arm :=
  ⟨7, 94757, ⟨⟨"NCT00094757|Sitagliptin 200 mg", "t2d_hba1c", (12/25), (some true), (some true), (some (-7/10)), (some (-13/50)), (some (6/103)), (some (1/11)), (some (2669902912621359/10000000000000000)), (some [("headache", (26699/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (18)), none, "comparator: sitagliptin", "comparator: pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00094770: Sitagliptin 100 mg. -/
def arm8 : Arm :=
  ⟨8, 94770, ⟨⟨"NCT00094770|Sitagliptin 100 mg", "t2d_hba1c", (0), none, none, none, none, (some (16/147)), (some (1/8)), (some (5408163265306123/10000000000000000)), (some [("diarrhoea", (71429/1000000)), ("headache", (28061/500000))]), (some (1/20)), true, (some (18)), (some (78)), (some (52)), (some (13/5)), "sitagliptin", "comparator: glipizide"⟩, armIntake⟩,
    none⟩

/-- NCT00095199: Cetuximab & Pemetrexed. -/
def arm9 : Arm :=
  ⟨9, 95199, ⟨⟨"NCT00095199|Cetuximab & Pemetrexed", "nsclc_pfs", (13/100), (some false), (some false), (some (87/100)), (some (121/100)), (some (119/292)), (some (86/289)), (some (4948630136986301/5000000000000000)), (some [("constipation", (256849/1000000)), ("diarrhoea", (277397/1000000)), ("dizziness", (140411/1000000)), ("fatigue", (67637/125000)), ("headache", (68493/1000000)), ("nausea", (191781/500000)), ("rash", (68493/1000000)), ("vomiting", (40411/200000))]), (some (1/20)), true, (some (18)), none, none, (some (-43/50)), "cetuximab+pemetrexed", "pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT00106535: Tocilizumab 4 mg/kg + Methotrexate. -/
def arm10 : Arm :=
  ⟨10, 106535, ⟨⟨"NCT00106535|Tocilizumab 4 mg/kg + Methotrexate", "ra_acr20", (118/5), none, none, none, none, (some (58/599)), (some (13/196)), (some (1011686143572621/2000000000000000)), (some [("diarrhoea", (38397/1000000)), ("headache", (5217/125000)), ("nausea", (793/25000))]), (some (1/20)), false, (some (18)), none, (some (24)), (some (77/5)), "methotrexate+tocilizumab", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT00106535|Tocilizumab 4 mg/kg + Methotrexate", "ra_acr20", (118/5), none, none, none, none, none, (some (13/196)), none, none, (some (1/20)), false, (some (18)), none, (some (24)), (some (77/5)), "methotrexate+tocilizumab", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT00106535: Tocilizumab 8 mg/kg + Methotrexate. -/
def arm11 : Arm :=
  ⟨11, 106535, ⟨⟨"NCT00106535|Tocilizumab 8 mg/kg + Methotrexate", "ra_acr20", (293/10), none, none, none, none, (some (267/1054)), (some (13/196)), (some (1980550284629981/2500000000000000)), (some [("diarrhoea", (16129/200000)), ("headache", (83491/1000000)), ("nausea", (13093/200000))]), (some (1/20)), false, (some (18)), none, (some (24)), (some (45/2)), "methotrexate+tocilizumab", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT00106535|Tocilizumab 8 mg/kg + Methotrexate", "ra_acr20", (293/10), none, none, none, none, none, (some (13/196)), none, none, (some (1/20)), false, (some (18)), none, (some (24)), (some (45/2)), "methotrexate+tocilizumab", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT00106704: Sitagliptin. -/
def arm12 : Arm :=
  ⟨12, 106704, ⟨⟨"NCT00106704|Sitagliptin", "t2d_hba1c", (73/100), (some true), (some true), (some (-90)), (some (-57/100)), (some (17/222)), (some (13/219)), (some (2972972972972973/10000000000000000)), (some [("headache", (63063/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), none, "comparator: sitagliptin", "comparator: pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00111800: DEN 15 mg. -/
def arm13 : Arm :=
  ⟨13, 111800, ⟨⟨"NCT00111800|DEN 15 mg", "t2d_hba1c", (9/20), (some true), (some true), (some (-37/50)), (some (-4/25)), (some (0)), (some (1/64)), (some (8333333333333333/50000000000000000)), (some [("diarrhoea", (947/62500)), ("nausea", (30303/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (14/25)), "den", ""⟩, armIntake⟩,
    none⟩

/-- NCT00111800: DEN 2.5 mg. -/
def arm14 : Arm :=
  ⟨14, 111800, ⟨⟨"NCT00111800|DEN 2.5 mg", "t2d_hba1c", (7/25), (some false), (some false), (some (-29/50)), (some (1/100)), (some (1/61)), (some (1/64)), (some (8196721311475409/100000000000000000)), (some [("diarrhoea", (16393/1000000)), ("nausea", (32787/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (3/20)), "den", ""⟩, armIntake⟩,
    none⟩

/-- NCT00111800: DEN 30 mg. -/
def arm15 : Arm :=
  ⟨15, 111800, ⟨⟨"NCT00111800|DEN 30 mg", "t2d_hba1c", (4/5), (some true), (some true), (some (-109/100)), (some (-1/2)), (some (1/15)), (some (1/64)), (some (1/10)), (some [("diarrhoea", (1/20)), ("nausea", (16667/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (-3/20)), "den", ""⟩, armIntake⟩,
    none⟩

/-- NCT00111800: DEN 45 mg. -/
def arm16 : Arm :=
  ⟨16, 111800, ⟨⟨"NCT00111800|DEN 45 mg", "t2d_hba1c", (21/25), (some true), (some true), (some (-113/100)), (some (-11/20)), (some (3/61)), (some (1/64)), (some (2459016393442623/50000000000000000)), (some [("diarrhoea", (16393/1000000)), ("nausea", (0))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (23/50)), "den", ""⟩, armIntake⟩,
    none⟩

/-- NCT00111800: DEN 7.5 mg. -/
def arm17 : Arm :=
  ⟨17, 111800, ⟨⟨"NCT00111800|DEN 7.5 mg", "t2d_hba1c", (53/100), (some true), (some true), (some (-41/50)), (some (-6/25)), (some (2/63)), (some (1/64)), (some (6349206349206349/50000000000000000)), (some [("diarrhoea", (0)), ("nausea", (15873/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (57/100)), "den", ""⟩, armIntake⟩,
    none⟩

/-- NCT00246571: A. -/
def arm18 : Arm :=
  ⟨18, 246571, ⟨⟨"NCT00246571|A", "breast_pfs", (7/10), (some false), (some false), (some (8889/10000)), (some (407/250)), (some (21/103)), (some (4/11)), (some (9514563106796117/10000000000000000)), (some [("constipation", (165049/1000000)), ("diarrhoea", (252427/1000000)), ("dizziness", (14563/250000)), ("fatigue", (92233/250000)), ("headache", (63107/500000)), ("nausea", (69903/200000)), ("rash", (9709/1000000)), ("vomiting", (165049/1000000))]), (some (0)), true, (some (18)), none, none, (some (11/10)), "su011248", "chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT00281697: Standard chemotherapy + bevacizumab. -/
def arm19 : Arm :=
  ⟨19, 281697, ⟨⟨"NCT00281697|Standard chemotherapy + bevacizumab", "breast_pfs", (21/10), none, none, none, none, (some (56/229)), (some (3/17)), (some (3411572052401747/12500000000000000)), (some []), (some (1/20)), false, (some (18)), none, none, (some (4/5)), "bevacizumab+standard chemotherapy", "standard chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT00283244: Arm B. -/
def arm20 : Arm :=
  ⟨20, 283244, ⟨⟨"NCT00283244|Arm B", "nsclc_pfs", (-9/10), none, none, none, none, (some (1/3)), (some (4/11)), (some (1803921568627451/2000000000000000)), (some [("constipation", (156863/1000000)), ("diarrhoea", (127451/250000)), ("dizziness", (98039/1000000)), ("nausea", (176471/1000000)), ("vomiting", (2451/62500))]), (some (9/200)), true, (some (70)), (some (120)), none, (some (-1)), "erlotinib hydrochloride", "gemcitabine hydrochloride"⟩, armIntake⟩,
    none⟩

/-- NCT00283244: Arm C. -/
def arm21 : Arm :=
  ⟨21, 283244, ⟨⟨"NCT00283244|Arm C", "nsclc_pfs", (2/5), none, none, none, none, (some (26/51)), (some (4/11)), (some (9411764705882353/10000000000000000)), (some [("constipation", (147059/500000)), ("diarrhoea", (431373/1000000)), ("dizziness", (117647/1000000)), ("nausea", (12549/40000)), ("vomiting", (98039/1000000))]), (some (9/200)), true, (some (70)), (some (120)), none, (some (-6/5)), "erlotinib hydrochloride+gemcitabine hydrochloride", "gemcitabine hydrochloride"⟩, armIntake⟩,
    none⟩

/-- NCT00286455: Alogliptin 12.5 mg QD. -/
def arm22 : Arm :=
  ⟨22, 286455, ⟨⟨"NCT00286455|Alogliptin 12.5 mg QD", "t2d_hba1c", (27/50), (some true), (some true), (some (-19/25)), (some (-31/100)), (some (5/133)), (some (1/32)), (some (3609022556390977/10000000000000000)), (some [("constipation", (7519/500000)), ("dizziness", (1203/40000)), ("headache", (18797/250000)), ("nausea", (7519/1000000))]), (some (3/100)), false, (some (18)), (some (80)), (some (26)), (some (-37/100)), "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00286455: Alogliptin 25 mg QD. -/
def arm23 : Arm :=
  ⟨23, 286455, ⟨⟨"NCT00286455|Alogliptin 25 mg QD", "t2d_hba1c", (57/100), (some true), (some true), (some (-4/5)), (some (-7/20)), (some (1/132)), (some (1/32)), (some (29545454545454547/100000000000000000)), (some [("constipation", (947/125000)), ("dizziness", (947/62500)), ("headache", (34091/500000)), ("nausea", (947/62500))]), (some (3/100)), false, (some (18)), (some (80)), (some (26)), (some (-33/100)), "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00286494: Alogliptin 12.5 mg QD. -/
def arm24 : Arm :=
  ⟨24, 286494, ⟨⟨"NCT00286494|Alogliptin 12.5 mg QD", "t2d_hba1c", (47/100), (some true), (some true), (some (-67/100)), (some (-7/25)), (some (5/198)), (some (4/97)), (some (1919191919191919/5000000000000000)), (some [("diarrhoea", (30303/1000000)), ("dizziness", (17677/500000)), ("fatigue", (10101/500000)), ("headache", (10101/250000)), ("nausea", (9091/200000))]), (some (3/100)), true, (some (18)), (some (80)), (some (26)), (some (-1/10)), "alogliptin and pioglitazone", "pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00286494: Alogliptin 25 mg QD. -/
def arm25 : Arm :=
  ⟨25, 286494, ⟨⟨"NCT00286494|Alogliptin 25 mg QD", "t2d_hba1c", (61/100), (some true), (some true), (some (-4/5)), (some (-41/100)), (some (13/199)), (some (4/97)), (some (992462311557789/2500000000000000)), (some [("diarrhoea", (201/40000)), ("dizziness", (603/40000)), ("fatigue", (20101/1000000)), ("headache", (50251/1000000)), ("nausea", (30151/1000000))]), (some (3/100)), true, (some (18)), (some (80)), (some (26)), (some (-3/100)), "alogliptin and pioglitazone", "pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00309244: TI + Insulin glargine. -/
def arm26 : Arm :=
  ⟨26, 309244, ⟨⟨"NCT00309244|TI + Insulin glargine", "t2d_hba1c", (-3/25), (some false), (some false), (some (-1/20)), (some (29/100)), (some (37/323)), (some (31/331)), (some (6965944272445821/10000000000000000)), (some [("headache", (3483/62500))]), (some (1/20)), true, (some (18)), (some (80)), (some (52)), none, "technosphere\u00ae insulin inhalation powder", "70% insulin aspart protamine suspension and 30% insulin aspart injection"⟩, armIntake⟩,
    none⟩

/-- NCT00328172: BI 1356 0.5 mg. -/
def arm27 : Arm :=
  ⟨27, 328172, ⟨⟨"NCT00328172|BI 1356 0.5 mg", "t2d_hba1c", (7/50), (some false), (some false), (some (-41/100)), (some (7/50)), (some (1/58)), (some (1/67)), (some (25862068965517243/100000000000000000)), (some [("diarrhoea", (34483/1000000)), ("headache", (86207/1000000))]), (some (1/20)), false, (some (21)), (some (75)), (some (12)), none, "bi 1356 dose 1 once daily", ""⟩, armIntake⟩,
    none⟩

/-- NCT00328172: BI 1356 2.5 mg. -/
def arm28 : Arm :=
  ⟨28, 328172, ⟨⟨"NCT00328172|BI 1356 2.5 mg", "t2d_hba1c", (21/50), (some true), (some true), (some (-69/100)), (some (-7/50)), (some (2/57)), (some (1/67)), (some (631578947368421/4000000000000000)), (some [("diarrhoea", (0)), ("headache", (2193/125000))]), (some (1/20)), false, (some (21)), (some (75)), (some (12)), none, "bi 1356 dose 2 once daily", ""⟩, armIntake⟩,
    none⟩

/-- NCT00328172: BI 1356 5.0 mg. -/
def arm29 : Arm :=
  ⟨29, 328172, ⟨⟨"NCT00328172|BI 1356 5.0 mg", "t2d_hba1c", (23/50), (some true), (some true), (some (-37/50)), (some (-9/50)), (some (0)), (some (1/67)), (some (2909090909090909/20000000000000000)), (some [("diarrhoea", (9091/500000)), ("headache", (10909/200000))]), (some (1/20)), false, (some (21)), (some (75)), (some (12)), none, "bi 1356 dose 3 once daily", ""⟩, armIntake⟩,
    none⟩

/-- NCT00390455: Arm I (lapatinib). -/
def arm30 : Arm :=
  ⟨30, 390455, ⟨⟨"NCT00390455|Arm I (lapatinib)", "breast_pfs", (9/10), (some false), (some false), (some (41/50)), (some (133/100)), (some (4/47)), (some (14/137)), (some (9078014184397163/10000000000000000)), (some [("constipation", (35461/250000)), ("diarrhoea", (624113/1000000)), ("dizziness", (0)), ("fatigue", (553191/1000000)), ("headache", (4211/31250)), ("nausea", (173759/500000)), ("vomiting", (39007/250000))]), (some (0)), false, (some (18)), none, none, (some (7/2)), "fulvestrant+laboratory biomarker analysis+lapatinib ditosylate", "fulvestrant+laboratory biomarker analysis"⟩, armIntake⟩,
    none⟩

/-- NCT00413660: CP 690,550 1 mg BID. -/
def arm31 : Arm :=
  ⟨31, 413660, ⟨⟨"NCT00413660|CP 690,550 1 mg BID", "ra_acr20", (1091/100), none, none, none, none, (some (1/49)), (some (0)), (some (2857142857142857/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (142857/1000000)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (2551/62500)), ("nausea", (2551/62500)), ("rash", (2551/125000)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "cp-690,550", ""⟩, armIntake⟩,
    none⟩

/-- NCT00413660: CP 690,550 10 mg BID. -/
def arm32 : Arm :=
  ⟨32, 413660, ⟨⟨"NCT00413660|CP 690,550 10 mg BID", "ra_acr20", (547/25), none, none, none, none, (some (1/74)), (some (0)), (some (6081081081081081/10000000000000000)), (some [("constipation", (27027/1000000)), ("diarrhoea", (6757/500000)), ("dizziness", (40541/1000000)), ("fatigue", (27027/1000000)), ("headache", (40541/1000000)), ("nausea", (4223/62500)), ("rash", (27027/500000)), ("vomiting", (6757/500000))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "cp-690,550", ""⟩, armIntake⟩,
    none⟩

/-- NCT00413660: CP 690,550 15 mg. -/
def arm33 : Arm :=
  ⟨33, 413660, ⟨⟨"NCT00413660|CP 690,550 15 mg", "ra_acr20", (1977/100), none, none, none, none, (some (2/25)), (some (0)), (some (6133333333333333/10000000000000000)), (some [("constipation", (13333/1000000)), ("diarrhoea", (1/25)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (53333/1000000)), ("nausea", (53333/1000000)), ("rash", (26667/1000000)), ("vomiting", (26667/1000000))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "cp-690,550", ""⟩, armIntake⟩,
    none⟩

/-- NCT00413660: CP 690,550 3 mg BID. -/
def arm34 : Arm :=
  ⟨34, 413660, ⟨⟨"NCT00413660|CP 690,550 3 mg BID", "ra_acr20", (393/20), none, none, none, none, (some (4/55)), (some (0)), (some (2727272727272727/5000000000000000)), (some [("constipation", (9091/500000)), ("diarrhoea", (9091/500000)), ("dizziness", (9091/500000)), ("fatigue", (0)), ("headache", (0)), ("nausea", (10909/200000)), ("rash", (9091/250000)), ("vomiting", (9091/250000))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "cp-690,550", ""⟩, armIntake⟩,
    none⟩

/-- NCT00413660: CP 690,550 5 mg BID. -/
def arm35 : Arm :=
  ⟨35, 413660, ⟨⟨"NCT00413660|CP 690,550 5 mg BID", "ra_acr20", (2011/100), none, none, none, none, (some (4/71)), (some (0)), (some (5633802816901409/10000000000000000)), (some [("constipation", (2817/200000)), ("diarrhoea", (126761/1000000)), ("dizziness", (2817/200000)), ("fatigue", (2817/200000)), ("headache", (28169/1000000)), ("nausea", (21127/500000)), ("rash", (28169/1000000)), ("vomiting", (21127/500000))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "cp-690,550", ""⟩, armIntake⟩,
    none⟩

/-- NCT00413660: CP-690,550 20 mg QD. -/
def arm36 : Arm :=
  ⟨36, 413660, ⟨⟨"NCT00413660|CP-690,550 20 mg QD", "ra_acr20", (1001/50), none, none, none, none, (some (4/67)), (some (0)), (some (5522388059701493/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (597/40000)), ("dizziness", (597/40000)), ("fatigue", (29851/1000000)), ("headache", (16791/125000)), ("nausea", (29851/1000000)), ("rash", (597/40000)), ("vomiting", (59701/1000000))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "cp-690,550", ""⟩, armIntake⟩,
    none⟩

/-- NCT00422461: PF-00489791 10 mg. -/
def arm37 : Arm :=
  ⟨37, 422461, ⟨⟨"NCT00422461|PF-00489791 10 mg", "htn_sbp", (233/50), (some true), (some true), (some (-847/100)), (some (-17/20)), (some (0)), (some (1/34)), (some (11/32)), (some [("constipation", (1/32)), ("diarrhoea", (0)), ("dizziness", (1/32)), ("fatigue", (0)), ("headache", (7/32)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (70)), (some (4)), (some (114/25)), "pf-00489791", ""⟩, armIntake⟩,
    none⟩

/-- NCT00422461: PF-00489791 4 mg. -/
def arm38 : Arm :=
  ⟨38, 422461, ⟨⟨"NCT00422461|PF-00489791 4 mg", "htn_sbp", (14/5), (some false), (some false), (some (-597/100)), (some (9/25)), (some (1/34)), (some (1/34)), (some (3235294117647059/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (7353/125000)), ("dizziness", (7353/125000)), ("fatigue", (0)), ("headache", (17647/200000)), ("nausea", (7353/250000)), ("rash", (7353/125000)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (70)), (some (4)), (some (27/10)), "pf-00489791", ""⟩, armIntake⟩,
    none⟩

/-- NCT00430495: Atacicept 150 mg. -/
def arm39 : Arm :=
  ⟨39, 430495, ⟨⟨"NCT00430495|Atacicept 150 mg", "ra_acr20", (101/10), none, none, none, none, (some (5/64)), (some (3/62)), (some (13/32)), (some [("constipation", (1/32)), ("diarrhoea", (5/64)), ("headache", (3/64)), ("nausea", (1/64))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (22/5)), "atacicept", ""⟩, armIntake⟩,
    none⟩

/-- NCT00430495: Atacicept 25 mg. -/
def arm40 : Arm :=
  ⟨40, 430495, ⟨⟨"NCT00430495|Atacicept 25 mg", "ra_acr20", (13/10), none, none, none, none, (some (3/22)), (some (3/62)), (some (946969696969697/2500000000000000)), (some [("constipation", (30303/500000)), ("diarrhoea", (30303/500000)), ("headache", (90909/500000)), ("nausea", (37879/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (71/10)), "atacicept", ""⟩, armIntake⟩,
    none⟩

/-- NCT00430495: Atacicept 75 mg. -/
def arm41 : Arm :=
  ⟨41, 430495, ⟨⟨"NCT00430495|Atacicept 75 mg", "ra_acr20", (-8/5), none, none, none, none, (some (4/31)), (some (3/62)), (some (1032258064516129/4000000000000000)), (some [("constipation", (16129/1000000)), ("diarrhoea", (48387/500000)), ("headache", (16129/200000)), ("nausea", (16129/250000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (24/5)), "atacicept", ""⟩, armIntake⟩,
    none⟩

/-- NCT00434954: Exenatide Twice Daily (BID). -/
def arm42 : Arm :=
  ⟨42, 434954, ⟨⟨"NCT00434954|Exenatide Twice Daily (BID)", "t2d_hba1c", (-7/50), (some false), (some false), (some (-3/1000)), (some (291/1000)), (some (9/247)), (some (8/233)), (some (8259109311740891/20000000000000000)), (some [("diarrhoea", (1708/15625)), ("headache", (105263/1000000)), ("nausea", (37247/200000)), ("vomiting", (89069/1000000))]), (some (1/20)), true, (some (18)), (some (90)), (some (26)), (some (128/25)), "exenatide twice daily", "premixed insulin aspart twice daily"⟩, armIntake⟩,
    none⟩

/-- NCT00437645: Valsartan/amlodipine 160/5 mg. -/
def arm43 : Arm :=
  ⟨43, 437645, ⟨⟨"NCT00437645|Valsartan/amlodipine 160/5 mg", "htn_sbp", (171/100), (some true), (some true), (some (-3)), (some (-11/25)), (some (11/592)), (some (8/591)), (some (5152027027027027/50000000000000000)), (some [("headache", (6081/200000))]), (some (1/20)), true, (some (55)), none, (some (8)), (some (13/25)), "amlodipine+valsartan", "amlodipine+valsartan"⟩, armIntake⟩,
    none⟩

/-- NCT00448279: Chemotherapy, Trastuzumab. -/
def arm44 : Arm :=
  ⟨44, 448279, ⟨⟨"NCT00448279|Chemotherapy, Trastuzumab", "breast_pfs", (-3/10), none, none, none, none, (some (1/28)), (some (2/13)), (some (4642857142857143/5000000000000000)), (some [("constipation", (17857/500000)), ("diarrhoea", (178571/1000000)), ("fatigue", (17857/500000)), ("headache", (0)), ("nausea", (17857/500000)), ("vomiting", (17857/500000))]), (some (0)), true, (some (18)), none, (some (8)), (some (38/5)), "chemotherapy+trastuzumab", "chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT00497198: MCI-196. -/
def arm45 : Arm :=
  ⟨45, 497198, ⟨⟨"NCT00497198|MCI-196", "t2d_hba1c", (22/25), none, none, none, none, (some (1/92)), (some (5/91)), (some (5760869565217391/10000000000000000)), (some [("constipation", (26087/200000)), ("diarrhoea", (0)), ("dizziness", (1087/100000)), ("rash", (21739/1000000))]), (some (1/100)), false, (some (20)), none, (some (12)), none, "mci-196", ""⟩, armIntake⟩,
    none⟩

/-- NCT00522925: 3. -/
def arm46 : Arm :=
  ⟨46, 522925, ⟨⟨"NCT00522925|3", "htn_sbp", (15), none, none, none, none, (some (0)), (some (1/36)), (some (2631578947368421/10000000000000000)), (some [("fatigue", (0)), ("headache", (78947/1000000))]), (some (3/100)), false, (some (30)), (some (80)), (some (4)), none, "ps433540", ""⟩, armIntake⟩,
    none⟩

/-- NCT00528879: Dapagliflozin, 10 mg + Metformin. -/
def arm47 : Arm :=
  ⟨47, 528879, ⟨⟨"NCT00528879|Dapagliflozin, 10 mg + Metformin", "t2d_hba1c", (27/50), none, none, none, none, (some (14/135)), (some (14/137)), (some (1537037037037037/2500000000000000)), (some [("diarrhoea", (118519/1000000)), ("dizziness", (7407/1000000)), ("headache", (111111/1000000)), ("nausea", (12963/250000)), ("vomiting", (2963/100000))]), (some (1/20)), false, (some (18)), (some (77)), (some (24)), (some (197/100)), "dapagliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00528879: Dapagliflozin, 2.5 mg + Metformin. -/
def arm48 : Arm :=
  ⟨48, 528879, ⟨⟨"NCT00528879|Dapagliflozin, 2.5 mg + Metformin", "t2d_hba1c", (37/100), none, none, none, none, (some (15/137)), (some (14/137)), (some (127007299270073/200000000000000)), (some [("diarrhoea", (10219/200000)), ("dizziness", (2281/62500)), ("headache", (72993/1000000)), ("nausea", (10949/250000)), ("vomiting", (10949/250000))]), (some (1/20)), false, (some (18)), (some (77)), (some (24)), (some (33/25)), "dapagliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00530621: Pemetrexed + Enzastaurin. -/
def arm49 : Arm :=
  ⟨49, 530621, ⟨⟨"NCT00530621|Pemetrexed + Enzastaurin", "nsclc_pfs", (-3/50), (some false), (some false), (some (77/100)), (some (33/20)), (some (33/79)), (some (3/8)), (some (2310126582278481/2500000000000000)), (some [("constipation", (120253/500000)), ("diarrhoea", (21519/100000)), ("dizziness", (63291/500000)), ("fatigue", (291139/1000000)), ("headache", (2769/31250)), ("nausea", (481013/1000000)), ("rash", (164557/1000000)), ("vomiting", (120253/500000))]), (some (1/20)), false, (some (18)), none, none, (some (56/25)), "enzastaurin+pemetrexed", "pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT00541450: Sita/Met FDC. -/
def arm50 : Arm :=
  ⟨50, 541450, ⟨⟨"NCT00541450|Sita/Met FDC", "t2d_hba1c", (37/100), none, none, none, none, (some (4/111)), (some (3/230)), (some (9009009009009009/100000000000000000)), (some [("headache", (40541/1000000))]), (some (1/20)), true, (some (18)), (some (78)), (some (40)), none, "comparator: sitagliptin phosphate+sitagliptin phosphate  metformin hydrochloride", "comparator: pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00545077: Arm B: ET with Bevacizumab (ET-B). -/
def arm51 : Arm :=
  ⟨51, 545077, ⟨⟨"NCT00545077|Arm B: ET with Bevacizumab (ET-B)", "breast_pfs", (49/10), none, none, none, none, (some (32/95)), (some (21/184)), (some (1)), (some [("diarrhoea", (28421/200000)), ("fatigue", (531579/1000000)), ("nausea", (1/5)), ("vomiting", (121053/1000000))]), (some (0)), true, (some (18)), none, none, (some (3/10)), "bevacizumab+fulvestrant+letrozole", "fulvestrant+letrozole"⟩, armIntake⟩,
    none⟩

/-- NCT00550173: Pemetrexed + Erlotinib. -/
def arm52 : Arm :=
  ⟨52, 550173, ⟨⟨"NCT00550173|Pemetrexed + Erlotinib", "nsclc_pfs", (18/5), (some true), (some true), (some (2/5)), (some (81/100)), (some (25/78)), (some (18/83)), (some (9230769230769231/10000000000000000)), (some [("constipation", (25641/200000)), ("diarrhoea", (74359/200000)), ("dizziness", (25641/200000)), ("fatigue", (25641/100000)), ("headache", (179487/1000000)), ("nausea", (269231/1000000)), ("rash", (525641/1000000)), ("vomiting", (320513/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-23/10)), "erlotinib+pemetrexed", "erlotinib"⟩, armIntake⟩,
    none⟩

/-- NCT00567190: Pertuzumab + Trastuzumab + Docetaxel. -/
def arm53 : Arm :=
  ⟨53, 567190, ⟨⟨"NCT00567190|Pertuzumab + Trastuzumab + Docetaxel", "breast_pfs", (61/10), (some true), (some true), (some (51/100)), (some (3/4)), (some (20/51)), (some (29/99)), (some (9803921568627451/10000000000000000)), (some [("constipation", (84559/500000)), ("diarrhoea", (339461/500000)), ("dizziness", (20527/125000)), ("fatigue", (382353/1000000)), ("headache", (64951/250000)), ("nausea", (22549/50000)), ("rash", (382353/1000000)), ("vomiting", (33701/125000))]), (some (1/20)), false, (some (18)), none, none, (some (163/10)), "docetaxel+pertuzumab+trastuzumab", "docetaxel+trastuzumab"⟩, armIntake⟩,
    none⟩

/-- NCT00591253: Azilsartan Medoxomil 40 mg QD. -/
def arm54 : Arm :=
  ⟨54, 591253, ⟨⟨"NCT00591253|Azilsartan Medoxomil 40 mg QD", "htn_sbp", (5), (some true), (some true), (some (-797/100)), (some (-51/25)), (some (3/137)), (some (0)), (some (21897810218978103/500000000000000000)), (some [("headache", (10949/250000))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (86/25)), "azilsartan medoxomil", ""⟩, armIntake⟩,
    none⟩

/-- NCT00591253: Azilsartan Medoxomil 80 mg QD. -/
def arm55 : Arm :=
  ⟨55, 591253, ⟨⟨"NCT00591253|Azilsartan Medoxomil 80 mg QD", "htn_sbp", (389/50), (some true), (some true), (some (-1069/100)), (some (-243/50)), (some (1/137)), (some (0)), (some (6569343065693431/100000000000000000)), (some [("headache", (65693/1000000))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (289/50)), "azilsartan medoxomil", ""⟩, armIntake⟩,
    none⟩

/-- NCT00591578: Azilsartan Medoxomil 40 mg QD. -/
def arm56 : Arm :=
  ⟨56, 591578, ⟨⟨"NCT00591578|Azilsartan Medoxomil 40 mg QD", "htn_sbp", (91/25), (some true), (some true), (some (-559/100)), (some (-169/100)), (some (8/327)), (some (4/163)), (some (4709480122324159/20000000000000000)), (some [("dizziness", (82569/1000000)), ("headache", (100917/1000000))]), (some (1/20)), true, (some (18)), none, (some (24)), (some (54/25)), "azilsartan medoxomil", "valsartan"⟩, armIntake⟩,
    none⟩

/-- NCT00591578: Azilsartan Medoxomil 80 mg QD. -/
def arm57 : Arm :=
  ⟨57, 591578, ⟨⟨"NCT00591578|Azilsartan Medoxomil 80 mg QD", "htn_sbp", (403/100), (some true), (some true), (some (-601/100)), (some (-103/50)), (some (5/329)), (some (4/163)), (some (22492401215805471/100000000000000000)), (some [("dizziness", (44073/500000)), ("headache", (44073/500000))]), (some (1/20)), true, (some (18)), none, (some (24)), (some (27/10)), "azilsartan medoxomil", "valsartan"⟩, armIntake⟩,
    none⟩

/-- NCT00591773: Azilsartan Medoxomil 40 mg QD and Chlorthalidone 25 mg QD. -/
def arm58 : Arm :=
  ⟨58, 591773, ⟨⟨"NCT00591773|Azilsartan Medoxomil 40 mg QD and Chlorthalidone 25 mg QD", "htn_sbp", (1587/100), (some true), (some true), (some (-927/50)), (some (-1319/100)), (some (3/184)), (some (1/181)), (some (577445652173913/3125000000000000)), (some [("dizziness", (86957/1000000)), ("headache", (21739/500000))]), (some (1/20)), true, (some (18)), none, (some (6)), (some (1029/100)), "azilsartan medoxomil and chlorthalidone", "chlorthalidone"⟩, armIntake⟩,
    none⟩

/-- NCT00591773: Azilsartan Medoxomil 80 mg QD and Chlorthalidone 25 mg QD. -/
def arm59 : Arm :=
  ⟨59, 591773, ⟨⟨"NCT00591773|Azilsartan Medoxomil 80 mg QD and Chlorthalidone 25 mg QD", "htn_sbp", (309/20), (some true), (some true), (some (-1813/100)), (some (-319/25)), (some (3/182)), (some (1/181)), (some (8516483516483517/50000000000000000)), (some [("dizziness", (26099/250000)), ("headache", (49451/1000000))]), (some (1/20)), true, (some (18)), none, (some (6)), (some (21/2)), "azilsartan medoxomil and chlorthalidone", "chlorthalidone"⟩, armIntake⟩,
    none⟩

/-- NCT00595413: Atacicept 150 mg with loading dose. -/
def arm60 : Arm :=
  ⟨60, 595413, ⟨⟨"NCT00595413|Atacicept 150 mg with loading dose", "ra_acr20", (-6/5), none, none, none, none, (some (2/39)), (some (1/38)), (some (6923076923076923/20000000000000000)), (some [("fatigue", (25641/1000000)), ("headache", (25641/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (15)), "atacicept: with loading dose", ""⟩, armIntake⟩,
    none⟩

/-- NCT00595413: Atacicept 150 mg without loading dose. -/
def arm61 : Arm :=
  ⟨61, 595413, ⟨⟨"NCT00595413|Atacicept 150 mg without loading dose", "ra_acr20", (58/5), none, none, none, none, (some (7/78)), (some (1/38)), (some (3076923076923077/10000000000000000)), (some [("fatigue", (12821/1000000)), ("headache", (25641/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (94/5)), "atacicept", ""⟩, armIntake⟩,
    none⟩

/-- NCT00601250: Linagliptin. -/
def arm62 : Arm :=
  ⟨62, 601250, ⟨⟨"NCT00601250|Linagliptin", "t2d_hba1c", (16/25), (some true), (some true), (some (-39/50)), (some (-1/2)), (some (18/523)), (some (4/177)), (some (10325047801147227/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (80)), (some (24)), none, "linagliptin", "linagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT00601900: Arm I (endocrine therapy with monoclonal antibody). -/
def arm63 : Arm :=
  ⟨63, 601900, ⟨⟨"NCT00601900|Arm I (endocrine therapy with monoclonal antibody)", "breast_pfs", (23/5), none, none, none, none, (some (56/195)), (some (15/98)), (some (2230769230769231/2500000000000000)), (some [("constipation", (641/62500)), ("diarrhoea", (20513/1000000)), ("dizziness", (20513/1000000)), ("fatigue", (24359/250000)), ("headache", (435897/1000000)), ("nausea", (25641/1000000)), ("vomiting", (641/125000))]), (some (0)), true, (some (18)), none, none, (some (33/10)), "bevacizumab+laboratory biomarker analysis+letrozole+questionnaire administration+tamoxifen citrate", "laboratory biomarker analysis+letrozole+questionnaire administration+tamoxifen citrate"⟩, armIntake⟩,
    none⟩

/-- NCT00602472: linagliptin 5 mg. -/
def arm64 : Arm :=
  ⟨64, 602472, ⟨⟨"NCT00602472|linagliptin 5 mg", "t2d_hba1c", (31/50), (some true), (some true), (some (-73/100)), (some (-1/2)), (some (25/792)), (some (10/263)), (some (3446969696969697/10000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (80)), (some (24)), none, "linagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00603239: Exenatide twice daily (BID). -/
def arm65 : Arm :=
  ⟨65, 603239, ⟨⟨"NCT00603239|Exenatide twice daily (BID)", "t2d_hba1c", (37/50), none, none, none, none, (some (1/111)), (some (0)), (some (990990990990991/5000000000000000)), (some [("nausea", (117117/1000000)), ("vomiting", (81081/1000000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (17/25)), "exenatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT00609804: Sorafenib+Erlotinib. -/
def arm66 : Arm :=
  ⟨66, 609804, ⟨⟨"NCT00609804|Sorafenib+Erlotinib", "nsclc_pfs", (6/5), none, none, none, none, (some (11/25)), (some (5/28)), (some (24/25)), (some [("constipation", (4/25)), ("diarrhoea", (3/5)), ("dizziness", (1/5)), ("fatigue", (19/25)), ("headache", (2/25)), ("nausea", (9/25)), ("rash", (17/25)), ("vomiting", (7/25))]), (some (1/20)), true, (some (18)), none, (some (7821/100)), none, "erlotinib+sorafenib", "sorafenib"⟩, armIntake⟩,
    none⟩

/-- NCT00611884: SIBA (D). -/
def arm67 : Arm :=
  ⟨67, 611884, ⟨⟨"NCT00611884|SIBA (D)", "t2d_hba1c", (-23/100), none, none, none, none, (some (1/57)), (some (0)), (some (38596491228070173/100000000000000000)), (some [("diarrhoea", (6579/125000)), ("dizziness", (2193/125000)), ("headache", (6579/125000))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec+metformin", "insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00611884: SIBA (D) M, W, F. -/
def arm68 : Arm :=
  ⟨68, 611884, ⟨⟨"NCT00611884|SIBA (D) M, W, F", "t2d_hba1c", (-3/100), none, none, none, none, (some (1/62)), (some (0)), (some (1532258064516129/5000000000000000)), (some [("diarrhoea", (48387/1000000)), ("dizziness", (0)), ("headache", (16129/200000))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec+metformin", "insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00611884: SIBA (E). -/
def arm69 : Arm :=
  ⟨69, 611884, ⟨⟨"NCT00611884|SIBA (E)", "t2d_hba1c", (-21/100), none, none, none, none, (some (0)), (some (0)), (some (2711864406779661/10000000000000000)), (some [("diarrhoea", (50847/1000000)), ("dizziness", (50847/1000000)), ("headache", (16949/500000))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec+metformin", "insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00613951: SIAC 30 (B). -/
def arm70 : Arm :=
  ⟨70, 613951, ⟨⟨"NCT00613951|SIAC 30 (B)", "t2d_hba1c", (-1/20), none, none, none, none, (some (0)), (some (1/31)), (some (11666666666666667/50000000000000000)), (some [("headache", (1/10))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec/insulin aspart+metformin", "biphasic insulin aspart+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00613951: SIAC 45 (B). -/
def arm71 : Arm :=
  ⟨71, 613951, ⟨⟨"NCT00613951|SIAC 45 (B)", "t2d_hba1c", (3/100), none, none, none, none, (some (0)), (some (1/31)), (some (4406779661016949/20000000000000000)), (some [("headache", (42373/500000))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec/insulin aspart+metformin", "biphasic insulin aspart+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00614055: SIAC 30 (B). -/
def arm72 : Arm :=
  ⟨72, 614055, ⟨⟨"NCT00614055|SIAC 30 (B)", "t2d_hba1c", (1/50), none, none, none, none, (some (2/59)), (some (0)), (some (3898305084745763/10000000000000000)), (some [("nausea", (16949/1000000))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec/insulin aspart+metformin", "insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00614055: SIAC 45 (B). -/
def arm73 : Arm :=
  ⟨73, 614055, ⟨⟨"NCT00614055|SIAC 45 (B)", "t2d_hba1c", (17/100), none, none, none, none, (some (1/59)), (some (0)), (some (2711864406779661/10000000000000000)), (some [("nausea", (50847/1000000))]), (some (1/20)), true, (some (18)), (some (75)), (some (16)), none, "insulin degludec/insulin aspart+metformin", "insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00621140: linagliptin 5 mg. -/
def arm74 : Arm :=
  ⟨74, 621140, ⟨⟨"NCT00621140|linagliptin 5 mg", "t2d_hba1c", (69/100), (some true), (some true), (some (-17/20)), (some (-53/100)), (some (5/168)), (some (7/167)), (some (8630952380952381/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (80)), (some (24)), none, "linagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00628212: Teneligliptin 10 mg. -/
def arm75 : Arm :=
  ⟨75, 628212, ⟨⟨"NCT00628212|Teneligliptin 10 mg", "t2d_hba1c", (22/25), none, none, none, none, (some (0)), (some (1/80)), (some (744047619047619/1250000000000000)), (some [("constipation", (17857/500000)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (2381/200000)), ("nausea", (0)), ("rash", (2381/200000))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneligliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00628212: Teneligliptin 20 mg. -/
def arm76 : Arm :=
  ⟨76, 628212, ⟨⟨"NCT00628212|Teneligliptin 20 mg", "t2d_hba1c", (91/100), none, none, none, none, (some (0)), (some (1/80)), (some (5063291139240507/10000000000000000)), (some [("constipation", (6329/250000)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (6329/500000)), ("headache", (6329/250000)), ("nausea", (6329/500000)), ("rash", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneligliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00628212: Teneligliptin 40 mg. -/
def arm77 : Arm :=
  ⟨77, 628212, ⟨⟨"NCT00628212|Teneligliptin 40 mg", "t2d_hba1c", (51/50), none, none, none, none, (some (0)), (some (1/80)), (some (1419753086419753/2500000000000000)), (some [("constipation", (6173/500000)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (6173/500000))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneligliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00630825: 0.5/1.0 milligram (mg) LY2189265. -/
def arm78 : Arm :=
  ⟨78, 630825, ⟨⟨"NCT00630825|0.5/1.0 milligram (mg) LY2189265", "t2d_hba1c", (101/100), none, none, none, none, (some (1/22)), (some (1/66)), (some (6060606060606061/10000000000000000)), (some [("constipation", (90909/1000000)), ("diarrhoea", (37879/500000)), ("dizziness", (9091/200000)), ("headache", (947/62500)), ("nausea", (34091/250000)), ("vomiting", (9091/200000))]), (some (1/25)), false, (some (18)), none, (some (16)), (some (11/25)), "ly2189265", ""⟩, armIntake⟩,
    none⟩

/-- NCT00630825: 1.0/1.0 milligram (mg) LY2189265. -/
def arm79 : Arm :=
  ⟨79, 630825, ⟨⟨"NCT00630825|1.0/1.0 milligram (mg) LY2189265", "t2d_hba1c", (51/50), none, none, none, none, (some (2/65)), (some (1/66)), (some (673076923076923/1250000000000000)), (some [("constipation", (23077/500000)), ("diarrhoea", (30769/500000)), ("dizziness", (0)), ("headache", (23077/500000)), ("nausea", (169231/1000000)), ("vomiting", (3077/200000))]), (some (1/25)), false, (some (18)), none, (some (16)), (some (51/50)), "ly2189265", ""⟩, armIntake⟩,
    none⟩

/-- NCT00630825: 1.0/2.0 milligram (mg) LY2189265. -/
def arm80 : Arm :=
  ⟨80, 630825, ⟨⟨"NCT00630825|1.0/2.0 milligram (mg) LY2189265", "t2d_hba1c", (5/4), none, none, none, none, (some (1/65)), (some (1/66)), (some (6307692307692307/10000000000000000)), (some [("constipation", (23077/250000)), ("diarrhoea", (69231/500000)), ("dizziness", (23077/500000)), ("headache", (3077/200000)), ("nausea", (69231/500000)), ("vomiting", (26923/250000))]), (some (1/25)), false, (some (18)), none, (some (16)), (some (61/50)), "ly2189265", ""⟩, armIntake⟩,
    none⟩

/-- NCT00635219: Vortioxetine: 10 mg. -/
def arm81 : Arm :=
  ⟨81, 635219, ⟨⟨"NCT00635219|Vortioxetine: 10 mg", "mdd_scale", (3/2), (some false), (some false), (some (-373/100)), (some (18/25)), (some (2/151)), (some (3/148)), (some (2052980132450331/5000000000000000)), (some [("constipation", (4967/250000)), ("diarrhoea", (2649/50000)), ("dizziness", (7947/200000)), ("fatigue", (4967/250000)), ("headache", (31457/250000)), ("nausea", (218543/1000000)), ("vomiting", (23179/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (8)), (some (8/5)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT00635219: Vortioxetine: 2.5 mg. -/
def arm82 : Arm :=
  ⟨82, 635219, ⟨⟨"NCT00635219|Vortioxetine: 2.5 mg", "mdd_scale", (7/5), (some false), (some false), (some (-359/100)), (some (41/50)), (some (1/155)), (some (3/148)), (some (1967741935483871/5000000000000000)), (some [("constipation", (3871/200000)), ("diarrhoea", (45161/1000000)), ("dizziness", (45161/1000000)), ("fatigue", (1613/250000)), ("headache", (28387/200000)), ("nausea", (83871/500000)), ("vomiting", (3871/100000))]), (some (1/20)), false, (some (18)), (some (75)), (some (8)), (some (11/10)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT00635219: Vortioxetine: 5 mg. -/
def arm83 : Arm :=
  ⟨83, 635219, ⟨⟨"NCT00635219|Vortioxetine: 5 mg", "mdd_scale", (17/10), (some false), (some false), (some (-98/25)), (some (51/100)), (some (3/157)), (some (3/148)), (some (802547770700637/2000000000000000)), (some [("constipation", (31847/1000000)), ("diarrhoea", (4777/250000)), ("dizziness", (31847/1000000)), ("fatigue", (4777/250000)), ("headache", (101911/1000000)), ("nausea", (33121/200000)), ("vomiting", (38217/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (8)), (some (17/10)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT00635232: PS433540 200mg. -/
def arm84 : Arm :=
  ⟨84, 635232, ⟨⟨"NCT00635232|PS433540 200mg", "htn_sbp", (15), none, none, none, none, (some (0)), (some (0)), (some (1724137931034483/10000000000000000)), (some [("diarrhoea", (17241/1000000)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), (some (37/5)), "ps433540", ""⟩, armIntake⟩,
    none⟩

/-- NCT00635232: PS433540 400mg. -/
def arm85 : Arm :=
  ⟨85, 635232, ⟨⟨"NCT00635232|PS433540 400mg", "htn_sbp", (16), none, none, none, none, (some (1/58)), (some (0)), (some (21551724137931033/50000000000000000)), (some [("diarrhoea", (17241/1000000)), ("dizziness", (34483/1000000)), ("fatigue", (34483/500000)), ("headache", (12931/250000)), ("nausea", (17241/1000000)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), (some (47/5)), "ps433540", ""⟩, armIntake⟩,
    none⟩

/-- NCT00635232: PS433540 800mg. -/
def arm86 : Arm :=
  ⟨86, 635232, ⟨⟨"NCT00635232|PS433540 800mg", "htn_sbp", (126/5), none, none, none, none, (some (0)), (some (0)), (some (6071428571428571/10000000000000000)), (some [("diarrhoea", (71429/1000000)), ("dizziness", (107143/1000000)), ("fatigue", (0)), ("headache", (71429/1000000)), ("nausea", (71429/1000000)), ("vomiting", (17857/500000))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), (some (29/2)), "ps433540", ""⟩, armIntake⟩,
    none⟩

/-- NCT00642278: Canagliflozin 100 mg daily. -/
def arm87 : Arm :=
  ⟨87, 642278, ⟨⟨"NCT00642278|Canagliflozin 100 mg daily", "t2d_hba1c", (27/50), (some true), (some true), (some (-201/250)), (some (-207/1000)), (some (1/64)), (some (1/65)), (some (5/32)), (some [("headache", (5/64)), ("nausea", (1/64))]), (some (1/20)), false, (some (18)), (some (65)), (some (12)), (some (147/100)), "canagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00642278: Canagliflozin 200 mg daily. -/
def arm88 : Arm :=
  ⟨88, 642278, ⟨⟨"NCT00642278|Canagliflozin 200 mg daily", "t2d_hba1c", (12/25), (some true), (some true), (some (-841/1000)), (some (-61/250)), (some (1/65)), (some (1/65)), (some (3076923076923077/20000000000000000)), (some [("headache", (30769/1000000)), ("nausea", (3077/200000))]), (some (1/20)), false, (some (18)), (some (65)), (some (12)), (some (77/50)), "canagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00642278: Canagliflozin 300 mg daily. -/
def arm89 : Arm :=
  ⟨89, 642278, ⟨⟨"NCT00642278|Canagliflozin 300 mg daily", "t2d_hba1c", (7/10), (some true), (some true), (some (-503/500)), (some (-81/200)), (some (1/64)), (some (1/65)), (some (5/32)), (some [("headache", (3/64)), ("nausea", (3/64))]), (some (1/20)), false, (some (18)), (some (65)), (some (12)), (some (21/10)), "canagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00642278: Canagliflozin 300 mg twice daily. -/
def arm90 : Arm :=
  ⟨90, 642278, ⟨⟨"NCT00642278|Canagliflozin 300 mg twice daily", "t2d_hba1c", (73/100), (some true), (some true), (some (-1029/1000)), (some (-54/125)), (some (1/64)), (some (1/65)), (some (3/16)), (some [("headache", (1/64)), ("nausea", (5/64))]), (some (1/20)), false, (some (18)), (some (65)), (some (12)), (some (209/100)), "canagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00642278: Canagliflozin 50 mg daily. -/
def arm91 : Arm :=
  ⟨91, 642278, ⟨⟨"NCT00642278|Canagliflozin 50 mg daily", "t2d_hba1c", (57/100), (some true), (some true), (some (-747/1000)), (some (-37/250)), (some (1/64)), (some (1/65)), (some (13/64)), (some [("headache", (1/64)), ("nausea", (3/64))]), (some (1/20)), false, (some (18)), (some (65)), (some (12)), (some (59/50)), "canagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00653939: Arm 2: Active Comparator+Fosbretabulin. -/
def arm92 : Arm :=
  ⟨92, 653939, ⟨⟨"NCT00653939|Arm 2: Active Comparator+Fosbretabulin", "nsclc_pfs", (-7/10), none, none, none, none, (some (16/31)), (some (16/29)), (some (1)), (some [("constipation", (354839/1000000)), ("diarrhoea", (354839/1000000)), ("dizziness", (48387/500000)), ("fatigue", (116129/200000)), ("headache", (16129/125000)), ("nausea", (83871/200000)), ("rash", (112903/500000)), ("vomiting", (112903/500000))]), (some (1/20)), true, (some (18)), none, (some (3)), (some (-13/5)), "bevacizumab+carboplatin+fosbretabulin+paclitaxel", "bevacizumab+carboplatin+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT00654420: Ph II: Dalotuzumab 10 mg/kg + Erlotinib. -/
def arm93 : Arm :=
  ⟨93, 654420, ⟨⟨"NCT00654420|Ph II: Dalotuzumab 10 mg/kg + Erlotinib", "nsclc_pfs", (9/10), (some false), (some false), (some (47/100)), (some (157/100)), (some (19/37)), (some (11/19)), (some (1)), (some [("constipation", (81081/250000)), ("diarrhoea", (810811/1000000)), ("dizziness", (27027/200000)), ("fatigue", (297297/1000000)), ("headache", (27027/250000)), ("nausea", (459459/1000000)), ("rash", (756757/1000000)), ("vomiting", (189189/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-38/5)), "dalotuzumab", "erlotinib"⟩, armIntake⟩,
    none⟩

/-- NCT00676663: Exemestane 25 mg + Entinostat 5 mg. -/
def arm94 : Arm :=
  ⟨94, 676663, ⟨⟨"NCT00676663|Exemestane 25 mg + Entinostat 5 mg", "breast_pfs", (201/100), (some false), (some false), (some (49/100)), (some (109/100)), (some (10/63)), (some (4/33)), (some (4603174603174603/5000000000000000)), (some [("constipation", (47619/500000)), ("diarrhoea", (174603/1000000)), ("fatigue", (47619/100000)), ("headache", (142857/1000000)), ("nausea", (15873/40000)), ("rash", (15873/250000)), ("vomiting", (206349/1000000))]), (some (1/20)), false, (some (18)), none, none, (some (829/100)), "entinostat+exemestane", "exemestane"⟩, armIntake⟩,
    none⟩

/-- NCT00679341: Trastuzumab emtansine. -/
def arm95 : Arm :=
  ⟨95, 679341, ⟨⟨"NCT00679341|Trastuzumab emtansine", "breast_pfs", (5), none, none, none, none, (some (14/69)), (some (17/66)), (some (2391304347826087/2500000000000000)), (some [("constipation", (57971/250000)), ("diarrhoea", (7971/50000)), ("dizziness", (21739/500000)), ("fatigue", (246377/500000)), ("headache", (405797/1000000)), ("nausea", (246377/500000)), ("rash", (173913/1000000)), ("vomiting", (246377/1000000))]), (some (1/20)), true, (some (18)), none, none, none, "trastuzumab emtansine", "docetaxel+trastuzumab"⟩, armIntake⟩,
    none⟩

/-- NCT00687973: Valsartan/amlodipine 160/10 mg. -/
def arm96 : Arm :=
  ⟨96, 687973, ⟨⟨"NCT00687973|Valsartan/amlodipine 160/10 mg", "htn_sbp", (79/20), none, none, none, none, (some (4/193)), (some (1/50)), (some (7772020725388601/50000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (24)), none, "valsartan/amlodipine 80/", "amlodipine+atenolol"⟩, armIntake⟩,
    none⟩

/-- NCT00693992: Arm I (sunitinib malate). -/
def arm97 : Arm :=
  ⟨97, 693992, ⟨⟨"NCT00693992|Arm I (sunitinib malate)", "nsclc_pfs", (17/10), (some true), (some true), (some (47/100)), (some (41/50)), (some (33/97)), (some (7/46)), (some (4484536082474227/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (56701/125000)), ("dizziness", (0)), ("fatigue", (35567/50000)), ("headache", (154639/1000000)), ("nausea", (381443/1000000)), ("vomiting", (25773/500000))]), (some (0)), false, (some (18)), none, none, (some (-2/5)), "laboratory biomarker analysis+quality-of-life assessment+sunitinib malate", "laboratory biomarker analysis+quality-of-life assessment"⟩, armIntake⟩,
    none⟩

/-- NCT00696241: Azilsartan Medoxomil 20 mg QD. -/
def arm98 : Arm :=
  ⟨98, 696241, ⟨⟨"NCT00696241|Azilsartan Medoxomil 20 mg QD", "htn_sbp", (43/4), (some true), (some true), (some (-1317/100)), (some (-417/50)), (some (8/283)), (some (3/142)), (some (812720848056537/10000000000000000)), (some [("headache", (2871/62500))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (339/50)), "azilsartan medoxomil and olmesartan", ""⟩, armIntake⟩,
    none⟩

/-- NCT00696241: Azilsartan Medoxomil 40 mg QD. -/
def arm99 : Arm :=
  ⟨99, 696241, ⟨⟨"NCT00696241|Azilsartan Medoxomil 40 mg QD", "htn_sbp", (302/25), (some true), (some true), (some (-362/25)), (some (-967/100)), (some (0)), (some (3/142)), (some (6761565836298933/100000000000000000)), (some [("headache", (8007/250000))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (769/100)), "azilsartan medoxomil and olmesartan", ""⟩, armIntake⟩,
    none⟩

/-- NCT00696241: Azilsartan Medoxomil 80 mg QD. -/
def arm100 : Arm :=
  ⟨100, 696241, ⟨⟨"NCT00696241|Azilsartan Medoxomil 80 mg QD", "htn_sbp", (661/50), (some true), (some true), (some (-781/50)), (some (-1081/100)), (some (1/284)), (some (3/142)), (some (11267605633802817/100000000000000000)), (some [("headache", (28169/500000))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (198/25)), "azilsartan medoxomil and olmesartan", ""⟩, armIntake⟩,
    none⟩

/-- NCT00696436: Azilsartan Medoxomil 40 mg QD. -/
def arm101 : Arm :=
  ⟨101, 696436, ⟨⟨"NCT00696436|Azilsartan Medoxomil 40 mg QD", "htn_sbp", (1317/100), (some true), (some true), (some (-1541/100)), (some (-1091/100)), (some (1/140)), (some (2/155)), (some (1607142857142857/25000000000000000)), (some [("headache", (32143/500000))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (429/50)), "azilsartan medoxomil", ""⟩, armIntake⟩,
    none⟩

/-- NCT00696436: Azilsartan Medoxomil 80 mg QD. -/
def arm102 : Arm :=
  ⟨102, 696436, ⟨⟨"NCT00696436|Azilsartan Medoxomil 80 mg QD", "htn_sbp", (357/25), (some true), (some true), (some (-827/50)), (some (-1201/100)), (some (3/284)), (some (2/155)), (some (528169014084507/12500000000000000)), (some [("headache", (21127/500000))]), (some (1/20)), false, (some (18)), none, (some (6)), (some (234/25)), "azilsartan medoxomil", ""⟩, armIntake⟩,
    none⟩

/-- NCT00699192: Amlodipine/Valsartan 5/80 mg. -/
def arm103 : Arm :=
  ⟨103, 699192, ⟨⟨"NCT00699192|Amlodipine/Valsartan 5/80 mg", "htn_sbp", (-6/5), none, none, none, none, (some (5/274)), (some (1/136)), (some (0)), (some []), (some (1/20)), true, (some (65)), none, none, (some (-11/10)), "amlodipine+valsartan", "amlodipine+valsartan"⟩, armIntake⟩,
    none⟩

/-- NCT00703326: ramucirumab (IMC-1121B) + docetaxel. -/
def arm104 : Arm :=
  ⟨104, 703326, ⟨⟨"NCT00703326|ramucirumab (IMC-1121B) + docetaxel", "breast_pfs", (13/10), (some false), (some false), (some (3/4)), (some (101/100)), (some (285/752)), (some (117/382)), (some (9800531914893617/10000000000000000)), (some [("constipation", (208777/1000000)), ("diarrhoea", (433511/1000000)), ("dizziness", (42553/500000)), ("fatigue", (90093/250000)), ("headache", (113697/500000)), ("nausea", (369681/1000000)), ("rash", (144947/1000000)), ("vomiting", (206117/1000000))]), (some (1/20)), false, (some (18)), none, none, (some (8/5)), "docetaxel+ramucirumab", "docetaxel"⟩, armIntake⟩,
    none⟩

/-- NCT00705575: Aliskiren/hydrochlorothiazide (HCTZ) (300/25 mg). -/
def arm105 : Arm :=
  ⟨105, 705575, ⟨⟨"NCT00705575|Aliskiren/hydrochlorothiazide (HCTZ) (300/25 mg)", "htn_sbp", (243/25), none, none, none, none, (some (2/349)), (some (4/339)), (some (7736389684813753/100000000000000000)), (some [("dizziness", (54441/1000000)), ("headache", (8023/200000))]), (some (1/20)), true, (some (18)), none, none, (some (57/10)), "aliskiren/hydrochlorothiazide", "aliskiren"⟩, armIntake⟩,
    none⟩

/-- NCT00706134: Aliskiren 150 mg. -/
def arm106 : Arm :=
  ⟨106, 706134, ⟨⟨"NCT00706134|Aliskiren 150 mg", "htn_sbp", (731/100), none, none, none, none, (some (1/63)), (some (1/186)), (some (0)), (some []), (some (1/20)), false, (some (65)), none, none, (some (73/25)), "aliskiren", ""⟩, armIntake⟩,
    none⟩

/-- NCT00706134: Aliskiren 300 mg. -/
def arm107 : Arm :=
  ⟨107, 706134, ⟨⟨"NCT00706134|Aliskiren 300 mg", "htn_sbp", (617/100), none, none, none, none, (some (0)), (some (1/186)), (some (0)), (some []), (some (1/20)), false, (some (65)), none, none, (some (79/25)), "aliskiren", ""⟩, armIntake⟩,
    none⟩

/-- NCT00706134: Aliskiren 75 mg. -/
def arm108 : Arm :=
  ⟨108, 706134, ⟨⟨"NCT00706134|Aliskiren 75 mg", "htn_sbp", (227/50), none, none, none, none, (some (2/191)), (some (1/186)), (some (0)), (some []), (some (1/20)), false, (some (65)), none, none, (some (183/100)), "aliskiren", ""⟩, armIntake⟩,
    none⟩

/-- NCT00717236: Certolizumab pegol (CZP). -/
def arm109 : Arm :=
  ⟨109, 717236, ⟨⟨"NCT00717236|Certolizumab pegol (CZP)", "ra_acr20", (126/5), none, none, none, none, (some (77/954)), (some (12/209)), (some (1289308176100629/5000000000000000)), (some [("headache", (2293/62500))]), (some (1/20)), false, (some (18)), none, (some (12)), (some (167/10)), "certolizumab pegol", ""⟩, armIntake⟩,
    some ⟨⟨"NCT00717236|Certolizumab pegol (CZP)", "ra_acr20", (126/5), none, none, none, none, (some (26/423)), (some (12/209)), (some (10283687943262411/50000000000000000)), (some [("headache", (27187/500000))]), (some (1/20)), false, (some (18)), none, (some (12)), (some (167/10)), "certolizumab pegol", ""⟩, fixedIntake⟩⟩

/-- NCT00723957: Ixabepilone, 32 mg/m^2 + Carboplatin (AUC 6). -/
def arm110 : Arm :=
  ⟨110, 723957, ⟨⟨"NCT00723957|Ixabepilone, 32 mg/m^2 + Carboplatin (AUC 6)", "nsclc_pfs", (0), none, none, none, none, (some (27/95)), (some (7/24)), (some (4631578947368421/5000000000000000)), (some [("constipation", (31579/250000)), ("diarrhoea", (31579/200000)), ("dizziness", (84211/1000000)), ("fatigue", (168421/500000)), ("headache", (6579/125000)), ("nausea", (431579/1000000)), ("rash", (6579/125000)), ("vomiting", (178947/1000000))]), (some (1/20)), true, (some (18)), none, (some (1250491/20000)), none, "carboplatin+ixabepilone", "carboplatin+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT00728949: IMC-A12 (cixutumumab). -/
def arm111 : Arm :=
  ⟨111, 728949, ⟨⟨"NCT00728949|IMC-A12 (cixutumumab)", "breast_pfs", (11/10), none, none, none, none, (some (11/37)), (some (2/7)), (some (9459459459459459/10000000000000000)), (some [("constipation", (27027/250000)), ("diarrhoea", (189189/500000)), ("dizziness", (81081/1000000)), ("fatigue", (540541/1000000)), ("headache", (81081/1000000)), ("nausea", (297297/1000000)), ("rash", (27027/250000)), ("vomiting", (243243/1000000))]), (some (1/20)), true, (some (18)), none, none, none, "imc-a12", "anastrozole+exemestane+fulvestrant+imc-a12+letrozole+tamoxifen"⟩, armIntake⟩,
    none⟩

/-- NCT00734474: 0.75 mg LY2189265. -/
def arm112 : Arm :=
  ⟨112, 734474, ⟨⟨"NCT00734474|0.75 mg LY2189265", "t2d_hba1c", (12/25), (some true), (some true), (some (-63/100)), (some (-31/100)), (some (23/302)), (some (32/315)), (some (8443708609271523/10000000000000000)), (some [("constipation", (2649/50000)), ("diarrhoea", (23841/200000)), ("dizziness", (59603/1000000)), ("fatigue", (29801/1000000)), ("headache", (22351/250000)), ("nausea", (29139/200000)), ("vomiting", (82781/1000000))]), (some (1/20)), true, (some (18)), (some (75)), (some (52)), none, "ly2189265+metformin", "metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT00734474: 1.5 mg LY2189265. -/
def arm113 : Arm :=
  ⟨113, 734474, ⟨⟨"NCT00734474|1.5 mg LY2189265", "t2d_hba1c", (71/100), (some true), (some true), (some (-87/100)), (some (-11/20)), (some (9/76)), (some (32/315)), (some (8289473684210527/10000000000000000)), (some [("constipation", (46053/1000000)), ("diarrhoea", (82237/500000)), ("dizziness", (11513/500000)), ("fatigue", (42763/1000000)), ("headache", (19079/200000)), ("nausea", (87171/500000)), ("vomiting", (33717/250000))]), (some (1/20)), true, (some (18)), (some (75)), (some (52)), none, "ly2189265+metformin", "metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT00739674: Diet Management and Losartan-Based Regimen (DML Group). -/
def arm114 : Arm :=
  ⟨114, 739674, ⟨⟨"NCT00739674|Diet Management and Losartan-Based Regimen (DML Group)", "htn_sbp", (173/100), none, none, none, none, (some (10/453)), (some (13/531)), (some (5077262693156733/50000000000000000)), (some [("diarrhoea", (883/200000)), ("dizziness", (2649/200000)), ("fatigue", (883/200000)), ("headache", (2649/200000)), ("nausea", (6623/1000000)), ("rash", (69/31250)), ("vomiting", (69/31250))]), (some (0)), true, (some (18)), none, (some (14)), (some (93/50)), "losartan potassium+low salt diet", "losartan potassium"⟩, armIntake⟩,
    none⟩

/-- NCT00751114: Insulin Glargine. -/
def arm115 : Arm :=
  ⟨115, 751114, ⟨⟨"NCT00751114|Insulin Glargine", "t2d_hba1c", (59/100), (some true), (some true), (some (-77/100)), (some (-21/50)), (some (5/79)), (some (1/33)), (some (11392405063291139/100000000000000000)), (some [("headache", (63291/1000000))]), (some (1/20)), true, (some (35)), (some (70)), (some (24)), (some (-38/25)), "insulin glargine+metformin", "metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT00755846: Alogliptin 100 mg QD. -/
def arm116 : Arm :=
  ⟨116, 755846, ⟨⟨"NCT00755846|Alogliptin 100 mg QD", "t2d_hba1c", (1/2), none, none, none, none, (some (0)), (some (2/41)), (some (1/2)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (22727/1000000)), ("fatigue", (34091/500000)), ("headache", (90909/1000000)), ("nausea", (28409/250000)), ("rash", (22727/1000000))]), (some (3/100)), false, (some (18)), (some (75)), (some (12142857/1000000)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00755846: Alogliptin 12.5 mg QD. -/
def arm117 : Arm :=
  ⟨117, 755846, ⟨⟨"NCT00755846|Alogliptin 12.5 mg QD", "t2d_hba1c", (53/100), none, none, none, none, (some (0)), (some (2/41)), (some (4090909090909091/10000000000000000)), (some [("constipation", (9091/200000)), ("diarrhoea", (22727/1000000)), ("dizziness", (0)), ("fatigue", (22727/1000000)), ("headache", (0)), ("nausea", (22727/1000000)), ("rash", (90909/1000000))]), (some (3/100)), false, (some (18)), (some (75)), (some (12142857/1000000)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00755846: Alogliptin 25 mg QD. -/
def arm118 : Arm :=
  ⟨118, 755846, ⟨⟨"NCT00755846|Alogliptin 25 mg QD", "t2d_hba1c", (11/20), none, none, none, none, (some (1/45)), (some (2/41)), (some (2111111111111111/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (11111/500000)), ("dizziness", (66667/1000000)), ("fatigue", (0)), ("headache", (88889/1000000)), ("nausea", (11111/500000)), ("rash", (0))]), (some (3/100)), false, (some (18)), (some (75)), (some (12142857/1000000)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00755846: Alogliptin 50 mg QD. -/
def arm119 : Arm :=
  ⟨119, 755846, ⟨⟨"NCT00755846|Alogliptin 50 mg QD", "t2d_hba1c", (43/100), none, none, none, none, (some (0)), (some (2/41)), (some (436046511627907/1250000000000000)), (some [("constipation", (2907/125000)), ("diarrhoea", (69767/1000000)), ("dizziness", (2907/125000)), ("fatigue", (2907/62500)), ("headache", (69767/1000000)), ("nausea", (2907/62500)), ("rash", (2907/125000))]), (some (3/100)), false, (some (18)), (some (75)), (some (12142857/1000000)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00755846: Alogliptin 6.25 mg QD. -/
def arm120 : Arm :=
  ⟨120, 755846, ⟨⟨"NCT00755846|Alogliptin 6.25 mg QD", "t2d_hba1c", (9/50), none, none, none, none, (some (1/42)), (some (2/41)), (some (2857142857142857/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (47619/1000000)), ("fatigue", (0)), ("headache", (47619/1000000)), ("nausea", (47619/1000000)), ("rash", (0))]), (some (3/100)), false, (some (18)), (some (75)), (some (12142857/1000000)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00758836: Telcagepant 280 mg +APAP 1000 mg. -/
def arm121 : Arm :=
  ⟨121, 758836, ⟨⟨"NCT00758836|Telcagepant 280 mg +APAP 1000 mg", "migraine_painfree", (137/5), none, none, none, none, (some (0)), (some (0)), (some (3007518796992481/25000000000000000)), (some [("fatigue", (6579/125000)), ("nausea", (18797/500000))]), (some (0)), false, (some (18)), none, (some (2381/200000)), (some (393/10)), "acetominophen+telcagepant", ""⟩, armIntake⟩,
    none⟩

/-- NCT00758836: Telcagepant 280 mg +Ibuprofen 400 mg. -/
def arm122 : Arm :=
  ⟨122, 758836, ⟨⟨"NCT00758836|Telcagepant 280 mg +Ibuprofen 400 mg", "migraine_painfree", (243/10), none, none, none, none, (some (0)), (some (0)), (some (15862068965517243/100000000000000000)), (some [("fatigue", (13793/250000)), ("nausea", (62069/1000000))]), (some (0)), false, (some (18)), none, (some (2381/200000)), (some (202/5)), "ibuprofen+telcagepant", ""⟩, armIntake⟩,
    none⟩

/-- NCT00760214: Azilsartan Medoxomil 40 mg QD. -/
def arm123 : Arm :=
  ⟨123, 760214, ⟨⟨"NCT00760214|Azilsartan Medoxomil 40 mg QD", "htn_sbp", (841/100), (some true), (some true), (some (-276/25)), (some (-289/50)), (some (4/147)), (some (6/293)), (some (116921768707483/1562500000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (24)), (some (531/100)), "azilsartan medoxomil", "ramipril"⟩, armIntake⟩,
    none⟩

/-- NCT00760214: Azilsartan Medoxomil 80 mg QD. -/
def arm124 : Arm :=
  ⟨124, 760214, ⟨⟨"NCT00760214|Azilsartan Medoxomil 80 mg QD", "htn_sbp", (451/50), (some true), (some true), (some (-583/50)), (some (-639/100)), (some (12/293)), (some (6/293)), (some (5460750853242321/100000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (24)), (some (567/100)), "azilsartan medoxomil", "ramipril"⟩, armIntake⟩,
    none⟩

/-- NCT00785291: Arm B (Nab-paclitaxel). -/
def arm125 : Arm :=
  ⟨125, 785291, ⟨⟨"NCT00785291|Arm B (Nab-paclitaxel)", "breast_pfs", (-167/100), (some false), (some false), (some (1)), (some (29/20)), (some (10/33)), (some (65/272)), (some (4696969696969697/5000000000000000)), (some [("constipation", (34091/250000)), ("diarrhoea", (34091/250000)), ("dizziness", (41667/1000000)), ("fatigue", (403409/500000)), ("headache", (83333/1000000)), ("nausea", (19697/100000)), ("vomiting", (102273/1000000))]), (some (0)), true, (some (18)), none, none, (some (-303/100)), "bevacizumab+laboratory biomarker analysis+nab-paclitaxel+questionnaire administration", "bevacizumab+laboratory biomarker analysis+paclitaxel+questionnaire administration"⟩, armIntake⟩,
    none⟩

/-- NCT00785291: Arm C (Ixabepilone). -/
def arm126 : Arm :=
  ⟨126, 785291, ⟨⟨"NCT00785291|Arm C (Ixabepilone)", "breast_pfs", (-361/100), (some false), (some true), (some (32/25)), (some (187/100)), (some (59/238)), (some (65/272)), (some (9663865546218487/10000000000000000)), (some [("constipation", (47269/250000)), ("diarrhoea", (47269/250000)), ("dizziness", (2521/40000)), ("fatigue", (172269/200000)), ("headache", (2521/20000)), ("nausea", (157563/500000)), ("vomiting", (121849/1000000))]), (some (0)), true, (some (18)), none, none, (some (-151/50)), "bevacizumab+ixabepilone+laboratory biomarker analysis+questionnaire administration", "bevacizumab+laboratory biomarker analysis+paclitaxel+questionnaire administration"⟩, armIntake⟩,
    none⟩

/-- NCT00787605: Aliskiren / HCTZ. -/
def arm127 : Arm :=
  ⟨127, 787605, ⟨⟨"NCT00787605|Aliskiren / HCTZ", "htn_sbp", (13/5), none, none, none, none, (some (3/428)), (some (4/431)), (some (3271028037383177/50000000000000000)), (some [("headache", (44393/1000000))]), (some (1/20)), true, (some (18)), none, (some (8)), (some (19/20)), "aliskiren+hydrochlorothiazide", "amlodipine"⟩, armIntake⟩,
    none⟩

/-- NCT00789750: Colesevelam. -/
def arm128 : Arm :=
  ⟨128, 789750, ⟨⟨"NCT00789750|Colesevelam", "t2d_hba1c", (8/25), (some true), (some true), (some (-49/100)), (some (-4/25)), (some (11/274)), (some (4/277)), (some (20072992700729927/500000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), none, "colesevelam+pioglitazone", "pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00791921: CDP870 200mg. -/
def arm129 : Arm :=
  ⟨129, 791921, ⟨⟨"NCT00791921|CDP870 200mg", "ra_acr20", (523/10), none, none, none, none, (some (13/116)), (some (1/38)), (some (7931034482758621/20000000000000000)), (some [("constipation", (34483/1000000)), ("rash", (86207/1000000))]), (some (3/100)), false, (some (20)), (some (74)), (some (12)), none, "cdp870", ""⟩, armIntake⟩,
    none⟩

/-- NCT00791999: CDP870 100mg. -/
def arm130 : Arm :=
  ⟨130, 791999, ⟨⟨"NCT00791999|CDP870 100mg", "ra_acr20", (339/10), none, none, none, none, (some (1/24)), (some (1/77)), (some (2708333333333333/5000000000000000)), (some [("headache", (13889/500000)), ("rash", (13889/500000))]), (some (3/100)), false, (some (20)), (some (74)), (some (12)), none, "cdp870", ""⟩, armIntake⟩,
    none⟩

/-- NCT00791999: CDP870 200mg. -/
def arm131 : Arm :=
  ⟨131, 791999, ⟨⟨"NCT00791999|CDP870 200mg", "ra_acr20", (241/5), none, none, none, none, (some (2/41)), (some (1/77)), (some (2682926829268293/5000000000000000)), (some [("headache", (0)), ("rash", (2439/50000))]), (some (3/100)), false, (some (20)), (some (74)), (some (12)), none, "cdp870", ""⟩, armIntake⟩,
    none⟩

/-- NCT00791999: CDP870 400mg. -/
def arm132 : Arm :=
  ⟨132, 791999, ⟨⟨"NCT00791999|CDP870 400mg", "ra_acr20", (49), none, none, none, none, (some (1/17)), (some (1/77)), (some (2411764705882353/5000000000000000)), (some [("headache", (17647/500000)), ("rash", (23529/1000000))]), (some (3/100)), false, (some (20)), (some (74)), (some (12)), none, "cdp870", ""⟩, armIntake⟩,
    none⟩

/-- NCT00795821: LY2216684. -/
def arm133 : Arm :=
  ⟨133, 795821, ⟨⟨"NCT00795821|LY2216684", "mdd_scale", (87/25), none, none, none, none, (some (0)), (some (0)), (some (1/16)), (some [("constipation", (8333/1000000)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (4167/1000000)), ("headache", (4167/1000000)), ("nausea", (4167/1000000)), ("rash", (0)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (65)), (some (10)), none, "ly2216684", ""⟩, armIntake⟩,
    some ⟨⟨"NCT00795821|LY2216684", "mdd_scale", (87/25), none, none, none, none, (some (1/125)), (some (2/245)), (some (171/250)), (some [("constipation", (9/125)), ("diarrhoea", (3/250)), ("dizziness", (17/250)), ("fatigue", (7/250)), ("headache", (27/250)), ("nausea", (39/250)), ("rash", (0)), ("vomiting", (9/250))]), (some (0)), false, (some (18)), (some (65)), (some (10)), none, "ly2216684", ""⟩, fixedIntake⟩⟩

/-- NCT00800683: BI 1356. -/
def arm134 : Arm :=
  ⟨134, 800683, ⟨⟨"NCT00800683|BI 1356", "t2d_hba1c", (61/100), (some true), (some true), (some (-89/100)), (some (-31/100)), (some (25/68)), (some (27/65)), (some (4485294117647059/5000000000000000)), (some [("constipation", (117647/1000000)), ("diarrhoea", (147059/1000000)), ("headache", (7353/250000)), ("nausea", (73529/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (12)), none, "bi 1356", ""⟩, armIntake⟩,
    none⟩

/-- NCT00804986: 0.5 mg LY2428757. -/
def arm135 : Arm :=
  ⟨135, 804986, ⟨⟨"NCT00804986|0.5 mg LY2428757", "t2d_hba1c", (47/100), (some true), (some true), (some (-83/100)), (some (-11/100)), (some (1/36)), (some (0)), (some (2638888888888889/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (83333/1000000)), ("dizziness", (13889/500000)), ("fatigue", (0)), ("headache", (13889/250000)), ("nausea", (13889/500000)), ("rash", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), none, "ly2428757", ""⟩, armIntake⟩,
    none⟩

/-- NCT00804986: 12.0 mg LY2428757. -/
def arm136 : Arm :=
  ⟨136, 804986, ⟨⟨"NCT00804986|12.0 mg LY2428757", "t2d_hba1c", (32/25), (some true), (some true), (some (-41/25)), (some (-93/100)), (some (1/41)), (some (0)), (some (2926829268292683/5000000000000000)), (some [("constipation", (2439/50000)), ("diarrhoea", (42683/250000)), ("dizziness", (2439/50000)), ("fatigue", (2439/100000)), ("headache", (121951/1000000)), ("nausea", (317073/1000000)), ("rash", (0)), ("vomiting", (97561/1000000))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), none, "ly2428757", ""⟩, armIntake⟩,
    none⟩

/-- NCT00804986: 17.6 mg LY2428757. -/
def arm137 : Arm :=
  ⟨137, 804986, ⟨⟨"NCT00804986|17.6 mg LY2428757", "t2d_hba1c", (31/25), (some true), (some true), (some (-159/100)), (some (-22/25)), (some (0)), (some (0)), (some (1302325581395349/2000000000000000)), (some [("constipation", (116279/1000000)), ("diarrhoea", (69767/1000000)), ("dizziness", (2907/62500)), ("fatigue", (2907/62500)), ("headache", (93023/1000000)), ("nausea", (372093/1000000)), ("rash", (2907/125000)), ("vomiting", (162791/1000000))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), none, "ly2428757", ""⟩, armIntake⟩,
    none⟩

/-- NCT00804986: 2.0 mg LY2428757. -/
def arm138 : Arm :=
  ⟨138, 804986, ⟨⟨"NCT00804986|2.0 mg LY2428757", "t2d_hba1c", (67/100), (some true), (some true), (some (-51/50)), (some (-31/100)), (some (2/21)), (some (0)), (some (744047619047619/1250000000000000)), (some [("constipation", (2381/100000)), ("diarrhoea", (71429/1000000)), ("dizziness", (2381/100000)), ("fatigue", (2381/100000)), ("headache", (71429/1000000)), ("nausea", (142857/1000000)), ("rash", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), none, "ly2428757", ""⟩, armIntake⟩,
    none⟩

/-- NCT00804986: 6.2 mg LY2428757. -/
def arm139 : Arm :=
  ⟨139, 804986, ⟨⟨"NCT00804986|6.2 mg LY2428757", "t2d_hba1c", (111/100), (some true), (some true), (some (-73/50)), (some (-19/25)), (some (1/42)), (some (0)), (some (6190476190476191/10000000000000000)), (some [("constipation", (47619/1000000)), ("diarrhoea", (47619/500000)), ("dizziness", (47619/1000000)), ("fatigue", (2381/100000)), ("headache", (47619/1000000)), ("nausea", (107143/500000)), ("rash", (0)), ("vomiting", (2381/100000))]), (some (1/50)), false, (some (18)), (some (70)), (some (12)), none, "ly2428757", ""⟩, armIntake⟩,
    none⟩

/-- NCT00813995: Sitagliptin. -/
def arm140 : Arm :=
  ⟨140, 813995, ⟨⟨"NCT00813995|Sitagliptin", "t2d_hba1c", (22/25), none, none, none, none, (some (7/197)), (some (5/198)), (some (25380710659898477/500000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (78)), (some (24)), none, "comparator: sitagliptin phosphate", ""⟩, armIntake⟩,
    none⟩

/-- NCT00819767: Aliskiren. -/
def arm141 : Arm :=
  ⟨141, 819767, ⟨⟨"NCT00819767|Aliskiren", "htn_sbp", (142/25), none, none, none, none, (some (0)), (some (0)), (some (9090909090909091/100000000000000000)), (some [("headache", (30303/500000))]), (some (1/20)), true, (some (50)), none, (some (8)), none, "aliskiren", "valsartan"⟩, armIntake⟩,
    none⟩

/-- NCT00824616: MK-0941. -/
def arm142 : Arm :=
  ⟨142, 824616, ⟨⟨"NCT00824616|MK-0941", "t2d_hba1c", (11/100), (some false), (some false), (some (-81/100)), (some (29/50)), (some (1/34)), (some (1/34)), (some (3235294117647059/10000000000000000)), (some [("fatigue", (0)), ("headache", (7353/125000))]), (some (1/20)), false, (some (21)), (some (70)), (some (20)), none, "insulin+mk-0941", "insulin"⟩, armIntake⟩,
    none⟩

/-- NCT00829166: Trastuzumab emtansine. -/
def arm143 : Arm :=
  ⟨143, 829166, ⟨⟨"NCT00829166|Trastuzumab emtansine", "breast_pfs", (16/5), (some true), (some true), (some (549/1000)), (some (771/1000)), (some (46/245)), (some (99/488)), (some (9673469387755103/10000000000000000)), (some [("constipation", (283673/1000000)), ("diarrhoea", (12551/50000)), ("dizziness", (126531/1000000)), ("fatigue", (367347/1000000)), ("headache", (297959/1000000)), ("nausea", (82449/200000)), ("rash", (32653/250000)), ("vomiting", (1/5))]), (some (1/20)), true, (some (18)), none, none, (some (29/5)), "trastuzumab emtansine", "capecitabine+lapatinib"⟩, armIntake⟩,
    none⟩

/-- NCT00840034: LY2216684. -/
def arm144 : Arm :=
  ⟨144, 840034, ⟨⟨"NCT00840034|LY2216684", "mdd_scale", (237/100), none, none, none, none, (some (1/90)), (some (0)), (some (8888888888888889/100000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (11111/1000000)), ("rash", (0)), ("vomiting", (11111/1000000))]), (some (0)), false, (some (18)), (some (65)), (some (8)), none, "ly2216684", ""⟩, armIntake⟩,
    some ⟨⟨"NCT00840034|LY2216684", "mdd_scale", (237/100), none, none, none, none, (some (1/37)), (some (1/58)), (some (365990990990991/625000000000000)), (some [("constipation", (9009/1000000)), ("diarrhoea", (9009/1000000)), ("dizziness", (9009/200000)), ("fatigue", (9009/1000000)), ("headache", (9009/1000000)), ("nausea", (9009/125000)), ("rash", (9009/1000000)), ("vomiting", (27027/1000000))]), (some (0)), false, (some (18)), (some (65)), (some (8)), none, "ly2216684", ""⟩, fixedIntake⟩⟩

/-- NCT00842712: Randomized part: Cil (Once Weekly) + Cetuximab + Chemotherapy. -/
def arm145 : Arm :=
  ⟨145, 842712, ⟨⟨"NCT00842712|Randomized part: Cil (Once Weekly) + Cetuximab + Chemotherapy", "nsclc_pfs", (6/5), (some false), (some false), (some (123/250)), (some (131/125)), (some (42/85)), (some (9/16)), (some (9882352941176471/10000000000000000)), (some [("constipation", (1/5)), ("diarrhoea", (247059/1000000)), ("dizziness", (47059/500000)), ("fatigue", (42647/125000)), ("headache", (52941/500000)), ("nausea", (576471/1000000)), ("rash", (82353/200000)), ("vomiting", (1/5))]), (some (1/20)), true, (some (18)), none, none, (some (39/10)), "cetuximab+chemotherapy+cilengitide", "cetuximab+chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT00842712: Randomized part: Cil (Twice Weekly) + Cetuximab + Chemotherapy. -/
def arm146 : Arm :=
  ⟨146, 842712, ⟨⟨"NCT00842712|Randomized part: Cil (Twice Weekly) + Cetuximab + Chemotherapy", "nsclc_pfs", (3/5), none, none, none, none, (some (29/50)), (some (9/16)), (some (24/25)), (some [("constipation", (7/25)), ("diarrhoea", (13/50)), ("dizziness", (2/25)), ("fatigue", (13/50)), ("headache", (3/25)), ("nausea", (13/25)), ("rash", (17/50)), ("vomiting", (13/50))]), (some (1/20)), true, (some (18)), none, none, (some (39/10)), "cetuximab+chemotherapy+cilengitide", "cetuximab+chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT00846365: Azilsartan Medoxomil 20-40mg plus Chlorthalidone 12.5-25 mg QD. -/
def arm147 : Arm :=
  ⟨147, 846365, ⟨⟨"NCT00846365|Azilsartan Medoxomil 20-40mg plus Chlorthalidone 12.5-25 mg QD", "htn_sbp", (61/10), (some true), (some true), (some (-42/5)), (some (-19/5)), (some (1/93)), (some (3/178)), (some (1774193548387097/10000000000000000)), (some [("dizziness", (16801/250000)), ("headache", (18817/500000))]), (some (1/20)), true, (some (18)), none, (some (8)), (some (16/5)), "azilsartan medoxomil and chlorthalidone", "olmesartan medoxomil-hydrochlorothiazide"⟩, armIntake⟩,
    none⟩

/-- NCT00846365: Azilsartan Medoxomil 40-80mg plus Chlorthalidone 12.5-25 mg QD. -/
def arm148 : Arm :=
  ⟨148, 846365, ⟨⟨"NCT00846365|Azilsartan Medoxomil 40-80mg plus Chlorthalidone 12.5-25 mg QD", "htn_sbp", (67/10), (some true), (some true), (some (-91/10)), (some (-22/5)), (some (8/357)), (some (3/178)), (some (20168067226890757/100000000000000000)), (some [("dizziness", (67227/1000000)), ("headache", (2451/62500))]), (some (1/20)), true, (some (18)), none, (some (8)), (some (19/5)), "azilsartan medoxomil and chlorthalidone", "olmesartan medoxomil-hydrochlorothiazide"⟩, armIntake⟩,
    none⟩

/-- NCT00853385: 10 mg. -/
def arm149 : Arm :=
  ⟨149, 853385, ⟨⟨"NCT00853385|10 mg", "ra_acr20", (531/100), none, none, none, none, (some (10/253)), (some (7/204)), (some (8695652173913043/50000000000000000)), (some [("diarrhoea", (0)), ("headache", (0)), ("rash", (0)), ("vomiting", (0))]), (some (1/50)), true, (some (18)), none, (some (2607/100)), (some (421/100)), "cp-690,550", "biologic tnfi"⟩, armIntake⟩,
    none⟩

/-- NCT00853957: Aliskiren/Amlodipine. -/
def arm150 : Arm :=
  ⟨150, 853957, ⟨⟨"NCT00853957|Aliskiren/Amlodipine", "htn_sbp", (53/10), none, none, none, none, (some (1/220)), (some (1/223)), (some (11363636363636363/100000000000000000)), (some [("headache", (9091/250000))]), (some (1/20)), true, (some (18)), none, (some (8)), (some (33/10)), "aliskiren/amlodipine", "amlodipine"⟩, armIntake⟩,
    none⟩

/-- NCT00854308: MetMAb + Erlotinib. -/
def arm151 : Arm :=
  ⟨151, 854308, ⟨⟨"NCT00854308|MetMAb + Erlotinib", "nsclc_pfs", (-2/5), (some false), (some false), (some (727/1000)), (some (811/500)), (some (29/69)), (some (22/67)), (some (2463768115942029/2500000000000000)), (some [("constipation", (57971/1000000)), ("diarrhoea", (405797/1000000)), ("dizziness", (4529/62500)), ("fatigue", (318841/1000000)), ("headache", (14493/500000)), ("nausea", (318841/1000000)), ("rash", (76087/125000)), ("vomiting", (57971/1000000))]), (some (1/20)), false, (some (18)), none, none, none, "erlotinib hcl+metmab", "erlotinib hcl"⟩, armIntake⟩,
    none⟩

/-- NCT00856284: Metformin + Alogliptin 12.5 mg. -/
def arm152 : Arm :=
  ⟨152, 856284, ⟨⟨"NCT00856284|Metformin + Alogliptin 12.5 mg", "t2d_hba1c", (2/25), none, none, none, none, (some (86/873)), (some (81/869)), (some (1970217640320733/2500000000000000)), (some [("diarrhoea", (68729/1000000)), ("dizziness", (27491/1000000)), ("fatigue", (2291/100000)), ("headache", (25773/500000)), ("nausea", (32073/1000000))]), (some (3/100)), true, (some (18)), (some (80)), (some (52)), (some (61/50)), "alogliptin+metformin", "glipizide+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00856284: Metformin + Alogliptin 25 mg. -/
def arm153 : Arm :=
  ⟨153, 856284, ⟨⟨"NCT00856284|Metformin + Alogliptin 25 mg", "t2d_hba1c", (3/100), none, none, none, none, (some (97/878)), (some (81/869)), (some (7824601366742597/10000000000000000)), (some [("diarrhoea", (68337/1000000)), ("dizziness", (5467/200000)), ("fatigue", (541/25000)), ("headache", (68337/1000000)), ("nausea", (18223/500000))]), (some (3/100)), true, (some (18)), (some (80)), (some (52)), (some (31/25)), "alogliptin+metformin", "glipizide+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT00863655: Everolimus + Exemestane. -/
def arm154 : Arm :=
  ⟨154, 863655, ⟨⟨"NCT00863655|Everolimus + Exemestane", "breast_pfs", (41/10), (some true), (some true), (some (7/20)), (some (27/50)), (some (79/241)), (some (37/238)), (some (1987551867219917/2000000000000000)), (some [("constipation", (153527/1000000)), ("diarrhoea", (178423/500000)), ("dizziness", (39419/500000)), ("fatigue", (93361/250000)), ("headache", (46473/200000)), ("nausea", (162863/500000)), ("rash", (394191/1000000)), ("vomiting", (182573/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (443/100)), "everolimus+exemestane", "exemestane"⟩, armIntake⟩,
    none⟩

/-- NCT00865020: Aliskiren 300 mg. -/
def arm155 : Arm :=
  ⟨155, 865020, ⟨⟨"NCT00865020|Aliskiren 300 mg", "htn_sbp", (381/100), none, none, none, none, (some (1/137)), (some (5/403)), (some (72992700729927/2000000000000000)), (some [("headache", (2281/62500))]), (some (1/20)), true, (some (18)), none, (some (13)), (some (53/25)), "aliskiren", "telmisartan"⟩, armIntake⟩,
    none⟩

/-- NCT00876395: Everolimus + Paclitaxel + Trastuzumab. -/
def arm156 : Arm :=
  ⟨156, 876395, ⟨⟨"NCT00876395|Everolimus + Paclitaxel + Trastuzumab", "breast_pfs", (23/50), (some false), (some false), (some (73/100)), (some (27/25)), (some (173/472)), (some (20/119)), (some (2468220338983051/2500000000000000)), (some [("constipation", (213983/1000000)), ("diarrhoea", (282839/500000)), ("dizziness", (7839/50000)), ("fatigue", (88983/250000)), ("headache", (8607/31250)), ("nausea", (326271/1000000)), ("rash", (404661/1000000)), ("vomiting", (10339/40000))]), (some (1/20)), false, (some (18)), none, none, (some (-141/100)), "everolimus+paclitaxel+trastuzumab", "paclitaxel+trastuzumab"⟩, armIntake⟩,
    none⟩

/-- NCT00885352: Sitagliptin. -/
def arm157 : Arm :=
  ⟨157, 885352, ⟨⟨"NCT00885352|Sitagliptin", "t2d_hba1c", (3/4), none, none, none, none, (some (3/157)), (some (1/26)), (some (875796178343949/6250000000000000)), (some []), (some (1/20)), false, (some (18)), (some (78)), (some (26)), none, "glipizide+metformin+pioglitazone+sitagliptin", "glipizide+metformin+pioglitazone"⟩, armIntake⟩,
    none⟩

/-- NCT00927394: Combination Therapy: Aliskiren + Valsartan. -/
def arm158 : Arm :=
  ⟨158, 927394, ⟨⟨"NCT00927394|Combination Therapy: Aliskiren + Valsartan", "htn_sbp", (19/5), none, none, none, none, (some (9/574)), (some (9/565)), (some (11846689895470383/200000000000000000)), (some [("headache", (59233/1000000))]), (some (1/20)), true, (some (18)), none, (some (8)), (some (5/2)), "aliskiren+valsartan", "valsartan"⟩, armIntake⟩,
    none⟩

/-- NCT00942188: 18 mg LY2189102. -/
def arm159 : Arm :=
  ⟨159, 942188, ⟨⟨"NCT00942188|18 mg LY2189102", "t2d_hba1c", (189/500), none, none, none, none, (some (1/26)), (some (0)), (some (7307692307692307/10000000000000000)), (some [("constipation", (76923/1000000)), ("diarrhoea", (23077/200000)), ("dizziness", (0)), ("headache", (76923/500000)), ("nausea", (76923/1000000)), ("vomiting", (19231/500000))]), (some (1/20)), false, (some (20)), (some (75)), (some (12)), none, "ly2189102", ""⟩, armIntake⟩,
    none⟩

/-- NCT00942188: 180 mg LY2189102. -/
def arm160 : Arm :=
  ⟨160, 942188, ⟨⟨"NCT00942188|180 mg LY2189102", "t2d_hba1c", (49/200), none, none, none, none, (some (0)), (some (0)), (some (8518518518518519/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (37037/500000)), ("dizziness", (0)), ("headache", (111111/1000000)), ("nausea", (37037/1000000)), ("vomiting", (0))]), (some (1/20)), false, (some (20)), (some (75)), (some (12)), none, "ly2189102", ""⟩, armIntake⟩,
    none⟩

/-- NCT00948675: Pemetrexed + Carboplatin + Pemetrexed. -/
def arm161 : Arm :=
  ⟨161, 948675, ⟨⟨"NCT00948675|Pemetrexed + Carboplatin + Pemetrexed", "nsclc_pfs", (21/20), none, none, none, none, (some (4/9)), (some (32/83)), (some (9766081871345029/10000000000000000)), (some [("constipation", (432749/1000000)), ("diarrhoea", (175439/1000000)), ("dizziness", (31579/200000)), ("fatigue", (625731/1000000)), ("headache", (134503/1000000)), ("nausea", (596491/1000000)), ("rash", (122807/1000000)), ("vomiting", (5731/20000))]), (some (1/20)), true, (some (18)), none, none, (some (-23/20)), "carboplatin+pemetrexed", "bevacizumab+carboplatin+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT00950365: Arm B (pemetrexed disodium, erlotinib hydrochloride). -/
def arm162 : Arm :=
  ⟨162, 950365, ⟨⟨"NCT00950365|Arm B (pemetrexed disodium, erlotinib hydrochloride)", "nsclc_pfs", (12), none, none, none, none, (some (8/25)), (some (9/25)), (some (1)), (some [("diarrhoea", (23/50)), ("nausea", (2/5)), ("rash", (7/10)), ("vomiting", (13/50))]), (some (0)), true, (some (18)), none, none, none, "erlotinib hydrochloride+laboratory biomarker analysis+pemetrexed disodium", "laboratory biomarker analysis+pemetrexed disodium"⟩, armIntake⟩,
    none⟩

/-- NCT00954447: Linagliptin. -/
def arm163 : Arm :=
  ⟨163, 954447, ⟨⟨"NCT00954447|Linagliptin", "t2d_hba1c", (13/20), (some true), (some true), (some (-37/50)), (some (-11/20)), (some (87/631)), (some (83/630)), (some (112202852614897/200000000000000)), (some [("diarrhoea", (26149/500000)), ("dizziness", (26149/500000)), ("headache", (13867/250000))]), (some (1/20)), false, (some (18)), none, (some (24)), none, "linagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00968812: Canagliflozin 100 mg. -/
def arm164 : Arm :=
  ⟨164, 968812, ⟨⟨"NCT00968812|Canagliflozin 100 mg", "t2d_hba1c", (1/100), (some false), (some false), (some (-109/1000)), (some (17/200)), (some (47/483)), (some (69/482)), (some (640527950310559/1562500000000000)), (some [("diarrhoea", (51867/1000000)), ("headache", (21739/500000)), ("nausea", (647/15625))]), (some (1/20)), true, (some (18)), (some (80)), (some (52)), none, "canagliflozin+metformin", "glimepiride+metformin"⟩, armIntake⟩,
    some ⟨⟨"NCT00968812|Canagliflozin 100 mg", "t2d_hba1c", (1/100), (some false), (some false), (some (-109/1000)), (some (17/200)), (some (8/161)), (some (39/482)), (some (2857142857142857/10000000000000000)), (some [("diarrhoea", (49689/1000000)), ("headache", (14493/500000)), ("nausea", (16563/500000))]), (some (1/20)), true, (some (18)), (some (80)), (some (52)), none, "canagliflozin+metformin", "glimepiride+metformin"⟩, fixedIntake⟩⟩

end Organum.Results

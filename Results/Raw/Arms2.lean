import Results.Raw.ArmIntake

/-!
# Results.Raw.Arms2

Trial arms with posted serious adverse event counts.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- NCT01613248: MK-1602 10 mg. -/
def arm322 : Arm :=
  ⟨322, 1613248, ⟨⟨"NCT01613248|MK-1602 10 mg", "migraine_painfree", (59/10), none, none, none, none, (some (0)), (some (0)), (some (3009259259259259/25000000000000000)), (some [("dizziness", (5787/125000)), ("nausea", (37037/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (41/5)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01613248: MK-1602 100 mg. -/
def arm323 : Arm :=
  ⟨323, 1613248, ⟨⟨"NCT01613248|MK-1602 100 mg", "migraine_painfree", (83/5), none, none, none, none, (some (0)), (some (0)), (some (8333333333333333/50000000000000000)), (some [("dizziness", (7353/125000)), ("nausea", (68627/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (71/5)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01613248: MK-1602 25 mg. -/
def arm324 : Arm :=
  ⟨324, 1613248, ⟨⟨"NCT01613248|MK-1602 25 mg", "migraine_painfree", (25/2), none, none, none, none, (some (0)), (some (0)), (some (7211538461538461/50000000000000000)), (some [("dizziness", (14423/500000)), ("nausea", (14423/250000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (44/5)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01613248: MK-1602 50 mg. -/
def arm325 : Arm :=
  ⟨325, 1613248, ⟨⟨"NCT01613248|MK-1602 50 mg", "migraine_painfree", (121/10), none, none, none, none, (some (1/106)), (some (0)), (some (330188679245283/2500000000000000)), (some [("dizziness", (4717/250000)), ("nausea", (4717/62500))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (25/2)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01615198: LCZ696. -/
def arm326 : Arm :=
  ⟨326, 1615198, ⟨⟨"NCT01615198|LCZ696", "htn_sbp", (33/5), none, none, none, none, (some (7/296)), (some (1/146)), (some (8277027027027027/50000000000000000)), (some [("dizziness", (2027/100000))]), (some (1/50)), true, (some (65)), none, (some (10)), (some (183/100)), "lcz696", "olmesartan"⟩, armIntake⟩,
    none⟩

/-- NCT01617434: Liraglutide. -/
def arm327 : Arm :=
  ⟨327, 1617434, ⟨⟨"NCT01617434|Liraglutide", "t2d_hba1c", (119/100), (some true), (some true), (some (-139/100)), (some (-99/100)), (some (11/225)), (some (7/225)), (some (2288888888888889/5000000000000000)), (some [("diarrhoea", (106667/1000000)), ("headache", (8889/250000)), ("nausea", (111111/500000)), ("vomiting", (88889/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), (some (78/25)), "liraglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT01618214: Subject-driven titration. -/
def arm328 : Arm :=
  ⟨328, 1618214, ⟨⟨"NCT01618214|Subject-driven titration", "t2d_hba1c", (1/100), (some false), (some false), (some (-19/100)), (some (7/50)), (some (1/43)), (some (7/172)), (some (5813953488372093/1000000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (65)), (some (20)), none, "biphasic insulin aspart 30", "biphasic insulin aspart 30"⟩, armIntake⟩,
    none⟩

/-- NCT01624259: 1.5 mg LY2189265. -/
def arm329 : Arm :=
  ⟨329, 1624259, ⟨⟨"NCT01624259|1.5 mg LY2189265", "t2d_hba1c", (3/50), (some false), (some false), (some (-19/100)), (some (7/100)), (some (5/299)), (some (11/300)), (some (3093645484949833/5000000000000000)), (some [("constipation", (36789/1000000)), ("diarrhoea", (120401/1000000)), ("headache", (73579/1000000)), ("nausea", (204013/1000000)), ("vomiting", (35117/500000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (-71/100)), "ly2189265+metformin", "liraglutide+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01639001: Crizotinib. -/
def arm330 : Arm :=
  ⟨330, 1639001, ⟨⟨"NCT01639001|Crizotinib", "nsclc_pfs", (43/10), (some true), (some true), (some (143/500)), (some (113/200)), (some (23/52)), (some (13/101)), (some (4951923076923077/5000000000000000)), (some [("constipation", (355769/1000000)), ("diarrhoea", (605769/1000000)), ("dizziness", (269231/1000000)), ("fatigue", (43269/500000)), ("headache", (139423/500000)), ("nausea", (269231/500000)), ("rash", (23077/200000)), ("vomiting", (293269/500000))]), (some (1/20)), true, (some (18)), (some (70)), none, (some (4/5)), "crizotinib", "pemetrexed/carboplatin+pemetrexed/cisplatin"⟩, armIntake⟩,
    none⟩

/-- NCT01644500: 0.75 mg Dulaglutide. -/
def arm331 : Arm :=
  ⟨331, 1644500, ⟨⟨"NCT01644500|0.75 mg Dulaglutide", "t2d_hba1c", (3/10), (some true), (some true), (some (-1/2)), (some (-13/100)), (some (1/62)), (some (1/81)), (some (2842741935483871/5000000000000000)), (some [("constipation", (14113/500000)), ("diarrhoea", (72581/1000000)), ("dizziness", (12097/1000000)), ("fatigue", (12097/1000000)), ("headache", (16129/1000000)), ("nausea", (52419/1000000)), ("rash", (63/15625)), ("vomiting", (16129/1000000))]), (some (0)), true, (some (18)), none, (some (26)), (some (83/50)), "dulaglutide", "glimepiride"⟩, armIntake⟩,
    none⟩

/-- NCT01644500: 1.5 mg Dulaglutide. -/
def arm332 : Arm :=
  ⟨332, 1644500, ⟨⟨"NCT01644500|1.5 mg Dulaglutide", "t2d_hba1c", (14/25), (some true), (some true), (some (-19/25)), (some (-39/100)), (some (3/122)), (some (1/81)), (some (6762295081967213/10000000000000000)), (some [("constipation", (32787/1000000)), ("diarrhoea", (172131/1000000)), ("dizziness", (8197/1000000)), ("fatigue", (2049/500000)), ("headache", (5123/250000)), ("nausea", (102459/1000000)), ("rash", (2049/500000)), ("vomiting", (77869/1000000))]), (some (0)), true, (some (18)), none, (some (26)), (some (47/20)), "dulaglutide", "glimepiride"⟩, armIntake⟩,
    none⟩

/-- NCT01644890: NK105. -/
def arm333 : Arm :=
  ⟨333, 1644890, ⟨⟨"NCT01644890|NK105", "breast_pfs", (-1/10), (some false), (some false), (some (989/1000)), (some (199/125)), (some (17/107)), (some (9/71)), (some (9813084112149533/10000000000000000)), (some [("constipation", (172897/1000000)), ("diarrhoea", (109813/500000)), ("dizziness", (2243/40000)), ("fatigue", (5257/25000)), ("headache", (67757/500000)), ("nausea", (275701/1000000)), ("rash", (7243/25000)), ("vomiting", (7243/50000))]), (some (1/20)), true, (some (20)), (some (74)), none, (some (-5)), "nk105", "paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT01648582: 0.75 mg Dulaglutide. -/
def arm334 : Arm :=
  ⟨334, 1648582, ⟨⟨"NCT01648582|0.75 mg Dulaglutide", "t2d_hba1c", (17/100), (some true), (some true), (some (-7/20)), (some (-1/100)), (some (15/257)), (some (9/253)), (some (914396887159533/1250000000000000)), (some [("constipation", (3891/125000)), ("diarrhoea", (108949/1000000)), ("dizziness", (3891/200000)), ("fatigue", (3891/1000000)), ("headache", (3891/125000)), ("nausea", (2179/40000)), ("rash", (3891/500000)), ("vomiting", (11673/500000))]), (some (0)), true, (some (18)), none, (some (26)), (some (37/20)), "dulaglutide+metformin+sulfonylureas", "insulin glargine+metformin+sulfonylureas"⟩, armIntake⟩,
    none⟩

/-- NCT01648582: 1.5 mg Dulaglutide. -/
def arm335 : Arm :=
  ⟨335, 1648582, ⟨⟨"NCT01648582|1.5 mg Dulaglutide", "t2d_hba1c", (57/100), (some true), (some true), (some (-37/50)), (some (-2/5)), (some (4/43)), (some (9/253)), (some (1426356589147287/2000000000000000)), (some [("constipation", (8721/250000)), ("diarrhoea", (166667/1000000)), ("dizziness", (969/125000)), ("fatigue", (969/250000)), ("headache", (969/31250)), ("nausea", (104651/1000000)), ("rash", (0)), ("vomiting", (969/15625))]), (some (0)), true, (some (18)), none, (some (26)), (some (61/25)), "dulaglutide+metformin+sulfonylureas", "insulin glargine+metformin+sulfonylureas"⟩, armIntake⟩,
    none⟩

/-- NCT01657370: MK-1602 1 mg. -/
def arm336 : Arm :=
  ⟨336, 1657370, ⟨⟨"NCT01657370|MK-1602 1 mg", "migraine_painfree", (0), none, none, none, none, (some (0)), (some (0)), (some (21428571428571427/100000000000000000)), (some [("diarrhoea", (0)), ("dizziness", (71429/1000000)), ("fatigue", (0)), ("headache", (71429/1000000)), ("nausea", (0))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (0)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01657370: MK-1602 10 mg. -/
def arm337 : Arm :=
  ⟨337, 1657370, ⟨⟨"NCT01657370|MK-1602 10 mg", "migraine_painfree", (19/5), none, none, none, none, (some (0)), (some (0)), (some (7692307692307693/100000000000000000)), (some [("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (19231/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (-121/10)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01657370: MK-1602 100 mg. -/
def arm338 : Arm :=
  ⟨338, 1657370, ⟨⟨"NCT01657370|MK-1602 100 mg", "migraine_painfree", (111/10), none, none, none, none, (some (0)), (some (0)), (some (6481481481481481/25000000000000000)), (some [("diarrhoea", (0)), ("dizziness", (37037/500000)), ("fatigue", (0)), ("headache", (0)), ("nausea", (37037/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (55/2)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01657370: MK-1602 25 mg. -/
def arm339 : Arm :=
  ⟨339, 1657370, ⟨⟨"NCT01657370|MK-1602 25 mg", "migraine_painfree", (179/10), none, none, none, none, (some (0)), (some (0)), (some (7142857142857143/20000000000000000)), (some [("diarrhoea", (71429/1000000)), ("dizziness", (71429/1000000)), ("fatigue", (71429/1000000)), ("headache", (0)), ("nausea", (71429/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (7/2)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01657370: MK-1602 50 mg. -/
def arm340 : Arm :=
  ⟨340, 1657370, ⟨⟨"NCT01657370|MK-1602 50 mg", "migraine_painfree", (143/5), none, none, none, none, (some (0)), (some (0)), (some (1/4)), (some [("diarrhoea", (17857/500000)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (107143/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (25)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

/-- NCT01663233: LCZ696 and amlodipine. -/
def arm341 : Arm :=
  ⟨341, 1663233, ⟨⟨"NCT01663233|LCZ696 and amlodipine", "htn_sbp", (1311/100), none, none, none, none, (some (0)), (some (0)), (some (1/10)), (some [("dizziness", (23077/1000000))]), (some (1/50)), true, (some (18)), none, (some (8)), (some (77/10)), "amlodipine+lcz696", "amlodipine"⟩, armIntake⟩,
    none⟩

/-- NCT01671332: Docetaxel plus Suramin. -/
def arm342 : Arm :=
  ⟨342, 1671332, ⟨⟨"NCT01671332|Docetaxel plus Suramin", "nsclc_pfs", (-6/5), none, none, none, none, (some (26/53)), (some (19/40)), (some (369811320754717/400000000000000)), (some [("constipation", (4717/62500)), ("diarrhoea", (14151/250000)), ("dizziness", (4717/125000)), ("fatigue", (207547/500000)), ("headache", (4717/250000)), ("nausea", (188679/1000000)), ("vomiting", (14151/250000))]), (some (0)), true, (some (18)), none, none, (some (-6/5)), "docetaxel+suramin", "docetaxel"⟩, armIntake⟩,
    none⟩

/-- NCT01692301: LCZ696 (sacubitril/valsartan). -/
def arm343 : Arm :=
  ⟨343, 1692301, ⟨⟨"NCT01692301|LCZ696 (sacubitril/valsartan)", "htn_sbp", (367/100), (some true), (some true), (some (-129/20)), (some (-87/100)), (some (16/229)), (some (13/225)), (some (7969432314410481/25000000000000000)), (some [("diarrhoea", (26201/1000000)), ("dizziness", (26201/500000)), ("headache", (12227/200000)), ("nausea", (10917/500000))]), (some (1/50)), true, (some (60)), none, (some (12)), (some (57/25)), "amlodipine+hydrochlorothiazide+lcz696", "amlodipine+hydrochlorothiazide+olmesartan"⟩, armIntake⟩,
    none⟩

/-- NCT01706926: Mavrilimumab 100 mg. -/
def arm344 : Arm :=
  ⟨344, 1706926, ⟨⟨"NCT01706926|Mavrilimumab 100 mg", "ra_acr20", (73/2), (some true), (some true), (some (45/2)), (some (101/2)), (some (1/17)), (some (1/81)), (some (4235294117647059/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("fatigue", (0)), ("headache", (47059/1000000)), ("nausea", (0)), ("rash", (2353/200000)), ("vomiting", (2353/200000))]), (some (0)), false, (some (18)), (some (80)), (some (24142857/1000000)), (some (68/5)), "mavrilimumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT01706926: Mavrilimumab 150 mg. -/
def arm345 : Arm :=
  ⟨345, 1706926, ⟨⟨"NCT01706926|Mavrilimumab 150 mg", "ra_acr20", (487/10), (some true), (some true), (some (176/5)), (some (623/10)), (some (2/79)), (some (1/81)), (some (680379746835443/1250000000000000)), (some [("constipation", (0)), ("diarrhoea", (6329/250000)), ("fatigue", (0)), ("headache", (75949/1000000)), ("nausea", (6329/500000)), ("rash", (0)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (80)), (some (24142857/1000000)), (some (141/5)), "mavrilimumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT01706926: Mavrilimumab 30 mg. -/
def arm346 : Arm :=
  ⟨346, 1706926, ⟨⟨"NCT01706926|Mavrilimumab 30 mg", "ra_acr20", (259/10), (some true), (some true), (some (23/2)), (some (403/10)), (some (4/81)), (some (1/81)), (some (5061728395061729/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (6173/500000)), ("fatigue", (6173/500000)), ("headache", (1929/31250)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (80)), (some (24142857/1000000)), (some (161/10)), "mavrilimumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT01709305: Metformin + Sitagliptin + Acarbose. -/
def arm347 : Arm :=
  ⟨347, 1709305, ⟨⟨"NCT01709305|Metformin + Sitagliptin + Acarbose", "t2d_hba1c", (-19/100), none, none, none, none, (some (11/551)), (some (8/549)), (some (6805807622504537/1250000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (75)), (some (44)), (some (13/10)), "acarbose+metformin+sitagliptin", "glimepiride+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01709305: Metformin + Sitagliptin + Gliclazide. -/
def arm348 : Arm :=
  ⟨348, 1709305, ⟨⟨"NCT01709305|Metformin + Sitagliptin + Gliclazide", "t2d_hba1c", (1/25), none, none, none, none, (some (1/55)), (some (8/549)), (some (909090909090909/25000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (75)), (some (44)), (some (1/5)), "gliclazide+metformin+sitagliptin", "glimepiride+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01709305: Metformin + Sitagliptin + Repaglinide. -/
def arm349 : Arm :=
  ⟨349, 1709305, ⟨⟨"NCT01709305|Metformin + Sitagliptin + Repaglinide", "t2d_hba1c", (-3/100), none, none, none, none, (some (9/545)), (some (8/549)), (some (30275229357798167/500000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (75)), (some (44)), (some (1/5)), "metformin+repaglinide+sitagliptin", "glimepiride+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01709578: Sarilumab 150 mg q2w. -/
def arm350 : Arm :=
  ⟨350, 1709578, ⟨⟨"NCT01709578|Sarilumab 150 mg q2w", "ra_acr20", (221/10), (some true), (some true), (some (173/100)), (some (4247/1000)), (some (6/181)), (some (6/181)), (some (3314917127071823/10000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), (some (94/5)), "hydroxychloroquine+leflunomide+methotrexate+sarilumab+sulfasalazine", "hydroxychloroquine+leflunomide+methotrexate+sulfasalazine"⟩, armIntake⟩,
    none⟩

/-- NCT01709578: Sarilumab 200 mg q2w. -/
def arm351 : Arm :=
  ⟨351, 1709578, ⟨⟨"NCT01709578|Sarilumab 200 mg q2w", "ra_acr20", (136/5), (some true), (some true), (some (527/250)), (some (1023/200)), (some (5/92)), (some (6/181)), (some (968070652173913/3125000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), (some (113/5)), "hydroxychloroquine+leflunomide+methotrexate+sarilumab+sulfasalazine", "hydroxychloroquine+leflunomide+methotrexate+sulfasalazine"⟩, armIntake⟩,
    none⟩

/-- NCT01710358: Baricitinib. -/
def arm352 : Arm :=
  ⟨352, 1710358, ⟨⟨"NCT01710358|Baricitinib", "ra_acr20", (147/5), none, none, none, none, (some (0)), (some (2/33)), (some (0)), (some [("constipation", (0)), ("diarrhoea", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (0))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (141/5)), "baricitinib+methotrexate", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT01710358|Baricitinib", "ra_acr20", (147/5), none, none, none, none, (some (26/487)), (some (13/244)), (some (4024640657084189/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (22587/1000000)), ("headache", (28747/1000000)), ("nausea", (28747/1000000)), ("rash", (77/12500))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (141/5)), "baricitinib+methotrexate", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT01715805: Cariprazine + ADT (Double-Blind). -/
def arm353 : Arm :=
  ⟨353, 1715805, ⟨⟨"NCT01715805|Cariprazine + ADT (Double-Blind)", "mdd_scale", (1/5), (some false), (some false), (some (-8/5)), (some (6/5)), (some (1/269)), (some (1/86)), (some (3754646840148699/10000000000000000)), (some [("diarrhoea", (0)), ("headache", (10223/125000)), ("nausea", (63197/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (16)), none, "antidepressant therapy+cariprazine", "antidepressant therapy"⟩, armIntake⟩,
    none⟩

/-- NCT01717313: Omarigliptin. -/
def arm354 : Arm :=
  ⟨354, 1717313, ⟨⟨"NCT01717313|Omarigliptin", "t2d_hba1c", (39/100), (some true), (some true), (some (-59/100)), (some (-19/100)), (some (8/165)), (some (2/41)), (some (18787878787878787/100000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), none, "glimepiride+metformin+omarigliptin", "glimepiride+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01721044: Baricitinib 4 mg. -/
def arm355 : Arm :=
  ⟨355, 1721044, ⟨⟨"NCT01721044|Baricitinib 4 mg", "ra_acr20", (281/10), none, none, none, none, (some (0)), (some (1/19)), (some (1/20)), (some [("constipation", (0)), ("diarrhoea", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (101/5)), "baricitinib+cdmard", "cdmard"⟩, armIntake⟩,
    some ⟨⟨"NCT01721044|Baricitinib 4 mg", "ra_acr20", (281/10), none, none, none, none, (some (19/177)), (some (7/88)), (some (288135593220339/500000000000000)), (some [("constipation", (16949/1000000)), ("diarrhoea", (9887/250000)), ("fatigue", (16949/1000000)), ("headache", (67797/1000000)), ("nausea", (56497/1000000)), ("rash", (11299/1000000)), ("vomiting", (22599/1000000))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (101/5)), "baricitinib+cdmard", "cdmard"⟩, fixedIntake⟩⟩

/-- NCT01721057: Baricitinib 2 mg. -/
def arm356 : Arm :=
  ⟨356, 1721057, ⟨⟨"NCT01721057|Baricitinib 2 mg", "ra_acr20", (132/5), none, none, none, none, (some (0)), (some (1/17)), (some (0)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (209/10)), "baricitinib+cdmard", "cdmard"⟩, armIntake⟩,
    some ⟨⟨"NCT01721057|Baricitinib 2 mg", "ra_acr20", (132/5), none, none, none, none, (some (6/229)), (some (13/228)), (some (23580786026200873/50000000000000000)), (some [("constipation", (3821/125000)), ("diarrhoea", (10917/250000)), ("dizziness", (131/10000)), ("fatigue", (4367/500000)), ("headache", (32751/500000)), ("nausea", (3821/125000)), ("vomiting", (3821/125000))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (209/10)), "baricitinib+cdmard", "cdmard"⟩, fixedIntake⟩⟩

/-- NCT01721057: Baricitinib 4 mg. -/
def arm357 : Arm :=
  ⟨357, 1721057, ⟨⟨"NCT01721057|Baricitinib 4 mg", "ra_acr20", (111/5), none, none, none, none, (some (1/22)), (some (1/17)), (some (9090909090909091/50000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (104/5)), "baricitinib+cdmard", "cdmard"⟩, armIntake⟩,
    some ⟨⟨"NCT01721057|Baricitinib 4 mg", "ra_acr20", (111/5), none, none, none, none, (some (12/227)), (some (13/228)), (some (1118942731277533/2000000000000000)), (some [("constipation", (11013/500000)), ("diarrhoea", (17621/1000000)), ("dizziness", (30837/1000000)), ("fatigue", (11013/500000)), ("headache", (1239/31250)), ("nausea", (11013/500000)), ("vomiting", (17621/1000000))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (104/5)), "baricitinib+cdmard", "cdmard"⟩, fixedIntake⟩⟩

/-- NCT01725282: Quetiapine 150 mg. -/
def arm358 : Arm :=
  ⟨358, 1725282, ⟨⟨"NCT01725282|Quetiapine 150 mg", "mdd_scale", (3/5), (some false), (some false), (some (-4)), (some (14/5)), (some (0)), (some (0)), (some (3170731707317073/5000000000000000)), (some [("dizziness", (73171/1000000)), ("headache", (2439/100000))]), (some (1/20)), false, (some (20)), (some (64)), (some (6)), (some (1/10)), "quetiapine extended release", ""⟩, armIntake⟩,
    none⟩

/-- NCT01725282: Quetiapine 300 mg. -/
def arm359 : Arm :=
  ⟨359, 1725282, ⟨⟨"NCT01725282|Quetiapine 300 mg", "mdd_scale", (-6/5), (some false), (some false), (some (-21/10)), (some (23/5)), (some (1/43)), (some (0)), (some (1302325581395349/2000000000000000)), (some [("dizziness", (27907/200000)), ("headache", (2907/125000))]), (some (1/20)), false, (some (20)), (some (64)), (some (6)), (some (-7/5)), "quetiapine extended release", ""⟩, armIntake⟩,
    none⟩

/-- NCT01725282: Quetiapine 50 mg. -/
def arm360 : Arm :=
  ⟨360, 1725282, ⟨⟨"NCT01725282|Quetiapine 50 mg", "mdd_scale", (-1/5), (some false), (some false), (some (-31/10)), (some (18/5)), (some (1/44)), (some (0)), (some (5227272727272727/10000000000000000)), (some [("dizziness", (0)), ("headache", (28409/250000))]), (some (1/20)), false, (some (20)), (some (64)), (some (6)), (some (-4/5)), "quetiapine extended release", ""⟩, armIntake⟩,
    none⟩

/-- NCT01774721: Dacomitinib (PF-00299804). -/
def arm361 : Arm :=
  ⟨361, 1774721, ⟨⟨"NCT01774721|Dacomitinib (PF-00299804)", "nsclc_pfs", (11/2), (some true), (some true), (some (469/1000)), (some (739/1000)), (some (69/227)), (some (53/224)), (some (986784140969163/1000000000000000)), (some [("constipation", (140969/1000000)), ("diarrhoea", (219163/250000)), ("dizziness", (52863/1000000)), ("fatigue", (114537/1000000)), ("headache", (7489/100000)), ("nausea", (99119/500000)), ("rash", (180617/1000000)), ("vomiting", (24229/250000))]), (some (1/20)), true, (some (18)), (some (99)), none, (some (71/10)), "dacomitinib", "gefitinib"⟩, armIntake⟩,
    none⟩

/-- NCT01783444: Everolimus 10 mg. -/
def arm362 : Arm :=
  ⟨362, 1783444, ⟨⟨"NCT01783444|Everolimus 10 mg", "breast_pfs", (-41/25), none, none, none, none, (some (30/103)), (some (37/104)), (some (970873786407767/1000000000000000)), (some [("constipation", (145631/1000000)), ("diarrhoea", (330097/1000000)), ("dizziness", (87379/1000000)), ("fatigue", (7767/25000)), ("headache", (7767/50000)), ("nausea", (203883/1000000)), ("rash", (223301/1000000)), ("vomiting", (67961/500000))]), (some (1/20)), true, (some (18)), none, none, (some (621/100)), "everolimus", "everolimus+exemestane"⟩, armIntake⟩,
    none⟩

/-- NCT01785472: LCZ696 200 mg. -/
def arm363 : Arm :=
  ⟨363, 1785472, ⟨⟨"NCT01785472|LCZ696 200 mg", "htn_sbp", (233/100), (some true), (some true), (some (-4)), (some (-33/50)), (some (5/478)), (some (3/242)), (some (6903765690376569/50000000000000000)), (some [("dizziness", (523/31250)), ("headache", (1569/125000))]), (some (1/50)), true, (some (18)), none, (some (8)), (some (31/25)), "lcz696", "olmesartan"⟩, armIntake⟩,
    none⟩

/-- NCT01790438: LY2605541. -/
def arm364 : Arm :=
  ⟨364, 1790438, ⟨⟨"NCT01790438|LY2605541", "t2d_hba1c", (37/100), none, none, none, none, (some (4/61)), (some (9/212)), (some (5339578454332553/10000000000000000)), (some [("diarrhoea", (6089/200000)), ("dizziness", (1171/125000)), ("fatigue", (1171/500000)), ("headache", (6733/125000)), ("nausea", (3513/250000)), ("rash", (1171/125000)), ("vomiting", (1171/100000))]), (some (1/100)), true, (some (18)), none, (some (26)), (some (8/25)), "ly2605541+oral antihyperglycemic medications", "human insulin nph+oral antihyperglycemic medications"⟩, armIntake⟩,
    none⟩

/-- NCT01814748: Omarigliptin 25 mg. -/
def arm365 : Arm :=
  ⟨365, 1814748, ⟨⟨"NCT01814748|Omarigliptin 25 mg", "t2d_hba1c", (-3/25), (some false), (some false), (some (-13/50)), (some (49/100)), (some (1/102)), (some (3/101)), (some (9803921568627451/100000000000000000)), (some [("headache", (7353/125000)), ("nausea", (7353/125000))]), (some (1/20)), false, (some (18)), (some (44)), (some (24)), none, "metformin+omarigliptin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01829113: OGX-427. -/
def arm366 : Arm :=
  ⟨366, 1829113, ⟨⟨"NCT01829113|OGX-427", "nsclc_pfs", (11/10), none, none, none, none, (some (35/74)), (some (8/19)), (some (972972972972973/1000000000000000)), (some [("constipation", (1/2)), ("diarrhoea", (72973/200000)), ("dizziness", (27027/125000)), ("fatigue", (310811/500000)), ("headache", (4223/62500)), ("nausea", (118919/200000)), ("rash", (27027/250000)), ("vomiting", (189189/500000))]), (some (1/20)), false, (some (18)), none, none, (some (-1)), "ogx-427", ""⟩, armIntake⟩,
    none⟩

/-- NCT01841697: Omarigliptin 25 mg once weekly. -/
def arm367 : Arm :=
  ⟨367, 1841697, ⟨⟨"NCT01841697|Omarigliptin 25 mg once weekly", "t2d_hba1c", (1/25), (some false), (some false), (some (-3/20)), (some (2/25)), (some (11/322)), (some (9/320)), (some (0)), (some []), (some (1/20)), true, (some (18)), none, (some (24)), none, "omarigliptin+open-label glimepiride+open-label metformin", "open-label glimepiride+open-label metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01868646: Subetta. -/
def arm368 : Arm :=
  ⟨368, 1868646, ⟨⟨"NCT01868646|Subetta", "t2d_hba1c", (13/25), none, none, none, none, (some (1/76)), (some (1/72)), (some (2894736842105263/10000000000000000)), (some [("headache", (0)), ("nausea", (6579/500000))]), (some (0)), false, (some (18)), (some (65)), (some (36)), (some (1/2)), "subetta", ""⟩, armIntake⟩,
    none⟩

/-- NCT01876368: LCZ696 200 mg. -/
def arm369 : Arm :=
  ⟨369, 1876368, ⟨⟨"NCT01876368|LCZ696 200 mg", "htn_sbp", (161/50), (some true), (some true), (some (-473/100)), (some (-33/20)), (some (0)), (some (2/187)), (some (3723404255319149/100000000000000000)), (some [("dizziness", (5319/500000)), ("headache", (6649/250000))]), (some (1/50)), true, (some (18)), none, (some (8)), (some (48/25)), "lcz696", "olmesartan"⟩, armIntake⟩,
    none⟩

/-- NCT01894568: Insulin Peglispro. -/
def arm370 : Arm :=
  ⟨370, 1894568, ⟨⟨"NCT01894568|Insulin Peglispro", "t2d_hba1c", (1/4), (some true), (some true), (some (-41/100)), (some (-7/100)), (some (3/64)), (some (5/196)), (some (3177083333333333/10000000000000000)), (some [("constipation", (20833/1000000)), ("headache", (1/32)), ("nausea", (1/32))]), (some (1/50)), true, (some (20)), none, (some (26)), (some (51/100)), "insulin peglispro+oral antihyperglycemic medications", "insulin glargine+oral antihyperglycemic medications"⟩, armIntake⟩,
    none⟩

/-- NCT01895309: SB4 (proposed biosimilar to etanercept). -/
def arm371 : Arm :=
  ⟨371, 1895309, ⟨⟨"NCT01895309|SB4 (proposed biosimilar to etanercept)", "ra_acr20", (-12/5), none, none, none, none, (some (18/299)), (some (5/99)), (some (5852842809364549/10000000000000000)), (some [("constipation", (209/62500)), ("diarrhoea", (8361/500000)), ("dizziness", (6689/1000000)), ("fatigue", (6689/1000000)), ("headache", (21739/500000)), ("nausea", (6689/500000)), ("rash", (20067/1000000)), ("vomiting", (0))]), (some (0)), true, (some (18)), (some (75)), (some (24)), none, "sb4", "enbrel"⟩, armIntake⟩,
    none⟩

/-- NCT01905657: Pembrolizumab 10 mg/kg. -/
def arm372 : Arm :=
  ⟨372, 1905657, ⟨⟨"NCT01905657|Pembrolizumab 10 mg/kg", "nsclc_pfs", (11/10), (some true), (some true), (some (9/20)), (some (39/50)), (some (2/7)), (some (1/8)), (some (7142857142857143/10000000000000000)), (some [("constipation", (142857/1000000)), ("diarrhoea", (142857/1000000)), ("dizziness", (142857/1000000)), ("fatigue", (142857/1000000)), ("headache", (142857/1000000)), ("nausea", (0)), ("rash", (142857/1000000)), ("vomiting", (142857/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (91/10)), "pembrolizumab", "docetaxel"⟩, armIntake⟩,
    some ⟨⟨"NCT01905657|Pembrolizumab 10 mg/kg", "nsclc_pfs", (11/10), (some true), (some true), (some (9/20)), (some (39/50)), (some (19/49)), (some (107/309)), (some (274234693877551/312500000000000)), (some [("constipation", (166181/1000000)), ("diarrhoea", (9293/62500)), ("dizziness", (69971/1000000)), ("fatigue", (3207/12500)), ("headache", (102041/1000000)), ("nausea", (218659/1000000)), ("rash", (43003/250000)), ("vomiting", (69971/500000))]), (some (1/20)), true, (some (18)), none, none, (some (91/10)), "pembrolizumab", "docetaxel"⟩, fixedIntake⟩⟩

/-- NCT01905657: Pembrolizumab 2 mg/kg. -/
def arm373 : Arm :=
  ⟨373, 1905657, ⟨⟨"NCT01905657|Pembrolizumab 2 mg/kg", "nsclc_pfs", (11/10), (some true), (some true), (some (43/100)), (some (77/100)), (some (5/14)), (some (1/8)), (some (6428571428571429/10000000000000000)), (some [("constipation", (71429/1000000)), ("diarrhoea", (71429/1000000)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (1/20)), true, (some (18)), none, none, (some (67/10)), "pembrolizumab", "docetaxel"⟩, armIntake⟩,
    some ⟨⟨"NCT01905657|Pembrolizumab 2 mg/kg", "nsclc_pfs", (11/10), (some true), (some true), (some (43/100)), (some (77/100)), (some (124/339)), (some (107/309)), (some (9203539823008849/10000000000000000)), (some [("constipation", (174041/1000000)), ("diarrhoea", (182891/1000000)), ("dizziness", (5531/62500)), ("fatigue", (60177/200000)), ("headache", (61947/500000)), ("nausea", (256637/1000000)), ("rash", (141593/1000000)), ("vomiting", (75221/500000))]), (some (1/20)), true, (some (18)), none, none, (some (67/10)), "pembrolizumab", "docetaxel"⟩, fixedIntake⟩⟩

/-- NCT01936181: SB2 (proposed biosimilar to inflixmab). -/
def arm374 : Arm :=
  ⟨374, 1936181, ⟨⟨"NCT01936181|SB2 (proposed biosimilar to inflixmab)", "ra_acr20", (-19/10), none, none, none, none, (some (18/145)), (some (38/293)), (some (6931034482758621/10000000000000000)), (some [("constipation", (6897/1000000)), ("diarrhoea", (431/125000)), ("dizziness", (2069/200000)), ("fatigue", (13793/1000000)), ("headache", (13793/250000)), ("nausea", (2069/100000)), ("rash", (12069/500000)), ("vomiting", (6897/1000000))]), (some (0)), true, (some (18)), (some (75)), (some (30)), none, "sb2", "remicade"⟩, armIntake⟩,
    none⟩

/-- NCT01945775: talazoparib. -/
def arm375 : Arm :=
  ⟨375, 1945775, ⟨⟨"NCT01945775|talazoparib", "breast_pfs", (3), (some true), (some true), (some (413/1000)), (some (711/1000)), (some (103/286)), (some (13/42)), (some (493006993006993/500000000000000)), (some [("constipation", (230769/1000000)), ("diarrhoea", (118881/500000)), ("dizziness", (89161/500000)), ("fatigue", (256993/500000)), ("headache", (20979/62500)), ("nausea", (496503/1000000)), ("rash", (101399/1000000)), ("vomiting", (258741/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-1/5)), "talazoparib", "physician's-choice"⟩, armIntake⟩,
    none⟩

/-- NCT01986855: Ertugliflozin (15 mg). -/
def arm376 : Arm :=
  ⟨376, 1986855, ⟨⟨"NCT01986855|Ertugliflozin (15 mg)", "t2d_hba1c", (3/20), (some false), (some false), (some (-7/20)), (some (3/50)), (some (6/31)), (some (12/77)), (some (2/5)), (some [("diarrhoea", (12903/500000)), ("dizziness", (12903/1000000))]), (some (1/20)), false, (some (25)), none, (some (26)), (some (37/20)), "ertugliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01986855: Ertugliflozin (5 mg). -/
def arm377 : Arm :=
  ⟨377, 1986855, ⟨⟨"NCT01986855|Ertugliflozin (5 mg)", "t2d_hba1c", (3/100), (some false), (some false), (some (-23/100)), (some (9/50)), (some (13/79)), (some (12/77)), (some (5189873417721519/10000000000000000)), (some [("diarrhoea", (63291/1000000)), ("dizziness", (28481/500000))]), (some (1/20)), false, (some (25)), none, (some (26)), (some (177/100)), "ertugliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01997333: Drug: CDX-011. -/
def arm378 : Arm :=
  ⟨378, 1997333, ⟨⟨"NCT01997333|Drug: CDX-011", "breast_pfs", (1/10), none, none, none, none, (some (1/3)), (some (19/92)), (some (619131455399061/625000000000000)), (some [("constipation", (57277/200000)), ("diarrhoea", (32277/125000)), ("dizziness", (44601/500000)), ("fatigue", (237089/500000)), ("headache", (183099/1000000)), ("nausea", (42723/100000)), ("rash", (2723/20000)), ("vomiting", (107981/500000))]), (some (1/20)), true, (some (18)), none, (some (9)), (some (1/5)), "cdx-011", "capecitabine"⟩, armIntake⟩,
    none⟩

/-- NCT01999218: Ertugliflozin 15 mg. -/
def arm379 : Arm :=
  ⟨379, 1999218, ⟨⟨"NCT01999218|Ertugliflozin 15 mg", "t2d_hba1c", (-1/10), (some false), (some false), (some (-1/50)), (some (11/50)), (some (32/435)), (some (2/29)), (some (11954022988505747/50000000000000000)), (some [("diarrhoea", (13793/500000)), ("headache", (21839/500000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (429/100)), "ertugliflozin+metformin+sitagliptin", "glimerpiride+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01999218: Ertugliflozin 5 mg. -/
def arm380 : Arm :=
  ⟨380, 1999218, ⟨⟨"NCT01999218|Ertugliflozin 5 mg", "t2d_hba1c", (-9/50), (some false), (some true), (some (3/50)), (some (3/10)), (some (41/445)), (some (2/29)), (some (4943820224719101/20000000000000000)), (some [("diarrhoea", (29213/1000000)), ("headache", (2809/50000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (387/100)), "ertugliflozin+metformin+sitagliptin", "glimerpiride+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02000531: Erlotinib-Chemotherapy. -/
def arm381 : Arm :=
  ⟨381, 2000531, ⟨⟨"NCT02000531|Erlotinib-Chemotherapy", "nsclc_pfs", (29/10), (some false), (some false), (some (61/100)), (some (131/50)), (some (0)), (some (1/24)), (some (3333333333333333/5000000000000000)), (some [("diarrhoea", (47619/1000000)), ("dizziness", (47619/1000000)), ("nausea", (142857/500000)), ("rash", (0)), ("vomiting", (142857/1000000))]), (some (1/20)), true, (some (18)), none, (some (7827/50)), none, "chemotherapy+erlotinib", "chemotherapy+erlotinib"⟩, armIntake⟩,
    none⟩

/-- NCT02000622: Olaparib. -/
def arm382 : Arm :=
  ⟨382, 2000622, ⟨⟨"NCT02000622|Olaparib", "breast_pfs", (14/5), (some true), (some true), (some (43/100)), (some (4/5)), (some (37/205)), (some (15/91)), (some (9560975609756097/10000000000000000)), (some [("constipation", (126829/1000000)), ("diarrhoea", (102439/500000)), ("dizziness", (17561/200000)), ("fatigue", (297561/1000000)), ("headache", (1/5)), ("nausea", (72561/125000)), ("vomiting", (321951/1000000))]), (some (1/20)), true, (some (18)), (some (99)), none, (some (-3/10)), "olaparib", "physician's choice chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT02002221: Vildagliptin (LAF237). -/
def arm383 : Arm :=
  ⟨383, 2002221, ⟨⟨"NCT02002221|Vildagliptin (LAF237)", "t2d_hba1c", (9/10), (some true), (some true), (some (-27/25)), (some (-73/100)), (some (1/39)), (some (1/78)), (some (5641025641025641/20000000000000000)), (some []), (some (1/20)), false, (some (20)), (some (74)), (some (12)), none, "insulin+metformin+vildagliptin", "insulin+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02014363: ETS6103 (high dose). -/
def arm384 : Arm :=
  ⟨384, 2014363, ⟨⟨"NCT02014363|ETS6103 (high dose)", "mdd_scale", (-26843/5000), none, none, none, none, (some (1/54)), (some (1/55)), (some (9259259259259259/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (13889/250000)), ("dizziness", (92593/1000000)), ("fatigue", (12963/100000)), ("headache", (92593/1000000)), ("nausea", (92593/1000000)), ("rash", (92593/1000000)), ("vomiting", (111111/1000000))]), (some (1/100)), true, (some (18)), (some (65)), (some (8)), none, "ets6103", "amitriptyline"⟩, armIntake⟩,
    none⟩

/-- NCT02014363: ETS6103 (low dose). -/
def arm385 : Arm :=
  ⟨385, 2014363, ⟨⟨"NCT02014363|ETS6103 (low dose)", "mdd_scale", (-26183/5000), none, none, none, none, (some (1/55)), (some (1/55)), (some (7818181818181819/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (9091/500000)), ("dizziness", (9091/250000)), ("fatigue", (10909/200000)), ("headache", (109091/1000000)), ("nausea", (109091/1000000)), ("rash", (9091/500000)), ("vomiting", (10909/200000))]), (some (1/100)), true, (some (18)), (some (65)), (some (8)), none, "ets6103", "amitriptyline"⟩, armIntake⟩,
    none⟩

/-- NCT02025907: Canagliflozin (JNJ-28431754). -/
def arm386 : Arm :=
  ⟨386, 2025907, ⟨⟨"NCT02025907|Canagliflozin (JNJ-28431754)", "t2d_hba1c", (9/10), none, none, none, none, (some (1/54)), (some (1/54)), (some (8333333333333333/50000000000000000)), (some []), (some (1/50)), false, (some (18)), (some (75)), (some (26)), none, "canagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT02036515: Ertugliflozin 15 mg. -/
def arm387 : Arm :=
  ⟨387, 2036515, ⟨⟨"NCT02036515|Ertugliflozin 15 mg", "t2d_hba1c", (77/100), (some true), (some true), (some (-19/20)), (some (-29/50)), (some (1/51)), (some (8/153)), (some (11764705882352941/100000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (26)), (some (43/25)), "ertugliflozin+glimepiride+insulin+metformin+sitagliptin", "glimepiride+insulin+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02036515: Ertugliflozin 5 mg. -/
def arm388 : Arm :=
  ⟨388, 2036515, ⟨⟨"NCT02036515|Ertugliflozin 5 mg", "t2d_hba1c", (69/100), (some true), (some true), (some (-87/100)), (some (-1/2)), (some (1/12)), (some (8/153)), (some (3076923076923077/20000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (26)), (some (203/100)), "ertugliflozin+glimepiride+insulin+metformin+sitagliptin", "glimepiride+insulin+metformin+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02045446: Stereotactic Body Radiation Therapy. -/
def arm389 : Arm :=
  ⟨389, 2045446, ⟨⟨"NCT02045446|Stereotactic Body Radiation Therapy", "nsclc_pfs", (31/5), (some true), (some true), (some (113/1000)), (some (163/200)), (some (4/7)), (some (2/5)), (some (1)), (some [("constipation", (428571/1000000)), ("diarrhoea", (142857/1000000)), ("dizziness", (357143/1000000)), ("fatigue", (571429/1000000)), ("headache", (142857/1000000)), ("nausea", (642857/1000000)), ("rash", (71429/1000000)), ("vomiting", (142857/500000))]), (some (0)), true, (some (18)), (some (99)), (some (2609/10)), none, "maintenance chemotherapy+stereotactic body radiation therapy", "maintenance chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT02046564: ASC-01. -/
def arm390 : Arm :=
  ⟨390, 2046564, ⟨⟨"NCT02046564|ASC-01", "mdd_scale", (2), none, none, none, none, (some (0)), (some (2/203)), (some (3062200956937799/5000000000000000)), (some [("constipation", (23923/1000000)), ("diarrhoea", (9569/1000000)), ("dizziness", (47847/1000000)), ("headache", (19139/500000)), ("nausea", (21531/500000)), ("vomiting", (23923/1000000))]), (some (1/50)), false, (some (20)), (some (64)), (some (8)), (some (6/5)), "asc-01", ""⟩, armIntake⟩,
    none⟩

/-- NCT02049814: Metformin + Voglibose 0.2 mg. -/
def arm391 : Arm :=
  ⟨391, 2049814, ⟨⟨"NCT02049814|Metformin + Voglibose 0.2 mg", "t2d_hba1c", (-2353/10000), none, none, none, none, (some (3/248)), (some (1/49)), (some (1532258064516129/10000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (75)), (some (12)), (some (-1571/10000)), "metformin+voglibose", "acarbose+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02066389: Upadacitinib 12 mg BID. -/
def arm392 : Arm :=
  ⟨392, 2066389, ⟨⟨"NCT02066389|Upadacitinib 12 mg BID", "ra_acr20", (158/5), none, none, none, none, (some (1/50)), (some (0)), (some (17/50)), (some [("diarrhoea", (3/50)), ("headache", (3/50))]), (some (1/20)), false, (some (18)), (some (100)), (some (12)), (some (152/5)), "upadacitinib", ""⟩, armIntake⟩,
    none⟩

/-- NCT02066389: Upadacitinib 18 mg BID. -/
def arm393 : Arm :=
  ⟨393, 2066389, ⟨⟨"NCT02066389|Upadacitinib 18 mg BID", "ra_acr20", (133/5), none, none, none, none, (some (3/50)), (some (0)), (some (3/25)), (some [("diarrhoea", (1/50)), ("headache", (0))]), (some (1/20)), false, (some (18)), (some (100)), (some (12)), (some (251/10)), "upadacitinib", ""⟩, armIntake⟩,
    none⟩

/-- NCT02066389: Upadacitinib 24 mg QD. -/
def arm394 : Arm :=
  ⟨394, 2066389, ⟨⟨"NCT02066389|Upadacitinib 24 mg QD", "ra_acr20", (158/5), none, none, none, none, (some (2/49)), (some (0)), (some (12244897959183673/100000000000000000)), (some [("diarrhoea", (2551/125000)), ("headache", (2551/125000))]), (some (1/20)), false, (some (18)), (some (100)), (some (12)), (some (121/5)), "upadacitinib", ""⟩, armIntake⟩,
    none⟩

/-- NCT02066389: Upadacitinib 3 mg BID. -/
def arm395 : Arm :=
  ⟨395, 2066389, ⟨⟨"NCT02066389|Upadacitinib 3 mg BID", "ra_acr20", (73/5), none, none, none, none, (some (0)), (some (0)), (some (1/10)), (some [("diarrhoea", (0)), ("headache", (1/25))]), (some (1/20)), false, (some (18)), (some (100)), (some (12)), (some (20)), "upadacitinib", ""⟩, armIntake⟩,
    none⟩

/-- NCT02066389: Upadacitinib 6 mg BID. -/
def arm396 : Arm :=
  ⟨396, 2066389, ⟨⟨"NCT02066389|Upadacitinib 6 mg BID", "ra_acr20", (47/2), none, none, none, none, (some (1/25)), (some (0)), (some (7/50)), (some [("diarrhoea", (1/50)), ("headache", (1/50))]), (some (1/20)), false, (some (18)), (some (100)), (some (12)), (some (147/5)), "upadacitinib", ""⟩, armIntake⟩,
    none⟩

/-- NCT02068443: Alogliptin + Metformin Hydrochloride QD. -/
def arm397 : Arm :=
  ⟨397, 2068443, ⟨⟨"NCT02068443|Alogliptin + Metformin Hydrochloride QD", "t2d_hba1c", (13/20), (some true), (some true), (some (-821/1000)), (some (-12/25)), (some (3/152)), (some (1/71)), (some (16447368421052633/100000000000000000)), (some []), (some (1/20)), true, (some (20)), (some (74)), none, none, "alogliptin+metformin hydrochloride", "alogliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02081599: Teneli (Teneligliptin) /Teneli + insulin. -/
def arm398 : Arm :=
  ⟨398, 2081599, ⟨⟨"NCT02081599|Teneli (Teneligliptin) /Teneli + insulin", "t2d_hba1c", (4/5), none, none, none, none, (some (5/77)), (some (5/63)), (some (1461038961038961/2500000000000000)), (some [("constipation", (12987/125000))]), (some (1/20)), false, (some (20)), none, (some (16)), none, "insulin+teneli", "insulin+teneli"⟩, armIntake⟩,
    some ⟨⟨"NCT02081599|Teneli (Teneligliptin) /Teneli + insulin", "t2d_hba1c", (4/5), none, none, none, none, (some (1/77)), (some (2/71)), (some (9090909090909091/50000000000000000)), (some [("constipation", (38961/1000000))]), (some (1/20)), false, (some (20)), none, (some (16)), none, "insulin+teneli", "insulin+teneli"⟩, fixedIntake⟩⟩

/-- NCT02099110: Ertugliflozin 15 mg. -/
def arm399 : Arm :=
  ⟨399, 2099110, ⟨⟨"NCT02099110|Ertugliflozin 15 mg", "t2d_hba1c", (3/100), none, none, none, none, (some (5/248)), (some (8/247)), (some (4334677419354839/25000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (307/100)), "ertugliflozin+glimepiride rescue medication+insulin glargine rescue medication+metformin >=", "glimepiride rescue medication+insulin glargine rescue medication+metformin >=+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02099110: Ertugliflozin 15 mg + sitagliptin 100 mg. -/
def arm400 : Arm :=
  ⟨400, 2099110, ⟨⟨"NCT02099110|Ertugliflozin 15 mg + sitagliptin 100 mg", "t2d_hba1c", (47/100), (some true), (some true), (some (-63/100)), (some (-3/10)), (some (3/61)), (some (8/247)), (some (194672131147541/1250000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (227/100)), "ertugliflozin+glimepiride rescue medication+insulin glargine rescue medication+metformin >=+sitagliptin", "glimepiride rescue medication+insulin glargine rescue medication+metformin >=+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02099110: Ertugliflozin 5 mg. -/
def arm401 : Arm :=
  ⟨401, 2099110, ⟨⟨"NCT02099110|Ertugliflozin 5 mg", "t2d_hba1c", (-3/100), none, none, none, none, (some (6/125)), (some (8/247)), (some (18/125)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (101/50)), "ertugliflozin+glimepiride rescue medication+insulin glargine rescue medication+metformin >=", "glimepiride rescue medication+insulin glargine rescue medication+metformin >=+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02099110: Ertugliflozin 5 mg + sitagliptin 100 mg. -/
def arm402 : Arm :=
  ⟨402, 2099110, ⟨⟨"NCT02099110|Ertugliflozin 5 mg + sitagliptin 100 mg", "t2d_hba1c", (11/25), (some true), (some true), (some (-3/5)), (some (-27/100)), (some (1/27)), (some (8/247)), (some (2551440329218107/20000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (37/20)), "ertugliflozin+glimepiride rescue medication+insulin glargine rescue medication+metformin >=+sitagliptin", "glimepiride rescue medication+insulin glargine rescue medication+metformin >=+sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02119819: 10 mg LY2944876. -/
def arm403 : Arm :=
  ⟨403, 2119819, ⟨⟨"NCT02119819|10 mg LY2944876", "t2d_hba1c", (39/50), none, none, none, none, (some (0)), (some (2/71)), (some (5151515151515151/10000000000000000)), (some [("constipation", (9091/200000)), ("diarrhoea", (106061/1000000)), ("dizziness", (30303/500000)), ("headache", (37879/500000)), ("nausea", (166667/1000000)), ("vomiting", (30303/250000))]), (some (1/20)), false, (some (18)), (some (80)), (some (12)), none, "ly2944876+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02119819: 15 mg LY2944876. -/
def arm404 : Arm :=
  ⟨404, 2119819, ⟨⟨"NCT02119819|15 mg LY2944876", "t2d_hba1c", (4/5), none, none, none, none, (some (2/71)), (some (2/71)), (some (1323943661971831/2000000000000000)), (some [("constipation", (28169/500000)), ("diarrhoea", (52817/250000)), ("dizziness", (28169/1000000)), ("headache", (126761/1000000)), ("nausea", (11831/40000)), ("vomiting", (84507/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (12)), none, "ly2944876+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02119819: 30 mg LY2944876. -/
def arm405 : Arm :=
  ⟨405, 2119819, ⟨⟨"NCT02119819|30 mg LY2944876", "t2d_hba1c", (23/20), none, none, none, none, (some (2/73)), (some (2/71)), (some (2671232876712329/5000000000000000)), (some [("constipation", (10959/200000)), ("diarrhoea", (89041/500000)), ("dizziness", (13699/1000000)), ("headache", (68493/1000000)), ("nausea", (273973/1000000)), ("vomiting", (68493/500000))]), (some (1/20)), false, (some (18)), (some (80)), (some (12)), none, "ly2944876+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02119819: 50 mg LY2944876. -/
def arm406 : Arm :=
  ⟨406, 2119819, ⟨⟨"NCT02119819|50 mg LY2944876", "t2d_hba1c", (26/25), none, none, none, none, (some (3/70)), (some (2/71)), (some (6571428571428571/10000000000000000)), (some [("constipation", (71429/1000000)), ("diarrhoea", (171429/1000000)), ("dizziness", (28571/1000000)), ("headache", (42857/500000)), ("nausea", (457143/1000000)), ("vomiting", (157143/500000))]), (some (1/20)), false, (some (18)), (some (80)), (some (12)), none, "ly2944876+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02119819: Exenatide extended-release. -/
def arm407 : Arm :=
  ⟨407, 2119819, ⟨⟨"NCT02119819|Exenatide extended-release", "t2d_hba1c", (113/100), none, none, none, none, (some (1/23)), (some (2/71)), (some (2753623188405797/5000000000000000)), (some [("constipation", (14493/500000)), ("diarrhoea", (26087/100000)), ("dizziness", (14493/1000000)), ("headache", (26087/200000)), ("nausea", (246377/1000000)), ("vomiting", (86957/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (12)), none, "exenatide extended-release+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02125461: MEDI4736. -/
def arm408 : Arm :=
  ⟨408, 2125461, ⟨⟨"NCT02125461|MEDI4736", "nsclc_pfs", (56/5), (some true), (some true), (some (21/50)), (some (13/20)), (some (138/475)), (some (3/13)), (some (2294736842105263/2500000000000000)), (some [("constipation", (3/25)), ("diarrhoea", (91579/500000)), ("dizziness", (34737/500000)), ("fatigue", (6/25)), ("headache", (54737/500000)), ("nausea", (71579/500000)), ("rash", (128421/1000000)), ("vomiting", (75789/1000000))]), (some (1/20)), false, (some (18)), (some (130)), none, none, "medi4736", ""⟩, armIntake⟩,
    none⟩

/-- NCT02128932: Semaglutide 1.0 mg/week. -/
def arm409 : Arm :=
  ⟨409, 2128932, ⟨⟨"NCT02128932|Semaglutide 1.0 mg/week", "t2d_hba1c", (81/100), (some true), (some true), (some (-24/25)), (some (-67/100)), (some (17/360)), (some (1/20)), (some (5333333333333333/10000000000000000)), (some [("diarrhoea", (191667/1000000)), ("headache", (63889/1000000)), ("nausea", (111111/500000)), ("vomiting", (51389/500000))]), (some (1/20)), true, (some (18)), none, (some (30)), (some (158/25)), "semaglutide", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT02133001: Esketamine. -/
def arm410 : Arm :=
  ⟨410, 2133001, ⟨⟨"NCT02133001|Esketamine", "mdd_scale", (43/10), none, none, none, none, (some (1/27)), (some (5/22)), (some (2037037037037037/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (37037/1000000)), ("dizziness", (37037/1000000)), ("fatigue", (0)), ("headache", (37037/500000)), ("nausea", (0)), ("rash", (0)), ("vomiting", (37037/1000000))]), (some (1/20)), false, (some (18)), (some (64)), (some (142857/1000000)), none, "esketamine", ""⟩, armIntake⟩,
    some ⟨⟨"NCT02133001|Esketamine", "mdd_scale", (43/10), none, none, none, none, (some (4/35)), (some (0)), (some (8571428571428571/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (42857/500000)), ("dizziness", (342857/1000000)), ("fatigue", (57143/1000000)), ("headache", (157143/500000)), ("nausea", (371429/1000000)), ("rash", (28571/1000000)), ("vomiting", (1/5))]), (some (1/20)), false, (some (18)), (some (64)), (some (142857/1000000)), none, "esketamine", ""⟩, fixedIntake⟩⟩

/-- NCT02137226: BI 695501. -/
def arm411 : Arm :=
  ⟨411, 2137226, ⟨⟨"NCT02137226|BI 695501", "ra_acr20", (59/10), none, none, none, none, (some (1/18)), (some (17/174)), (some (10802469135802469/100000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (80)), (some (12)), none, "bi 695501", "us-licensed humira\u00ae"⟩, armIntake⟩,
    none⟩

/-- NCT02141997: ABT-122 120 mg EOW. -/
def arm412 : Arm :=
  ⟨412, 2141997, ⟨⟨"NCT02141997|ABT-122 120 mg EOW", "ra_acr20", (18/5), none, none, none, none, (some (0)), (some (0)), (some (9821428571428571/50000000000000000)), (some [("diarrhoea", (0)), ("fatigue", (0)), ("headache", (17857/500000)), ("nausea", (0))]), (some (3/100)), true, (some (18)), (some (99)), (some (12)), (some (-18/5)), "abt-122", "adalimumab"⟩, armIntake⟩,
    none⟩

/-- NCT02141997: ABT-122 120 mg EW. -/
def arm413 : Arm :=
  ⟨413, 2141997, ⟨⟨"NCT02141997|ABT-122 120 mg EW", "ra_acr20", (43/5), none, none, none, none, (some (2/55)), (some (0)), (some (9090909090909091/50000000000000000)), (some [("diarrhoea", (9091/500000)), ("fatigue", (0)), ("headache", (9091/500000)), ("nausea", (0))]), (some (3/100)), true, (some (18)), (some (99)), (some (12)), (some (-37/10)), "abt-122", "adalimumab"⟩, armIntake⟩,
    none⟩

/-- NCT02141997: ABT-122 60 mg EOW. -/
def arm414 : Arm :=
  ⟨414, 2141997, ⟨⟨"NCT02141997|ABT-122 60 mg EOW", "ra_acr20", (-77/10), none, none, none, none, (some (2/55)), (some (0)), (some (1/5)), (some [("diarrhoea", (10909/200000)), ("fatigue", (9091/250000)), ("headache", (10909/200000)), ("nausea", (0))]), (some (3/100)), true, (some (18)), (some (99)), (some (12)), (some (-173/10)), "abt-122", "adalimumab"⟩, armIntake⟩,
    none⟩

/-- NCT02151851: Certolizumab Pegol + Methotrexate. -/
def arm415 : Arm :=
  ⟨415, 2151851, ⟨⟨"NCT02151851|Certolizumab Pegol + Methotrexate", "ra_acr20", (309/10), (some true), (some true), (some (1191/500)), (some (3191/500)), (some (5/79)), (some (3/113)), (some (41139240506329117/100000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), (some (147/5)), "certolizumab pegol+methotrexate", "methotrexate"⟩, armIntake⟩,
    none⟩

/-- NCT02158546: ALKS 5461. -/
def arm416 : Arm :=
  ⟨416, 2158546, ⟨⟨"NCT02158546|ALKS 5461", "mdd_scale", (1/5), (some false), (some false), (some (-21/10)), (some (8/5)), (some (0)), (some (0)), (some (7333333333333333/10000000000000000)), (some [("constipation", (1/5)), ("diarrhoea", (66667/1000000)), ("dizziness", (133333/1000000)), ("fatigue", (66667/1000000)), ("headache", (266667/1000000)), ("nausea", (266667/1000000)), ("vomiting", (66667/1000000))]), (some (1/50)), false, (some (18)), (some (70)), (some (6)), none, "alks 5461", ""⟩, armIntake⟩,
    some ⟨⟨"NCT02158546|ALKS 5461", "mdd_scale", (1/5), (some false), (some false), (some (-21/10)), (some (8/5)), (some (0)), (some (1/148)), (some (663265306122449/2500000000000000)), (some [("constipation", (2551/125000)), ("diarrhoea", (6803/1000000)), ("dizziness", (6803/1000000)), ("fatigue", (27211/1000000)), ("headache", (2551/62500)), ("nausea", (17687/200000)), ("vomiting", (27211/1000000))]), (some (1/50)), false, (some (18)), (some (70)), (some (6)), none, "alks 5461", ""⟩, fixedIntake⟩⟩

/-- NCT02167139: SB5 (proposed biosimilar to adalimumab). -/
def arm417 : Arm :=
  ⟨417, 2167139, ⟨⟨"NCT02167139|SB5 (proposed biosimilar to adalimumab)", "ra_acr20", (1/5), none, none, none, none, (some (9/268)), (some (16/273)), (some (408115671641791/3125000000000000)), (some [("headache", (8209/200000))]), (some (1/20)), true, (some (18)), (some (75)), (some (24)), none, "sb5", "humira+sb5"⟩, armIntake⟩,
    none⟩

/-- NCT02172040: Amlodipine+Celecoxib. -/
def arm418 : Arm :=
  ⟨418, 2172040, ⟨⟨"NCT02172040|Amlodipine+Celecoxib", "htn_sbp", (101/10), none, none, none, none, (some (0)), (some (0)), (some (3469387755102041/10000000000000000)), (some [("diarrhoea", (2551/62500)), ("headache", (81633/1000000))]), (some (1/20)), false, (some (40)), (some (75)), (some (2)), (some (33/5)), "over-encapsulated", "over-encapsulated"⟩, armIntake⟩,
    none⟩

/-- NCT02182830: Empagliflozin. -/
def arm419 : Arm :=
  ⟨419, 2182830, ⟨⟨"NCT02182830|Empagliflozin", "t2d_hba1c", (39/50), (some true), (some true), (some (-59/50)), (some (-19/50)), (some (3/82)), (some (1/20)), (some (3/20)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), (some (123/100)), "empagliflozin high dose+empagliflozin low dose", ""⟩, armIntake⟩,
    none⟩

/-- NCT02194465: 13 mg LY2623091. -/
def arm420 : Arm :=
  ⟨420, 2194465, ⟨⟨"NCT02194465|13 mg LY2623091", "htn_sbp", (141/10), none, none, none, none, (some (2/51)), (some (0)), (some (4117647058823529/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (2451/125000)), ("dizziness", (2451/62500)), ("fatigue", (0)), ("headache", (2451/62500)), ("nausea", (0)), ("rash", (2451/125000)), ("vomiting", (0))]), (some (1/100)), false, (some (18)), (some (80)), (some (4)), (some (53/10)), "ly2623091", ""⟩, armIntake⟩,
    none⟩

/-- NCT02194465: 13 mg LY2623091 + 20 mg tadalafil. -/
def arm421 : Arm :=
  ⟨421, 2194465, ⟨⟨"NCT02194465|13 mg LY2623091 + 20 mg tadalafil", "htn_sbp", (113/10), none, none, none, none, (some (1/51)), (some (0)), (some (3333333333333333/5000000000000000)), (some [("constipation", (2451/125000)), ("diarrhoea", (7353/125000)), ("dizziness", (78431/1000000)), ("fatigue", (2451/62500)), ("headache", (98039/500000)), ("nausea", (7353/125000)), ("rash", (0)), ("vomiting", (7353/125000))]), (some (1/100)), false, (some (18)), (some (80)), (some (4)), (some (73/10)), "ly2623091+tadalafil", ""⟩, armIntake⟩,
    none⟩

/-- NCT02194465: 20 mg tadalafil. -/
def arm422 : Arm :=
  ⟨422, 2194465, ⟨⟨"NCT02194465|20 mg tadalafil", "htn_sbp", (33/5), none, none, none, none, (some (0)), (some (0)), (some (14/25)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (1/25)), ("fatigue", (0)), ("headache", (3/25)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (1/100)), false, (some (18)), (some (80)), (some (4)), (some (71/10)), "tadalafil", ""⟩, armIntake⟩,
    none⟩

/-- NCT02194465: 24.5 mg LY2623091. -/
def arm423 : Arm :=
  ⟨423, 2194465, ⟨⟨"NCT02194465|24.5 mg LY2623091", "htn_sbp", (69/5), none, none, none, none, (some (0)), (some (0)), (some (1836734693877551/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (2551/125000)), ("fatigue", (2551/125000)), ("headache", (2551/125000)), ("nausea", (2551/62500)), ("rash", (0)), ("vomiting", (0))]), (some (1/100)), false, (some (18)), (some (80)), (some (4)), (some (38/5)), "ly2623091", ""⟩, armIntake⟩,
    none⟩

/-- NCT02196506: Brexpiprazole + ADT. -/
def arm424 : Arm :=
  ⟨424, 2196506, ⟨⟨"NCT02196506|Brexpiprazole + ADT", "mdd_scale", (233/100), (some true), (some true), (some (-397/100)), (some (-31/50)), (some (1/192)), (some (0)), (some (2552083333333333/10000000000000000)), (some [("headache", (18229/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (14)), none, "brexpiprazole +adt", ""⟩, armIntake⟩,
    none⟩

/-- NCT02203916: Azilsartan Medoxomil 40 mg. -/
def arm425 : Arm :=
  ⟨425, 2203916, ⟨⟨"NCT02203916|Azilsartan Medoxomil 40 mg", "htn_sbp", (13317/1000), (some true), (some true), (some (-9069/500)), (some (-8497/1000)), (some (0)), (some (0)), (some (6060606060606061/100000000000000000)), (some [("dizziness", (22727/1000000)), ("headache", (22727/1000000))]), (some (3/100)), false, (some (19)), none, (some (6)), (some (81/10)), "azilsartan medoxomil", ""⟩, armIntake⟩,
    none⟩

/-- NCT02203916: Azilsartan Medoxomil 80 mg. -/
def arm426 : Arm :=
  ⟨426, 2203916, ⟨⟨"NCT02203916|Azilsartan Medoxomil 80 mg", "htn_sbp", (2991/200), (some true), (some true), (some (-1977/100)), (some (-10141/1000)), (some (1/65)), (some (0)), (some (1076923076923077/10000000000000000)), (some [("dizziness", (26923/500000)), ("headache", (3077/200000))]), (some (3/100)), false, (some (19)), none, (some (6)), (some (9)), "azilsartan medoxomil", ""⟩, armIntake⟩,
    none⟩

/-- NCT02220920: Canagliflozin (TA-7284) ＋insulin. -/
def arm427 : Arm :=
  ⟨427, 2220920, ⟨⟨"NCT02220920|Canagliflozin (TA-7284) \uff0binsulin", "t2d_hba1c", (11/10), (some true), (some true), (some (-133/100)), (some (-87/100)), (some (1/25)), (some (1/71)), (some (13/25)), (some []), (some (1/20)), false, (some (20)), none, (some (16)), none, "canagliflozin+insulin", "insulin"⟩, armIntake⟩,
    none⟩

/-- NCT02227875: Mylan's insulin Glargine. -/
def arm428 : Arm :=
  ⟨428, 2227875, ⟨⟨"NCT02227875|Mylan's insulin Glargine", "t2d_hba1c", (-3/50), (some false), (some false), (some (-49/500)), (some (109/500)), (some (2/69)), (some (3/94)), (some (6413043478260869/10000000000000000)), (some [("constipation", (1087/100000)), ("diarrhoea", (14493/1000000)), ("dizziness", (14493/1000000)), ("fatigue", (14493/1000000)), ("headache", (14493/500000)), ("nausea", (21739/1000000)), ("rash", (3623/500000)), ("vomiting", (4529/250000))]), (some (1/100)), true, (some (18)), (some (65)), (some (24)), none, "mylan's insulin glargine", "lantus\u00ae"⟩, armIntake⟩,
    none⟩

/-- NCT02252965: Metformin XR. -/
def arm429 : Arm :=
  ⟨429, 2252965, ⟨⟨"NCT02252965|Metformin XR", "t2d_hba1c", (-3/100), (some false), (some false), (some (-1/10)), (some (17/100)), (some (1/132)), (some (0)), (some (5151515151515151/10000000000000000)), (some [("constipation", (18939/1000000)), ("diarrhoea", (1/8)), ("dizziness", (41667/1000000)), ("fatigue", (0)), ("headache", (947/62500)), ("nausea", (9091/200000)), ("vomiting", (18939/1000000))]), (some (0)), true, (some (18)), (some (79)), (some (16)), none, "metformin xr", "metformin ir"⟩, armIntake⟩,
    some ⟨⟨"NCT02252965|Metformin XR", "t2d_hba1c", (-3/100), (some false), (some false), (some (-1/10)), (some (17/100)), (some (1/132)), (some (2/83)), (some (5151515151515151/10000000000000000)), (some [("constipation", (18939/1000000)), ("diarrhoea", (1/8)), ("dizziness", (41667/1000000)), ("fatigue", (0)), ("headache", (947/62500)), ("nausea", (9091/200000)), ("vomiting", (18939/1000000))]), (some (0)), true, (some (18)), (some (79)), (some (16)), none, "metformin xr", "metformin ir"⟩, fixedIntake⟩⟩

/-- NCT02265705: Baricitinib. -/
def arm430 : Arm :=
  ⟨430, 2265705, ⟨⟨"NCT02265705|Baricitinib", "ra_acr20", (303/10), (some true), (some true), (some (5/2)), (some (69/10)), (some (1/58)), (some (0)), (some (646551724137931/12500000000000000)), (some [("diarrhoea", (0)), ("dizziness", (0)), ("headache", (0))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "baricitinib", ""⟩, armIntake⟩,
    some ⟨⟨"NCT02265705|Baricitinib", "ra_acr20", (303/10), (some true), (some true), (some (5/2)), (some (69/10)), (some (4/145)), (some (4/145)), (some (1296551724137931/2000000000000000)), (some [("diarrhoea", (2069/100000)), ("dizziness", (13793/500000)), ("headache", (34483/1000000))]), (some (1/50)), false, (some (18)), none, (some (12)), none, "baricitinib", ""⟩, fixedIntake⟩⟩

/-- NCT02294474: SAR342434. -/
def arm431 : Arm :=
  ⟨431, 2294474, ⟨⟨"NCT02294474|SAR342434", "t2d_hba1c", (7/100), (some false), (some false), (some (-43/200)), (some (67/1000)), (some (14/253)), (some (3/28)), (some (0)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin glargine hoe901+sar342434", "humalog+insulin glargine hoe901"⟩, armIntake⟩,
    none⟩

/-- NCT02297438: Palbociclib + Letrozole. -/
def arm432 : Arm :=
  ⟨432, 2297438, ⟨⟨"NCT02297438|Palbociclib + Letrozole", "breast_pfs", (38/5), (some true), (some true), (some (529/1000)), (some (867/1000)), (some (17/84)), (some (1/9)), (some (1)), (some [("constipation", (17857/500000)), ("diarrhoea", (107143/1000000)), ("dizziness", (10119/100000)), ("fatigue", (10119/100000)), ("headache", (83333/1000000)), ("nausea", (47619/500000)), ("rash", (16369/250000))]), (some (1/20)), true, (some (18)), (some (70)), none, (some (1/5)), "letrozole+palbociclib", "letrozole"⟩, armIntake⟩,
    none⟩

/-- NCT02302716: LY2963016. -/
def arm433 : Arm :=
  ⟨433, 2302716, ⟨⟨"NCT02302716|LY2963016", "t2d_hba1c", (3/100), (some false), (some false), (some (-11/50)), (some (3/20)), (some (10/249)), (some (3/61)), (some (15060240963855423/50000000000000000)), (some [("constipation", (251/62500)), ("diarrhoea", (251/31250)), ("dizziness", (753/62500)), ("fatigue", (251/31250)), ("headache", (251/15625)), ("vomiting", (251/31250))]), (some (1/100)), true, (some (18)), none, (some (24)), (some (-3/5)), "ly2963016+oral antihyperglycemic medication", "lantus\u00ae+oral antihyperglycemic medication"⟩, armIntake⟩,
    none⟩

/-- NCT02305849: Peficitinib 100 mg. -/
def arm434 : Arm :=
  ⟨434, 2305849, ⟨⟨"NCT02305849|Peficitinib 100 mg", "ra_acr20", (184/5), (some true), (some true), (some (267/10)), (some (47)), (some (5/79)), (some (1/41)), (some (3987341772151899/10000000000000000)), (some [("diarrhoea", (6329/1000000)), ("nausea", (6329/500000)), ("rash", (6329/500000)), ("vomiting", (6329/500000))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (223/10)), "methotrexate+peficitinib", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT02305849|Peficitinib 100 mg", "ra_acr20", (184/5), (some true), (some true), (some (267/10)), (some (47)), (some (5/174)), (some (2/85)), (some (3103448275862069/10000000000000000)), (some [("diarrhoea", (22989/1000000)), ("nausea", (449/15625)), ("rash", (0)), ("vomiting", (5747/500000))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (223/10)), "methotrexate+peficitinib", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT02305849: Peficitinib 150 mg. -/
def arm435 : Arm :=
  ⟨435, 2305849, ⟨⟨"NCT02305849|Peficitinib 150 mg", "ra_acr20", (213/5), (some true), (some true), (some (163/5)), (some (263/5)), (some (4/79)), (some (1/41)), (some (2310126582278481/5000000000000000)), (some [("diarrhoea", (18987/1000000)), ("nausea", (18987/1000000)), ("rash", (0)), ("vomiting", (6329/500000))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (192/5)), "methotrexate+peficitinib", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT02305849|Peficitinib 150 mg", "ra_acr20", (213/5), (some true), (some true), (some (163/5)), (some (263/5)), (some (1/58)), (some (2/85)), (some (1752873563218391/5000000000000000)), (some [("diarrhoea", (449/15625)), ("nausea", (17241/1000000)), ("rash", (17241/1000000)), ("vomiting", (5747/500000))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (192/5)), "methotrexate+peficitinib", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT02308163: Peficitinib 100 mg. -/
def arm436 : Arm :=
  ⟨436, 2308163, ⟨⟨"NCT02308163|Peficitinib 100 mg", "ra_acr20", (27), (some true), (some true), (some (44/25)), (some (279/50)), (some (5/96)), (some (4/101)), (some (2604166666666667/5000000000000000)), (some [("constipation", (1/32))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (219/10)), "peficitinib", ""⟩, armIntake⟩,
    some ⟨⟨"NCT02308163|Peficitinib 100 mg", "ra_acr20", (27), (some true), (some true), (some (44/25)), (some (279/50)), (some (3/104)), (some (4/101)), (some (7211538461538461/25000000000000000)), (some [("constipation", (0))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (219/10)), "peficitinib", ""⟩, fixedIntake⟩⟩

/-- NCT02308163: Peficitinib 150 mg. -/
def arm437 : Arm :=
  ⟨437, 2308163, ⟨⟨"NCT02308163|Peficitinib 150 mg", "ra_acr20", (219/5), (some true), (some true), (some (89/25)), (some (61/5)), (some (2/31)), (some (4/101)), (some (11290322580645161/25000000000000000)), (some [("constipation", (4301/200000))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (333/10)), "peficitinib", ""⟩, armIntake⟩,
    some ⟨⟨"NCT02308163|Peficitinib 150 mg", "ra_acr20", (219/5), (some true), (some true), (some (89/25)), (some (61/5)), (some (1/51)), (some (4/101)), (some (2389705882352941/6250000000000000)), (some [("constipation", (0))]), (some (1/20)), false, (some (20)), none, (some (12)), (some (333/10)), "peficitinib", ""⟩, fixedIntake⟩⟩

/-- NCT02354222: Teneligliptin + Canagliflozin. -/
def arm438 : Arm :=
  ⟨438, 2354222, ⟨⟨"NCT02354222|Teneligliptin + Canagliflozin", "t2d_hba1c", (47/50), (some true), (some true), (some (-29/25)), (some (-18/25)), (some (1/77)), (some (2/77)), (some (19480519480519481/100000000000000000)), (some []), (some (1/20)), false, (some (20)), (some (75)), (some (24)), none, "canagliflozin+teneligliptin", "canagliflozin"⟩, armIntake⟩,
    none⟩

/-- NCT02354235: Canagliflozin + Teneligliptin. -/
def arm439 : Arm :=
  ⟨439, 2354235, ⟨⟨"NCT02354235|Canagliflozin + Teneligliptin", "t2d_hba1c", (87/100), (some true), (some true), (some (-23/20)), (some (-3/5)), (some (1/70)), (some (1/34)), (some (4642857142857143/25000000000000000)), (some []), (some (1/20)), false, (some (20)), (some (75)), (some (24)), none, "canagliflozin+teneligliptin", "teneligliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02389816: Vortioxetine 10 mg. -/
def arm440 : Arm :=
  ⟨440, 2389816, ⟨⟨"NCT02389816|Vortioxetine 10 mg", "mdd_scale", (133/50), (some true), (some true), (some (-463/100)), (some (-7/10)), (some (1/165)), (some (1/161)), (some (32727272727272727/100000000000000000)), (some [("nausea", (127273/1000000)), ("vomiting", (10909/200000))]), (some (1/20)), false, (some (20)), (some (75)), none, (some (181/100)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT02389816: Vortioxetine 20 mg. -/
def arm441 : Arm :=
  ⟨441, 2389816, ⟨⟨"NCT02389816|Vortioxetine 20 mg", "mdd_scale", (77/25), (some true), (some true), (some (-101/20)), (some (-11/10)), (some (3/163)), (some (1/161)), (some (3128834355828221/10000000000000000)), (some [("nausea", (76687/500000)), ("vomiting", (3681/100000))]), (some (1/20)), false, (some (20)), (some (75)), none, (some (179/100)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT02395978: Part II: 1 PDC-1421 Capsule plus 1 placebo. -/
def arm442 : Arm :=
  ⟨442, 2395978, ⟨⟨"NCT02395978|Part II: 1 PDC-1421 Capsule plus 1 placebo", "mdd_scale", (1/100), none, none, none, none, (some (0)), (some (0)), (some (631578947368421/1000000000000000)), (some [("constipation", (6579/125000)), ("diarrhoea", (105263/1000000)), ("dizziness", (0)), ("headache", (6579/125000)), ("nausea", (6579/125000)), ("rash", (0))]), (some (0)), false, (some (20)), (some (65)), (some (6)), (some (11/5)), "pdc-1421 capsule", ""⟩, armIntake⟩,
    none⟩

/-- NCT02395978: Part II: 2 PDC-1421 Capsule. -/
def arm443 : Arm :=
  ⟨443, 2395978, ⟨⟨"NCT02395978|Part II: 2 PDC-1421 Capsule", "mdd_scale", (399/100), none, none, none, none, (some (0)), (some (0)), (some (2619047619047619/5000000000000000)), (some [("constipation", (47619/500000)), ("diarrhoea", (47619/1000000)), ("dizziness", (47619/500000)), ("headache", (0)), ("nausea", (0)), ("rash", (0))]), (some (0)), false, (some (20)), (some (65)), (some (6)), (some (18/5)), "pdc-1421 capsule", ""⟩, armIntake⟩,
    none⟩

/-- NCT02413398: Dapagliflozin. -/
def arm444 : Arm :=
  ⟨444, 2413398, ⟨⟨"NCT02413398|Dapagliflozin", "t2d_hba1c", (17/50), (some true), (some true), (some (-53/100)), (some (-3/20)), (some (9/160)), (some (2/23)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (74)), (some (24)), none, "dapagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT02438722: Arm I (afatinib dimaleate, cetuximab). -/
def arm445 : Arm :=
  ⟨445, 2438722, ⟨⟨"NCT02438722|Arm I (afatinib dimaleate, cetuximab)", "nsclc_pfs", (-3/2), (some false), (some false), (some (18/25)), (some (143/100)), (some (29/78)), (some (6/17)), (some (1)), (some [("constipation", (99359/250000)), ("diarrhoea", (935897/1000000)), ("dizziness", (230769/1000000)), ("fatigue", (74359/100000)), ("headache", (36859/125000)), ("nausea", (564103/1000000)), ("vomiting", (99359/250000))]), (some (0)), true, none, none, none, none, "afatinib dimaleate+cetuximab+laboratory biomarker analysis", "afatinib dimaleate+laboratory biomarker analysis"⟩, armIntake⟩,
    none⟩

/-- NCT02450539: Abemaciclib. -/
def arm446 : Arm :=
  ⟨446, 2450539, ⟨⟨"NCT02450539|Abemaciclib", "nsclc_pfs", (-42/25), (some false), (some true), (some (233/200)), (some (334/125)), (some (29/106)), (some (17/52)), (some (8867924528301887/10000000000000000)), (some [("diarrhoea", (48349/125000)), ("dizziness", (4717/62500)), ("fatigue", (283019/1000000)), ("headache", (33019/500000)), ("nausea", (311321/1000000)), ("vomiting", (42453/500000))]), (some (1/20)), true, (some (18)), none, none, (some (-539/100)), "abemaciclib", "docetaxel"⟩, armIntake⟩,
    none⟩

/-- NCT02461589: Semaglutide 0.05 mg/day. -/
def arm447 : Arm :=
  ⟨447, 2461589, ⟨⟨"NCT02461589|Semaglutide 0.05 mg/day", "t2d_hba1c", (47/100), none, none, none, none, (some (7/64)), (some (1/64)), (some (31/64)), (some [("constipation", (1/32)), ("diarrhoea", (7/64)), ("dizziness", (1/32)), ("fatigue", (1/32)), ("headache", (7/64)), ("nausea", (11/64)), ("vomiting", (3/32))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (127/100)), "semaglutide", "liraglutide"⟩, armIntake⟩,
    none⟩

/-- NCT02461589: Semaglutide flexible escalation from 0.05 mg/day to 0.3 mg/day. -/
def arm448 : Arm :=
  ⟨448, 2461589, ⟨⟨"NCT02461589|Semaglutide flexible escalation from 0.05 mg/day to 0.3 mg/day", "t2d_hba1c", (61/50), none, none, none, none, (some (1/16)), (some (1/64)), (some (11/16)), (some [("constipation", (1/16)), ("diarrhoea", (11/64)), ("dizziness", (3/32)), ("fatigue", (1/16)), ("headache", (7/64)), ("nausea", (25/64)), ("vomiting", (3/32))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (128/25)), "semaglutide", "liraglutide"⟩, armIntake⟩,
    none⟩

/-- NCT02480153: PF-06410293. -/
def arm449 : Arm :=
  ⟨449, 2480153, ⟨⟨"NCT02480153|PF-06410293", "ra_acr20", (-149/50), (some false), (some false), (some (-519/50)), (some (111/25)), (some (3/86)), (some (2/45)), (some (9302325581395349/100000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (12)), none, "pf-06410293", "adalimumab"⟩, armIntake⟩,
    some ⟨⟨"NCT02480153|PF-06410293", "ra_acr20", (-149/50), (some false), (some false), (some (-519/50)), (some (111/25)), (some (4/99)), (some (1/23)), (some (707070707070707/10000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (12)), none, "pf-06410293", "adalimumab"⟩, fixedIntake⟩⟩

/-- NCT02554877: PF-06291874, 100 mg. -/
def arm450 : Arm :=
  ⟨450, 2554877, ⟨⟨"NCT02554877|PF-06291874, 100 mg", "t2d_hba1c", (11/10), (some true), (some true), (some (-8/5)), (some (-37/50)), (some (1/26)), (some (2/51)), (some (673076923076923/5000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), (some (-4/5)), "pf-06291874", ""⟩, armIntake⟩,
    none⟩

/-- NCT02554877: PF-06291874, 30 mg. -/
def arm451 : Arm :=
  ⟨451, 2554877, ⟨⟨"NCT02554877|PF-06291874, 30 mg", "t2d_hba1c", (43/50), (some true), (some true), (some (-67/50)), (some (-12/25)), (some (1/51)), (some (2/51)), (some (9803921568627451/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), (some (-3/10)), "pf-06291874", ""⟩, armIntake⟩,
    none⟩

/-- NCT02554877: PF-06291874, 60 mg. -/
def arm452 : Arm :=
  ⟨452, 2554877, ⟨⟨"NCT02554877|PF-06291874, 60 mg", "t2d_hba1c", (109/100), (some true), (some true), (some (-159/100)), (some (-73/100)), (some (0)), (some (2/51)), (some (1201923076923077/31250000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), (some (0)), "pf-06291874", ""⟩, armIntake⟩,
    none⟩

/-- NCT02561078: Human regular U-500 insulin administered by CSII. -/
def arm453 : Arm :=
  ⟨453, 2561078, ⟨⟨"NCT02561078|Human regular U-500 insulin administered by CSII", "t2d_hba1c", (21/50), (some true), (some true), (some (-31/50)), (some (-11/50)), (some (34/209)), (some (23/211)), (some (8133971291866029/20000000000000000)), (some [("diarrhoea", (33493/500000)), ("headache", (21531/500000)), ("nausea", (21531/500000))]), (some (1/20)), true, (some (18)), (some (85)), (some (26)), (some (-4/5)), "human regular u-500 insulin", "human regular u-500 insulin"⟩, armIntake⟩,
    none⟩

/-- NCT02561338: HMS5552 dose 1. -/
def arm454 : Arm :=
  ⟨454, 2561338, ⟨⟨"NCT02561338|HMS5552 dose 1", "t2d_hba1c", (1/25), none, none, none, none, (some (1/53)), (some (0)), (some (1509433962264151/5000000000000000)), (some [("dizziness", (4717/125000))]), (some (1/20)), false, (some (40)), (some (75)), (some (12)), none, "hms5552", ""⟩, armIntake⟩,
    none⟩

/-- NCT02561338: HMS5552 dose 2. -/
def arm455 : Arm :=
  ⟨455, 2561338, ⟨⟨"NCT02561338|HMS5552 dose 2", "t2d_hba1c", (3/10), none, none, none, none, (some (1/50)), (some (0)), (some (21/50)), (some [("dizziness", (2/25))]), (some (1/20)), false, (some (40)), (some (75)), (some (12)), none, "hms5552", ""⟩, armIntake⟩,
    none⟩

/-- NCT02561338: HMS5552 dose 3. -/
def arm456 : Arm :=
  ⟨456, 2561338, ⟨⟨"NCT02561338|HMS5552 dose 3", "t2d_hba1c", (11/25), none, none, none, none, (some (1/51)), (some (0)), (some (2549019607843137/10000000000000000)), (some [("dizziness", (78431/1000000))]), (some (1/20)), false, (some (40)), (some (75)), (some (12)), none, "hms5552", ""⟩, armIntake⟩,
    none⟩

/-- NCT02561338: HMS5552 dose 4. -/
def arm457 : Arm :=
  ⟨457, 2561338, ⟨⟨"NCT02561338|HMS5552 dose 4", "t2d_hba1c", (77/100), none, none, none, none, (some (0)), (some (0)), (some (17647058823529413/50000000000000000)), (some [("dizziness", (0))]), (some (1/20)), false, (some (40)), (some (75)), (some (12)), none, "hms5552", ""⟩, armIntake⟩,
    none⟩

/-- NCT02574455: Sacituzumab Govitecan. -/
def arm458 : Arm :=
  ⟨458, 2574455, ⟨⟨"NCT02574455|Sacituzumab Govitecan", "breast_pfs", (39/10), (some true), (some true), (some (61/200)), (some (123/250)), (some (23/86)), (some (2/7)), (some (9922480620155039/10000000000000000)), (some [("constipation", (372093/1000000)), ("diarrhoea", (651163/1000000)), ("dizziness", (108527/1000000)), ("fatigue", (32219/62500)), ("headache", (182171/1000000)), ("nausea", (124031/200000)), ("rash", (124031/1000000)), ("vomiting", (329457/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (27/5)), "sacituzumab govitecan", "capecitabine+eribulin+gemcitabine+vinorelbine"⟩, armIntake⟩,
    none⟩

/-- NCT02576574: Avelumab Biweekly. -/
def arm459 : Arm :=
  ⟨459, 2576574, ⟨⟨"NCT02576574|Avelumab Biweekly", "nsclc_pfs", (14/5), (some true), (some true), (some (27/50)), (some (93/100)), (some (181/361)), (some (39/100)), (some (4584487534626039/5000000000000000)), (some [("constipation", (32687/200000)), ("diarrhoea", (102493/1000000)), ("dizziness", (27701/500000)), ("fatigue", (32133/200000)), ("headache", (33241/500000)), ("nausea", (113573/1000000)), ("rash", (41551/500000)), ("vomiting", (6579/125000))]), (some (0)), true, (some (18)), none, none, (some (26/5)), "avelumab", "carboplatin+gemcitabine+paclitaxel+pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT02577003: Ipragliflozin + Sitagliptin. -/
def arm460 : Arm :=
  ⟨460, 2577003, ⟨⟨"NCT02577003|Ipragliflozin + Sitagliptin", "t2d_hba1c", (77/100), (some true), (some true), (some (-49/50)), (some (-57/100)), (some (2/73)), (some (2/35)), (some (410958904109589/2500000000000000)), (some [("constipation", (27397/1000000))]), (some (1/20)), true, (some (20)), none, (some (24)), (some (9/5)), "ipragliflozin+sitagliptin", "sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02577016: Sitagliptin + Ipragliflozin. -/
def arm461 : Arm :=
  ⟨461, 2577016, ⟨⟨"NCT02577016|Sitagliptin + Ipragliflozin", "t2d_hba1c", (83/100), (some true), (some true), (some (-21/20)), (some (-31/50)), (some (3/70)), (some (0)), (some (2857142857142857/20000000000000000)), (some []), (some (1/20)), true, (some (20)), none, (some (24)), none, "ipragliflozin+sitagliptin", "ipragliflozin"⟩, armIntake⟩,
    none⟩

/-- NCT02578680: Pembrolizumab+Pemetrexed+Platinum Chemotherapy Followed by Pembrolizumab+Pemetrexed. -/
def arm462 : Arm :=
  ⟨462, 2578680, ⟨⟨"NCT02578680|Pembrolizumab+Pemetrexed+Platinum Chemotherapy Followed by Pembrolizumab+Pemetrexed", "nsclc_pfs", (39/10), (some true), (some true), (some (43/100)), (some (16/25)), (some (2/9)), (some (0)), (some (1)), (some [("constipation", (0)), ("diarrhoea", (111111/500000)), ("dizziness", (0)), ("fatigue", (111111/1000000)), ("headache", (0)), ("nausea", (111111/1000000)), ("rash", (0)), ("vomiting", (111111/1000000))]), (some (1/20)), true, (some (18)), none, none, none, "carboplatin+cisplatin+dexamethasone+folic acid 350-1000 \u03bcg+pembrolizumab+pemetrexed+vitamin b12 1000 \u03bcg", "carboplatin+cisplatin+dexamethasone+folic acid 350-1000 \u03bcg+pemetrexed+saline solution+vitamin b12 1000 \u03bcg"⟩, armIntake⟩,
    some ⟨⟨"NCT02578680|Pembrolizumab+Pemetrexed+Platinum Chemotherapy Followed by Pembrolizumab+Pemetrexed", "nsclc_pfs", (39/10), (some true), (some true), (some (43/100)), (some (16/25)), (some (233/405)), (some (51/101)), (some (4876543209876543/5000000000000000)), (some [("constipation", (176543/500000)), ("diarrhoea", (37963/125000)), ("dizziness", (14321/100000)), ("fatigue", (10679/25000)), ("headache", (140741/1000000)), ("nausea", (14321/25000)), ("rash", (219753/1000000)), ("vomiting", (25679/100000))]), (some (1/20)), true, (some (18)), none, none, none, "carboplatin+cisplatin+dexamethasone+folic acid 350-1000 \u03bcg+pembrolizumab+pemetrexed+vitamin b12 1000 \u03bcg", "carboplatin+cisplatin+dexamethasone+folic acid 350-1000 \u03bcg+pemetrexed+saline solution+vitamin b12 1000 \u03bcg"⟩, fixedIntake⟩⟩

/-- NCT02589639: empagliflozin 10 mg. -/
def arm463 : Arm :=
  ⟨463, 2589639, ⟨⟨"NCT02589639|empagliflozin 10 mg", "t2d_hba1c", (23/25), (some true), (some true), (some (-111/100)), (some (-73/100)), (some (9/86)), (some (1/15)), (some (1308139534883721/2500000000000000)), (some []), (some (1/20)), false, (some (20)), (some (74)), (some (16)), none, "empagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT02589639: empagliflozin 25 mg. -/
def arm464 : Arm :=
  ⟨464, 2589639, ⟨⟨"NCT02589639|empagliflozin 25 mg", "t2d_hba1c", (1), (some true), (some true), (some (-59/50)), (some (-41/50)), (some (4/45)), (some (1/15)), (some (5333333333333333/10000000000000000)), (some []), (some (1/20)), false, (some (20)), (some (74)), (some (16)), none, "empagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT02595905: Arm II (cisplatin and veliparib). -/
def arm465 : Arm :=
  ⟨465, 2595905, ⟨⟨"NCT02595905|Arm II (cisplatin and veliparib)", "breast_pfs", (-1/5), none, none, none, none, (some (47/162)), (some (53/158)), (some (9259259259259259/10000000000000000)), (some [("constipation", (87963/250000)), ("diarrhoea", (29321/125000)), ("dizziness", (37037/200000)), ("fatigue", (611111/1000000)), ("headache", (29321/125000)), ("nausea", (91821/125000)), ("vomiting", (6848/15625))]), (some (1/20)), true, (some (18)), none, none, (some (-7/5)), "cisplatin+laboratory biomarker analysis+veliparib", "cisplatin+laboratory biomarker analysis"⟩, armIntake⟩,
    none⟩

/-- NCT02597049: 0.75 mg Dulaglutide. -/
def arm466 : Arm :=
  ⟨466, 2597049, ⟨⟨"NCT02597049|0.75 mg Dulaglutide", "t2d_hba1c", (67/100), (some true), (some true), (some (-21/25)), (some (-49/100)), (some (1/47)), (some (1/28)), (some (24113475177304963/100000000000000000)), (some [("diarrhoea", (99291/1000000)), ("headache", (35461/1000000)), ("nausea", (9929/200000))]), (some (1/20)), false, (some (18)), none, (some (24)), (some (1/2)), "dulaglutide+metformin+sglt2 inhibitor", "metformin+sglt2 inhibitor"⟩, armIntake⟩,
    none⟩

/-- NCT02597049: 1.5 mg Dulaglutide. -/
def arm467 : Arm :=
  ⟨467, 2597049, ⟨⟨"NCT02597049|1.5 mg Dulaglutide", "t2d_hba1c", (4/5), (some true), (some true), (some (-97/100)), (some (-61/100)), (some (5/142)), (some (1/28)), (some (3028169014084507/10000000000000000)), (some [("diarrhoea", (28169/500000)), ("headache", (28169/500000)), ("nausea", (147887/1000000))]), (some (1/20)), false, (some (18)), none, (some (24)), (some (1)), "dulaglutide+metformin+sglt2 inhibitor", "metformin+sglt2 inhibitor"⟩, armIntake⟩,
    none⟩

/-- NCT02604342: Alectinib. -/
def arm468 : Arm :=
  ⟨468, 2604342, ⟨⟨"NCT02604342|Alectinib", "nsclc_pfs", (19/2), (some true), (some true), (some (3/25)), (some (33/100)), (some (20/77)), (some (7/37)), (some (7402597402597403/10000000000000000)), (some [("constipation", (12987/62500)), ("diarrhoea", (12987/200000)), ("dizziness", (38961/1000000)), ("fatigue", (12987/200000)), ("headache", (12987/200000)), ("nausea", (38961/1000000)), ("vomiting", (38961/1000000))]), (some (1/20)), true, (some (18)), none, none, none, "alectinib", "docetaxel+pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT02607865: Semaglutide 14 mg. -/
def arm469 : Arm :=
  ⟨469, 2607865, ⟨⟨"NCT02607865|Semaglutide 14 mg", "t2d_hba1c", (1/2), (some true), (some true), (some (-3/5)), (some (-2/5)), (some (44/465)), (some (29/233)), (some (4989247311827957/10000000000000000)), (some [("diarrhoea", (12043/100000)), ("headache", (77419/1000000)), ("nausea", (75269/500000)), ("vomiting", (90323/1000000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (5/2)), "semaglutide", "sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02607865: Semaglutide 3 mg. -/
def arm470 : Arm :=
  ⟨470, 2607865, ⟨⟨"NCT02607865|Semaglutide 3 mg", "t2d_hba1c", (-1/5), (some false), (some true), (some (1/10)), (some (3/10)), (some (32/233)), (some (29/233)), (some (1905579399141631/4000000000000000)), (some [("diarrhoea", (94421/1000000)), ("headache", (7779/125000)), ("nausea", (72961/1000000)), ("vomiting", (27897/1000000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (3/5)), "semaglutide", "sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02607865: Semaglutide 7 mg. -/
def arm471 : Arm :=
  ⟨471, 2607865, ⟨⟨"NCT02607865|Semaglutide 7 mg", "t2d_hba1c", (3/10), (some true), (some true), (some (-2/5)), (some (-1/10)), (some (47/464)), (some (29/233)), (some (2521551724137931/5000000000000000)), (some [("diarrhoea", (7139/62500)), ("headache", (12931/200000)), ("nausea", (133621/1000000)), ("vomiting", (5819/100000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (8/5)), "semaglutide", "sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT02632045: Ribociclib (LEE-011)/Fulvestrant. -/
def arm472 : Arm :=
  ⟨472, 2632045, ⟨⟨"NCT02632045|Ribociclib (LEE-011)/Fulvestrant", "breast_pfs", (253/100), none, none, none, none, (some (1/15)), (some (0)), (some (1)), (some [("constipation", (0)), ("diarrhoea", (3/20)), ("fatigue", (333333/1000000)), ("headache", (83333/1000000)), ("rash", (33333/1000000)), ("vomiting", (3/20))]), (some (1/20)), false, (some (18)), none, none, none, "fulvestrant+lee-011", "fulvestrant"⟩, armIntake⟩,
    none⟩

/-- NCT02647320: DS-8500a 25mg. -/
def arm473 : Arm :=
  ⟨473, 2647320, ⟨⟨"NCT02647320|DS-8500a 25mg", "t2d_hba1c", (1/100), none, none, none, none, (some (1/43)), (some (0)), (some (8139534883720931/50000000000000000)), (some [("diarrhoea", (69767/1000000)), ("nausea", (69767/1000000))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ds-8500a", ""⟩, armIntake⟩,
    none⟩

/-- NCT02647320: DS-8500a 50 mg. -/
def arm474 : Arm :=
  ⟨474, 2647320, ⟨⟨"NCT02647320|DS-8500a 50 mg", "t2d_hba1c", (-7/100), none, none, none, none, (some (0)), (some (0)), (some (2840909090909091/62500000000000000)), (some [("diarrhoea", (9091/200000)), ("nausea", (0))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ds-8500a", ""⟩, armIntake⟩,
    none⟩

/-- NCT02647320: DS-8500a 75 mg. -/
def arm475 : Arm :=
  ⟨475, 2647320, ⟨⟨"NCT02647320|DS-8500a 75 mg", "t2d_hba1c", (3/25), none, none, none, none, (some (1/68)), (some (0)), (some (3235294117647059/20000000000000000)), (some [("diarrhoea", (7353/250000)), ("nausea", (7353/125000))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ds-8500a", ""⟩, armIntake⟩,
    none⟩

/-- NCT02648204: Semaglutide 0.5 mg/Week. -/
def arm476 : Arm :=
  ⟨476, 2648204, ⟨⟨"NCT02648204|Semaglutide 0.5 mg/Week", "t2d_hba1c", (2/5), (some true), (some true), (some (-11/20)), (some (-1/4)), (some (17/301)), (some (24/299)), (some (43853820598006643/100000000000000000)), (some [("constipation", (13289/250000)), ("diarrhoea", (142857/1000000)), ("headache", (5191/62500)), ("nausea", (222591/1000000)), ("vomiting", (24917/250000))]), (some (1/20)), true, (some (18)), none, (some (40)), (some (113/50)), "semaglutide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT02648204: Semaglutide 1.0 mg/Week. -/
def arm477 : Arm :=
  ⟨477, 2648204, ⟨⟨"NCT02648204|Semaglutide 1.0 mg/Week", "t2d_hba1c", (67/100), none, none, none, none, (some (23/300)), (some (24/299)), (some (22333333333333333/50000000000000000)), (some [("constipation", (46667/1000000)), ("diarrhoea", (136667/1000000)), ("headache", (73333/1000000)), ("nausea", (21/100)), ("vomiting", (103333/1000000))]), (some (1/20)), true, (some (18)), none, (some (40)), (some (423/100)), "semaglutide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT02657434: Arm A (Atezolizumab + Carboplatin or Cisplatin + Pemetrexed. -/
def arm478 : Arm :=
  ⟨478, 2657434, ⟨⟨"NCT02657434|Arm A (Atezolizumab + Carboplatin or Cisplatin + Pemetrexed", "nsclc_pfs", (5/2), (some true), (some true), (some (471/1000)), (some (671/1000)), (some (149/291)), (some (91/274)), (some (4725085910652921/5000000000000000)), (some [("constipation", (316151/1000000)), ("diarrhoea", (103093/500000)), ("dizziness", (16323/250000)), ("fatigue", (121993/500000)), ("headache", (4811/40000)), ("nausea", (4811/12500)), ("rash", (140893/1000000)), ("vomiting", (199313/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (39/10)), "atezolizumab+carboplatin+cisplatin+pemetrexed", "carboplatin+cisplatin+pemetrexed"⟩, armIntake⟩,
    none⟩

end Organum.Results

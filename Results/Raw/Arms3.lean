import Results.Raw.ArmIntake

/-!
# Results.Raw.Arms3

Trial arms with posted serious adverse event counts.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- NCT02706873: Upadacitinib 15 mg. -/
def arm479 : Arm :=
  ⟨479, 2706873, ⟨⟨"NCT02706873|Upadacitinib 15 mg", "ra_acr20", (108/5), (some true), (some true), (some (143/10)), (some (144/5)), (some (35/218)), (some (49/314)), (some (1444954128440367/2500000000000000)), (some [("constipation", (4587/1000000)), ("diarrhoea", (13761/1000000)), ("dizziness", (4587/500000)), ("fatigue", (4587/1000000)), ("headache", (18349/1000000)), ("nausea", (13761/1000000)), ("rash", (4587/500000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (119/5)), "upadacitinib", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT02706873|Upadacitinib 15 mg", "ra_acr20", (108/5), (some true), (some true), (some (143/10)), (some (144/5)), (some (16/317)), (some (13/314)), (some (666403785488959/1250000000000000)), (some [("constipation", (0)), ("diarrhoea", (347/10000)), ("dizziness", (15773/1000000)), ("fatigue", (11041/500000)), ("headache", (11041/500000)), ("nausea", (28391/500000)), ("rash", (15773/1000000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (119/5)), "upadacitinib", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT02706873: Upadacitinib 30 mg. -/
def arm480 : Arm :=
  ⟨480, 2706873, ⟨⟨"NCT02706873|Upadacitinib 30 mg", "ra_acr20", (23), (some true), (some true), (some (157/10)), (some (301/10)), (some (79/332)), (some (49/314)), (some (260730421686747/312500000000000)), (some [("constipation", (60241/1000000)), ("diarrhoea", (63253/1000000)), ("dizziness", (753/31250)), ("fatigue", (2259/250000)), ("headache", (84337/1000000)), ("nausea", (57229/1000000)), ("rash", (39157/1000000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (281/10)), "upadacitinib", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT02706873|Upadacitinib 30 mg", "ra_acr20", (23), (some true), (some true), (some (157/10)), (some (301/10)), (some (10/157)), (some (13/314)), (some (110828025477707/200000000000000)), (some [("constipation", (41401/1000000)), ("diarrhoea", (4777/250000)), ("dizziness", (6369/1000000)), ("fatigue", (6369/1000000)), ("headache", (22293/500000)), ("nausea", (38217/1000000)), ("rash", (12739/1000000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (281/10)), "upadacitinib", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT02737501: Crossover Phase: Brigatinib 90 mg QD/180 mg QD. -/
def arm481 : Arm :=
  ⟨481, 2737501, ⟨⟨"NCT02737501|Crossover Phase: Brigatinib 90 mg QD/180 mg QD", "nsclc_pfs", (5749/1000), none, none, none, none, (some (24/65)), (some (53/137)), (some (2423076923076923/2500000000000000)), (some [("constipation", (76923/500000)), ("diarrhoea", (130769/500000)), ("dizziness", (36923/200000)), ("fatigue", (69231/500000)), ("headache", (123077/500000)), ("nausea", (169231/1000000)), ("rash", (23077/250000)), ("vomiting", (69231/500000))]), (some (1/20)), true, (some (18)), none, none, none, "brigatinib", "crizotinib"⟩, armIntake⟩,
    none⟩

/-- NCT02737501: Randomized Phase: Brigatinib 90 mg QD/180 QD. -/
def arm482 : Arm :=
  ⟨482, 2737501, ⟨⟨"NCT02737501|Randomized Phase: Brigatinib 90 mg QD/180 QD", "nsclc_pfs", (1618/125), (some true), (some true), (some (7/20)), (some (33/50)), (some (7/17)), (some (53/137)), (some (1213235294117647/1250000000000000)), (some [("constipation", (23897/125000)), ("diarrhoea", (573529/1000000)), ("dizziness", (84559/500000)), ("fatigue", (102941/500000)), ("headache", (227941/1000000)), ("nausea", (323529/1000000)), ("rash", (11489/62500)), ("vomiting", (55147/250000))]), (some (1/20)), true, (some (18)), none, none, none, "brigatinib", "crizotinib"⟩, armIntake⟩,
    none⟩

/-- NCT02738151: Toujeo. -/
def arm483 : Arm :=
  ⟨483, 2738151, ⟨⟨"NCT02738151|Toujeo", "t2d_hba1c", (1/20), (some false), (some false), (some (-19/125)), (some (51/1000)), (some (1/22)), (some (10/231)), (some (6060606060606061/50000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (24)), none, "insulin glargine, 300u/ml+non-insulin anti-diabetic treatment", "insulin degludec, 100 u/ml+non-insulin anti-diabetic treatment"⟩, armIntake⟩,
    none⟩

/-- NCT02750410: Dulaglutide. -/
def arm484 : Arm :=
  ⟨484, 2750410, ⟨⟨"NCT02750410|Dulaglutide", "t2d_hba1c", (151/100), none, none, none, none, (some (1/20)), (some (0)), (some (6145833333333333/12500000000000000)), (some [("constipation", (108333/1000000)), ("diarrhoea", (83333/1000000)), ("headache", (8333/1000000)), ("nausea", (58333/1000000)), ("vomiting", (1/20))]), (some (1/20)), false, (some (20)), none, (some (16)), (some (-1/10)), "dulaglutide", "dulaglutide"⟩, armIntake⟩,
    some ⟨⟨"NCT02750410|Dulaglutide", "t2d_hba1c", (151/100), none, none, none, none, (some (1/40)), (some (0)), (some (19583333333333333/50000000000000000)), (some [("constipation", (66667/1000000)), ("diarrhoea", (41667/1000000)), ("headache", (8333/1000000)), ("nausea", (58333/1000000)), ("vomiting", (1/40))]), (some (1/20)), false, (some (20)), none, (some (16)), (some (-1/10)), "dulaglutide", "dulaglutide"⟩, fixedIntake⟩⟩

/-- NCT02762578: IDegAsp BID. -/
def arm485 : Arm :=
  ⟨485, 2762578, ⟨⟨"NCT02762578|IDegAsp BID", "t2d_hba1c", (2/25), (some false), (some false), (some (-1/5)), (some (1/20)), (some (2/45)), (some (14/181)), (some (1892361111111111/6250000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (-61/100)), "insulin degludec/insulin aspart", "biphasic insulin aspart"⟩, armIntake⟩,
    none⟩

/-- NCT02775435: Pembrolizumab + Chemotherapy Combo. -/
def arm486 : Arm :=
  ⟨486, 2775435, ⟨⟨"NCT02775435|Pembrolizumab + Chemotherapy Combo", "nsclc_pfs", (8/5), (some true), (some true), (some (9/20)), (some (7/10)), (some (64/139)), (some (57/140)), (some (4856115107913669/5000000000000000)), (some [("constipation", (251799/1000000)), ("diarrhoea", (316547/1000000)), ("dizziness", (3777/50000)), ("fatigue", (241007/1000000)), ("headache", (11241/125000)), ("nausea", (363309/1000000)), ("rash", (3741/20000)), ("vomiting", (183453/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (23/5)), "carboplatin+nab-paclitaxel+paclitaxel+pembrolizumab", "carboplatin+nab-paclitaxel+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT02787551: Insulin Glargine/Lixisenatide Fixed Ratio Combination (FRC). -/
def arm487 : Arm :=
  ⟨487, 2787551, ⟨⟨"NCT02787551|Insulin Glargine/Lixisenatide Fixed Ratio Combination (FRC)", "t2d_hba1c", (16/25), (some true), (some true), (some (-77/100)), (some (-127/250)), (some (2/51)), (some (9/256)), (some (27058823529411763/100000000000000000)), (some [("diarrhoea", (27451/500000)), ("nausea", (3451/40000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (-303/100)), "background therapy: oral anti-diabetic drug+insulin glargine/lixisenatide fixed ratio combination", "albiglutide+background therapy: oral anti-diabetic drug+dulaglutide+exenatide+exenatide extended-release+liraglutide"⟩, armIntake⟩,
    none⟩

/-- NCT02788981: Nab-Paclitaxel+Mifepristone. -/
def arm488 : Arm :=
  ⟨488, 2788981, ⟨⟨"NCT02788981|Nab-Paclitaxel+Mifepristone", "breast_pfs", (0), none, none, none, none, (some (2/13)), (some (0)), (some (1)), (some [("constipation", (76923/500000)), ("diarrhoea", (76923/250000)), ("fatigue", (269231/500000)), ("headache", (76923/500000)), ("nausea", (76923/500000)), ("rash", (230769/1000000)), ("vomiting", (76923/1000000))]), (some (0)), false, (some (18)), none, (some (2607/50)), (some (3)), "mifepristone+nab-paclitaxel", "nab-paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT02819518: Part 2: Pembrolizumab + Chemotherapy. -/
def arm489 : Arm :=
  ⟨489, 2819518, ⟨⟨"NCT02819518|Part 2: Pembrolizumab + Chemotherapy", "breast_pfs", (19/10), (some true), (some true), (some (7/10)), (some (49/50)), (some (1/4)), (some (68/281)), (some (4583333333333333/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (83333/1000000)), ("dizziness", (0)), ("fatigue", (83333/1000000)), ("headache", (83333/1000000)), ("nausea", (83333/1000000)), ("rash", (0)), ("vomiting", (0))]), (some (1/20)), true, (some (18)), none, none, (some (17/10)), "carboplatin+gemcitabine+nab-paclitaxel+paclitaxel+pembrolizumab", "carboplatin+gemcitabine+nab-paclitaxel+normale saline solution+paclitaxel"⟩, armIntake⟩,
    some ⟨⟨"NCT02819518|Part 2: Pembrolizumab + Chemotherapy", "breast_pfs", (19/10), (some true), (some true), (some (7/10)), (some (49/50)), (some (169/562)), (some (68/281)), (some (2451067615658363/2500000000000000)), (some [("constipation", (275801/1000000)), ("diarrhoea", (275801/1000000)), ("dizziness", (92527/1000000)), ("fatigue", (64057/200000)), ("headache", (197509/1000000)), ("nausea", (446619/1000000)), ("rash", (19573/100000)), ("vomiting", (24911/100000))]), (some (1/20)), true, (some (18)), none, none, (some (17/10)), "carboplatin+gemcitabine+nab-paclitaxel+paclitaxel+pembrolizumab", "carboplatin+gemcitabine+nab-paclitaxel+normale saline solution+paclitaxel"⟩, fixedIntake⟩⟩

/-- NCT02827708: Semaglutide. -/
def arm490 : Arm :=
  ⟨490, 2827708, ⟨⟨"NCT02827708|Semaglutide", "t2d_hba1c", (9/10), (some true), (some true), (some (-1)), (some (-3/5)), (some (17/163)), (some (17/161)), (some (4601226993865031/10000000000000000)), (some [("constipation", (29141/250000)), ("diarrhoea", (52147/500000)), ("headache", (1227/20000)), ("nausea", (23773/125000)), ("vomiting", (29141/250000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (13/5)), "semaglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT02828020: Ubrogepant 100 mg. -/
def arm491 : Arm :=
  ⟨491, 2828020, ⟨⟨"NCT02828020|Ubrogepant 100 mg", "migraine_painfree", (47/5), (some true), (some true), (some (141/100)), (some (59/20)), (some (2/485)), (some (0)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (2381/200000)), (some (123/10)), "ubrogepant", ""⟩, armIntake⟩,
    none⟩

/-- NCT02828020: Ubrogepant 50 mg. -/
def arm492 : Arm :=
  ⟨492, 2828020, ⟨⟨"NCT02828020|Ubrogepant 50 mg", "migraine_painfree", (37/5), (some true), (some true), (some (5/4)), (some (133/50)), (some (3/466)), (some (0)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (2381/200000)), (some (58/5)), "ubrogepant", ""⟩, armIntake⟩,
    none⟩

/-- NCT02841280: Chlorthalidone. -/
def arm493 : Arm :=
  ⟨493, 2841280, ⟨⟨"NCT02841280|Chlorthalidone", "htn_sbp", (21/2), none, none, none, none, (some (8/81)), (some (11/79)), (some (4567901234567901/5000000000000000)), (some [("dizziness", (123457/500000))]), (some (0)), false, (some (18)), none, (some (12)), none, "chlorthalidone", ""⟩, armIntake⟩,
    none⟩

/-- NCT02849184: suvorexant. -/
def arm494 : Arm :=
  ⟨494, 2849184, ⟨⟨"NCT02849184|suvorexant", "htn_sbp", (-13/5), none, none, none, none, (some (0)), (some (0)), (some (0)), (some []), (some (0)), false, (some (20)), none, (some (2)), none, "suvorexant", ""⟩, armIntake⟩,
    none⟩

/-- NCT02856113: Alogliptin 25 mg. -/
def arm495 : Arm :=
  ⟨495, 2856113, ⟨⟨"NCT02856113|Alogliptin 25 mg", "t2d_hba1c", (-51/500), (some false), (some false), (some (-627/1000)), (some (831/1000)), (some (2/75)), (some (3/76)), (some (41333333333333333/100000000000000000)), (some [("diarrhoea", (93333/1000000)), ("headache", (186667/1000000)), ("nausea", (0)), ("vomiting", (53333/1000000))]), (some (1/20)), false, (some (10)), (some (17)), (some (26)), none, "alogliptin benzoate", ""⟩, armIntake⟩,
    none⟩

/-- NCT02863419: Oral Semaglutide. -/
def arm496 : Arm :=
  ⟨496, 2863419, ⟨⟨"NCT02863419|Oral Semaglutide", "t2d_hba1c", (11/10), (some true), (some true), (some (-6/5)), (some (-9/10)), (some (31/285)), (some (15/142)), (some (103859649122807/200000000000000)), (some [("constipation", (77193/1000000)), ("diarrhoea", (150877/1000000)), ("headache", (94737/1000000)), ("nausea", (96491/500000)), ("vomiting", (84211/1000000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (19/5)), "semaglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT02867709: Ubrogepant 25 mg. -/
def arm497 : Arm :=
  ⟨497, 2867709, ⟨⟨"NCT02867709|Ubrogepant 25 mg", "migraine_painfree", (32/5), (some true), (some true), (some (109/100)), (some (111/50)), (some (1/478)), (some (0)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (2381/200000)), (some (123/10)), "ubrogepant", ""⟩, armIntake⟩,
    none⟩

/-- NCT02867709: Ubrogepant 50 mg. -/
def arm498 : Arm :=
  ⟨498, 2867709, ⟨⟨"NCT02867709|Ubrogepant 50 mg", "migraine_painfree", (15/2), (some true), (some true), (some (57/50)), (some (229/100)), (some (0)), (some (0)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (2381/200000)), (some (29/2)), "ubrogepant", ""⟩, armIntake⟩,
    none⟩

/-- NCT02873936: Filgotinib 100 mg. -/
def arm499 : Arm :=
  ⟨499, 2873936, ⟨⟨"NCT02873936|Filgotinib 100 mg", "ra_acr20", (132/5), (some true), (some true), (some (15)), (some (379/10)), (some (8/153)), (some (5/148)), (some (5718954248366013/25000000000000000)), (some [("headache", (7353/125000)), ("nausea", (817/15625))]), (some (1/20)), false, (some (18)), none, (some (12)), (some (71/5)), "csdmards+filgotinib", "csdmards"⟩, armIntake⟩,
    none⟩

/-- NCT02873936: Filgotinib 200 mg. -/
def arm500 : Arm :=
  ⟨500, 2873936, ⟨⟨"NCT02873936|Filgotinib 200 mg", "ra_acr20", (349/10), (some true), (some true), (some (47/2)), (some (463/10)), (some (2/49)), (some (5/148)), (some (663265306122449/2500000000000000)), (some [("headache", (27211/500000)), ("nausea", (47619/1000000))]), (some (1/20)), false, (some (18)), none, (some (12)), (some (15)), "csdmards+filgotinib", "csdmards"⟩, armIntake⟩,
    none⟩

/-- NCT02886728: Filgotinib 100 mg + MTX. -/
def arm501 : Arm :=
  ⟨501, 2886728, ⟨⟨"NCT02886728|Filgotinib 100 mg + MTX", "ra_acr20", (44/5), (some true), (some true), (some (3/2)), (some (161/10)), (some (13/207)), (some (7/104)), (some (4251207729468599/10000000000000000)), (some [("diarrhoea", (57971/1000000)), ("headache", (38647/1000000)), ("nausea", (84541/500000))]), (some (1/20)), true, (some (18)), none, (some (24)), (some (63/10)), "filgotinib+mtx", "mtx"⟩, armIntake⟩,
    none⟩

/-- NCT02886728: Filgotinib 200 mg + MTX. -/
def arm502 : Arm :=
  ⟨502, 2886728, ⟨⟨"NCT02886728|Filgotinib 200 mg + MTX", "ra_acr20", (48/5), (some true), (some true), (some (18/5)), (some (78/5)), (some (1/16)), (some (7/104)), (some (10757211538461539/25000000000000000)), (some [("diarrhoea", (8173/200000)), ("headache", (6911/125000)), ("nausea", (30649/250000))]), (some (1/20)), true, (some (18)), none, (some (24)), (some (101/10)), "filgotinib+mtx", "mtx"⟩, armIntake⟩,
    none⟩

/-- NCT02886728: Filgotinib 200 mg Monotherapy. -/
def arm503 : Arm :=
  ⟨503, 2886728, ⟨⟨"NCT02886728|Filgotinib 200 mg Monotherapy", "ra_acr20", (67/10), (some false), (some false), (some (-7/10)), (some (141/10)), (some (17/210)), (some (7/104)), (some (4642857142857143/12500000000000000)), (some [("diarrhoea", (28571/1000000)), ("headache", (7619/200000)), ("nausea", (71429/1000000))]), (some (1/20)), true, (some (18)), none, (some (24)), (some (133/10)), "filgotinib", "mtx"⟩, armIntake⟩,
    none⟩

/-- NCT02889796: Filgotinib 100 mg. -/
def arm504 : Arm :=
  ⟨504, 2889796, ⟨⟨"NCT02889796|Filgotinib 100 mg", "ra_acr20", (-7/10), none, none, none, none, (some (1/12)), (some (22/325)), (some (14791666666666667/50000000000000000)), (some [("nausea", (33333/1000000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (-1)), "filgotinib+mtx", "adalimumab+mtx"⟩, armIntake⟩,
    none⟩

/-- NCT02889796: Filgotinib 200 mg. -/
def arm505 : Arm :=
  ⟨505, 2889796, ⟨⟨"NCT02889796|Filgotinib 200 mg", "ra_acr20", (61/10), none, none, none, none, (some (7/95)), (some (22/325)), (some (2694736842105263/10000000000000000)), (some [("nausea", (54737/1000000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (23/10)), "filgotinib+mtx", "adalimumab+mtx"⟩, armIntake⟩,
    none⟩

/-- NCT02896855: Arm B: Pertuzumab + Trastuzumab + Docetaxel. -/
def arm506 : Arm :=
  ⟨506, 2896855, ⟨⟨"NCT02896855|Arm B: Pertuzumab + Trastuzumab + Docetaxel", "breast_pfs", (21/10), (some true), (some true), (some (49/100)), (some (99/100)), (some (15/61)), (some (23/120)), (some (9754098360655737/10000000000000000)), (some [("constipation", (32787/500000)), ("diarrhoea", (57377/125000)), ("dizziness", (57377/1000000)), ("fatigue", (5123/125000)), ("headache", (7377/100000)), ("nausea", (122951/1000000)), ("rash", (22541/250000)), ("vomiting", (106557/1000000))]), (some (1/20)), true, (some (18)), none, none, none, "docetaxel+pertuzumab+trastuzumab", "docetaxel+trastuzumab"⟩, armIntake⟩,
    none⟩

/-- NCT02911948: Insulin degludec/liraglutide. -/
def arm507 : Arm :=
  ⟨507, 2911948, ⟨⟨"NCT02911948|Insulin degludec/liraglutide", "t2d_hba1c", (13/10), (some true), (some true), (some (-3/2)), (some (-53/50)), (some (1/35)), (some (4/105)), (some (2571428571428571/5000000000000000)), (some [("constipation", (42857/500000)), ("diarrhoea", (142857/1000000)), ("nausea", (47619/500000)), ("vomiting", (42857/500000))]), (some (1/20)), true, (some (20)), none, (some (26)), (some (7/5)), "insulin degludec/liraglutide", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT02916706: Teneligliptin 20mg. -/
def arm508 : Arm :=
  ⟨508, 2916706, ⟨⟨"NCT02916706|Teneligliptin 20mg", "t2d_hba1c", (81/100), none, none, none, none, (some (6/127)), (some (4/127)), (some (5433070866141733/10000000000000000)), (some [("diarrhoea", (27559/500000))]), (some (1/20)), false, (some (18)), none, (some (24)), none, "teneligliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT02924064: Teneligliptin 20mg. -/
def arm509 : Arm :=
  ⟨509, 2924064, ⟨⟨"NCT02924064|Teneligliptin 20mg", "t2d_hba1c", (71/100), none, none, none, none, (some (1/31)), (some (2/41)), (some (14112903225806453/50000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), none, "metformin \u2265+teneligliptin", "metformin \u2265"⟩, armIntake⟩,
    none⟩

/-- NCT02924883: Trastuzumab Emtansine + Atezolizumab. -/
def arm510 : Arm :=
  ⟨510, 2924883, ⟨⟨"NCT02924883|Trastuzumab Emtansine + Atezolizumab", "breast_pfs", (7/5), (some false), (some false), (some (11/20)), (some (123/100)), (some (52/133)), (some (16/67)), (some (9774436090225563/10000000000000000)), (some [("constipation", (43609/200000)), ("diarrhoea", (255639/1000000)), ("dizziness", (67669/500000)), ("fatigue", (12453/31250)), ("headache", (142857/500000)), ("nausea", (383459/1000000)), ("rash", (120301/500000)), ("vomiting", (3172/15625))]), (some (1/20)), true, (some (18)), none, none, none, "atezolizumab+trastuzumab emtansine", "trastuzumab emtansine"⟩, armIntake⟩,
    none⟩

/-- NCT02926937: Sotagliflozin 400 mg. -/
def arm511 : Arm :=
  ⟨511, 2926937, ⟨⟨"NCT02926937|Sotagliflozin 400 mg", "t2d_hba1c", (69/100), (some true), (some true), (some (-39/40)), (some (-83/200)), (some (3/142)), (some (1/50)), (some (2992957746478873/25000000000000000)), (some [("diarrhoea", (3169/50000)), ("headache", (28169/1000000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (77/50)), "sotagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT02926950: Sotagliflozin 400 mg + Metformin. -/
def arm512 : Arm :=
  ⟨512, 2926950, ⟨⟨"NCT02926950|Sotagliflozin 400 mg + Metformin", "t2d_hba1c", (12/25), (some true), (some true), (some (-16/25)), (some (-309/1000)), (some (19/259)), (some (23/259)), (some (1640926640926641/5000000000000000)), (some [("diarrhoea", (42471/500000)), ("headache", (11583/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (187/100)), "metformin+sotagliflozin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02932943: Rapastinel 450 mg. -/
def arm513 : Arm :=
  ⟨513, 2932943, ⟨⟨"NCT02932943|Rapastinel 450 mg", "mdd_scale", (-3/10), (some false), (some false), (some (-107/100)), (some (43/25)), (some (1/231)), (some (1/226)), (some (1461038961038961/12500000000000000)), (some [("headache", (4329/62500))]), (some (1/20)), false, (some (18)), (some (65)), (some (3)), none, "rapastinel", ""⟩, armIntake⟩,
    none⟩

/-- NCT02937701: ABP 710. -/
def arm514 : Arm :=
  ⟨514, 2937701, ⟨⟨"NCT02937701|ABP 710", "ra_acr20", (9), none, none, none, none, (some (15/241)), (some (4/121)), (some (1078838174273859/5000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (80)), (some (22)), (some (47/10)), "abp 710", "infliximab"⟩, armIntake⟩,
    some ⟨⟨"NCT02937701|ABP 710", "ra_acr20", (9), none, none, none, none, (some (9/278)), (some (7/139)), (some (17266187050359713/100000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (80)), (some (22)), (some (47/10)), "abp 710", "infliximab"⟩, fixedIntake⟩⟩

/-- NCT02943564: Rapastinel 225 mg. -/
def arm515 : Arm :=
  ⟨515, 2943564, ⟨⟨"NCT02943564|Rapastinel 225 mg", "mdd_scale", (-1/10), (some false), (some false), (some (-3/2)), (some (173/100)), (some (1/211)), (some (1/217)), (some (10426540284360189/200000000000000000)), (some [("headache", (52133/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (3)), none, "rapastinel", ""⟩, armIntake⟩,
    none⟩

/-- NCT02943564: Rapastinel 450 mg. -/
def arm516 : Arm :=
  ⟨516, 2943564, ⟨⟨"NCT02943564|Rapastinel 450 mg", "mdd_scale", (1/2), none, none, none, none, (some (1/210)), (some (1/217)), (some (6666666666666667/100000000000000000)), (some [("headache", (66667/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (3)), none, "rapastinel", ""⟩, armIntake⟩,
    none⟩

/-- NCT02943577: Rapastinel 450 mg. -/
def arm517 : Arm :=
  ⟨517, 2943577, ⟨⟨"NCT02943577|Rapastinel 450 mg", "mdd_scale", (1), (some false), (some false), (some (-27/10)), (some (17/25)), (some (0)), (some (3/209)), (some (1820388349514563/25000000000000000)), (some [("headache", (4551/62500))]), (some (1/20)), false, (some (18)), (some (65)), (some (3)), none, "rapastinel", ""⟩, armIntake⟩,
    none⟩

/-- NCT02960438: E6011 200 mg. -/
def arm518 : Arm :=
  ⟨518, 2960438, ⟨⟨"NCT02960438|E6011 200 mg", "ra_acr20", (111/10), (some false), (some false), (some (-371/50)), (some (741/25)), (some (7/50)), (some (4/47)), (some (1)), (some [("constipation", (1/50)), ("diarrhoea", (0)), ("dizziness", (1/50)), ("fatigue", (0)), ("headache", (1/50)), ("nausea", (3/50)), ("rash", (1/25)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (75)), (some (12)), (some (11/2)), "e6011", ""⟩, armIntake⟩,
    some ⟨⟨"NCT02960438|E6011 200 mg", "ra_acr20", (111/10), (some false), (some false), (some (-371/50)), (some (741/25)), (some (1/27)), (some (1/27)), (some (7037037037037037/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (37037/1000000)), ("vomiting", (0))]), (some (0)), false, (some (18)), (some (75)), (some (12)), (some (11/2)), "e6011", ""⟩, fixedIntake⟩⟩

/-- NCT02973100: Dulaglutide 3.0mg. -/
def arm519 : Arm :=
  ⟨519, 2973100, ⟨⟨"NCT02973100|Dulaglutide 3.0mg", "t2d_hba1c", (87/100), (some true), (some true), (some (-57/50)), (some (-3/5)), (some (7/79)), (some (4/81)), (some (310126582278481/500000000000000)), (some [("constipation", (50633/1000000)), ("diarrhoea", (28481/125000)), ("dizziness", (63291/1000000)), ("fatigue", (50633/1000000)), ("headache", (63291/500000)), ("nausea", (50633/200000)), ("vomiting", (28481/250000))]), (some (1/20)), false, (some (18)), none, (some (18)), (some (23/10)), "dulaglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT02973100: Dulaglutide 4.5mg. -/
def arm520 : Arm :=
  ⟨520, 2973100, ⟨⟨"NCT02973100|Dulaglutide 4.5mg", "t2d_hba1c", (24/25), (some true), (some true), (some (-31/25)), (some (-69/100)), (some (3/76)), (some (4/81)), (some (5131578947368421/10000000000000000)), (some [("constipation", (78947/1000000)), ("diarrhoea", (105263/500000)), ("dizziness", (6579/125000)), ("fatigue", (18421/200000)), ("headache", (65789/1000000)), ("nausea", (37829/125000)), ("vomiting", (131579/1000000))]), (some (1/20)), false, (some (18)), none, (some (18)), (some (5/2)), "dulaglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT02973321: SAR425899 0.12 mg. -/
def arm521 : Arm :=
  ⟨521, 2973321, ⟨⟨"NCT02973321|SAR425899 0.12 mg", "t2d_hba1c", (427/500), (some true), (some true), (some (-158/125)), (some (-111/250)), (some (1/24)), (some (0)), (some (1701388888888889/2500000000000000)), (some [("constipation", (17361/250000)), ("diarrhoea", (208333/1000000)), ("dizziness", (13889/250000)), ("fatigue", (13889/1000000)), ("headache", (17361/250000)), ("nausea", (458333/1000000)), ("vomiting", (291667/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), (some (2517/1000)), "metformin+sar425899", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02973321: SAR425899 0.16 mg. -/
def arm522 : Arm :=
  ⟨522, 2973321, ⟨⟨"NCT02973321|SAR425899 0.16 mg", "t2d_hba1c", (191/200), (some true), (some true), (some (-1359/1000)), (some (-69/125)), (some (1/59)), (some (0)), (some (1906779661016949/2500000000000000)), (some [("constipation", (20339/200000)), ("diarrhoea", (186441/1000000)), ("dizziness", (50847/1000000)), ("fatigue", (16949/500000)), ("headache", (16949/1000000)), ("nausea", (279661/500000)), ("vomiting", (29661/125000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), (some (3571/1000)), "metformin+sar425899", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02973321: SAR425899 0.20 mg. -/
def arm523 : Arm :=
  ⟨523, 2973321, ⟨⟨"NCT02973321|SAR425899 0.20 mg", "t2d_hba1c", (899/1000), none, none, none, none, (some (2/47)), (some (0)), (some (723404255319149/1000000000000000)), (some [("constipation", (6383/100000)), ("diarrhoea", (191489/1000000)), ("dizziness", (21277/1000000)), ("fatigue", (106383/1000000)), ("headache", (21277/1000000)), ("nausea", (553191/1000000)), ("vomiting", (180851/500000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), (some (331/125)), "metformin+sar425899", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT02979197: Amlodipine+Celecoxib. -/
def arm524 : Arm :=
  ⟨524, 2979197, ⟨⟨"NCT02979197|Amlodipine+Celecoxib", "htn_sbp", (-9/5), none, none, none, none, (some (0)), (some (0)), (some (2604166666666667/5000000000000000)), (some [("dizziness", (1/16)), ("fatigue", (41667/1000000)), ("headache", (104167/1000000)), ("rash", (1/16))]), (some (1/20)), true, (some (40)), (some (75)), (some (2)), (some (3/5)), "oe", "oe"⟩, armIntake⟩,
    none⟩

/-- NCT03021187: Semaglutide 3 mg. -/
def arm525 : Arm :=
  ⟨525, 3021187, ⟨⟨"NCT03021187|Semaglutide 3 mg", "t2d_hba1c", (2/5), (some true), (some true), (some (-7/10)), (some (-3/10)), (some (25/184)), (some (17/184)), (some (10461956521739131/25000000000000000)), (some [("constipation", (21739/500000)), ("diarrhoea", (86957/1000000)), ("nausea", (11413/100000)), ("vomiting", (59783/1000000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (9/10)), "semaglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03048942: Cabazitaxel. -/
def arm526 : Arm :=
  ⟨526, 3048942, ⟨⟨"NCT03048942|Cabazitaxel", "breast_pfs", (9/10), (some false), (some false), (some (31/50)), (some (119/100)), (some (27/79)), (some (24/79)), (some (1)), (some [("constipation", (379747/1000000)), ("diarrhoea", (64557/100000)), ("dizziness", (1519/40000)), ("fatigue", (121519/200000)), ("headache", (164557/1000000)), ("nausea", (594937/1000000)), ("vomiting", (39557/125000))]), (some (1/20)), true, (some (18)), (some (99)), none, (some (31/10)), "cabazitaxel", "paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT03066830: Sotagliflozin 400 mg. -/
def arm527 : Arm :=
  ⟨527, 3066830, ⟨⟨"NCT03066830|Sotagliflozin 400 mg", "t2d_hba1c", (19/25), (some true), (some true), (some (-473/500)), (some (-287/500)), (some (16/127)), (some (40/253)), (some (2795275590551181/10000000000000000)), (some [("diarrhoea", (43307/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (141/100)), "sotagliflozin", "metformin+sulfonylurea"⟩, armIntake⟩,
    none⟩

/-- NCT03086330: Semaglutide. -/
def arm528 : Arm :=
  ⟨528, 3086330, ⟨⟨"NCT03086330|Semaglutide", "t2d_hba1c", (7/5), (some true), (some true), (some (-161/100)), (some (-31/25)), (some (7/150)), (some (6/151)), (some (16333333333333333/50000000000000000)), (some [("constipation", (66667/1000000)), ("diarrhoea", (113333/1000000)), ("nausea", (193333/1000000)), ("vomiting", (93333/1000000))]), (some (1/20)), false, (some (18)), none, (some (30)), (some (37/10)), "semaglutide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03088540: cemiplimab. -/
def arm529 : Arm :=
  ⟨529, 3088540, ⟨⟨"NCT03088540|cemiplimab", "nsclc_pfs", (1), (some true), (some true), (some (469/1000)), (some (133/200)), (some (57/191)), (some (103/343)), (some (7382198952879581/10000000000000000)), (some [("constipation", (7199/125000)), ("diarrhoea", (589/12500)), ("fatigue", (24869/250000)), ("headache", (36649/1000000)), ("nausea", (13089/250000)), ("rash", (589/12500)), ("vomiting", (15707/500000))]), (some (1/20)), true, (some (18)), none, none, (some (97/10)), "cemiplimab", "carboplatin+cisplatin+gemcitabine+paclitaxel+pemetrexed"⟩, armIntake⟩,
    some ⟨⟨"NCT03088540|cemiplimab", "nsclc_pfs", (1), (some true), (some true), (some (469/1000)), (some (133/200)), (some (131/356)), (some (103/343)), (some (8061797752808989/10000000000000000)), (some [("constipation", (81461/1000000)), ("diarrhoea", (92697/1000000)), ("fatigue", (134831/1000000)), ("headache", (19663/250000)), ("nausea", (81461/1000000)), ("rash", (19663/250000)), ("vomiting", (25281/500000))]), (some (1/20)), true, (some (18)), none, none, (some (97/10)), "cemiplimab", "carboplatin+cisplatin+gemcitabine+paclitaxel+pemetrexed"⟩, fixedIntake⟩⟩

/-- NCT03117049: ONO-4538 group. -/
def arm530 : Arm :=
  ⟨530, 3117049, ⟨⟨"NCT03117049|ONO-4538 group", "nsclc_pfs", (4), none, none, none, none, (some (22/39)), (some (118/275)), (some (9926739926739927/10000000000000000)), (some [("constipation", (549451/1000000)), ("diarrhoea", (296703/1000000)), ("dizziness", (3663/100000)), ("fatigue", (10989/125000)), ("headache", (25641/200000)), ("nausea", (157509/500000)), ("rash", (10989/31250)), ("vomiting", (3663/31250))]), (some (1/50)), false, (some (20)), none, none, (some (7/10)), "bevacizumab+carboplatin+ono-4538+paclitaxel", "bevacizumab+carboplatin+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT03131687: 1 mg Tirzepatide. -/
def arm531 : Arm :=
  ⟨531, 3131687, ⟨⟨"NCT03131687|1 mg Tirzepatide", "t2d_hba1c", (1), none, none, none, none, (some (1/26)), (some (2/51)), (some (3269230769230769/10000000000000000)), (some [("constipation", (19231/1000000)), ("diarrhoea", (26923/200000)), ("dizziness", (76923/1000000)), ("headache", (19231/500000)), ("nausea", (19231/500000)), ("vomiting", (19231/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (26)), (some (1/2)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03131687: 10 mg Tirzepatide. -/
def arm532 : Arm :=
  ⟨532, 3131687, ⟨⟨"NCT03131687|10 mg Tirzepatide", "t2d_hba1c", (183/100), none, none, none, none, (some (1/17)), (some (2/51)), (some (6274509803921569/10000000000000000)), (some [("constipation", (117647/1000000)), ("diarrhoea", (117647/500000)), ("dizziness", (2451/62500)), ("headache", (2451/125000)), ("nausea", (107843/500000)), ("vomiting", (156863/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (26)), (some (83/10)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03131687: 5 mg Tirzepatide. -/
def arm533 : Arm :=
  ⟨533, 3131687, ⟨⟨"NCT03131687|5 mg Tirzepatide", "t2d_hba1c", (167/100), none, none, none, none, (some (1/55)), (some (2/51)), (some (659090909090909/1250000000000000)), (some [("constipation", (9091/250000)), ("diarrhoea", (59091/250000)), ("dizziness", (9091/250000)), ("headache", (9091/250000)), ("nausea", (1/5)), ("vomiting", (72727/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (26)), (some (22/5)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03191396: Semaglutide. -/
def arm534 : Arm :=
  ⟨534, 3191396, ⟨⟨"NCT03191396|Semaglutide", "t2d_hba1c", (3/5), (some true), (some true), (some (-41/50)), (some (-14/25)), (some (1/17)), (some (22/287)), (some (4809688581314879/10000000000000000)), (some [("constipation", (7353/125000)), ("diarrhoea", (155709/1000000)), ("headache", (46713/500000)), ("nausea", (214533/1000000)), ("vomiting", (50173/500000))]), (some (1/20)), true, (some (18)), none, (some (30)), (some (19/5)), "semaglutide", "liraglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03193398: BTRX-246040. -/
def arm535 : Arm :=
  ⟨535, 3193398, ⟨⟨"NCT03193398|BTRX-246040", "mdd_scale", (7/5), (some false), (some false), (some (-63/10)), (some (18/5)), (some (0)), (some (1/51)), (some (6415094339622641/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (4717/125000)), ("dizziness", (4717/250000)), ("fatigue", (4717/250000)), ("headache", (150943/1000000)), ("nausea", (4717/50000)), ("vomiting", (4717/250000))]), (some (0)), false, (some (18)), (some (65)), (some (8)), (some (-6/5)), "btrx-246040 oral capsule", ""⟩, armIntake⟩,
    none⟩

/-- NCT03214380: LY900014. -/
def arm536 : Arm :=
  ⟨536, 3214380, ⟨⟨"NCT03214380|LY900014", "t2d_hba1c", (-1/20), (some false), (some false), (some (-1/20)), (some (4/25)), (some (1/41)), (some (2/41)), (some (1524390243902439/25000000000000000)), (some [("diarrhoea", (0))]), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin degludec+insulin glargine+ly900014+metformin+sglt2 inhibitor", "insulin degludec+insulin glargine+insulin lispro+metformin+sglt2 inhibitor"⟩, armIntake⟩,
    some ⟨⟨"NCT03214380|LY900014", "t2d_hba1c", (-1/20), (some false), (some false), (some (-1/20)), (some (4/25)), (some (13/168)), (some (26/337)), (some (11755952380952381/50000000000000000)), (some [("diarrhoea", (16369/500000))]), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin degludec+insulin glargine+ly900014+metformin+sglt2 inhibitor", "insulin degludec+insulin glargine+insulin lispro+metformin+sglt2 inhibitor"⟩, fixedIntake⟩⟩

/-- NCT03233230: M2951 25 mg QD. -/
def arm537 : Arm :=
  ⟨537, 3233230, ⟨⟨"NCT03233230|M2951 25 mg QD", "ra_acr20", (97/10), (some false), (some false), (some (21/25)), (some (261/100)), (some (1/49)), (some (2/97)), (some (663265306122449/5000000000000000)), (some [("headache", (7653/125000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (9)), "m2591", ""⟩, armIntake⟩,
    none⟩

/-- NCT03233230: M2951 50 mg BID. -/
def arm538 : Arm :=
  ⟨538, 3233230, ⟨⟨"NCT03233230|M2951 50 mg BID", "ra_acr20", (101/10), (some false), (some false), (some (22/25)), (some (137/50)), (some (1/99)), (some (2/97)), (some (1717171717171717/10000000000000000)), (some [("headache", (10101/125000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (67/10)), "m2951", ""⟩, armIntake⟩,
    none⟩

/-- NCT03233230: M2951 75 mg QD. -/
def arm539 : Arm :=
  ⟨539, 3233230, ⟨⟨"NCT03233230|M2951 75 mg QD", "ra_acr20", (3/2), (some false), (some false), (some (61/100)), (some (187/100)), (some (1/48)), (some (2/97)), (some (8333333333333333/100000000000000000)), (some [("headache", (52083/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (15/2)), "m2951", ""⟩, armIntake⟩,
    none⟩

/-- NCT03242018: Sotagliflozin 400 mg. -/
def arm540 : Arm :=
  ⟨540, 3242018, ⟨⟨"NCT03242018|Sotagliflozin 400 mg", "t2d_hba1c", (29/100), (some false), (some false), (some (-157/250)), (some (51/1000)), (some (2/9)), (some (7/31)), (some (2013888888888889/6250000000000000)), (some [("diarrhoea", (13889/250000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (141/100)), "sotagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT03242252: Sotagliflozin 200 mg. -/
def arm541 : Arm :=
  ⟨541, 3242252, ⟨⟨"NCT03242252|Sotagliflozin 200 mg", "t2d_hba1c", (1/10), (some false), (some false), (some (-49/200)), (some (27/500)), (some (43/267)), (some (12/65)), (some (1348314606741573/5000000000000000)), (some [("diarrhoea", (2809/50000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (32/25)), "sotagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT03242252: Sotagliflozin 400 mg. -/
def arm542 : Arm :=
  ⟨542, 3242252, ⟨⟨"NCT03242252|Sotagliflozin 400 mg", "t2d_hba1c", (6/25), (some true), (some true), (some (-193/500)), (some (-17/200)), (some (11/65)), (some (12/65)), (some (3701923076923077/12500000000000000)), (some [("diarrhoea", (16923/200000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (41/50)), "sotagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT03262935: (vic-)trastuzumab duocarmazine. -/
def arm543 : Arm :=
  ⟨543, 3262935, ⟨⟨"NCT03262935|(vic-)trastuzumab duocarmazine", "breast_pfs", (21/10), (some true), (some true), (some (977/2000)), (some (8389/10000)), (some (53/288)), (some (12/137)), (some (4826388888888889/5000000000000000)), (some [("constipation", (45139/250000)), ("diarrhoea", (208333/1000000)), ("dizziness", (72917/1000000)), ("fatigue", (333333/1000000)), ("headache", (114583/1000000)), ("nausea", (7921/31250)), ("rash", (14757/250000)), ("vomiting", (1/8))]), (some (1/20)), true, (some (18)), none, none, (some (3/2)), "trastuzumab duocarmazine", "physician's choice"⟩, armIntake⟩,
    none⟩

/-- NCT03268005: Faster aspart + insulin degludec with or without metformin. -/
def arm544 : Arm :=
  ⟨544, 3268005, ⟨⟨"NCT03268005|Faster aspart + insulin degludec with or without metformin", "t2d_hba1c", (3/50), (some false), (some false), (some (-11/100)), (some (3/100)), (some (19/272)), (some (5/68)), (some (11764705882352941/200000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (16)), (some (-7/100)), "faster-acting insulin aspart+insulin degludec+metformin", "insulin aspart+insulin degludec+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT03285594: Sotagliflozin 200 mg. -/
def arm545 : Arm :=
  ⟨545, 3285594, ⟨⟨"NCT03285594|Sotagliflozin 200 mg", "t2d_hba1c", (9/20), (some true), (some true), (some (-319/500)), (some (-271/1000)), (some (19/141)), (some (1/9)), (some (1276595744680851/10000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (18)), (some (109/100)), "insulin glargine+oral antidiabetes drugs+sotagliflozin", "insulin glargine+oral antidiabetes drugs"⟩, armIntake⟩,
    none⟩

/-- NCT03285594: Sotagliflozin 400 mg. -/
def arm546 : Arm :=
  ⟨546, 3285594, ⟨⟨"NCT03285594|Sotagliflozin 400 mg", "t2d_hba1c", (27/50), (some true), (some true), (some (-353/500)), (some (-387/1000)), (some (28/285)), (some (1/9)), (some (631578947368421/4000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (18)), (some (173/100)), "insulin glargine+oral antidiabetes drugs+sotagliflozin", "insulin glargine+oral antidiabetes drugs"⟩, armIntake⟩,
    none⟩

/-- NCT03302234: Pembrolizumab + Ipilimumab. -/
def arm547 : Arm :=
  ⟨547, 3302234, ⟨⟨"NCT03302234|Pembrolizumab + Ipilimumab", "nsclc_pfs", (-1/5), (some false), (some false), (some (43/50)), (some (13/10)), (some (73/141)), (some (2/9)), (some (2225177304964539/2500000000000000)), (some [("constipation", (69149/500000)), ("diarrhoea", (248227/1000000)), ("fatigue", (166667/1000000)), ("headache", (9929/200000)), ("nausea", (180851/1000000)), ("rash", (12633/62500)), ("vomiting", (106383/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-1/2)), "ipilimumab+pembrolizumab", "pembrolizumab"⟩, armIntake⟩,
    some ⟨⟨"NCT03302234|Pembrolizumab + Ipilimumab", "nsclc_pfs", (-1/5), (some false), (some false), (some (43/50)), (some (13/10)), (some (73/141)), (some (114/281)), (some (2225177304964539/2500000000000000)), (some [("constipation", (69149/500000)), ("diarrhoea", (248227/1000000)), ("fatigue", (166667/1000000)), ("headache", (9929/200000)), ("nausea", (180851/1000000)), ("rash", (12633/62500)), ("vomiting", (106383/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-1/2)), "ipilimumab+pembrolizumab", "pembrolizumab"⟩, fixedIntake⟩⟩

/-- NCT03332771: Sotagliflozin 200 mg. -/
def arm548 : Arm :=
  ⟨548, 3332771, ⟨⟨"NCT03332771|Sotagliflozin 200 mg", "t2d_hba1c", (9/100), none, none, none, none, (some (11/159)), (some (11/159)), (some (330188679245283/2500000000000000)), (some [("diarrhoea", (25157/500000)), ("headache", (1761/40000))]), (some (1/20)), false, (some (18)), none, (some (52)), (some (49/50)), "metformin+sotagliflozin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT03332771: Sotagliflozin 400 mg. -/
def arm549 : Arm :=
  ⟨549, 3332771, ⟨⟨"NCT03332771|Sotagliflozin 400 mg", "t2d_hba1c", (1/4), none, none, none, none, (some (17/317)), (some (11/159)), (some (7728706624605679/50000000000000000)), (some [("diarrhoea", (11041/250000)), ("headache", (11041/250000))]), (some (1/20)), false, (some (18)), none, (some (52)), (some (149/100)), "metformin+sotagliflozin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT03338010: LY2963016. -/
def arm550 : Arm :=
  ⟨550, 3338010, ⟨⟨"NCT03338010|LY2963016", "t2d_hba1c", (1/25), (some false), (some false), (some (-19/100)), (some (1/10)), (some (28/359)), (some (14/177)), (some (5403899721448467/10000000000000000)), (some [("constipation", (16713/1000000)), ("diarrhoea", (5571/200000)), ("dizziness", (5571/250000)), ("nausea", (5571/500000)), ("rash", (1393/500000)), ("vomiting", (5571/500000))]), (some (1/100)), true, (some (18)), none, (some (24)), (some (1/10)), "ly2963016", "lantus\u00ae"⟩, armIntake⟩,
    none⟩

/-- NCT03351478: Sotagliflozin 400 mg. -/
def arm551 : Arm :=
  ⟨551, 3351478, ⟨⟨"NCT03351478|Sotagliflozin 400 mg", "t2d_hba1c", (2/5), (some true), (some true), (some (-31/50)), (some (-1/4)), (some (10/307)), (some (9/154)), (some (4723127035830619/25000000000000000)), (some [("constipation", (2443/250000)), ("diarrhoea", (32573/1000000)), ("headache", (22801/1000000))]), (some (1/50)), false, (some (18)), none, (some (26)), (some (11/5)), "sotagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT03446846: 2.5 mg MIN-117. -/
def arm552 : Arm :=
  ⟨552, 3446846, ⟨⟨"NCT03446846|2.5 mg MIN-117", "mdd_scale", (0), none, none, none, none, (some (1/92)), (some (0)), (some (2391304347826087/20000000000000000)), (some [("headache", (23913/200000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), (some (0)), "min-117", ""⟩, armIntake⟩,
    none⟩

/-- NCT03446846: 5.0 mg MIN-117. -/
def arm553 : Arm :=
  ⟨553, 3446846, ⟨⟨"NCT03446846|5.0 mg MIN-117", "mdd_scale", (0), none, none, none, none, (some (0)), (some (0)), (some (1510989010989011/12500000000000000)), (some [("headache", (120879/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), (some (1)), "min-117", ""⟩, armIntake⟩,
    none⟩

/-- NCT03495102: Dulaglutide 3 mg. -/
def arm554 : Arm :=
  ⟨554, 3495102, ⟨⟨"NCT03495102|Dulaglutide 3 mg", "t2d_hba1c", (9/50), (some true), (some true), (some (-29/100)), (some (-3/50)), (some (45/616)), (some (53/612)), (some (15422077922077923/50000000000000000)), (some [("diarrhoea", (121753/1000000)), ("nausea", (80357/500000)), ("vomiting", (23133/250000))]), (some (1/20)), true, (some (18)), none, (some (36)), (some (9/10)), "dulaglutide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03495102: Dulaglutide 4.5 mg. -/
def arm555 : Arm :=
  ⟨555, 3495102, ⟨⟨"NCT03495102|Dulaglutide 4.5 mg", "t2d_hba1c", (17/50), (some true), (some true), (some (-9/20)), (some (-11/50)), (some (19/307)), (some (53/612)), (some (7939739413680781/25000000000000000)), (some [("diarrhoea", (114007/1000000)), ("nausea", (86319/500000)), ("vomiting", (20847/200000))]), (some (1/20)), true, (some (18)), none, (some (36)), (some (8/5)), "dulaglutide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03515837: Pembro+Pemetrexed+Chemo. -/
def arm556 : Arm :=
  ⟨556, 3515837, ⟨⟨"NCT03515837|Pembro+Pemetrexed+Chemo", "nsclc_pfs", (1/10), (some true), (some true), (some (13/20)), (some (97/100)), (some (86/245)), (some (4/25)), (some (9510204081632653/10000000000000000)), (some [("constipation", (82653/250000)), ("diarrhoea", (97959/1000000)), ("dizziness", (22449/250000)), ("fatigue", (122449/500000)), ("headache", (118367/1000000)), ("nausea", (391837/1000000)), ("rash", (2449/50000)), ("vomiting", (97959/500000))]), (some (1/20)), true, (some (18)), none, none, (some (6/5)), "carboplatin+cisplatin+pembrolizumab+pemetrexed", "carboplatin+cisplatin+pemetrexed+saline solution"⟩, armIntake⟩,
    some ⟨⟨"NCT03515837|Pembro+Pemetrexed+Chemo", "nsclc_pfs", (1/10), (some true), (some true), (some (13/20)), (some (97/100)), (some (86/245)), (some (35/123)), (some (9510204081632653/10000000000000000)), (some [("constipation", (82653/250000)), ("diarrhoea", (97959/1000000)), ("dizziness", (22449/250000)), ("fatigue", (122449/500000)), ("headache", (118367/1000000)), ("nausea", (391837/1000000)), ("rash", (2449/50000)), ("vomiting", (97959/500000))]), (some (1/20)), true, (some (18)), none, none, (some (6/5)), "carboplatin+cisplatin+pembrolizumab+pemetrexed", "carboplatin+cisplatin+pemetrexed+saline solution"⟩, fixedIntake⟩⟩

/-- NCT03563716: Tiragolumab + Atezolizumab. -/
def arm557 : Arm :=
  ⟨557, 3563716, ⟨⟨"NCT03563716|Tiragolumab + Atezolizumab", "nsclc_pfs", (46/25), (some true), (some true), (some (37/100)), (some (9/10)), (some (40/67)), (some (7/17)), (some (4701492537313433/5000000000000000)), (some [("constipation", (19403/100000)), ("diarrhoea", (223881/1000000)), ("dizziness", (5597/62500)), ("fatigue", (253731/1000000)), ("headache", (5597/62500)), ("nausea", (74627/1000000)), ("rash", (253731/1000000)), ("vomiting", (74627/1000000))]), (some (1/20)), false, (some (18)), none, none, (some (87/10)), "atezolizumab+tiragolumab", "atezolizumab"⟩, armIntake⟩,
    none⟩

/-- NCT03586427: AGN-241751 Dose 1. -/
def arm558 : Arm :=
  ⟨558, 3586427, ⟨⟨"NCT03586427|AGN-241751 Dose 1", "mdd_scale", (9/10), none, none, none, none, (some (0)), (some (0)), (some (3541666666666667/10000000000000000)), (some [("diarrhoea", (41667/1000000)), ("dizziness", (41667/1000000)), ("headache", (1/16)), ("nausea", (20833/1000000))]), (some (3/100)), false, (some (18)), (some (65)), (some (142857/1000000)), none, "agn-241751", ""⟩, armIntake⟩,
    none⟩

/-- NCT03586427: AGN-241751 Dose 2. -/
def arm559 : Arm :=
  ⟨559, 3586427, ⟨⟨"NCT03586427|AGN-241751 Dose 2", "mdd_scale", (3/10), none, none, none, none, (some (0)), (some (0)), (some (9/25)), (some [("diarrhoea", (0)), ("dizziness", (0)), ("headache", (3/50)), ("nausea", (3/50))]), (some (3/100)), false, (some (18)), (some (65)), (some (142857/1000000)), none, "agn-241751", ""⟩, armIntake⟩,
    none⟩

/-- NCT03586427: AGN-241751 Dose 3. -/
def arm560 : Arm :=
  ⟨560, 3586427, ⟨⟨"NCT03586427|AGN-241751 Dose 3", "mdd_scale", (9/5), none, none, none, none, (some (0)), (some (0)), (some (11538461538461539/50000000000000000)), (some [("diarrhoea", (0)), ("dizziness", (14423/250000)), ("headache", (14423/250000)), ("nausea", (19231/500000))]), (some (3/100)), false, (some (18)), (some (65)), (some (142857/1000000)), none, "agn-241751", ""⟩, armIntake⟩,
    none⟩

/-- NCT03586427: AGN-241751 Dose 4. -/
def arm561 : Arm :=
  ⟨561, 3586427, ⟨⟨"NCT03586427|AGN-241751 Dose 4", "mdd_scale", (29/10), none, none, none, none, (some (0)), (some (0)), (some (19/50)), (some [("diarrhoea", (1/50)), ("dizziness", (3/50)), ("headache", (1/25)), ("nausea", (1/50))]), (some (3/100)), false, (some (18)), (some (65)), (some (142857/1000000)), none, "agn-241751", ""⟩, armIntake⟩,
    none⟩

/-- NCT03594747: Tislelizumab + Nab-paclitaxel + Carboplatin. -/
def arm562 : Arm :=
  ⟨562, 3594747, ⟨⟨"NCT03594747|Tislelizumab + Nab-paclitaxel + Carboplatin", "nsclc_pfs", (21/10), (some true), (some true), (some (33/100)), (some (67/100)), (some (55/118)), (some (29/117)), (some (1239406779661017/1250000000000000)), (some [("constipation", (61017/200000)), ("diarrhoea", (20339/100000)), ("dizziness", (42373/500000)), ("fatigue", (50847/1000000)), ("headache", (50847/1000000)), ("nausea", (457627/1000000)), ("rash", (29661/125000)), ("vomiting", (220339/1000000))]), (some (3/100)), true, (some (18)), (some (75)), none, (some (39/10)), "carboplatin+nab-paclitaxel+tislelizumab", "carboplatin+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT03594747: Tislelizumab + Paclitaxel + Carboplatin. -/
def arm563 : Arm :=
  ⟨563, 3594747, ⟨⟨"NCT03594747|Tislelizumab + Paclitaxel + Carboplatin", "nsclc_pfs", (21/10), (some true), (some true), (some (37/100)), (some (37/50)), (some (7/15)), (some (29/117)), (some (9916666666666667/10000000000000000)), (some [("constipation", (333333/1000000)), ("diarrhoea", (7/40)), ("dizziness", (1/20)), ("fatigue", (41667/1000000)), ("headache", (41667/1000000)), ("nausea", (308333/1000000)), ("rash", (208333/1000000)), ("vomiting", (233333/1000000))]), (some (3/100)), true, (some (18)), (some (75)), none, (some (67/10)), "carboplatin+paclitaxel+tislelizumab", "carboplatin+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT03595579: AXS-05. -/
def arm564 : Arm :=
  ⟨564, 3595579, ⟨⟨"NCT03595579|AXS-05", "mdd_scale", (-49/10), none, none, none, none, (some (0)), (some (0)), (some (3645833333333333/5000000000000000)), (some [("constipation", (1/16)), ("diarrhoea", (1/16)), ("dizziness", (208333/1000000)), ("headache", (83333/1000000)), ("nausea", (166667/1000000))]), (some (1/20)), true, (some (18)), (some (65)), (some (6)), none, "axs-05", "bupropion"⟩, armIntake⟩,
    none⟩

/-- NCT03631706: M7824. -/
def arm565 : Arm :=
  ⟨565, 3631706, ⟨⟨"NCT03631706|M7824", "nsclc_pfs", (-41/10), none, none, none, none, (some (90/151)), (some (61/152)), (some (9271523178807947/10000000000000000)), (some [("constipation", (2649/25000)), ("diarrhoea", (7947/50000)), ("dizziness", (7947/100000)), ("fatigue", (7947/40000)), ("headache", (18543/200000)), ("nausea", (31457/250000)), ("rash", (317881/1000000)), ("vomiting", (18543/200000))]), (some (1/20)), true, (some (18)), none, none, (some (-1)), "m7824", "pembrolizumab"⟩, armIntake⟩,
    none⟩

/-- NCT03640312: QUARTET LDQT. -/
def arm566 : Arm :=
  ⟨566, 3640312, ⟨⟨"NCT03640312|QUARTET LDQT", "htn_sbp", (239/50), (some false), (some false), (some (-537/50)), (some (59/50)), (some (1/16)), (some (0)), (some (5/8)), (some [("constipation", (1/32)), ("diarrhoea", (3/32)), ("dizziness", (1/8)), ("fatigue", (1/16)), ("headache", (5/32)), ("nausea", (0)), ("rash", (1/32)), ("vomiting", (1/32))]), (some (0)), true, (some (18)), none, (some (12)), (some (243/50)), "quartet ldqt", "candesartan"⟩, armIntake⟩,
    none⟩

/-- NCT03663205: Tislelizumab + Platinum + Pemetrexed. -/
def arm567 : Arm :=
  ⟨567, 3663205, ⟨⟨"NCT03663205|Tislelizumab + Platinum + Pemetrexed", "nsclc_pfs", (21/10), (some true), (some true), (some (93/200)), (some (114/125)), (some (33/74)), (some (5/22)), (some (1)), (some [("constipation", (256757/1000000)), ("diarrhoea", (3491/25000)), ("dizziness", (3491/25000)), ("fatigue", (991/20000)), ("headache", (58559/1000000)), ("nausea", (90991/200000)), ("rash", (43919/250000)), ("vomiting", (279279/1000000))]), (some (3/100)), true, (some (18)), (some (75)), none, (some (13/10)), "carboplatin+cisplatin+pemetrexed+tislelizumab", "carboplatin+cisplatin+pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT03689374: Semaglutide. -/
def arm568 : Arm :=
  ⟨568, 3689374, ⟨⟨"NCT03689374|Semaglutide", "t2d_hba1c", (3/10), (some true), (some true), (some (-19/50)), (some (-1/5)), (some (65/874)), (some (7/72)), (some (2574370709382151/10000000000000000)), (some [("diarrhoea", (74371/1000000)), ("nausea", (147597/1000000)), ("vomiting", (7151/125000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (71/10)), "insulin glargine u100+semaglutide", "insulin aspart+insulin glargine u100"⟩, armIntake⟩,
    none⟩

/-- NCT03730662: 10 mg Tirzepatide. -/
def arm569 : Arm :=
  ⟨569, 3730662, ⟨⟨"NCT03730662|10 mg Tirzepatide", "t2d_hba1c", (99/100), none, none, none, none, (some (27/164)), (some (193/1000)), (some (4817073170731707/10000000000000000)), (some [("constipation", (42683/1000000)), ("diarrhoea", (198171/1000000)), ("nausea", (32317/200000)), ("vomiting", (82317/1000000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (57/5)), "tirzepatide", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT03730662: 15 mg Tirzepatide. -/
def arm570 : Arm :=
  ⟨570, 3730662, ⟨⟨"NCT03730662|15 mg Tirzepatide", "t2d_hba1c", (57/50), none, none, none, none, (some (41/338)), (some (193/1000)), (some (5443786982248521/10000000000000000)), (some [("constipation", (2071/50000)), ("diarrhoea", (43787/200000)), ("nausea", (56213/250000)), ("vomiting", (85799/1000000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (68/5)), "tirzepatide", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT03734029: Trastuzumab deruxtecan. -/
def arm571 : Arm :=
  ⟨571, 3734029, ⟨⟨"NCT03734029|Trastuzumab deruxtecan", "breast_pfs", (47/10), (some true), (some true), (some (1003/2500)), (some (1611/2500)), (some (103/371)), (some (1/4)), (some (9865229110512129/10000000000000000)), (some [("constipation", (41779/125000)), ("diarrhoea", (134771/500000)), ("dizziness", (86253/1000000)), ("fatigue", (18531/62500)), ("headache", (142857/1000000)), ("nausea", (189353/250000)), ("rash", (6469/100000)), ("vomiting", (199461/500000))]), (some (1/20)), true, (some (18)), none, none, (some (32/5)), "trastuzumab deruxtecan", "capecitabine+eribulin+gemcitabine+nab-paclitaxel+paclitaxel"⟩, armIntake⟩,
    none⟩

/-- NCT03737240: IDegLira. -/
def arm572 : Arm :=
  ⟨572, 3737240, ⟨⟨"NCT03737240|IDegLira", "t2d_hba1c", (9/50), none, none, none, none, (some (7/36)), (some (12/73)), (some (4166666666666667/10000000000000000)), (some [("diarrhoea", (111111/1000000)), ("nausea", (3/8)), ("vomiting", (1/8))]), (some (0)), true, (some (18)), (some (80)), (some (26)), none, "ideglira", "insulin aspart+insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT03738215: Cariprazine 1.5 mg/Day + ADT. -/
def arm573 : Arm :=
  ⟨573, 3738215, ⟨⟨"NCT03738215|Cariprazine 1.5 mg/Day + ADT", "mdd_scale", (13/5), (some true), (some true), (some (-417/100)), (some (-89/100)), (some (1/84)), (some (2/253)), (some (1349206349206349/5000000000000000)), (some [("headache", (47619/500000)), ("nausea", (15873/200000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "cariprazine", ""⟩, armIntake⟩,
    none⟩

/-- NCT03738215: Cariprazine 3 mg/Day + ADT. -/
def arm574 : Arm :=
  ⟨574, 3738215, ⟨⟨"NCT03738215|Cariprazine 3 mg/Day + ADT", "mdd_scale", (8/5), (some false), (some false), (some (-79/25)), (some (3/25)), (some (1/84)), (some (2/253)), (some (12301587301587301/50000000000000000)), (some [("headache", (43651/1000000)), ("nausea", (15873/250000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "cariprazine", ""⟩, armIntake⟩,
    none⟩

/-- NCT03739203: Cariprazine 1.5 mg/day + ADT. -/
def arm575 : Arm :=
  ⟨575, 3739203, ⟨⟨"NCT03739203|Cariprazine 1.5 mg/day + ADT", "mdd_scale", (2/5), (some false), (some false), (some (-21/10)), (some (137/100)), (some (3/250)), (some (1/125)), (some (7/25)), (some [("headache", (12/125)), ("nausea", (7/125))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "antidepressant therapy+cariprazine", "antidepressant therapy"⟩, armIntake⟩,
    none⟩

/-- NCT03739203: Cariprazine 3 mg/day + ADT. -/
def arm576 : Arm :=
  ⟨576, 3739203, ⟨⟨"NCT03739203|Cariprazine 3 mg/day + ADT", "mdd_scale", (7/5), (some false), (some false), (some (-311/100)), (some (19/50)), (some (1/251)), (some (1/125)), (some (846613545816733/2500000000000000)), (some [("headache", (10757/100000)), ("nausea", (12749/200000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "antidepressant therapy+cariprazine", "antidepressant therapy"⟩, armIntake⟩,
    none⟩

/-- NCT03778931: Elacestrant. -/
def arm577 : Arm :=
  ⟨577, 3778931, ⟨⟨"NCT03778931|Elacestrant", "breast_pfs", (191/100), (some true), (some true), (some (387/1000)), (some (96/125)), (some (29/237)), (some (5/46)), (some (9071729957805907/10000000000000000)), (some [("constipation", (122363/1000000)), ("diarrhoea", (139241/1000000)), ("fatigue", (189873/1000000)), ("headache", (122363/1000000)), ("nausea", (350211/1000000)), ("vomiting", (189873/1000000))]), (some (1/20)), true, (some (18)), none, none, none, "elacestrant", "standard of care"⟩, armIntake⟩,
    none⟩

/-- NCT03853707: Arm A (ipatasertib, carboplatin, paclitaxel). -/
def arm578 : Arm :=
  ⟨578, 3853707, ⟨⟨"NCT03853707|Arm A (ipatasertib, carboplatin, paclitaxel)", "breast_pfs", (9/10), none, none, none, none, (some (1/5)), (some (1/3)), (some (1)), (some [("constipation", (7/10)), ("diarrhoea", (9/10)), ("dizziness", (1/10)), ("fatigue", (3/5)), ("headache", (1/5)), ("nausea", (4/5)), ("vomiting", (3/10))]), (some (0)), true, (some (18)), none, none, (some (-29/5)), "carboplatin+ipatasertib+paclitaxel+quality-of-life assessment+questionnaire administration", "carboplatin+ipatasertib+quality-of-life assessment+questionnaire administration"⟩, armIntake⟩,
    none⟩

/-- NCT03853707: Arm C (ipatasertib, capecitabine, atezolizumab). -/
def arm579 : Arm :=
  ⟨579, 3853707, ⟨⟨"NCT03853707|Arm C (ipatasertib, capecitabine, atezolizumab)", "breast_pfs", (43/10), none, none, none, none, (some (1/6)), (some (1/3)), (some (1)), (some [("constipation", (1/2)), ("diarrhoea", (666667/1000000)), ("dizziness", (333333/1000000)), ("fatigue", (1)), ("headache", (333333/1000000)), ("nausea", (833333/1000000)), ("vomiting", (333333/1000000))]), (some (0)), true, (some (18)), none, none, none, "atezolizumab+capecitabine+ipatasertib+quality-of-life assessment+questionnaire administration", "carboplatin+ipatasertib+quality-of-life assessment+questionnaire administration"⟩, armIntake⟩,
    none⟩

/-- NCT03861052: 10 mg Tirzepatide. -/
def arm580 : Arm :=
  ⟨580, 3861052, ⟨⟨"NCT03861052|10 mg Tirzepatide", "t2d_hba1c", (63/50), (some true), (some true), (some (-29/20)), (some (-27/25)), (some (5/79)), (some (14/159)), (some (3829113924050633/5000000000000000)), (some [("constipation", (35443/200000)), ("diarrhoea", (2769/31250)), ("dizziness", (6329/250000)), ("fatigue", (0)), ("headache", (50633/1000000)), ("nausea", (196203/1000000)), ("rash", (6329/500000)), ("vomiting", (50633/1000000))]), (some (0)), true, (some (20)), none, (some (52)), (some (8)), "tirzepatide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03861052: 15 mg Tirzepatide. -/
def arm581 : Arm :=
  ⟨581, 3861052, ⟨⟨"NCT03861052|15 mg Tirzepatide", "t2d_hba1c", (153/100), (some true), (some true), (some (-171/100)), (some (-27/20)), (some (7/160)), (some (14/159)), (some (67/80)), (some [("constipation", (11/80)), ("diarrhoea", (9/80)), ("dizziness", (7/160)), ("fatigue", (3/160)), ("headache", (1/80)), ("nausea", (1/5)), ("rash", (1/160)), ("vomiting", (19/160))]), (some (0)), true, (some (20)), none, (some (52)), (some (51/5)), "tirzepatide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03861052: 5 mg Tirzepatide. -/
def arm582 : Arm :=
  ⟨582, 3861052, ⟨⟨"NCT03861052|5 mg Tirzepatide", "t2d_hba1c", (27/25), (some true), (some true), (some (-127/100)), (some (-9/10)), (some (8/159)), (some (14/159)), (some (514937106918239/625000000000000)), (some [("constipation", (150943/1000000)), ("diarrhoea", (169811/1000000)), ("dizziness", (12579/1000000)), ("fatigue", (6289/1000000)), ("headache", (25157/500000)), ("nausea", (119497/1000000)), ("rash", (6289/1000000)), ("vomiting", (81761/1000000))]), (some (0)), true, (some (20)), none, (some (52)), (some (53/10)), "tirzepatide", "dulaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03866174: Psilocybin. -/
def arm583 : Arm :=
  ⟨583, 3866174, ⟨⟨"NCT03866174|Psilocybin", "mdd_scale", (123/10), (some true), (some true), (some (-35/2)), (some (-36/5)), (some (0)), (some (0)), (some (43/50)), (some [("dizziness", (3/25)), ("fatigue", (1/10)), ("headache", (33/50)), ("nausea", (12/25)), ("vomiting", (3/50))]), (some (1/20)), true, (some (21)), (some (65)), (some (6142857/1000000)), none, "psilocybin+set and setting  protocol", "niacin+set and setting  protocol"⟩, armIntake⟩,
    none⟩

/-- NCT03875092: Pembrolizumab + Chemotherapy. -/
def arm584 : Arm :=
  ⟨584, 3875092, ⟨⟨"NCT03875092|Pembrolizumab + Chemotherapy", "nsclc_pfs", (41/10), (some true), (some true), (some (6/25)), (some (13/25)), (some (7/13)), (some (5/19)), (some (1)), (some [("constipation", (123077/500000)), ("diarrhoea", (169231/1000000)), ("fatigue", (76923/1000000)), ("headache", (3077/200000)), ("nausea", (369231/1000000)), ("rash", (123077/500000)), ("vomiting", (230769/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (87/5)), "carboplatin+paclitaxel+pembrolizumab", "carboplatin+paclitaxel"⟩, armIntake⟩,
    some ⟨⟨"NCT03875092|Pembrolizumab + Chemotherapy", "nsclc_pfs", (41/10), (some true), (some true), (some (6/25)), (some (13/25)), (some (7/13)), (some (11/30)), (some (1)), (some [("constipation", (123077/500000)), ("diarrhoea", (169231/1000000)), ("fatigue", (76923/1000000)), ("headache", (3077/200000)), ("nausea", (369231/1000000)), ("rash", (123077/500000)), ("vomiting", (230769/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (87/5)), "carboplatin+paclitaxel+pembrolizumab", "carboplatin+paclitaxel"⟩, fixedIntake⟩⟩

/-- NCT03882970: 10 mg Tirzepatide. -/
def arm585 : Arm :=
  ⟨585, 3882970, ⟨⟨"NCT03882970|10 mg Tirzepatide", "t2d_hba1c", (43/50), (some true), (some true), (some (-1)), (some (-18/25)), (some (1/18)), (some (11/180)), (some (4361111111111111/10000000000000000)), (some [("diarrhoea", (163889/1000000)), ("nausea", (9/40)), ("vomiting", (23611/250000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (13)), "tirzepatide", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT03882970: 15 mg Tirzepatide. -/
def arm586 : Arm :=
  ⟨586, 3882970, ⟨⟨"NCT03882970|15 mg Tirzepatide", "t2d_hba1c", (103/100), (some true), (some true), (some (-117/100)), (some (-9/10)), (some (26/359)), (some (11/180)), (some (4986072423398329/10000000000000000)), (some [("diarrhoea", (155989/1000000)), ("nausea", (236769/1000000)), ("vomiting", (100279/1000000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (76/5)), "tirzepatide", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT03901339: Sacituzumab Govitecan-hziy. -/
def arm587 : Arm :=
  ⟨587, 3901339, ⟨⟨"NCT03901339|Sacituzumab Govitecan-hziy", "breast_pfs", (3/2), (some true), (some true), (some (263/500)), (some (203/250)), (some (37/134)), (some (16/83)), (some (2462686567164179/2500000000000000)), (some [("constipation", (69403/200000)), ("diarrhoea", (608209/1000000)), ("dizziness", (85821/1000000)), ("fatigue", (197761/500000)), ("headache", (164179/1000000)), ("nausea", (585821/1000000)), ("rash", (5597/62500)), ("vomiting", (9403/40000))]), (some (1/20)), true, (some (18)), none, none, (some (33/10)), "sacituzumab govitecan-hziy", "capecitabine+eribulin+gemcitabine+vinorelbine"⟩, armIntake⟩,
    none⟩

/-- NCT03950674: Pembrolizumab with Pemetrexed and Platinum Chemotherapy Followed by Pembrolizumab and Pemetrexed. -/
def arm588 : Arm :=
  ⟨588, 3950674, ⟨⟨"NCT03950674|Pembrolizumab with Pemetrexed and Platinum Chemotherapy Followed by Pembrolizumab and Pemetrexed", "nsclc_pfs", (47/5), (some false), (some false), (some (27/100)), (some (71/50)), (some (9/25)), (some (2/5)), (some (1)), (some [("constipation", (16/25)), ("diarrhoea", (8/25)), ("dizziness", (1/25)), ("fatigue", (4/25)), ("headache", (1/25)), ("nausea", (18/25)), ("rash", (6/25)), ("vomiting", (2/25))]), (some (1/20)), true, (some (18)), none, none, none, "carboplatin+cisplatin+dexamethasone+folic acid 350-1000 \u03bcg+pembrolizumab+pemetrexed+vitamin b12 1000 \u03bcg", "carboplatin+cisplatin+dexamethasone+folic acid 350-1000 \u03bcg+pemetrexed+saline solution+vitamin b12 1000 \u03bcg"⟩, armIntake⟩,
    none⟩

/-- NCT03952143: LY900014. -/
def arm589 : Arm :=
  ⟨589, 3952143, ⟨⟨"NCT03952143|LY900014", "t2d_hba1c", (-7/100), (some false), (some false), (some (-7/100)), (some (21/100)), (some (33/395)), (some (3/40)), (some (10632911392405063/200000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin degludec+insulin glargine+ly900014", "insulin degludec+insulin glargine+insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT03954834: 10 mg Tirzepatide. -/
def arm590 : Arm :=
  ⟨590, 3954834, ⟨⟨"NCT03954834|10 mg Tirzepatide", "t2d_hba1c", (193/100), (some true), (some true), (some (-221/100)), (some (-33/20)), (some (2/121)), (some (3/115)), (some (45454545454545453/100000000000000000)), (some [("constipation", (49587/1000000)), ("diarrhoea", (8781/62500)), ("headache", (16529/500000)), ("nausea", (132231/1000000)), ("vomiting", (24793/1000000))]), (some (1/20)), false, (some (18)), none, (some (40)), (some (71/10)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03954834: 15 mg Tirzepatide. -/
def arm591 : Arm :=
  ⟨591, 3954834, ⟨⟨"NCT03954834|15 mg Tirzepatide", "t2d_hba1c", (211/100), (some true), (some true), (some (-239/100)), (some (-183/100)), (some (1/121)), (some (3/115)), (some (2190082644628099/5000000000000000)), (some [("constipation", (16529/250000)), ("diarrhoea", (57851/500000)), ("headache", (20661/500000)), ("nausea", (90909/500000)), ("vomiting", (57851/1000000))]), (some (1/20)), false, (some (18)), none, (some (40)), (some (44/5)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03954834: 5 mg Tirzepatide. -/
def arm592 : Arm :=
  ⟨592, 3954834, ⟨⟨"NCT03954834|5 mg Tirzepatide", "t2d_hba1c", (191/100), (some true), (some true), (some (-109/50)), (some (-163/100)), (some (5/121)), (some (3/115)), (some (2066115702479339/5000000000000000)), (some [("constipation", (57851/1000000)), ("diarrhoea", (57851/500000)), ("headache", (20661/500000)), ("nausea", (57851/500000)), ("vomiting", (16529/500000))]), (some (1/20)), false, (some (18)), none, (some (40)), (some (63/10)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT03962738: 200 mg Lasmiditan. -/
def arm593 : Arm :=
  ⟨593, 3962738, ⟨⟨"NCT03962738|200 mg Lasmiditan", "migraine_painfree", (121/5), (some true), (some true), (some (217/100)), (some (277/50)), (some (0)), (some (0)), (some (8076923076923077/10000000000000000)), (some [("constipation", (1099/200000)), ("diarrhoea", (27473/1000000)), ("dizziness", (1/2)), ("fatigue", (19231/500000)), ("headache", (1099/200000)), ("nausea", (10989/125000)), ("vomiting", (10989/1000000))]), (some (0)), false, (some (18)), none, (some (2381/200000)), (some (116/5)), "lasmiditan", ""⟩, armIntake⟩,
    none⟩

/-- NCT03976375: Pembrolizumab+Lenvatinib. -/
def arm594 : Arm :=
  ⟨594, 3976375, ⟨⟨"NCT03976375|Pembrolizumab+Lenvatinib", "nsclc_pfs", (7/5), (some false), (some false), (some (7/10)), (some (28/25)), (some (99/181)), (some (22/59)), (some (4696132596685083/5000000000000000)), (some [("constipation", (149171/1000000)), ("diarrhoea", (10221/25000)), ("dizziness", (26243/250000)), ("fatigue", (58011/250000)), ("headache", (110497/1000000)), ("nausea", (110497/500000)), ("rash", (110497/1000000)), ("vomiting", (171271/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-7/10)), "lenvatinib+pembrolizumab", "docetaxel"⟩, armIntake⟩,
    none⟩

/-- NCT03980483: GSK3196165 150mg + MTX. -/
def arm595 : Arm :=
  ⟨595, 3980483, ⟨⟨"NCT03980483|GSK3196165 150mg + MTX", "ra_acr20", (-127/10), none, none, none, none, (some (13/170)), (some (23/273)), (some (5372549019607843/20000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (12)), (some (-147/10)), "gsk3196165", "tofacitinib"⟩, armIntake⟩,
    none⟩

/-- NCT03980483: GSK3196165 90mg + MTX. -/
def arm596 : Arm :=
  ⟨596, 3980483, ⟨⟨"NCT03980483|GSK3196165 90mg + MTX", "ra_acr20", (-89/10), none, none, none, none, (some (11/171)), (some (23/273)), (some (2475633528265107/10000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (12)), (some (-119/10)), "gsk3196165", "tofacitinib"⟩, armIntake⟩,
    none⟩

/-- NCT03987919: 10 mg Tirzepatide. -/
def arm597 : Arm :=
  ⟨597, 3987919, ⟨⟨"NCT03987919|10 mg Tirzepatide", "t2d_hba1c", (51/100), (some true), (some true), (some (-16/25)), (some (-19/50)), (some (25/469)), (some (13/469)), (some (19936034115138593/50000000000000000)), (some [("constipation", (5597/125000)), ("diarrhoea", (164179/1000000)), ("nausea", (95949/500000)), ("vomiting", (20789/250000))]), (some (1/20)), true, (some (18)), none, (some (40)), (some (41/10)), "tirzepatide", "semaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT03987919: 15 mg Tirzepatide. -/
def arm598 : Arm :=
  ⟨598, 3987919, ⟨⟨"NCT03987919|15 mg Tirzepatide", "t2d_hba1c", (3/5), (some true), (some true), (some (-73/100)), (some (-47/100)), (some (27/470)), (some (13/469)), (some (1074468085106383/2500000000000000)), (some [("constipation", (44681/1000000)), ("diarrhoea", (69149/500000)), ("nausea", (221277/1000000)), ("vomiting", (6117/62500))]), (some (1/20)), true, (some (18)), none, (some (40)), (some (31/5)), "tirzepatide", "semaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT04039503: 10 mg Tirzepatide. -/
def arm599 : Arm :=
  ⟨599, 4039503, ⟨⟨"NCT04039503|10 mg Tirzepatide", "t2d_hba1c", (83/50), (some true), (some true), (some (-47/25)), (some (-143/100)), (some (13/119)), (some (1/12)), (some (5042016806722689/10000000000000000)), (some [("constipation", (67227/1000000)), ("diarrhoea", (2521/20000)), ("nausea", (176471/1000000)), ("vomiting", (7563/100000))]), (some (1/20)), false, (some (18)), none, (some (40)), (some (99/10)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT04039503: 15 mg Tirzepatide. -/
def arm600 : Arm :=
  ⟨600, 4039503, ⟨⟨"NCT04039503|15 mg Tirzepatide", "t2d_hba1c", (83/50), (some true), (some true), (some (-47/25)), (some (-143/100)), (some (3/40)), (some (1/12)), (some (5583333333333333/10000000000000000)), (some [("constipation", (66667/1000000)), ("diarrhoea", (208333/1000000)), ("nausea", (183333/1000000)), ("vomiting", (1/8))]), (some (1/20)), false, (some (18)), none, (some (40)), (some (63/5)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT04093752: 10 mg Tirzepatide. -/
def arm601 : Arm :=
  ⟨601, 4093752, ⟨⟨"NCT04093752|10 mg Tirzepatide", "t2d_hba1c", (149/100), (some true), (some true), (some (-169/100)), (some (-129/100)), (some (7/114)), (some (1/11)), (some (881578947368421/1000000000000000)), (some [("constipation", (74561/1000000)), ("diarrhoea", (225877/500000)), ("dizziness", (28509/500000)), ("fatigue", (100877/1000000)), ("nausea", (328947/1000000)), ("vomiting", (149123/1000000))]), (some (1/20)), true, (some (18)), none, (some (40)), (some (17/2)), "tirzepatide", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT04093752: 15 mg Tirzepatide. -/
def arm602 : Arm :=
  ⟨602, 4093752, ⟨⟨"NCT04093752|15 mg Tirzepatide", "t2d_hba1c", (77/50), (some true), (some true), (some (-87/50)), (some (-67/50)), (some (15/229)), (some (1/11)), (some (337117903930131/400000000000000)), (some [("constipation", (100437/1000000)), ("diarrhoea", (55131/125000)), ("dizziness", (104803/1000000)), ("fatigue", (18559/250000)), ("nausea", (318777/1000000)), ("vomiting", (63319/500000))]), (some (1/20)), true, (some (18)), none, (some (40)), (some (87/10)), "tirzepatide", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT04103892: Part B - CLE-100 (oral esketamine). -/
def arm603 : Arm :=
  ⟨603, 4103892, ⟨⟨"NCT04103892|Part B - CLE-100 (oral esketamine)", "mdd_scale", (63/50), (some false), (some false), (some (-23/5)), (some (209/100)), (some (0)), (some (0)), (some (642361111111111/1250000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (138889/1000000)), ("fatigue", (13889/1000000)), ("headache", (1/8)), ("nausea", (83333/1000000)), ("vomiting", (41667/1000000))]), (some (0)), false, (some (18)), (some (65)), (some (4142857/1000000)), none, "cle-100", ""⟩, armIntake⟩,
    none⟩

/-- NCT04233801: Empagliflozin 10 mg. -/
def arm604 : Arm :=
  ⟨604, 4233801, ⟨⟨"NCT04233801|Empagliflozin 10 mg", "t2d_hba1c", (99/100), (some true), (some true), (some (-32/25)), (some (-71/100)), (some (10/73)), (some (6/73)), (some (3698630136986301/10000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (2)), "empagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT04233801: Empagliflozin 25 mg. -/
def arm605 : Arm :=
  ⟨605, 4233801, ⟨⟨"NCT04233801|Empagliflozin 25 mg", "t2d_hba1c", (99/100), (some true), (some true), (some (-63/50)), (some (-7/10)), (some (7/73)), (some (6/73)), (some (3698630136986301/10000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (33/25)), "empagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT04244253: OPC-64005 10 mg. -/
def arm606 : Arm :=
  ⟨606, 4244253, ⟨⟨"NCT04244253|OPC-64005 10 mg", "mdd_scale", (-1/5), none, none, none, none, (some (0)), (some (1/121)), (some (11290322580645161/50000000000000000)), (some [("headache", (16129/250000)), ("nausea", (0)), ("rash", (16129/250000))]), (some (1/20)), false, (some (20)), (some (64)), (some (1)), none, "opc-64005", ""⟩, armIntake⟩,
    none⟩

/-- NCT04244253: OPC-64005 20 mg. -/
def arm607 : Arm :=
  ⟨607, 4244253, ⟨⟨"NCT04244253|OPC-64005 20 mg", "mdd_scale", (-1/2), (some false), (some false), (some (-33/10)), (some (1)), (some (2/121)), (some (1/121)), (some (490702479338843/3125000000000000)), (some [("headache", (49587/1000000)), ("nausea", (57851/1000000)), ("rash", (1033/125000))]), (some (1/20)), false, (some (20)), (some (64)), (some (1)), none, "opc-64005", ""⟩, armIntake⟩,
    none⟩

/-- NCT04285515: Lumateperone 42mg. -/
def arm608 : Arm :=
  ⟨608, 4285515, ⟨⟨"NCT04285515|Lumateperone 42mg", "mdd_scale", (57/10), (some true), (some true), (some (-38/5)), (some (-96/25)), (some (0)), (some (1/241)), (some (7/20)), (some [("dizziness", (116667/1000000)), ("headache", (154167/1000000)), ("nausea", (79167/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (6142857/1000000)), none, "lumateperone", ""⟩, armIntake⟩,
    none⟩

/-- NCT04294810: Tiragolumab + Atezolizumab. -/
def arm609 : Arm :=
  ⟨609, 4294810, ⟨⟨"NCT04294810|Tiragolumab + Atezolizumab", "nsclc_pfs", (29/20), (some true), (some true), (some (63/100)), (some (97/100)), (some (5/13)), (some (1/4)), (some (9230769230769231/10000000000000000)), (some [("constipation", (23077/200000)), ("diarrhoea", (14423/250000)), ("dizziness", (14423/250000)), ("fatigue", (14423/250000)), ("headache", (0)), ("nausea", (48077/500000)), ("rash", (269231/1000000)), ("vomiting", (14423/250000))]), (some (1/20)), false, (some (18)), none, none, (some (157/25)), "atezolizumab+tiragolumab", "atezolizumab"⟩, armIntake⟩,
    some ⟨⟨"NCT04294810|Tiragolumab + Atezolizumab", "nsclc_pfs", (29/20), (some true), (some true), (some (63/100)), (some (97/100)), (some (39/89)), (some (108/263)), (some (8951310861423221/10000000000000000)), (some [("constipation", (127341/1000000)), ("diarrhoea", (93633/1000000)), ("dizziness", (29963/1000000)), ("fatigue", (2397/20000)), ("headache", (2809/62500)), ("nausea", (134831/1000000)), ("rash", (31367/125000)), ("vomiting", (29963/1000000))]), (some (1/20)), false, (some (18)), none, none, (some (157/25)), "atezolizumab+tiragolumab", "atezolizumab"⟩, fixedIntake⟩⟩

/-- NCT04345471: MD-120 100 mg. -/
def arm610 : Arm :=
  ⟨610, 4345471, ⟨⟨"NCT04345471|MD-120 100 mg", "mdd_scale", (3/2), (some false), (some false), (some (-33/10)), (some (2/5)), (some (1/102)), (some (1/102)), (some (696078431372549/2000000000000000)), (some [("dizziness", (73529/1000000)), ("headache", (17157/500000)), ("nausea", (171569/1000000))]), (some (1/20)), false, (some (20)), none, (some (8)), none, "desvenlafaxine", ""⟩, armIntake⟩,
    none⟩

/-- NCT04345471: MD-120 50 mg. -/
def arm611 : Arm :=
  ⟨611, 4345471, ⟨⟨"NCT04345471|MD-120 50 mg", "mdd_scale", (7/10), (some false), (some false), (some (-5/2)), (some (6/5)), (some (3/206)), (some (1/102)), (some (8131067961165049/25000000000000000)), (some [("dizziness", (7767/100000)), ("headache", (4551/62500)), ("nausea", (32767/250000))]), (some (1/20)), false, (some (20)), none, (some (8)), none, "desvenlafaxine", ""⟩, armIntake⟩,
    none⟩

/-- NCT04450394: LY3209590 Algorithm 1 (Paper). -/
def arm612 : Arm :=
  ⟨612, 4450394, ⟨⟨"NCT04450394|LY3209590 Algorithm 1 (Paper)", "t2d_hba1c", (-3/50), none, none, none, none, (some (2/43)), (some (4/135)), (some (13953488372093023/100000000000000000)), (some [("constipation", (969/62500)), ("diarrhoea", (2907/125000)), ("nausea", (2907/125000))]), (some (1/20)), true, (some (18)), (some (75)), (some (26)), none, "ly3209590", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT04460885: Insulin icodec. -/
def arm613 : Arm :=
  ⟨613, 4460885, ⟨⟨"NCT04460885|Insulin icodec", "t2d_hba1c", (1/5), (some true), (some true), (some (-9/25)), (some (-3/100)), (some (16/123)), (some (71/492)), (some (4491869918699187/10000000000000000)), (some [("diarrhoea", (19817/250000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (-23/50)), "insulin icodec", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT04479852: SP-624. -/
def arm614 : Arm :=
  ⟨614, 4479852, ⟨⟨"NCT04479852|SP-624", "mdd_scale", (9/5), (some false), (some false), (some (-41/10)), (some (1/2)), (some (0)), (some (1/78)), (some (1358695652173913/6250000000000000)), (some [("diarrhoea", (55901/1000000)), ("dizziness", (4969/200000)), ("headache", (16149/200000)), ("nausea", (55901/1000000))]), (some (1/50)), false, (some (18)), (some (65)), (some (4)), (some (6/5)), "sp-624", ""⟩, armIntake⟩,
    none⟩

/-- NCT04513925: Atezolizumab + Tiragolumab. -/
def arm615 : Arm :=
  ⟨615, 4513925, ⟨⟨"NCT04513925|Atezolizumab + Tiragolumab", "nsclc_pfs", (69/25), (some false), (some false), (some (3/4)), (some (123/100)), (some (134/407)), (some (19/59)), (some (8722358722358723/10000000000000000)), (some [("constipation", (7371/125000)), ("diarrhoea", (31941/500000)), ("fatigue", (125307/1000000)), ("headache", (22113/500000)), ("nausea", (22113/500000)), ("rash", (41769/200000))]), (some (1/20)), true, (some (18)), none, none, none, "atezolizumab+tiragolumab", "durvalumab"⟩, armIntake⟩,
    none⟩

/-- NCT04518293: GMRx2. -/
def arm616 : Arm :=
  ⟨616, 4518293, ⟨⟨"NCT04518293|GMRx2", "htn_sbp", (27/5), (some true), (some true), (some (-3387/500)), (some (-4107/1000)), (some (22/551)), (some (11/282)), (some (2776769509981851/5000000000000000)), (some [("dizziness", (50817/1000000)), ("fatigue", (0)), ("headache", (27223/500000))]), (some (1/500)), true, (some (18)), none, (some (12)), (some (19/5)), "telmisartan", "telmisartan"⟩, armIntake⟩,
    none⟩

/-- NCT04521478: 125 mg BI 1358894. -/
def arm617 : Arm :=
  ⟨617, 4521478, ⟨⟨"NCT04521478|125 mg BI 1358894", "mdd_scale", (-3/2), none, none, none, none, (some (1/75)), (some (7/128)), (some (4533333333333333/10000000000000000)), (some [("dizziness", (53333/1000000)), ("fatigue", (53333/1000000)), ("headache", (173333/1000000)), ("rash", (13333/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1358894", ""⟩, armIntake⟩,
    none⟩

/-- NCT04521478: 25 mg BI 1358894. -/
def arm618 : Arm :=
  ⟨618, 4521478, ⟨⟨"NCT04521478|25 mg BI 1358894", "mdd_scale", (-11/5), none, none, none, none, (some (2/39)), (some (7/128)), (some (5641025641025641/10000000000000000)), (some [("dizziness", (76923/500000)), ("fatigue", (76923/1000000)), ("headache", (25641/250000)), ("rash", (25641/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1358894", ""⟩, armIntake⟩,
    none⟩

/-- NCT04521478: 5 mg BI 1358894. -/
def arm619 : Arm :=
  ⟨619, 4521478, ⟨⟨"NCT04521478|5 mg BI 1358894", "mdd_scale", (-3/5), none, none, none, none, (some (0)), (some (7/128)), (some (1111111111111111/2500000000000000)), (some [("dizziness", (13889/250000)), ("fatigue", (138889/1000000)), ("headache", (1/4)), ("rash", (13889/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1358894", ""⟩, armIntake⟩,
    none⟩

/-- NCT04521478: 75 mg BI 1358894. -/
def arm620 : Arm :=
  ⟨620, 4521478, ⟨⟨"NCT04521478|75 mg BI 1358894", "mdd_scale", (-11/5), none, none, none, none, (some (2/39)), (some (7/128)), (some (3076923076923077/5000000000000000)), (some [("dizziness", (25641/500000)), ("fatigue", (25641/500000)), ("headache", (25641/250000)), ("rash", (25641/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1358894", ""⟩, armIntake⟩,
    none⟩

/-- NCT04533529: Seltorexant. -/
def arm621 : Arm :=
  ⟨621, 4533529, ⟨⟨"NCT04533529|Seltorexant", "mdd_scale", (12/5), (some true), (some true), (some (-453/100)), (some (-37/50)), (some (0)), (some (0)), (some (2666666666666667/100000000000000000)), (some [("headache", (11111/500000))]), (some (1/20)), false, (some (18)), (some (74)), (some (6142857/1000000)), none, "seltorexant", ""⟩, armIntake⟩,
    some ⟨⟨"NCT04533529|Seltorexant", "mdd_scale", (12/5), (some true), (some true), (some (-453/100)), (some (-37/50)), (some (1/283)), (some (1/303)), (some (7420494699646643/50000000000000000)), (some [("headache", (88339/1000000))]), (some (1/20)), false, (some (18)), (some (74)), (some (6142857/1000000)), none, "seltorexant", ""⟩, fixedIntake⟩⟩

/-- NCT04656652: DS-1062a 6.0 mg/kg. -/
def arm622 : Arm :=
  ⟨622, 4656652, ⟨⟨"NCT04656652|DS-1062a 6.0 mg/kg", "nsclc_pfs", (7/10), none, none, none, none, (some (92/297)), (some (111/290)), (some (1148989898989899/1250000000000000)), (some [("constipation", (97643/500000)), ("diarrhoea", (63973/500000)), ("fatigue", (10101/62500)), ("headache", (23569/250000)), ("nausea", (23569/62500)), ("rash", (3367/25000)), ("vomiting", (158249/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (11/10)), "ds-1062a", "docetaxel"⟩, armIntake⟩,
    none⟩

/-- NCT04688164: REL-1017. -/
def arm623 : Arm :=
  ⟨623, 4688164, ⟨⟨"NCT04688164|REL-1017", "mdd_scale", (11/5), none, none, none, none, (some (3/113)), (some (0)), (some (752212389380531/2500000000000000)), (some [("constipation", (26549/1000000)), ("diarrhoea", (5531/125000)), ("dizziness", (61947/1000000)), ("headache", (28761/250000)), ("nausea", (17699/250000))]), (some (1/20)), false, (some (18)), (some (65)), (some (4)), none, "rel-1017", ""⟩, armIntake⟩,
    none⟩

/-- NCT04725188: Arm 1: Pembrolizumab/Vibostolimab coformulation + Docetaxel. -/
def arm624 : Arm :=
  ⟨624, 4725188, ⟨⟨"NCT04725188|Arm 1: Pembrolizumab/Vibostolimab coformulation + Docetaxel", "nsclc_pfs", (12/5), (some false), (some false), (some (53/100)), (some (113/100)), (some (48/85)), (some (37/83)), (some (9764705882352941/10000000000000000)), (some [("constipation", (117647/500000)), ("diarrhoea", (182353/500000)), ("fatigue", (152941/500000)), ("headache", (7353/125000)), ("nausea", (282353/1000000)), ("rash", (32353/125000)), ("vomiting", (17647/125000))]), (some (1/20)), true, (some (18)), none, none, (some (7/5)), "docetaxel+pembrolizumab/vibostolimab coformulation", "docetaxel"⟩, armIntake⟩,
    none⟩

/-- NCT04760626: Insulin icodec with DoseGuide. -/
def arm625 : Arm :=
  ⟨625, 4760626, ⟨⟨"NCT04760626|Insulin icodec with DoseGuide", "t2d_hba1c", (37/100), (some true), (some true), (some (-33/50)), (some (-9/100)), (some (45/542)), (some (57/538)), (some (7933579335793357/100000000000000000)), (some []), (some (1/20)), true, none, none, (some (52)), none, "insulin icodec", "insulin degludec+insulin glargine 100u/ml+insulin glargine 300u/ml"⟩, armIntake⟩,
    none⟩

/-- NCT04770532: Insulin icodec. -/
def arm626 : Arm :=
  ⟨626, 4770532, ⟨⟨"NCT04770532|Insulin icodec", "t2d_hba1c", (11/50), (some true), (some true), (some (-37/100)), (some (-2/25)), (some (11/131)), (some (16/263)), (some (2385496183206107/12500000000000000)), (some [("diarrhoea", (10687/200000)), ("headache", (10687/200000))]), (some (1/20)), true, none, none, (some (26)), (some (-17/10)), "insulin icodec", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT04867785: 12 mg LY3437943 (2 mg). -/
def arm627 : Arm :=
  ⟨627, 4867785, ⟨⟨"NCT04867785|12 mg LY3437943 (2 mg)", "t2d_hba1c", (49/25), (some true), (some true), (some (-243/100)), (some (-3/2)), (some (1/23)), (some (1/15)), (some (1358695652173913/2500000000000000)), (some [("constipation", (13587/125000)), ("diarrhoea", (76087/500000)), ("dizziness", (21739/500000)), ("fatigue", (65217/1000000)), ("headache", (21739/1000000)), ("nausea", (48913/250000)), ("vomiting", (13587/125000))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (549/50)), "ly3437943", ""⟩, armIntake⟩,
    none⟩

/-- NCT04867785: 4 mg LY3437943 (2 mg). -/
def arm628 : Arm :=
  ⟨628, 4867785, ⟨⟨"NCT04867785|4 mg LY3437943 (2 mg)", "t2d_hba1c", (67/50), (some true), (some true), (some (-46/25)), (some (-17/20)), (some (1/23)), (some (1/15)), (some (391304347826087/1000000000000000)), (some [("constipation", (86957/1000000)), ("diarrhoea", (86957/1000000)), ("dizziness", (86957/1000000)), ("fatigue", (21739/500000)), ("headache", (21739/500000)), ("nausea", (86957/1000000)), ("vomiting", (21739/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (441/100)), "ly3437943", ""⟩, armIntake⟩,
    none⟩

/-- NCT04867785: 4 mg LY3437943 (4 mg). -/
def arm629 : Arm :=
  ⟨629, 4867785, ⟨⟨"NCT04867785|4 mg LY3437943 (4 mg)", "t2d_hba1c", (5/4), (some true), (some true), (some (-37/20)), (some (-13/20)), (some (1/12)), (some (1/15)), (some (3541666666666667/5000000000000000)), (some [("constipation", (166667/1000000)), ("diarrhoea", (1/4)), ("dizziness", (83333/1000000)), ("fatigue", (83333/1000000)), ("headache", (41667/1000000)), ("nausea", (1/4)), ("vomiting", (0))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (339/50)), "ly3437943", ""⟩, armIntake⟩,
    none⟩

/-- NCT04867785: 8 mg LY3437943 (2 mg). -/
def arm630 : Arm :=
  ⟨630, 4867785, ⟨⟨"NCT04867785|8 mg LY3437943 (2 mg)", "t2d_hba1c", (97/50), (some true), (some true), (some (-61/25)), (some (-143/100)), (some (1/13)), (some (1/15)), (some (3076923076923077/5000000000000000)), (some [("constipation", (23077/200000)), ("diarrhoea", (48077/250000)), ("dizziness", (19231/500000)), ("fatigue", (19231/500000)), ("headache", (23077/200000)), ("nausea", (269231/1000000)), ("vomiting", (76923/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (1013/100)), "ly3437943", ""⟩, armIntake⟩,
    none⟩

/-- NCT04867785: 8 mg LY3437943 (4 mg). -/
def arm631 : Arm :=
  ⟨631, 4867785, ⟨⟨"NCT04867785|8 mg LY3437943 (4 mg)", "t2d_hba1c", (183/100), (some true), (some true), (some (-121/50)), (some (-31/25)), (some (1/24)), (some (1/15)), (some (5/8)), (some [("constipation", (83333/1000000)), ("diarrhoea", (291667/1000000)), ("dizziness", (1/8)), ("fatigue", (1/8)), ("headache", (41667/1000000)), ("nausea", (416667/1000000)), ("vomiting", (166667/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), (some (241/20)), "ly3437943", ""⟩, armIntake⟩,
    none⟩

/-- NCT05014815: Arm A (O+T+C). -/
def arm632 : Arm :=
  ⟨632, 5014815, ⟨⟨"NCT05014815|Arm A (O+T+C)", "nsclc_pfs", (1/10), (some false), (some false), (some (37/50)), (some (133/100)), (some (7/15)), (some (37/68)), (some (9777777777777777/10000000000000000)), (some [("constipation", (333333/1000000)), ("diarrhoea", (38889/250000)), ("dizziness", (88889/1000000)), ("fatigue", (1/5)), ("headache", (88889/1000000)), ("nausea", (281481/1000000)), ("rash", (311111/1000000)), ("vomiting", (88889/500000))]), (some (3/100)), false, (some (18)), none, none, (some (6/5)), "carboplatin+cisplatin+nab paclitaxel+ociperlimab+paclitaxel+pemetrexed+tislelizumab", "carboplatin+cisplatin+nab paclitaxel+paclitaxel+pemetrexed+tislelizumab"⟩, armIntake⟩,
    none⟩

end Organum.Results

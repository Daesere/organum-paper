import Results.Raw.ArmIntake

/-!
# Results.Raw.Arms1

Trial arms with posted serious adverse event counts.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- NCT00968812: Canagliflozin 300 mg. -/
def arm165 : Arm :=
  ⟨165, 968812, ⟨⟨"NCT00968812|Canagliflozin 300 mg", "t2d_hba1c", (3/25), (some true), (some true), (some (-217/1000)), (some (-23/1000)), (some (47/485)), (some (69/482)), (some (42061855670103093/100000000000000000)), (some [("diarrhoea", (20103/250000)), ("headache", (29897/500000)), ("nausea", (5567/100000))]), (some (1/20)), true, (some (18)), (some (80)), (some (52)), none, "canagliflozin+metformin", "glimepiride+metformin"⟩, armIntake⟩,
    some ⟨⟨"NCT00968812|Canagliflozin 300 mg", "t2d_hba1c", (3/25), (some true), (some true), (some (-217/1000)), (some (-23/1000)), (some (26/485)), (some (39/482)), (some (30927835051546393/100000000000000000)), (some [("diarrhoea", (68041/1000000)), ("headache", (25773/500000)), ("nausea", (25773/500000))]), (some (1/20)), true, (some (18)), (some (80)), (some (52)), none, "canagliflozin+metformin", "glimepiride+metformin"⟩, fixedIntake⟩⟩

/-- NCT00972283: IDeg OD. -/
def arm166 : Arm :=
  ⟨166, 972283, ⟨⟨"NCT00972283|IDeg OD", "t2d_hba1c", (-3/25), none, none, none, none, (some (139/753)), (some (53/251)), (some (2968127490039841/5000000000000000)), (some [("diarrhoea", (78353/1000000)), ("headache", (9429/100000)), ("nausea", (51793/1000000)), ("vomiting", (7437/200000))]), (some (1/20)), true, (some (18)), none, (some (52)), none, "insulin aspart+insulin degludec", "insulin aspart+insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT00974090: Teneli / Teneli + SU. -/
def arm167 : Arm :=
  ⟨167, 974090, ⟨⟨"NCT00974090|Teneli / Teneli + SU", "t2d_hba1c", (1), none, none, none, none, (some (7/96)), (some (2/95)), (some (4635416666666667/5000000000000000)), (some [("constipation", (1/16)), ("diarrhoea", (41667/1000000)), ("dizziness", (0)), ("headache", (20833/1000000)), ("nausea", (10417/1000000)), ("rash", (10417/1000000))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneli / teneli + su", ""⟩, armIntake⟩,
    some ⟨⟨"NCT00974090|Teneli / Teneli + SU", "t2d_hba1c", (1), none, none, none, none, (some (0)), (some (1/49)), (some (3229166666666667/5000000000000000)), (some [("constipation", (20833/1000000)), ("diarrhoea", (1/32)), ("dizziness", (0)), ("headache", (20833/1000000)), ("nausea", (0)), ("rash", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneli / teneli + su", ""⟩, fixedIntake⟩⟩

/-- NCT00982644: IDeg OD. -/
def arm168 : Arm :=
  ⟨168, 982644, ⟨⟨"NCT00982644|IDeg OD", "t2d_hba1c", (-13/100), none, none, none, none, (some (58/383)), (some (41/257)), (some (6044386422976501/10000000000000000)), (some [("diarrhoea", (21671/200000)), ("dizziness", (4047/100000)), ("headache", (138381/1000000)), ("nausea", (2141/40000)), ("vomiting", (22193/500000))]), (some (1/20)), true, (some (18)), none, (some (52)), none, "insulin degludec", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT00995345: Dose 1: KRP-104 40 mg. -/
def arm169 : Arm :=
  ⟨169, 995345, ⟨⟨"NCT00995345|Dose 1: KRP-104 40 mg", "t2d_hba1c", (8/25), none, none, none, none, (some (2/81)), (some (1/27)), (some (3950617283950617/20000000000000000)), (some [("diarrhoea", (6173/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), none, "krp-104", ""⟩, armIntake⟩,
    none⟩

/-- NCT00995345: Dose 2: KRP-104 80 mg. -/
def arm170 : Arm :=
  ⟨170, 995345, ⟨⟨"NCT00995345|Dose 2: KRP-104 80 mg", "t2d_hba1c", (61/100), none, none, none, none, (some (1/20)), (some (1/27)), (some (1/5)), (some [("diarrhoea", (1/40))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), none, "krp-104", ""⟩, armIntake⟩,
    none⟩

/-- NCT00995345: Dose 3: KRP-104 100 mg. -/
def arm171 : Arm :=
  ⟨171, 995345, ⟨⟨"NCT00995345|Dose 3: KRP-104 100 mg", "t2d_hba1c", (31/50), none, none, none, none, (some (1/81)), (some (1/27)), (some (20987654320987653/100000000000000000)), (some [("diarrhoea", (1929/31250))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), none, "krp-104", ""⟩, armIntake⟩,
    none⟩

/-- NCT00995345: Dose 4: KRP-104 20/120mg. -/
def arm172 : Arm :=
  ⟨172, 995345, ⟨⟨"NCT00995345|Dose 4: KRP-104 20/120mg", "t2d_hba1c", (16/25), none, none, none, none, (some (1/80)), (some (1/27)), (some (19/80)), (some [("diarrhoea", (1/40))]), (some (1/20)), false, (some (18)), (some (75)), (some (24)), none, "krp-104", ""⟩, armIntake⟩,
    none⟩

/-- NCT00996658: Linagliptin. -/
def arm173 : Arm :=
  ⟨173, 996658, ⟨⟨"NCT00996658|Linagliptin", "t2d_hba1c", (57/100), (some true), (some true), (some (-83/100)), (some (-31/100)), (some (4/183)), (some (3/89)), (some (16939890710382513/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (79)), (some (24)), none, "linagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT00998881: Teneligliptin 20 mg. -/
def arm174 : Arm :=
  ⟨174, 998881, ⟨⟨"NCT00998881|Teneligliptin 20 mg", "t2d_hba1c", (79/100), none, none, none, none, (some (0)), (some (1/26)), (some (6262626262626263/10000000000000000)), (some [("constipation", (10101/1000000)), ("diarrhoea", (0)), ("dizziness", (10101/1000000)), ("headache", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneligliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01000805: Duloxetine. -/
def arm175 : Arm :=
  ⟨175, 1000805, ⟨⟨"NCT01000805|Duloxetine", "mdd_scale", (101/25), (some true), (some true), (some (-583/100)), (some (-56/25)), (some (5/262)), (some (1/266)), (some (6183206106870229/10000000000000000)), (some [("constipation", (12977/200000)), ("diarrhoea", (14313/250000)), ("dizziness", (24809/500000)), ("fatigue", (8397/200000)), ("headache", (14313/125000)), ("nausea", (6083/31250)), ("vomiting", (13359/500000))]), (some (1/50)), false, (some (18)), none, (some (8)), none, "duloxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01001104: 0.25 mg LY2189265. -/
def arm176 : Arm :=
  ⟨176, 1001104, ⟨⟨"NCT01001104|0.25 mg LY2189265", "t2d_hba1c", (18/25), none, none, none, none, (some (1/36)), (some (0)), (some (2361111111111111/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (13889/500000)), ("fatigue", (13889/500000)), ("headache", (0)), ("nausea", (0)), ("rash", (13889/500000)), ("vomiting", (0))]), (some (1/50)), false, (some (20)), (some (75)), (some (12)), (some (-5/4)), "ly2189265", ""⟩, armIntake⟩,
    none⟩

/-- NCT01001104: 0.5 mg LY2189265. -/
def arm177 : Arm :=
  ⟨177, 1001104, ⟨⟨"NCT01001104|0.5 mg LY2189265", "t2d_hba1c", (97/100), none, none, none, none, (some (0)), (some (0)), (some (972972972972973/2000000000000000)), (some [("constipation", (0)), ("diarrhoea", (27027/1000000)), ("fatigue", (0)), ("headache", (81081/1000000)), ("nausea", (81081/500000)), ("rash", (0)), ("vomiting", (27027/1000000))]), (some (1/50)), false, (some (20)), (some (75)), (some (12)), (some (-11/25)), "ly2189265", ""⟩, armIntake⟩,
    none⟩

/-- NCT01001104: 0.75 mg LY2189265. -/
def arm178 : Arm :=
  ⟨178, 1001104, ⟨⟨"NCT01001104|0.75 mg LY2189265", "t2d_hba1c", (117/100), none, none, none, none, (some (1/35)), (some (0)), (some (8571428571428571/20000000000000000)), (some [("constipation", (42857/500000)), ("diarrhoea", (28571/1000000)), ("fatigue", (28571/1000000)), ("headache", (0)), ("nausea", (57143/1000000)), ("rash", (0)), ("vomiting", (0))]), (some (1/50)), false, (some (20)), (some (75)), (some (12)), (some (-13/50)), "ly2189265", ""⟩, armIntake⟩,
    none⟩

/-- NCT01017874: Pemetrexed + Cisplatin + Gefitinib. -/
def arm179 : Arm :=
  ⟨179, 1017874, ⟨⟨"NCT01017874|Pemetrexed + Cisplatin + Gefitinib", "nsclc_pfs", (-5/4), (some false), (some false), (some (63/100)), (some (113/100)), (some (35/114)), (some (16/59)), (some (4868421052631579/5000000000000000)), (some [("constipation", (315789/1000000)), ("diarrhoea", (131579/500000)), ("dizziness", (184211/1000000)), ("fatigue", (140351/500000)), ("headache", (31579/200000)), ("nausea", (122807/200000)), ("rash", (315789/1000000)), ("vomiting", (359649/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (-99/100)), "cisplatin+gefitinib+pemetrexed", "gefitinib"⟩, armIntake⟩,
    none⟩

/-- NCT01020799: AZD7268. -/
def arm180 : Arm :=
  ⟨180, 1020799, ⟨⟨"NCT01020799|AZD7268", "mdd_scale", (33/100), none, none, none, none, (some (0)), (some (0)), (some (3/8)), (some [("diarrhoea", (41667/1000000)), ("fatigue", (52083/1000000)), ("headache", (3/32)), ("nausea", (1/32))]), (some (1/20)), false, (some (18)), (some (65)), (some (4)), (some (7/100)), "azd7268", ""⟩, armIntake⟩,
    none⟩

/-- NCT01022112: TA-7284-High. -/
def arm181 : Arm :=
  ⟨181, 1022112, ⟨⟨"NCT01022112|TA-7284-High", "t2d_hba1c", (99/100), none, none, none, none, (some (0)), (some (0)), (some (4533333333333333/10000000000000000)), (some [("constipation", (13333/1000000)), ("diarrhoea", (0)), ("dizziness", (0)), ("nausea", (0)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (80)), (some (12)), none, "ta-7284-high", ""⟩, armIntake⟩,
    none⟩

/-- NCT01022112: TA-7284-High-middle. -/
def arm182 : Arm :=
  ⟨182, 1022112, ⟨⟨"NCT01022112|TA-7284-High-middle", "t2d_hba1c", (9/10), none, none, none, none, (some (0)), (some (0)), (some (987012987012987/2000000000000000)), (some [("constipation", (12987/500000)), ("diarrhoea", (12987/1000000)), ("dizziness", (12987/500000)), ("nausea", (0)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (80)), (some (12)), none, "ta-7284-high-middle", ""⟩, armIntake⟩,
    none⟩

/-- NCT01022112: TA-7284-Low. -/
def arm183 : Arm :=
  ⟨183, 1022112, ⟨⟨"NCT01022112|TA-7284-Low", "t2d_hba1c", (18/25), none, none, none, none, (some (1/82)), (some (0)), (some (10975609756097561/25000000000000000)), (some [("constipation", (2439/200000)), ("diarrhoea", (0)), ("dizziness", (0)), ("nausea", (2439/200000)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (80)), (some (12)), none, "ta-7284-low", ""⟩, armIntake⟩,
    none⟩

/-- NCT01022112: TA-7284-Low-middle. -/
def arm184 : Arm :=
  ⟨184, 1022112, ⟨⟨"NCT01022112|TA-7284-Low-middle", "t2d_hba1c", (91/100), none, none, none, none, (some (0)), (some (0)), (some (918918918918919/2000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("nausea", (0)), ("vomiting", (6757/500000))]), (some (0)), false, (some (20)), (some (80)), (some (12)), none, "ta-7284-low-middle", ""⟩, armIntake⟩,
    none⟩

/-- NCT01023581: Alogliptin 12.5 BID. -/
def arm185 : Arm :=
  ⟨185, 1023581, ⟨⟨"NCT01023581|Alogliptin 12.5 BID", "t2d_hba1c", (71/100), none, none, none, none, (some (2/55)), (some (3/106)), (some (3090909090909091/10000000000000000)), (some [("diarrhoea", (27273/1000000)), ("headache", (9091/200000)), ("nausea", (27273/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01023581: Alogliptin 12.5 BID + Metformin 1000 BID. -/
def arm186 : Arm :=
  ⟨186, 1023581, ⟨⟨"NCT01023581|Alogliptin 12.5 BID + Metformin 1000 BID", "t2d_hba1c", (17/10), none, none, none, none, (some (1/57)), (some (3/106)), (some (16228070175438597/50000000000000000)), (some [("diarrhoea", (2807/40000)), ("headache", (6579/125000)), ("nausea", (6579/125000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "alogliptin+metformin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01023581: Alogliptin 12.5 BID + Metformin 500 BID. -/
def arm187 : Arm :=
  ⟨187, 1023581, ⟨⟨"NCT01023581|Alogliptin 12.5 BID + Metformin 500 BID", "t2d_hba1c", (137/100), none, none, none, none, (some (1/53)), (some (3/106)), (some (294811320754717/781250000000000)), (some [("diarrhoea", (14151/250000)), ("headache", (33019/500000)), ("nausea", (14151/500000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "alogliptin+metformin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01023581: Alogliptin 25 QD. -/
def arm188 : Arm :=
  ⟨188, 1023581, ⟨⟨"NCT01023581|Alogliptin 25 QD", "t2d_hba1c", (67/100), none, none, none, none, (some (1/112)), (some (3/106)), (some (3392857142857143/10000000000000000)), (some [("diarrhoea", (8929/1000000)), ("headache", (53571/1000000)), ("nausea", (0))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01026142: B: Capecitabine + Trastuzumab + Pertuzumab. -/
def arm189 : Arm :=
  ⟨189, 1026142, ⟨⟨"NCT01026142|B: Capecitabine + Trastuzumab + Pertuzumab", "breast_pfs", (21/10), (some false), (some false), (some (13/20)), (some (51/50)), (some (29/114)), (some (53/218)), (some (1894736842105263/2000000000000000)), (some [("constipation", (78947/1000000)), ("diarrhoea", (172149/250000)), ("dizziness", (105263/1000000)), ("fatigue", (96491/500000)), ("headache", (175439/1000000)), ("nausea", (77193/200000)), ("rash", (153509/1000000)), ("vomiting", (162281/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (91/10)), "capecitabine+pertuzumab+trastuzumab", "capecitabine+trastuzumab"⟩, armIntake⟩,
    none⟩

/-- NCT01026194: Teneli / Teneli + pio. -/
def arm190 : Arm :=
  ⟨190, 1026194, ⟨⟨"NCT01026194|Teneli / Teneli + pio", "t2d_hba1c", (37/50), none, none, none, none, (some (11/103)), (some (3/98)), (some (8543689320388349/10000000000000000)), (some [("constipation", (14563/500000)), ("diarrhoea", (9709/1000000)), ("dizziness", (14563/500000)), ("headache", (19417/1000000)), ("nausea", (9709/1000000)), ("rash", (19417/1000000)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneli / teneli + pio", ""⟩, armIntake⟩,
    some ⟨⟨"NCT01026194|Teneli / Teneli + pio", "t2d_hba1c", (37/50), none, none, none, none, (some (4/103)), (some (1/101)), (some (1529126213592233/2500000000000000)), (some [("constipation", (19417/1000000)), ("diarrhoea", (9709/1000000)), ("dizziness", (0)), ("headache", (19417/1000000)), ("nausea", (0)), ("rash", (9709/1000000)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "teneli / teneli + pio", ""⟩, fixedIntake⟩⟩

/-- NCT01033071: Azilsartan Medoxomil 20-40mg/Chlorthalidone 12.5-25mg QD. -/
def arm191 : Arm :=
  ⟨191, 1033071, ⟨⟨"NCT01033071|Azilsartan Medoxomil 20-40mg/Chlorthalidone 12.5-25mg QD", "htn_sbp", (27/5), (some true), (some true), (some (-38/5)), (some (-31/10)), (some (1/355)), (some (2/91)), (some (3971830985915493/10000000000000000)), (some [("dizziness", (115493/1000000)), ("fatigue", (46479/500000)), ("headache", (53521/1000000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (16/5)), "azilsartan medoxomil and chlorthalidone", "olmesartan medoxomil and hydrochlorothiazide"⟩, armIntake⟩,
    none⟩

/-- NCT01033071: Azilsartan Medoxomil 40-80mg/Chlorthalidone 12.5-25mg QD. -/
def arm192 : Arm :=
  ⟨192, 1033071, ⟨⟨"NCT01033071|Azilsartan Medoxomil 40-80mg/Chlorthalidone 12.5-25mg QD", "htn_sbp", (69/10), (some true), (some true), (some (-46/5)), (some (-23/5)), (some (5/176)), (some (2/91)), (some (4090909090909091/10000000000000000)), (some [("dizziness", (164773/1000000)), ("fatigue", (39773/1000000)), ("headache", (9233/250000))]), (some (1/20)), true, (some (18)), none, (some (12)), (some (41/10)), "azilsartan medoxomil and chlorthalidone", "olmesartan medoxomil and hydrochlorothiazide"⟩, armIntake⟩,
    none⟩

/-- NCT01040780: Icotinib. -/
def arm193 : Arm :=
  ⟨193, 1040780, ⟨⟨"NCT01040780|Icotinib", "nsclc_pfs", (6/5), none, none, none, none, (some (13/200)), (some (15/199)), (some (83/100)), (some [("diarrhoea", (43/200)), ("nausea", (1/25)), ("rash", (81/200)), ("vomiting", (9/200))]), (some (1/20)), true, (some (18)), (some (75)), (some (6083/200)), (some (-3/5)), "icotinib", "gefitinib"⟩, armIntake⟩,
    none⟩

/-- NCT01042392: Aliskiren. -/
def arm194 : Arm :=
  ⟨194, 1042392, ⟨⟨"NCT01042392|Aliskiren", "htn_sbp", (99/50), none, none, none, none, (some (1/248)), (some (3/257)), (some (0)), (some []), (some (1/20)), true, (some (18)), none, (some (8)), (some (29/25)), "aliskiren", "ramipril"⟩, armIntake⟩,
    none⟩

/-- NCT01045447: IDegAsp OD. -/
def arm195 : Arm :=
  ⟨195, 1045447, ⟨⟨"NCT01045447|IDegAsp OD", "t2d_hba1c", (-1/50), none, none, none, none, (some (1/23)), (some (8/233)), (some (1108695652173913/5000000000000000)), (some [("diarrhoea", (26087/500000)), ("headache", (86957/1000000))]), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin degludec/insulin aspart", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01059799: IDeg OD. -/
def arm196 : Arm :=
  ⟨196, 1059799, ⟨⟨"NCT01059799|IDeg OD", "t2d_hba1c", (-11/100), none, none, none, none, (some (2/71)), (some (4/73)), (some (10211267605633803/50000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin degludec", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01059812: IDegAsp BID. -/
def arm197 : Arm :=
  ⟨197, 1059812, ⟨⟨"NCT01059812|IDegAsp BID", "t2d_hba1c", (-1/25), none, none, none, none, (some (23/279)), (some (4/47)), (some (3010752688172043/10000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (3/10)), "insulin degludec/insulin aspart", "biphasic insulin aspart 30"⟩, armIntake⟩,
    none⟩

/-- NCT01059825: Ertugliflozin 1 mg. -/
def arm198 : Arm :=
  ⟨198, 1059825, ⟨⟨"NCT01059825|Ertugliflozin 1 mg", "t2d_hba1c", (9/20), none, none, none, none, (some (0)), (some (0)), (some (18518518518518517/100000000000000000)), (some [("diarrhoea", (37037/1000000)), ("dizziness", (0)), ("headache", (18519/1000000))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ertugliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01059825: Ertugliflozin 10 mg. -/
def arm199 : Arm :=
  ⟨199, 1059825, ⟨⟨"NCT01059825|Ertugliflozin 10 mg", "t2d_hba1c", (31/50), none, none, none, none, (some (0)), (some (0)), (some (509090909090909/2000000000000000)), (some [("diarrhoea", (9091/250000)), ("dizziness", (9091/500000)), ("headache", (9091/500000))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ertugliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01059825: Ertugliflozin 25 mg. -/
def arm200 : Arm :=
  ⟨200, 1059825, ⟨⟨"NCT01059825|Ertugliflozin 25 mg", "t2d_hba1c", (18/25), none, none, none, none, (some (1/55)), (some (0)), (some (9090909090909091/50000000000000000)), (some [("diarrhoea", (10909/200000)), ("dizziness", (0)), ("headache", (9091/500000))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ertugliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01059825: Ertugliflozin 5 mg. -/
def arm201 : Arm :=
  ⟨201, 1059825, ⟨⟨"NCT01059825|Ertugliflozin 5 mg", "t2d_hba1c", (69/100), none, none, none, none, (some (2/55)), (some (0)), (some (509090909090909/2000000000000000)), (some [("diarrhoea", (9091/500000)), ("dizziness", (0)), ("headache", (72727/1000000))]), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "ertugliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01061736: Part A: SAR 100 mg q2w. -/
def arm202 : Arm :=
  ⟨202, 1061736, ⟨⟨"NCT01061736|Part A: SAR 100 mg q2w", "ra_acr20", (14/5), (some false), (some false), (some (13/25)), (some (261/100)), (some (1/17)), (some (2/51)), (some (13725490196078433/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "folic acid+methotrexate+sarilumab", "folic acid+methotrexate"⟩, armIntake⟩,
    none⟩

/-- NCT01061736: Part A: SAR 100 mg qw. -/
def arm203 : Arm :=
  ⟨203, 1061736, ⟨⟨"NCT01061736|Part A: SAR 100 mg qw", "ra_acr20", (79/5), (some false), (some false), (some (17/20)), (some (116/25)), (some (3/50)), (some (2/51)), (some (8/25)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "folic acid+methotrexate+sarilumab", "folic acid+methotrexate"⟩, armIntake⟩,
    none⟩

/-- NCT01061736: Part A: SAR 150 mg q2w. -/
def arm204 : Arm :=
  ⟨204, 1061736, ⟨⟨"NCT01061736|Part A: SAR 150 mg q2w", "ra_acr20", (41/2), (some true), (some true), (some (53/50)), (some (107/20)), (some (0)), (some (2/51)), (some (11538461538461539/50000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "folic acid+methotrexate+sarilumab", "folic acid+methotrexate"⟩, armIntake⟩,
    none⟩

/-- NCT01061736: Part A: SAR 150 mg qw. -/
def arm205 : Arm :=
  ⟨205, 1061736, ⟨⟨"NCT01061736|Part A: SAR 150 mg qw", "ra_acr20", (129/5), (some true), (some true), (some (153/100)), (some (963/100)), (some (0)), (some (2/51)), (some (8/25)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "folic acid+methotrexate+sarilumab", "folic acid+methotrexate"⟩, armIntake⟩,
    none⟩

/-- NCT01061736: Part A: SAR 200 mg q2w. -/
def arm206 : Arm :=
  ⟨206, 1061736, ⟨⟨"NCT01061736|Part A: SAR 200 mg q2w", "ra_acr20", (96/5), (some true), (some true), (some (103/100)), (some (529/100)), (some (0)), (some (2/51)), (some (7450980392156863/20000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "folic acid+methotrexate+sarilumab", "folic acid+methotrexate"⟩, armIntake⟩,
    none⟩

/-- NCT01062763: addition of spironolactone. -/
def arm207 : Arm :=
  ⟨207, 1062763, ⟨⟨"NCT01062763|addition of spironolactone", "htn_sbp", (89/10), none, none, none, none, (some (1/61)), (some (0)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (869/50)), (some (18/5)), "spironolactone", ""⟩, armIntake⟩,
    none⟩

/-- NCT01064414: Canagliflozin 100 mg. -/
def arm208 : Arm :=
  ⟨208, 1064414, ⟨⟨"NCT01064414|Canagliflozin 100 mg", "t2d_hba1c", (3/10), (some true), (some true), (some (-529/1000)), (some (-33/500)), (some (1/5)), (some (4/15)), (some (5111111111111111/10000000000000000)), (some [("diarrhoea", (11111/250000)), ("dizziness", (11111/1000000)), ("fatigue", (11111/1000000)), ("headache", (33333/1000000))]), (some (1/20)), false, (some (25)), none, (some (26)), none, "canagliflozin", ""⟩, armIntake⟩,
    some ⟨⟨"NCT01064414|Canagliflozin 100 mg", "t2d_hba1c", (3/10), (some true), (some true), (some (-529/1000)), (some (-33/500)), (some (1/9)), (some (8/45)), (some (11666666666666667/50000000000000000)), (some [("diarrhoea", (33333/1000000)), ("dizziness", (11111/1000000)), ("fatigue", (0)), ("headache", (11111/500000))]), (some (1/20)), false, (some (25)), none, (some (26)), none, "canagliflozin", ""⟩, fixedIntake⟩⟩

/-- NCT01064414: Canagliflozin 300 mg. -/
def arm209 : Arm :=
  ⟨209, 1064414, ⟨⟨"NCT01064414|Canagliflozin 300 mg", "t2d_hba1c", (41/100), (some true), (some true), (some (-127/200)), (some (-87/500)), (some (21/89)), (some (4/15)), (some (1348314606741573/2500000000000000)), (some [("diarrhoea", (2809/62500)), ("dizziness", (2809/50000)), ("fatigue", (2809/50000)), ("headache", (8427/250000))]), (some (1/20)), false, (some (25)), none, (some (26)), none, "canagliflozin", ""⟩, armIntake⟩,
    some ⟨⟨"NCT01064414|Canagliflozin 300 mg", "t2d_hba1c", (41/100), (some true), (some true), (some (-127/200)), (some (-87/500)), (some (10/89)), (some (8/45)), (some (1853932584269663/5000000000000000)), (some [("diarrhoea", (2809/62500)), ("dizziness", (2809/50000)), ("fatigue", (2809/62500)), ("headache", (2809/125000))]), (some (1/20)), false, (some (25)), none, (some (26)), none, "canagliflozin", ""⟩, fixedIntake⟩⟩

/-- NCT01064687: 0.75 mg LY2189265. -/
def arm210 : Arm :=
  ⟨210, 1064687, ⟨⟨"NCT01064687|0.75 mg LY2189265", "t2d_hba1c", (21/25), (some true), (some true), (some (-101/100)), (some (-67/100)), (some (11/140)), (some (4/47)), (some (3892857142857143/5000000000000000)), (some [("constipation", (17857/1000000)), ("diarrhoea", (92857/1000000)), ("dizziness", (17857/500000)), ("fatigue", (46429/1000000)), ("headache", (1/20)), ("nausea", (167857/1000000)), ("vomiting", (30357/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (119/100)), "ly2189265+metformin+pioglitazone", "ly2189265+metformin+pioglitazone"⟩, armIntake⟩,
    some ⟨⟨"NCT01064687|0.75 mg LY2189265", "t2d_hba1c", (21/25), (some true), (some true), (some (-101/100)), (some (-67/100)), (some (3/56)), (some (4/47)), (some (1732142857142857/2500000000000000)), (some [("constipation", (17857/1000000)), ("diarrhoea", (78571/1000000)), ("dizziness", (28571/1000000)), ("fatigue", (42857/1000000)), ("headache", (32143/1000000)), ("nausea", (80357/500000)), ("vomiting", (30357/500000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (119/100)), "ly2189265+metformin+pioglitazone", "ly2189265+metformin+pioglitazone"⟩, fixedIntake⟩⟩

/-- NCT01064687: 1.5 mg LY2189265. -/
def arm211 : Arm :=
  ⟨211, 1064687, ⟨⟨"NCT01064687|1.5 mg LY2189265", "t2d_hba1c", (21/20), (some true), (some true), (some (-61/50)), (some (-22/25)), (some (2/31)), (some (4/47)), (some (8172043010752689/10000000000000000)), (some [("constipation", (14337/250000)), ("diarrhoea", (16577/125000)), ("dizziness", (681/10000)), ("fatigue", (9319/200000)), ("headache", (9319/100000)), ("nausea", (293907/1000000)), ("vomiting", (172043/1000000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (271/100)), "ly2189265+metformin+pioglitazone", "ly2189265+metformin+pioglitazone"⟩, armIntake⟩,
    some ⟨⟨"NCT01064687|1.5 mg LY2189265", "t2d_hba1c", (21/20), (some true), (some true), (some (-61/50)), (some (-22/25)), (some (4/93)), (some (4/47)), (some (7706093189964157/10000000000000000)), (some [("constipation", (43011/1000000)), ("diarrhoea", (111111/1000000)), ("dizziness", (53763/1000000)), ("fatigue", (17921/500000)), ("headache", (14337/200000)), ("nausea", (27957/100000)), ("vomiting", (168459/1000000))]), (some (1/20)), false, (some (18)), none, (some (26)), (some (271/100)), "ly2189265+metformin+pioglitazone", "ly2189265+metformin+pioglitazone"⟩, fixedIntake⟩⟩

/-- NCT01068665: IDeg 200 U/mL OD. -/
def arm212 : Arm :=
  ⟨212, 1068665, ⟨⟨"NCT01068665|IDeg 200 U/mL OD", "t2d_hba1c", (-1/50), none, none, none, none, (some (5/76)), (some (5/114)), (some (1118421052631579/5000000000000000)), (some [("diarrhoea", (74561/1000000)), ("headache", (87719/1000000))]), (some (1/20)), true, (some (18)), none, (some (26)), none, "insulin degludec", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01070329: Duloxetine. -/
def arm213 : Arm :=
  ⟨213, 1070329, ⟨⟨"NCT01070329|Duloxetine", "mdd_scale", (419/100), (some true), (some true), (some (-577/100)), (some (-131/50)), (some (1/261)), (some (3/266)), (some (6513409961685823/10000000000000000)), (some [("constipation", (45977/1000000)), ("diarrhoea", (34483/500000)), ("dizziness", (32567/500000)), ("fatigue", (1341/50000)), ("headache", (88123/1000000)), ("nausea", (35249/200000))]), (some (1/50)), false, (some (18)), none, (some (8)), none, "duloxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01075282: LY2189265 0.75 mg. -/
def arm214 : Arm :=
  ⟨214, 1075282, ⟨⟨"NCT01075282|LY2189265 0.75 mg", "t2d_hba1c", (13/100), (some false), (some false), (some (-29/100)), (some (1/50)), (some (7/68)), (some (33/262)), (some (3492647058823529/5000000000000000)), (some [("constipation", (11029/1000000)), ("diarrhoea", (23897/250000)), ("dizziness", (7353/1000000)), ("headache", (517/15625)), ("nausea", (40441/500000)), ("vomiting", (7353/200000))]), (some (3/100)), true, (some (18)), none, (some (52)), (some (62/25)), "glimepiride+ly2189265+metformin", "glimepiride+insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01075282: LY2189265 1.5 mg. -/
def arm215 : Arm :=
  ⟨215, 1075282, ⟨⟨"NCT01075282|LY2189265 1.5 mg", "t2d_hba1c", (9/20), (some true), (some true), (some (-3/5)), (some (-29/100)), (some (32/273)), (some (33/262)), (some (7289377289377289/10000000000000000)), (some [("constipation", (10989/250000)), ("diarrhoea", (106227/1000000)), ("dizziness", (32967/1000000)), ("headache", (40293/500000)), ("nausea", (76923/500000)), ("vomiting", (32967/500000))]), (some (3/100)), true, (some (18)), none, (some (52)), (some (283/100)), "glimepiride+ly2189265+metformin", "glimepiride+insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01076075: Sitagliptin. -/
def arm216 : Arm :=
  ⟨216, 1076075, ⟨⟨"NCT01076075|Sitagliptin", "t2d_hba1c", (17/25), (some true), (some true), (some (-87/100)), (some (-1/2)), (some (1/35)), (some (9/212)), (some (11666666666666667/50000000000000000)), (some []), (some (1/20)), true, (some (18)), (some (78)), (some (24)), none, "glimepiride or gliclazide+metformin+pioglitazone rescue therapy+sitagliptin phosphate", "comparator: pioglitazone+glimepiride or gliclazide+metformin+pioglitazone rescue therapy"⟩, armIntake⟩,
    none⟩

/-- NCT01076088: Sitagliptin 100 mg. -/
def arm217 : Arm :=
  ⟨217, 1076088, ⟨⟨"NCT01076088|Sitagliptin 100 mg", "t2d_hba1c", (2/5), (some true), (some true), (some (-71/100)), (some (-9/100)), (some (1/40)), (some (1/126)), (some (1/20)), (some [("diarrhoea", (16667/1000000)), ("nausea", (0))]), (some (1/20)), false, (some (18)), (some (78)), (some (24)), none, "sitagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01076088: Sitagliptin 50 mg + metformin 500 mg. -/
def arm218 : Arm :=
  ⟨218, 1076088, ⟨⟨"NCT01076088|Sitagliptin 50 mg + metformin 500 mg", "t2d_hba1c", (27/25), (some true), (some true), (some (-139/100)), (some (-39/50)), (some (0)), (some (1/126)), (some (7377049180327869/100000000000000000)), (some [("diarrhoea", (2459/100000)), ("nausea", (16393/1000000))]), (some (1/20)), false, (some (18)), (some (78)), (some (24)), none, "metformin+sitagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01076088: Sitagliptin 50 mg + metformin 850 mg. -/
def arm219 : Arm :=
  ⟨219, 1076088, ⟨⟨"NCT01076088|Sitagliptin 50 mg + metformin 850 mg", "t2d_hba1c", (31/25), (some true), (some true), (some (-31/20)), (some (-93/100)), (some (0)), (some (1/126)), (some (14/125)), (some [("diarrhoea", (4/125)), ("nausea", (8/125))]), (some (1/20)), false, (some (18)), (some (78)), (some (24)), none, "metformin+sitagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01076647: IDeg 3TW. -/
def arm220 : Arm :=
  ⟨220, 1076647, ⟨⟨"NCT01076647|IDeg 3TW", "t2d_hba1c", (-31/100), none, none, none, none, (some (13/233)), (some (2/39)), (some (1459227467811159/10000000000000000)), (some [("diarrhoea", (4721/100000)), ("headache", (30043/500000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (-3/10)), "insulin degludec", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01084005: linagliptin. -/
def arm221 : Arm :=
  ⟨221, 1084005, ⟨⟨"NCT01084005|linagliptin", "t2d_hba1c", (13/20), (some true), (some true), (some (-81/100)), (some (-12/25)), (some (7/81)), (some (5/79)), (some (21604938271604937/50000000000000000)), (some [("diarrhoea", (13889/250000)), ("dizziness", (37037/1000000))]), (some (1/20)), false, (some (70)), none, (some (24)), none, "linagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01095003: Vinflunine plus Capecitabine. -/
def arm222 : Arm :=
  ⟨222, 1095003, ⟨⟨"NCT01095003|Vinflunine plus Capecitabine", "breast_pfs", (13/10), (some true), (some true), (some (71/100)), (some (99/100)), (some (107/383)), (some (85/383)), (some (6710182767624021/10000000000000000)), (some [("constipation", (4406/15625)), ("diarrhoea", (224543/1000000)), ("dizziness", (43081/500000)), ("fatigue", (289817/1000000)), ("headache", (154047/1000000)), ("nausea", (321149/1000000)), ("vomiting", (138381/500000))]), (some (1/20)), true, (some (21)), none, none, (some (11/5)), "vinflunine plus capecitabine", "capecitabine"⟩, armIntake⟩,
    none⟩

/-- NCT01106625: Canagliflozin 100 mg. -/
def arm223 : Arm :=
  ⟨223, 1106625, ⟨⟨"NCT01106625|Canagliflozin 100 mg", "t2d_hba1c", (18/25), (some true), (some true), (some (-113/125)), (some (-131/250)), (some (7/157)), (some (1/12)), (some (802547770700637/2000000000000000)), (some [("diarrhoea", (10191/200000)), ("headache", (4379/62500))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin+sulphonylruea", "metformin+sulphonylruea"⟩, armIntake⟩,
    some ⟨⟨"NCT01106625|Canagliflozin 100 mg", "t2d_hba1c", (18/25), (some true), (some true), (some (-113/125)), (some (-131/250)), (some (5/157)), (some (3/52)), (some (267515923566879/1000000000000000)), (some [("diarrhoea", (31847/1000000)), ("headache", (0))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin+sulphonylruea", "metformin+sulphonylruea"⟩, fixedIntake⟩⟩

/-- NCT01106625: Canagliflozin 300 mg. -/
def arm224 : Arm :=
  ⟨224, 1106625, ⟨⟨"NCT01106625|Canagliflozin 300 mg", "t2d_hba1c", (93/100), (some true), (some true), (some (-557/500)), (some (-183/250)), (some (2/39)), (some (1/12)), (some (6923076923076923/20000000000000000)), (some [("diarrhoea", (70513/1000000)), ("headache", (12821/1000000))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin+sulphonylruea", "metformin+sulphonylruea"⟩, armIntake⟩,
    some ⟨⟨"NCT01106625|Canagliflozin 300 mg", "t2d_hba1c", (93/100), (some true), (some true), (some (-557/500)), (some (-183/250)), (some (1/26)), (some (3/52)), (some (12179487179487179/50000000000000000)), (some [("diarrhoea", (64103/1000000)), ("headache", (0))]), (some (1/20)), false, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin+sulphonylruea", "metformin+sulphonylruea"⟩, fixedIntake⟩⟩

/-- NCT01106651: Canagliflozin 100 mg. -/
def arm225 : Arm :=
  ⟨225, 1106651, ⟨⟨"NCT01106651|Canagliflozin 100 mg", "t2d_hba1c", (57/100), (some true), (some true), (some (-177/250)), (some (-109/250)), (some (40/241)), (some (41/237)), (some (3506224066390041/5000000000000000)), (some [("constipation", (74689/1000000)), ("diarrhoea", (58091/1000000)), ("dizziness", (1167/31250)), ("headache", (58091/1000000)), ("nausea", (45643/1000000))]), (some (1/20)), false, (some (55)), (some (80)), (some (26)), none, "antihyperglycemic agent+canagliflozin", "antihyperglycemic agent"⟩, armIntake⟩,
    some ⟨⟨"NCT01106651|Canagliflozin 100 mg", "t2d_hba1c", (57/100), (some true), (some true), (some (-177/250)), (some (-109/250)), (some (10/241)), (some (4/79)), (some (954356846473029/2500000000000000)), (some [("constipation", (0)), ("diarrhoea", (20747/500000)), ("dizziness", (0)), ("headache", (6639/200000)), ("nausea", (0))]), (some (1/20)), false, (some (55)), (some (80)), (some (26)), none, "antihyperglycemic agent+canagliflozin", "antihyperglycemic agent"⟩, fixedIntake⟩⟩

/-- NCT01106651: Canagliflozin 300 mg. -/
def arm226 : Arm :=
  ⟨226, 1106651, ⟨⟨"NCT01106651|Canagliflozin 300 mg", "t2d_hba1c", (7/10), (some true), (some true), (some (-841/1000)), (some (-283/500)), (some (43/236)), (some (41/237)), (some (3580508474576271/5000000000000000)), (some [("constipation", (11017/200000)), ("diarrhoea", (20339/200000)), ("dizziness", (1589/62500)), ("headache", (4661/50000)), ("nausea", (11017/200000))]), (some (1/20)), false, (some (55)), (some (80)), (some (26)), none, "antihyperglycemic agent+canagliflozin", "antihyperglycemic agent"⟩, armIntake⟩,
    some ⟨⟨"NCT01106651|Canagliflozin 300 mg", "t2d_hba1c", (7/10), (some true), (some true), (some (-841/1000)), (some (-283/500)), (some (2/59)), (some (4/79)), (some (1038135593220339/2500000000000000)), (some [("constipation", (0)), ("diarrhoea", (4661/100000)), ("dizziness", (0)), ("headache", (11017/200000)), ("nausea", (0))]), (some (1/20)), false, (some (55)), (some (80)), (some (26)), none, "antihyperglycemic agent+canagliflozin", "antihyperglycemic agent"⟩, fixedIntake⟩⟩

/-- NCT01106677: Canagliflozin 100 mg. -/
def arm227 : Arm :=
  ⟨227, 1106677, ⟨⟨"NCT01106677|Canagliflozin 100 mg", "t2d_hba1c", (-3/100), none, none, none, none, (some (15/368)), (some (4/183)), (some (7336956521739131/25000000000000000)), (some [("diarrhoea", (40761/1000000)), ("headache", (5163/100000))]), (some (1/20)), true, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin immediate release", "metformin immediate release+sitagliptin"⟩, armIntake⟩,
    some ⟨⟨"NCT01106677|Canagliflozin 100 mg", "t2d_hba1c", (-3/100), none, none, none, none, (some (3/92)), (some (4/183)), (some (14945652173913043/100000000000000000)), (some [("diarrhoea", (32609/1000000)), ("headache", (32609/1000000))]), (some (1/20)), true, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin immediate release", "metformin immediate release+sitagliptin"⟩, fixedIntake⟩⟩

/-- NCT01106677: Canagliflozin 300 mg. -/
def arm228 : Arm :=
  ⟨228, 1106677, ⟨⟨"NCT01106677|Canagliflozin 300 mg", "t2d_hba1c", (3/25), none, none, none, none, (some (12/367)), (some (4/183)), (some (27520435967302453/100000000000000000)), (some [("diarrhoea", (6267/100000)), ("headache", (17711/500000))]), (some (1/20)), true, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin immediate release", "metformin immediate release+sitagliptin"⟩, armIntake⟩,
    some ⟨⟨"NCT01106677|Canagliflozin 300 mg", "t2d_hba1c", (3/25), none, none, none, none, (some (10/367)), (some (4/183)), (some (1226158038147139/10000000000000000)), (some [("diarrhoea", (24523/500000)), ("headache", (1703/62500))]), (some (1/20)), true, (some (18)), (some (80)), (some (26)), none, "canagliflozin+metformin immediate release", "metformin immediate release+sitagliptin"⟩, fixedIntake⟩⟩

/-- NCT01123980: BIAsp 30. -/
def arm229 : Arm :=
  ⟨229, 1123980, ⟨⟨"NCT01123980|BIAsp 30", "t2d_hba1c", (3/25), (some false), (some false), (some (-1/4)), (some (1/50)), (some (2/261)), (some (1/52)), (some (9961685823754789/100000000000000000)), (some []), (some (1/20)), true, (some (20)), (some (79)), (some (24)), none, "biphasic insulin aspart 30+glimepiride+metformin", "glimepiride+insulin glargine+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01126580: 0.75 mg LY2189265. -/
def arm230 : Arm :=
  ⟨230, 1126580, ⟨⟨"NCT01126580|0.75 mg LY2189265", "t2d_hba1c", (3/20), (some true), (some true), (some (-29/100)), (some (-1/100)), (some (2/27)), (some (4/67)), (some (412037037037037/625000000000000)), (some [("constipation", (11111/250000)), ("diarrhoea", (12037/125000)), ("dizziness", (11111/250000)), ("headache", (12963/250000)), ("nausea", (22963/200000)), ("vomiting", (37037/500000))]), (some (1/25)), true, (some (18)), none, (some (26)), (some (-43/50)), "ly2189265", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01126580: 1.5 mg LY2189265. -/
def arm231 : Arm :=
  ⟨231, 1126580, ⟨⟨"NCT01126580|1.5 mg LY2189265", "t2d_hba1c", (11/50), (some true), (some true), (some (-9/25)), (some (-2/25)), (some (15/269)), (some (4/67)), (some (6579925650557621/10000000000000000)), (some [("constipation", (33457/500000)), ("diarrhoea", (57621/500000)), ("dizziness", (18587/1000000)), ("headache", (1487/40000)), ("nausea", (98513/500000)), ("vomiting", (48327/500000))]), (some (1/25)), true, (some (18)), none, (some (26)), (some (7/100)), "ly2189265", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01137474: Dapagliflozin, 10 mg. -/
def arm232 : Arm :=
  ⟨232, 1137474, ⟨⟨"NCT01137474|Dapagliflozin, 10 mg", "t2d_hba1c", (23/50), (some true), (some true), (some (-59/100)), (some (-33/100)), (some (1/151)), (some (4/311)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (89)), (some (12)), none, "dapagliflozin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01137812: Canagliflozin 300 mg. -/
def arm233 : Arm :=
  ⟨233, 1137812, ⟨⟨"NCT01137812|Canagliflozin 300 mg", "t2d_hba1c", (37/100), (some true), (some true), (some (-1/2)), (some (-1/4)), (some (24/377)), (some (1/18)), (some (8328912466843501/20000000000000000)), (some [("diarrhoea", (45093/1000000)), ("headache", (76923/1000000))]), (some (1/20)), true, (some (18)), none, (some (52)), none, "canagliflozin+metformin+sulphonylurea", "metformin+sitagliptin+sulphonylurea"⟩, armIntake⟩,
    none⟩

/-- NCT01138007: 323U66 SR 150 mg cohort. -/
def arm234 : Arm :=
  ⟨234, 1138007, ⟨⟨"NCT01138007|323U66 SR 150 mg cohort", "mdd_scale", (1/2), (some false), (some false), (some (-27/10)), (some (17/10)), (some (1/95)), (some (1/93)), (some (1631578947368421/5000000000000000)), (some [("constipation", (8421/200000)), ("headache", (78947/1000000)), ("nausea", (68421/1000000))]), (some (1/20)), false, (some (18)), (some (64)), (some (8)), none, "323u66 sr", "323u66 sr"⟩, armIntake⟩,
    none⟩

/-- NCT01138007: 323U66 SR 300 mg cohort. -/
def arm235 : Arm :=
  ⟨235, 1138007, ⟨⟨"NCT01138007|323U66 SR 300 mg cohort", "mdd_scale", (-1), none, none, none, none, (some (1/189)), (some (1/93)), (some (21164021164021163/50000000000000000)), (some [("constipation", (58201/1000000)), ("headache", (100529/1000000)), ("nausea", (5291/62500))]), (some (1/20)), false, (some (18)), (some (64)), (some (8)), none, "323u66 sr", "323u66 sr"⟩, armIntake⟩,
    none⟩

/-- NCT01139775: Phase 2: Pemetrexed + Cisplatin + LY2603618. -/
def arm236 : Arm :=
  ⟨236, 1139775, ⟨⟨"NCT01139775|Phase 2: Pemetrexed + Cisplatin + LY2603618", "nsclc_pfs", (16/5), none, none, none, none, (some (16/39)), (some (3/11)), (some (9487179487179487/10000000000000000)), (some [("constipation", (230769/500000)), ("diarrhoea", (282051/1000000)), ("dizziness", (76923/500000)), ("fatigue", (179487/500000)), ("headache", (25641/125000)), ("nausea", (769231/1000000)), ("rash", (25641/250000)), ("vomiting", (230769/500000))]), (some (1/20)), true, (some (18)), none, none, (some (63/10)), "cisplatin+ly2603618+pemetrexed", "cisplatin+pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT01140906: Vortioxetine: 15 mg. -/
def arm237 : Arm :=
  ⟨237, 1140906, ⟨⟨"NCT01140906|Vortioxetine: 15 mg", "mdd_scale", (553/100), (some true), (some true), (some (-383/50)), (some (-17/5)), (some (0)), (some (0)), (some (10099337748344371/25000000000000000)), (some [("diarrhoea", (7947/200000)), ("dizziness", (23179/500000)), ("fatigue", (7947/200000)), ("headache", (2649/25000)), ("nausea", (264901/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (8)), none, "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01140906: Vortioxetine: 20 mg. -/
def arm238 : Arm :=
  ⟨238, 1140906, ⟨⟨"NCT01140906|Vortioxetine: 20 mg", "mdd_scale", (709/100), (some true), (some true), (some (-921/100)), (some (-497/100)), (some (2/151)), (some (0)), (some (46357615894039733/100000000000000000)), (some [("diarrhoea", (4553/62500)), ("dizziness", (23179/500000)), ("fatigue", (33113/1000000)), ("headache", (31457/250000)), ("nausea", (317881/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (8)), none, "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01151410: Aliskiren. -/
def arm239 : Arm :=
  ⟨239, 1151410, ⟨⟨"NCT01151410|Aliskiren", "htn_sbp", (-31/100), none, none, none, none, (some (1/35)), (some (12/103)), (some (24761904761904763/50000000000000000)), (some [("headache", (66667/1000000)), ("vomiting", (7619/100000))]), (some (1/20)), true, (some (6)), (some (17)), none, (some (-26/25)), "aliskiren", "enalapril"⟩, armIntake⟩,
    none⟩

/-- NCT01153009: Vortioxetine 15 mg. -/
def arm240 : Arm :=
  ⟨240, 1153009, ⟨⟨"NCT01153009|Vortioxetine 15 mg", "mdd_scale", (147/100), (some false), (some false), (some (-193/50)), (some (91/100)), (some (2/147)), (some (0)), (some (429421768707483/625000000000000)), (some [("constipation", (27211/500000)), ("diarrhoea", (7483/50000)), ("dizziness", (102041/1000000)), ("fatigue", (47619/1000000)), ("headache", (176871/1000000)), ("nausea", (353741/1000000)), ("vomiting", (47619/1000000))]), (some (1/50)), false, (some (18)), (some (75)), (some (8)), (some (-93/100)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01153009: Vortioxetine 20 mg. -/
def arm241 : Arm :=
  ⟨241, 1153009, ⟨⟨"NCT01153009|Vortioxetine 20 mg", "mdd_scale", (137/50), (some true), (some true), (some (-128/25)), (some (-19/50)), (some (0)), (some (0)), (some (7272727272727273/10000000000000000)), (some [("constipation", (90909/1000000)), ("diarrhoea", (38961/500000)), ("dizziness", (12987/100000)), ("fatigue", (12987/250000)), ("headache", (12987/100000)), ("nausea", (331169/1000000)), ("vomiting", (1319/15625))]), (some (1/50)), false, (some (18)), (some (75)), (some (8)), (some (31/50)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01157078: TC-5214. -/
def arm242 : Arm :=
  ⟨242, 1157078, ⟨⟨"NCT01157078|TC-5214", "mdd_scale", (1), (some false), (some false), (some (-157/50)), (some (111/100)), (some (1/157)), (some (0)), (some (1019108280254777/2000000000000000)), (some [("constipation", (121019/1000000)), ("diarrhoea", (95541/1000000)), ("dizziness", (22293/500000)), ("fatigue", (2293/40000)), ("headache", (121019/1000000)), ("nausea", (76433/1000000)), ("vomiting", (12739/500000))]), (some (1/50)), false, (some (18)), (some (65)), (some (16)), (some (2/5)), "tc-5214", ""⟩, armIntake⟩,
    none⟩

/-- NCT01163266: Vortioxetine 10 mg. -/
def arm243 : Arm :=
  ⟨243, 1163266, ⟨⟨"NCT01163266|Vortioxetine 10 mg", "mdd_scale", (219/100), (some false), (some false), (some (-89/20)), (some (2/25)), (some (2/155)), (some (0)), (some (6645161290322581/10000000000000000)), (some [("constipation", (77419/1000000)), ("diarrhoea", (16129/125000)), ("dizziness", (83871/1000000)), ("fatigue", (11613/200000)), ("headache", (154839/1000000)), ("nausea", (33871/125000)), ("vomiting", (11613/200000))]), (some (1/50)), false, (some (18)), (some (75)), (some (8)), (some (429/100)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01163266: Vortioxetine 20 mg. -/
def arm244 : Arm :=
  ⟨244, 1163266, ⟨⟨"NCT01163266|Vortioxetine 20 mg", "mdd_scale", (91/25), (some true), (some true), (some (-148/25)), (some (-27/20)), (some (0)), (some (0)), (some (6266666666666667/10000000000000000)), (some [("constipation", (3/50)), ("diarrhoea", (73333/1000000)), ("dizziness", (3/50)), ("fatigue", (0)), ("headache", (4/25)), ("nausea", (293333/1000000)), ("vomiting", (53333/1000000))]), (some (1/50)), false, (some (18)), (some (75)), (some (8)), (some (363/50)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01165684: Step-wise. -/
def arm245 : Arm :=
  ⟨245, 1165684, ⟨⟨"NCT01165684|Step-wise", "t2d_hba1c", (-7/50), (some false), (some false), (some (-1/50)), (some (3/10)), (some (1/11)), (some (15/199)), (some (10101010101010101/50000000000000000)), (some [("diarrhoea", (10101/250000)), ("headache", (10101/200000))]), (some (1/20)), true, (some (18)), none, (some (32)), none, "insulin aspart+insulin detemir", "insulin aspart+insulin detemir"⟩, armIntake⟩,
    none⟩

/-- NCT01167153: Valsartan/amlodipine. -/
def arm246 : Arm :=
  ⟨246, 1167153, ⟨⟨"NCT01167153|Valsartan/amlodipine", "htn_sbp", (31/5), none, none, none, none, (some (0)), (some (1/282)), (some (4964539007092199/100000000000000000)), (some [("headache", (21277/1000000))]), (some (1/20)), true, (some (18)), (some (65)), (some (12)), (some (37/10)), "valsartan/amlodipine", "nifedipine"⟩, armIntake⟩,
    none⟩

/-- NCT01175811: Premixed Insulin. -/
def arm247 : Arm :=
  ⟨247, 1175811, ⟨⟨"NCT01175811|Premixed Insulin", "t2d_hba1c", (-1/100), (some false), (some false), (some (-7/50)), (some (4/25)), (some (13/197)), (some (4/101)), (some (1218274111675127/4000000000000000)), (some [("constipation", (1269/250000)), ("diarrhoea", (1269/250000)), ("dizziness", (4061/200000)), ("headache", (1269/125000)), ("nausea", (1269/250000)), ("rash", (0)), ("vomiting", (1269/250000))]), (some (0)), true, (some (18)), (some (80)), (some (24)), none, "insulin lispro premix", "insulin glargine+insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT01175824: Insulin lispro low mixture (LM). -/
def arm248 : Arm :=
  ⟨248, 1175824, ⟨⟨"NCT01175824|Insulin lispro low mixture (LM)", "t2d_hba1c", (21/100), (some true), (some true), (some (-19/50)), (some (-1/25)), (some (11/236)), (some (1/30)), (some (461864406779661/1000000000000000)), (some [("constipation", (339/40000)), ("diarrhoea", (1589/62500)), ("dizziness", (10593/500000)), ("fatigue", (0)), ("headache", (29661/1000000)), ("nausea", (0)), ("rash", (0)), ("vomiting", (16949/1000000))]), (some (0)), true, (some (18)), (some (75)), (some (24)), none, "insulin lispro low mixture", "insulin glargine+prandial insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT01177384: Sitagliptin. -/
def arm249 : Arm :=
  ⟨249, 1177384, ⟨⟨"NCT01177384|Sitagliptin", "t2d_hba1c", (31/50), (some true), (some true), (some (-79/100)), (some (-11/25)), (some (10/191)), (some (1/189)), (some (0)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), none, "acarbose+glimepiride+sitagliptin phosphate", "acarbose+glimepiride"⟩, armIntake⟩,
    none⟩

/-- NCT01179334: Riociguat (Adempas, BAY63-2521) up to 2.5 mg_IDT. -/
def arm250 : Arm :=
  ⟨250, 1179334, ⟨⟨"NCT01179334|Riociguat (Adempas, BAY63-2521) up to 2.5 mg_IDT", "htn_sbp", (1/2), none, none, none, none, (some (7/12)), (some (1/3)), (some (1)), (some [("constipation", (83333/1000000)), ("diarrhoea", (1/4)), ("dizziness", (333333/1000000)), ("fatigue", (1/4)), ("headache", (1/4)), ("nausea", (0)), ("vomiting", (166667/1000000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), (some (-1/10)), "riociguat+sildenafil", "sildenafil"⟩, armIntake⟩,
    none⟩

/-- NCT01179516: Vortioxetine 10 mg. -/
def arm251 : Arm :=
  ⟨251, 1179516, ⟨⟨"NCT01179516|Vortioxetine 10 mg", "mdd_scale", (79/100), (some false), (some false), (some (-371/100)), (some (107/50)), (some (1/154)), (some (1/160)), (some (6428571428571429/10000000000000000)), (some [("constipation", (12987/125000)), ("diarrhoea", (12987/200000)), ("dizziness", (38961/1000000)), ("fatigue", (8117/250000)), ("headache", (38961/250000)), ("nausea", (61039/200000)), ("vomiting", (9091/200000))]), (some (1/50)), false, (some (18)), (some (75)), (some (8)), (some (24/25)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01179516: Vortioxetine 15 mg. -/
def arm252 : Arm :=
  ⟨252, 1179516, ⟨⟨"NCT01179516|Vortioxetine 15 mg", "mdd_scale", (49/100), (some false), (some false), (some (-86/25)), (some (123/50)), (some (0)), (some (1/160)), (some (1271523178807947/2000000000000000)), (some [("constipation", (18543/200000)), ("diarrhoea", (49669/500000)), ("dizziness", (7947/100000)), ("fatigue", (2649/100000)), ("headache", (165563/1000000)), ("nausea", (84437/250000)), ("vomiting", (23841/200000))]), (some (1/50)), false, (some (18)), (some (75)), (some (8)), (some (-87/50)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01180400: TC-5214. -/
def arm253 : Arm :=
  ⟨253, 1180400, ⟨⟨"NCT01180400|TC-5214", "mdd_scale", (1/10), (some false), (some false), (some (-93/50)), (some (173/100)), (some (1/147)), (some (1/73)), (some (70578231292517/125000000000000)), (some [("constipation", (32313/250000)), ("diarrhoea", (47619/1000000)), ("dizziness", (27211/500000)), ("fatigue", (47619/1000000)), ("headache", (176871/1000000)), ("nausea", (47619/500000))]), (some (1/50)), false, (some (18)), (some (65)), (some (16)), (some (-2/5)), "tc-5214", ""⟩, armIntake⟩,
    none⟩

/-- NCT01185340: LY2216684 + SSRI. -/
def arm254 : Arm :=
  ⟨254, 1185340, ⟨⟨"NCT01185340|LY2216684 + SSRI", "mdd_scale", (6/25), none, none, none, none, (some (1/103)), (some (2/241)), (some (591626213592233/3125000000000000)), (some [("dizziness", (14563/1000000)), ("headache", (32767/250000)), ("nausea", (19417/1000000)), ("vomiting", (9709/1000000))]), (some (1/20)), false, (some (18)), none, (some (8)), none, "ly2216684+ssri", "ssri"⟩, armIntake⟩,
    some ⟨⟨"NCT01185340|LY2216684 + SSRI", "mdd_scale", (6/25), none, none, none, none, (some (7/228)), (some (7/218)), (some (3815789473684211/10000000000000000)), (some [("dizziness", (15351/250000)), ("headache", (22807/200000)), ("nausea", (83333/1000000)), ("vomiting", (15351/250000))]), (some (1/20)), false, (some (18)), none, (some (8)), none, "ly2216684+ssri", "ssri"⟩, fixedIntake⟩⟩

/-- NCT01189890: Sitagliptin. -/
def arm255 : Arm :=
  ⟨255, 1189890, ⟨⟨"NCT01189890|Sitagliptin", "t2d_hba1c", (-19/100), (some false), (some true), (some (3/100)), (some (17/50)), (some (7/241)), (some (3/118)), (some (7053941908713693/50000000000000000)), (some []), (some (1/20)), true, (some (65)), (some (85)), (some (30)), (some (7/10)), "sitagliptin phosphate", "glimepiride"⟩, armIntake⟩,
    none⟩

/-- NCT01191268: 0.75 mg LY2189265. -/
def arm256 : Arm :=
  ⟨256, 1191268, ⟨⟨"NCT01191268|0.75 mg LY2189265", "t2d_hba1c", (9/50), (some true), (some true), (some (-33/100)), (some (-1/50)), (some (46/293)), (some (53/296)), (some (1583617747440273/2000000000000000)), (some [("constipation", (10239/500000)), ("diarrhoea", (116041/1000000)), ("fatigue", (23891/1000000)), ("headache", (68259/1000000)), ("nausea", (88737/500000)), ("vomiting", (52901/500000))]), (some (3/100)), true, (some (18)), none, (some (26)), (some (43/20)), "insulin lispro+ly2189265", "insulin glargine+insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT01191268: 1.5 mg LY2189265. -/
def arm257 : Arm :=
  ⟨257, 1191268, ⟨⟨"NCT01191268|1.5 mg LY2189265", "t2d_hba1c", (23/100), (some true), (some true), (some (-19/50)), (some (-7/100)), (some (27/295)), (some (53/296)), (some (3711864406779661/5000000000000000)), (some [("constipation", (20339/500000)), ("diarrhoea", (149153/1000000)), ("fatigue", (4661/125000)), ("headache", (54237/1000000)), ("nausea", (257627/1000000)), ("vomiting", (29661/250000))]), (some (3/100)), true, (some (18)), none, (some (26)), (some (16/5)), "insulin lispro+ly2189265", "insulin glargine+insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT01197508: 0.1 mg BID TC-5214. -/
def arm258 : Arm :=
  ⟨258, 1197508, ⟨⟨"NCT01197508|0.1 mg BID TC-5214", "mdd_scale", (-11/10), (some false), (some false), (some (-53/100)), (some (279/100)), (some (1/87)), (some (1/87)), (some (7816091954022989/20000000000000000)), (some [("constipation", (74713/1000000)), ("diarrhoea", (5747/1000000)), ("dizziness", (12931/250000)), ("fatigue", (34483/1000000)), ("headache", (126437/1000000)), ("nausea", (4023/100000)), ("vomiting", (5747/1000000))]), (some (1/50)), false, (some (18)), (some (65)), (some (16)), (some (-109/100)), "tc-5214", ""⟩, armIntake⟩,
    none⟩

/-- NCT01197508: 1 mg BID TC-5214. -/
def arm259 : Arm :=
  ⟨259, 1197508, ⟨⟨"NCT01197508|1 mg BID TC-5214", "mdd_scale", (-1/2), (some false), (some false), (some (-61/50)), (some (213/100)), (some (2/87)), (some (1/87)), (some (20689655172413793/50000000000000000)), (some [("constipation", (74713/1000000)), ("diarrhoea", (17241/1000000)), ("dizziness", (74713/1000000)), ("fatigue", (57471/1000000)), ("headache", (137931/1000000)), ("nausea", (34483/1000000)), ("vomiting", (5747/500000))]), (some (1/50)), false, (some (18)), (some (65)), (some (16)), (some (-19/20)), "tc-5214", ""⟩, armIntake⟩,
    none⟩

/-- NCT01197508: 4 mg BID TC-5214. -/
def arm260 : Arm :=
  ⟨260, 1197508, ⟨⟨"NCT01197508|4 mg BID TC-5214", "mdd_scale", (-1/2), (some false), (some false), (some (-121/100)), (some (111/50)), (some (2/171)), (some (1/87)), (some (5497076023391813/10000000000000000)), (some [("constipation", (19883/100000)), ("diarrhoea", (2193/125000)), ("dizziness", (76023/1000000)), ("fatigue", (6579/125000)), ("headache", (19883/200000)), ("nausea", (64327/1000000)), ("vomiting", (731/25000))]), (some (1/50)), false, (some (18)), (some (65)), (some (16)), (some (-209/100)), "tc-5214", ""⟩, armIntake⟩,
    none⟩

/-- NCT01202760: 120 mg LY2127399. -/
def arm261 : Arm :=
  ⟨261, 1202760, ⟨⟨"NCT01202760|120 mg LY2127399", "ra_acr20", (29/10), none, none, none, none, (some (1/7)), (some (3/37)), (some (7142857142857143/10000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (142857/1000000)), ("vomiting", (0))]), (some (1/50)), false, (some (18)), none, none, (some (-11/10)), "ly2127399", "ly2127399"⟩, armIntake⟩,
    some ⟨⟨"NCT01202760|120 mg LY2127399", "ra_acr20", (29/10), none, none, none, none, (some (14/379)), (some (7/250)), (some (5738786279683377/12500000000000000)), (some [("constipation", (0)), ("diarrhoea", (5277/250000)), ("dizziness", (15831/500000)), ("fatigue", (13193/1000000)), ("headache", (5277/125000)), ("nausea", (23747/1000000)), ("rash", (5277/1000000)), ("vomiting", (5277/500000))]), (some (1/50)), false, (some (18)), none, none, (some (-11/10)), "ly2127399", "ly2127399"⟩, fixedIntake⟩⟩

/-- NCT01202760: 90 mg LY2127399. -/
def arm262 : Arm :=
  ⟨262, 1202760, ⟨⟨"NCT01202760|90 mg LY2127399", "ra_acr20", (2), none, none, none, none, (some (4/45)), (some (3/37)), (some (37777777777777777/100000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (11111/500000)), ("rash", (0)), ("vomiting", (11111/500000))]), (some (1/50)), false, (some (18)), none, none, (some (-1)), "ly2127399", "ly2127399"⟩, armIntake⟩,
    some ⟨⟨"NCT01202760|90 mg LY2127399", "ra_acr20", (2), none, none, none, none, (some (8/371)), (some (7/250)), (some (41509433962264153/100000000000000000)), (some [("constipation", (13477/1000000)), ("diarrhoea", (21563/1000000)), ("dizziness", (13477/1000000)), ("fatigue", (13477/1000000)), ("headache", (219/6250)), ("nausea", (21563/1000000)), ("rash", (5391/500000)), ("vomiting", (4043/500000))]), (some (1/50)), false, (some (18)), none, none, (some (-1)), "ly2127399", "ly2127399"⟩, fixedIntake⟩⟩

/-- NCT01204775: Saxagliptin. -/
def arm263 : Arm :=
  ⟨263, 1204775, ⟨⟨"NCT01204775|Saxagliptin", "t2d_hba1c", (13/10), none, none, none, none, (some (0)), (some (1/4)), (some (3/4)), (some [("diarrhoea", (1/4)), ("headache", (1/4)), ("vomiting", (1/4))]), (some (1/20)), false, (some (10)), (some (17)), (some (16)), none, "metformin+saxagliptin", "metformin+metformin ir"⟩, armIntake⟩,
    none⟩

/-- NCT01204918: Riluzole addition to SSRI antidepressant. -/
def arm264 : Arm :=
  ⟨264, 1204918, ⟨⟨"NCT01204918|Riluzole addition to SSRI antidepressant", "mdd_scale", (163/100), none, none, none, none, (some (1/25)), (some (1/20)), (some (19/25)), (some [("diarrhoea", (3/25)), ("dizziness", (0)), ("fatigue", (1/5)), ("headache", (7/25)), ("nausea", (1/25)), ("rash", (1/25)), ("vomiting", (0))]), (some (1/20)), false, (some (18)), (some (65)), (some (4)), none, "riluzole", ""⟩, armIntake⟩,
    none⟩

/-- NCT01204918: Riluzole/Placebo addition to SSRI antidepressant. -/
def arm265 : Arm :=
  ⟨265, 1204918, ⟨⟨"NCT01204918|Riluzole/Placebo addition to SSRI antidepressant", "mdd_scale", (-47/50), none, none, none, none, (some (0)), (some (1/20)), (some (1987179487179487/2500000000000000)), (some [("diarrhoea", (179487/1000000)), ("dizziness", (25641/250000)), ("fatigue", (76923/500000)), ("headache", (282051/1000000)), ("nausea", (25641/125000)), ("rash", (76923/1000000)), ("vomiting", (25641/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (4)), none, "riluzole", ""⟩, armIntake⟩,
    none⟩

/-- NCT01215097: Linagliptin. -/
def arm266 : Arm :=
  ⟨266, 1215097, ⟨⟨"NCT01215097|Linagliptin", "t2d_hba1c", (13/25), (some true), (some true), (some (-7/10)), (some (-17/50)), (some (4/205)), (some (1/50)), (some (14146341463414633/100000000000000000)), (some [("diarrhoea", (2439/100000))]), (some (1/50)), false, (some (18)), (some (80)), (some (24)), none, "linagliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01217073: Omarigliptin 0.25 mg (Base). -/
def arm267 : Arm :=
  ⟨267, 1217073, ⟨⟨"NCT01217073|Omarigliptin 0.25 mg (Base)", "t2d_hba1c", (7/25), (some true), (some true), (some (-1/2)), (some (-3/50)), (some (0)), (some (0)), (some (165929203539823/3125000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "omarigliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01217073: Omarigliptin 1 mg (Base). -/
def arm268 : Arm :=
  ⟨268, 1217073, ⟨⟨"NCT01217073|Omarigliptin 1 mg (Base)", "t2d_hba1c", (1/2), (some true), (some true), (some (-71/100)), (some (-7/25)), (some (1/115)), (some (0)), (some (6086956521739131/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "omarigliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01217073: Omarigliptin 10 mg (Base). -/
def arm269 : Arm :=
  ⟨269, 1217073, ⟨⟨"NCT01217073|Omarigliptin 10 mg (Base)", "t2d_hba1c", (67/100), (some true), (some true), (some (-22/25)), (some (-9/20)), (some (2/115)), (some (0)), (some (1358695652173913/31250000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "omarigliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01217073: Omarigliptin 25 mg (Base). -/
def arm270 : Arm :=
  ⟨270, 1217073, ⟨⟨"NCT01217073|Omarigliptin 25 mg (Base)", "t2d_hba1c", (71/100), (some true), (some true), (some (-93/100)), (some (-1/2)), (some (1/38)), (some (0)), (some (3070175438596491/50000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "omarigliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01217073: Omarigliptin 3 mg (Base). -/
def arm271 : Arm :=
  ⟨271, 1217073, ⟨⟨"NCT01217073|Omarigliptin 3 mg (Base)", "t2d_hba1c", (49/100), (some true), (some true), (some (-7/10)), (some (-27/100)), (some (0)), (some (0)), (some (3508771929824561/100000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (70)), (some (12)), none, "omarigliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01232452: Pemetrexed + Cisplatin + Cixutumumab. -/
def arm272 : Arm :=
  ⟨272, 1232452, ⟨⟨"NCT01232452|Pemetrexed + Cisplatin + Cixutumumab", "nsclc_pfs", (23/100), (some false), (some false), (some (73/100)), (some (147/100)), (some (49/85)), (some (31/81)), (some (9764705882352941/10000000000000000)), (some [("constipation", (317647/1000000)), ("diarrhoea", (223529/1000000)), ("dizziness", (32353/250000)), ("fatigue", (423529/1000000)), ("nausea", (132353/250000)), ("rash", (82353/1000000)), ("vomiting", (42647/125000))]), (some (1/20)), true, (some (18)), none, none, (some (3/10)), "cisplatin+cixutumumab+pemetrexed", "cisplatin+pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT01248468: Aspirin, acetaminophen and caffeine. -/
def arm273 : Arm :=
  ⟨273, 1248468, ⟨⟨"NCT01248468|Aspirin, acetaminophen and caffeine", "migraine_painfree", (83/10), none, none, none, none, (some (0)), (some (0)), (some (3007518796992481/100000000000000000)), (some [("nausea", (1203/40000))]), (some (1/20)), false, (some (18)), none, (some (2381/200000)), none, "aspirin, acetaminophen and caffeine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01272193: IDegAsp OD. -/
def arm274 : Arm :=
  ⟨274, 1272193, ⟨⟨"NCT01272193|IDegAsp OD", "t2d_hba1c", (13/100), none, none, none, none, (some (5/147)), (some (3/149)), (some (5034013605442177/20000000000000000)), (some []), (some (1/20)), true, (some (20)), none, (some (26)), (some (0)), "insulin degludec/insulin aspart+insulin glargine", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01289119: Alogliptin Monotherapy. -/
def arm275 : Arm :=
  ⟨275, 1289119, ⟨⟨"NCT01289119|Alogliptin Monotherapy", "t2d_hba1c", (57/100), (some true), (some true), (some (-39/50)), (some (-37/100)), (some (1/46)), (some (1/46)), (some (2608695652173913/20000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (16)), (some (-33/100)), "alogliptin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01289119: Metformin + Alogliptin Add-on Therapy. -/
def arm276 : Arm :=
  ⟨276, 1289119, ⟨⟨"NCT01289119|Metformin + Alogliptin Add-on Therapy", "t2d_hba1c", (49/100), none, none, none, none, (some (0)), (some (1/46)), (some (707070707070707/10000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (16)), (some (-61/100)), "alogliptin+metformin", ""⟩, armIntake⟩,
    none⟩

/-- NCT01289119: Pioglitazone + Alogliptin Add-on Therapy. -/
def arm277 : Arm :=
  ⟨277, 1289119, ⟨⟨"NCT01289119|Pioglitazone + Alogliptin Add-on Therapy", "t2d_hba1c", (17/50), none, none, none, none, (some (1/61)), (some (1/46)), (some (1180327868852459/4000000000000000)), (some []), (some (1/20)), false, (some (18)), (some (75)), (some (16)), (some (-89/100)), "alogliptin+pioglitazone", ""⟩, armIntake⟩,
    none⟩

/-- NCT01296412: Sitagliptin +/ - glimepiride. -/
def arm278 : Arm :=
  ⟨278, 1296412, ⟨⟨"NCT01296412|Sitagliptin +/- glimepiride", "t2d_hba1c", (-1/10), (some false), (some false), (some (-1/20)), (some (23/100)), (some (17/326)), (some (1/27)), (some (3558282208588957/20000000000000000)), (some [("diarrhoea", (671/31250)), ("nausea", (1227/40000)), ("vomiting", (3681/200000))]), (some (1/20)), true, (some (18)), (some (79)), (some (26)), none, "glimepiride+metformin+sitagliptin", "liraglutide+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01340664: Canagliflozin 150 mg bid. -/
def arm279 : Arm :=
  ⟨279, 1340664, ⟨⟨"NCT01340664|Canagliflozin 150 mg bid", "t2d_hba1c", (3/5), (some true), (some true), (some (-99/125)), (some (-407/1000)), (some (1/31)), (some (1/93)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (80)), (some (18)), none, "canagliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01340664: Canagliflozin 50 mg bid. -/
def arm280 : Arm :=
  ⟨280, 1340664, ⟨⟨"NCT01340664|Canagliflozin 50 mg bid", "t2d_hba1c", (11/25), (some true), (some true), (some (-637/1000)), (some (-251/1000)), (some (0)), (some (1/93)), (some (0)), (some []), (some (1/20)), false, (some (18)), (some (80)), (some (18)), none, "canagliflozin+metformin", "metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01342965: Erlotinib. -/
def arm281 : Arm :=
  ⟨281, 1342965, ⟨⟨"NCT01342965|Erlotinib", "nsclc_pfs", (11/2), none, none, none, none, (some (1/5)), (some (2/13)), (some (9/10)), (some [("constipation", (9091/500000)), ("diarrhoea", (89091/200000)), ("dizziness", (15909/250000)), ("fatigue", (10909/200000)), ("headache", (9091/200000)), ("nausea", (9091/200000)), ("rash", (709091/1000000)), ("vomiting", (15909/250000))]), (some (1/20)), true, (some (18)), none, (some (2609/50)), (some (9/5)), "erlotinib", "chemotherapy"⟩, armIntake⟩,
    none⟩

/-- NCT01355081: Vortioxetine 10 mg. -/
def arm282 : Arm :=
  ⟨282, 1355081, ⟨⟨"NCT01355081|Vortioxetine 10 mg", "mdd_scale", (26/25), (some false), (some false), (some (-3461/1000)), (some (1387/1000)), (some (1/122)), (some (1/124)), (some (7622950819672131/10000000000000000)), (some [("constipation", (5123/125000)), ("diarrhoea", (106557/1000000)), ("dizziness", (5123/125000)), ("fatigue", (2459/100000)), ("headache", (2459/50000)), ("nausea", (57377/200000)), ("rash", (8197/1000000)), ("vomiting", (2459/100000))]), (some (0)), false, (some (20)), (some (75)), (some (8)), (some (7/50)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01355081: Vortioxetine 5 mg. -/
def arm283 : Arm :=
  ⟨283, 1355081, ⟨⟨"NCT01355081|Vortioxetine 5 mg", "mdd_scale", (203/100), (some false), (some false), (some (-4467/1000)), (some (413/1000)), (some (1/119)), (some (1/124)), (some (6722689075630253/10000000000000000)), (some [("constipation", (16807/1000000)), ("diarrhoea", (42017/500000)), ("dizziness", (16807/1000000)), ("fatigue", (0)), ("headache", (42017/500000)), ("nausea", (168067/1000000)), ("rash", (33613/1000000)), ("vomiting", (2521/100000))]), (some (0)), false, (some (20)), (some (75)), (some (8)), (some (29/25)), "vortioxetine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01359943: secukinumab 10 mg/kg i.v. loading. -/
def arm284 : Arm :=
  ⟨284, 1359943, ⟨⟨"NCT01359943|secukinumab 10 mg/kg i.v. loading", "ra_acr20", (25/2), none, none, none, none, (some (1/44)), (some (1/44)), (some (9659090909090909/50000000000000000)), (some [("constipation", (2841/250000)), ("diarrhoea", (2841/250000)), ("headache", (22727/1000000)), ("nausea", (22727/1000000)), ("rash", (2841/250000))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (91/10)), "secukinumab", "secukinumab"⟩, armIntake⟩,
    none⟩

/-- NCT01359943: secukinumab 150 mg s.c. loading. -/
def arm285 : Arm :=
  ⟨285, 1359943, ⟨⟨"NCT01359943|secukinumab 150 mg s.c. loading", "ra_acr20", (4), none, none, none, none, (some (3/89)), (some (1/44)), (some (1348314606741573/4000000000000000)), (some [("constipation", (0)), ("diarrhoea", (2809/250000)), ("headache", (2809/62500)), ("nausea", (2809/250000)), ("rash", (2809/250000))]), (some (1/50)), false, (some (18)), none, (some (12)), (some (33/5)), "secukinumab", "secukinumab"⟩, armIntake⟩,
    none⟩

/-- NCT01413204: TA-7284 High. -/
def arm286 : Arm :=
  ⟨286, 1413204, ⟨⟨"NCT01413204|TA-7284 High", "t2d_hba1c", (21/20), none, none, none, none, (some (1/89)), (some (2/93)), (some (1544943820224719/2500000000000000)), (some [("constipation", (2809/62500)), ("diarrhoea", (2809/250000)), ("dizziness", (0)), ("headache", (2809/250000)), ("nausea", (2809/250000)), ("rash", (2809/250000))]), (some (0)), false, (some (20)), none, (some (24)), none, "ta-7284 high", ""⟩, armIntake⟩,
    none⟩

/-- NCT01413204: TA-7284 Low. -/
def arm287 : Arm :=
  ⟨287, 1413204, ⟨⟨"NCT01413204|TA-7284 Low", "t2d_hba1c", (103/100), none, none, none, none, (some (1/90)), (some (2/93)), (some (1638888888888889/2500000000000000)), (some [("constipation", (11111/1000000)), ("diarrhoea", (11111/1000000)), ("dizziness", (0)), ("headache", (11111/1000000)), ("nausea", (0)), ("rash", (0))]), (some (0)), false, (some (20)), none, (some (24)), none, "ta-7284 low", ""⟩, armIntake⟩,
    none⟩

/-- NCT01419197: Trastuzumab emtansine. -/
def arm288 : Arm :=
  ⟨288, 1419197, ⟨⟨"NCT01419197|Trastuzumab emtansine", "breast_pfs", (29/10), (some true), (some true), (some (211/500)), (some (661/1000)), (some (19/94)), (some (41/184)), (some (1574468085106383/2000000000000000)), (some [("constipation", (18617/250000)), ("diarrhoea", (106383/1000000)), ("dizziness", (6383/100000)), ("fatigue", (106383/1000000)), ("headache", (170213/1000000)), ("nausea", (170213/1000000)), ("rash", (0)), ("vomiting", (106383/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (69/10)), "trastuzumab emtansine", "treatment of physician's choice"⟩, armIntake⟩,
    some ⟨⟨"NCT01419197|Trastuzumab emtansine", "breast_pfs", (29/10), (some true), (some true), (some (211/500)), (some (661/1000)), (some (102/403)), (some (41/184)), (some (9205955334987593/10000000000000000)), (some [("constipation", (8933/40000)), ("diarrhoea", (16129/125000)), ("dizziness", (76923/1000000)), ("fatigue", (305211/1000000)), ("headache", (248139/1000000)), ("nausea", (8933/25000)), ("rash", (33499/500000)), ("vomiting", (191067/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (69/10)), "trastuzumab emtansine", "treatment of physician's choice"⟩, fixedIntake⟩⟩

/-- NCT01421459: LY2963016 + OAMs. -/
def arm289 : Arm :=
  ⟨289, 1421459, ⟨⟨"NCT01421459|LY2963016 + OAMs", "t2d_hba1c", (-13/250), (some false), (some false), (some (-7/100)), (some (7/40)), (some (15/376)), (some (9/190)), (some (1/2)), (some [("constipation", (5319/500000)), ("diarrhoea", (374/15625)), ("dizziness", (15957/1000000)), ("headache", (21277/1000000)), ("nausea", (21277/1000000)), ("vomiting", (6649/500000))]), (some (1/100)), true, (some (18)), none, none, (some (117/500)), "ly2963016+oams", "lantus+oams"⟩, armIntake⟩,
    none⟩

/-- NCT01426789: Secukinumab. -/
def arm290 : Arm :=
  ⟨290, 1426789, ⟨⟨"NCT01426789|Secukinumab", "ra_acr20", (69/2), none, none, none, none, (some (1/17)), (some (1/16)), (some (2389705882352941/12500000000000000)), (some [("diarrhoea", (22059/500000)), ("vomiting", (0))]), (some (3/100)), false, (some (18)), none, (some (12)), (some (158/5)), "secukinumab", ""⟩, armIntake⟩,
    none⟩

/-- NCT01427920: Subject-driven titration BIAsp 30 (BID) + metformin. -/
def arm291 : Arm :=
  ⟨291, 1427920, ⟨⟨"NCT01427920|Subject-driven titration BIAsp 30 (BID) + metformin", "t2d_hba1c", (-1/4), (some false), (some true), (some (1/25)), (some (23/50)), (some (1/87)), (some (3/173)), (some (0)), (some []), (some (1/20)), true, (some (18)), none, (some (20)), none, "biphasic insulin aspart 30", "biphasic insulin aspart 30"⟩, armIntake⟩,
    none⟩

/-- NCT01427933: Ramucirumab and Eribulin. -/
def arm292 : Arm :=
  ⟨292, 1427933, ⟨⟨"NCT01427933|Ramucirumab and Eribulin", "breast_pfs", (3/10), none, none, none, none, (some (26/69)), (some (12/65)), (some (1213768115942029/1250000000000000)), (some [("constipation", (57971/200000)), ("diarrhoea", (246377/1000000)), ("dizziness", (57971/500000)), ("fatigue", (155797/250000)), ("headache", (48913/125000)), ("nausea", (405797/1000000)), ("rash", (4529/62500)), ("vomiting", (137681/500000))]), (some (1/20)), true, (some (18)), none, none, (some (2)), "eribulin+ramucirumab", "eribulin"⟩, armIntake⟩,
    none⟩

/-- NCT01434186: Arm 1: Saxagliptin +Metformin XR/IR. -/
def arm293 : Arm :=
  ⟨293, 1434186, ⟨⟨"NCT01434186|Arm 1: Saxagliptin +Metformin XR/IR", "t2d_hba1c", (19/10), none, none, none, none, (some (0)), (some (0)), (some (1)), (some [("dizziness", (1/4)), ("headache", (1/2))]), (some (1/20)), false, (some (10)), (some (17)), (some (16)), none, "metformin ir+metformin xr+saxagliptin", "metformin ir+metformin xr"⟩, armIntake⟩,
    none⟩

/-- NCT01435616: LY2605541. -/
def arm294 : Arm :=
  ⟨294, 1435616, ⟨⟨"NCT01435616|LY2605541", "t2d_hba1c", (3/10), none, none, none, none, (some (105/1003)), (some (73/535)), (some (1461615154536391/2000000000000000)), (some [("diarrhoea", (5683/100000)), ("dizziness", (997/31250)), ("fatigue", (6979/200000)), ("headache", (42373/500000)), ("nausea", (36889/1000000)), ("vomiting", (6979/200000))]), (some (3/100)), true, (some (18)), none, (some (52)), (some (51/100)), "ly2605541", "glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01436149: Antidepressant + SPD489. -/
def arm295 : Arm :=
  ⟨295, 1436149, ⟨⟨"NCT01436149|Antidepressant + SPD489", "mdd_scale", (-1/5), (some false), (some false), (some (-17/10)), (some (2)), (some (1/67)), (some (5/201)), (some (3482587064676617/10000000000000000)), (some [("headache", (64677/1000000)), ("nausea", (64677/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (8)), none, "spd489", ""⟩, armIntake⟩,
    none⟩

/-- NCT01436162: Antidepressant + SPD489. -/
def arm296 : Arm :=
  ⟨296, 1436162, ⟨⟨"NCT01436162|Antidepressant + SPD489", "mdd_scale", (1/2), (some false), (some false), (some (-23/10)), (some (13/10)), (some (1/211)), (some (1/213)), (some (3412322274881517/10000000000000000)), (some [("headache", (118483/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (8)), none, "antidepressant + spd489", ""⟩, armIntake⟩,
    none⟩

/-- NCT01456195: Fasiglifam 25 mg. -/
def arm297 : Arm :=
  ⟨297, 1456195, ⟨⟨"NCT01456195|Fasiglifam 25 mg", "t2d_hba1c", (12/25), (some true), (some true), (some (-18/25)), (some (-6/25)), (some (3/137)), (some (3/143)), (some (21897810218978103/500000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), none, "fasiglifam", ""⟩, armIntake⟩,
    none⟩

/-- NCT01456195: Fasiglifam 50 mg. -/
def arm298 : Arm :=
  ⟨298, 1456195, ⟨⟨"NCT01456195|Fasiglifam 50 mg", "t2d_hba1c", (19/25), (some true), (some true), (some (-1)), (some (-13/25)), (some (1/47)), (some (3/143)), (some (4964539007092199/100000000000000000)), (some []), (some (1/20)), false, (some (18)), none, (some (24)), none, "fasiglifam", ""⟩, armIntake⟩,
    none⟩

/-- NCT01468987: LY2605541 + Insulin Lispro. -/
def arm299 : Arm :=
  ⟨299, 1468987, ⟨⟨"NCT01468987|LY2605541 + Insulin Lispro", "t2d_hba1c", (21/100), none, none, none, none, (some (79/691)), (some (63/677)), (some (1476121562952243/2500000000000000)), (some [("constipation", (521/40000)), ("diarrhoea", (8683/250000)), ("dizziness", (521/40000)), ("fatigue", (8683/1000000)), ("headache", (8683/500000)), ("nausea", (4631/200000)), ("rash", (521/40000)), ("vomiting", (15919/1000000))]), (some (1/100)), true, (some (18)), none, (some (26)), (some (24/25)), "insulin lispro+ly2605541", "insulin glargine+insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT01469000: 250 mg Gefitinib/500 mg Pemetrexed. -/
def arm300 : Arm :=
  ⟨300, 1469000, ⟨⟨"NCT01469000|250 mg Gefitinib/500 mg Pemetrexed", "nsclc_pfs", (129/25), (some true), (some true), (some (12/25)), (some (93/100)), (some (31/126)), (some (9/65)), (some (4880952380952381/5000000000000000)), (some [("constipation", (111111/500000)), ("diarrhoea", (547619/1000000)), ("dizziness", (166667/1000000)), ("fatigue", (357143/1000000)), ("headache", (111111/1000000)), ("nausea", (325397/1000000)), ("rash", (166667/1000000)), ("vomiting", (47619/250000))]), (some (0)), true, (some (18)), none, none, (some (667/100)), "gefitinib+pemetrexed", "gefitinib"⟩, armIntake⟩,
    none⟩

/-- NCT01469013: 8-mg Baricitinib (LY3009104). -/
def arm301 : Arm :=
  ⟨301, 1469013, ⟨⟨"NCT01469013|8-mg Baricitinib (LY3009104)", "ra_acr20", (46), none, none, none, none, (some (1/4)), (some (1/49)), (some (4791666666666667/5000000000000000)), (some [("constipation", (41667/1000000)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (41667/1000000)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "baricitinib+methotrexate", "methotrexate"⟩, armIntake⟩,
    some ⟨⟨"NCT01469013|8-mg Baricitinib (LY3009104)", "ra_acr20", (46), none, none, none, none, (some (1/24)), (some (1/49)), (some (3541666666666667/5000000000000000)), (some [("constipation", (0)), ("diarrhoea", (0)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (0)), ("nausea", (0)), ("rash", (0)), ("vomiting", (0))]), (some (0)), false, (some (20)), (some (75)), (some (12)), none, "baricitinib+methotrexate", "methotrexate"⟩, fixedIntake⟩⟩

/-- NCT01469377: Cariprazine 1-2 mg. -/
def arm302 : Arm :=
  ⟨302, 1469377, ⟨⟨"NCT01469377|Cariprazine 1-2 mg", "mdd_scale", (9/10), (some false), (some false), (some (-12/5)), (some (3/5)), (some (0)), (some (1/266)), (some (69253663003663/156250000000000)), (some [("constipation", (10989/500000)), ("diarrhoea", (3663/125000)), ("dizziness", (3663/100000)), ("fatigue", (32967/500000)), ("headache", (10989/125000)), ("nausea", (69597/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (8)), none, "cariprazine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01469377: Cariprazine 2-4.5 mg. -/
def arm303 : Arm :=
  ⟨303, 1469377, ⟨⟨"NCT01469377|Cariprazine 2-4.5 mg", "mdd_scale", (21/10), (some true), (some true), (some (-37/10)), (some (-3/5)), (some (1/91)), (some (1/266)), (some (6556776556776557/10000000000000000)), (some [("constipation", (25641/500000)), ("diarrhoea", (3663/125000)), ("dizziness", (25641/500000)), ("fatigue", (98901/1000000)), ("headache", (10989/125000)), ("nausea", (25641/200000))]), (some (1/20)), false, (some (18)), (some (65)), (some (8)), none, "cariprazine", ""⟩, armIntake⟩,
    none⟩

/-- NCT01473381: Vilazodone 20 mg/day. -/
def arm304 : Arm :=
  ⟨304, 1473381, ⟨⟨"NCT01473381|Vilazodone 20 mg/day", "mdd_scale", (257/100), (some true), (some true), (some (-43/10)), (some (-21/25)), (some (1/72)), (some (3/281)), (some (2916666666666667/5000000000000000)), (some [("diarrhoea", (260417/1000000)), ("dizziness", (1/16)), ("fatigue", (19097/500000)), ("headache", (145833/1000000)), ("nausea", (107639/500000)), ("vomiting", (19097/500000))]), (some (1/20)), false, (some (18)), (some (70)), (some (10)), none, "vilazodone", ""⟩, armIntake⟩,
    none⟩

/-- NCT01473381: Vilazodone 40 mg/day. -/
def arm305 : Arm :=
  ⟨305, 1473381, ⟨⟨"NCT01473381|Vilazodone 40 mg/day", "mdd_scale", (141/50), (some true), (some true), (some (-457/100)), (some (-53/50)), (some (4/287)), (some (3/281)), (some (3083623693379791/5000000000000000)), (some [("diarrhoea", (33101/125000)), ("dizziness", (31359/500000)), ("fatigue", (4791/125000)), ("headache", (142857/1000000)), ("nausea", (120209/500000)), ("vomiting", (33101/500000))]), (some (1/20)), false, (some (18)), (some (70)), (some (10)), none, "vilazodone", ""⟩, armIntake⟩,
    none⟩

/-- NCT01473394: Vilazodone. -/
def arm306 : Arm :=
  ⟨306, 1473394, ⟨⟨"NCT01473394|Vilazodone", "mdd_scale", (51/10), (some true), (some true), (some (-3443/500)), (some (-3347/1000)), (some (1/85)), (some (2/253)), (some (5843137254901961/10000000000000000)), (some [("diarrhoea", (32549/100000)), ("dizziness", (17647/250000)), ("headache", (47059/500000)), ("nausea", (247059/1000000))]), (some (1/20)), false, (some (18)), (some (70)), (some (8)), none, "vilazodone", ""⟩, armIntake⟩,
    none⟩

/-- NCT01485614: Sitagliptin. -/
def arm307 : Arm :=
  ⟨307, 1485614, ⟨⟨"NCT01485614|Sitagliptin", "t2d_hba1c", (11/100), none, none, none, none, (some (2/19)), (some (7/90)), (some (1305263157894737/2000000000000000)), (some [("diarrhoea", (84211/1000000)), ("dizziness", (31579/1000000)), ("headache", (94737/1000000)), ("nausea", (6579/125000)), ("vomiting", (31579/500000))]), (some (1/20)), false, (some (10)), (some (17)), (some (20)), none, "glycemic rescue 1+glycemic rescue 2+sitagliptin", "glycemic rescue 1+glycemic rescue 2+metformin"⟩, armIntake⟩,
    none⟩

/-- NCT01488071: Vortioxetine 10 mg or 20 mg. -/
def arm308 : Arm :=
  ⟨308, 1488071, ⟨⟨"NCT01488071|Vortioxetine 10 mg or 20 mg", "mdd_scale", (43/20), (some true), (some true), (some (-351/100)), (some (-81/100)), (some (3/253)), (some (2/121)), (some (3241106719367589/10000000000000000)), (some [("dizziness", (35573/500000)), ("headache", (102767/1000000)), ("nausea", (32411/200000))]), (some (1/20)), true, (some (18)), (some (75)), (some (8)), none, "vortioxetine", "agomelatine"⟩, armIntake⟩,
    none⟩

/-- NCT01491737: Arm A: Pertuzumab + Trastuzumab + AI +/ - Chemotherapy. -/
def arm309 : Arm :=
  ⟨309, 1491737, ⟨⟨"NCT01491737|Arm A: Pertuzumab + Trastuzumab + AI +/- Chemotherapy", "breast_pfs", (309/100), (some true), (some true), (some (12/25)), (some (89/100)), (some (46/127)), (some (7/31)), (some (1889763779527559/2000000000000000)), (some [("constipation", (35433/250000)), ("diarrhoea", (551181/1000000)), ("dizziness", (82677/500000)), ("fatigue", (82677/500000)), ("headache", (43307/250000)), ("nausea", (370079/1000000)), ("rash", (90551/500000)), ("vomiting", (122047/500000))]), (some (1/20)), true, (some (18)), none, none, none, "aromatase inhibitor+induction chemotherapy+pertuzumab+trastuzumab", "aromatase inhibitor+induction chemotherapy+trastuzumab"⟩, armIntake⟩,
    none⟩

/-- NCT01523587: Afatinib. -/
def arm310 : Arm :=
  ⟨310, 1523587, ⟨⟨"NCT01523587|Afatinib", "nsclc_pfs", (69/100), (some true), (some true), (some (693/1000)), (some (239/250)), (some (87/196)), (some (35/79)), (some (4885204081632653/5000000000000000)), (some [("constipation", (54847/500000)), ("diarrhoea", (72449/100000)), ("dizziness", (7653/250000)), ("fatigue", (20727/125000)), ("nausea", (206633/1000000)), ("rash", (1/2)), ("vomiting", (122449/1000000))]), (some (1/20)), true, (some (18)), none, none, (some (21/20)), "afatinib", "erlotinib"⟩, armIntake⟩,
    none⟩

/-- NCT01544179: Gefitinib. -/
def arm311 : Arm :=
  ⟨311, 1544179, ⟨⟨"NCT01544179|Gefitinib", "nsclc_pfs", (0), none, none, none, none, (some (19/66)), (some (7/33)), (some (946969696969697/1000000000000000)), (some [("constipation", (32197/125000)), ("diarrhoea", (162879/500000)), ("dizziness", (34091/500000)), ("fatigue", (212121/1000000)), ("headache", (83333/1000000)), ("nausea", (159091/250000)), ("rash", (28409/250000)), ("vomiting", (409091/1000000))]), (some (0)), false, (some (18)), (some (130)), none, (some (-12/5)), "cisplatin+gefitinib+pemetrexed", "cisplatin+pemetrexed"⟩, armIntake⟩,
    none⟩

/-- NCT01545388: Metformin 250 mg b.i.d.. -/
def arm312 : Arm :=
  ⟨312, 1545388, ⟨⟨"NCT01545388|Metformin 250 mg b.i.d.", "t2d_hba1c", (339/500), (some true), (some true), (some (-217/250)), (some (-489/1000)), (some (2/133)), (some (0)), (some (2631578947368421/10000000000000000)), (some [("constipation", (18797/500000))]), (some (1/20)), false, (some (20)), (some (74)), (some (24)), none, "metformin+sitagliptin", "sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01545388: Metformin 500 mg q.d.. -/
def arm313 : Arm :=
  ⟨313, 1545388, ⟨⟨"NCT01545388|Metformin 500 mg q.d.", "t2d_hba1c", (21/40), (some true), (some true), (some (-713/1000)), (some (-337/1000)), (some (2/69)), (some (0)), (some (21014492753623187/100000000000000000)), (some [("constipation", (57971/1000000))]), (some (1/20)), false, (some (20)), (some (74)), (some (24)), none, "metformin+sitagliptin", "sitagliptin"⟩, armIntake⟩,
    none⟩

/-- NCT01558271: LY2189265. -/
def arm314 : Arm :=
  ⟨314, 1558271, ⟨⟨"NCT01558271|LY2189265", "t2d_hba1c", (157/100), (some true), (some true), (some (-179/100)), (some (-27/20)), (some (9/280)), (some (1/14)), (some (13/20)), (some [("constipation", (78571/1000000)), ("diarrhoea", (71429/1000000)), ("dizziness", (3571/1000000)), ("fatigue", (3571/1000000)), ("headache", (7143/1000000)), ("nausea", (30357/500000)), ("rash", (3571/1000000)), ("vomiting", (17857/1000000))]), (some (0)), false, (some (20)), none, (some (26)), (some (-61/100)), "ly2189265", "ly2189265"⟩, armIntake⟩,
    none⟩

/-- NCT01571453: Vortioxetine (Lu AA21004). -/
def arm315 : Arm :=
  ⟨315, 1571453, ⟨⟨"NCT01571453|Vortioxetine (Lu AA21004)", "mdd_scale", (6/5), (some false), (some false), (some (-303/100)), (some (63/100)), (some (2/211)), (some (4/113)), (some (533175355450237/1250000000000000)), (some [("constipation", (21327/500000)), ("dizziness", (21327/250000)), ("headache", (80569/1000000)), ("nausea", (120853/500000))]), (some (1/20)), true, (some (18)), (some (65)), (some (8)), none, "vortioxetine", "venlafaxine extended release"⟩, armIntake⟩,
    none⟩

/-- NCT01572740: Lira+Insulin. -/
def arm316 : Arm :=
  ⟨316, 1572740, ⟨⟨"NCT01572740|Lira+Insulin", "t2d_hba1c", (13/10), (some true), (some true), (some (-147/100)), (some (-113/100)), (some (6/127)), (some (2/65)), (some (1830708661417323/2500000000000000)), (some [("constipation", (11811/100000)), ("diarrhoea", (11811/100000)), ("headache", (3937/62500)), ("nausea", (27559/250000))]), (some (1/20)), false, (some (20)), none, (some (16)), (some (7/50)), "insulin+liraglutide", "insulin"⟩, armIntake⟩,
    none⟩

/-- NCT01582451: LY2605541. -/
def arm317 : Arm :=
  ⟨317, 1582451, ⟨⟨"NCT01582451|LY2605541", "t2d_hba1c", (53/100), none, none, none, none, (some (36/305)), (some (22/159)), (some (3655737704918033/5000000000000000)), (some [("diarrhoea", (12459/200000)), ("dizziness", (22951/1000000)), ("headache", (2459/50000)), ("nausea", (2459/62500)), ("rash", (32787/1000000))]), (some (3/100)), true, (some (18)), none, (some (26)), (some (11/25)), "ly2605541", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT01584232: LY2189265 + OAM. -/
def arm318 : Arm :=
  ⟨318, 1584232, ⟨⟨"NCT01584232|LY2189265 + OAM", "t2d_hba1c", (27/50), (some true), (some true), (some (-67/100)), (some (-41/100)), (some (9/181)), (some (1/60)), (some (3674033149171271/5000000000000000)), (some [("constipation", (44199/500000)), ("diarrhoea", (121547/1000000)), ("dizziness", (0)), ("fatigue", (0)), ("headache", (663/40000)), ("nausea", (93923/1000000)), ("rash", (221/20000)), ("vomiting", (12431/250000))]), (some (0)), true, (some (20)), none, (some (26)), (some (71/50)), "biguanide+ly2189265+sulfonylureas", "biguanide+insulin glargine+sulfonylureas"⟩, armIntake⟩,
    none⟩

/-- NCT01599104: LCZ696 200 mg. -/
def arm319 : Arm :=
  ⟨319, 1599104, ⟨⟨"NCT01599104|LCZ696 200 mg", "htn_sbp", (501/100), none, none, none, none, (some (1/387)), (some (7/389)), (some (6201550387596899/50000000000000000)), (some []), (some (1/50)), true, (some (20)), none, (some (8)), (some (37/20)), "lcz696", "olmesartan"⟩, armIntake⟩,
    none⟩

/-- NCT01599104: LCZ696 400 mg. -/
def arm320 : Arm :=
  ⟨320, 1599104, ⟨⟨"NCT01599104|LCZ696 400 mg", "htn_sbp", (349/50), none, none, none, none, (some (1/385)), (some (7/389)), (some (762987012987013/6250000000000000)), (some []), (some (1/50)), true, (some (20)), none, (some (8)), (some (72/25)), "lcz696", "olmesartan"⟩, armIntake⟩,
    none⟩

/-- NCT01613248: MK-1602 1 mg. -/
def arm321 : Arm :=
  ⟨321, 1613248, ⟨⟨"NCT01613248|MK-1602 1 mg", "migraine_painfree", (-33/10), none, none, none, none, (some (0)), (some (0)), (some (102803738317757/500000000000000)), (some [("dizziness", (37383/500000)), ("nausea", (65421/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (2381/200000)), (some (-36/5)), "mk-1602+rescue medication", "rescue medication"⟩, armIntake⟩,
    none⟩

end Organum.Results

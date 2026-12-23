import Results.Raw.ArmIntake

/-!
# Results.Raw.Arms4

Trial arms with posted serious adverse event counts.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- NCT05048719: 12 mg LY3502970. -/
def arm633 : Arm :=
  ⟨633, 5048719, ⟨⟨"NCT05048719|12 mg LY3502970", "t2d_hba1c", (37/25), (some true), (some true), (some (-37/20)), (some (-28/25)), (some (1/56)), (some (3/55)), (some (7142857142857143/10000000000000000)), (some [("constipation", (1/8)), ("diarrhoea", (80357/500000)), ("dizziness", (17857/1000000)), ("fatigue", (44643/500000)), ("headache", (17857/500000)), ("nausea", (3/8)), ("vomiting", (107143/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (26)), (some (43/10)), "ly3502970", ""⟩, armIntake⟩,
    none⟩

/-- NCT05048719: 24 mg LY3502970. -/
def arm634 : Arm :=
  ⟨634, 5048719, ⟨⟨"NCT05048719|24 mg LY3502970", "t2d_hba1c", (34/25), (some true), (some true), (some (-7/4)), (some (-49/50)), (some (5/47)), (some (3/55)), (some (425531914893617/625000000000000)), (some [("constipation", (6383/50000)), ("diarrhoea", (18617/125000)), ("dizziness", (42553/1000000)), ("fatigue", (0)), ("headache", (42553/1000000)), ("nausea", (170213/500000)), ("vomiting", (69149/250000))]), (some (1/20)), false, (some (18)), (some (75)), (some (26)), (some (15/2)), "ly3502970", ""⟩, armIntake⟩,
    none⟩

/-- NCT05081167: REL-1017. -/
def arm635 : Arm :=
  ⟨635, 5081167, ⟨⟨"NCT05081167|REL-1017", "mdd_scale", (9/10), none, none, none, none, (some (0)), (some (0)), (some (16810344827586207/50000000000000000)), (some [("dizziness", (86207/1000000)), ("fatigue", (12931/250000)), ("headache", (112069/1000000)), ("nausea", (23707/250000))]), (some (1/20)), false, (some (18)), (some (65)), (some (4)), none, "rel-1017", ""⟩, armIntake⟩,
    none⟩

/-- NCT05113771: Liafensine 2mg. -/
def arm636 : Arm :=
  ⟨636, 5113771, ⟨⟨"NCT05113771|Liafensine 2mg", "mdd_scale", (9/2), none, none, none, none, (some (3/64)), (some (2/67)), (some (37/64)), (some [("constipation", (3/32)), ("dizziness", (1/32)), ("fatigue", (1/64)), ("nausea", (5/64))]), (some (1/20)), false, (some (18)), (some (70)), (some (6)), none, "liafensine", ""⟩, armIntake⟩,
    none⟩

/-- NCT05232071: Lanifibranor (800 mg/day). -/
def arm637 : Arm :=
  ⟨637, 5232071, ⟨⟨"NCT05232071|Lanifibranor (800 mg/day)", "t2d_hba1c", (127/100), (some true), (some true), (some (-39/20)), (some (-29/50)), (some (0)), (some (0)), (some (4166666666666667/5000000000000000)), (some [("diarrhoea", (0)), ("fatigue", (0)), ("headache", (166667/1000000)), ("nausea", (83333/1000000)), ("rash", (0)), ("vomiting", (0))]), (some (1/20)), false, (some (18)), none, (some (24)), none, "lanifibranor", ""⟩, armIntake⟩,
    none⟩

/-- NCT05232071: Lanifibranor (800 mg/day) plus Empagliflozin (10mg/day). -/
def arm638 : Arm :=
  ⟨638, 5232071, ⟨⟨"NCT05232071|Lanifibranor (800 mg/day) plus Empagliflozin (10mg/day)", "t2d_hba1c", (17/10), (some true), (some true), (some (-119/50)), (some (-51/50)), (some (1/13)), (some (0)), (some (6923076923076923/10000000000000000)), (some [("diarrhoea", (76923/1000000)), ("fatigue", (0)), ("headache", (76923/1000000)), ("nausea", (76923/500000)), ("rash", (0)), ("vomiting", (0))]), (some (1/20)), false, (some (18)), none, (some (24)), none, "empagliflozin+lanifibranor", ""⟩, armIntake⟩,
    none⟩

/-- NCT05275400: 500 U/mL - Insulin Efsitora. -/
def arm639 : Arm :=
  ⟨639, 5275400, ⟨⟨"NCT05275400|500 U/mL - Insulin Efsitora", "t2d_hba1c", (9/100), (some false), (some false), (some (-191/1000)), (some (13/1000)), (some (103/655)), (some (37/331)), (some (18396946564885497/50000000000000000)), (some [("diarrhoea", (10687/200000)), ("headache", (27481/500000))]), (some (1/20)), true, (some (18)), none, (some (26)), (some (-7/100)), "insulin efsitora alfa", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT05362058: 500 U/mL - Insulin Efsitora Alfa. -/
def arm640 : Arm :=
  ⟨640, 5362058, ⟨⟨"NCT05362058|500 U/mL - Insulin Efsitora Alfa", "t2d_hba1c", (9/100), (some false), (some false), (some (-11/50)), (some (1/25)), (some (41/466)), (some (19/231)), (some (523068669527897/1250000000000000)), (some [("diarrhoea", (16631/250000)), ("headache", (5633/125000)), ("nausea", (27897/500000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (-1/2)), "insulin efsitora alfa", "insulin degludec"⟩, armIntake⟩,
    none⟩

/-- NCT05376150: XEN1101 10 mg. -/
def arm641 : Arm :=
  ⟨641, 5376150, ⟨⟨"NCT05376150|XEN1101 10 mg", "mdd_scale", (171/100), none, none, none, none, (some (0)), (some (2/55)), (some (6428571428571429/20000000000000000)), (some [("dizziness", (71429/1000000)), ("headache", (44643/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), (some (141/100)), "xen1101", ""⟩, armIntake⟩,
    none⟩

/-- NCT05376150: XEN1101 20 mg. -/
def arm642 : Arm :=
  ⟨642, 5376150, ⟨⟨"NCT05376150|XEN1101 20 mg", "mdd_scale", (76/25), none, none, none, none, (some (0)), (some (2/55)), (some (2767857142857143/5000000000000000)), (some [("dizziness", (178571/1000000)), ("headache", (44643/500000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), (some (247/100)), "xen1101", ""⟩, armIntake⟩,
    none⟩

/-- NCT05413369: iGlarLixi. -/
def arm643 : Arm :=
  ⟨643, 5413369, ⟨⟨"NCT05413369|iGlarLixi", "t2d_hba1c", (1/5), (some true), (some true), (some (-33/100)), (some (-7/100)), (some (3/58)), (some (4/97)), (some (1310344827586207/2500000000000000)), (some [("diarrhoea", (13793/250000)), ("dizziness", (65517/1000000)), ("nausea", (12069/100000)), ("vomiting", (12931/250000))]), (some (1/20)), true, (some (18)), none, (some (24)), (some (149/100)), "insulin glargine/lixisenatide+metformin+sglt2 inhibitor", "idegasp+metformin+sglt2 inhibitor"⟩, armIntake⟩,
    none⟩

/-- NCT05454410: MIJ821 10 mg. -/
def arm644 : Arm :=
  ⟨644, 5454410, ⟨⟨"NCT05454410|MIJ821 10 mg", "mdd_scale", (26/5), none, none, none, none, (some (0)), (some (0)), (some (3333333333333333/5000000000000000)), (some [("dizziness", (66667/1000000)), ("headache", (1/5)), ("nausea", (0))]), (some (1/20)), false, (some (18)), (some (65)), (some (142857/1000000)), none, "mij821 subcutaneous injection", ""⟩, armIntake⟩,
    none⟩

/-- NCT05455684: Aticaprant. -/
def arm645 : Arm :=
  ⟨645, 5455684, ⟨⟨"NCT05455684|Aticaprant", "mdd_scale", (9/10), (some false), (some false), (some (-81/25)), (some (149/100)), (some (0)), (some (0)), (some (3571428571428571/50000000000000000)), (some [("diarrhoea", (0)), ("headache", (0))]), (some (1/20)), false, (some (18)), (some (74)), (some (6142857/1000000)), none, "aticaprant", ""⟩, armIntake⟩,
    some ⟨⟨"NCT05455684|Aticaprant", "mdd_scale", (9/10), (some false), (some false), (some (-81/25)), (some (149/100)), (some (3/253)), (some (1/258)), (some (66699604743083/312500000000000)), (some [("diarrhoea", (6917/125000)), ("headache", (33597/500000))]), (some (1/20)), false, (some (18)), (some (74)), (some (6142857/1000000)), none, "aticaprant", ""⟩, fixedIntake⟩⟩

/-- NCT05460832: MBS2320 20 mg. -/
def arm646 : Arm :=
  ⟨646, 5460832, ⟨⟨"NCT05460832|MBS2320 20 mg", "ra_acr20", (-6), none, none, none, none, (some (0)), (some (0)), (some (6349206349206349/50000000000000000)), (some [("nausea", (0))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "mbs2320", ""⟩, armIntake⟩,
    none⟩

/-- NCT05460832: MBS2320 40 mg. -/
def arm647 : Arm :=
  ⟨647, 5460832, ⟨⟨"NCT05460832|MBS2320 40 mg", "ra_acr20", (93/10), none, none, none, none, (some (2/61)), (some (0)), (some (665983606557377/3125000000000000)), (some [("nausea", (32787/500000))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "mbs2320", ""⟩, armIntake⟩,
    none⟩

/-- NCT05460832: MBS2320 5 mg. -/
def arm648 : Arm :=
  ⟨648, 5460832, ⟨⟨"NCT05460832|MBS2320 5 mg", "ra_acr20", (4/5), none, none, none, none, (some (0)), (some (0)), (some (1032258064516129/4000000000000000)), (some [("nausea", (0))]), (some (1/20)), false, (some (18)), (some (75)), (some (12)), none, "mbs2320", ""⟩, armIntake⟩,
    none⟩

/-- NCT05462756: 500 U/mL - Insulin Efsitora. -/
def arm649 : Arm :=
  ⟨649, 5462756, ⟨⟨"NCT05462756|500 U/mL - Insulin Efsitora", "t2d_hba1c", (1/100), (some false), (some false), (some (-7/50)), (some (29/250)), (some (5/73)), (some (24/365)), (some (958904109589041/10000000000000000)), (some []), (some (1/20)), true, (some (18)), none, (some (26)), (some (-7/50)), "insulin efsitora alfa+insulin lispro", "insulin glargine+insulin lispro"⟩, armIntake⟩,
    none⟩

/-- NCT05478252: Semaglutide J. -/
def arm650 : Arm :=
  ⟨650, 5478252, ⟨⟨"NCT05478252|Semaglutide J", "t2d_hba1c", (1/10), (some false), (some false), (some (-3/10)), (some (2/25)), (some (8/291)), (some (5/97)), (some (21993127147766323/100000000000000000)), (some [("diarrhoea", (89347/1000000)), ("headache", (58419/1000000)), ("nausea", (4811/40000)), ("vomiting", (25773/500000))]), (some (1/20)), true, (some (18)), (some (64)), (some (28)), (some (2/5)), "semaglutide j", "semaglutide b"⟩, armIntake⟩,
    none⟩

/-- NCT05550532: Aticaprant. -/
def arm651 : Arm :=
  ⟨651, 5550532, ⟨⟨"NCT05550532|Aticaprant", "mdd_scale", (3/5), (some false), (some false), (some (-59/20)), (some (19/10)), (some (0)), (some (0)), (some (1111111111111111/20000000000000000)), (some [("diarrhoea", (0))]), (some (1/20)), false, (some (18)), (some (74)), (some (6142857/1000000)), none, "aticaprant", ""⟩, armIntake⟩,
    some ⟨⟨"NCT05550532|Aticaprant", "mdd_scale", (3/5), (some false), (some false), (some (-59/20)), (some (19/10)), (some (0)), (some (1/223)), (some (8986175115207373/50000000000000000)), (some [("diarrhoea", (78341/1000000))]), (some (1/20)), false, (some (18)), (some (74)), (some (6142857/1000000)), none, "aticaprant", ""⟩, fixedIntake⟩⟩

/-- NCT05662332: Insulin Efsitora Alfa. -/
def arm652 : Arm :=
  ⟨652, 5662332, ⟨⟨"NCT05662332|Insulin Efsitora Alfa", "t2d_hba1c", (3/100), (some false), (some false), (some (-9/50)), (some (3/25)), (some (26/397)), (some (21/398)), (some (163727959697733/625000000000000)), (some [("headache", (25189/500000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (-57/100)), "insulin efsitora alfa", "insulin glargine"⟩, armIntake⟩,
    none⟩

/-- NCT05963022: 10 mg Tirzepatide. -/
def arm653 : Arm :=
  ⟨653, 5963022, ⟨⟨"NCT05963022|10 mg Tirzepatide", "t2d_hba1c", (49/50), (some true), (some true), (some (-67/50)), (some (-63/100)), (some (2/17)), (some (5/51)), (some (8627450980392157/10000000000000000)), (some [("constipation", (78431/1000000)), ("diarrhoea", (117647/500000)), ("dizziness", (2451/125000)), ("fatigue", (2451/62500)), ("nausea", (107843/500000)), ("vomiting", (78431/1000000))]), (some (1/20)), false, (some (18)), none, (some (40)), (some (21/5)), "tirzepatide", ""⟩, armIntake⟩,
    none⟩

/-- NCT05971940: 12 mg Orforglipron. -/
def arm654 : Arm :=
  ⟨654, 5971940, ⟨⟨"NCT05971940|12 mg Orforglipron", "t2d_hba1c", (36/25), (some true), (some true), (some (-43/25)), (some (-29/25)), (some (7/137)), (some (5/138)), (some (4306569343065693/5000000000000000)), (some [("constipation", (167883/1000000)), ("diarrhoea", (211679/1000000)), ("dizziness", (29197/1000000)), ("fatigue", (7299/1000000)), ("headache", (29197/500000)), ("nausea", (189781/1000000)), ("rash", (7299/1000000)), ("vomiting", (65693/1000000))]), (some (0)), false, (some (18)), none, (some (40)), (some (21/5)), "orforglipron", ""⟩, armIntake⟩,
    none⟩

/-- NCT05971940: 3 mg Orforglipron. -/
def arm655 : Arm :=
  ⟨655, 5971940, ⟨⟨"NCT05971940|3 mg Orforglipron", "t2d_hba1c", (111/100), (some true), (some true), (some (-143/100)), (some (-4/5)), (some (8/143)), (some (5/138)), (some (2062937062937063/2500000000000000)), (some [("constipation", (20979/250000)), ("diarrhoea", (188811/1000000)), ("dizziness", (20979/500000)), ("fatigue", (20979/1000000)), ("headache", (6993/100000)), ("nausea", (62937/500000)), ("rash", (0)), ("vomiting", (48951/1000000))]), (some (0)), false, (some (18)), none, (some (40)), (some (31/10)), "orforglipron", ""⟩, armIntake⟩,
    none⟩

/-- NCT05971940: 36 mg Orforglipron. -/
def arm656 : Arm :=
  ⟨656, 5971940, ⟨⟨"NCT05971940|36 mg Orforglipron", "t2d_hba1c", (13/10), (some true), (some true), (some (-161/100)), (some (-1)), (some (4/141)), (some (5/138)), (some (8723404255319149/10000000000000000)), (some [("constipation", (35461/250000)), ("diarrhoea", (255319/1000000)), ("dizziness", (35461/1000000)), ("fatigue", (28369/1000000)), ("headache", (39007/500000)), ("nausea", (170213/1000000)), ("rash", (1773/250000)), ("vomiting", (35461/250000))]), (some (0)), false, (some (18)), none, (some (40)), (some (6)), "orforglipron", ""⟩, armIntake⟩,
    none⟩

/-- NCT05989048: Zavegepant. -/
def arm657 : Arm :=
  ⟨657, 5989048, ⟨⟨"NCT05989048|Zavegepant", "migraine_painfree", (91/10), (some true), (some true), (some (5)), (some (133/10)), (some (1/226)), (some (0)), (some (0)), (some []), (some (1/100)), false, (some (18)), none, (some (2381/200000)), (some (18/5)), "zavegepant", ""⟩, armIntake⟩,
    some ⟨⟨"NCT05989048|Zavegepant", "migraine_painfree", (91/10), (some true), (some true), (some (5)), (some (133/10)), (some (1/339)), (some (1/675)), (some (7817109144542773/100000000000000000)), (some []), (some (1/100)), false, (some (18)), none, (some (2381/200000)), (some (18/5)), "zavegepant", ""⟩, fixedIntake⟩⟩

/-- NCT06045221: 12 mg Orforglipron. -/
def arm658 : Arm :=
  ⟨658, 6045221, ⟨⟨"NCT06045221|12 mg Orforglipron", "t2d_hba1c", (4/5), (some true), (some true), (some (-24/25)), (some (-31/50)), (some (21/424)), (some (19/426)), (some (3278301886792453/5000000000000000)), (some [("constipation", (5283/40000)), ("diarrhoea", (216981/1000000)), ("headache", (51887/1000000)), ("nausea", (264151/1000000)), ("vomiting", (169811/1000000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (3)), "orforglipron", "semaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT06045221: 36 mg Orforglipron. -/
def arm659 : Arm :=
  ⟨659, 6045221, ⟨⟨"NCT06045221|36 mg Orforglipron", "t2d_hba1c", (21/20), none, none, none, none, (some (40/423)), (some (19/426)), (some (6572104018912529/10000000000000000)), (some [("constipation", (16253/125000)), ("diarrhoea", (234043/1000000)), ("headache", (1513/40000)), ("nausea", (34279/125000)), ("vomiting", (33097/200000))]), (some (1/20)), true, (some (18)), none, (some (52)), (some (53/10)), "orforglipron", "semaglutide"⟩, armIntake⟩,
    none⟩

/-- NCT06109311: 12 mg Orforglipron QD. -/
def arm660 : Arm :=
  ⟨660, 6109311, ⟨⟨"NCT06109311|12 mg Orforglipron QD", "t2d_hba1c", (32/25), (some true), (some true), (some (-38/25)), (some (-103/100)), (some (3/44)), (some (3/70)), (some (3977272727272727/5000000000000000)), (some [("constipation", (28409/250000)), ("diarrhoea", (34091/250000)), ("dizziness", (22727/1000000)), ("fatigue", (9091/200000)), ("headache", (5303/100000)), ("nausea", (280303/1000000)), ("rash", (0)), ("vomiting", (30303/200000))]), (some (0)), false, (some (18)), none, (some (40)), (some (11/2)), "orforglipron", ""⟩, armIntake⟩,
    none⟩

/-- NCT06109311: 3 mg Orforglipron QD. -/
def arm661 : Arm :=
  ⟨661, 6109311, ⟨⟨"NCT06109311|3 mg Orforglipron QD", "t2d_hba1c", (77/100), (some true), (some true), (some (-101/100)), (some (-13/25)), (some (7/137)), (some (3/70)), (some (8029197080291971/10000000000000000)), (some [("constipation", (29197/200000)), ("diarrhoea", (189781/1000000)), ("dizziness", (29197/500000)), ("fatigue", (7299/1000000)), ("headache", (29197/1000000)), ("nausea", (211679/1000000)), ("rash", (0)), ("vomiting", (20073/250000))]), (some (0)), false, (some (18)), none, (some (40)), (some (27/10)), "orforglipron", ""⟩, armIntake⟩,
    none⟩

/-- NCT06109311: 36 mg Orforglipron QD. -/
def arm662 : Arm :=
  ⟨662, 6109311, ⟨⟨"NCT06109311|36 mg Orforglipron QD", "t2d_hba1c", (113/100), (some true), (some true), (some (-139/100)), (some (-43/50)), (some (2/27)), (some (3/70)), (some (2111111111111111/2500000000000000)), (some [("constipation", (37037/500000)), ("diarrhoea", (162963/1000000)), ("dizziness", (11111/500000)), ("fatigue", (2963/100000)), ("headache", (59259/1000000)), ("nausea", (37963/125000)), ("rash", (7407/1000000)), ("vomiting", (42963/200000))]), (some (0)), false, (some (18)), none, (some (40)), (some (57/10)), "orforglipron", ""⟩, armIntake⟩,
    none⟩

/-- NCT06192108: Orforglipron 12 mg. -/
def arm663 : Arm :=
  ⟨663, 6192108, ⟨⟨"NCT06192108|Orforglipron 12 mg", "t2d_hba1c", (49/50), (some true), (some true), (some (-117/100)), (some (-79/100)), (some (14/241)), (some (11/240)), (some (7468879668049793/10000000000000000)), (some [("constipation", (20747/250000)), ("diarrhoea", (6639/40000)), ("dizziness", (14523/500000)), ("fatigue", (389/31250)), ("headache", (1167/31250)), ("nausea", (178423/1000000)), ("rash", (0)), ("vomiting", (20747/250000))]), (some (0)), true, (some (18)), none, (some (40)), (some (31/10)), "orforglipron", "dapagliflozin"⟩, armIntake⟩,
    none⟩

/-- NCT06192108: Orforglipron 3 mg. -/
def arm664 : Arm :=
  ⟨664, 6192108, ⟨⟨"NCT06192108|Orforglipron 3 mg", "t2d_hba1c", (14/25), (some true), (some true), (some (-19/25)), (some (-7/20)), (some (1/30)), (some (11/240)), (some (29/40)), (some [("constipation", (79167/1000000)), ("diarrhoea", (183333/1000000)), ("dizziness", (8333/1000000)), ("fatigue", (20833/1000000)), ("headache", (20833/1000000)), ("nausea", (195833/1000000)), ("rash", (1/80)), ("vomiting", (79167/1000000))]), (some (0)), true, (some (18)), none, (some (40)), (some (1/2)), "orforglipron", "dapagliflozin"⟩, armIntake⟩,
    none⟩

/-- NCT06192108: Orforglipron 36 mg. -/
def arm665 : Arm :=
  ⟨665, 6192108, ⟨⟨"NCT06192108|Orforglipron 36 mg", "t2d_hba1c", (97/100), (some true), (some true), (some (-59/50)), (some (-3/4)), (some (10/241)), (some (11/240)), (some (7468879668049793/10000000000000000)), (some [("constipation", (51867/500000)), ("diarrhoea", (19917/100000)), ("dizziness", (389/15625)), ("fatigue", (20747/500000)), ("headache", (49793/1000000)), ("nausea", (112033/500000)), ("rash", (0)), ("vomiting", (30083/250000))]), (some (0)), true, (some (18)), none, (some (40)), (some (41/10)), "orforglipron", "dapagliflozin"⟩, armIntake⟩,
    none⟩

/-- NCT06280235: 10 mg BI 1569912. -/
def arm666 : Arm :=
  ⟨666, 6280235, ⟨⟨"NCT06280235|10 mg BI 1569912", "mdd_scale", (-1/10), (some false), (some false), (some (-19/5)), (some (4)), (some (1/41)), (some (1/79)), (some (7317073170731707/100000000000000000)), (some [("dizziness", (0)), ("headache", (2439/50000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1569912", ""⟩, armIntake⟩,
    none⟩

/-- NCT06280235: 20 mg BI 1569912. -/
def arm667 : Arm :=
  ⟨667, 6280235, ⟨⟨"NCT06280235|20 mg BI 1569912", "mdd_scale", (3/10), (some false), (some false), (some (-18/5)), (some (29/10)), (some (1/83)), (some (1/79)), (some (963855421686747/5000000000000000)), (some [("dizziness", (84337/1000000)), ("headache", (84337/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1569912", ""⟩, armIntake⟩,
    none⟩

/-- NCT06280235: 5 mg BI 1569912. -/
def arm668 : Arm :=
  ⟨668, 6280235, ⟨⟨"NCT06280235|5 mg BI 1569912", "mdd_scale", (-21/5), (some false), (some true), (some (3/10)), (some (81/10)), (some (0)), (some (1/79)), (some (1/5)), (some [("dizziness", (1/40)), ("headache", (3/40))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "bi 1569912", ""⟩, armIntake⟩,
    none⟩

/-- NCT06340958: CLE-100. -/
def arm669 : Arm :=
  ⟨669, 6340958, ⟨⟨"NCT06340958|CLE-100", "mdd_scale", (74/25), (some false), (some false), (some (-701/100)), (some (109/100)), (some (1/50)), (some (0)), (some (2/5)), (some [("dizziness", (9/50)), ("headache", (3/25)), ("nausea", (9/50))]), (some (1/20)), false, (some (18)), (some (65)), (some (4142857/1000000)), none, "cle-100", ""⟩, armIntake⟩,
    none⟩

/-- NCT06558344: 10 mg BI 1569912. -/
def arm670 : Arm :=
  ⟨670, 6558344, ⟨⟨"NCT06558344|10 mg BI 1569912", "mdd_scale", (3/10), (some false), (some false), (some (-51/10)), (some (9/2)), (some (1/41)), (some (1/76)), (some (8536585365853659/50000000000000000)), (some [("diarrhoea", (2439/50000)), ("headache", (97561/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "", ""⟩, armIntake⟩,
    none⟩

/-- NCT06558344: 20 mg BI 1569912. -/
def arm671 : Arm :=
  ⟨671, 6558344, ⟨⟨"NCT06558344|20 mg BI 1569912", "mdd_scale", (-3/10), (some false), (some false), (some (-19/5)), (some (43/10)), (some (0)), (some (1/76)), (some (1232876712328767/5000000000000000)), (some [("diarrhoea", (27397/1000000)), ("headache", (15411/125000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "", ""⟩, armIntake⟩,
    none⟩

/-- NCT06558344: 5 mg BI 1569912. -/
def arm672 : Arm :=
  ⟨672, 6558344, ⟨⟨"NCT06558344|5 mg BI 1569912", "mdd_scale", (33/10), (some false), (some false), (some (-83/10)), (some (9/5)), (some (0)), (some (1/76)), (some (2571428571428571/10000000000000000)), (some [("diarrhoea", (57143/1000000)), ("headache", (142857/1000000))]), (some (1/20)), false, (some (18)), (some (65)), (some (6)), none, "", ""⟩, armIntake⟩,
    none⟩

end Organum.Results

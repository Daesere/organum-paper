import Results.Raw.Arms0
import Results.Raw.Arms1
import Results.Raw.Arms2
import Results.Raw.Arms3
import Results.Raw.Arms4

/-!
# Results.Raw.Tasks1

The 360 tasks of Fig. 3 and the saved answers.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- the ten tasks of kind U with about 400 checks. -/
def tasks400U : Record (List Task) :=
  { value := [
  ⟨[arm595, arm88, arm489, arm129, arm660, arm648, arm247, arm353, arm33, arm14, arm297, arm27, arm190, arm406, arm410, arm85, arm580, arm471, arm22, arm134, arm409, arm361, arm551, arm334, arm583, arm493, arm589, arm179, arm60, arm306, arm639, arm97, arm80, arm106, arm10, arm366, arm34, arm357, arm30, arm517, arm216, arm145, arm483, arm292],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm98, arm96, arm301, arm658, arm416, arm194, arm278, arm165, arm188, arm671, arm449, arm251, arm508, arm193, arm421, arm389, arm573, arm550, arm212, arm106, arm309, arm376, arm380, arm119, arm485, arm36, arm583, arm547, arm283, arm242, arm419, arm279, arm127, arm428, arm556, arm103, arm450, arm399, arm581, arm156, arm137, arm469, arm255, arm641],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm553, arm662, arm107, arm375, arm541, arm366, arm545, arm51, arm555, arm44, arm645, arm59, arm146, arm668, arm133, arm211, arm487, arm312, arm314, arm207, arm633, arm279, arm586, arm135, arm600, arm596, arm407, arm172, arm36, arm63, arm465, arm608, arm216, arm605, arm141, arm599, arm295, arm417, arm3, arm273, arm118, arm270, arm382, arm38],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm476, arm563, arm54, arm284, arm30, arm218, arm423, arm276, arm518, arm213, arm455, arm8, arm322, arm389, arm573, arm661, arm22, arm458, arm288, arm534, arm601, arm529, arm315, arm63, arm654, arm290, arm319, arm44, arm139, arm520, arm327, arm79, arm115, arm342, arm12, arm469, arm143, arm489, arm264, arm670, arm120, arm505, arm132, arm74],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm264, arm627, arm62, arm282, arm564, arm669, arm296, arm639, arm54, arm633, arm625, arm623, arm363, arm216, arm38, arm448, arm541, arm119, arm590, arm280, arm345, arm608, arm555, arm98, arm545, arm505, arm361, arm92, arm129, arm312, arm604, arm580, arm25, arm449, arm553, arm279, arm11, arm64, arm58, arm336, arm421, arm249, arm311, arm147],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm252, arm450, arm39, arm561, arm418, arm503, arm46, arm27, arm431, arm640, arm2, arm381, arm649, arm614, arm504, arm416, arm624, arm41, arm157, arm571, arm108, arm577, arm72, arm519, arm227, arm417, arm493, arm449, arm292, arm473, arm152, arm575, arm556, arm187, arm474, arm397, arm119, arm105, arm668, arm164, arm553, arm540, arm190, arm629],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm297, arm384, arm395, arm316, arm486, arm564, arm364, arm129, arm410, arm83, arm125, arm92, arm247, arm131, arm73, arm571, arm388, arm415, arm563, arm86, arm109, arm531, arm75, arm332, arm670, arm331, arm323, arm474, arm488, arm314, arm154, arm222, arm259, arm266, arm645, arm138, arm647, arm465, arm46, arm638, arm447, arm408, arm458, arm509],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm160, arm235, arm503, arm195, arm526, arm180, arm371, arm489, arm349, arm42, arm367, arm624, arm112, arm239, arm358, arm627, arm291, arm516, arm618, arm384, arm323, arm361, arm0, arm533, arm211, arm106, arm253, arm287, arm421, arm220, arm209, arm562, arm408, arm259, arm360, arm531, arm125, arm549, arm441, arm191, arm68, arm260, arm603, arm612],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm117, arm388, arm90, arm354, arm116, arm261, arm621, arm378, arm416, arm83, arm219, arm63, arm395, arm478, arm413, arm30, arm130, arm209, arm612, arm87, arm322, arm575, arm291, arm98, arm295, arm257, arm393, arm535, arm279, arm507, arm115, arm518, arm463, arm111, arm25, arm156, arm479, arm1, arm421, arm265, arm216, arm307, arm161, arm382],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm41, arm468, arm57, arm112, arm265, arm180, arm166, arm390, arm407, arm34, arm436, arm40, arm652, arm428, arm505, arm353, arm581, arm267, arm476, arm429, arm203, arm306, arm457, arm453, arm472, arm256, arm219, arm466, arm339, arm321, arm599, arm101, arm548, arm647, arm109, arm530, arm327, arm310, arm237, arm379, arm128, arm486, arm131, arm665],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers400U : Record (List Answers) :=
  { value := [
  ⟨(.bare 3351478), (.bare 3351478), [[(.last (.bare 3351478)), (.last (.bare 3351478)), (.last (.pick 551))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 804986), (.pick 135), [[(.last (.bare 804986)), (.last (.pick 135))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1785472), (.pick 363), [[(.last (.bare 1785472)), (.last (.bare 1785472)), (.last (.pick 363))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1215097), (.pick 266), [[(.last (.bare 1215097)), (.last (.pick 266))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 2706873), (.bare 2706873), [[(.last (.bare 2706873)), (.last (.pick 479))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind R with about 400 checks. -/
def tasks400R : Record (List Task) :=
  { value := [
  ⟨[arm579, arm209, arm311, arm208, arm337, arm164, arm402, arm410, arm165, arm117, arm142, arm638, arm342, arm204, arm145, arm255, arm100, arm513, arm277, arm68, arm77, arm8, arm442, arm95, arm431, arm291, arm514, arm49, arm149, arm525, arm271],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm188, arm445, arm632, arm362, arm567, arm267, arm216, arm562, arm631, arm119, arm162, arm213, arm500, arm79, arm18, arm257, arm452, arm93, arm95, arm501, arm557, arm520, arm94, arm3, arm175, arm437, arm622, arm519, arm588, arm36, arm561],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm30, arm410, arm414, arm618, arm211, arm132, arm491, arm560, arm434, arm133, arm242, arm119, arm381, arm632, arm82, arm314, arm50, arm70, arm578, arm447, arm431, arm446, arm501, arm611, arm31, arm45, arm582, arm343, arm91, arm362, arm484],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm381, arm438, arm588, arm239, arm39, arm555, arm435, arm570, arm459, arm363, arm595, arm446, arm617, arm426, arm157, arm447, arm94, arm166, arm355, arm509, arm178, arm457, arm145, arm125, arm362, arm601, arm58, arm384, arm473, arm579, arm419],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm215, arm606, arm484, arm530, arm2, arm303, arm239, arm578, arm326, arm410, arm411, arm204, arm319, arm511, arm262, arm387, arm66, arm145, arm620, arm119, arm47, arm533, arm644, arm44, arm299, arm396, arm579, arm657, arm263, arm280, arm481],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm428, arm145, arm620, arm165, arm413, arm120, arm283, arm404, arm514, arm210, arm208, arm523, arm600, arm432, arm572, arm14, arm194, arm622, arm390, arm80, arm68, arm521, arm336, arm45, arm493, arm162, arm329, arm578, arm381, arm243, arm93],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm15, arm639, arm374, arm602, arm44, arm229, arm18, arm313, arm141, arm317, arm370, arm622, arm116, arm586, arm164, arm167, arm362, arm665, arm345, arm356, arm46, arm337, arm204, arm615, arm596, arm311, arm579, arm339, arm19, arm446, arm286],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm486, arm602, arm228, arm237, arm357, arm622, arm30, arm182, arm132, arm612, arm119, arm312, arm421, arm257, arm633, arm427, arm555, arm102, arm208, arm533, arm103, arm200, arm37, arm632, arm18, arm619, arm236, arm134, arm493, arm356, arm482],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm556, arm448, arm445, arm289, arm4, arm547, arm66, arm261, arm565, arm149, arm63, arm108, arm156, arm624, arm309, arm478, arm584, arm372, arm389, arm649, arm51, arm154, arm563, arm21, arm42, arm97, arm292, arm510, arm462, arm272, arm401],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm448, arm93, arm369, arm228, arm555, arm279, arm588, arm521, arm262, arm331, arm165, arm578, arm125, arm389, arm401, arm512, arm622, arm650, arm585, arm162, arm208, arm140, arm18, arm285, arm116, arm357, arm465, arm295, arm438, arm407, arm306],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers400R : Record (List Answers) :=
  { value := [
  ⟨(.pick 204), (.pick 204), [[(.keep [410, 579, 145, 208, 95, 431, 117, 165, 164, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨(.pick 257), (.pick 257), [[(.keep [] [246571, 1191268, 5014815, 4656652, 654420, 1783444, 679341, 755846, 950365, 3950674] 0), (.keep [18, 257, 632, 622, 93, 362, 95, 119, 162, 588] [] 0)], [(.last (.pick 257))]]⟩,
  ⟨(.pick 314), (.pick 314), [[(.keep [410, 578, 632, 362, 446, 431, 119, 45, 381, 314] [] 0)], [(.last (.pick 314))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [] [3853707, 1151410, 3730662, 842712, 1783444, 2450539, 1721044, 2000531, 4521478, 3950674] 0), (.keep [579, 239, 570, 145, 362, 446, 355, 381, 617, 588] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 204), (.pick 204), [[(.keep [263, 410, 579, 578, 44, 239, 145, 119, 411, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨(.bare 968812), (.pick 165), [[(.keep [] [3853707, 4656652, 842712, 1064414, 654420, 968812, 497198, 2000531, 2841280, 950365] 0), (.keep [578, 622, 145, 208, 93, 165, 45, 381, 493, 162] [] 0)], [(.last (.pick 165))]]⟩,
  ⟨(.bare 1061736), (.pick 204), [[(.keep [] [3853707, 246571, 448279, 4656652, 1783444, 1721057, 2450539, 755846, 968812, 1061736] 0), (.keep [] [3853707, 246571, 448279, 4656652, 1783444, 1721057, 2450539, 755846, 968812, 1061736] 0), (.keep [] [3853707, 246571, 448279, 4656652, 1783444, 1721057, 2450539, 755846, 968812, 1061736] 0)]]⟩,
  ⟨(.pick 257), (.bare 1191268), [[(.keep [18, 257, 632, 622, 208, 356, 619, 119, 134, 493] [] 0)], [(.last (.pick 257))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [289, 42, 649, 108, 149, 401, 445, 448, 261, 624] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 165), (.bare 968812), [[(.keep [] [246571, 3853707, 4656652, 1064414, 654420, 755846, 968812, 2595905, 3950674, 950365] 0), (.keep [18, 578, 622, 208, 93, 116, 165, 465, 588, 162] [] 0)], [(.last (.pick 165))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind M with about 400 checks. -/
def tasks400M : Record (List Task) :=
  { value := [
  ⟨[arm24, arm236, arm253, arm561, arm608, arm214, arm626, arm101, arm122, arm127, arm237, arm593, arm602, arm280, arm632, arm338, arm668, arm587, arm267, arm381, arm208, arm273, arm644, arm621, arm491, arm625, arm450, arm61, arm244, arm301, arm331, arm640, arm653],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm642, arm195, arm178, arm561, arm251, arm124, arm335, arm656, arm440, arm337, arm169, arm347, arm412, arm631, arm307, arm486, arm390, arm425, arm317, arm603, arm190, arm429, arm659, arm601, arm174, arm574, arm508, arm606, arm12, arm118, arm54, arm252, arm434, arm318, arm249],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm593, arm0, arm312, arm237, arm303, arm497, arm554, arm257, arm501, arm205, arm8, arm299, arm212, arm543, arm556, arm555, arm25, arm20, arm302, arm508, arm369, arm521, arm343, arm98, arm70, arm358, arm656, arm206, arm128, arm474, arm282, arm275, arm223, arm175, arm57],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm158, arm154, arm94, arm450, arm381, arm227, arm422, arm285, arm530, arm38, arm36, arm424, arm100, arm257, arm397, arm607, arm194, arm51, arm316, arm581, arm188, arm310, arm123, arm340, arm203, arm514, arm585, arm591, arm134, arm45, arm332, arm259, arm445, arm615, arm364, arm360],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm84, arm542, arm462, arm172, arm343, arm461, arm49, arm267, arm523, arm600, arm527, arm507, arm669, arm231, arm567, arm137, arm240, arm219, arm645, arm291, arm178, arm125, arm443, arm550, arm423, arm61, arm301, arm593, arm385, arm512, arm253, arm179, arm244, arm182, arm298, arm630, arm282, arm666, arm557],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm63, arm563, arm453, arm586, arm403, arm639, arm270, arm410, arm47, arm578, arm597, arm391, arm381, arm407, arm377, arm635, arm552, arm538, arm197, arm634, arm198, arm80, arm607, arm471, arm500, arm519, arm544, arm450, arm212, arm288, arm529, arm14, arm161, arm492, arm52, arm87, arm629, arm265, arm558],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm578, arm665, arm672, arm580, arm480, arm34, arm119, arm448, arm596, arm113, arm356, arm16, arm55, arm81, arm488, arm382, arm307, arm51, arm483, arm575, arm18, arm263, arm38, arm203, arm53, arm396, arm640, arm645, arm311, arm300, arm310, arm261, arm143, arm132, arm413, arm240, arm531, arm77, arm393],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm490, arm80, arm235, arm597, arm527, arm244, arm647, arm610, arm372, arm128, arm510, arm606, arm36, arm357, arm93, arm365, arm608, arm585, arm32, arm47, arm301, arm201, arm247, arm18, arm568, arm1, arm669, arm531, arm511, arm338, arm202, arm225, arm438, arm288, arm50, arm503, arm550, arm299],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm105, arm100, arm669, arm406, arm519, arm524, arm645, arm603, arm615, arm455, arm163, arm162, arm1, arm463, arm185, arm574, arm37, arm379, arm7, arm146, arm554, arm151, arm446, arm630, arm133, arm577, arm340, arm188, arm567, arm499, arm464],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm431, arm258, arm308, arm445, arm588, arm185, arm120, arm186, arm538, arm69, arm672, arm22, arm451, arm543, arm539, arm183, arm241, arm97, arm133, arm226, arm1, arm485, arm644, arm480, arm587, arm94, arm649, arm333, arm477, arm178, arm165, arm18, arm569, arm293, arm158, arm108, arm134, arm590],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (3/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers400M : Record (List Answers) :=
  { value := [
  ⟨(.pick 280), (.pick 280), [[(.keep [24, 608, 214, 626, 101, 122, 127, 237, 593, 602, 280, 632, 381, 208, 273, 491, 625, 244, 331, 640, 653] [] 0)], [(.keep [24, 608, 626, 101, 237, 593, 602, 280, 208, 491, 625, 244, 331, 653] [] 0)], [(.keep [608, 237, 593, 280, 244] [] 0)], [(.last (.pick 280))]]⟩,
  ⟨(.pick 425), (.pick 425), [[(.keep [642, 195, 178, 561, 251, 124, 335, 656, 440, 337, 169, 347, 412, 631, 486, 425, 317, 603, 190, 429, 659, 601, 174, 574, 508, 12, 118, 54, 252, 434, 318, 249] [] 0)], [(.keep [124, 631, 425, 12, 54, 434, 249] [] 0)], [(.keep [425, 54, 124, 631, 249] [] 0)], [(.last (.pick 425))]]⟩,
  ⟨(.pick 369), (.bare 1876368), [[(.keep [] [3962738, 1140906, 2867709, 3495102, 1191268, 2886728, 1061736, 94770, 1468987, 1068665, 3262935, 3495102, 286494, 283244, 2916706, 1876368, 2973321, 1692301, 696241, 613951, 5971940, 1061736, 789750, 1355081, 1289119, 1106625, 1000805, 591578] 0), (.keep [] [3962738, 1140906, 2867709, 3495102, 1191268, 2886728, 1061736, 94770, 1468987, 1068665, 3262935, 3495102, 286494, 283244, 2916706, 1876368, 2973321, 1692301, 696241, 613951, 5971940, 1061736, 789750, 1355081, 1289119, 1106625, 1000805, 591578] 0), (.keep [593, 237, 497, 554, 257, 501, 205, 8, 299, 212, 543, 555, 25, 20, 508, 369, 521, 343, 98, 70, 656, 206, 128, 282, 275, 223, 175, 57] [] 0)], [(.keep [593, 237, 497, 205, 369, 343, 98, 206, 175] [] 0)], [(.keep [593, 237, 205, 369, 206] [] 0)], [(.last (.pick 369))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [158, 94, 450, 381, 227, 422, 285, 38, 36, 100, 257, 397, 194, 316, 581, 188, 310, 123, 203, 514, 585, 591, 134, 45, 332, 445, 615, 364] [] 0)], [(.keep [450, 100, 316, 123, 134] [] 0)], [(.keep [450, 100, 316, 123, 134] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 219), (.pick 219), [[(.keep [84, 542, 172, 343, 461, 49, 267, 523, 600, 527, 507, 231, 137, 240, 219, 645, 291, 178, 125, 550, 423, 61, 593, 512, 179, 244, 182, 298, 630, 282] [] 0)], [(.keep [343, 461, 267, 137, 219, 593, 244, 298, 630] [] 0)], [(.keep [267, 137, 219, 593, 244] [] 0)], [(.last (.pick 219))]]⟩,
  ⟨(.pick 492), (.pick 492), [[(.keep [453, 586, 403, 639, 270, 47, 578, 597, 391, 381, 407, 377, 538, 197, 634, 198, 80, 471, 500, 519, 544, 450, 212, 288, 529, 14, 161, 492, 629] [] 0)], [(.keep [453, 270, 634, 471, 500, 519, 450, 492, 629] [] 0)], [(.keep [492, 270, 450, 500, 629] [] 0)], [(.last (.pick 492))]]⟩,
  ⟨(.pick 55), (.pick 55), [[(.keep [578, 665, 580, 480, 34, 119, 448, 596, 113, 356, 16, 55, 81, 382, 483, 18, 38, 203, 53, 396, 640, 645, 311, 310, 261, 143, 132, 413, 240, 531, 77, 393] [] 0)], [(.keep [665, 580, 480, 113, 16, 55] [] 0)], [(.keep [665, 580, 113, 16, 55] [] 0)], [(.last (.pick 55))]]⟩,
  ⟨(.pick 511), (.pick 511), [[(.keep [490, 80, 597, 527, 244, 647, 610, 128, 357, 93, 608, 585, 32, 47, 201, 247, 18, 568, 1, 669, 531, 511, 338, 202, 225, 438, 288, 50, 503, 550, 299] [] 0)], [(.keep [490, 527, 244, 128, 608, 1, 511, 225, 438] [] 0)], [(.keep [244, 608, 438, 511, 128] [] 0)], [(.last (.pick 511))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [105, 100, 669, 406, 519, 524, 645, 603, 615, 455, 163, 162, 1, 463, 185, 574, 37, 379, 7, 146, 554, 151, 446, 630, 133, 577, 340, 188, 499, 464] [] 0)], [(.keep [100, 519, 163, 1, 463, 37, 7, 554, 630, 499, 464] [] 0)], [(.keep [37, 100, 499, 7, 1] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 590), (.pick 590), [[(.keep [431, 308, 445, 588, 185, 120, 186, 538, 69, 22, 539, 183, 241, 226, 485, 94, 649, 477, 178, 165, 18, 569, 158, 108, 134, 590] [] 0)], [(.keep [308, 22, 241, 226, 165, 134, 590] [] 0)], [(.keep [241, 308, 590, 22, 165] [] 0)], [(.last (.pick 590))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind F with about 800 checks. -/
def tasks800F : Record (List Task) :=
  { value := [
  ⟨([arm290, arm384, arm168, arm669, arm42, arm601, arm239, arm514, arm371, arm53, arm105, arm572, arm441, arm533, arm281, arm131, arm526, arm454, arm661, arm24, arm26, arm312, arm160, arm38, arm93, arm353, arm424, arm626, arm236, arm88, arm178, arm299, arm30, arm166, arm90, arm167, arm477, arm262, arm44, arm390, arm537, arm549, arm509, arm473, arm233, arm665, arm32, arm627, arm277, arm547, arm111, arm124, arm62, arm534, arm620, arm47, arm195, arm497, arm659, arm34] ++
  [arm662, arm146, arm455, arm71, arm655, arm592, arm203, arm448, arm640, arm511, arm654, arm587, arm36, arm22, arm213, arm33, arm594, arm220, arm521, arm78]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨([arm7, arm655, arm34, arm385, arm214, arm442, arm50, arm47, arm386, arm499, arm502, arm211, arm285, arm659, arm269, arm18, arm240, arm146, arm479, arm189, arm335, arm161, arm203, arm636, arm555, arm8, arm486, arm465, arm510, arm93, arm226, arm162, arm333, arm150, arm616, arm216, arm66, arm326, arm624, arm65, arm209, arm248, arm551, arm228, arm311, arm197, arm165, arm9, arm633, arm533, arm529, arm449, arm411, arm358, arm163, arm572, arm372, arm640, arm495, arm310] ++
  [arm522, arm666, arm446, arm466, arm416, arm477, arm138, arm263, arm332, arm400, arm256, arm417, arm532, arm124, arm114, arm634, arm469, arm436, arm566, arm401]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨([arm602, arm392, arm36, arm410, arm61, arm618, arm49, arm156, arm92, arm514, arm133, arm387, arm87, arm247, arm297, arm267, arm17, arm245, arm140, arm399, arm334, arm584, arm510, arm5, arm548, arm413, arm154, arm374, arm79, arm641, arm260, arm63, arm96, arm52, arm400, arm620, arm293, arm534, arm270, arm540, arm530, arm370, arm368, arm306, arm569, arm513, arm329, arm472, arm667, arm322, arm192, arm332, arm146, arm529, arm74, arm16, arm665, arm390, arm258, arm565] ++
  [arm107, arm295, arm611, arm123, arm265, arm662, arm15, arm302, arm131, arm375, arm405, arm455, arm18, arm653, arm223, arm640, arm488, arm643, arm599, arm51]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.aeAtMost "diarrhoea" (3/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨([arm282, arm70, arm250, arm119, arm64, arm368, arm63, arm520, arm654, arm663, arm576, arm510, arm113, arm12, arm589, arm252, arm432, arm481, arm643, arm566, arm393, arm111, arm652, arm152, arm246, arm207, arm431, arm297, arm34, arm624, arm668, arm288, arm534, arm94, arm515, arm93, arm377, arm398, arm418, arm565, arm613, arm548, arm666, arm179, arm468, arm144, arm617, arm325, arm293, arm404, arm405, arm444, arm560, arm602, arm243, arm242, arm531, arm401, arm51, arm553] ++
  [arm406, arm138, arm311, arm443, arm337, arm296, arm641, arm428, arm415, arm309, arm463, arm283, arm39, arm378, arm530, arm240, arm441, arm614, arm622, arm30]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.aeAtMost "nausea" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨([arm391, arm54, arm465, arm549, arm660, arm40, arm15, arm211, arm38, arm101, arm561, arm560, arm185, arm438, arm515, arm409, arm43, arm119, arm532, arm89, arm251, arm190, arm193, arm344, arm85, arm382, arm55, arm517, arm571, arm495, arm143, arm627, arm384, arm288, arm12, arm284, arm254, arm521, arm470, arm58, arm612, arm450, arm256, arm248, arm231, arm623, arm163, arm147, arm548, arm491, arm358, arm520, arm202, arm209, arm606, arm385, arm59, arm366, arm668, arm618] ++
  [arm509, arm86, arm397, arm218, arm572, arm96, arm104, arm60, arm513, arm558, arm129, arm247, arm383, arm27, arm640, arm242, arm148, arm78, arm300, arm539]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨([arm186, arm139, arm562, arm381, arm595, arm19, arm458, arm156, arm650, arm236, arm247, arm117, arm411, arm282, arm66, arm49, arm619, arm283, arm332, arm308, arm549, arm450, arm446, arm86, arm217, arm577, arm536, arm361, arm462, arm420, arm492, arm671, arm417, arm451, arm316, arm478, arm447, arm367, arm483, arm592, arm428, arm612, arm26, arm333, arm520, arm409, arm253, arm193, arm532, arm426, arm659, arm524, arm45, arm580, arm311, arm419, arm200, arm243, arm616, arm176] ++
  [arm519, arm561, arm161, arm27, arm53, arm213, arm211, arm31, arm368, arm131, arm576, arm328, arm436, arm47, arm600, arm602, arm2, arm41, arm18, arm169]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨([arm202, arm155, arm140, arm73, arm353, arm167, arm242, arm17, arm28, arm357, arm215, arm529, arm57, arm171, arm98, arm85, arm540, arm157, arm502, arm137, arm602, arm253, arm70, arm103, arm565, arm279, arm262, arm328, arm583, arm203, arm100, arm549, arm309, arm270, arm113, arm10, arm546, arm12, arm591, arm119, arm39, arm364, arm523, arm617, arm233, arm436, arm527, arm40, arm585, arm274, arm291, arm429, arm442, arm285, arm377, arm420, arm208, arm431, arm114, arm575] ++
  [arm305, arm610, arm516, arm606, arm92, arm471, arm446, arm506, arm440, arm95, arm134, arm243, arm247, arm222, arm535, arm19, arm424, arm509, arm50, arm656]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.aeAtMost "nausea" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨([arm488, arm68, arm601, arm363, arm314, arm176, arm313, arm239, arm200, arm78, arm365, arm562, arm620, arm209, arm53, arm12, arm415, arm474, arm371, arm65, arm345, arm284, arm261, arm551, arm667, arm367, arm42, arm87, arm50, arm534, arm190, arm115, arm170, arm599, arm638, arm520, arm466, arm124, arm34, arm172, arm645, arm235, arm622, arm318, arm300, arm484, arm244, arm443, arm278, arm627, arm264, arm503, arm366, arm643, arm656, arm630, arm502, arm240, arm438, arm306] ++
  [arm548, arm348, arm655, arm281, arm635, arm603, arm31, arm28, arm110, arm144, arm389, arm94, arm125, arm159, arm427, arm126, arm400, arm119, arm267, arm648]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨([arm170, arm485, arm145, arm594, arm322, arm379, arm550, arm25, arm10, arm565, arm40, arm503, arm186, arm533, arm602, arm342, arm264, arm417, arm30, arm632, arm314, arm110, arm581, arm656, arm262, arm140, arm544, arm339, arm672, arm389, arm411, arm488, arm639, arm607, arm366, arm260, arm242, arm442, arm563, arm570, arm24, arm624, arm470, arm665, arm513, arm176, arm373, arm359, arm49, arm388, arm185, arm294, arm214, arm634, arm514, arm567, arm597, arm20, arm622, arm93] ++
  [arm153, arm288, arm669, arm310, arm165, arm649, arm482, arm431, arm521, arm663, arm156, arm44, arm413, arm109, arm599, arm104, arm472, arm606, arm571, arm300]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "headache" (3/20) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨([arm254, arm365, arm621, arm626, arm10, arm539, arm430, arm230, arm49, arm91, arm324, arm475, arm565, arm150, arm655, arm359, arm649, arm244, arm297, arm102, arm416, arm513, arm203, arm23, arm227, arm316, arm579, arm92, arm87, arm484, arm606, arm454, arm437, arm202, arm28, arm366, arm2, arm183, arm510, arm664, arm191, arm629, arm19, arm58, arm138, arm499, arm531, arm266, arm247, arm106, arm669, arm14, arm493, arm314, arm250, arm501, arm1, arm167, arm268, arm278] ++
  [arm303, arm154, arm72, arm487, arm313, arm376, arm284, arm306, arm334, arm111, arm100, arm622, arm235, arm577, arm506, arm367, arm242, arm518, arm98, arm569]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers800F : Record (List Answers) :=
  { value := [
  ⟨(.pick 497), (.pick 497), [[(.last (.pick 497))]]⟩,
  ⟨(.bare 1217073), (.bare 1217073), [[(.last (.bare 1217073)), (.last (.pick 269))]]⟩,
  ⟨(.pick 387), (.bare 2036515), [[(.last (.bare 2036515)), (.last (.pick 387))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1076088), (.pick 218), [[(.last (.bare 1076088)), (.last (.pick 218))]]⟩,
  ⟨(.bare 1070329), (.bare 1070329), [[(.last (.bare 1070329)), (.last (.bare 1070329)), (.last (.bare 1070329))]]⟩,
  ⟨(.pick 270), (.bare 1217073), [[(.last (.bare 1217073)), (.last (.pick 270))]]⟩,
  ⟨(.pick 363), (.pick 363), [[(.last (.pick 363))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 621), (.bare 4533529), [[(.last (.bare 4533529)), (.last (.pick 621))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind A with about 800 checks. -/
def tasks800A : Record (List Task) :=
  { value := [
  ⟨([arm40, arm176, arm287, arm60, arm334, arm214, arm499, arm267, arm179, arm389, arm261, arm473, arm162, arm495, arm306, arm172, arm95, arm570, arm79, arm50, arm243, arm183, arm115, arm538, arm346, arm343, arm462, arm567, arm433, arm592, arm295, arm598, arm505, arm643, arm514, arm5, arm521, arm366, arm663, arm638, arm270, arm174, arm230, arm359, arm207, arm448, arm42, arm281, arm157, arm533, arm394, arm192, arm479, arm543, arm579, arm557, arm303, arm604, arm447, arm255] ++
  [arm481, arm629, arm430, arm548, arm116, arm374, arm574, arm72, arm572, arm28, arm565, arm333, arm549]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm325, arm61, arm247, arm48, arm249, arm58, arm613, arm557, arm371, arm521, arm393, arm140, arm279, arm163, arm374, arm666, arm508, arm658, arm66, arm599, arm437, arm0, arm207, arm17, arm615, arm426, arm639, arm39, arm44, arm530, arm523, arm8, arm28, arm124, arm484, arm459, arm454, arm623, arm149, arm335, arm94, arm594, arm638, arm272, arm278, arm192, arm130, arm446, arm109, arm445, arm577, arm190, arm189, arm394, arm214, arm52, arm230, arm131, arm624, arm660] ++
  [arm285, arm526, arm413, arm401, arm178, arm242, arm47, arm370, arm203, arm162, arm653, arm424, arm587]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm480, arm643, arm525, arm397, arm612, arm398, arm89, arm299, arm8, arm149, arm12, arm156, arm244, arm570, arm519, arm283, arm36, arm164, arm372, arm465, arm377, arm168, arm607, arm473, arm135, arm151, arm292, arm540, arm78, arm636, arm654, arm657, arm98, arm20, arm491, arm611, arm541, arm334, arm632, arm35, arm202, arm327, arm91, arm260, arm335, arm518, arm503, arm162, arm506, arm221, arm579, arm80, arm179, arm647, arm373, arm239, arm285, arm230, arm573, arm367] ++
  [arm96, arm528, arm577, arm255, arm158, arm25, arm113, arm39, arm144, arm175, arm543, arm10, arm663]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm615, arm190, arm35, arm366, arm52, arm126, arm566, arm540, arm9, arm40, arm250, arm161, arm622, arm478, arm333, arm33, arm609, arm556, arm0, arm569, arm376, arm362, arm129, arm281, arm557, arm189, arm361, arm547, arm330, arm146, arm154, arm111, arm445, arm97, arm342, arm261, arm526, arm290, arm493, arm36, arm374, arm110, arm470, arm481, arm373, arm570, arm8, arm156, arm565, arm472, arm164, arm301, arm41, arm480, arm162, arm239, arm94, arm377, arm272, arm408] ++
  [arm49, arm30, arm632, arm431, arm378, arm133, arm20, arm18, arm529, arm19, arm300, arm44, arm214]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm472, arm578, arm190, arm242, arm345, arm330, arm455, arm149, arm514, arm437, arm9, arm170, arm497, arm624, arm661, arm545, arm135, arm305, arm261, arm482, arm463, arm659, arm145, arm92, arm31, arm415, arm27, arm48, arm465, arm285, arm98, arm367, arm251, arm593, arm307, arm588, arm49, arm14, arm481, arm294, arm214, arm374, arm327, arm50, arm643, arm42, arm334, arm128, arm636, arm85, arm15, arm36, arm589, arm278, arm639, arm312, arm5, arm297, arm240, arm366] ++
  [arm95, arm640, arm660, arm152, arm44, arm616, arm379, arm523, arm516, arm473, arm605, arm40, arm164]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm333, arm572, arm309, arm536, arm589, arm174, arm662, arm15, arm207, arm178, arm370, arm4, arm281, arm70, arm448, arm162, arm375, arm578, arm597, arm326, arm550, arm51, arm97, arm250, arm19, arm401, arm543, arm317, arm197, arm264, arm647, arm356, arm352, arm66, arm622, arm372, arm247, arm478, arm73, arm196, arm388, arm562, arm376, arm315, arm34, arm619, arm537, arm472, arm408, arm495, arm566, arm328, arm114, arm176, arm659, arm312, arm639, arm67, arm361, arm327] ++
  [arm295, arm507, arm615, arm618, arm292, arm186, arm60, arm623, arm649, arm525, arm405, arm116, arm212]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm164, arm447, arm51, arm189, arm245, arm659, arm624, arm20, arm540, arm333, arm154, arm129, arm61, arm214, arm361, arm389, arm4, arm261, arm376, arm34, arm47, arm35, arm161, arm125, arm541, arm374, arm481, arm53, arm33, arm632, arm526, arm48, arm615, arm156, arm588, arm547, arm292, arm634, arm309, arm486, arm431, arm190, arm579, arm578, arm570, arm138, arm335, arm272, arm330, arm294, arm317, arm63, arm236, arm468, arm19, arm311, arm488, arm569, arm565, arm239] ++
  [arm530, arm344, arm0, arm110, arm66, arm113, arm584, arm366, arm378, arm18, arm95, arm301, arm639]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm109, arm278, arm522, arm530, arm541, arm39, arm569, arm110, arm162, arm245, arm662, arm72, arm396, arm654, arm473, arm565, arm447, arm382, arm79, arm599, arm588, arm540, arm313, arm468, arm562, arm112, arm33, arm261, arm595, arm247, arm130, arm480, arm334, arm459, arm281, arm456, arm388, arm556, arm392, arm316, arm622, arm598, arm448, arm272, arm400, arm202, arm309, arm279, arm426, arm21, arm578, arm312, arm389, arm30, arm435, arm85, arm434, arm453, arm25, arm250] ++
  [arm28, arm176, arm217, arm351, arm300, arm0, arm49, arm144, arm326, arm63, arm463, arm446, arm360]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm21, arm317, arm132, arm326, arm292, arm97, arm578, arm309, arm159, arm281, arm261, arm300, arm51, arm104, arm33, arm126, arm11, arm382, arm562, arm214, arm78, arm63, arm421, arm130, arm145, arm518, arm243, arm36, arm468, arm584, arm557, arm32, arm285, arm94, arm373, arm44, arm530, arm414, arm53, arm66, arm239, arm420, arm632, arm93, arm73, arm523, arm563, arm455, arm10, arm375, arm446, arm153, arm151, arm445, arm79, arm541, arm380, arm532, arm278, arm26] ++
  [arm465, arm508, arm504, arm480, arm178, arm454, arm207, arm103, arm639, arm4, arm503, arm156, arm92]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm483, arm530, arm575, arm59, arm620, arm207, arm230, arm621, arm130, arm78, arm136, arm533, arm325, arm290, arm103, arm552, arm163, arm175, arm62, arm264, arm124, arm42, arm227, arm306, arm334, arm240, arm289, arm34, arm355, arm366, arm30, arm21, arm397, arm118, arm330, arm16, arm146, arm405, arm110, arm68, arm343, arm480, arm370, arm331, arm91, arm200, arm433, arm36, arm259, arm342, arm195, arm381, arm196, arm504, arm595, arm519, arm666, arm532, arm261, arm624] ++
  [arm428, arm623, arm201, arm117, arm263, arm357, arm94, arm222, arm453, arm424, arm226, arm631, arm382]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers800A : Record (List Answers) :=
  { value := [
  ⟨(.bare 1217073), (.pick 267), [[(.last (.bare 1217073)), (.last (.pick 267))]]⟩,
  ⟨(.pick 658), (.bare 6045221), [[(.last (.pick 658))]]⟩,
  ⟨(.bare 1163266), (.pick 244), [[(.last (.bare 1163266)), (.last (.pick 244))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 3962738), (.pick 593), [[(.last (.bare 3962738)), (.last (.pick 593))]]⟩,
  ⟨(.bare 1545388), (.pick 312), [[(.last (.bare 1545388)), (.last (.pick 312))]]⟩,
  ⟨(.pick 344), (.bare 1706926), [[(.last (.pick 344))]]⟩,
  ⟨(.bare 5971940), (.bare 5971940), [[(.last (.bare 5971940)), (.last (.pick 654))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 621), (.bare 4533529), [[(.last (.bare 4533529)), (.last (.pick 621))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind N with about 800 checks. -/
def tasks800N : Record (List Task) :=
  { value := [
  ⟨([arm263, arm650, arm195, arm377, arm667, arm366, arm213, arm527, arm609, arm330, arm412, arm13, arm558, arm136, arm225, arm480, arm104, arm347, arm102, arm64, arm566, arm441, arm349, arm60, arm344, arm346, arm353, arm458, arm435, arm110, arm300, arm518, arm495, arm343, arm78, arm173, arm216, arm197, arm203, arm428, arm101, arm157, arm622, arm386, arm520, arm260, arm124, arm45, arm632, arm238, arm378, arm206, arm115, arm491, arm327, arm529, arm85, arm159, arm69, arm160] ++
  [arm153, arm133, arm289, arm594, arm79, arm356, arm196, arm320, arm395, arm367, arm247, arm212, arm314, arm309, arm516, arm179, arm285, arm123, arm147, arm413, arm252, arm261, arm178, arm40, arm139, arm129, arm77, arm362, arm210]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm96, arm14, arm358, arm225, arm245, arm372, arm142, arm8, arm503, arm57, arm449, arm148, arm75, arm386, arm156, arm423, arm158, arm41, arm152, arm581, arm135, arm513, arm198, arm500, arm464, arm621, arm88, arm93, arm70, arm451, arm66, arm116, arm454, arm194, arm91, arm582, arm338, arm653, arm226, arm472, arm224, arm356, arm104, arm249, arm598, arm263, arm326, arm485, arm364, arm4, arm319, arm435, arm321, arm139, arm11, arm299, arm486, arm369, arm123, arm105] ++
  [arm561, arm524, arm414, arm73, arm71, arm411, arm584, arm346, arm571, arm523, arm193, arm168, arm612, arm390, arm450, arm28, arm314, arm297, arm542, arm614, arm188, arm645, arm420, arm588, arm122, arm432, arm643, arm410, arm250]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "constipation" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm211, arm165, arm49, arm663, arm443, arm561, arm292, arm569, arm240, arm286, arm241, arm601, arm352, arm5, arm522, arm164, arm376, arm626, arm619, arm614, arm659, arm66, arm570, arm426, arm250, arm665, arm373, arm8, arm153, arm591, arm198, arm620, arm371, arm542, arm585, arm365, arm652, arm323, arm117, arm105, arm556, arm209, arm478, arm572, arm653, arm176, arm192, arm656, arm553, arm514, arm160, arm590, arm281, arm142, arm429, arm265, arm95, arm256, arm582, arm500] ++
  [arm467, arm37, arm19, arm135, arm326, arm404, arm392, arm154, arm594, arm22, arm237, arm370, arm403, arm204, arm238, arm526, arm654, arm303, arm208, arm296, arm318, arm214, arm306, arm583, arm227, arm643, arm180, arm358, arm112]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "headache" (1/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm413, arm579, arm384, arm373, arm370, arm599, arm654, arm623, arm286, arm381, arm287, arm138, arm441, arm456, arm7, arm305, arm196, arm463, arm256, arm221, arm140, arm91, arm276, arm410, arm8, arm346, arm80, arm367, arm226, arm132, arm350, arm150, arm282, arm525, arm637, arm148, arm418, arm591, arm573, arm338, arm273, arm624, arm564, arm321, arm130, arm391, arm433, arm469, arm50, arm258, arm20, arm297, arm227, arm89, arm134, arm649, arm206, arm29, arm466, arm451] ++
  [arm174, arm82, arm640, arm537, arm343, arm327, arm242, arm328, arm588, arm237, arm453, arm153, arm317, arm192, arm100, arm523, arm485, arm540, arm659, arm320, arm56, arm260, arm374, arm405, arm251, arm238, arm326, arm204, arm628]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "vomiting" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm498, arm353, arm243, arm401, arm499, arm641, arm312, arm283, arm253, arm614, arm436, arm192, arm150, arm232, arm273, arm250, arm14, arm6, arm390, arm254, arm85, arm33, arm612, arm44, arm657, arm202, arm365, arm389, arm214, arm220, arm206, arm29, arm583, arm457, arm378, arm342, arm438, arm306, arm460, arm194, arm516, arm315, arm536, arm301, arm433, arm604, arm359, arm448, arm605, arm307, arm659, arm261, arm565, arm218, arm566, arm447, arm7, arm637, arm391, arm65] ++
  [arm392, arm16, arm369, arm514, arm123, arm207, arm100, arm132, arm610, arm399, arm456, arm271, arm532, arm70, arm213, arm238, arm405, arm24, arm486, arm453, arm363, arm670, arm367, arm248, arm626, arm118, arm497, arm135, arm576]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm451, arm470, arm170, arm617, arm37, arm282, arm396, arm643, arm638, arm306, arm650, arm219, arm490, arm60, arm111, arm476, arm74, arm59, arm481, arm417, arm344, arm547, arm72, arm233, arm512, arm413, arm576, arm369, arm28, arm346, arm648, arm395, arm18, arm142, arm202, arm283, arm430, arm239, arm394, arm284, arm664, arm80, arm206, arm624, arm621, arm158, arm619, arm270, arm537, arm606, arm33, arm198, arm89, arm230, arm307, arm507, arm296, arm195, arm569, arm415] ++
  [arm629, arm175, arm155, arm374, arm103, arm225, arm474, arm473, arm572, arm213, arm458, arm295, arm21, arm131, arm113, arm151, arm426, arm603, arm525, arm290, arm91, arm372, arm280, arm514, arm62, arm298, arm192, arm670, arm523]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "vomiting" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm593, arm107, arm135, arm299, arm264, arm492, arm78, arm367, arm313, arm343, arm369, arm139, arm70, arm39, arm182, arm181, arm353, arm515, arm357, arm420, arm219, arm374, arm652, arm322, arm614, arm13, arm400, arm447, arm351, arm88, arm173, arm7, arm140, arm83, arm77, arm251, arm348, arm631, arm238, arm45, arm279, arm40, arm565, arm8, arm502, arm192, arm243, arm185, arm584, arm235, arm392, arm321, arm283, arm223, arm148, arm557, arm248, arm383, arm187, arm466] ++
  [arm401, arm275, arm74, arm484, arm174, arm57, arm82, arm100, arm298, arm218, arm503, arm207, arm172, arm32, arm179, arm561, arm418, arm180, arm85, arm242, arm60, arm391, arm270, arm424, arm109, arm419, arm427, arm15, arm166]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm635, arm242, arm10, arm61, arm140, arm315, arm200, arm668, arm448, arm395, arm436, arm30, arm55, arm272, arm82, arm637, arm544, arm259, arm518, arm4, arm422, arm555, arm312, arm475, arm407, arm398, arm107, arm549, arm536, arm563, arm515, arm319, arm27, arm277, arm401, arm206, arm660, arm415, arm134, arm39, arm118, arm467, arm238, arm273, arm164, arm213, arm566, arm396, arm35, arm192, arm639, arm352, arm381, arm575, arm222, arm104, arm20, arm378, arm428, arm353] ++
  [arm70, arm299, arm25, arm154, arm669, arm122, arm125, arm594, arm15, arm186, arm449, arm429, arm379, arm170, arm176, arm386, arm207, arm114, arm389, arm177, arm477, arm62, arm279, arm562, arm418, arm517, arm83, arm163, arm615]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "constipation" (3/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm379, arm112, arm523, arm177, arm85, arm479, arm553, arm185, arm393, arm263, arm306, arm483, arm33, arm358, arm581, arm233, arm299, arm477, arm331, arm127, arm37, arm528, arm392, arm438, arm71, arm132, arm484, arm502, arm90, arm277, arm204, arm31, arm84, arm431, arm568, arm252, arm45, arm260, arm121, arm275, arm413, arm3, arm411, arm12, arm414, arm159, arm238, arm434, arm173, arm511, arm253, arm108, arm237, arm576, arm264, arm524, arm193, arm508, arm301, arm76] ++
  [arm40, arm649, arm327, arm216, arm424, arm472, arm10, arm8, arm128, arm339, arm41, arm136, arm73, arm324, arm42, arm590, arm638, arm646, arm7, arm628, arm616, arm341, arm182, arm30, arm551, arm220, arm60, arm153, arm350]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm248, arm50, arm474, arm378, arm646, arm348, arm480, arm606, arm436, arm650, arm610, arm49, arm315, arm392, arm54, arm14, arm174, arm149, arm84, arm34, arm463, arm116, arm80, arm429, arm41, arm216, arm60, arm105, arm39, arm191, arm304, arm386, arm393, arm666, arm495, arm444, arm117, arm410, arm62, arm236, arm264, arm162, arm239, arm394, arm91, arm245, arm546, arm130, arm75, arm142, arm340, arm26, arm379, arm640, arm537, arm349, arm403, arm56, arm575, arm141] ++
  [arm513, arm398, arm20, arm15, arm481, arm368, arm288, arm102, arm449, arm103, arm322, arm290, arm381, arm632, arm185, arm7, arm456, arm374, arm405, arm177, arm258, arm347, arm636, arm668, arm558, arm339, arm512, arm93, arm104]),
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers800N : Record (List Answers) :=
  { value := [
  ⟨(.pick 300), (.pick 300), [[(.last (.pick 300))]]⟩,
  ⟨(.pick 571), (.bare 3734029), [[(.last (.bare 3734029)), (.last (.pick 571))]]⟩,
  ⟨(.pick 154), (.pick 154), [[(.last (.bare 863655)), (.last (.pick 154))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 486), (.pick 486), [[(.last (.bare 2775435)), (.last (.bare 2775435)), (.last (.pick 486))]]⟩,
  ⟨(.bare 2574455), (.bare 2574455), [[(.last (.bare 2574455)), (.last (.pick 458))]]⟩,
  ⟨(.pick 584), (.pick 584), [[(.last (.pick 584))]]⟩,
  ⟨(.bare 863655), (.pick 222), [[(.last (.pick 222))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 288), (.pick 288), [[(.last (.pick 288))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind U with about 800 checks. -/
def tasks800U : Record (List Task) :=
  { value := [
  ⟨([arm256, arm252, arm619, arm52, arm659, arm477, arm506, arm618, arm531, arm607, arm33, arm104, arm660, arm384, arm490, arm495, arm636, arm303, arm463, arm550, arm390, arm21, arm132, arm544, arm374, arm240, arm322, arm503, arm126, arm264, arm321, arm245, arm143, arm156, arm49, arm200, arm360, arm38, arm376, arm455, arm146, arm604, arm2, arm0, arm562, arm51, arm234, arm471, arm640, arm241, arm263, arm296, arm358, arm253, arm168, arm478, arm620, arm445, arm214, arm382] ++
  [arm353, arm340, arm553, arm10, arm668, arm359, arm330, arm34, arm365, arm535, arm599, arm190, arm564, arm541, arm130, arm92, arm624, arm632, arm162, arm579, arm385, arm377, arm309, arm601, arm546, arm97, arm576, arm12, arm375]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm501, arm122, arm91, arm544, arm663, arm207, arm191, arm41, arm235, arm4, arm188, arm550, arm115, arm307, arm614, arm422, arm529, arm61, arm6, arm360, arm100, arm595, arm662, arm233, arm28, arm260, arm66, arm667, arm563, arm160, arm525, arm666, arm155, arm243, arm580, arm526, arm535, arm312, arm405, arm622, arm349, arm166, arm336, arm658, arm164, arm381, arm421, arm147, arm476, arm359, arm315, arm5, arm2, arm410, arm44, arm446, arm504, arm246, arm652, arm81] ++
  [arm569, arm418, arm254, arm592, arm383, arm555, arm99, arm672, arm110, arm583, arm285, arm571, arm234, arm197, arm512, arm404, arm562, arm140, arm599, arm619, arm182, arm118, arm392, arm298, arm429, arm531, arm620, arm85, arm557]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm339, arm588, arm509, arm10, arm227, arm194, arm449, arm16, arm479, arm57, arm214, arm220, arm552, arm328, arm342, arm652, arm429, arm164, arm141, arm469, arm642, arm72, arm324, arm410, arm233, arm638, arm541, arm211, arm333, arm343, arm195, arm627, arm561, arm630, arm450, arm614, arm50, arm523, arm121, arm323, arm127, arm273, arm42, arm348, arm551, arm370, arm434, arm586, arm90, arm186, arm376, arm140, arm468, arm282, arm66, arm14, arm583, arm476, arm285, arm559] ++
  [arm250, arm185, arm423, arm180, arm294, arm368, arm612, arm182, arm35, arm192, arm480, arm447, arm445, arm251, arm626, arm1, arm529, arm255, arm161, arm296, arm661, arm381, arm617, arm598, arm573, arm3, arm277, arm481, arm456]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm52, arm486, arm146, arm421, arm330, arm324, arm274, arm632, arm264, arm623, arm281, arm548, arm671, arm96, arm129, arm14, arm368, arm470, arm32, arm649, arm358, arm624, arm116, arm541, arm103, arm290, arm669, arm46, arm340, arm118, arm377, arm485, arm576, arm555, arm667, arm409, arm126, arm422, arm606, arm631, arm142, arm381, arm602, arm296, arm597, arm2, arm428, arm78, arm457, arm588, arm448, arm164, arm152, arm523, arm321, arm333, arm329, arm172, arm361, arm165] ++
  [arm294, arm503, arm445, arm92, arm509, arm488, arm658, arm160, arm342, arm591, arm317, arm56, arm651, arm19, arm255, arm622, arm670, arm243, arm38, arm310, arm580, arm215, arm39, arm374, arm323, arm234, arm403, arm40, arm11]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm296, arm626, arm117, arm119, arm652, arm208, arm240, arm506, arm178, arm179, arm353, arm303, arm479, arm670, arm193, arm612, arm395, arm321, arm580, arm89, arm603, arm113, arm630, arm646, arm495, arm555, arm86, arm42, arm185, arm436, arm21, arm98, arm136, arm199, arm72, arm176, arm245, arm358, arm197, arm569, arm97, arm628, arm536, arm156, arm316, arm44, arm462, arm483, arm644, arm654, arm642, arm496, arm294, arm529, arm189, arm104, arm591, arm106, arm329, arm627] ++
  [arm350, arm170, arm188, arm525, arm450, arm526, arm135, arm440, arm459, arm581, arm150, arm78, arm388, arm400, arm556, arm168, arm566, arm207, arm588, arm221, arm63, arm270, arm357, arm618, arm640, arm540, arm464, arm50, arm265]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm226, arm323, arm395, arm459, arm19, arm613, arm32, arm538, arm46, arm662, arm468, arm27, arm24, arm311, arm382, arm555, arm202, arm312, arm89, arm660, arm619, arm51, arm229, arm440, arm195, arm8, arm671, arm162, arm471, arm326, arm336, arm60, arm381, arm496, arm291, arm648, arm523, arm450, arm553, arm179, arm230, arm490, arm90, arm154, arm663, arm317, arm348, arm164, arm528, arm211, arm606, arm4, arm387, arm533, arm153, arm265, arm554, arm111, arm342, arm397] ++
  [arm596, arm72, arm536, arm190, arm337, arm484, arm252, arm94, arm327, arm632, arm372, arm432, arm253, arm137, arm652, arm345, arm448, arm91, arm517, arm515, arm282, arm591, arm464, arm485, arm508, arm646, arm277, arm259, arm486]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm377, arm162, arm415, arm476, arm531, arm507, arm335, arm116, arm142, arm651, arm295, arm337, arm158, arm171, arm420, arm256, arm347, arm583, arm182, arm189, arm374, arm354, arm326, arm324, arm390, arm575, arm538, arm444, arm602, arm591, arm140, arm165, arm212, arm589, arm152, arm310, arm357, arm8, arm473, arm258, arm443, arm510, arm644, arm505, arm82, arm103, arm166, arm464, arm469, arm626, arm403, arm396, arm259, arm138, arm328, arm350, arm132, arm18, arm277, arm231] ++
  [arm202, arm455, arm223, arm30, arm493, arm427, arm86, arm314, arm567, arm370, arm229, arm375, arm279, arm483, arm658, arm643, arm584, arm418, arm12, arm603, arm502, arm574, arm190, arm146, arm546, arm119, arm647, arm533, arm145]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm446, arm665, arm167, arm539, arm580, arm366, arm468, arm337, arm537, arm371, arm103, arm360, arm576, arm418, arm488, arm540, arm114, arm507, arm21, arm610, arm484, arm634, arm101, arm382, arm242, arm210, arm147, arm320, arm157, arm297, arm416, arm303, arm112, arm364, arm465, arm394, arm328, arm214, arm49, arm389, arm646, arm225, arm227, arm548, arm663, arm411, arm516, arm339, arm263, arm527, arm302, arm619, arm342, arm426, arm542, arm309, arm252, arm18, arm159, arm461] ++
  [arm81, arm163, arm82, arm68, arm262, arm604, arm583, arm130, arm48, arm338, arm515, arm361, arm189, arm412, arm607, arm97, arm255, arm641, arm415, arm261, arm493, arm616, arm12, arm433, arm402, arm392, arm194, arm231, arm200]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm154, arm630, arm258, arm102, arm31, arm288, arm112, arm188, arm401, arm369, arm229, arm309, arm472, arm659, arm254, arm591, arm361, arm319, arm500, arm155, arm50, arm163, arm480, arm128, arm270, arm297, arm433, arm157, arm631, arm526, arm479, arm466, arm42, arm110, arm146, arm310, arm661, arm282, arm103, arm13, arm219, arm206, arm283, arm216, arm610, arm653, arm377, arm596, arm612, arm324, arm613, arm261, arm159, arm266, arm144, arm6, arm83, arm588, arm78, arm186] ++
  [arm615, arm641, arm200, arm280, arm165, arm180, arm606, arm501, arm247, arm392, arm237, arm257, arm197, arm199, arm398, arm583, arm457, arm497, arm460, arm79, arm170, arm657, arm605, arm367, arm571, arm333, arm329, arm347, arm94]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm143, arm150, arm105, arm275, arm26, arm488, arm307, arm522, arm104, arm194, arm192, arm646, arm589, arm503, arm39, arm171, arm574, arm445, arm360, arm432, arm377, arm317, arm195, arm389, arm528, arm81, arm668, arm511, arm186, arm465, arm277, arm208, arm217, arm276, arm666, arm220, arm69, arm229, arm273, arm411, arm115, arm486, arm590, arm10, arm268, arm54, arm504, arm274, arm487, arm391, arm447, arm87, arm536, arm348, arm321, arm418, arm464, arm131, arm545, arm570] ++
  [arm484, arm556, arm632, arm163, arm577, arm210, arm288, arm315, arm234, arm489, arm498, arm160, arm258, arm407, arm226, arm19, arm612, arm554, arm419, arm649, arm453, arm647, arm397, arm272, arm56, arm83, arm70, arm215, arm90]),
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers800U : Record (List Answers) :=
  { value := [
  ⟨(.pick 660), (.bare 6109311), [[(.last (.pick 660))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 3351478), (.bare 3351478), [[(.last (.pick 551))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 136), (.pick 136), [[(.last (.pick 136))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 314), (.pick 314), [[(.last (.pick 314))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 369), (.bare 1876368), [[(.last (.bare 1876368)), (.last (.bare 1876368)), (.last (.bare 1876368))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind R with about 800 checks. -/
def tasks800R : Record (List Task) :=
  { value := [
  ⟨([arm414, arm462, arm131, arm491, arm386, arm272, arm634, arm134, arm257, arm552, arm313, arm392, arm296, arm3, arm588, arm24, arm347, arm523, arm377, arm14, arm325, arm7, arm437, arm96, arm178, arm205, arm409, arm269, arm122, arm576, arm89, arm281, arm370, arm572, arm308, arm284, arm113, arm147, arm201, arm35, arm141, arm107, arm532, arm235, arm314, arm454, arm446, arm341, arm667, arm30, arm219, arm527, arm153, arm327, arm522, arm164, arm354, arm577, arm636, arm509] ++
  [arm669, arm431, arm622, arm513, arm18, arm93]),
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm45, arm662, arm564, arm79, arm336, arm270, arm376, arm279, arm538, arm555, arm412, arm218, arm411, arm491, arm14, arm649, arm655, arm309, arm475, arm631, arm415, arm626, arm530, arm581, arm165, arm670, arm85, arm156, arm267, arm590, arm400, arm243, arm169, arm485, arm608, arm310, arm633, arm381, arm262, arm501, arm282, arm615, arm565, arm347, arm548, arm300, arm377, arm321, arm511, arm522, arm134, arm71, arm162, arm643, arm164, arm533, arm370, arm359, arm355, arm559] ++
  [arm204, arm458, arm191, arm302, arm179, arm430]),
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm137, arm11, arm12, arm457, arm306, arm307, arm286, arm373, arm554, arm434, arm60, arm549, arm317, arm357, arm585, arm279, arm356, arm239, arm572, arm65, arm85, arm203, arm257, arm658, arm258, arm141, arm155, arm481, arm443, arm248, arm168, arm622, arm636, arm305, arm287, arm149, arm83, arm162, arm274, arm216, arm592, arm552, arm100, arm134, arm145, arm64, arm320, arm515, arm299, arm126, arm42, arm109, arm14, arm362, arm650, arm93, arm112, arm95, arm344],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm654, arm421, arm70, arm578, arm417, arm126, arm325, arm231, arm176, arm298, arm412, arm187, arm28, arm434, arm48, arm6, arm445, arm253, arm90, arm18, arm190, arm651, arm297, arm104, arm103, arm0, arm463, arm2, arm411, arm649, arm465, arm136, arm119, arm431, arm105, arm157, arm529, arm258, arm92, arm566, arm543, arm365, arm106, arm239, arm287, arm570, arm345, arm509, arm162, arm35, arm41, arm642, arm125, arm301, arm583, arm377, arm588, arm601, arm474],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm465, arm145, arm62, arm181, arm271, arm248, arm257, arm484, arm644, arm381, arm558, arm316, arm230, arm553, arm651, arm303, arm110, arm645, arm580, arm56, arm653, arm276, arm162, arm191, arm249, arm332, arm578, arm612, arm360, arm120, arm175, arm138, arm269, arm375, arm479, arm58, arm446, arm73, arm647, arm452, arm128, arm508, arm348, arm267, arm67, arm144, arm184, arm512, arm19, arm530, arm632, arm622, arm414, arm470, arm18, arm235, arm130, arm76, arm528],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm357, arm93, arm192, arm427, arm304, arm142, arm267, arm11, arm18, arm498, arm40, arm70, arm333, arm535, arm394, arm417, arm366, arm405, arm431, arm429, arm551, arm556, arm246, arm325, arm454, arm537, arm255, arm77, arm528, arm183, arm489, arm134, arm623, arm162, arm410, arm654, arm293, arm558, arm426, arm637, arm122, arm167, arm133, arm196, arm477, arm164, arm456, arm430, arm135, arm319, arm522, arm449, arm649, arm350, arm588, arm154, arm578, arm145],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm553, arm494, arm226, arm243, arm393, arm290, arm541, arm646, arm144, arm301, arm17, arm36, arm457, arm470, arm356, arm128, arm15, arm622, arm666, arm274, arm237, arm161, arm2, arm650, arm434, arm511, arm162, arm481, arm285, arm223, arm34, arm671, arm416, arm636, arm625, arm440, arm279, arm323, arm40, arm157, arm510, arm379, arm355, arm381, arm570, arm415, arm55, arm232, arm588, arm66, arm93, arm592, arm579, arm299, arm134, arm201, arm303, arm377],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm411, arm318, arm52, arm354, arm529, arm144, arm548, arm158, arm265, arm505, arm533, arm472, arm226, arm449, arm228, arm95, arm341, arm356, arm580, arm240, arm391, arm432, arm217, arm578, arm271, arm267, arm439, arm371, arm93, arm619, arm479, arm71, arm293, arm56, arm50, arm289, arm615, arm663, arm520, arm381, arm25, arm664, arm204, arm402, arm34, arm562, arm298, arm120, arm638, arm496, arm94, arm137, arm383, arm45, arm200, arm233, arm641, arm102, arm630, arm368] ++
  [arm303]),
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm147, arm580, arm603, arm171, arm472, arm159, arm611, arm341, arm27, arm528, arm148, arm625, arm353, arm327, arm637, arm583, arm456, arm79, arm446, arm632, arm175, arm452, arm622, arm670, arm244, arm266, arm203, arm591, arm588, arm344, arm482, arm68, arm302, arm135, arm548, arm519, arm362, arm112, arm210, arm570, arm479, arm498, arm164, arm227, arm30, arm18, arm478, arm207, arm373, arm339, arm533, arm503, arm535, arm621, arm412, arm321, arm87, arm465, arm579, arm161] ++
  [arm351]),
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨([arm41, arm556, arm432, arm33, arm372, arm530, arm651, arm66, arm378, arm281, arm51, arm609, arm9, arm292, arm567, arm138, arm496, arm156, arm447, arm563, arm373, arm562, arm547, arm125, arm389, arm34, arm587, arm4, arm53, arm584, arm63, arm503, arm97, arm594, arm311, arm546, arm272, arm236, arm472, arm468, arm129, arm408, arm154, arm504, arm543, arm393, arm21, arm568, arm250, arm309, arm61, arm480, arm261, arm40, arm0, arm52, arm525, arm462, arm437, arm330] ++
  [arm361]),
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers800R : Record (List Answers) :=
  { value := [
  ⟨(.pick 314), (.pick 314), [[(.keep [18, 257, 622, 93, 446, 431, 134, 164, 588, 314] [] 0)], [(.last (.pick 314))]]⟩,
  ⟨(.pick 204), (.pick 204), [[(.keep [355, 134, 165, 164, 581, 45, 411, 381, 162, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨(.pick 134), (.pick 134), [[(.keep [239, 257, 622, 145, 93, 362, 356, 95, 134, 162] [] 0)], [(.last (.pick 134))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [] [246571, 3853707, 1151410, 3730662, 2294474, 755846, 2595905, 2137226, 950365, 3950674] 0), (.keep [18, 578, 239, 570, 431, 119, 465, 411, 162, 588] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.bare 1191268), (.pick 257), [[(.keep [18, 578, 257, 632, 622, 145, 446, 465, 381, 162] [] 0)], [(.last (.pick 257))]]⟩,
  ⟨(.pick 134), (.pick 134), [[(.keep [] [2133001, 246571, 3853707, 842712, 654420, 2294474, 800683, 968812, 950365, 3950674] 0), (.keep [410, 18, 578, 145, 93, 431, 134, 164, 162, 588] [] 0)], [(.last (.pick 134))]]⟩,
  ⟨(.pick 134), (.pick 134), [[(.keep [579, 622, 570, 93, 356, 355, 134, 381, 162, 588] [] 0)], [(.last (.pick 134))]]⟩,
  ⟨(.pick 204), (.pick 204), [[(.keep [578, 93, 356, 619, 95, 265, 45, 411, 381, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [] [3853707, 246571, 5014815, 4656652, 3730662, 1783444, 2450539, 968812, 2595905, 3950674] 0), (.keep [579, 18, 632, 622, 570, 362, 446, 164, 465, 588] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 437), (.pick 437), [[(.keep [568, 546, 651, 496, 503, 504, 437, 525, 281, 408] [] 0)], [(.last (.pick 437))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind M with about 800 checks. -/
def tasks800M : Record (List Task) :=
  { value := [
  ⟨([arm182, arm384, arm656, arm553, arm210, arm84, arm550, arm449, arm82, arm353, arm478, arm202, arm346, arm404, arm309, arm614, arm31, arm474, arm156, arm219, arm196, arm548, arm599, arm2, arm465, arm292, arm639, arm369, arm310, arm584, arm470, arm230, arm523, arm492, arm530, arm266, arm291, arm487, arm491, arm608, arm340, arm355, arm7, arm434, arm336, arm435, arm562, arm468, arm241, arm431, arm620, arm551, arm112, arm262, arm103, arm102, arm81, arm151, arm335, arm408] ++
  [arm4, arm508, arm386, arm533, arm581, arm580, arm303, arm430, arm654, arm254, arm280, arm444, arm647, arm71, arm397, arm251, arm611]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm285, arm330, arm193, arm203, arm379, arm575, arm316, arm634, arm243, arm584, arm182, arm201, arm145, arm507, arm21, arm515, arm295, arm230, arm41, arm216, arm250, arm573, arm149, arm647, arm540, arm670, arm10, arm80, arm571, arm8, arm20, arm322, arm81, arm158, arm362, arm606, arm345, arm421, arm245, arm390, arm138, arm169, arm343, arm108, arm403, arm652, arm69, arm480, arm15, arm548, arm274, arm174, arm561, arm528, arm553, arm241, arm579, arm143, arm109, arm33] ++
  [arm177, arm247, arm438, arm619, arm310, arm402, arm153, arm157, arm654, arm329, arm356, arm327, arm635, arm539, arm580, arm391, arm445, arm389, arm106, arm25, arm640, arm179, arm641, arm408]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm318, arm668, arm513, arm124, arm420, arm42, arm74, arm83, arm621, arm219, arm666, arm218, arm498, arm258, arm410, arm558, arm657, arm626, arm571, arm117, arm476, arm211, arm433, arm254, arm525, arm355, arm186, arm142, arm639, arm45, arm388, arm472, arm158, arm604, arm550, arm654, arm350, arm58, arm73, arm311, arm644, arm13, arm233, arm565, arm253, arm140, arm600, arm246, arm529, arm511, arm33, arm139, arm333, arm611, arm660, arm531, arm8, arm136, arm110, arm304] ++
  [arm367, arm407, arm519, arm422, arm234, arm281, arm413, arm301, arm293, arm224, arm442, arm230, arm348, arm656, arm460]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm155, arm366, arm76, arm380, arm53, arm193, arm234, arm490, arm276, arm310, arm533, arm203, arm144, arm595, arm358, arm337, arm522, arm351, arm412, arm152, arm472, arm627, arm321, arm624, arm319, arm384, arm476, arm555, arm465, arm668, arm651, arm68, arm112, arm164, arm161, arm188, arm71, arm48, arm590, arm379, arm396, arm52, arm347, arm375, arm198, arm12, arm414, arm348, arm323, arm309, arm297, arm177, arm332, arm385, arm292, arm25, arm631, arm294, arm530, arm288] ++
  [arm116, arm402, arm65, arm617, arm287, arm327, arm256, arm202, arm235, arm208, arm107, arm85, arm114, arm606, arm669, arm579, arm78, arm645, arm364]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm506, arm475, arm291, arm313, arm345, arm241, arm604, arm237, arm507, arm514, arm652, arm655, arm549, arm608, arm167, arm126, arm34, arm354, arm489, arm76, arm669, arm334, arm426, arm63, arm210, arm272, arm363, arm36, arm586, arm495, arm156, arm567, arm583, arm342, arm45, arm248, arm131, arm175, arm26, arm19, arm500, arm365, arm224, arm547, arm143, arm280, arm75, arm274, arm573, arm269, arm355, arm383, arm23, arm482, arm44, arm159, arm24, arm13, arm394, arm139] ++
  [arm252, arm454, arm64, arm196, arm12, arm65, arm637, arm421, arm57, arm200, arm350]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "diarrhoea" (3/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm486, arm665, arm385, arm574, arm383, arm149, arm659, arm376, arm91, arm72, arm516, arm658, arm89, arm392, arm480, arm193, arm78, arm485, arm122, arm393, arm45, arm504, arm160, arm647, arm472, arm134, arm75, arm632, arm210, arm547, arm255, arm441, arm387, arm479, arm594, arm38, arm252, arm320, arm84, arm489, arm245, arm606, arm496, arm484, arm631, arm40, arm458, arm584, arm109, arm578, arm14, arm152, arm648, arm617, arm600, arm19, arm531, arm552, arm563, arm236] ++
  [arm649, arm164, arm384, arm154, arm248, arm161, arm293, arm131, arm353, arm319, arm60, arm229, arm416, arm0, arm107, arm171, arm607]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm509, arm547, arm502, arm394, arm416, arm404, arm306, arm380, arm664, arm544, arm317, arm166, arm491, arm461, arm546, arm616, arm152, arm395, arm637, arm162, arm390, arm327, arm219, arm542, arm244, arm173, arm207, arm486, arm621, arm548, arm77, arm427, arm632, arm184, arm88, arm343, arm505, arm136, arm294, arm657, arm578, arm299, arm518, arm128, arm378, arm387, arm234, arm59, arm163, arm111, arm76, arm644, arm623, arm659, arm593, arm235, arm669, arm130, arm396, arm62] ++
  [arm540, arm514, arm665, arm109, arm20, arm266, arm580, arm146, arm82, arm314, arm451, arm179, arm550, arm165, arm241, arm79, arm256]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm241, arm618, arm87, arm229, arm557, arm197, arm191, arm472, arm333, arm584, arm4, arm169, arm349, arm407, arm28, arm211, arm130, arm596, arm515, arm659, arm325, arm410, arm645, arm475, arm268, arm623, arm379, arm293, arm666, arm597, arm296, arm134, arm595, arm392, arm462, arm70, arm391, arm168, arm180, arm106, arm628, arm112, arm249, arm572, arm661, arm230, arm214, arm599, arm498, arm627, arm609, arm583, arm240, arm431, arm184, arm507, arm356, arm68, arm345, arm386] ++
  [arm473, arm497, arm376, arm354, arm585, arm440, arm228, arm244, arm233, arm622, arm527, arm17, arm339, arm614, arm20]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm10, arm571, arm207, arm622, arm129, arm289, arm72, arm215, arm178, arm324, arm320, arm2, arm559, arm401, arm471, arm203, arm45, arm606, arm509, arm357, arm251, arm496, arm473, arm639, arm348, arm60, arm119, arm309, arm134, arm8, arm92, arm505, arm442, arm651, arm513, arm609, arm182, arm234, arm379, arm84, arm413, arm164, arm302, arm307, arm561, arm404, arm154, arm245, arm392, arm636, arm41, arm440, arm293, arm295, arm319, arm131, arm21, arm646, arm652, arm541] ++
  [arm80, arm516, arm121, arm472, arm433, arm347, arm53, arm589, arm50, arm200, arm242, arm490, arm329, arm533, arm406]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨([arm174, arm152, arm348, arm70, arm474, arm220, arm484, arm618, arm311, arm188, arm368, arm525, arm633, arm231, arm35, arm106, arm641, arm375, arm357, arm552, arm31, arm124, arm580, arm391, arm167, arm595, arm95, arm4, arm2, arm470, arm212, arm519, arm649, arm576, arm67, arm114, arm187, arm602, arm157, arm672, arm39, arm66, arm516, arm476, arm399, arm14, arm17, arm643, arm402, arm668, arm103, arm654, arm507, arm627, arm658, arm418, arm121, arm343, arm256, arm495] ++
  [arm511, arm38, arm143, arm21, arm292, arm422, arm389, arm394, arm259, arm644, arm47, arm619, arm381, arm332, arm211]),
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

end Organum.Results

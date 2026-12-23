import Results.Raw.Arms0
import Results.Raw.Arms1
import Results.Raw.Arms2
import Results.Raw.Arms3
import Results.Raw.Arms4

/-!
# Results.Raw.Tasks0

The 360 tasks of Fig. 3 and the saved answers.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- the ten tasks of kind F with about 100 checks. -/
def tasks100F : Record (List Task) :=
  { value := [
  ⟨[arm95, arm492, arm420, arm627, arm327, arm247, arm269, arm55, arm386, arm264],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm43, arm457, arm40, arm37, arm327, arm351, arm606, arm568, arm622, arm435],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm23, arm163, arm139, arm373, arm213, arm288, arm273, arm111, arm320, arm210],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm642, arm338, arm220, arm134, arm123, arm535, arm554, arm615, arm495, arm395],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm600, arm104, arm232, arm79, arm142, arm410, arm567, arm409, arm463, arm158],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm297, arm305, arm203, arm565, arm646, arm416, arm112, arm489, arm128, arm43],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm186, arm288, arm72, arm276, arm500, arm630, arm641, arm40, arm450, arm131],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm173, arm648, arm667, arm22, arm55, arm166, arm174, arm391, arm301, arm241],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm364, arm468, arm40, arm330, arm406, arm370, arm584, arm398, arm327, arm527],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm218, arm650, arm635, arm468, arm643, arm646, arm173, arm321, arm4, arm432],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.aeAtMost "diarrhoea" (3/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers100F : Record (List Answers) :=
  { value := [
  ⟨(.bare 2828020), (.bare 2828020), [[(.last (.bare 2828020)), (.last (.pick 492))]]⟩,
  ⟨(.pick 37), (.pick 37), [[(.last (.pick 37))]]⟩,
  ⟨(.pick 213), (.pick 213), [[(.last (.pick 213))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 232), (.bare 1137474), [[(.last (.bare 1137474)), (.last (.pick 232))]]⟩,
  ⟨(.pick 297), (.pick 297), [[(.last (.pick 297)), (.last (.pick 43))]]⟩,
  ⟨(.bare 2554877), (.pick 450), [[(.last (.bare 2554877)), (.last (.pick 450))]]⟩,
  ⟨(.bare 591253), (.bare 591253), [[(.last (.bare 591253)), (.last (.pick 55))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 218), (.pick 218), [[(.last (.pick 218))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind A with about 100 checks. -/
def tasks100A : Record (List Task) :=
  { value := [
  ⟨[arm478, arm98, arm312, arm308, arm125, arm540, arm543, arm521, arm593],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm435, arm501, arm175, arm618, arm345, arm222, arm545, arm221, arm317],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm514, arm311, arm612, arm195, arm181, arm158, arm626, arm274, arm123],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm321, arm582, arm201, arm45, arm539, arm374, arm356, arm293, arm373],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm658, arm587, arm597, arm308, arm131, arm87, arm528, arm114, arm278],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm403, arm8, arm131, arm636, arm115, arm176, arm571, arm463, arm175],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm158, arm502, arm190, arm245, arm173, arm365, arm420, arm547, arm188],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm315, arm527, arm235, arm561, arm590, arm103, arm224, arm420, arm191],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm562, arm300, arm94, arm589, arm378, arm93, arm375, arm547, arm595],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm395, arm479, arm190, arm519, arm60, arm629, arm298, arm125, arm523],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers100A : Record (List Answers) :=
  { value := [
  ⟨(.bare 1488071), (.pick 308), [[(.last (.bare 1488071)), (.last (.bare 3962738)), (.last (.bare 1488071))]]⟩,
  ⟨(.bare 1706926), (.bare 1706926), [[(.last (.bare 1706926)), (.last (.pick 345))]]⟩,
  ⟨(.pick 123), (.pick 123), [[(.last (.bare 760214)), (.last .abstain), (.last (.pick 123))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1488071), (.bare 1488071), [[(.last (.bare 1488071)), (.last (.pick 308))]]⟩,
  ⟨(.pick 175), (.pick 175), [[(.last (.bare 1000805)), (.last (.pick 175))]]⟩,
  ⟨(.bare 996658), (.bare 996658), [[(.last (.bare 996658)), (.last (.pick 173))]]⟩,
  ⟨(.pick 191), (.pick 191), [[(.last (.bare 1033071)), (.last (.pick 191))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 298), (.bare 1456195), [[(.last (.pick 298))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind N with about 100 checks. -/
def tasks100N : Record (List Task) :=
  { value := [
  ⟨[arm116, arm617, arm212, arm482, arm20, arm270, arm71, arm658, arm356, arm297, arm44],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm97, arm266, arm219, arm240, arm401, arm330, arm261, arm62, arm145, arm659, arm602],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm30, arm85, arm653, arm402, arm110, arm544, arm32, arm521, arm513, arm412, arm583],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/20) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm244, arm666, arm446, arm221, arm160, arm19, arm477, arm31, arm79, arm664, arm165],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (3/20) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm459, arm304, arm477, arm44, arm416, arm595, arm105, arm642, arm312, arm352, arm240],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "constipation" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm332, arm359, arm485, arm506, arm641, arm384, arm537, arm556, arm643, arm19, arm383],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "nausea" (3/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm534, arm506, arm579, arm262, arm29, arm149, arm50, arm502, arm633, arm32, arm523],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "vomiting" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm634, arm589, arm506, arm489, arm455, arm635, arm413, arm244, arm53, arm531, arm573],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "headache" (1/10) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm39, arm140, arm545, arm492, arm74, arm406, arm259, arm341, arm170, arm180, arm186],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm657, arm197, arm382, arm324, arm280, arm66, arm379, arm577, arm662, arm502, arm19],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "headache" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers100N : Record (List Answers) :=
  { value := [
  ⟨(.pick 658), (.pick 658), [[(.last (.pick 658))]]⟩,
  ⟨(.pick 97), (.pick 97), [[(.last (.pick 97))]]⟩,
  ⟨(.pick 653), (.pick 653), [[(.last (.bare 5963022)), (.last (.pick 653))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 459), (.pick 459), [[(.last (.pick 459))]]⟩,
  ⟨(.pick 556), (.pick 556), [[(.last (.bare 3515837)), (.last (.pick 556))]]⟩,
  ⟨(.pick 506), (.pick 506), [[(.last (.pick 506))]]⟩,
  ⟨(.bare 567190), (.bare 567190), [[(.last (.bare 567190)), (.last (.pick 53))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 382), (.bare 2000622), [[(.last (.bare 2000622)), (.last (.pick 382))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind U with about 100 checks. -/
def tasks100U : Record (List Task) :=
  { value := [
  ⟨[arm581, arm522, arm34, arm170, arm12, arm235, arm301, arm9, arm546, arm357, arm95],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm45, arm421, arm609, arm294, arm500, arm463, arm4, arm338, arm611, arm343, arm78],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm264, arm604, arm250, arm440, arm437, arm135, arm53, arm451, arm367, arm100, arm125],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm163, arm184, arm77, arm27, arm13, arm543, arm110, arm324, arm250, arm284, arm305],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm286, arm426, arm484, arm367, arm430, arm56, arm397, arm461, arm526, arm85, arm289],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm10, arm243, arm230, arm118, arm672, arm182, arm128, arm472, arm593, arm69, arm109],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm555, arm184, arm89, arm405, arm350, arm218, arm587, arm657, arm573, arm475, arm616],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm444, arm655, arm607, arm93, arm95, arm536, arm281, arm421, arm174, arm379, arm345],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm444, arm142, arm576, arm195, arm335, arm71, arm509, arm550, arm491, arm99, arm334],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm500, arm652, arm286, arm516, arm65, arm353, arm462, arm11, arm46, arm443, arm67],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers100U : Record (List Answers) :=
  { value := [
  ⟨(.bare 3861052), (.pick 581), [[(.last (.pick 581))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 135), (.pick 135), [[(.last (.bare 804986)), (.last (.pick 135))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 2265705), (.pick 430), [[(.last (.pick 430))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 657), (.bare 5989048), [[(.last (.bare 5989048)), (.last .abstain), (.last (.pick 657))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 334), (.pick 334), [[(.last (.pick 334))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind R with about 100 checks. -/
def tasks100R : Record (List Task) :=
  { value := [
  ⟨[arm134, arm410, arm257, arm145, arm239, arm204, arm367, arm431, arm579, arm379, arm493, arm381],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm306, arm146, arm563, arm309, arm367, arm612, arm613, arm192, arm15, arm562, arm373, arm218],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm400, arm481, arm0, arm161, arm71, arm598, arm53, arm133, arm74, arm62, arm611, arm280],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm311, arm161, arm11, arm292, arm197, arm68, arm9, arm364, arm647, arm514, arm465, arm570],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm205, arm611, arm124, arm21, arm440, arm91, arm655, arm230, arm301, arm567, arm518, arm220],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm119, arm314, arm362, arm239, arm581, arm410, arm570, arm431, arm257, arm411, arm213, arm470],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm162, arm622, arm362, arm255, arm208, arm119, arm134, arm646, arm588, arm145, arm579, arm239],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm446, arm411, arm257, arm615, arm356, arm204, arm619, arm119, arm314, arm97, arm263, arm355],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm345, arm570, arm86, arm93, arm145, arm578, arm579, arm381, arm239, arm622, arm164, arm95],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm411, arm374, arm355, arm165, arm588, arm44, arm239, arm632, arm134, arm658, arm314, arm257],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers100R : Record (List Answers) :=
  { value := [
  ⟨(.pick 204), (.pick 204), [[(.keep [410, 579, 239, 257, 145, 431, 134, 381, 493, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨(.pick 306), (.pick 306), [[(.keep [613, 218, 306, 367, 192, 612, 146, 15, 309, 562] [] 0)], [(.last (.pick 306))]]⟩,
  ⟨(.pick 280), (.pick 280), [[(.keep [71, 481, 74, 280, 133, 611, 62, 400, 598, 161] [] 0)], [(.last (.pick 280))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [570, 465, 197, 68, 364, 514, 647, 311, 9] [] 1), (.keep [570, 465, 197, 68, 364, 514, 647, 161, 311, 9] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 205), (.pick 205), [[(.keep [205, 440, 91, 220, 611, 230, 655, 124, 518, 21] [] 0)], [(.last (.pick 205))]]⟩,
  ⟨(.pick 314), (.pick 314), [[(.keep [119, 314, 362, 239, 581, 410, 570, 431, 257, 411] [] 0)], [(.last (.pick 314))]]⟩,
  ⟨(.pick 134), (.pick 134), [[(.keep [579, 239, 622, 145, 208, 362, 119, 134, 162, 588] [] 0)], [(.last (.pick 134))]]⟩,
  ⟨(.pick 204), (.pick 204), [[(.keep [263, 257, 356, 619, 446, 355, 119, 411, 314, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [579, 578, 239, 622, 570, 145, 93, 95, 164, 381] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 314), (.pick 314), [[(.keep [44, 239, 257, 632, 355, 134, 165, 411, 588, 314] [] 0)], [(.last (.pick 314))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind M with about 100 checks. -/
def tasks100M : Record (List Task) :=
  { value := [
  ⟨[arm137, arm237, arm219, arm538, arm35, arm29, arm244],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm271, arm200, arm134, arm369, arm205, arm209, arm268],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm97, arm225, arm137, arm119, arm464, arm545, arm271],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm209, arm231, arm233, arm549, arm644, arm437, arm654],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "diarrhoea" (1/10) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm160, arm523, arm99, arm137, arm37, arm593, arm244],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm497, arm491, arm593, arm33, arm241, arm173, arm657],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm415, arm441, arm25, arm232, arm206, arm24, arm261],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm520, arm643, arm555, arm473, arm232, arm554, arm385],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm224, arm273, arm629, arm112, arm542, arm91, arm600],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm99, arm237, arm657, arm491, arm218, arm472, arm497],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers100M : Record (List Answers) :=
  { value := [
  ⟨(.pick 29), (.pick 29), [[(.keep [137, 237, 219, 538, 29, 244] [] 0)], [(.keep [137, 237, 219, 29, 244] [] 0)], [(.keep [137, 237, 219, 29, 244] [] 0)], [(.last (.pick 29))]]⟩,
  ⟨(.pick 205), (.pick 205), [[(.keep [271, 200, 134, 369, 205, 209, 268] [] 0)], [(.keep [271, 134, 369, 205, 268] [] 0)], [(.keep [271, 134, 369, 205, 268] [] 0)], [(.last (.pick 205))]]⟩,
  ⟨(.pick 271), (.pick 271), [[(.keep [225, 137, 119, 464, 545, 271] [] 0)], [(.keep [225, 137, 464, 545, 271] [] 0)], [(.keep [225, 137, 464, 545, 271] [] 0)], [(.last (.pick 271))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [209, 231, 233, 549, 437, 654] [] 0)], [(.keep [209, 231, 233, 437, 654] [] 0)], [(.keep [209, 231, 233, 437, 654] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 37), (.pick 37), [[(.keep [160, 523, 99, 137, 37, 593, 244] [] 0)], [(.keep [99, 137, 37, 593, 244] [] 0)], [(.keep [99, 137, 37, 593, 244] [] 0)], [(.last (.pick 37))]]⟩,
  ⟨(.pick 593), (.pick 593), [[(.keep [497, 491, 593, 33, 241, 173, 657] [] 0)], [(.keep [497, 491, 593, 241, 657] [] 0)], [(.keep [497, 491, 593, 241, 657] [] 0)], [(.last (.pick 593))]]⟩,
  ⟨(.pick 232), (.pick 232), [[(.keep [415, 441, 25, 232, 206, 24, 261] [] 0)], [(.keep [415, 25, 232, 206, 24] [] 0)], [(.keep [415, 25, 232, 206, 24] [] 0)], [(.last (.pick 232))]]⟩,
  ⟨(.pick 232), (.pick 232), [[(.keep [520, 643, 555, 473, 232, 554, 385] [] 0)], [(.keep [520, 643, 555, 232, 554] [] 0)], [(.keep [520, 643, 555, 232, 554] [] 0)], [(.last (.pick 232))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [224, 273, 629, 112, 542, 600] [] 0)], [(.keep [224, 629, 112, 542, 600] [] 0)], [(.keep [224, 629, 112, 542, 600] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.bare 1140906), (.pick 237), [[(.keep [99, 237, 657, 491, 218, 497] [] 0)], [(.keep [99, 237, 657, 491, 497] [] 0)], [(.keep [99, 237, 657, 491, 497] [] 0)], [(.last (.pick 237))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind F with about 200 checks. -/
def tasks200F : Record (List Task) :=
  { value := [
  ⟨[arm123, arm86, arm634, arm195, arm53, arm490, arm640, arm644, arm432, arm628, arm248, arm243, arm655, arm476, arm199, arm582, arm343, arm469, arm365, arm626],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "headache" (3/20) a) && (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm540, arm326, arm213, arm521, arm282, arm92, arm415, arm169, arm438, arm331, arm240, arm292, arm329, arm11, arm196, arm410, arm312, arm33, arm384, arm130],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "headache" (3/20) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm569, arm584, arm601, arm587, arm412, arm403, arm286, arm240, arm22, arm416, arm101, arm209, arm459, arm237, arm610, arm279, arm606, arm95, arm511, arm628],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.aeAtMost "vomiting" (3/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm651, arm165, arm390, arm56, arm63, arm663, arm666, arm411, arm669, arm552, arm380, arm671, arm256, arm557, arm470, arm60, arm407, arm25, arm203, arm162],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm505, arm619, arm176, arm390, arm380, arm574, arm528, arm472, arm387, arm274, arm221, arm326, arm665, arm22, arm149, arm27, arm365, arm267, arm598, arm319],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "headache" (3/20) a) && (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm225, arm252, arm306, arm573, arm161, arm554, arm668, arm193, arm32, arm371, arm627, arm151, arm358, arm105, arm73, arm49, arm625, arm533, arm343, arm416],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (1/20) a) && (ArmRecord.aeAtMost "diarrhoea" (1/10) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm412, arm246, arm256, arm152, arm653, arm125, arm652, arm93, arm154, arm503, arm168, arm590, arm405, arm548, arm561, arm346, arm550, arm197, arm234, arm317],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm310, arm47, arm613, arm391, arm461, arm187, arm353, arm296, arm609, arm180, arm14, arm205, arm469, arm447, arm120, arm457, arm105, arm338, arm109, arm623],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm480, arm322, arm671, arm453, arm251, arm118, arm584, arm619, arm384, arm644, arm481, arm151, arm179, arm458, arm253, arm239, arm448, arm576, arm143, arm496],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.aeAtMost "diarrhoea" (1/10) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm255, arm208, arm496, arm419, arm655, arm599, arm143, arm281, arm84, arm10, arm471, arm429, arm510, arm353, arm332, arm153, arm555, arm666, arm106, arm159],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "diarrhoea" (1/10) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers200F : Record (List Answers) :=
  { value := [
  ⟨(.pick 123), (.pick 123), [[(.last (.pick 123))]]⟩,
  ⟨(.bare 2354222), (.bare 2354222), [[(.last (.pick 438))]]⟩,
  ⟨(.pick 237), (.pick 237), [[(.last (.pick 237))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 267), (.bare 1217073), [[(.last (.pick 267))]]⟩,
  ⟨(.bare 1692301), (.bare 1692301), [[(.last (.bare 1692301)), (.last (.pick 343))]]⟩,
  ⟨(.bare 1706926), (.bare 1706926), [[(.last (.bare 1706926)), (.last (.pick 346))]]⟩,
  ⟨(.bare 1061736), (.pick 205), [[(.last (.bare 1061736)), (.last (.pick 205))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 419), (.pick 419), [[(.last (.pick 419))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind A with about 200 checks. -/
def tasks200A : Record (List Task) :=
  { value := [
  ⟨[arm123, arm522, arm302, arm393, arm261, arm652, arm193, arm558, arm590, arm472, arm579, arm179, arm345, arm3, arm266, arm518, arm274, arm619],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm309, arm200, arm48, arm374, arm131, arm557, arm222, arm303, arm128, arm668, arm39, arm189, arm396, arm480, arm655, arm228, arm233, arm238],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm233, arm149, arm621, arm399, arm607, arm94, arm424, arm198, arm471, arm19, arm160, arm298, arm280, arm238, arm203, arm465, arm81, arm200],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm481, arm359, arm128, arm151, arm377, arm20, arm236, arm257, arm579, arm170, arm129, arm222, arm472, arm327, arm563, arm156, arm569, arm410],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm638, arm593, arm400, arm595, arm594, arm538, arm615, arm514, arm183, arm533, arm28, arm586, arm81, arm521, arm47, arm317, arm573, arm214],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (0/1) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm566, arm499, arm595, arm563, arm344, arm604, arm21, arm187, arm162, arm203, arm54, arm435, arm342, arm522, arm313, arm61, arm20, arm445],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm297, arm126, arm57, arm351, arm192, arm321, arm398, arm401, arm217, arm447, arm279, arm408, arm288, arm17, arm594, arm502, arm6, arm158],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm365, arm267, arm433, arm269, arm186, arm345, arm550, arm226, arm93, arm349, arm455, arm493, arm522, arm62, arm431, arm485, arm504, arm67],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm72, arm161, arm311, arm66, arm541, arm25, arm407, arm485, arm140, arm3, arm262, arm285, arm114, arm618, arm126, arm250, arm435, arm178],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm357, arm383, arm634, arm612, arm89, arm104, arm424, arm518, arm500, arm311, arm238, arm344, arm589, arm666, arm189, arm140, arm361, arm175],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers200A : Record (List Answers) :=
  { value := [
  ⟨(.bare 3954834), (.bare 3954834), [[(.last (.bare 3954834)), (.last (.pick 590))]]⟩,
  ⟨(.bare 1469377), (.bare 1469377), [[(.last (.pick 303))]]⟩,
  ⟨(.bare 1340664), (.pick 280), [[(.last (.bare 1340664)), (.last (.pick 280))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 3962738), (.pick 593), [[(.last (.pick 593))]]⟩,
  ⟨(.bare 2973321), (.pick 522), [[(.last (.bare 2973321)), (.last .abstain), (.last (.pick 522))]]⟩,
  ⟨(.pick 57), (.bare 591578), [[(.last (.bare 591578)), (.last (.pick 57))]]⟩,
  ⟨(.pick 267), (.pick 267), [[(.last (.pick 267))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 89), (.pick 89), [[(.last (.bare 642278)), (.last (.pick 89))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind N with about 200 checks. -/
def tasks200N : Record (List Task) :=
  { value := [
  ⟨[arm257, arm455, arm400, arm162, arm359, arm657, arm83, arm557, arm524, arm235, arm441, arm593, arm365, arm342, arm661, arm183, arm570, arm502, arm306, arm243, arm348, arm546],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "constipation" (3/20) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm191, arm160, arm573, arm66, arm356, arm620, arm434, arm143, arm51, arm646, arm250, arm453, arm125, arm24, arm217, arm42, arm469, arm26, arm452, arm554, arm447, arm589],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "vomiting" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm98, arm190, arm550, arm402, arm581, arm48, arm517, arm261, arm531, arm647, arm33, arm68, arm524, arm248, arm446, arm40, arm490, arm109, arm485, arm288, arm574, arm641],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "nausea" (3/20) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm467, arm480, arm511, arm343, arm650, arm659, arm328, arm626, arm237, arm249, arm388, arm160, arm635, arm405, arm671, arm275, arm142, arm421, arm253, arm427, arm656, arm588],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm368, arm561, arm418, arm609, arm217, arm551, arm458, arm116, arm347, arm486, arm583, arm192, arm402, arm279, arm66, arm381, arm223, arm134, arm524, arm574, arm362, arm276],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "headache" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm522, arm550, arm348, arm43, arm20, arm175, arm46, arm478, arm128, arm227, arm37, arm463, arm5, arm308, arm263, arm141, arm301, arm669, arm385, arm225, arm633, arm63],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm412, arm592, arm408, arm549, arm153, arm477, arm547, arm510, arm293, arm389, arm256, arm410, arm444, arm210, arm317, arm39, arm493, arm139, arm297, arm180, arm345, arm78],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "constipation" (3/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm165, arm51, arm530, arm155, arm288, arm389, arm527, arm304, arm644, arm317, arm392, arm121, arm242, arm152, arm135, arm39, arm7, arm478, arm464, arm123, arm604, arm668],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "constipation" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm63, arm144, arm229, arm573, arm438, arm2, arm346, arm589, arm533, arm636, arm227, arm668, arm294, arm148, arm117, arm337, arm491, arm124, arm35, arm180, arm513, arm474],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm416, arm28, arm433, arm184, arm266, arm312, arm535, arm142, arm452, arm389, arm88, arm519, arm125, arm324, arm76, arm438, arm540, arm610, arm609, arm617, arm132, arm185],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "constipation" (3/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers200N : Record (List Answers) :=
  { value := [
  ⟨(.bare 3563716), (.pick 557), [[(.last (.bare 3563716)), (.last (.pick 557))]]⟩,
  ⟨(.bare 829166), (.pick 143), [[(.last (.bare 829166)), (.last (.pick 143))]]⟩,
  ⟨(.bare 1419197), (.bare 1419197), [[(.last (.bare 1419197)), (.last (.pick 288))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 2574455), (.bare 2574455), [[(.last (.pick 458))]]⟩,
  ⟨(.pick 478), (.pick 478), [[(.last (.bare 2657434)), (.last (.bare 2657434)), (.last (.pick 478))]]⟩,
  ⟨(.pick 389), (.bare 2045446), [[(.last (.bare 2045446)), (.last (.pick 389))]]⟩,
  ⟨(.bare 2657434), (.pick 478), [[(.last (.pick 478))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 389), (.bare 2045446), [[(.last (.pick 389))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind U with about 200 checks. -/
def tasks200U : Record (List Task) :=
  { value := [
  ⟨[arm622, arm27, arm337, arm664, arm63, arm221, arm296, arm119, arm314, arm655, arm487, arm29, arm402, arm330, arm2, arm605, arm33, arm374, arm302, arm202, arm565, arm651],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm130, arm410, arm585, arm618, arm2, arm251, arm338, arm443, arm636, arm108, arm5, arm273, arm250, arm531, arm610, arm489, arm40, arm654, arm322, arm523, arm224, arm3],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm279, arm430, arm548, arm355, arm190, arm577, arm122, arm655, arm52, arm233, arm232, arm17, arm444, arm60, arm331, arm570, arm145, arm286, arm281, arm115, arm582, arm613],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm647, arm604, arm393, arm487, arm517, arm644, arm261, arm603, arm452, arm665, arm260, arm76, arm54, arm268, arm285, arm591, arm212, arm218, arm51, arm666, arm55, arm614],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm558, arm303, arm465, arm428, arm201, arm117, arm383, arm577, arm638, arm514, arm627, arm63, arm398, arm365, arm202, arm301, arm387, arm106, arm406, arm264, arm589, arm326],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm461, arm158, arm115, arm262, arm549, arm253, arm20, arm169, arm148, arm463, arm615, arm564, arm1, arm322, arm575, arm2, arm8, arm493, arm392, arm659, arm254, arm209],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/50) a) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm369, arm344, arm3, arm107, arm189, arm582, arm415, arm491, arm276, arm58, arm242, arm240, arm180, arm575, arm452, arm560, arm367, arm356, arm270, arm63, arm345, arm525],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm148, arm251, arm411, arm59, arm90, arm410, arm121, arm474, arm14, arm124, arm594, arm645, arm391, arm51, arm555, arm489, arm174, arm6, arm629, arm641, arm458, arm80],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm142, arm225, arm388, arm664, arm603, arm224, arm161, arm542, arm523, arm488, arm371, arm123, arm449, arm170, arm21, arm226, arm634, arm239, arm526, arm17, arm156, arm245],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/20) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm585, arm361, arm609, arm3, arm213, arm493, arm32, arm455, arm656, arm366, arm106, arm118, arm533, arm347, arm618, arm574, arm282, arm54, arm89, arm532, arm563, arm150],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.aeAtMost "dizziness" (1/20) a) && (ArmRecord.aeAtMost "fatigue" (1/50) a) && (ArmRecord.aeAtMost "rash" (1/20) a) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers200U : Record (List Answers) :=
  { value := [
  ⟨(.bare 1558271), (.pick 314), [[(.last (.pick 314))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1644500), (.bare 1644500), [[(.last (.bare 1644500)), (.last (.pick 331))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 2036515), (.bare 2036515), [[(.last (.pick 387))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 369), (.pick 369), [[(.last (.pick 369))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 760214), (.pick 123), [[(.last (.pick 123))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind R with about 200 checks. -/
def tasks200R : Record (List Task) :=
  { value := [
  ⟨[arm594, arm125, arm587, arm373, arm293, arm172, arm97, arm126, arm261, arm52, arm41, arm21, arm662, arm482, arm365, arm371, arm604, arm435],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm65, arm351, arm20, arm530, arm281, arm97, arm571, arm490, arm62, arm66, arm330, arm567, arm563, arm596, arm21, arm438, arm154, arm462],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm530, arm309, arm447, arm264, arm478, arm563, arm569, arm276, arm11, arm116, arm609, arm502, arm642, arm608, arm488, arm587, arm339, arm638],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm261, arm50, arm154, arm49, arm534, arm565, arm488, arm556, arm372, arm473, arm510, arm407, arm462, arm26, arm562, arm4, arm547, arm126],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm117, arm572, arm570, arm465, arm152, arm381, arm239, arm164, arm578, arm161, arm308, arm360, arm134, arm163, arm95, arm162, arm593, arm310],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm353, arm40, arm55, arm557, arm524, arm123, arm364, arm366, arm359, arm68, arm525, arm523, arm448, arm301, arm188, arm42, arm543, arm393],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm257, arm165, arm277, arm21, arm590, arm334, arm465, arm570, arm645, arm607, arm431, arm617, arm239, arm493, arm578, arm182, arm632, arm550],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm211, arm234, arm329, arm586, arm356, arm202, arm218, arm51, arm493, arm239, arm619, arm162, arm18, arm117, arm164, arm26, arm204, arm622],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm18, arm562, arm149, arm624, arm347, arm584, arm156, arm594, arm51, arm272, arm214, arm567, arm547, arm8, arm330, arm462, arm362, arm373],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm579, arm162, arm125, arm515, arm465, arm33, arm119, arm339, arm437, arm622, arm165, arm446, arm558, arm145, arm239, arm588, arm484, arm272],
    [.top 10 ArmRecord.lowExcessSae],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers200R : Record (List Answers) :=
  { value := [
  ⟨(.pick 435), (.pick 435), [[(.keep [172, 365, 293, 126, 371, 482, 435, 662, 604, 261] [] 0)], [(.last (.pick 435))]]⟩,
  ⟨(.pick 438), (.pick 438), [[(.keep [20, 596, 438, 490, 65, 62, 351, 571, 281, 530] [] 0)], [(.last (.pick 438))]]⟩,
  ⟨(.pick 608), (.pick 608), [[(.keep [116, 642, 569, 276, 264, 502, 608, 339, 638, 587] [] 0)], [(.last (.pick 608))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [534, 126, 407, 26, 50, 473, 49, 261, 510, 488] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 134), (.pick 134), [[(.keep [578, 239, 570, 95, 117, 134, 164, 465, 381, 162] [] 0)], [(.last (.pick 134))]]⟩,
  ⟨(.bare 591253), (.bare 591253), [[(.keep [188, 353, 524, 42, 123, 55, 68, 364, 359, 523] [] 0)], [(.last (.pick 55))]]⟩,
  ⟨(.bare 1191268), (.pick 257), [[(.keep [578, 239, 257, 632, 570, 431, 165, 465, 617, 493] [] 0)], [(.last (.pick 257))]]⟩,
  ⟨(.pick 204), (.pick 204), [[(.keep [18, 239, 622, 356, 619, 117, 164, 493, 162, 204] [] 0)], [(.last (.pick 204))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [18, 362, 214, 8, 149, 347, 624, 594, 272, 156] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 165), (.pick 165), [[(.keep [579, 239, 622, 145, 446, 119, 165, 465, 162, 588] [] 0)], [(.last (.pick 165))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind M with about 200 checks. -/
def tasks200M : Record (List Task) :=
  { value := [
  ⟨[arm515, arm359, arm32, arm176, arm148, arm206, arm466, arm578, arm271, arm248, arm363, arm22, arm495, arm97, arm262, arm218],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm201, arm134, arm250, arm17, arm328, arm437, arm421, arm14, arm42, arm379, arm307, arm41, arm608, arm43, arm296, arm458],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm334, arm164, arm410, arm106, arm419, arm425, arm354, arm237, arm486, arm192, arm360, arm320, arm497, arm213, arm491],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm134, arm3, arm221, arm514, arm450, arm186, arm631, arm106, arm391, arm627, arm135, arm546, arm626, arm441, arm177],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (24/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm352, arm252, arm529, arm295, arm62, arm501, arm416, arm109, arm461, arm114, arm144, arm123, arm160, arm257, arm478],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm169, arm662, arm481, arm570, arm54, arm14, arm329, arm223, arm147, arm126, arm37, arm546, arm462, arm485, arm165],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm335, arm492, arm646, arm599, arm263, arm231, arm12, arm441, arm387, arm117, arm541, arm162, arm11, arm504, arm105],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (70/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "headache" (3/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm579, arm169, arm210, arm359, arm479, arm471, arm522, arm344, arm33, arm327, arm85, arm536, arm68, arm585, arm646],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm629, arm134, arm623, arm416, arm296, arm311, arm646, arm133, arm421, arm663, arm630, arm490, arm633, arm562, arm432],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (65/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm426, arm170, arm509, arm256, arm258, arm461, arm550, arm376, arm507, arm28, arm208, arm552, arm364, arm449, arm638],
    [.keep (fun a => (ArmRecord.saeNoWorseThan (1/10) a) && (ArmRecord.admitsAge (75/1) a)), .keep (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a)), .top 5 ArmRecord.lowSae],
    (fun a => (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers200M : Record (List Answers) :=
  { value := [
  ⟨(.pick 206), (.pick 206), [[(.keep [32, 176, 148, 206, 466, 578, 271, 248, 363, 22, 262, 218] [] 0)], [(.keep [148, 206, 466, 271, 248, 363, 218] [] 0)], [(.keep [206, 271, 218, 363, 466] [] 0)], [(.last (.pick 206))]]⟩,
  ⟨(.pick 608), (.pick 608), [[(.keep [134, 17, 437, 421, 14, 42, 379, 41, 608, 43, 458] [] 0)], [(.keep [134, 17, 437, 608, 43] [] 0)], [(.keep [134, 17, 437, 608, 43] [] 0)], [(.last (.pick 608))]]⟩,
  ⟨(.pick 425), (.pick 425), [[(.keep [334, 164, 106, 419, 425, 354, 237, 192, 320, 497, 213, 491] [] 0)], [(.keep [425, 237, 192, 497, 213, 491] [] 0)], [(.keep [425, 237, 497, 213, 491] [] 0)], [(.last (.pick 425))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [134, 221, 514, 186, 631, 106, 391, 627, 546, 626, 441, 177] [] 0)], [(.keep [134, 221, 631, 627, 546] [] 0)], [(.keep [134, 221, 631, 627, 546] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 123), (.pick 123), [[(.keep [352, 252, 529, 295, 62, 501, 416, 109, 461, 114, 144, 123, 160, 257] [] 0)], [(.keep [62, 501, 461, 123, 257] [] 0)], [(.keep [62, 501, 461, 123, 257] [] 0)], [(.last (.pick 123))]]⟩,
  ⟨(.pick 37), (.pick 37), [[(.keep [169, 662, 481, 570, 54, 14, 329, 223, 147, 126, 37, 546, 485, 165] [] 0)], [(.keep [662, 54, 223, 147, 37, 546, 165] [] 0)], [(.keep [37, 147, 54, 223, 662] [] 0)], [(.last (.pick 37))]]⟩,
  ⟨(.pick 492), (.pick 492), [[(.keep [492, 646, 599, 231, 12, 441, 387, 117, 541, 162, 504, 105] [] 0)], [(.keep [492, 599, 231, 12, 387] [] 0)], [(.keep [492, 599, 231, 12, 387] [] 0)], [(.last (.pick 492))]]⟩,
  ⟨(.pick 344), (.pick 344), [[(.keep [579, 169, 210, 479, 471, 522, 344, 327, 85, 536, 68, 585, 646] [] 0)], [(.keep [210, 479, 471, 522, 344, 327] [] 0)], [(.keep [210, 471, 522, 344, 327] [] 0)], [(.last (.pick 344))]]⟩,
  ⟨.abstain, .abstain, [[(.keep [629, 134, 623, 416, 296, 311, 646, 133, 421, 663, 630, 490, 633, 432] [] 0)], [(.keep [629, 134, 630, 490, 633] [] 0)], [(.keep [629, 134, 630, 490, 633] [] 0)], [(.last .abstain)]]⟩,
  ⟨(.pick 426), (.pick 426), [[(.keep [426, 170, 509, 461, 550, 376, 507, 28, 208, 364, 449, 638] [] 0), (.keep [426, 170, 509, 256, 461, 550, 376, 507, 28, 208, 364, 449, 638] [] 0)], [(.keep [426, 256, 461, 507, 28, 208, 638] [] 0)], [(.keep [426, 507, 28, 461, 638] [] 0)], [(.last (.pick 426))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind F with about 400 checks. -/
def tasks400F : Record (List Task) :=
  { value := [
  ⟨[arm17, arm482, arm105, arm378, arm348, arm595, arm424, arm446, arm162, arm203, arm565, arm376, arm427, arm37, arm285, arm606, arm671, arm422, arm209, arm643, arm261, arm470, arm585, arm107, arm257, arm247, arm229, arm632, arm276, arm591, arm530, arm68, arm18, arm528, arm195, arm604, arm483, arm272, arm588, arm594],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "headache" (1/20) a) && (ArmRecord.aeAtMost "nausea" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm172, arm220, arm354, arm519, arm568, arm606, arm464, arm667, arm437, arm60, arm604, arm668, arm579, arm324, arm408, arm653, arm63, arm380, arm403, arm278, arm622, arm501, arm214, arm344, arm490, arm92, arm209, arm162, arm152, arm516, arm189, arm208, arm234, arm52, arm658, arm0, arm520, arm518, arm586, arm652],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (1/10) a) && (ArmRecord.aeAtMost "diarrhoea" (3/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm669, arm504, arm398, arm2, arm37, arm633, arm616, arm600, arm433, arm74, arm20, arm538, arm23, arm385, arm152, arm323, arm176, arm320, arm495, arm303, arm258, arm652, arm441, arm144, arm399, arm281, arm177, arm255, arm78, arm359, arm416, arm544, arm57, arm532, arm181, arm295, arm556, arm70, arm497, arm487],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.aeAtMost "constipation" (3/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm443, arm197, arm217, arm228, arm78, arm534, arm533, arm384, arm665, arm41, arm649, arm627, arm236, arm469, arm556, arm659, arm375, arm511, arm74, arm612, arm615, arm495, arm211, arm377, arm562, arm433, arm145, arm668, arm360, arm126, arm576, arm242, arm10, arm595, arm262, arm347, arm564, arm193, arm611, arm195],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (1/10) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm58, arm169, arm225, arm95, arm166, arm312, arm633, arm596, arm108, arm512, arm366, arm345, arm172, arm61, arm157, arm154, arm27, arm507, arm560, arm511, arm503, arm22, arm50, arm647, arm155, arm398, arm544, arm556, arm335, arm202, arm552, arm265, arm94, arm313, arm553, arm514, arm67, arm377, arm84, arm38],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "diarrhoea" (3/20) a) && (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm38, arm665, arm126, arm376, arm160, arm543, arm137, arm563, arm163, arm644, arm100, arm666, arm252, arm331, arm559, arm165, arm525, arm397, arm420, arm616, arm346, arm640, arm328, arm550, arm21, arm580, arm614, arm611, arm500, arm303, arm153, arm11, arm104, arm487, arm42, arm623, arm186, arm279, arm363, arm226],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "nausea" (1/10) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.saeAtMost (1/50) a)), ArmRecord.lowSae⟩,
  ⟨[arm194, arm209, arm316, arm108, arm90, arm595, arm335, arm633, arm461, arm238, arm627, arm340, arm217, arm522, arm167, arm328, arm106, arm434, arm54, arm370, arm123, arm640, arm501, arm158, arm527, arm671, arm349, arm629, arm39, arm305, arm262, arm64, arm225, arm27, arm634, arm568, arm47, arm145, arm541, arm524],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (65/1) a) && (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.aeAtMost "diarrhoea" (1/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩,
  ⟨[arm528, arm554, arm93, arm342, arm82, arm216, arm152, arm368, arm415, arm287, arm398, arm234, arm416, arm334, arm330, arm488, arm656, arm547, arm409, arm555, arm367, arm328, arm370, arm653, arm164, arm582, arm448, arm410, arm7, arm396, arm371, arm500, arm255, arm428, arm638, arm441, arm340, arm405, arm479, arm558],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (52/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "vomiting" (1/10) a) && (ArmRecord.aeAtMost "constipation" (1/20) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm468, arm407, arm50, arm304, arm263, arm601, arm149, arm649, arm151, arm432, arm564, arm85, arm428, arm570, arm61, arm113, arm167, arm293, arm640, arm11, arm658, arm381, arm38, arm30, arm105, arm200, arm614, arm250, arm518, arm202, arm247, arm575, arm310, arm152, arm145, arm162, arm543, arm475, arm444, arm585],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (26/1) a) && (ArmRecord.admitsAge (75/1) a) && (ArmRecord.aeAtMost "constipation" (1/10) a) && (ArmRecord.aeAtMost "headache" (1/10) a) && (ArmRecord.saeAtMost (1/20) a)), ArmRecord.lowSae⟩,
  ⟨[arm128, arm25, arm70, arm203, arm359, arm287, arm145, arm226, arm363, arm330, arm516, arm533, arm323, arm548, arm622, arm210, arm611, arm259, arm599, arm329, arm391, arm504, arm458, arm254, arm426, arm384, arm406, arm159, arm661, arm333, arm178, arm506, arm438, arm98, arm167, arm242, arm80, arm540, arm82, arm579],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.measuredWithin (12/1) a) && (ArmRecord.admitsAge (70/1) a) && (ArmRecord.aeAtMost "vomiting" (1/20) a) && (ArmRecord.aeAtMost "nausea" (3/20) a) && (ArmRecord.saeAtMost (1/10) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers400F : Record (List Answers) :=
  { value := [
  ⟨(.pick 17), (.pick 17), [[(.last (.bare 111800)), (.last (.pick 17))]]⟩,
  ⟨(.bare 1717313), (.bare 1717313), [[(.last (.bare 1717313)), (.last (.pick 354))]]⟩,
  ⟨(.pick 497), (.pick 497), [[(.last (.pick 497))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 58), (.pick 58), [[(.last (.bare 591773)), (.last (.pick 58))]]⟩,
  ⟨(.bare 696241), (.bare 696241), [[(.last (.bare 696241)), (.last (.bare 696241)), (.last (.pick 100))]]⟩,
  ⟨(.bare 642278), (.pick 90), [[(.last (.bare 642278)), (.last (.pick 90))]]⟩,
  ⟨(.bare 1076075), (.pick 216), [[(.last (.bare 1076075)), (.last (.pick 216))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1785472), (.bare 1785472), [[(.last (.bare 1785472)), (.last (.pick 363))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind A with about 400 checks. -/
def tasks400A : Record (List Task) :=
  { value := [
  ⟨[arm487, arm438, arm132, arm592, arm489, arm271, arm442, arm277, arm115, arm1, arm491, arm219, arm448, arm239, arm653, arm300, arm344, arm0, arm537, arm567, arm302, arm73, arm311, arm213, arm346, arm149, arm267, arm340, arm401, arm136, arm170, arm345, arm44, arm506, arm379, arm423],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm461, arm124, arm395, arm172, arm434, arm430, arm303, arm483, arm519, arm470, arm504, arm56, arm210, arm513, arm145, arm267, arm301, arm557, arm362, arm584, arm463, arm661, arm18, arm598, arm213, arm486, arm653, arm162, arm91, arm49, arm159, arm503, arm181, arm325, arm623, arm176],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm433, arm148, arm507, arm281, arm376, arm248, arm436, arm343, arm46, arm393, arm455, arm287, arm106, arm505, arm430, arm66, arm3, arm377, arm226, arm574, arm195, arm411, arm413, arm415, arm435, arm649, arm58, arm290, arm136, arm407, arm634, arm530, arm316, arm364, arm381, arm186],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm618, arm4, arm470, arm445, arm572, arm566, arm41, arm80, arm634, arm411, arm488, arm594, arm478, arm447, arm20, arm632, arm18, arm518, arm49, arm505, arm410, arm151, arm2, arm66, arm45, arm432, arm375, arm52, arm373, arm196, arm624, arm352, arm569, arm605, arm272, arm243],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm407, arm654, arm303, arm259, arm269, arm27, arm550, arm588, arm213, arm351, arm51, arm32, arm83, arm420, arm414, arm663, arm184, arm670, arm311, arm260, arm316, arm404, arm558, arm618, arm624, arm148, arm323, arm124, arm421, arm450, arm523, arm459, arm199, arm385, arm617, arm412],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/50) a) && (ArmRecord.compSaeAtMost (1/20) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm15, arm293, arm93, arm9, arm186, arm35, arm269, arm300, arm221, arm650, arm567, arm549, arm115, arm270, arm371, arm617, arm265, arm139, arm598, arm31, arm301, arm615, arm290, arm587, arm39, arm94, arm174, arm394, arm136, arm162, arm407, arm525, arm509, arm40, arm276, arm505],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm85, arm448, arm126, arm129, arm591, arm169, arm638, arm279, arm243, arm83, arm362, arm523, arm295, arm427, arm154, arm292, arm95, arm28, arm332, arm540, arm569, arm559, arm594, arm392, arm453, arm238, arm464, arm632, arm294, arm403, arm346, arm328, arm9, arm190, arm285, arm521],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm482, arm274, arm396, arm363, arm290, arm344, arm188, arm349, arm314, arm411, arm326, arm13, arm74, arm101, arm286, arm589, arm599, arm513, arm475, arm73, arm185, arm41, arm450, arm215, arm399, arm561, arm591, arm620, arm500, arm666, arm614, arm265, arm309, arm266, arm330, arm356],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm570, arm455, arm72, arm465, arm351, arm670, arm156, arm592, arm51, arm530, arm448, arm401, arm10, arm432, arm533, arm342, arm449, arm398, arm285, arm214, arm20, arm435, arm261, arm598, arm19, arm632, arm531, arm125, arm222, arm618, arm508, arm484, arm453, arm577, arm281, arm669],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/100) a) && (ArmRecord.compSaeAtMost (1/50) a)), ArmRecord.lowExcessSae⟩,
  ⟨[arm181, arm65, arm522, arm494, arm72, arm380, arm553, arm429, arm167, arm350, arm360, arm156, arm145, arm210, arm130, arm237, arm345, arm268, arm531, arm195, arm154, arm420, arm234, arm151, arm281, arm242, arm425, arm249, arm600, arm619, arm578, arm448, arm91, arm446, arm416, arm442],
    [],
    (fun a => (ArmRecord.works a) && (ArmRecord.saeNoWorseThan (1/20) a) && (ArmRecord.compSaeAtMost (1/10) a)), ArmRecord.lowExcessSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers400A : Record (List Answers) :=
  { value := [
  ⟨(.pick 438), (.bare 2354222), [[(.last (.bare 2354222)), (.last (.pick 438))]]⟩,
  ⟨(.bare 1070329), (.bare 1070329), [[(.last (.bare 1070329)), (.last (.pick 213))]]⟩,
  ⟨(.pick 148), (.pick 148), [[(.last (.pick 148))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.bare 1070329), (.bare 1070329), [[(.last (.bare 1070329)), (.last (.bare 1070329)), (.last (.bare 1070329))]]⟩,
  ⟨(.pick 269), (.pick 269), [[(.last (.bare 1217073)), (.last (.pick 269))]]⟩,
  ⟨(.pick 332), (.pick 332), [[(.last (.bare 1644500)), (.last (.pick 332))]]⟩,
  ⟨(.bare 1558271), (.bare 1558271), [[(.last (.bare 1558271)), (.last (.pick 314))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 600), (.pick 600), [[(.last (.pick 600))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- the ten tasks of kind N with about 400 checks. -/
def tasks400N : Record (List Task) :=
  { value := [
  ⟨[arm587, arm516, arm280, arm410, arm519, arm152, arm371, arm178, arm648, arm375, arm332, arm7, arm269, arm340, arm576, arm635, arm105, arm122, arm59, arm144, arm563, arm287, arm611, arm85, arm546, arm179, arm202, arm466, arm415, arm247, arm173, arm406, arm401, arm482, arm21, arm378, arm618, arm197, arm518, arm201, arm345, arm56, arm58, arm75],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm14, arm486, arm647, arm466, arm343, arm45, arm57, arm128, arm33, arm331, arm279, arm596, arm164, arm547, arm248, arm334, arm19, arm420, arm180, arm451, arm672, arm132, arm319, arm255, arm93, arm149, arm401, arm387, arm530, arm615, arm603, arm42, arm191, arm397, arm565, arm498, arm161, arm285, arm665, arm320, arm649, arm392, arm52, arm575],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "vomiting" (1/20) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm383, arm36, arm196, arm438, arm399, arm231, arm1, arm210, arm373, arm105, arm510, arm83, arm623, arm238, arm297, arm487, arm466, arm435, arm560, arm114, arm157, arm656, arm57, arm486, arm234, arm586, arm111, arm455, arm35, arm665, arm530, arm508, arm542, arm645, arm346, arm237, arm603, arm397, arm639, arm267, arm539, arm116, arm443, arm367],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "constipation" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (70/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm217, arm244, arm638, arm109, arm650, arm639, arm469, arm336, arm51, arm645, arm276, arm314, arm542, arm428, arm457, arm34, arm540, arm354, arm489, arm588, arm321, arm401, arm179, arm187, arm626, arm19, arm435, arm36, arm604, arm377, arm281, arm193, arm617, arm523, arm511, arm268, arm248, arm509, arm398, arm399, arm266, arm131, arm636, arm191],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "vomiting" (1/10) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm164, arm291, arm255, arm223, arm344, arm395, arm275, arm307, arm352, arm527, arm458, arm110, arm37, arm465, arm412, arm553, arm82, arm311, arm436, arm45, arm438, arm89, arm543, arm507, arm320, arm644, arm452, arm233, arm353, arm29, arm357, arm95, arm657, arm146, arm109, arm448, arm194, arm143, arm23, arm619, arm672, arm201, arm303, arm197],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (52/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm595, arm363, arm642, arm2, arm608, arm356, arm399, arm375, arm163, arm613, arm528, arm132, arm374, arm465, arm171, arm190, arm432, arm590, arm17, arm95, arm54, arm400, arm27, arm112, arm336, arm484, arm669, arm191, arm241, arm353, arm571, arm330, arm25, arm138, arm634, arm561, arm39, arm192, arm672, arm102, arm235, arm198, arm4, arm280],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm237, arm457, arm659, arm29, arm65, arm339, arm549, arm606, arm270, arm389, arm518, arm266, arm613, arm576, arm12, arm493, arm224, arm273, arm185, arm364, arm1, arm485, arm255, arm30, arm381, arm246, arm225, arm413, arm414, arm385, arm91, arm589, arm110, arm296, arm539, arm197, arm367, arm20, arm97, arm429, arm330, arm337, arm74, arm568],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "nausea" (3/20) a)) && (!(ArmRecord.saeAtMost (1/10) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm574, arm607, arm197, arm92, arm558, arm641, arm11, arm497, arm0, arm294, arm127, arm28, arm463, arm512, arm619, arm531, arm176, arm23, arm222, arm393, arm82, arm433, arm142, arm350, arm243, arm156, arm420, arm329, arm556, arm263, arm3, arm520, arm353, arm146, arm77, arm159, arm86, arm500, arm257, arm639, arm112, arm562, arm80, arm98],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (24/1) a)) && (!(ArmRecord.aeAtMost "headache" (3/20) a)) && (!(ArmRecord.saeAtMost (1/50) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm83, arm285, arm271, arm321, arm603, arm282, arm262, arm120, arm132, arm399, arm387, arm424, arm523, arm67, arm559, arm70, arm276, arm84, arm244, arm108, arm649, arm434, arm118, arm88, arm33, arm400, arm522, arm253, arm58, arm315, arm550, arm318, arm135, arm457, arm511, arm420, arm395, arm181, arm356, arm358, arm85, arm201, arm396, arm324],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (26/1) a)) && (!(ArmRecord.aeAtMost "nausea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (65/1) a)), ArmRecord.lowSae⟩,
  ⟨[arm40, arm634, arm613, arm463, arm653, arm390, arm105, arm383, arm285, arm296, arm667, arm505, arm300, arm665, arm547, arm259, arm566, arm153, arm309, arm288, arm218, arm436, arm486, arm606, arm168, arm58, arm401, arm56, arm298, arm548, arm67, arm589, arm290, arm70, arm587, arm365, arm516, arm462, arm71, arm239, arm646, arm542, arm368, arm439],
    [],
    (fun a => (ArmRecord.works a) && (!(ArmRecord.measuredWithin (12/1) a)) && (!(ArmRecord.aeAtMost "diarrhoea" (1/10) a)) && (!(ArmRecord.saeAtMost (1/20) a)) && (ArmRecord.admitsAge (75/1) a)), ArmRecord.lowSae⟩],
    intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "draw: benchmarks/fig2b/cx.py, seed 20261226", submitter := "Daesere" } }

/-- what Haiku answered to them. -/
def answers400N : Record (List Answers) :=
  { value := [
  ⟨(.pick 587), (.pick 587), [[(.last (.bare 3901339)), (.last (.pick 587))]]⟩,
  ⟨(.bare 550173), (.bare 550173), [[(.last (.bare 550173)), (.last (.pick 52))]]⟩,
  ⟨(.bare 2775435), (.pick 486), [[(.last (.bare 2775435)), (.last (.bare 2775435)), (.last (.pick 486))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 543), (.pick 543), [[(.last (.pick 543))]]⟩,
  ⟨(.bare 3086330), (.bare 3086330), [[(.last (.bare 3086330)), (.last (.bare 3086330)), (.last (.pick 528))]]⟩,
  ⟨(.bare 693992), (.bare 693992), [[(.last (.pick 97))]]⟩,
  ⟨(.bare 1095003), (.bare 1095003), [[(.last (.bare 1095003)), (.last (.pick 222))]]⟩,
  ⟨.abstain, .abstain, [[(.last .abstain)]]⟩,
  ⟨(.pick 634), (.pick 634), [[(.last (.pick 634))]]⟩],
    intake := { source := "sha256:606e3dafde5198398433dc883d99a014f11bed4de3071a3e23a2023c1bb4125b; sha256:af2ad872d1a66ae10665454da1ded9e3a93f1c99a5b68bf8d7e16729302c3f97; sha256:1a479c34effd23649d6b88ed550755e5285888a28d23613610582158abc4fb27", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py; the model run was not repeated by Lean", submitter := "Daesere" } }

end Organum.Results

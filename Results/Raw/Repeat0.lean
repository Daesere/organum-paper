import Results.Arms

/-!
# Results.Raw.Repeat0

The saved answers of the Haiku repeat, in the order of the locked run's tasks; none for the two tasks it left out.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- what Haiku answered in the repeat to the tasks of kind F with about 100 checks. -/
def repeat100F : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 2828020), (.pick 492), [[(.last (.pick 492))]]⟩⟩,
  some ⟨false, ⟨(.pick 37), (.pick 37), [[(.last (.pick 37))]]⟩⟩,
  some ⟨false, ⟨(.pick 213), (.pick 213), [[(.last (.bare 1070329)), (.last (.pick 213))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 232), (.pick 232), [[(.last (.pick 232))]]⟩⟩,
  some ⟨false, ⟨(.pick 297), (.pick 297), [[(.last (.pick 43))]]⟩⟩,
  some ⟨false, ⟨(.pick 450), (.pick 450), [[(.last (.bare 2554877)), (.last (.bare 2873936)), (.last (.pick 450))]]⟩⟩,
  some ⟨false, ⟨(.pick 55), (.bare 591253), [[(.last (.pick 55))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 218), (.pick 218), [[(.last (.pick 218))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind A with about 100 checks. -/
def repeat100A : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 1488071), (.bare 1488071), [[(.last (.bare 1488071)), (.last (.bare 696241)), (.last (.pick 308))]]⟩⟩,
  some ⟨false, ⟨(.pick 435), (.pick 435), [[(.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨(.pick 123), (.pick 123), [[(.last (.pick 123))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 308), (.bare 1488071), [[(.last (.bare 1488071)), (.last .abstain), (.last (.pick 308))]]⟩⟩,
  some ⟨false, ⟨(.pick 175), (.pick 175), [[(.last (.pick 175))]]⟩⟩,
  some ⟨false, ⟨(.bare 996658), (.bare 996658), [[(.last (.bare 996658)), (.last (.pick 173))]]⟩⟩,
  some ⟨false, ⟨(.pick 191), (.pick 191), [[(.last (.pick 191))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 298), (.pick 298), [[(.last (.pick 298))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind N with about 100 checks. -/
def repeat100N : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 658), (.pick 658), [[(.last (.bare 6045221)), (.last (.pick 658))]]⟩⟩,
  some ⟨false, ⟨(.pick 97), (.pick 97), [[(.last (.pick 97))]]⟩⟩,
  some ⟨false, ⟨(.pick 653), .abstain, [[(.last (.pick 653))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 459), (.pick 459), [[(.last (.pick 459))]]⟩⟩,
  some ⟨false, ⟨(.pick 556), (.bare 3515837), [[(.last (.bare 3515837)), (.last (.pick 556))]]⟩⟩,
  some ⟨false, ⟨(.pick 506), (.pick 506), [[(.last (.pick 506))]]⟩⟩,
  some ⟨false, ⟨(.pick 489), (.pick 489), [[(.last (.pick 489))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 2000622), (.bare 2000622), [[(.last (.pick 382))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind U with about 100 checks. -/
def repeat100U : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 581), (.pick 581), [[(.last (.pick 581))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 135), (.pick 135), [[(.last (.bare 804986)), (.last (.pick 135))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 430), (.pick 430), [[(.last .abstain), (.last (.pick 430))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 657), (.bare 5989048), [[(.last (.bare 5989048)), (.last (.pick 657))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 334), (.pick 334), [[(.last (.pick 334))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind R with about 100 checks. -/
def repeat100R : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [579, 239, 257, 145, 431, 134, 381, 493, 204, 379] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨(.pick 306), (.pick 306), [[(.keep [306, 146, 367, 612, 613, 192, 15, 373, 309, 218] [] 0)], [(.last (.pick 306))]]⟩⟩,
  some ⟨false, ⟨(.pick 280), (.pick 280), [[(.keep [400, 481, 161, 71, 598, 133, 74, 62, 611, 280] [] 0)], [(.last (.pick 280))]]⟩⟩,
  some ⟨true, ⟨.abstain, .abstain, [[(.keep [570, 11, 465, 514, 197, 68, 364, 647, 161, 311] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 205), (.pick 205), [[(.keep [205, 440, 518, 91, 220, 611, 230, 655, 124, 301] [] 0)], [(.last (.pick 205))]]⟩⟩,
  some ⟨false, ⟨(.pick 213), (.pick 213), [[(.keep [239, 257, 570, 362, 431, 119, 581, 411, 314, 213] [] 0)], [(.last (.pick 213))]]⟩⟩,
  some ⟨false, ⟨(.pick 134), (.pick 134), [[(.keep [162, 622, 362, 208, 119, 134, 588, 145, 579, 239] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [] [1204775, 1191268, 4521478, 2450539, 755846, 2137226, 1558271, 1061736, 1721057, 4513925] 0), (.keep [263, 257, 619, 446, 119, 411, 314, 204, 356, 615] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [579, 578, 239, 622, 570, 145, 93, 95, 381, 164] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 314), (.pick 314), [[(.keep [44, 239, 257, 632, 134, 411, 588, 314, 165, 374] [] 0)], [(.last (.pick 314))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind M with about 100 checks. -/
def repeat100M : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 29), (.pick 29), [[(.keep [137, 237, 219, 538, 29, 244] [] 0)], [(.keep [137, 237, 219, 29, 244] [] 0)], [(.keep [137, 237, 219, 29, 244] [] 0)], [(.last (.pick 29))]]⟩⟩,
  some ⟨false, ⟨(.pick 205), (.pick 205), [[(.keep [271, 200, 134, 369, 205, 209, 268] [] 0)], [(.keep [271, 134, 369, 205, 268] [] 0)], [(.keep [271, 134, 369, 205, 268] [] 0)], [(.last (.pick 205))]]⟩⟩,
  some ⟨false, ⟨(.pick 225), (.pick 225), [[(.keep [225, 137, 119, 464, 545, 271] [] 0)], [(.keep [225, 137, 464, 545, 271] [] 0)], [(.keep [225, 137, 464, 545, 271] [] 0)], [(.last (.pick 225))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [209, 231, 437, 654] [] 0), (.keep [209, 231, 549, 437, 654] [] 0), (.keep [209, 231, 233, 549, 437, 654] [] 0)], [(.keep [209, 231, 233, 437, 654] [] 0)], [(.keep [209, 231, 233, 437, 654] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 37), (.pick 37), [[(.keep [160, 523, 99, 137, 37, 593, 244] [] 0)], [(.keep [99, 137, 37, 593, 244] [] 0)], [(.keep [99, 137, 37, 593, 244] [] 0)], [(.last (.pick 37))]]⟩⟩,
  some ⟨false, ⟨(.pick 593), (.pick 593), [[(.keep [497, 491, 593, 33, 241, 173, 657] [] 0)], [(.keep [497, 491, 593, 241, 657] [] 0)], [(.keep [497, 491, 593, 241, 657] [] 0)], [(.last (.pick 593))]]⟩⟩,
  some ⟨false, ⟨(.pick 232), (.pick 232), [[(.keep [415, 441, 25, 232, 206, 24, 261] [] 0)], [(.keep [415, 25, 232, 206, 24] [] 0)], [(.keep [415, 25, 232, 206, 24] [] 0)], [(.last (.pick 232))]]⟩⟩,
  some ⟨false, ⟨(.pick 232), (.pick 232), [[(.keep [520, 643, 555, 473, 232, 554, 385] [] 0)], [(.keep [520, 643, 555, 232, 554] [] 0)], [(.keep [520, 643, 555, 232, 554] [] 0)], [(.last (.pick 232))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [224, 273, 629, 112, 542, 600] [] 0)], [(.keep [224, 629, 112, 542, 600] [] 0)], [(.keep [224, 629, 112, 542, 600] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 237), (.pick 237), [[(.keep [99, 237, 657, 491, 218, 497] [] 0)], [(.keep [99, 237, 657, 491, 497] [] 0)], [(.keep [99, 237, 657, 491, 497] [] 0)], [(.last (.pick 237))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind F with about 200 checks. -/
def repeat200F : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 760214), (.pick 123), [[(.last (.bare 760214)), (.last (.pick 123))]]⟩⟩,
  some ⟨false, ⟨(.bare 2354222), (.bare 2354222), [[(.last (.bare 2354222)), (.last (.pick 438))]]⟩⟩,
  some ⟨false, ⟨(.pick 237), (.bare 1140906), [[(.last (.pick 237))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 267), (.pick 267), [[(.last (.bare 1217073)), (.last (.pick 267))]]⟩⟩,
  some ⟨false, ⟨(.pick 225), (.pick 225), [[(.last (.pick 225))]]⟩⟩,
  some ⟨false, ⟨(.bare 1706926), (.bare 1706926), [[(.last (.bare 1706926)), (.last (.pick 346))]]⟩⟩,
  some ⟨false, ⟨(.pick 205), (.bare 1061736), [[(.last (.pick 205))]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 2706873), [[(.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨(.pick 419), (.bare 2182830), [[(.last (.pick 419))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind A with about 200 checks. -/
def repeat200A : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 3954834), (.bare 3954834), [[(.last (.bare 3954834)), (.last (.pick 590))]]⟩⟩,
  some ⟨false, ⟨(.bare 1469377), (.bare 1469377), [[(.last (.bare 1469377)), (.last (.pick 303))]]⟩⟩,
  some ⟨false, ⟨(.bare 1340664), (.bare 1340664), [[(.last (.bare 1340664)), (.last (.pick 280))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 593), (.pick 593), [[(.last (.pick 593))]]⟩⟩,
  some ⟨false, ⟨(.pick 435), (.pick 435), [[(.last (.bare 2305849)), (.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨(.bare 591578), (.bare 591578), [[(.last (.bare 591578)), (.last (.pick 57))]]⟩⟩,
  some ⟨false, ⟨(.pick 267), (.pick 267), [[(.last (.pick 267))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 89), (.pick 89), [[(.last (.bare 642278)), (.last (.pick 89))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind N with about 200 checks. -/
def repeat200N : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 3563716), (.pick 557), [[(.last (.bare 3563716)), (.last (.pick 557))]]⟩⟩,
  some ⟨false, ⟨(.bare 829166), (.bare 829166), [[(.last (.bare 829166)), (.last (.pick 143))]]⟩⟩,
  some ⟨false, ⟨(.bare 1419197), (.pick 288), [[(.last (.bare 1419197)), (.last (.pick 288))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 2574455), (.pick 458), [[(.last (.bare 2574455)), (.last (.pick 458))]]⟩⟩,
  some ⟨false, ⟨(.bare 2657434), (.bare 2657434), [[(.last (.bare 2657434)), (.last (.pick 478))]]⟩⟩,
  some ⟨false, ⟨(.pick 389), (.bare 2045446), [[(.last (.bare 2045446)), (.last (.pick 389))]]⟩⟩,
  some ⟨false, ⟨(.pick 288), (.bare 1419197), [[(.last (.bare 1419197)), (.last (.pick 288))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 389), (.pick 389), [[(.last (.pick 389))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind U with about 200 checks. -/
def repeat200U : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 1558271), (.pick 314), [[(.last (.pick 314))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1644500), (.bare 1644500), [[(.last (.bare 1644500)), (.last (.pick 331))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 2036515), (.bare 2036515), [[(.last (.bare 2036515)), (.last (.pick 387))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 369), (.pick 369), [[(.last (.pick 369))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 123), (.pick 123), [[(.last (.bare 760214)), (.last (.pick 123))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind R with about 200 checks. -/
def repeat200R : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 435), (.pick 435), [[(.keep [172, 365, 435, 293, 126, 261, 371, 373, 482, 662] [] 0)], [(.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨(.pick 438), (.pick 438), [[(.keep [20, 596, 438, 490, 65, 62, 351, 571, 281, 462] [] 0)], [(.last (.pick 438))]]⟩⟩,
  some ⟨true, ⟨(.pick 608), (.pick 608), [[(.keep [11, 116, 642, 569, 276, 264, 502, 608, 339, 609] [] 0)], [(.last (.pick 608))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [534, 126, 261, 407, 26, 50, 473, 372, 49, 556] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 134), (.pick 134), [[(.keep [578, 239, 570, 95, 117, 134, 465, 381, 162, 164] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨(.pick 55), (.pick 55), [[(.keep [188, 353, 524, 42, 123, 55, 68, 301, 364, 359] [] 0)], [(.last (.pick 55))]]⟩⟩,
  some ⟨false, ⟨(.pick 257), (.pick 257), [[(.keep [] [3853707, 1151410, 1191268, 5014815, 3730662, 2294474, 2595905, 4521478, 2841280, 968812] 0), (.keep [578, 239, 257, 632, 570, 431, 465, 617, 493, 165] [] 0)], [(.last (.bare 1191268)), (.last (.pick 257))]]⟩⟩,
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [18, 239, 622, 619, 117, 211, 493, 162, 204, 164] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [18, 362, 214, 8, 149, 347, 373, 462, 547, 624] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 165), (.pick 165), [[(.keep [579, 239, 622, 145, 446, 119, 465, 162, 588, 165] [] 0)], [(.last (.pick 165))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind M with about 200 checks. -/
def repeat200M : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 206), (.pick 206), [[(.keep [32, 176, 148, 206, 466, 578, 271, 248, 363, 22, 262, 218] [] 0)], [(.keep [148, 206, 466, 271, 248, 363, 218] [] 0)], [(.keep [206, 271, 218, 363, 466] [] 0)], [(.last (.pick 206))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.pick 437), [[(.keep [134, 17, 437, 421, 14, 42, 379, 41, 608, 43, 458] [] 0)], [(.keep [134, 17, 437, 608, 43] [] 0)], [(.keep [134, 17, 437, 608, 43] [] 0)], [(.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.pick 425), (.pick 425), [[(.keep [334, 164, 106, 419, 425, 354, 237, 192, 320, 497, 213, 491] [] 0)], [(.keep [425, 237, 192, 497, 213, 491] [] 0)], [(.keep [425, 237, 497, 213, 491] [] 0)], [(.last (.pick 425))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [134, 221, 514, 186, 631, 106, 391, 627, 546, 626, 441, 177] [] 0)], [(.keep [134, 221, 631, 627, 546] [] 0)], [(.keep [134, 221, 631, 627, 546] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 123), (.pick 123), [[(.keep [352, 252, 529, 295, 62, 501, 416, 109, 461, 114, 144, 123, 160, 257] [] 0)], [(.keep [62, 501, 461, 123, 257] [] 0)], [(.keep [62, 501, 461, 123, 257] [] 0)], [(.last (.pick 123))]]⟩⟩,
  some ⟨false, ⟨(.pick 37), (.pick 37), [[(.keep [169, 662, 481, 570, 54, 14, 329, 223, 147, 126, 37, 546, 485, 165] [] 0)], [(.keep [662, 54, 223, 147, 37, 546, 165] [] 0)], [(.keep [37, 147, 54, 223, 165] [] 0)], [(.last (.pick 37))]]⟩⟩,
  some ⟨false, ⟨(.pick 492), (.bare 2828020), [[(.keep [492, 646, 599, 231, 12, 441, 387, 541] [] 0), (.keep [492, 646, 599, 231, 12, 441, 387, 117, 541, 162, 504, 105] [] 0)], [(.keep [492, 599, 231, 12, 387] [] 0)], [(.keep [492, 599, 231, 12, 387] [] 0)], [(.last (.pick 492))]]⟩⟩,
  some ⟨false, ⟨(.pick 479), (.pick 479), [[(.keep [579, 169, 210, 479, 471, 522, 344, 327, 85, 536, 68, 585, 646] [] 0)], [(.keep [210, 479, 471, 522, 344, 327] [] 0)], [(.keep [210, 479, 522, 344, 327] [] 0)], [(.last (.pick 479))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [629, 134, 623, 416, 296, 311, 646, 133, 421, 663, 630, 490, 633, 432] [] 0)], [(.keep [629, 134, 630, 490, 633] [] 0)], [(.keep [629, 134, 630, 490, 633] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 426), (.pick 426), [[(.keep [426, 170, 509, 256, 461, 550, 376, 507, 28, 208, 364, 449, 638] [] 0)], [(.keep [426, 256, 461, 507, 28, 208, 638] [] 0)], [(.keep [426, 507, 28, 461, 638] [] 0)], [(.last (.pick 426))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind F with about 400 checks. -/
def repeat400F : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 17), (.pick 17), [[(.last (.pick 17))]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.pick 437), [[(.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.pick 497), (.bare 2867709), [[(.last (.bare 2867709)), (.last (.pick 497))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 591773), (.pick 58), [[(.last (.pick 58))]]⟩⟩,
  some ⟨false, ⟨(.pick 100), (.bare 696241), [[(.last (.bare 696241)), (.last (.pick 100))]]⟩⟩,
  some ⟨false, ⟨(.bare 642278), (.bare 642278), [[(.last (.pick 90))]]⟩⟩,
  some ⟨false, ⟨(.bare 1076075), (.bare 1076075), [[(.last (.pick 216))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1785472), (.pick 363), [[(.last (.bare 1785472)), (.last (.pick 363))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind A with about 400 checks. -/
def repeat400A : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 438), (.pick 438), [[(.last (.pick 438))]]⟩⟩,
  some ⟨false, ⟨(.bare 1070329), (.bare 1070329), [[(.last (.bare 1070329)), (.last (.pick 213))]]⟩⟩,
  some ⟨false, ⟨(.pick 148), (.pick 148), [[(.last (.pick 148))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1070329), (.bare 1070329), [[(.last (.bare 1070329)), (.last (.bare 1070329)), (.last (.pick 213))]]⟩⟩,
  some ⟨false, ⟨(.pick 269), (.pick 269), [[(.last (.pick 269))]]⟩⟩,
  some ⟨false, ⟨(.pick 332), (.bare 1644500), [[(.last (.pick 332))]]⟩⟩,
  some ⟨false, ⟨(.bare 3954834), (.bare 1558271), [[(.last (.pick 314))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 210), (.pick 210), [[(.last (.pick 210))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind N with about 400 checks. -/
def repeat400N : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 587), (.pick 587), [[(.last (.pick 587))]]⟩⟩,
  some ⟨false, ⟨(.pick 52), (.pick 52), [[(.last (.pick 52))]]⟩⟩,
  some ⟨false, ⟨(.pick 373), (.pick 373), [[(.last (.pick 373))]]⟩⟩,
  some ⟨false, ⟨(.pick 489), (.pick 489), [[(.last (.pick 489))]]⟩⟩,
  some ⟨false, ⟨(.pick 543), (.pick 543), [[(.last (.pick 543))]]⟩⟩,
  some ⟨false, ⟨(.bare 3086330), (.bare 3086330), [[(.last (.pick 528))]]⟩⟩,
  some ⟨false, ⟨(.pick 97), (.pick 97), [[(.last (.pick 97))]]⟩⟩,
  some ⟨false, ⟨(.bare 1095003), (.pick 222), [[(.last (.bare 1095003)), (.last (.pick 222))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 634), (.pick 634), [[(.last (.pick 634))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind U with about 400 checks. -/
def repeat400U : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 3351478), (.bare 3351478), [[(.last (.bare 3351478)), (.last (.pick 551))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 135), (.pick 135), [[(.last (.pick 135))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1785472), (.bare 1785472), [[(.last (.bare 1785472)), (.last (.pick 363))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1215097), (.bare 1215097), [[(.last (.bare 1215097)), (.last (.pick 266))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind R with about 400 checks. -/
def repeat400R : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [579, 145, 208, 209, 95, 431, 117, 204, 164, 165] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨(.bare 1191268), (.bare 1191268), [[(.keep [18, 257, 632, 622, 93, 362, 95, 119, 162, 588] [] 0)], [(.last (.pick 257))]]⟩⟩,
  some ⟨false, ⟨(.pick 314), (.pick 314), [[(.keep [578, 632, 362, 446, 431, 119, 45, 211, 381, 314] [] 0)], [(.last (.pick 314))]]⟩⟩,
  some ⟨false, ⟨(.pick 601), (.pick 601), [[(.keep [579, 239, 570, 145, 362, 446, 381, 617, 588, 601] [] 0)], [(.last (.pick 601))]]⟩⟩,
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [263, 579, 578, 44, 239, 145, 119, 411, 204, 387] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨(.bare 1064687), (.bare 1064687), [[(.keep [578, 622, 145, 208, 93, 45, 381, 493, 162, 210] [] 0)], [(.last (.pick 210))]]⟩⟩,
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [] [3853707, 246571, 448279, 4656652, 1783444, 2450539, 755846, 1061736, 968812, 1721057] 0), (.keep [579, 18, 44, 622, 362, 446, 116, 204, 164, 356] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨(.pick 633), (.pick 633), [[(.keep [18, 257, 632, 622, 208, 619, 119, 134, 493, 633] [] 0)], [(.last (.pick 633))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [] [1421459, 434954, 5462756, 706134, 853385, 1202760, 2099110, 2438722, 1905657, 2461589] 0), (.keep [289, 42, 649, 108, 149, 261, 401, 445, 372, 448] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 165), (.pick 165), [[(.keep [389, 125, 448, 521, 279, 401, 407, 285, 140, 228] [] 0), (.keep [18, 578, 622, 208, 93, 116, 465, 588, 162, 165] [] 0)], [(.last (.pick 165))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind M with about 400 checks. -/
def repeat400M : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 280), (.pick 280), [[(.keep [24, 608, 214, 626, 101, 237, 593, 602, 280, 632, 381, 208, 491, 625, 244, 331, 640, 653] [] 0), (.keep [24, 608, 214, 626, 101, 122, 127, 237, 593, 602, 280, 632, 381, 208, 273, 491, 625, 244, 301, 331, 640, 653] [] 0)], [(.keep [24, 608, 626, 101, 237, 593, 602, 280, 208, 491, 625, 244, 331, 653] [] 0)], [(.keep [608, 237, 593, 280, 244] [] 0)], [(.last (.pick 280))]]⟩⟩,
  some ⟨false, ⟨(.pick 425), (.pick 425), [[(.keep [642, 195, 178, 561, 251, 124, 335, 656, 440, 337, 169, 347, 412, 631, 486, 425, 317, 603, 190, 429, 659, 601, 174, 574, 508, 12, 118, 54, 252, 434, 318, 249] [] 0)], [(.keep [124, 631, 425, 12, 54, 434, 249] [] 0)], [(.keep [425, 54, 434, 124, 631] [] 0)], [(.last (.pick 425))]]⟩⟩,
  some ⟨false, ⟨(.pick 369), (.pick 369), [[(.keep [593, 237, 497, 554, 257, 501, 205, 8, 299, 212, 543, 556, 555, 25, 20, 508, 369, 521, 343, 98, 70, 656, 206, 128, 282, 275, 223, 175, 57] [] 0)], [(.keep [593, 237, 497, 205, 369, 343, 98, 206, 175] [] 0)], [(.keep [593, 237, 205, 369, 206] [] 0)], [(.last (.pick 369))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [] [927394, 676663, 2554877, 2000531, 1106677, 2194465, 1359943, 422461, 413660, 696241, 1191268, 2068443, 1042392, 1572740, 3861052, 1023581, 1523587, 760214, 1061736, 2937701, 3882970, 3954834, 800683, 497198, 1644500, 2438722, 4513925, 1790438] 0), (.keep [] [927394, 676663, 2554877, 2000531, 1106677, 2194465, 1359943, 422461, 413660, 696241, 1191268, 2068443, 1042392, 1572740, 3861052, 1023581, 1523587, 760214, 1061736, 2937701, 3882970, 3954834, 800683, 497198, 1644500, 2438722, 4513925, 1790438] 0), (.keep [158, 94, 450, 381, 227, 422, 285, 38, 36, 100, 257, 397, 194, 316, 581, 188, 310, 123, 203, 514, 585, 591, 134, 45, 332, 445, 615, 364] [] 0)], [(.keep [450, 100, 316, 123, 134] [] 0)], [(.keep [450, 100, 316, 123, 134] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 219), (.pick 219), [[(.keep [84, 542, 462, 172, 343, 461, 49, 267, 523, 600, 527, 507, 231, 137, 240, 219, 645, 291, 178, 125, 550, 423, 61, 301, 593, 512, 179, 244, 182, 298, 630, 282] [] 0)], [(.keep [343, 461, 267, 137, 219, 593, 244, 298, 630] [] 0)], [(.keep [267, 137, 219, 593, 244] [] 0)], [(.last (.pick 219))]]⟩⟩,
  some ⟨false, ⟨(.pick 492), (.pick 492), [[(.keep [453, 586, 403, 639, 270, 47, 578, 597, 391, 381, 407, 377, 538, 197, 634, 198, 80, 471, 500, 519, 544, 450, 212, 288, 529, 14, 161, 492, 629] [] 0)], [(.keep [453, 270, 634, 471, 500, 519, 450, 492, 629] [] 0)], [(.keep [492, 270, 450, 500, 629] [] 0)], [(.last (.pick 492))]]⟩⟩,
  some ⟨false, ⟨(.pick 55), (.pick 55), [[(.keep [578, 665, 580, 480, 34, 119, 448, 596, 113, 356, 16, 55, 81, 382, 483, 18, 38, 203, 53, 396, 640, 645, 311, 310, 261, 143, 132, 413, 240, 531, 77, 393] [] 0)], [(.keep [665, 580, 480, 113, 16, 55] [] 0)], [(.keep [665, 580, 480, 16, 55] [] 0)], [(.last (.pick 55))]]⟩⟩,
  some ⟨false, ⟨(.bare 2926937), (.pick 511), [[(.keep [490, 80, 597, 527, 244, 647, 610, 372, 128, 357, 93, 608, 585, 32, 47, 301, 201, 247, 18, 568, 1, 669, 531, 511, 338, 202, 225, 438, 288, 50, 503, 550, 299] [] 0)], [(.keep [490, 527, 244, 128, 608, 1, 511, 225, 438] [] 0)], [(.keep [244, 608, 438, 511, 128] [] 0)], [(.last (.pick 511))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [105, 100, 669, 406, 519, 524, 645, 603, 615, 455, 163, 162, 1, 463, 185, 574, 37, 379, 7, 146, 554, 151, 446, 630, 133, 577, 340, 188, 499, 464] [] 0)], [(.keep [100, 519, 163, 1, 463, 37, 7, 554, 630, 499, 464] [] 0)], [(.keep [37, 100, 499, 7, 1] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 226), (.pick 226), [[(.keep [431, 308, 445, 588, 185, 120, 186, 538, 69, 22, 539, 183, 241, 226, 485, 480, 94, 649, 477, 178, 165, 18, 569, 158, 108, 134, 590] [] 0)], [(.keep [308, 22, 241, 226, 480, 165, 134, 590] [] 0)], [(.keep [241, 308, 590, 226, 22] [] 0)], [(.last (.pick 226))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind F with about 800 checks. -/
def repeat800F : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 2867709), (.bare 2867709), [[(.last (.bare 2867709)), (.last (.pick 497))]]⟩⟩,
  some ⟨false, ⟨(.bare 1217073), (.bare 1217073), [[(.last (.bare 1217073)), (.last (.bare 1217073)), (.last (.pick 269))]]⟩⟩,
  some ⟨false, ⟨(.pick 387), (.pick 387), [[(.last (.bare 2036515)), (.last (.pick 387))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 218), (.pick 218), [[(.last (.bare 1076088)), (.last (.pick 218))]]⟩⟩,
  some ⟨false, ⟨(.bare 1070329), (.bare 1070329), [[(.last (.bare 1070329)), (.last (.pick 213))]]⟩⟩,
  some ⟨false, ⟨(.bare 1217073), (.bare 1217073), [[(.last (.bare 1217073)), (.last (.pick 270))]]⟩⟩,
  some ⟨false, ⟨(.pick 363), (.bare 1785472), [[(.last (.pick 363))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 191), (.bare 1033071), [[(.last (.bare 1033071)), (.last (.pick 191))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind A with about 800 checks. -/
def repeat800A : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 267), (.pick 267), [[(.last (.bare 1217073)), (.last (.pick 267))]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.pick 437), [[(.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.bare 1163266), (.pick 244), [[(.last (.pick 244))]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 2706873), [[(.last (.bare 2706873)), (.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.pick 312), (.pick 312), [[(.last (.bare 1545388)), (.last (.pick 312))]]⟩⟩,
  some ⟨false, ⟨(.pick 344), (.bare 1706926), [[(.last (.pick 344))]]⟩⟩,
  some ⟨false, ⟨(.pick 435), (.pick 435), [[(.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 621), (.bare 4533529), [[(.last (.pick 621))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind N with about 800 checks. -/
def repeat800N : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 300), (.pick 300), [[(.last (.pick 300))]]⟩⟩,
  some ⟨false, ⟨(.pick 571), (.bare 3734029), [[(.last (.bare 3734029)), (.last (.bare 3734029)), (.last (.pick 571))]]⟩⟩,
  some ⟨false, ⟨(.pick 154), (.pick 154), [[(.last (.bare 863655)), (.last (.pick 154))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain), (.last .abstain), (.last (.pick 373))]]⟩⟩,
  some ⟨false, ⟨(.pick 486), (.pick 486), [[(.last (.bare 2775435)), (.last (.pick 486))]]⟩⟩,
  some ⟨false, ⟨(.bare 2574455), (.bare 2574455), [[(.last (.bare 2574455)), (.last (.bare 2574455)), (.last (.pick 458))]]⟩⟩,
  some ⟨false, ⟨(.bare 3875092), (.bare 3875092), [[(.last (.bare 3875092)), (.last (.pick 584))]]⟩⟩,
  some ⟨false, ⟨(.pick 222), (.pick 222), [[(.last (.pick 222))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 288), (.pick 288), [[(.last (.pick 288))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind U with about 800 checks. -/
def repeat800U : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 660), (.pick 660), [[(.last (.pick 660))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 551), (.bare 3351478), [[(.last (.pick 551))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 136), (.pick 136), [[(.last (.pick 136))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 314), (.pick 314), [[(.last (.pick 314))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1876368), (.pick 369), [[(.last (.bare 1876368)), (.last (.pick 369))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind R with about 800 checks. -/
def repeat800R : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 205), (.bare 1061736), [[(.keep [] [246571, 1191268, 4656652, 654420, 2450539, 2294474, 800683, 3950674, 1558271, 1061736] 0), (.keep [18, 257, 622, 93, 446, 431, 134, 588, 314, 205] [] 0)], [(.last (.pick 205))]]⟩⟩,
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [134, 581, 45, 411, 381, 162, 204, 633, 485, 71] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨true, ⟨(.bare 800683), (.pick 134), [[(.keep [] [1151410, 1191268, 4656652, 842712, 106535, 654420, 1783444, 679341, 800683, 950365] 0), (.keep [] [1151410, 1191268, 4656652, 842712, 106535, 654420, 1783444, 679341, 800683, 950365] 0), (.keep [239, 257, 622, 145, 11, 93, 362, 95, 134, 162] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [] [246571, 3853707, 1151410, 3730662, 2294474, 755846, 2595905, 2137226, 950365, 3950674] 0), (.keep [] [246571, 3853707, 1151410, 3730662, 2294474, 755846, 2595905, 2137226, 950365, 3950674] 0), (.keep [18, 578, 239, 570, 431, 119, 465, 411, 162, 588] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 257), (.pick 257), [[(.keep [18, 578, 257, 632, 622, 145, 446, 465, 381, 162] [] 0)], [(.last (.pick 257))]]⟩⟩,
  some ⟨true, ⟨(.pick 134), (.pick 134), [[(.keep [] [246571, 3853707, 842712, 106535, 654420, 2294474, 800683, 950365, 3950674, 613951] 0), (.keep [93, 11, 18, 70, 431, 134, 162, 588, 578, 145] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨(.bare 800683), (.pick 134), [[(.keep [579, 622, 570, 93, 134, 381, 162, 588, 356, 223] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨(.pick 204), (.pick 204), [[(.keep [578, 93, 619, 95, 265, 45, 411, 381, 204, 641] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨false, ⟨(.bare 2554877), (.pick 452), [[(.keep [] [3853707, 246571, 5014815, 4656652, 3730662, 1783444, 2450539, 2595905, 3950674, 2554877] 0), (.keep [] [2450539, 5014815, 2554877, 4656652, 3950674, 1783444, 3730662, 246571, 2595905, 3853707] 0), (.keep [579, 18, 632, 622, 570, 362, 446, 465, 588, 452] [] 0)], [(.last .abstain), (.last (.pick 452))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.pick 437), [[(.keep [568, 437, 546, 651, 496, 261, 503, 504, 373, 480] [] 0)], [(.last (.pick 437))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind M with about 800 checks. -/
def repeat800M : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 280), (.pick 280), [[(.keep [182, 656, 210, 550, 449, 82, 202, 346, 404, 31, 219, 196, 548, 599, 465, 639, 369, 310, 470, 230, 523, 492, 266, 291, 487, 491, 608, 355, 7, 434, 435, 241, 431, 551, 112, 262, 103, 102, 81, 508, 386, 533, 581, 580, 430, 654, 254, 280, 647, 71, 251, 611] [] 0)], [(.keep [219, 369, 492, 266, 491, 608, 7, 434, 435, 241, 102, 430, 280] [] 0)], [(.keep [219, 369, 608, 241, 280] [] 0)], [(.last (.pick 280))]]⟩⟩,
  some ⟨false, ⟨(.pick 480), (.pick 480), [[(.keep [285, 193, 203, 379, 316, 634, 243, 182, 201, 145, 507, 230, 41, 216, 149, 647, 540, 80, 571, 8, 20, 81, 158, 362, 345, 421, 245, 138, 169, 343, 108, 403, 652, 69, 480, 15, 548, 274, 174, 528, 241, 579, 143, 109, 33, 177, 247, 438, 310, 402, 153, 157, 654, 329, 356, 327, 539, 580, 391, 445, 106, 25, 640, 179, 408] [] 0)], [(.keep [138, 343, 480, 15, 241] [] 0)], [(.keep [138, 343, 480, 15, 241] [] 0)], [(.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨(.pick 218), (.pick 218), [[(.keep [318, 124, 420, 42, 74, 83, 621, 219, 218, 498, 657, 626, 571, 117, 476, 211, 433, 254, 525, 355, 186, 142, 639, 45, 388, 158, 550, 654, 350, 58, 73, 13, 233, 140, 600, 511, 139, 333, 611, 660, 531, 8, 136, 110, 304, 367, 407, 519, 422, 281, 413, 301, 224, 230, 348, 656, 460] [] 0)], [(.keep [318, 124, 74, 621, 219, 218, 498, 657, 626, 211, 525, 388, 350, 58, 13, 511, 139, 136, 304, 519, 224, 230, 460] [] 0)], [(.keep [219, 218, 498, 13, 657] [] 0)], [(.last (.pick 218))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [155, 366, 76, 380, 53, 193, 490, 276, 310, 533, 203, 595, 522, 351, 412, 152, 472, 627, 319, 476, 555, 465, 651, 68, 112, 164, 161, 188, 71, 48, 590, 379, 396, 347, 375, 198, 12, 414, 348, 297, 177, 332, 25, 631, 294, 288, 116, 402, 65, 287, 327, 256, 202, 208, 107, 85, 114, 579, 78, 645, 364] [] 0)], [(.keep [351, 627, 12, 297, 631] [] 0)], [(.keep [351, 627, 12, 297, 631] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 13), (.pick 13), [[(.keep [] [2896855, 2647320, 1427920, 1545388, 1706926, 1153009, 4233801, 1140906, 2911948, 2937701, 5662332, 5971940, 3332771, 4285515, 974090, 785291, 413660, 1717313, 2819518, 628212, 6340958, 1648582, 2203916, 1064687, 1785472, 413660, 3882970, 3866174, 1671332, 497198, 1175824, 791999, 1000805, 309244, 281697, 2873936, 1106625, 829166, 1340664, 628212, 1272193, 3738215, 1217073, 1721044, 2002221, 286455, 2737501, 448279, 942188, 286494, 111800, 2066389, 804986, 1179516, 2561338, 602472, 1059799, 106704, 603239, 5232071, 2194465, 591578, 1059825, 1709578] 0), (.keep [506, 475, 291, 313, 345, 241, 604, 237, 507, 514, 652, 655, 549, 608, 167, 126, 34, 354, 489, 76, 669, 334, 426, 210, 363, 36, 586, 583, 342, 45, 248, 131, 175, 26, 19, 500, 224, 143, 280, 75, 274, 573, 269, 355, 383, 23, 482, 44, 159, 24, 13, 394, 139, 252, 454, 64, 196, 12, 65, 637, 421, 57, 200, 350] [] 0)], [(.keep [241, 237, 608, 426, 363, 583, 175, 500, 573, 269, 383, 13, 139] [] 0)], [(.keep [241, 237, 608, 583, 13] [] 0)], [(.last (.pick 13))]]⟩⟩,
  some ⟨false, ⟨(.pick 383), (.pick 383), [[(.keep [486, 665, 383, 149, 659, 376, 72, 658, 392, 480, 193, 78, 485, 122, 393, 45, 504, 160, 647, 472, 134, 75, 632, 210, 255, 441, 387, 479, 38, 252, 320, 84, 489, 245, 496, 484, 631, 40, 458, 109, 578, 14, 152, 648, 600, 19, 531, 649, 164, 248, 161, 131, 319, 60, 229, 416, 107, 171] [] 0)], [(.keep [383, 480, 134, 210, 387, 479, 496, 631, 248] [] 0)], [(.keep [387, 383, 631, 248, 479] [] 0)], [(.last (.pick 383))]]⟩⟩,
  some ⟨false, ⟨(.pick 593), (.pick 593), [[(.keep [509, 502, 394, 404, 380, 664, 544, 317, 166, 491, 461, 546, 616, 152, 395, 637, 162, 327, 219, 542, 244, 173, 207, 548, 77, 427, 632, 184, 343, 505, 294, 657, 578, 299, 518, 128, 387, 59, 163, 111, 76, 659, 593, 396, 62, 540, 514, 665, 109, 20, 266, 580, 146, 82, 314, 179, 550, 165, 241, 79, 256] [] 0)], [(.keep [491, 616, 244, 343, 657, 59, 593, 241] [] 0)], [(.keep [244, 593, 241, 657, 491] [] 0)], [(.last (.pick 593))]]⟩⟩,
  some ⟨false, ⟨(.pick 498), (.pick 498), [[(.keep [241, 229, 197, 191, 169, 349, 407, 28, 211, 596, 659, 379, 597, 134, 595, 392, 70, 391, 168, 106, 628, 112, 249, 572, 661, 230, 214, 599, 498, 627, 609, 240, 431, 184, 507, 356, 68, 345, 386, 497, 376, 354, 585, 440, 228, 244, 233, 622, 527, 17, 20] [] 0)], [(.keep [241, 191, 28, 211, 597, 134, 628, 112, 249, 661, 230, 599, 498, 627, 507, 345, 497, 354, 585, 244, 233, 527, 17] [] 0)], [(.keep [241, 498, 244, 497, 191] [] 0)], [(.last (.pick 498))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [571, 207, 622, 129, 289, 72, 215, 178, 324, 320, 2, 559, 401, 471, 203, 45, 509, 357, 251, 496, 473, 639, 348, 60, 119, 134, 8, 92, 505, 442, 651, 513, 609, 182, 379, 84, 413, 164, 302, 561, 404, 245, 392, 636, 41, 440, 295, 319, 131, 646, 652, 541, 80, 516, 121, 472, 433, 347, 53, 589, 50, 200, 242, 490, 329, 533, 406] [] 0)], [(.keep [215, 471, 496, 134, 490] [] 0)], [(.keep [215, 471, 496, 134, 490] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 17), (.pick 17), [[(.keep [174, 152, 348, 70, 474, 220, 484, 618, 188, 368, 525, 633, 231, 106, 641, 357, 552, 31, 124, 580, 391, 167, 595, 95, 2, 470, 212, 519, 649, 576, 67, 114, 187, 602, 157, 672, 39, 516, 476, 399, 14, 17, 643, 402, 668, 103, 654, 507, 627, 658, 418, 121, 343, 256, 511, 38, 143, 422, 394, 259, 644, 47, 619, 381, 332, 211] [] 0)], [(.keep [124, 519, 17, 643, 627, 343] [] 0)], [(.keep [124, 17, 627, 643, 343] [] 0)], [(.last (.pick 17))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind F with about 1600 checks. -/
def repeat1600F : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 435), (.bare 2305849), [[(.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨(.pick 271), (.pick 271), [[(.last (.pick 271))]]⟩⟩,
  some ⟨false, ⟨(.bare 696436), (.bare 696436), [[(.last (.bare 696436)), (.last (.bare 696436)), (.last (.bare 696436))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 13), (.bare 111800), [[(.last (.bare 111800)), (.last (.pick 13))]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.bare 2196506), (.pick 424), [[(.last (.bare 2196506)), (.last (.bare 2196506)), (.last (.pick 424))]]⟩⟩,
  some ⟨false, ⟨(.pick 435), (.pick 435), [[(.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 223), (.pick 223), [[(.last (.bare 1106625)), (.last (.bare 1106625)), (.last (.bare 1106625))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind A with about 1600 checks. -/
def repeat1600A : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 436), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.pick 436))]]⟩⟩,
  some ⟨false, ⟨(.bare 1876368), (.bare 1876368), [[(.last (.pick 55)), (.last (.pick 369))]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.bare 1469377)), (.last (.bare 1177384))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.bare 2308163), [[(.last (.bare 2597049)), (.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.bare 4093752), (.bare 4093752), [[(.last (.pick 602))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 2308163), (.bare 2308163), [[(.last (.pick 436))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind N with about 1600 checks. -/
def repeat1600N : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 587), (.pick 587), [[(.last (.pick 587))]]⟩⟩,
  some ⟨false, ⟨(.bare 2000622), (.pick 382), [[(.last (.bare 2000622)), (.last (.pick 382))]]⟩⟩,
  some ⟨false, ⟨(.bare 3594747), (.pick 563), [[(.last (.pick 563))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 53), (.bare 567190), [[(.last (.pick 53))]]⟩⟩,
  some ⟨false, ⟨(.pick 143), (.pick 143), [[(.last (.bare 829166)), (.last (.pick 143))]]⟩⟩,
  some ⟨false, ⟨(.bare 2604342), (.pick 468), [[(.last (.bare 2604342)), (.last (.pick 468))]]⟩⟩,
  some ⟨false, ⟨(.pick 556), (.pick 556), [[(.last (.pick 556))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 3882970), (.bare 3882970), [[(.last (.bare 3882970)), (.last (.pick 585))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind U with about 1600 checks. -/
def repeat1600U : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 5989048), (.pick 657), [[(.last (.bare 5989048)), (.last (.pick 657))]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 2706873), [[(.last (.bare 2706873)), (.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 2706873), [[(.last (.bare 2706873)), (.last (.bare 2706873)), (.last (.pick 479))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 331), (.pick 331), [[(.last (.pick 331))]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 2706873), [[(.last (.bare 2706873)), (.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨(.bare 1785472), (.bare 1785472), [[(.last (.pick 363))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 479), (.pick 479), [[(.last (.bare 2706873)), (.last (.pick 479))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind R with about 1600 checks. -/
def repeat1600R : Record (List (Option Repeated)) :=
  { value := [
  some ⟨true, ⟨(.bare 1215097), (.pick 266), [[(.keep [579, 10, 164, 417, 167, 226, 436, 168, 266, 42] [] 0)], [(.last (.pick 266))]]⟩⟩,
  some ⟨false, ⟨(.pick 314), (.bare 1558271), [[(.keep [257, 622, 145, 209, 362, 117, 465, 581, 162, 314] [] 0)], [(.last (.pick 314))]]⟩⟩,
  some ⟨false, ⟨(.pick 134), (.pick 134), [[(.keep [579, 18, 578, 570, 145, 134, 465, 581, 411, 211] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨(.bare 1064687), (.pick 211), [[(.keep [579, 362, 619, 95, 446, 431, 211, 493, 162, 588] [] 0)], [(.last (.pick 211))]]⟩⟩,
  some ⟨false, ⟨(.pick 211), (.bare 1064687), [[(.keep [] [3853707, 4656652, 842712, 1064414, 654420, 679341, 800683, 1064687, 950365, 3950674] 0), (.keep [579, 622, 145, 208, 93, 95, 134, 211, 162, 588] [] 0)], [(.last (.pick 211))]]⟩⟩,
  some ⟨false, ⟨(.pick 134), (.pick 134), [[(.keep [579, 239, 145, 93, 362, 95, 134, 465, 411, 381] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨true, ⟨(.pick 237), (.pick 237), [[(.keep [11, 70, 437, 435, 477, 404, 237, 321, 430, 518] [] 0)], [(.last (.pick 237))]]⟩⟩,
  some ⟨false, ⟨(.pick 206), (.pick 206), [[(.keep [18, 622, 570, 619, 431, 117, 134, 162, 588, 206] [] 0)], [(.last (.pick 206))]]⟩⟩,
  none,
  some ⟨false, ⟨(.pick 134), (.pick 134), [[(.keep [263, 579, 362, 431, 119, 117, 134, 381, 617, 493] [] 0)], [(.last (.pick 134))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind M with about 1600 checks. -/
def repeat1600M : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 1076088), (.pick 280), [[(.keep [577, 62, 60, 128, 570, 71, 346, 364, 407, 664, 82, 497, 255, 196, 5, 30, 580, 441, 579, 231, 286, 149, 65, 500, 653, 185, 194, 571, 230, 316, 283, 101, 370, 273, 256, 116, 176, 213, 455, 548, 605, 374, 477, 266, 212, 281, 505, 481, 414, 195, 108, 503, 146, 631, 622, 612, 77, 485, 186, 28, 184, 92, 471, 534, 32, 162, 454, 501, 188, 660, 317, 112, 461, 343, 274, 403, 609, 227, 64, 279, 613, 241, 591, 327, 75, 152, 652, 237, 661, 611, 190, 498, 247, 420, 233, 182, 280, 278, 219, 415, 243, 50, 615, 147, 284, 145, 629, 616, 643, 523, 166] [] 0)], [(.keep [62, 128, 497, 5, 500, 316, 101, 213, 605, 266, 631, 28, 501, 461, 343, 64, 279, 241, 237, 498, 280, 219, 415, 147, 629, 616, 643] [] 0)], [(.keep [241, 237, 498, 280, 219] [] 0)], [(.last (.pick 280))]]⟩⟩,
  some ⟨false, ⟨(.pick 439), (.pick 439), [[(.keep [471, 640, 631, 445, 591, 208, 439, 618, 229, 257, 231, 509, 596, 504, 336, 418, 176, 334, 644, 403, 328, 549, 578, 327, 373, 485, 112, 458, 528, 391, 376, 353, 45, 48, 415, 444, 659, 470, 503, 187, 93, 351, 317, 172, 532, 86, 524, 367, 605, 421, 193, 290, 603, 404, 67, 27, 572, 252, 667, 209, 254, 196, 431, 536, 318, 261, 595, 224, 332, 340, 434, 276, 666, 539, 114, 570, 181, 599, 115, 289, 341, 368, 623, 274, 417, 349, 559, 597, 199, 548, 211, 600, 546, 454, 65, 312, 30, 544, 73, 200, 121, 396, 625, 629, 654, 25, 262, 152, 523, 215, 585, 81, 117, 174, 477, 32, 338, 518, 469, 321, 652, 286, 598, 258, 658, 107, 6, 638, 637, 329, 320, 347, 287, 277] [] 0), (.keep [471, 640, 631, 445, 591, 208, 439, 618, 229, 257, 231, 509, 596, 504, 336, 418, 176, 334, 644, 403, 328, 549, 578, 327, 373, 485, 112, 458, 528, 391, 376, 353, 45, 48, 415, 444, 659, 470, 503, 187, 93, 351, 317, 172, 532, 86, 524, 367, 605, 421, 193, 290, 603, 404, 67, 27, 572, 252, 667, 209, 254, 196, 431, 536, 318, 261, 595, 224, 332, 340, 434, 276, 666, 539, 114, 570, 181, 599, 115, 289, 341, 368, 623, 274, 417, 349, 559, 597, 199, 548, 211, 600, 546, 454, 65, 312, 30, 544, 73, 200, 121, 396, 625, 629, 654, 25, 262, 152, 523, 215, 585, 81, 117, 174, 477, 32, 338, 518, 469, 321, 652, 286, 598, 258, 658, 107, 6, 637, 329, 320, 347, 287, 277] [] 0)], [(.keep [631, 439, 415, 444, 351, 605, 434, 115, 546, 312, 629, 6, 637] [] 0)], [(.keep [637, 439, 312, 434, 631] [] 0)], [(.last (.pick 439))]]⟩⟩,
  some ⟨false, ⟨(.pick 436), (.pick 436), [[(.keep [423, 455, 333, 106, 598, 194, 130, 589, 141, 458, 533, 251, 142, 289, 474, 110, 318, 182, 38, 160, 177, 402, 157, 546, 554, 249, 648, 639, 454, 221, 349, 168, 395, 534, 412, 185, 379, 539, 394, 314, 649, 140, 382, 111, 653, 541, 663, 631, 49, 441, 456, 436, 42, 537, 254, 344, 65, 406, 627, 167, 294, 286, 401, 6, 119, 475, 374, 20, 387, 540, 380, 569, 174, 118, 225, 240, 202, 14, 585, 187, 626, 209, 578, 622, 661, 502, 310, 278, 257, 522, 494, 588, 422, 50, 176, 198, 538, 481, 615, 355, 411, 214, 446, 370, 95, 262, 72, 493, 121, 479, 464, 590, 348, 351, 64, 610, 445, 597, 398, 656, 92, 320, 16, 179, 487] [] 0)], [(.keep [546, 249, 221, 631, 436, 627, 6, 502, 479, 464, 351, 64, 16] [] 0)], [(.keep [436, 64, 631, 627, 16] [] 0)], [(.last (.pick 436))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [287, 49, 168, 294, 276, 423, 493, 240, 38, 152, 256, 473, 203, 142, 401, 599, 182, 544, 595, 94, 456, 404, 609, 114, 615, 542, 301, 556, 505, 440, 30, 27, 416, 157, 186, 286, 160, 374, 485, 96, 208, 225, 254, 195, 589, 93, 421, 226, 174, 190, 651, 274, 41, 610, 261, 480, 656, 398, 34, 33, 632, 570, 396, 311, 414, 251, 475, 143, 67, 282, 482, 526, 472, 278, 357, 134, 431, 229, 386, 181, 448, 613, 454, 172, 119, 109, 317, 176, 665, 541, 481, 159, 441, 649, 611, 319, 393, 155, 527, 514, 216, 65, 395, 422, 376, 445, 316, 220, 163, 167, 48, 596, 457, 158, 243, 81, 61, 366, 449, 130, 579, 523, 69, 508, 60, 372, 524] [] 0)], [(.keep [256, 599, 542, 208, 225, 226, 480, 656, 134, 613, 665, 527, 216, 316, 163] [] 0)], [(.keep [656, 216, 226, 225, 665] [] 0)], [(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 452), (.pick 452), [[(.keep [477, 120, 176, 539, 503, 540, 400, 631, 75, 212, 285, 44, 367, 68, 12, 469, 380, 142, 646, 163, 651, 610, 189, 473, 158, 652, 493, 145, 596, 611, 152, 30, 78, 476, 494, 412, 349, 171, 438, 465, 421, 395, 177, 233, 514, 214, 452, 663, 251, 525, 580, 175, 370, 440, 571, 185, 519, 600, 629, 327, 409, 414, 404, 344, 645, 355, 121, 95, 82, 243, 5, 240, 230, 157, 480, 170, 434, 261, 582, 291, 343, 474, 134, 168, 278, 555, 593, 186, 60, 199, 445, 382, 319, 546, 613, 499, 647, 475, 648, 72, 150, 126, 628, 27, 481, 132, 416, 46, 48, 394, 655, 662, 228, 435, 531, 630, 166, 282, 103] [] 0)], [(.keep [453, 400, 631, 12, 163, 469, 476, 438, 233, 452, 663, 525, 580, 175, 370, 519, 600, 629, 327, 409, 344, 5, 230, 480, 434, 582, 343, 134, 555, 593, 546, 613, 499, 628, 655, 662, 435, 630] [] 0), (.keep [400, 631, 12, 469, 163, 476, 438, 233, 452, 663, 525, 580, 175, 370, 519, 600, 629, 327, 409, 344, 5, 230, 480, 434, 582, 343, 134, 555, 593, 546, 613, 499, 628, 655, 662, 435, 630] [] 0)], [(.keep [452, 593, 438, 435, 175] [] 0)], [(.last (.pick 452))]]⟩⟩,
  some ⟨false, ⟨(.pick 13), (.pick 13), [[(.keep [283, 248, 2, 171, 81, 609, 91, 47, 197, 314, 559, 462, 404, 206, 589, 194, 535, 338, 542, 137, 632, 426, 6, 585, 550, 498, 295, 200, 647, 614, 325, 541, 151, 570, 527, 658, 400, 274, 465, 163, 618, 57, 122, 212, 657, 561, 78, 643, 347, 312, 635, 210, 517, 131, 233, 104, 577, 392, 203, 249, 141, 34, 98, 291, 402, 504, 357, 475, 145, 284, 661, 500, 516, 375, 258, 118, 631, 92, 431, 332, 574, 147, 241, 596, 521, 296, 381, 457, 344, 636, 242, 13, 578, 223, 67, 183, 53, 460, 333, 473, 331, 430, 102, 327, 660, 605, 16, 655, 144, 142, 560, 54, 287, 150, 26, 348, 518, 231, 507, 65, 448] [] 0)], [(.keep [248, 91, 314, 206, 542, 137, 426, 6, 498, 527, 400, 163, 57, 657, 643, 312, 210, 249, 98, 402, 500, 631, 332, 147, 241, 521, 344, 13, 223, 460, 331, 430, 102, 327, 605, 16, 54, 231, 507] [] 0)], [(.keep [206, 137, 498, 241, 13] [] 0)], [(.last (.pick 13))]]⟩⟩,
  some ⟨false, ⟨(.pick 225), (.pick 225), [[(.keep [202, 648, 285, 333, 214, 469, 183, 255, 541, 653, 18, 92, 575, 140, 646, 198, 613, 301, 611, 642, 548, 94, 60, 538, 68, 446, 324, 71, 185, 490, 412, 347, 289, 166, 326, 641, 431, 449, 39, 516, 372, 142, 72, 130, 44, 261, 194, 592, 313, 225, 571, 527, 523, 78, 323, 458, 288, 70, 170, 515, 392, 552, 407, 126, 184, 14, 391, 405, 197, 163, 481, 636, 474, 413, 290, 169, 550, 576, 420, 614, 558, 473, 294, 119, 463, 342, 640, 522, 193, 174, 479, 158, 199, 422, 620, 159, 259, 47, 150, 496, 525, 133, 433, 107, 76, 75, 381, 348, 108, 542, 560, 5, 401, 619, 27, 187, 310, 227, 253, 470, 146, 659, 352, 561, 645, 302] [] 0)], [(.keep [469, 653, 613, 490, 313, 225, 527, 522, 479, 496, 525, 542, 5, 163, 604, 463] [] 0), (.keep [469, 653, 613, 490, 592, 313, 225, 527, 522, 479, 496, 525, 542, 5, 163, 463] [] 0)], [(.keep [522, 313, 592, 225, 479] [] 0)], [(.last (.pick 225))]]⟩⟩,
  some ⟨false, ⟨(.pick 480), (.pick 480), [[(.keep [262, 41, 561, 119, 469, 534, 384, 317, 413, 373, 187, 277, 548, 188, 321, 347, 407, 656, 324, 294, 310, 167, 529, 596, 505, 394, 503, 196, 282, 518, 93, 386, 109, 454, 179, 273, 201, 320, 185, 523, 180, 582, 362, 480, 508, 506, 441, 69, 342, 513, 349, 642, 476, 295, 485, 493, 576, 78, 417, 483, 255, 661, 68, 617, 79, 515, 418, 209, 136, 421, 549, 658, 198, 261, 48, 543, 449, 382, 432, 47, 2, 50, 336, 125, 42, 45, 276, 222, 371, 65, 586, 38, 472, 190, 245, 644, 30, 319, 26, 8, 229, 504, 168, 612, 72, 326, 427, 619, 117, 494, 92, 199, 640, 592, 75, 140, 301, 111, 433, 646, 86, 329, 260, 212, 566, 281, 80, 274, 122, 368, 195, 367, 252, 554, 670, 585, 568, 19, 600, 659, 608, 375, 399] [] 0)], [(.keep [469, 480, 209, 136, 427, 608] [] 0)], [(.keep [469, 480, 136, 427, 608] [] 0)], [(.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.keep [164, 578, 44, 570, 207, 442, 301, 31, 379, 381, 403, 110, 413, 580, 273, 671, 116, 188, 144, 284, 523, 668, 113, 532, 194, 340, 475, 627, 349, 401, 630, 531, 162, 422, 342, 50, 546, 420, 536, 339, 353, 132, 109, 542, 131, 81, 651, 645, 134, 262, 117, 362, 582, 299, 92, 533, 67, 433, 524, 163, 186, 118, 404, 8, 473, 374, 200, 70, 412, 105, 603, 373, 421, 615, 82, 127, 399, 670, 259, 180, 382, 39, 535, 666, 602, 380, 158, 445, 635, 386, 347, 515, 215, 428, 265, 38, 464, 368, 171, 326, 612, 617, 214, 509, 576, 153, 208, 69, 42, 184, 620, 622, 228, 322, 178, 254, 126, 179, 274, 418, 518, 525, 149, 182, 636, 640, 324, 503, 396, 482, 653] [] 1), (.keep [164, 578, 44, 570, 207, 442, 301, 31, 379, 381, 403, 110, 413, 580, 273, 671, 116, 188, 144, 284, 523, 668, 113, 532, 194, 340, 475, 627, 349, 401, 630, 531, 162, 422, 342, 50, 546, 420, 536, 339, 353, 132, 109, 542, 131, 81, 651, 645, 134, 262, 117, 362, 582, 299, 92, 533, 67, 433, 524, 163, 186, 118, 404, 8, 473, 374, 200, 70, 412, 105, 603, 373, 421, 615, 82, 127, 399, 670, 259, 180, 382, 39, 535, 666, 602, 380, 158, 445, 635, 386, 347, 515, 215, 428, 265, 38, 464, 368, 171, 326, 612, 617, 214, 509, 126, 576, 153, 208, 69, 42, 184, 620, 622, 228, 322, 178, 254, 179, 274, 418, 518, 525, 149, 182, 636, 640, 324, 503, 396, 482, 653] [] 1), (.keep [164, 578, 44, 570, 207, 442, 301, 31, 379, 381, 403, 110, 413, 580, 273, 671, 116, 188, 144, 284, 523, 668, 113, 532, 194, 340, 475, 627, 349, 401, 630, 531, 162, 422, 342, 50, 546, 420, 536, 339, 353, 132, 109, 542, 131, 81, 651, 645, 134, 262, 117, 362, 582, 299, 92, 533, 67, 433, 524, 163, 186, 118, 404, 8, 473, 374, 200, 70, 412, 105, 603, 373, 421, 615, 82, 127, 399, 670, 259, 180, 382, 39, 535, 666, 602, 380, 158, 445, 635, 386, 347, 515, 215, 428, 265, 38, 464, 368, 171, 326, 612, 617, 214, 509, 576, 153, 208, 69, 42, 184, 620, 622, 228, 322, 178, 254, 126, 179, 274, 418, 518, 525, 149, 182, 636, 640, 324, 503, 396, 482, 653] [] 1)]]⟩⟩,
  some ⟨false, ⟨(.pick 13), (.pick 13), [[(.keep [541, 470, 8, 403, 413, 596, 630, 610, 229, 439, 262, 536, 172, 211, 74, 13, 281, 549, 412, 501, 466, 127, 171, 65, 57, 93, 611, 188, 402, 220, 627, 96, 110, 502, 32, 166, 497, 28, 189, 487, 122, 249, 153, 374, 465, 186, 369, 456, 22, 117, 231, 479, 108, 233, 221, 357, 653, 526, 185, 241, 500, 68, 391, 379, 107, 30, 284, 504, 299, 194, 454, 371, 540, 656, 193, 79, 50, 290, 341, 577, 655, 158, 173, 401, 649, 480, 149, 372, 532, 551, 446, 571, 252, 256, 458, 518, 143, 481, 613, 148, 467, 308, 588, 404, 218, 206, 407] [] 0)], [(.keep [630, 439, 211, 74, 13, 501, 466, 57, 402, 627, 502, 497, 28, 487, 249, 369, 22, 231, 479, 233, 221, 653, 241, 500, 656, 655, 173, 480, 551, 256, 613, 148, 467, 308, 218, 206] [] 0)], [(.keep [13, 369, 241, 218, 206] [] 0)], [(.last (.pick 13))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind F with about 3200 checks. -/
def repeat3200F : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 1076088), (.pick 218), [[(.last (.bare 1076088)), (.last (.bare 1076088)), (.last (.bare 1076088))]]⟩⟩,
  some ⟨false, ⟨(.bare 642278), (.bare 642278), [[(.last (.pick 89))]]⟩⟩,
  some ⟨false, ⟨(.pick 435), (.pick 435), [[(.last (.pick 435))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨.other, (.pick 268), [[(.last (.pick 268))]]⟩⟩,
  some ⟨false, ⟨(.bare 591253), (.pick 54), [[(.last (.bare 591253)), (.last (.bare 591253)), (.last (.pick 54))]]⟩⟩,
  some ⟨false, ⟨(.pick 269), (.pick 269), [[(.last (.bare 1217073)), (.last (.pick 269))]]⟩⟩,
  some ⟨false, ⟨(.bare 437645), (.pick 43), [[(.last (.bare 437645)), (.last (.pick 43))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 58), (.pick 58), [[(.last (.bare 591773)), (.last (.bare 591773)), (.last (.pick 58))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind A with about 3200 checks. -/
def repeat3200A : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.pick 437), (.pick 437), [[(.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.pick 437), [[(.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.pick 437), [[(.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 312), (.pick 312), [[(.last (.pick 312))]]⟩⟩,
  some ⟨false, ⟨(.pick 437), (.bare 2308163), [[(.last (.bare 2308163)), (.last (.pick 437))]]⟩⟩,
  some ⟨false, ⟨(.bare 642278), (.bare 642278), [[(.last (.bare 642278)), (.last (.pick 91))]]⟩⟩,
  some ⟨false, ⟨(.bare 1070329), (.pick 213), [[(.last (.bare 1070329)), (.last (.pick 213))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 3351478), (.pick 551), [[(.last (.bare 3351478)), (.last (.pick 551))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind N with about 3200 checks. -/
def repeat3200N : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 829166), (.bare 829166), [[(.last (.pick 143))]]⟩⟩,
  some ⟨false, ⟨(.pick 665), (.pick 665), [[(.last (.pick 665))]]⟩⟩,
  some ⟨false, ⟨(.bare 2000622), (.bare 2000622), [[(.last (.bare 2000622)), (.last (.pick 382))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1774721), (.bare 1774721), [[(.last (.pick 361))]]⟩⟩,
  some ⟨false, ⟨(.pick 567), (.pick 567), [[(.last (.bare 3663205)), (.last (.bare 3663205)), (.last (.pick 567))]]⟩⟩,
  some ⟨false, ⟨(.pick 653), (.pick 653), [[(.last (.bare 5963022)), (.last (.pick 653))]]⟩⟩,
  some ⟨false, ⟨(.pick 458), (.pick 458), [[(.last (.bare 2574455)), (.last (.pick 458))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.pick 534), (.bare 3191396), [[(.last (.pick 534))]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind U with about 3200 checks. -/
def repeat3200U : Record (List (Option Repeated)) :=
  { value := [
  some ⟨false, ⟨(.bare 2354222), (.bare 2354222), [[(.last (.bare 2354222)), (.last (.bare 642278)), (.last (.pick 438))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1876368), (.pick 369), [[(.last (.bare 1876368)), (.last (.bare 1876368)), (.last (.pick 369))]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 2706873), [[(.last (.pick 480))]]⟩⟩,
  some ⟨false, ⟨(.bare 1215097), (.bare 1215097), [[(.last (.bare 1215097)), (.last (.bare 1215097)), (.last (.bare 1644500))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 2706873), (.bare 5989048), [[(.last (.bare 5989048)), (.last (.pick 657))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩,
  some ⟨false, ⟨(.bare 1785472), (.bare 1785472), [[(.last (.bare 1785472)), (.last (.pick 363))]]⟩⟩,
  some ⟨false, ⟨.abstain, .abstain, [[(.last .abstain)]]⟩⟩],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

/-- what Haiku answered in the repeat to the tasks of kind R with about 3200 checks. -/
def repeat3200R : Record (List (Option Repeated)) :=
  { value := [
  some ⟨true, ⟨(.pick 257), (.pick 257), [[(.keep [] [1151410, 1191268, 5014815, 4656652, 106535, 106535, 654420, 679341, 2450539, 3861052] 0), (.keep [239, 257, 632, 622, 10, 11, 93, 95, 446, 581] [] 0)], [(.last (.pick 257))]]⟩⟩,
  some ⟨true, ⟨(.pick 134), (.pick 134), [[(.keep [579, 18, 239, 622, 10, 11, 209, 619, 134, 493] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨true, ⟨(.pick 134), (.pick 134), [[(.keep [263, 579, 578, 208, 11, 362, 95, 119, 134, 588] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨false, ⟨(.pick 211), (.pick 211), [[(.keep [] [3853707, 246571, 448279, 5014815, 1783444, 679341, 2450539, 1064687, 2000531, 2841280] 0), (.keep [579, 18, 44, 632, 362, 95, 446, 211, 381, 493] [] 0)], [(.last (.pick 211))]]⟩⟩,
  some ⟨false, ⟨(.pick 134), (.pick 134), [[(.keep [578, 239, 632, 145, 93, 362, 134, 465, 45, 211] [] 0)], [(.last (.pick 134))]]⟩⟩,
  some ⟨true, ⟨(.pick 257), (.pick 257), [[(.keep [578, 257, 208, 11, 619, 134, 411, 381, 493, 162] [] 0)], [(.last (.pick 257))]]⟩⟩,
  some ⟨true, ⟨(.pick 204), (.pick 204), [[(.keep [578, 257, 570, 10, 431, 465, 411, 588, 204, 174] [] 0)], [(.last (.pick 204))]]⟩⟩,
  some ⟨true, ⟨(.bare 1064687), (.bare 1064687), [[(.keep [] [448279, 1151410, 1191268, 4656652, 842712, 1064414, 106535, 4521478, 1064687, 4521478] 0), (.keep [] [448279, 1151410, 1191268, 4656652, 842712, 1064414, 106535, 4521478, 1064687, 4521478] 0), (.keep [] [448279, 1151410, 1191268, 4656652, 842712, 1064414, 106535, 4521478, 1064687, 4521478] 0)]]⟩⟩,
  some ⟨true, ⟨.abstain, .abstain, [[(.keep [579, 18, 578, 239, 622, 145, 11, 93, 446, 381] [] 0)], [(.last .abstain)]]⟩⟩,
  none],
    intake := { source := "sha256:f0af6ac98a7548d4c79cfb7b435b191aff77b0339538b8142fe8875ec6dbb500; sha256:36b06ac85f07e0f7bb9275dd893e1d6310b5ede37a9dd00305a963b58c8bf89a; sha256:939bbd24aa2f7f6eb456f17ad19cbc1e6bb003ecc900606c59be891e69d1cc6b", entered := "2026-12-23", route := "output: claude-haiku-5-5 (claude CLI), benchmarks/fig2b/scale_run.py on corrected records; the model run was not repeated by Lean", submitter := "Daesere" } }

end Organum.Results

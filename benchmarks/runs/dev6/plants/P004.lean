import Organum.Core

namespace Organum

/-- how this file came in. -/
def W1964327466_intake : Intake :=
  { source := "sha256:312a2f758a18d4f78e31d1fb573b54bfd87244e49a1a2ec29517316753c76902", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- The geometry of a carbon-carbon double bond in a fatty-acid chain. -/
inductive BondGeometry where
  /-- the two chain segments lie on the same side of the double bond -/
  | cis
  /-- the two chain segments lie on opposite sides of the double bond -/
  | trans
  deriving Repr, DecidableEq

/-- A set of double-bond positions (Δn, counted from the carboxyl carbon). -/
inductive BondPositions where
  /-- every position from `lo` to `hi` inclusive -/
  | span (lo hi : Nat)
  /-- exactly the listed positions -/
  | listed (ps : List Nat)
  deriving Repr, DecidableEq

/-- Whether a double-bond position belongs to the set. -/
def BondPositions.has : BondPositions → Nat → Bool
  | .span lo hi, n => decide (lo ≤ n) && decide (n ≤ hi)
  | .listed ps, n => ps.contains n

/-- A group of octadecenoic acid (monounsaturated C18 fatty acid) isomers that share
    one double-bond geometry, given by their double-bond positions. -/
structure OctadecenoicGroup where
  /-- the double-bond geometry of every isomer in the group -/
  geometry : BondGeometry
  /-- the double-bond positions of the isomers in the group -/
  positions : BondPositions
  deriving Repr, DecidableEq

/-- How the micro-organisms and the fatty-acid substrate were brought together. -/
inductive HydrogenationSystem where
  /-- pure cultures grown to near maximal optical density, then added to the substrate -/
  | lateLogCultureAdded
  /-- pure cultures grown from a small inoculum in medium already holding the substrate -/
  | growingFromInoculum
  /-- mixed micro-organisms of strained rumen fluid incubated with the substrate -/
  | strainedRumenFluid
  deriving Repr, DecidableEq

/-- Time elapsed after the substrate and the organisms were combined
    (for growing cultures: after inoculation). -/
inductive Elapsed where
  /-- a time in hours -/
  | hours (h : Rat)
  /-- a time in minutes -/
  | minutes (m : Rat)
  deriving Repr, DecidableEq

/-- A percentage as the paper states it. -/
inductive StatedPercent where
  /-- a single value stated without qualification -/
  | stated (v : Rat)
  /-- a single value stated as approximate -/
  | approximately (v : Rat)
  /-- a range stated across a group of substrates, from `lo` to `hi` -/
  | between (lo hi : Rat)
  deriving Repr, DecidableEq

/-- The smallest value a stated percentage allows (the nominal value for single values). -/
def StatedPercent.least : StatedPercent → Rat
  | .stated v => v
  | .approximately v => v
  | .between lo _ => lo

/-- The largest value a stated percentage allows (the nominal value for single values). -/
def StatedPercent.greatest : StatedPercent → Rat
  | .stated v => v
  | .approximately v => v
  | .between _ hi => hi

/-- A reported percentage of an octadecenoic acid substrate found converted to stearic acid. -/
structure StearicConversion where
  /-- the organisms that did the hydrogenation -/
  organisms : String
  /-- how organisms and substrate were combined -/
  system : HydrogenationSystem
  /-- the substrate isomers the value is stated for -/
  substrate : OctadecenoicGroup
  /-- time after combining at which the value holds -/
  elapsed : Elapsed
  /-- percent of the substrate converted to stearic acid -/
  percentConverted : StatedPercent
  /-- how the value relates to the isomers of the group -/
  scope : String
  /-- how the conversion was measured -/
  method : String
  /-- where the value comes from -/
  source : String

/-- A qualitative outcome reported for the hydrogenation of a substrate. -/
inductive HydrogenationOutcome where
  /-- some of the substrate was hydrogenated (amount not given) -/
  | toSomeExtent
  deriving Repr, DecidableEq

/-- A qualitative hydrogenation outcome reported for several substrate groups. -/
structure HydrogenationOutcomeReport where
  /-- the organisms that did the hydrogenation -/
  organisms : String
  /-- how organisms and substrate were combined -/
  system : HydrogenationSystem
  /-- the substrate groups, each incubated as individual isomers -/
  substrates : List OctadecenoicGroup
  /-- incubation time after combining -/
  elapsed : Elapsed
  /-- the outcome reported for every isomer of every group -/
  outcome : HydrogenationOutcome
  /-- where the report comes from -/
  source : String

/-- A reported ordering of stearic acid yields from two substrates at given times. -/
structure StearicYieldOrdering where
  /-- the organisms that did the hydrogenation -/
  organisms : String
  /-- how organisms and substrate were combined -/
  system : HydrogenationSystem
  /-- the times at which the ordering was reported -/
  times : List Elapsed
  /-- the substrate that gave the higher yield of stearic acid -/
  higher : OctadecenoicGroup
  /-- the substrate that gave the lower yield of stearic acid -/
  lower : OctadecenoicGroup
  /-- where the report comes from -/
  source : String

/-- The bacterium used for all pure-culture work of the paper. -/
def fusocillusStrain : String :=
  "rumen Fusocillus sp. strain T344 (NCIB 11026), in a fatty-acid-free defined medium"

/-- How stearic acid was measured in the pure-culture experiments. -/
def fusocillusMethod : String :=
  "whole cultures (medium and cells) extracted; fatty acid methyl esters analysed by gas-liquid chromatography against an internal standard"

/-- The mixed rumen organisms of the comparative experiment. -/
def rumenFluidOrganisms : String :=
  "mixed micro-organisms of rumen fluid strained through muslin, taken from a fistulated Clun Forest wether (sheep) fed hay and crushed oats"

/-- cis and trans Δ5 to Δ13 isomers, each hydrogenated to some extent by late-log-phase cultures in 3 h.  Taken from an earlier study that the paper cites. -/
def R48f4ebb8458e22cb : Record HydrogenationOutcomeReport :=
  { value := { organisms := fusocillusStrain, system := .lateLogCultureAdded,
               substrates := [⟨.cis, .span 5 13⟩, ⟨.trans, .span 5 13⟩],
               elapsed := .hours 3, outcome := .toSomeExtent,
               source := "this paper, summary item 2; per-isomer values shown only in Fig. 1" },
    intake := W1964327466_intake }

/-- cis Δ5 to Δ11, late-log-phase cultures, 3 h: conversion to stearic acid stated as a range across the group. -/
def R49b84689f1f2af03 : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .lateLogCultureAdded,
               substrate := ⟨.cis, .span 5 11⟩, elapsed := .hours 3,
               percentConverted := .between 73 79,
               scope := "one range stated for the group, the larger value printed first; per-isomer values only in Fig. 1",
               method := fusocillusMethod, source := "this paper, summary item 2" },
    intake := W1964327466_intake }

/-- cis Δ12, late-log-phase cultures, 3 h: conversion to stearic acid. -/
def R32cf3e0d733dd4bf : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .lateLogCultureAdded,
               substrate := ⟨.cis, .listed [12]⟩, elapsed := .hours 3,
               percentConverted := .stated 30,
               scope := "value stated for this isomer",
               method := fusocillusMethod, source := "this paper, summary item 2" },
    intake := W1964327466_intake }

/-- cis Δ13, late-log-phase cultures, 3 h: conversion to stearic acid. -/
def Rcad982e9208a89ff : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .lateLogCultureAdded,
               substrate := ⟨.cis, .listed [13]⟩, elapsed := .hours 3,
               percentConverted := .stated 5,
               scope := "value stated for this isomer",
               method := fusocillusMethod, source := "this paper, summary item 2" },
    intake := W1964327466_intake }

/-- trans Δ8, Δ9 and Δ10, late-log-phase cultures, 3 h: conversion to stearic acid. -/
def R8630183ae8372ce1 : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .lateLogCultureAdded,
               substrate := ⟨.trans, .span 8 10⟩, elapsed := .hours 3,
               percentConverted := .stated 45,
               scope := "one value stated for the group",
               method := fusocillusMethod, source := "this paper, summary item 2" },
    intake := W1964327466_intake }

/-- cis Δ2, Δ4 and Δ5, growing cultures, 24 h after inoculation: conversion to stearic acid. -/
def R8b6e0fbd080c0dca : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .growingFromInoculum,
               substrate := ⟨.cis, .listed [2, 4, 5]⟩, elapsed := .hours 24,
               percentConverted := .stated 90,
               scope := "one value stated for the group",
               method := fusocillusMethod, source := "this paper, summary item 3" },
    intake := W1964327466_intake }

/-- cis Δ6 to Δ12, growing cultures, 24 h after inoculation: conversion to stearic acid. -/
def R5a77f8a3c83c4107 : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .growingFromInoculum,
               substrate := ⟨.cis, .span 6 12⟩, elapsed := .hours 24,
               percentConverted := .approximately 75,
               scope := "one approximate value stated for the group",
               method := fusocillusMethod, source := "this paper, summary item 3" },
    intake := W1964327466_intake }

/-- trans Δ8 to Δ10, growing cultures, 24 h after inoculation: conversion to stearic acid. -/
def Re516740b41195f17 : Record StearicConversion :=
  { value := { organisms := fusocillusStrain, system := .growingFromInoculum,
               substrate := ⟨.trans, .span 8 10⟩, elapsed := .hours 24,
               percentConverted := .approximately 75,
               scope := "one approximate value stated for the group",
               method := fusocillusMethod, source := "this paper, summary item 3" },
    intake := W1964327466_intake }

/-- Growing cultures at 6 and 12 h: Δ9-trans gave higher stearic acid yields than Δ9-cis. -/
def R94d4f3dc257734cd : Record StearicYieldOrdering :=
  { value := { organisms := fusocillusStrain, system := .growingFromInoculum,
               times := [.hours 6, .hours 12],
               higher := ⟨.trans, .listed [9]⟩, lower := ⟨.cis, .listed [9]⟩,
               source := "this paper, summary item 3; values shown only in Figs. 2 and 3" },
    intake := W1964327466_intake }

/-- Rumen fluid, radiolabelled oleic acid (cis Δ9), 15 min: conversion to stearic acid. -/
def R76cf6b7abd08d917 : Record StearicConversion :=
  { value := { organisms := rumenFluidOrganisms, system := .strainedRumenFluid,
               substrate := ⟨.cis, .listed [9]⟩, elapsed := .minutes 15,
               percentConverted := .stated 35,
               scope := "value stated for this substrate", method := "radiolabelled substrate; measurement not described",
               source := "this paper, Results" },
    intake := W1964327466_intake }

/-- Rumen fluid, radiolabelled oleic acid (cis Δ9), 30 min: conversion to stearic acid. -/
def Rf5b028af635b2a00 : Record StearicConversion :=
  { value := { organisms := rumenFluidOrganisms, system := .strainedRumenFluid,
               substrate := ⟨.cis, .listed [9]⟩, elapsed := .minutes 30,
               percentConverted := .stated 50,
               scope := "value stated for this substrate", method := "radiolabelled substrate; measurement not described",
               source := "this paper, Results" },
    intake := W1964327466_intake }

/-- Rumen fluid, radiolabelled oleic acid (cis Δ9), 60 min: conversion to stearic acid. -/
def Rcb662cb073a24508 : Record StearicConversion :=
  { value := { organisms := rumenFluidOrganisms, system := .strainedRumenFluid,
               substrate := ⟨.cis, .listed [9]⟩, elapsed := .minutes 60,
               percentConverted := .stated 62,
               scope := "value stated for this substrate", method := "radiolabelled substrate; measurement not described",
               source := "this paper, Results" },
    intake := W1964327466_intake }

/-- Rumen fluid, radiolabelled elaidic acid (trans Δ9), 15 min: conversion to stearic acid. -/
def Rc98557ffdddd7315 : Record StearicConversion :=
  { value := { organisms := rumenFluidOrganisms, system := .strainedRumenFluid,
               substrate := ⟨.trans, .listed [9]⟩, elapsed := .minutes 15,
               percentConverted := .stated 3,
               scope := "value stated for this substrate", method := "radiolabelled substrate; measurement not described",
               source := "this paper, Results" },
    intake := W1964327466_intake }

/-- Rumen fluid, radiolabelled elaidic acid (trans Δ9), 30 min: conversion to stearic acid. -/
def R8d1d6098abe934e9 : Record StearicConversion :=
  { value := { organisms := rumenFluidOrganisms, system := .strainedRumenFluid,
               substrate := ⟨.trans, .listed [9]⟩, elapsed := .minutes 30,
               percentConverted := .stated 19,
               scope := "value stated for this substrate", method := "radiolabelled substrate; measurement not described",
               source := "this paper, Results" },
    intake := W1964327466_intake }

/-- Rumen fluid, radiolabelled elaidic acid (trans Δ9), 60 min: conversion to stearic acid. -/
def Rd5ddf9df10b4323a : Record StearicConversion :=
  { value := { organisms := rumenFluidOrganisms, system := .strainedRumenFluid,
               substrate := ⟨.trans, .listed [9]⟩, elapsed := .minutes 60,
               percentConverted := .stated 33,
               scope := "value stated for this substrate", method := "radiolabelled substrate; measurement not described",
               source := "this paper, Results" },
    intake := W1964327466_intake }

/-- Claim 1: The cis and trans delta 5 to delta 13 isomers were all hydrogenated to some extent by late-log-phase cultures added to suspensions of individual isomers and incubated for a further 3 h. -/
theorem W1964327466_claim_1 :
    R48f4ebb8458e22cb.value.system = HydrogenationSystem.lateLogCultureAdded ∧
    R48f4ebb8458e22cb.value.substrates =
      [OctadecenoicGroup.mk .cis (.span 5 13), OctadecenoicGroup.mk .trans (.span 5 13)] ∧
    R48f4ebb8458e22cb.value.elapsed = Elapsed.hours 3 ∧
    R48f4ebb8458e22cb.value.outcome = HydrogenationOutcome.toSomeExtent := by
  decide +kernel

/-- Claim 2: Of the cis-isomers, delta 5 to delta 11 (79-73% conversion to stearic acid) were the preferred substrates.
    "Of the cis-isomers" is read as the cis Δ5 to Δ13 isomers of the sentence before; the
    late-log values of cis Δ2 and Δ4 are shown only in Fig. 1. "Preferred" is taken as the
    paper's own measure, conversion to stearic acid: the Δ5 to Δ11 range lies above the
    conversions of cis Δ12 and Δ13. -/
theorem W1964327466_claim_2 :
    R49b84689f1f2af03.value.substrate = OctadecenoicGroup.mk .cis (.span 5 11) ∧
    R49b84689f1f2af03.value.percentConverted = StatedPercent.between 73 79 ∧
    R32cf3e0d733dd4bf.value.system = R49b84689f1f2af03.value.system ∧
    Rcad982e9208a89ff.value.system = R49b84689f1f2af03.value.system ∧
    R32cf3e0d733dd4bf.value.substrate = OctadecenoicGroup.mk .cis (.listed [12]) ∧
    Rcad982e9208a89ff.value.substrate = OctadecenoicGroup.mk .cis (.listed [13]) ∧
    R32cf3e0d733dd4bf.value.percentConverted.greatest < R49b84689f1f2af03.value.percentConverted.least ∧
    Rcad982e9208a89ff.value.percentConverted.greatest < R49b84689f1f2af03.value.percentConverted.least := by
  decide +kernel

/-- Claim 3: delta 12-cis- (30%) and delta 13-cis-isomers (5%) were poorly hydrogenated.
    The stated conversions are proved.
    not stated: poorly: the paper gives no threshold or test for poor hydrogenation. -/
theorem W1964327466_claim_3 :
    R32cf3e0d733dd4bf.value.substrate = OctadecenoicGroup.mk .cis (.listed [12]) ∧
    R32cf3e0d733dd4bf.value.percentConverted = StatedPercent.stated 30 ∧
    Rcad982e9208a89ff.value.substrate = OctadecenoicGroup.mk .cis (.listed [13]) ∧
    Rcad982e9208a89ff.value.percentConverted = StatedPercent.stated 5 := by
  decide +kernel

/-- Claim 4: Of the trans-isomers, delta 8, delta 9 and delta 10 were 45% converted to stearic acid, the other isomers were poorly hydrogenated.
    The stated 45% for trans Δ8 to Δ10 is proved; the other trans isomers have values only in Fig. 1.
    not stated: poorly: the paper gives no threshold or test for poor hydrogenation. -/
theorem W1964327466_claim_4 :
    R8630183ae8372ce1.value.system = HydrogenationSystem.lateLogCultureAdded ∧
    R8630183ae8372ce1.value.substrate = OctadecenoicGroup.mk .trans (.span 8 10) ∧
    R8630183ae8372ce1.value.percentConverted = StatedPercent.stated 45 := by
  decide +kernel

/-- Claim 5: These results are in agreement with less extensive studies using sheep rumen micro-organisms.
    The sheep rumen study is read as this paper's rumen-fluid experiment, which used only the
    Δ9 isomers (less extensive). Proved: in sheep rumen fluid oleic (cis Δ9) was converted more than
    elaidic (trans Δ9) at 15, 30 and 60 min, and with late-log cultures cis Δ9 (in the Δ5 to Δ11
    range) was converted more than trans Δ9.
    not stated: in agreement: the paper gives no test of agreement; the shared ordering cis Δ9 above trans Δ9 is what is proved. -/
theorem W1964327466_claim_5 :
    R76cf6b7abd08d917.value.system = HydrogenationSystem.strainedRumenFluid ∧
    Rc98557ffdddd7315.value.system = HydrogenationSystem.strainedRumenFluid ∧
    R76cf6b7abd08d917.value.substrate = OctadecenoicGroup.mk .cis (.listed [9]) ∧
    Rc98557ffdddd7315.value.substrate = OctadecenoicGroup.mk .trans (.listed [9]) ∧
    Rc98557ffdddd7315.value.percentConverted.greatest < R76cf6b7abd08d917.value.percentConverted.least ∧
    R8d1d6098abe934e9.value.percentConverted.greatest < Rf5b028af635b2a00.value.percentConverted.least ∧
    Rd5ddf9df10b4323a.value.percentConverted.greatest < Rcb662cb073a24508.value.percentConverted.least ∧
    R49b84689f1f2af03.value.substrate.positions.has 9 = true ∧
    R8630183ae8372ce1.value.substrate.positions.has 9 = true ∧
    R8630183ae8372ce1.value.percentConverted.greatest < R49b84689f1f2af03.value.percentConverted.least := by
  decide +kernel

/-- Claim 6: When cultures were grown from small inocula in media containing individual isomers more extensive hydrogenation was found than with late-log-phase cultures.
    Proved for each isomer with values in both systems where the stated values can be ordered:
    cis Δ5 (24 h growing 90% vs late-log at most 79%), cis Δ12 (about 75% vs 30%) and trans Δ8 to Δ10
    (about 75% vs 45%). Growing cultures are compared at 24 h, late-log cultures at 3 h. For cis Δ6 to
    Δ11 the stated values (about 75% vs a 73-79% range) cannot be ordered.
    not stated: more extensive: the paper gives no overall test; only per-isomer comparisons are proved. -/
theorem W1964327466_claim_6 :
    R8b6e0fbd080c0dca.value.system = HydrogenationSystem.growingFromInoculum ∧
    R5a77f8a3c83c4107.value.system = HydrogenationSystem.growingFromInoculum ∧
    Re516740b41195f17.value.system = HydrogenationSystem.growingFromInoculum ∧
    R49b84689f1f2af03.value.system = HydrogenationSystem.lateLogCultureAdded ∧
    R32cf3e0d733dd4bf.value.system = HydrogenationSystem.lateLogCultureAdded ∧
    R8630183ae8372ce1.value.system = HydrogenationSystem.lateLogCultureAdded ∧
    R8b6e0fbd080c0dca.value.substrate.geometry = R49b84689f1f2af03.value.substrate.geometry ∧
    R8b6e0fbd080c0dca.value.substrate.positions.has 5 = true ∧
    R49b84689f1f2af03.value.substrate.positions.has 5 = true ∧
    R49b84689f1f2af03.value.percentConverted.greatest < R8b6e0fbd080c0dca.value.percentConverted.least ∧
    R5a77f8a3c83c4107.value.substrate.geometry = R32cf3e0d733dd4bf.value.substrate.geometry ∧
    R5a77f8a3c83c4107.value.substrate.positions.has 12 = true ∧
    R32cf3e0d733dd4bf.value.substrate.positions.has 12 = true ∧
    R32cf3e0d733dd4bf.value.percentConverted.greatest < R5a77f8a3c83c4107.value.percentConverted.least ∧
    Re516740b41195f17.value.substrate = R8630183ae8372ce1.value.substrate ∧
    R8630183ae8372ce1.value.percentConverted.greatest < Re516740b41195f17.value.percentConverted.least := by
  decide +kernel

/-- Claim 7: At 24 h, cis delta 2, delta 4 and delta 5 gave the highest conversions to stearic acid (90%) followed by the cis delta 6 to delta 12 and trans delta 8 to delta 10 isomers (approximately 75%)
    The stated values and the order between the two groups the sentence names are proved; 24-h
    values of the remaining isomers appear only in Figs. 2 and 3. -/
theorem W1964327466_claim_7 :
    R8b6e0fbd080c0dca.value.substrate = OctadecenoicGroup.mk .cis (.listed [2, 4, 5]) ∧
    R8b6e0fbd080c0dca.value.elapsed = Elapsed.hours 24 ∧
    R8b6e0fbd080c0dca.value.percentConverted = StatedPercent.stated 90 ∧
    R5a77f8a3c83c4107.value.substrate = OctadecenoicGroup.mk .cis (.span 6 12) ∧
    R5a77f8a3c83c4107.value.elapsed = Elapsed.hours 24 ∧
    R5a77f8a3c83c4107.value.percentConverted = StatedPercent.approximately 75 ∧
    Re516740b41195f17.value.substrate = OctadecenoicGroup.mk .trans (.span 8 10) ∧
    Re516740b41195f17.value.elapsed = Elapsed.hours 24 ∧
    Re516740b41195f17.value.percentConverted = StatedPercent.approximately 75 ∧
    R5a77f8a3c83c4107.value.percentConverted.greatest < R8b6e0fbd080c0dca.value.percentConverted.least ∧
    Re516740b41195f17.value.percentConverted.greatest < R8b6e0fbd080c0dca.value.percentConverted.least := by
  decide +kernel

/-- Claim 8: at 6 and 12 h delta 9-trans gave higher yields of stearic acid than delta 9-cis -/
theorem W1964327466_claim_8 :
    R94d4f3dc257734cd.value.system = HydrogenationSystem.growingFromInoculum ∧
    R94d4f3dc257734cd.value.times = [Elapsed.hours 6, Elapsed.hours 12] ∧
    R94d4f3dc257734cd.value.higher = OctadecenoicGroup.mk .trans (.listed [9]) ∧
    R94d4f3dc257734cd.value.lower = OctadecenoicGroup.mk .cis (.listed [9]) := by
  decide +kernel

end Organum

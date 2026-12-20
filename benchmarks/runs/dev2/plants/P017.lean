import Organum.Core
import Organum.W2898260170

namespace Organum

/-- how this file came in. -/
def W2120350077_intake : Intake :=
  { source := "sha256:b47f68067422cc622659c95ce165ad267ff9180e02ede53028172d0e4ec6266f", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0+39497f070407", submitter := "organum-reader" }

/-- the unit in which a molar concentration is printed. -/
inductive MolarUnit where
  /-- nM -/
  | nanomolar
  /-- µM -/
  | micromolar

/-- how many nanomolar one of the unit is. -/
def MolarUnit.inNanomolar : MolarUnit → Rat
  | .nanomolar => 1
  | .micromolar => 1000

/-- a magnitude as printed: one number, perhaps with a "±" figure, or a range. It differs from
    `PrintedInterval`, which is a confidence interval with a level. -/
inductive StatedMagnitude where
  /-- one number, with the figure printed after "±" if there is one -/
  | point (value : Rat) (plusMinus : Option Rat)
  /-- a range "low to high" -/
  | range (low high : Rat)

/-- the lowest value stated: the number itself, or the lower end of a range. The "±" figure
    is not used. -/
def StatedMagnitude.lowest : StatedMagnitude → Rat
  | .point v _ => v
  | .range l _ => l

/-- the highest value stated: the number itself, or the upper end of a range. The "±" figure
    is not used. -/
def StatedMagnitude.highest : StatedMagnitude → Rat
  | .point v _ => v
  | .range _ h => h

/-- a molar concentration as printed, with its unit. -/
structure StatedConcentration where
  /-- the number or range printed -/
  magnitude : StatedMagnitude
  /-- the unit printed -/
  unit : MolarUnit

/-- the lowest value stated, converted to nM. -/
def StatedConcentration.lowestNM (c : StatedConcentration) : Rat :=
  c.magnitude.lowest * c.unit.inNanomolar

/-- the highest value stated, converted to nM. -/
def StatedConcentration.highestNM (c : StatedConcentration) : Rat :=
  c.magnitude.highest * c.unit.inNanomolar

/-- a small molecule whose binding is studied. -/
structure BindingLigand where
  /-- the name used in the paper -/
  name : String
  /-- what the paper says it is -/
  description : String

/-- whether a protein that can polymerize is free or assembled. -/
inductive ProteinAssemblyState where
  /-- not assembled into polymers -/
  | nonPolymerized
  /-- the tips of assembled polymers -/
  | polymerTips

/-- a protein as it was presented for binding. -/
structure ProteinPreparation where
  /-- the protein -/
  protein : String
  /-- where the protein was isolated from; `none` if not stated -/
  isolatedFrom : Option String
  /-- its assembly state; `none` if not stated for this preparation -/
  assembly : Option ProteinAssemblyState
  /-- its concentration when the preparation was made; `none` if not stated -/
  concentration : Option StatedConcentration
  /-- the medium it was in, as stated; `none` if not stated -/
  medium : Option String

/-- what a ligand was tested for binding to. -/
inductive BindingTarget where
  /-- whole cultured cells, by the name of the line and its description -/
  | cells (line : String) (description : String)
  /-- a protein itself, not enclosed in cells or vesicles -/
  | protein (preparation : ProteinPreparation)
  /-- lipid vesicles of the kind described, with the protein enclosed in them;
      `none` if they were empty -/
  | vesicles (kind : String) (contents : Option ProteinPreparation)

/-- the target is vesicles that enclose the named protein in the given assembly state. -/
def BindingTarget.IsVesiclesLoadedWith
    (t : BindingTarget) (protein : String) (state : ProteinAssemblyState) : Prop :=
  match t with
  | .vesicles _ (some c) => c.protein = protein ∧ c.assembly = some state
  | _ => False

/-- a reported equilibrium dissociation constant of a ligand for a target. A lower constant
    means a higher affinity. -/
structure DissociationConstantEstimate where
  /-- the ligand -/
  ligand : BindingLigand
  /-- what it binds to -/
  target : BindingTarget
  /-- what the paper calls the quantity -/
  quantity : String
  /-- the value as stated -/
  kd : StatedConcentration
  /-- what the "±" figure is; `none` if not stated or if there is no such figure -/
  spreadMeaning : Option String
  /-- the number of independent experiments; `none` if not stated -/
  experiments : Option Nat
  /-- the conditions of the measurement; `none` if not stated -/
  conditions : Option String
  /-- how it was obtained; `none` if not stated -/
  method : Option String
  /-- where the value comes from -/
  origin : ReportedOrigin
  /-- the part of the paper that gives the value -/
  statedIn : String

/-- a reported binding result given in words, without a constant. It differs from
    `DissociationConstantEstimate`, which holds a number. -/
structure QualitativeBindingResult where
  /-- the ligand -/
  ligand : BindingLigand
  /-- what it was tested on -/
  target : BindingTarget
  /-- the finding, as stated -/
  finding : String
  /-- the conditions; `none` if not stated -/
  conditions : Option String
  /-- the number of independent experiments; `none` if not stated -/
  experiments : Option Nat
  /-- where the result comes from -/
  origin : ReportedOrigin
  /-- the part of the paper that gives the result -/
  statedIn : String

/-- for the same ligand, every value stated for the dissociation constant `x` lies strictly
    below every value stated for `y`. This compares stated values and is not a
    statistical test. -/
def DissociationConstantEstimate.HigherAffinityThan
    (x y : DissociationConstantEstimate) : Prop :=
  x.ligand = y.ligand ∧ x.kd.highestNM < y.kd.lowestNM

/-- for the same ligand, the stated dissociation constant `x` lies within the span of those
    in the list: one of them is at or below it and one is at or above it. -/
def DissociationConstantEstimate.WithinSpanOf
    (x : DissociationConstantEstimate) (xs : List DissociationConstantEstimate) : Prop :=
  (∃ a, a ∈ xs ∧ a.ligand = x.ligand ∧ a.kd.highestNM ≤ x.kd.lowestNM) ∧
  (∃ b, b ∈ xs ∧ b.ligand = x.ligand ∧ x.kd.highestNM ≤ b.kd.lowestNM)

/-- a model system reproduces the high affinity seen in the original systems: its constant
    lies within the span of theirs, and both theirs and its own show a higher affinity than
    every reference constant. "High" therefore means higher than the references, and no
    numerical margin is set. -/
def RecapitulatesHighAffinity (model : DissociationConstantEstimate)
    (originals references : List DissociationConstantEstimate) : Prop :=
  model.WithinSpanOf originals ∧
  (∀ s, s ∈ originals → ∀ r, r ∈ references → s.HigherAffinityThan r) ∧
  (∀ r, r ∈ references → model.HigherAffinityThan r)

/-- the maytansinoid S-methyl DM1. -/
def sMethylDM1 : BindingLigand :=
  { name := "S-methyl DM1"
    description := "highly cytotoxic maytansinoid, N2'-deacetyl-N2'-[3-(methylthio)-1-oxopropyl]-maytansine" }

/-- paclitaxel. -/
def paclitaxelLigand : BindingLigand :=
  { name := "paclitaxel"
    description := "microtubule-binding compound that triggers tubulin polymerization" }

/-- the conditions of the cell-binding experiments with S-methyl DM1, as stated. -/
def cellBindingConditions : String :=
  "cells in culture medium at 37 °C, exposed long enough to reach binding equilibrium (determined for each cell line and concentration)"

/-- how the dissociation constants for cells were obtained, as stated. -/
def cellBindingMethod : String :=
  "equilibrium binding of the 3[H]-labeled compound, some samples with an excess of the non-labeled compound (5 μM S-methyl DM1 or 50 μM paclitaxel); cells washed, cell-associated radioactivity counted by liquid scintillation; Kd determined with GraphPad Prism"

/-- the conditions of the liposome-binding experiments, as stated. -/
def liposomeBindingConditions : String :=
  "PBS/BSA, 37 °C, 1.5 h (for liposomes made with 97 μM tubulin, equilibrium was reached within 1 h)"

/-- the kind of liposomes used, as stated. -/
def dopcLiposomes : String :=
  "1,2-dioleoyl-sn-glycero-3-phosphocholine liposomes with the fluorescent lipid marker DilC18(3), formed with a mini-extruder and a 0.4 μm membrane"

/-- the liposomes in which 97 μM non-polymerized tubulin was entrapped. -/
def tubulinLiposomes97 : BindingTarget :=
  .vesicles dopcLiposomes
    (some
      { protein := "tubulin"
        isolatedFrom := some "bovine brain"
        assembly := some .nonPolymerized
        concentration := some { magnitude := .point 97 none, unit := .micromolar }
        medium := some "buffer devoid of GDP/GTP and Ca2+, which inhibited polymerization (the paper cites [20-22]); liposomes separated from non-entrapped tubulin" })

/-- the two works cited together for the cell-free affinities of S-methyl DM1. -/
def cellFreeAffinityReferences : String :=
  "[6] Lopus M, Oroudjev E, Wilson L, et al. (2010) Mol Cancer Ther 9(10): 2689-2699; [8] Bhattacharyya B, Wolff J (1977) FEBS Lett 75(1): 159-162"

/-- apparent Kd of S-methyl DM1 for MCF7 cells. -/
def R4cf8865eab45210f : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "MCF7" "human epithelial breast adenocarcinoma (ATCC HTB-22)"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 29 (some 6), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 3
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3; also Results" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for BJAB cells. -/
def R037caf83a4cba7a2 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "BJAB" "human Burkitt lymphoma; Methods lists the subline BJAB-E10"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 20 (some 5), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for COLO 205 cells. -/
def R4864bf15a254e718 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "COLO 205" "human epithelial colorectal adenocarcinoma (ATCC CCL-222)"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 21 (some 4), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for Farage cells. -/
def Rce0ec74aa65d6569 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "Farage" "human non-Hodgkin's B cell lymphoma (ATCC CRL-2630)"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 10.7 (some 0.8), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for HL-60 cells. -/
def R623664da543c0f4c : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "HL-60" "human acute promyelocytic leukemia; Methods lists the subline HL60/QC"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 23 (some 8), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for HPB-ALL cells. -/
def R60e311df9832ca4b : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "HPB-ALL" "human T cell leukemia"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 28.6 (some 0.3), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for HSC-2 cells. -/
def R38dc32200163cffc : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "HSC-2" "human mouth squamous carcinoma"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 31 (some 2), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for IGROV-1 cells. -/
def R47f4b1b147da4065 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .cells "IGROV-1" "human ovarian cancer"
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 29 (some 4), unit := .nanomolar }
        spreadMeaning := some "standard error"
        experiments := some 2
        conditions := some cellBindingConditions
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Table 3" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for liposomes loaded with 97 μM tubulin, as printed in
    the Results. -/
def R785f2ced7b373dc1 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := tubulinLiposomes97
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 21.5 (some 0.07), unit := .nanomolar }
        spreadMeaning := none
        experiments := some 2
        conditions := some liposomeBindingConditions
        method := some "equilibrium binding of 3[H]-S-methyl DM1, some samples with an excess (6 μM) of non-labeled S-methyl DM1; liposomes separated from non-bound compound on a desalting column, liposome-associated radioactivity counted; specific binding is the difference; how Kd was fitted is not stated for liposomes"
        origin := .thisPaper
        statedIn := "Results" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for liposomes loaded with 97 μM tubulin, as printed in
    the Discussion. -/
def Rb92243407f968da9 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := tubulinLiposomes97
        quantity := "apparent equilibrium dissociation constant Kd"
        kd := { magnitude := .point 22 none, unit := .nanomolar }
        spreadMeaning := none
        experiments := none
        conditions := none
        method := none
        origin := .thisPaper
        statedIn := "Discussion" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for nonpolymerized tubulin in solution, from cited work. -/
def Re5ef12d57f8a2453 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .protein
          { protein := "tubulin"
            isolatedFrom := none
            assembly := some .nonPolymerized
            concentration := none
            medium := some "cell-free system, in solution; αβ-heterodimer" }
        quantity := "apparent Kd"
        kd := { magnitude := .range 0.4 0.9, unit := .micromolar }
        spreadMeaning := none
        experiments := none
        conditions := none
        method := none
        origin := .cited cellFreeAffinityReferences
        statedIn := "Results; also Discussion" }
    intake := W2120350077_intake }

/-- apparent Kd of S-methyl DM1 for the tips of reconstructed microtubules, from cited work. -/
def R990c2b6c6886b83c : Record DissociationConstantEstimate :=
  { value :=
      { ligand := sMethylDM1
        target := .protein
          { protein := "tubulin"
            isolatedFrom := none
            assembly := some .polymerTips
            concentration := none
            medium := some "cell-free system; reconstructed microtubules" }
        quantity := "apparent Kd"
        kd := { magnitude := .point 0.1 none, unit := .micromolar }
        spreadMeaning := none
        experiments := none
        conditions := none
        method := none
        origin := .cited cellFreeAffinityReferences
        statedIn := "Results; also Discussion" }
    intake := W2120350077_intake }

/-- binding of S-methyl DM1 to liposomes made with a low concentration of tubulin. -/
def Rb663fdb3aa74f331 : Record QualitativeBindingResult :=
  { value :=
      { ligand := sMethylDM1
        target := .vesicles dopcLiposomes
          (some
            { protein := "tubulin"
              isolatedFrom := some "bovine brain"
              assembly := none
              concentration := some { magnitude := .point 7 none, unit := .micromolar }
              medium := none })
        finding := "binding was negligible, at an amount of tubulin similar to that in the liposomes made with 97 μM tubulin"
        conditions := some "experimental conditions similar to those for the liposomes made with 97 μM tubulin"
        experiments := some 2
        origin := .thisPaper
        statedIn := "Results; Fig. 5B" }
    intake := W2120350077_intake }

/-- binding of S-methyl DM1 to a similar amount of tubulin in solution. -/
def R6bb13f932a578e7c : Record QualitativeBindingResult :=
  { value :=
      { ligand := sMethylDM1
        target := .protein
          { protein := "tubulin"
            isolatedFrom := none
            assembly := none
            concentration := none
            medium := some "in solution" }
        finding := "binding was negligible, at an amount of tubulin similar to that in the liposomes made with 97 μM tubulin"
        conditions := some "experimental conditions similar to those for the liposomes made with 97 μM tubulin"
        experiments := some 2
        origin := .thisPaper
        statedIn := "Results; Fig. 5B" }
    intake := W2120350077_intake }

/-- binding of S-methyl DM1 to empty liposomes. -/
def R09818c2bbfef7bbd : Record QualitativeBindingResult :=
  { value :=
      { ligand := sMethylDM1
        target := .vesicles dopcLiposomes none
        finding := "binding was negligible, at an amount of liposomes similar by lipid to that of the liposomes made with 97 μM tubulin"
        conditions := none
        experiments := none
        origin := .thisPaper
        statedIn := "Results" }
    intake := W2120350077_intake }

/-- binding of paclitaxel to the liposomes loaded with 97 μM tubulin. -/
def R8863b3732c1e54e4 : Record QualitativeBindingResult :=
  { value :=
      { ligand := paclitaxelLigand
        target := tubulinLiposomes97
        finding := "3[H]-paclitaxel did not specifically bind"
        conditions := some liposomeBindingConditions
        experiments := some 2
        origin := .thisPaper
        statedIn := "Results; Fig. 5B" }
    intake := W2120350077_intake }

/-- Kd of paclitaxel for MCF7 cells. -/
def R33a0317ec322e780 : Record DissociationConstantEstimate :=
  { value :=
      { ligand := paclitaxelLigand
        target := .cells "MCF7" "human epithelial breast adenocarcinoma (ATCC HTB-22)"
        quantity := "Kd"
        kd := { magnitude := .point 60 (some 10), unit := .nanomolar }
        spreadMeaning := none
        experiments := none
        conditions := some "cells in culture medium at 37 °C"
        method := some cellBindingMethod
        origin := .thisPaper
        statedIn := "Results; Fig. 5C shows a representative experiment" }
    intake := W2120350077_intake }

/-- the cited fact that paclitaxel does not bind to non-polymerized tubulin. -/
def Rd4685dcea8e6a75e : Record QualitativeBindingResult :=
  { value :=
      { ligand := paclitaxelLigand
        target := .protein
          { protein := "tubulin"
            isolatedFrom := none
            assembly := some .nonPolymerized
            concentration := none
            medium := none }
        finding := "does not bind"
        conditions := none
        experiments := none
        origin := .cited "[23] Diaz JF, Barasoain I, Andreu JM (2003) J Biol Chem 278(10): 8407-8419; [24] Diaz JF, Andreu JM (1993) Biochemistry 32(11): 2747-2755"
        statedIn := "Results" }
    intake := W2120350077_intake }

/-- the constants of S-methyl DM1 for all eight cell lines of Table 3, in its order. -/
def sMethylDM1CellKds : List DissociationConstantEstimate :=
  [ R4cf8865eab45210f.value, R037caf83a4cba7a2.value, R4864bf15a254e718.value,
    Rce0ec74aa65d6569.value, R623664da543c0f4c.value, R60e311df9832ca4b.value,
    R38dc32200163cffc.value, R47f4b1b147da4065.value ]

/-- the cell-free constants of S-methyl DM1 that the paper compares with: nonpolymerized
    tubulin in solution, and the tips of reconstructed microtubules. -/
def sMethylDM1CellFreeKds : List DissociationConstantEstimate :=
  [ Re5ef12d57f8a2453.value, R990c2b6c6886b83c.value ]

/-- a property of the head and of all members of the tail holds for all members. -/
private theorem allCons {α : Type} {p : α → Prop} {a : α} {l : List α}
    (ha : p a) (hl : ∀ x, x ∈ l → p x) : ∀ x, x ∈ a :: l → p x := by
  intro x hx
  cases hx with
  | head => exact ha
  | tail _ h => exact hl x h

/-- any property holds for all members of the empty list. -/
private theorem allNil {α : Type} {p : α → Prop} : ∀ x, x ∈ ([] : List α) → p x := by
  intro x hx
  cases hx

/-- comparison of one constant with both cell-free constants. -/
private theorem tighterThanCellFree (c : DissociationConstantEstimate)
    (h : c.ligand = sMethylDM1)
    (h1 : c.kd.highestNM < Re5ef12d57f8a2453.value.kd.lowestNM)
    (h2 : c.kd.highestNM < R990c2b6c6886b83c.value.kd.lowestNM) :
    ∀ r, r ∈ sMethylDM1CellFreeKds → c.HigherAffinityThan r := by
  unfold sMethylDM1CellFreeKds
  refine allCons ?_ (allCons ?_ allNil)
  · exact ⟨h, h1⟩
  · exact ⟨h, h2⟩

/-- every cell line shows a higher affinity than both cell-free constants. -/
private theorem cellsTighterThanCellFree :
    ∀ s, s ∈ sMethylDM1CellKds →
      ∀ r, r ∈ sMethylDM1CellFreeKds → s.HigherAffinityThan r := by
  unfold sMethylDM1CellKds
  refine allCons ?_ (allCons ?_ (allCons ?_ (allCons ?_
    (allCons ?_ (allCons ?_ (allCons ?_ (allCons ?_ allNil)))))))
  · exact tighterThanCellFree R4cf8865eab45210f.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree R037caf83a4cba7a2.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree R4864bf15a254e718.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree Rce0ec74aa65d6569.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree R623664da543c0f4c.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree R60e311df9832ca4b.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree R38dc32200163cffc.value rfl (by decide +kernel) (by decide +kernel)
  · exact tighterThanCellFree R47f4b1b147da4065.value rfl (by decide +kernel) (by decide +kernel)

/-- a constant between those of Farage and HSC-2 cells and below both cell-free constants
    recapitulates the high affinity to cells. -/
private theorem recapitulatesOfBounds (m : DissociationConstantEstimate)
    (h : m.ligand = sMethylDM1)
    (lo : Rce0ec74aa65d6569.value.kd.highestNM ≤ m.kd.lowestNM)
    (hi : m.kd.highestNM ≤ R38dc32200163cffc.value.kd.lowestNM)
    (h1 : m.kd.highestNM < Re5ef12d57f8a2453.value.kd.lowestNM)
    (h2 : m.kd.highestNM < R990c2b6c6886b83c.value.kd.lowestNM) :
    RecapitulatesHighAffinity m sMethylDM1CellKds sMethylDM1CellFreeKds := by
  have memLo : Rce0ec74aa65d6569.value ∈ sMethylDM1CellKds := by
    unfold sMethylDM1CellKds
    exact List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
  have memHi : R38dc32200163cffc.value ∈ sMethylDM1CellKds := by
    unfold sMethylDM1CellKds
    exact List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _
      (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))))))
  have ligLo : Rce0ec74aa65d6569.value.ligand = m.ligand := h.symm
  have ligHi : R38dc32200163cffc.value.ligand = m.ligand := h.symm
  unfold RecapitulatesHighAffinity DissociationConstantEstimate.WithinSpanOf
  exact ⟨⟨⟨Rce0ec74aa65d6569.value, memLo, ligLo, lo⟩,
          ⟨R38dc32200163cffc.value, memHi, ligHi, hi⟩⟩,
         cellsTighterThanCellFree,
         tighterThanCellFree m h h1 h2⟩

/-- The claim: liposomes loaded with non-polymerized tubulin recapitulated the apparent
    high-affinity association of S-methyl DM1 to cells. The paper gives no numerical margin.
    "High affinity" is stated by its own comparison: the apparent Kd for cells and for the
    liposomes is lower than that for nonpolymerized tubulin in solution and for microtubule
    tips. "Recapitulated" is stated as the liposome Kd lying within the span of the Kd values
    of the tested cell lines, the span by which the paper describes the affinity to cells.
    It is stated for both printed versions of the liposome Kd (Results and Discussion). -/
theorem W2120350077_claim :
    (R785f2ced7b373dc1.value.target.IsVesiclesLoadedWith "tubulin" .nonPolymerized ∧
      RecapitulatesHighAffinity
        R785f2ced7b373dc1.value sMethylDM1CellKds sMethylDM1CellFreeKds) ∧
    (Rb92243407f968da9.value.target.IsVesiclesLoadedWith "tubulin" .nonPolymerized ∧
      RecapitulatesHighAffinity
        Rb92243407f968da9.value sMethylDM1CellKds sMethylDM1CellFreeKds) := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · exact And.intro rfl rfl
  · exact recapitulatesOfBounds R785f2ced7b373dc1.value rfl
      (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
  · exact And.intro rfl rfl
  · exact recapitulatesOfBounds Rb92243407f968da9.value rfl
      (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end Organum

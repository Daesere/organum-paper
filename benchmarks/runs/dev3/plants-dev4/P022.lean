import Organum.Core

/-!
# Cationic and neutral lipid nanocarriers on bone-marrow-derived macrophages

Records from Dey et al. 2021 (doi 10.3389/fimmu.2021.722411) behind the sentence that
the cationic nanocarrier has a substantial impact on macrophage physiology, depending
on the positive surface charge. No theorem is stated: the paper gives no criterion
for "substantial".
-/

namespace Organum

/-- how this file came in. -/
def W3194982446_intake : Intake :=
  { source := "sha256:cbcf0cd69b3d0eda157d75e1ccc98ace9ce0a9465207cc7e7a54a224ed4e27fb", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0", submitter := "organum-reader" }

/-! ## Words -/

/-- a number with the unit it is stated in. -/
structure ReportedAmount where
  /-- the number as stated -/
  value : Rat
  /-- the unit as stated -/
  unit : String

/-- contact of a studied system with an agent. Unknown dose or duration is `none`. -/
structure AgentExposure where
  /-- what the system was exposed to -/
  agent : String
  /-- the dose, if the paper states it for this observation -/
  dose : Option ReportedAmount
  /-- how long the exposure lasted, if stated -/
  duration : Option ReportedAmount

/-- what was studied and under which conditions. -/
structure StudySetting where
  /-- the cells, particles or other system observed, with how it was obtained and selected -/
  system : String
  /-- the exposures, in the order they were applied; empty if none -/
  exposures : List AgentExposure
  /-- further conditions the observation holds for -/
  conditions : List String

/-- how an observation was made and where it is reported. -/
structure ObservationBasis where
  /-- the measuring method -/
  method : String
  /-- the numbers of independent experiments the paper gives; several when it does not say
      which applies, empty when it gives none -/
  replicates : List Nat
  /-- the statistical analysis, if stated -/
  analysis : Option String
  /-- where it comes from: this paper or a cited one, and the place in it -/
  place : String

/-- a group's mean with its standard deviation, as reported. Unlike `ShiftFinding`
    it holds a level and makes no comparison. -/
structure GroupMeanSD where
  /-- the measured quantity -/
  quantity : String
  /-- what it was measured on -/
  setting : StudySetting
  /-- the mean -/
  mean : ReportedAmount
  /-- the standard deviation -/
  sd : ReportedAmount
  /-- how it was obtained -/
  basis : ObservationBasis

/-- the direction of a change as a paper words it. The negative cases are kept apart
    because "not altered", "not increased" and "not detected" say different things. -/
inductive ReportedShift where
  /-- reported as increased -/
  | increased
  /-- reported as decreased -/
  | decreased
  /-- reported as not altered -/
  | notAltered
  /-- reported as not increased, with nothing said about a decrease -/
  | noIncrease
  /-- reported as not decreased or not impaired, with nothing said about an increase -/
  | noDecrease
  /-- the quantity is reported as not detected or not observed -/
  | notDetected

/-- a comparison a paper reports in words, between a setting and a comparator. -/
structure ShiftFinding where
  /-- the compared quantity -/
  quantity : String
  /-- the setting in which the change is reported -/
  setting : StudySetting
  /-- what the setting is compared with -/
  comparator : String
  /-- the reported direction -/
  shift : ReportedShift
  /-- whether the text calls the change statistically significant; `none` if it does not say -/
  significant : Option Bool
  /-- the paper's own qualifying words on the size of the change, if any -/
  degree : Option String
  /-- the comparator's value and the setting's value, if the text gives them -/
  fromTo : Option (ReportedAmount × ReportedAmount)
  /-- how it was obtained -/
  basis : ObservationBasis

/-- how a quantity is reported to move as a covariate is varied over several levels.
    Unlike `ShiftFinding`, which compares two settings, this is about a graded series. -/
structure CovariateTrend where
  /-- the responding quantity -/
  quantity : String
  /-- the setting of the series -/
  setting : StudySetting
  /-- the quantity that is varied -/
  covariate : String
  /-- the direction in which the covariate is followed -/
  covariateShift : ReportedShift
  /-- the reported response in that direction -/
  response : ReportedShift
  /-- whether the text calls the response statistically significant; `none` if it does not say -/
  significant : Option Bool
  /-- the paper's own qualifying words on the size of the response, if any -/
  degree : Option String
  /-- what is reported about the level reached at the end of the series, if anything -/
  endpoint : Option String
  /-- how it was obtained -/
  basis : ObservationBasis

/-- the stated ingredients of a preparation made from a lipid and an aqueous phase. -/
structure TwoPhaseRecipe where
  /-- the preparation's name -/
  name : String
  /-- ingredients of the lipid phase -/
  lipidPhase : List String
  /-- ingredients of the aqueous phase -/
  aqueousPhase : List String
  /-- how the phases were combined and the product purified -/
  process : String
  /-- where the recipe is stated -/
  place : String

/-! ## Helpers -/

/-- the cationic carrier's name. -/
private def cationicName : String := "cNLCs (cationic nanostructured lipid carriers)"

/-- the neutral carrier's name. -/
private def neutralName : String := "nNLCs (neutral nanostructured lipid carriers)"

/-- a 24 h exposure to a carrier at a stated dose in µg/mL. -/
private def carrierAt (name : String) (dose : Rat) : AgentExposure :=
  { agent := name, dose := some ⟨dose, "µg/mL"⟩, duration := some ⟨24, "h"⟩ }

/-- a 24 h exposure to a carrier whose dose the text does not state for the finding. -/
private def carrierDoseUnstated (name : String) : AgentExposure :=
  { agent := name, dose := none, duration := some ⟨24, "h"⟩ }

/-- exposure to cationic carriers complexed with siRNA over the range of N/P ratios. -/
private def complexSeries : AgentExposure :=
  { agent := "cNLCs, alone or complexed with negative control siRNA (siMock) at N/P ratios from 8 to 1",
    dose := some ⟨100, "µg/mL of cNLCs"⟩, duration := none }

/-- LPS stimulation. -/
private def lpsStim : AgentExposure :=
  { agent := "LPS", dose := some ⟨2, "µg/mL"⟩, duration := some ⟨24, "h"⟩ }

/-- IL-4 stimulation. -/
private def il4Stim : AgentExposure :=
  { agent := "IL-4", dose := some ⟨20, "ng/mL"⟩, duration := some ⟨24, "h"⟩ }

/-- primary macrophages with their exposures and conditions. -/
private def bmdmSetting (exposures : List AgentExposure) (conditions : List String) :
    StudySetting :=
  { system := "BMDMs: primary macrophages grown for 7 days from C57BL/6 mouse bone marrow in L929-conditioned medium",
    exposures := exposures, conditions := conditions }

/-- the statistical analysis the paper describes. -/
private def anovaTukey : Option String :=
  some "one-way ANOVA with Tukey's multiple comparison test; P below 0.05 considered significant"

/-- the analysis behind the trends with charge. -/
private def trendAnalysis : Option String :=
  some "groups compared by one-way ANOVA with Tukey's multiple comparison test; no coefficient or test of the correlation is stated"

/-- basis of the activation marker percentages. -/
private def activationBasis : ObservationBasis :=
  { method := "flow cytometry of live (7AAD-negative) cells gated on CD11b+ and F4/80+",
    replicates := [3], analysis := anovaTukey, place := "this paper, Table 2 and Figure 3B" }

/-- basis of the cytokine and chemokine findings. -/
private def cytokineBasis (place : String) : ObservationBasis :=
  { method := "cytometric bead array immunoassay of culture supernatant",
    replicates := [4], analysis := anovaTukey, place := place }

/-- basis of the nitric oxide findings. -/
private def griessBasis : ObservationBasis :=
  { method := "Griess assay of nitrite in culture supernatant",
    replicates := [4], analysis := anovaTukey, place := "this paper, Figure 4H" }

/-- basis of the reactive oxygen species findings. -/
private def rosBasis : ObservationBasis :=
  { method := "ROS-Glo H2O2 luminescence assay",
    replicates := [4], analysis := anovaTukey, place := "this paper, Figure 4J" }

/-- basis of the metabolic findings. -/
private def fluxBasis (method : String) (replicates : List Nat) (place : String) :
    ObservationBasis :=
  { method := method, replicates := replicates, analysis := anovaTukey, place := place }

/-- oxygen consumption method. -/
private def ocrMethod : String :=
  "oxygen consumption rate on a Seahorse XF analyser, normalised by cell number"

/-- extracellular acidification method. -/
private def ecarMethod : String :=
  "extracellular acidification rate (glyco stress assay) on a Seahorse XF analyser, normalised by cell number"

/-- a finding against untreated cells, without stated values. -/
private def shiftOf (setting : StudySetting) (shift : ReportedShift)
    (significant : Option Bool) (degree : Option String) (basis : ObservationBasis)
    (quantity : String) : ShiftFinding :=
  { quantity := quantity, setting := setting,
    comparator := "cells not exposed to nanocarriers, otherwise handled alike",
    shift := shift, significant := significant, degree := degree, fromTo := none,
    basis := basis }

/-- a trend over the siRNA-complexed series. -/
private def trendOf (setting : StudySetting) (covariate : String)
    (response : ReportedShift) (significant : Option Bool) (degree : Option String)
    (endpoint : Option String) (basis : ObservationBasis) (quantity : String) :
    CovariateTrend :=
  { quantity := quantity, setting := setting, covariate := covariate,
    covariateShift := ReportedShift.decreased, response := response,
    significant := significant, degree := degree, endpoint := endpoint, basis := basis }

/-- the activation marker quantity. -/
private def doublePositive : String :=
  "percentage of CD86 and MHC-II double-positive cells"

/-- one BMDM cell of Table 2. -/
private def tableCell (exposures : List AgentExposure) (condition : String)
    (mean sd : Rat) : GroupMeanSD :=
  { quantity := doublePositive, setting := bmdmSetting exposures [condition],
    mean := ⟨mean, "%"⟩, sd := ⟨sd, "%"⟩, basis := activationBasis }

/-- basis of the zeta potentials. -/
private def zetaBasis : ObservationBasis :=
  { method := "electrophoretic light scattering on a Zetasizer instrument",
    replicates := [4, 6], analysis := none,
    place := "this paper, Results and Figure 6A" }

/-- a zeta potential of a kind of particle. -/
private def zetaOf (particle : String) (conditions : List String) (mean sd : Rat) :
    GroupMeanSD :=
  { quantity := "zeta potential",
    setting := { system := particle, exposures := [], conditions := conditions },
    mean := ⟨mean, "mV"⟩, sd := ⟨sd, "mV"⟩, basis := zetaBasis }

/-! ## Records: the carriers -/

/-- what the neutral carriers are made of. -/
def Ra112406169b99dae : Record TwoPhaseRecipe :=
  { value :=
      { name := neutralName,
        lipidPhase := ["Suppocire NB (triglycerides)", "super-refined soybean oil (triglycerides)",
          "Lipoid SPC3 (phospholipids)"],
        aqueousPhase := ["PEG-40 stearate (Myrj S40)", "phosphate-buffered saline"],
        process := "high-frequency sonication, dialysis, 0.22 µm filtration",
        place := "this paper, Materials and Methods" },
    intake := W3194982446_intake }

/-- what the cationic carriers are made of. -/
def Ra2a116bf3a1190b5 : Record TwoPhaseRecipe :=
  { value :=
      { name := cationicName,
        lipidPhase := ["Suppocire NB (triglycerides)", "super-refined soybean oil (triglycerides)",
          "Lipoid SPC3 (phospholipids)", "DOTAP (cationic lipid)", "DOPE (fusogenic lipid)"],
        aqueousPhase := ["PEG-40 stearate (Myrj S40)", "phosphate-buffered saline"],
        process := "high-frequency sonication, dialysis, 0.22 µm filtration",
        place := "this paper, Materials and Methods" },
    intake := W3194982446_intake }

/-- zeta potential of the cationic carriers without nucleic acid. -/
def Rbd60064fea34d310 : Record GroupMeanSD :=
  { value := zetaOf "naked cNLCs" ["in 1 mM NaCl"] 45.80 3.8,
    intake := W3194982446_intake }

/-- lowest zeta potential reached by complexing the cationic carriers with siRNA. -/
def R24fcb0824a5e50d7 : Record GroupMeanSD :=
  { value := zetaOf "cNLCs complexed with siRNA (siMock)"
      ["in 1 mM NaCl",
       "lowest value reached as the N/P ratio was decreased; the text does not state the ratio"]
      (-9.97) 0.94,
    intake := W3194982446_intake }

/-- zeta potential of the neutral carriers. -/
def Re41598fc50e33e9a : Record GroupMeanSD :=
  { value := zetaOf "naked nNLCs" ["in 1 mM NaCl"] (-16.50) 0.53,
    intake := W3194982446_intake }

/-- complexing with siRNA did not significantly change the particles' size. -/
def R2bdbe58832715fee : Record ShiftFinding :=
  { value :=
      { quantity := "hydrodynamic diameter",
        setting :=
          { system := "cNLCs complexed with siRNA (siMock)", exposures := [],
            conditions := ["different quantities of siRNA", "in PBS"] },
        comparator := "not stated in the sentence",
        shift := ReportedShift.notAltered, significant := some false,
        degree := none, fromTo := none,
        basis :=
          { method := "dynamic light scattering on a Zetasizer instrument",
            replicates := [4, 6], analysis := anovaTukey,
            place := "this paper, Results and Figure 6B" } },
    intake := W3194982446_intake }

/-! ## Records: activation of macrophages -/

/-- Table 2, macrophages without carrier. -/
def R5f6374aaa727ef22 : Record (List GroupMeanSD) :=
  { value := [tableCell [] "unstimulated" 19.6 2.13,
      tableCell [lpsStim] "LPS-stimulated" 14.69 0.93],
    intake := W3194982446_intake }

/-- Table 2, macrophages with the neutral carrier at 20 µg/mL. -/
def R9d112df8cd3ace71 : Record (List GroupMeanSD) :=
  { value := [tableCell [carrierAt neutralName 20] "unstimulated" 19.98 1.92,
      tableCell [carrierAt neutralName 20, lpsStim] "LPS-stimulated" 16.32 2.35],
    intake := W3194982446_intake }

/-- Table 2, macrophages with the neutral carrier at 100 µg/mL. -/
def R7c606b04da169dec : Record (List GroupMeanSD) :=
  { value := [tableCell [carrierAt neutralName 100] "unstimulated" 16.3 1.90,
      tableCell [carrierAt neutralName 100, lpsStim] "LPS-stimulated" 18.1 1.05],
    intake := W3194982446_intake }

/-- Table 2, macrophages with the cationic carrier at 20 µg/mL. -/
def Rae4b632f7e704b8f : Record (List GroupMeanSD) :=
  { value := [tableCell [carrierAt cationicName 20] "unstimulated" 20.61 3.39,
      tableCell [carrierAt cationicName 20, lpsStim] "LPS-stimulated" 25.84 0.98],
    intake := W3194982446_intake }

/-- Table 2, macrophages with the cationic carrier at 100 µg/mL. -/
def Rd2bf11ca66a42b67 : Record (List GroupMeanSD) :=
  { value := [tableCell [carrierAt cationicName 100] "unstimulated" 9.79 3.07,
      tableCell [carrierAt cationicName 100, lpsStim] "LPS-stimulated" 29.76 2.45],
    intake := W3194982446_intake }

/-- activation of unstimulated macrophages: unaltered with the neutral carrier, significantly
    lower with the cationic carrier at the highest dose. -/
def R3584833ed70e8b83 : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierDoseUnstated neutralName] ["unstimulated"])
        ReportedShift.notAltered none none activationBasis doublePositive,
       { shiftOf (bmdmSetting [carrierAt cationicName 100] ["unstimulated"])
          ReportedShift.decreased (some true) none activationBasis doublePositive with
         fromTo := some (⟨19.6, "%"⟩, ⟨9.79, "%"⟩) }],
    intake := W3194982446_intake }

/-- activation of LPS-stimulated macrophages: significantly higher with the cationic carrier,
    the same with the neutral one. The dose is that of the value 29.76 in Table 2. -/
def R926f3a1c24ce7d43 : Record (List ShiftFinding) :=
  { value :=
      [{ shiftOf (bmdmSetting [carrierAt cationicName 100, lpsStim] ["LPS-stimulated"])
          ReportedShift.increased (some true) none activationBasis doublePositive with
         fromTo := some (⟨14.69, "%"⟩, ⟨29.76, "%"⟩) },
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName, lpsStim] ["LPS-stimulated"])
        ReportedShift.notAltered none none activationBasis doublePositive],
    intake := W3194982446_intake }

/-! ## Records: signalling molecules -/

/-- neither carrier induced IL-6 or TNFα secretion in unstimulated macrophages. -/
def R92df304d4949a740 : Record (List ShiftFinding) :=
  { value :=
      ["IL-6 secretion", "TNFα secretion"].map
        (shiftOf (bmdmSetting [carrierDoseUnstated cationicName] ["unstimulated"])
          ReportedShift.noIncrease none none (cytokineBasis "this paper, Figures 4B and 4D")) ++
      ["IL-6 secretion", "TNFα secretion"].map
        (shiftOf (bmdmSetting [carrierDoseUnstated neutralName] ["unstimulated"])
          ReportedShift.noIncrease none none (cytokineBasis "this paper, Figures 4B and 4D")),
    intake := W3194982446_intake }

/-- MCP-1 in unstimulated macrophages: raised by the highest dose of the cationic carrier,
    to a lesser degree than in dendritic cells, and not by the neutral carrier. -/
def R70d580df905348bd : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierAt cationicName 100]
          ["unstimulated", "the degree is relative to unstimulated BMDCs"])
        ReportedShift.increased (some true) (some "to a lesser extend")
        (cytokineBasis "this paper, Figure 4F") "MCP-1 production",
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName] ["unstimulated"])
        ReportedShift.noIncrease (some false) none
        (cytokineBasis "this paper, Figure 4F") "MCP-1 production"],
    intake := W3194982446_intake }

/-- the neutral carrier did not alter IL-6 production by LPS-stimulated macrophages. -/
def R93e7d40944b42785 : Record ShiftFinding :=
  { value := shiftOf (bmdmSetting [carrierDoseUnstated neutralName, lpsStim] ["LPS-stimulated"])
      ReportedShift.notAltered none none (cytokineBasis "this paper, Figure 4B") "IL-6 production",
    intake := W3194982446_intake }

/-- the cationic carrier significantly increased IL-6 production by LPS-stimulated macrophages. -/
def R37d26c31fd8ee557 : Record ShiftFinding :=
  { value := shiftOf (bmdmSetting [carrierDoseUnstated cationicName, lpsStim] ["LPS-stimulated"])
      ReportedShift.increased (some true) none (cytokineBasis "this paper, Figure 4B")
      "IL-6 production",
    intake := W3194982446_intake }

/-- TNFα production by LPS-stimulated macrophages rose only at 100 µg/mL of the cationic
    carrier, so not at its other dose. -/
def R6115cd80fc0afdaa : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierAt cationicName 100, lpsStim] ["LPS-stimulated"])
        ReportedShift.increased none none (cytokineBasis "this paper, Figure 4D")
        "TNFα production",
       shiftOf (bmdmSetting [carrierAt cationicName 20, lpsStim] ["LPS-stimulated"])
        ReportedShift.noIncrease none none (cytokineBasis "this paper, Figure 4D")
        "TNFα production"],
    intake := W3194982446_intake }

/-- MCP-1 production by LPS-stimulated macrophages rose significantly with the cationic
    carrier and not with the neutral one. -/
def Rd5d9ededf94b6677 : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierDoseUnstated cationicName, lpsStim] ["LPS-stimulated"])
        ReportedShift.increased (some true) none (cytokineBasis "this paper, Figure 4F")
        "MCP-1 production",
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName, lpsStim] ["LPS-stimulated"])
        ReportedShift.noIncrease (some false) none (cytokineBasis "this paper, Figure 4F")
        "MCP-1 production"],
    intake := W3194982446_intake }

/-- no nitric oxide production was observed in unstimulated macrophages with either carrier. -/
def R6ffa229f62493436 : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierDoseUnstated cationicName] ["unstimulated"])
        ReportedShift.notDetected none none griessBasis "NO production",
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName] ["unstimulated"])
        ReportedShift.notDetected none none griessBasis "NO production"],
    intake := W3194982446_intake }

/-- in LPS-stimulated macrophages the cationic carrier alone increased nitric oxide. -/
def R00ccaf323ea3bd9a : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierDoseUnstated cationicName, lpsStim] ["LPS-stimulated"])
        ReportedShift.increased none none griessBasis "NO production",
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName, lpsStim] ["LPS-stimulated"])
        ReportedShift.noIncrease none none griessBasis "NO production"],
    intake := W3194982446_intake }

/-- no reactive oxygen species were detected in unstimulated macrophages with either carrier. -/
def R69a5b9fb9f45b5ac : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierAt cationicName 100] ["unstimulated"])
        ReportedShift.notDetected none none rosBasis "ROS production",
       shiftOf (bmdmSetting [carrierAt neutralName 100] ["unstimulated"])
        ReportedShift.notDetected none none rosBasis "ROS production"],
    intake := W3194982446_intake }

/-- neither carrier significantly altered reactive oxygen species after LPS. -/
def R5c3fd1c58a9f7e94 : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierDoseUnstated cationicName, lpsStim] ["LPS-stimulated"])
        ReportedShift.notAltered (some false) none rosBasis "ROS production",
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName, lpsStim] ["LPS-stimulated"])
        ReportedShift.notAltered (some false) none rosBasis "ROS production"],
    intake := W3194982446_intake }

/-! ## Records: phagocytosis -/

/-- basis of the phagocytosis findings. -/
private def beadBasis (replicates : List Nat) (place : String) : ObservationBasis :=
  { method := "flow cytometry after 6 h with fluorescent 1.0 µm microspheres, 10 per cell",
    replicates := replicates, analysis := anovaTukey, place := place }

/-- neither carrier altered the phagocytic capacity of primary macrophages. -/
def Rf0999facd1efc800 : Record (List ShiftFinding) :=
  { value :=
      [carrierAt cationicName 20, carrierAt cationicName 100,
       carrierAt neutralName 20, carrierAt neutralName 100].map fun e =>
        shiftOf (bmdmSetting [e] ["no LPS or IL-4 stimulation mentioned"])
          ReportedShift.notAltered none none (beadBasis [3] "this paper, Figures 2C and 2D")
          "phagocytic capacity (engulfed microspheres per cell)",
    intake := W3194982446_intake }

/-- no significant change in phagocytic capacity of the macrophage cell line. -/
def Rb61fe6e277754527 : Record (List ShiftFinding) :=
  { value :=
      [carrierDoseUnstated cationicName, carrierDoseUnstated neutralName].map fun e =>
        shiftOf
          { system := "J774.1A murine macrophage cell line", exposures := [e],
            conditions := ["no LPS or IL-4 stimulation mentioned"] }
          ReportedShift.notAltered (some false) none
          (beadBasis [] "this paper, Results and Supplementary Figures 3A and 3B")
          "phagocytic capacity (engulfed microspheres per cell)",
    intake := W3194982446_intake }

/-! ## Records: metabolism -/

/-- both carriers at 100 µg/mL raised basal respiration and nonmitochondrial oxygen
    consumption of unstimulated macrophages; the neutral one also raised the latter after LPS. -/
def R90e833b53743ac94 : Record (List ShiftFinding) :=
  { value :=
      ["basal respiration", "nonmitochondrial oxygen consumption"].map
        (shiftOf (bmdmSetting [carrierAt cationicName 100] ["unstimulated"])
          ReportedShift.increased none none
          (fluxBasis ocrMethod [] "this paper, Results and Supplementary Figures 5B and 6B")) ++
      ["basal respiration", "nonmitochondrial oxygen consumption"].map
        (shiftOf (bmdmSetting [carrierAt neutralName 100] ["unstimulated"])
          ReportedShift.increased none none
          (fluxBasis ocrMethod [] "this paper, Results and Supplementary Figures 5B and 6B")) ++
      [shiftOf (bmdmSetting [carrierDoseUnstated neutralName, lpsStim] ["LPS-stimulated"])
        ReportedShift.increased none none
        (fluxBasis ocrMethod [] "this paper, Results and Supplementary Figures 5B and 6B")
        "nonmitochondrial oxygen consumption"],
    intake := W3194982446_intake }

/-- the setting the paper words as one stimulation state or the other. -/
private def unstimulatedOrIL4 (carrier : AgentExposure) : StudySetting :=
  bmdmSetting [carrier]
    ["unstimulated or then stimulated with IL-4 (20 ng/mL, 24 h); the paper does not say whether each change holds in both"]

/-- the cationic carrier at 100 µg/mL significantly raised six respiration parameters. -/
def R26b23a46199075e8 : Record (List ShiftFinding) :=
  { value :=
      ["proton leak", "ATP production"].map
        (shiftOf (unstimulatedOrIL4 (carrierAt cationicName 100))
          ReportedShift.increased (some true) none
          (fluxBasis ocrMethod [4] "this paper, Figures 5B and 5D")) ++
      ["basal respiration", "maximal respiration capacity", "spare respiratory capacity",
       "nonmitochondrial oxygen consumption"].map
        (shiftOf (unstimulatedOrIL4 (carrierAt cationicName 100))
          ReportedShift.increased (some true) none
          (fluxBasis ocrMethod [] "this paper, Results and supplementary figures")),
    intake := W3194982446_intake }

/-- the neutral carrier raised two respiration parameters, and only slightly. -/
def Rb5a892f7e07f1831 : Record (List ShiftFinding) :=
  { value :=
      ["basal respiration", "nonmitochondrial oxygen consumption"].map
        (shiftOf (unstimulatedOrIL4 (carrierDoseUnstated neutralName))
          ReportedShift.increased none (some "slightly")
          (fluxBasis ocrMethod [] "this paper, Results and supplementary figures")),
    intake := W3194982446_intake }

/-- neither carrier impaired coupling efficiency. -/
def Rb30a5fa2deed68f8 : Record (List ShiftFinding) :=
  { value :=
      [carrierDoseUnstated cationicName, carrierDoseUnstated neutralName].map fun e =>
        shiftOf (bmdmSetting [e] ["unstimulated or stimulated"])
          ReportedShift.noDecrease none none
          (fluxBasis ocrMethod [] "this paper, Results and Supplementary Figure 6B")
          "coupling efficiency",
    intake := W3194982446_intake }

/-- the cationic carrier at 100 µg/mL raised glycolysis and glycolytic capacity, whether or
    not the macrophages were stimulated. -/
def R975f1cfe7f622953 : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierAt cationicName 100]
          ["both unstimulated and stimulated (LPS or IL-4, 24 h)"])
        ReportedShift.increased none none
        (fluxBasis ecarMethod [4] "this paper, Figure 5F") "glycolysis",
       shiftOf (bmdmSetting [carrierAt cationicName 100]
          ["both unstimulated and stimulated (LPS or IL-4, 24 h)"])
        ReportedShift.increased none none
        (fluxBasis ecarMethod [] "this paper, Results and Supplementary Figure 7B")
        "glycolytic capacity"],
    intake := W3194982446_intake }

/-- the neutral carrier altered neither glycolysis nor glycolytic capacity. -/
def Rb6c9990a3c2444cd : Record (List ShiftFinding) :=
  { value :=
      [shiftOf (bmdmSetting [carrierDoseUnstated neutralName]
          ["regardless of stimulation (none, LPS or IL-4)"])
        ReportedShift.notAltered none none
        (fluxBasis ecarMethod [4] "this paper, Figure 5F") "glycolysis",
       shiftOf (bmdmSetting [carrierDoseUnstated neutralName]
          ["regardless of stimulation (none, LPS or IL-4)"])
        ReportedShift.notAltered none none
        (fluxBasis ecarMethod [] "this paper, Results and Supplementary Figure 7B")
        "glycolytic capacity"],
    intake := W3194982446_intake }

/-! ## Records: dependence on surface charge -/

/-- basis of the trends with charge. -/
private def trendBasis (method : String) (replicates : List Nat) (place : String) :
    ObservationBasis :=
  { method := method, replicates := replicates, analysis := trendAnalysis, place := place }

/-- IL-6 and TNFα production after LPS followed the carriers' zeta potential. -/
def R47585c955137b7dc : Record (List CovariateTrend) :=
  { value :=
      ["IL-6 production", "TNFα production"].map
        (trendOf (bmdmSetting [complexSeries, lpsStim] ["LPS-stimulated"])
          "zeta potential of the nanocarriers, lowered by complexing with siRNA"
          ReportedShift.decreased none none
          (some "highest with cNLCs alone; at N/P ratio 1 a level similar to that with nNLCs")
          (trendBasis "immunoassay of culture supernatant" [4, 6]
            "this paper, Figures 6C and 6D")),
    intake := W3194982446_intake }

/-- nitric oxide and MCP-1 production after LPS fell with the N/P ratio, less than
    IL-6 and TNFα did. -/
def Rb50f46da4a110708 : Record (List CovariateTrend) :=
  { value :=
      [trendOf (bmdmSetting [complexSeries, lpsStim]
          ["LPS-stimulated", "the degree is relative to IL-6 and TNFα"])
        "N/P ratio of cNLCs to siRNA" ReportedShift.decreased none (some "lesser extent") none
        (trendBasis "Griess assay of culture supernatant" [4, 6] "this paper, Figure 6E")
        "NO production",
       trendOf (bmdmSetting [complexSeries, lpsStim]
          ["LPS-stimulated", "the degree is relative to IL-6 and TNFα"])
        "N/P ratio of cNLCs to siRNA" ReportedShift.decreased none (some "lesser extent") none
        (trendBasis "immunoassay of culture supernatant" []
          "this paper, Results and Supplementary Figure 9A")
        "MCP-1 production"],
    intake := W3194982446_intake }

/-- glycolysis and glycolytic capacity fell with decreasing zeta potential. -/
def Rdc2b573c553eb189 : Record (List CovariateTrend) :=
  { value :=
      [trendOf (bmdmSetting [complexSeries] ["both unstimulated and LPS-stimulated"])
        "zeta potential of the nanocarriers, lowered by complexing with siRNA"
        ReportedShift.decreased none none
        (some "for unstimulated cells, almost down to the values with nNLCs")
        (trendBasis ecarMethod [4, 6] "this paper, Figure 6F") "glycolysis",
       trendOf (bmdmSetting [complexSeries] ["both unstimulated and LPS-stimulated"])
        "zeta potential of the nanocarriers, lowered by complexing with siRNA"
        ReportedShift.decreased none none
        (some "for unstimulated cells, almost down to the values with nNLCs")
        (trendBasis ecarMethod [] "this paper, Results and Supplementary Figure 9C")
        "glycolytic capacity"],
    intake := W3194982446_intake }

/-- five respiration parameters fell together with zeta potential, with or without IL-4. -/
def Rf128919f77bcec3a : Record (List CovariateTrend) :=
  { value :=
      ([[], [il4Stim]].map fun stim =>
        ["basal respiration", "maximal respiration capacity", "ATP production",
         "spare respiratory capacity"].map
          (trendOf (bmdmSetting (complexSeries :: stim)
              [if stim.isEmpty then "unstimulated" else "IL-4-stimulated"])
            "zeta potential of the nanocarriers, lowered by complexing with siRNA"
            ReportedShift.decreased none none none
            (trendBasis ocrMethod [4, 6] "this paper, Figures 6G to 6J")) ++
        [trendOf (bmdmSetting (complexSeries :: stim)
            [if stim.isEmpty then "unstimulated" else "IL-4-stimulated"])
          "zeta potential of the nanocarriers, lowered by complexing with siRNA"
          ReportedShift.decreased none none none
          (trendBasis ocrMethod [] "this paper, Results and supplementary figures")
          "proton leak"]).flatten,
    intake := W3194982446_intake }

/-- two respiration parameters showed no statistically significant effect of the
    differently charged carriers. -/
def Rdd6a6a87015dd727 : Record (List CovariateTrend) :=
  { value :=
      ["nonmitochondrial oxygen consumption", "percentage of coupling efficiency"].map
        (trendOf (bmdmSetting [complexSeries] ["both unstimulated and IL-4-stimulated"])
          "zeta potential of the nanocarriers, lowered by complexing with siRNA"
          ReportedShift.notAltered (some false) none none
          (trendBasis ocrMethod []
            "this paper, Results and Supplementary Figures 9D and 9E")),
    intake := W3194982446_intake }

end Organum

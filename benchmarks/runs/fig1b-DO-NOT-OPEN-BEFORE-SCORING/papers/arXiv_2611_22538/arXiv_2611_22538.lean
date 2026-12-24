import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_22538_intake : Intake :=
  { source := "sha256:d50a18d77264d7899894cb46390ba8a2261d3d835547d328bbad4c9db1eb811f", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+221569860668", submitter := "organum-reader" }

/-- Level of anharmonic lattice theory used to compute a crystal's free energy and
    the quantities derived from it, such as the equilibrium lattice constant. -/
inductive AnharmonicFreeEnergyMethod where
  /-- self-consistent phonon (SCP) theory, Gaussian state optimized on the Born–Oppenheimer potential truncated at quartic order -/
  | scpQuartic
  /-- quartic SCP plus the cubic vacuum-bubble free-energy correction evaluated with the bare cubic Born–Oppenheimer derivative -/
  | scpQuarticPlusBareBubble
  /-- stochastic self-consistent harmonic approximation (SSCHA), Gaussian state optimized on the complete Born–Oppenheimer potential -/
  | sscha
  /-- SSCHA plus the cubic vacuum-bubble correction built with the Gaussian-averaged (fluctuation-dressed) cubic vertex -/
  | sschaPlusDressedBubble
  /-- SSCHA plus the cubic vacuum-bubble correction built with the bare cubic vertex on the SSCHA propagator -/
  | sschaPlusBareBubble
  deriving DecidableEq, Repr

/-- Which cubic interaction vertex enters a cubic-bubble calculation. -/
inductive CubicVertexChoice where
  /-- the Gaussian-averaged third derivative of the full Born–Oppenheimer potential (fluctuation-dressed) -/
  | dressed
  /-- the bare third derivative of the Born–Oppenheimer potential at the centroid positions -/
  | bare
  deriving DecidableEq, Repr

/-- How a fixed-volume calculation is mapped onto pressure through an equation of state. -/
inductive EquationOfStateMapping where
  /-- pressure from the SSCHA variational free energy alone, minus its volume derivative -/
  | sscha
  /-- pressure from the SSCHA free energy plus the cubic vacuum-bubble correction built with the given vertex -/
  | sschaPlusBubble (vertex : CubicVertexChoice)
  deriving DecidableEq, Repr

/-- Zone-boundary octahedral-tilt soft modes of a cubic perovskite-like framework. -/
inductive ZoneBoundaryTiltMode where
  /-- the tilt mode at the M point of the cubic Brillouin zone (M_3^+ in the paper's labelling) -/
  | mPoint
  /-- the tilt mode at the R point of the cubic Brillouin zone (R_4^+ in the paper's labelling) -/
  | rPoint
  deriving DecidableEq, Repr

/-- Qualitative relation of a computed quantity to its measured value, as a paper words it. -/
inductive ComparisonToMeasurement where
  /-- the computed value is reported as close to the measured value -/
  | closeTo
  /-- the computed value is reported as below (underestimating) the measured value -/
  | underestimates
  /-- the computed value is reported as above (overestimating) the measured value -/
  | overestimates
  deriving DecidableEq, Repr

/-- A computed temperature T* at which the linear thermal-expansion coefficient of a
    crystal at zero external pressure vanishes, marking the crossover from negative to
    positive thermal expansion. Differs from `ReportedThermalExpansionOnset` in being a
    calculation by a named method rather than a value inferred from measurement. -/
structure ComputedThermalExpansionCrossover where
  material : String
  method   : AnharmonicFreeEnergyMethod
  kelvin   : Rat
  how      : String

/-- An experimentally inferred temperature at which positive thermal expansion sets
    in, with the paper's qualifying words. Differs from
    `ComputedThermalExpansionCrossover` in coming from measurement. -/
structure ReportedThermalExpansionOnset where
  material  : String
  kelvin    : Rat
  qualifier : String
  how       : String
  source    : String

/-- A computed local-stability pressure of a high-symmetry phase: the pressure at which
    the lowest soft-mode eigenvalue of a fixed-volume free-energy Hessian crosses zero,
    after fixed volumes are assigned pressures by a given equation of state. Not a
    thermodynamic phase-boundary pressure. -/
structure MappedLocalStabilityPressure where
  material   : String
  kelvin     : Rat
  mapping    : EquationOfStateMapping
  gigapascal : Rat
  how        : String

/-- A paper's qualitative comparison of computed soft-mode energies with measured ones,
    for a set of modes at one temperature and one choice of cubic vertex. -/
structure SoftModeEnergyVersusMeasurement where
  material          : String
  modes             : List ZoneBoundaryTiltMode
  kelvin            : Rat
  vertex            : CubicVertexChoice
  relation          : ComparisonToMeasurement
  how               : String
  measurementSource : String

/-- A paper's qualitative comparison of two corrected local-stability lines, built with
    the two cubic-vertex choices, against the uncorrected line and experiment. -/
structure CorrectedLocalStabilityLineComparison where
  material                     : String
  bothCorrectionsLowerPressure : Bool
  largerShiftFrom              : CubicVertexChoice
  closerToMeasuredTransition   : CubicVertexChoice
  how                          : String

/-- absolute difference of two rationals. -/
private def absGap (a b : Rat) : Rat := if a ≤ b then b - a else a - b

/-- Crossover temperature of scandium trifluoride from quartic SCP. -/
def R35d5dfb69a804289 : Record ComputedThermalExpansionCrossover :=
  { value := { material := "scandium trifluoride", method := .scpQuartic, kelvin := 433,
               how := "interpolated temperature where the thermal-expansion coefficient of the zero-pressure equilibrium lattice constant vanishes, this paper" },
    intake := arXiv_2611_22538_intake }

/-- Crossover temperature of scandium trifluoride from the SSCHA. -/
def Rc70d4f8f1ded47fb : Record ComputedThermalExpansionCrossover :=
  { value := { material := "scandium trifluoride", method := .sscha, kelvin := 651,
               how := "interpolated temperature where the thermal-expansion coefficient of the zero-pressure equilibrium lattice constant vanishes, this paper" },
    intake := arXiv_2611_22538_intake }

/-- Crossover temperature of scandium trifluoride from SSCHA plus the dressed-vertex cubic vacuum bubble. -/
def R8393702cd0c69afb : Record ComputedThermalExpansionCrossover :=
  { value := { material := "scandium trifluoride", method := .sschaPlusDressedBubble, kelvin := 672,
               how := "interpolated temperature where the thermal-expansion coefficient of the zero-pressure equilibrium lattice constant vanishes, this paper" },
    intake := arXiv_2611_22538_intake }

/-- Crossover temperature of scandium trifluoride from SSCHA plus the bare-vertex cubic vacuum bubble. -/
def Rdc621763abd73eaf : Record ComputedThermalExpansionCrossover :=
  { value := { material := "scandium trifluoride", method := .sschaPlusBareBubble, kelvin := 753,
               how := "interpolated temperature where the thermal-expansion coefficient of the zero-pressure equilibrium lattice constant vanishes, this paper" },
    intake := arXiv_2611_22538_intake }

/-- Experimentally inferred onset of positive thermal expansion in scandium trifluoride, as cited. -/
def R86f0e0a2c215f607 : Record ReportedThermalExpansionOnset :=
  { value := { material := "scandium trifluoride", kelvin := 1100, qualifier := "above approximately",
               how := "inferred from measurement, as cited", source := "cited work of Greve et al." },
    intake := arXiv_2611_22538_intake }

/-- Cubic local-stability pressure at low temperature, SSCHA pressure mapping. -/
def Rfa5d0faf0585ee52 : Record MappedLocalStabilityPressure :=
  { value := { material := "scandium trifluoride", kelvin := 50, mapping := .sscha, gigapascal := 0.323,
               how := "zero crossing, by a linear fit near zero, of the lowest R-point tilt eigenvalue of the fixed-volume SSCHA free-energy Hessian (from DFT) against the pressure assigned to each volume; this paper" },
    intake := arXiv_2611_22538_intake }

/-- Cubic local-stability pressure at low temperature, SSCHA plus dressed-vertex bubble pressure mapping. -/
def R8d846cfc2b9cf6d8 : Record MappedLocalStabilityPressure :=
  { value := { material := "scandium trifluoride", kelvin := 50, mapping := .sschaPlusBubble .dressed, gigapascal := 0.261,
               how := "same fixed-volume SSCHA Hessian data as the uncorrected mapping; the bubble correction enters only the equation of state used to assign pressures, not the Hessian; this paper" },
    intake := arXiv_2611_22538_intake }

/-- Cubic local-stability pressure at room temperature, SSCHA pressure mapping. -/
def R2904452c3e78b391 : Record MappedLocalStabilityPressure :=
  { value := { material := "scandium trifluoride", kelvin := 300, mapping := .sscha, gigapascal := 0.947,
               how := "zero crossing, by a linear fit near zero, of the lowest R-point tilt eigenvalue of the fixed-volume SSCHA free-energy Hessian (from DFT) against the pressure assigned to each volume; this paper" },
    intake := arXiv_2611_22538_intake }

/-- Cubic local-stability pressure at room temperature, SSCHA plus dressed-vertex bubble pressure mapping. -/
def R7fabd7d2341423ba : Record MappedLocalStabilityPressure :=
  { value := { material := "scandium trifluoride", kelvin := 300, mapping := .sschaPlusBubble .dressed, gigapascal := 0.766,
               how := "same fixed-volume SSCHA Hessian data as the uncorrected mapping; the bubble correction enters only the equation of state used to assign pressures, not the Hessian; this paper" },
    intake := arXiv_2611_22538_intake }

/-- Dressed-vertex one-shot tilt-mode energies compared with measurement. -/
def R48f6e919a119e63d : Record SoftModeEnergyVersusMeasurement :=
  { value := { material := "scandium trifluoride", modes := [.mPoint, .rPoint], kelvin := 300,
               vertex := .dressed, relation := .closeTo,
               how := "one-shot quasiparticle energies from the dynamical bubble self-energy on the optimized SSCHA propagator, no mode mixing; this paper",
               measurementSource := "cited measurements of Handunkanda et al." },
    intake := arXiv_2611_22538_intake }

/-- Bare-vertex one-shot tilt-mode energies compared with measurement. -/
def Rb778eaad23e5cf2a : Record SoftModeEnergyVersusMeasurement :=
  { value := { material := "scandium trifluoride", modes := [.mPoint, .rPoint], kelvin := 300,
               vertex := .bare, relation := .underestimates,
               how := "one-shot quasiparticle energies from the dynamical bubble self-energy on the optimized SSCHA propagator, no mode mixing, cubic vertices replaced by bare ones; this paper",
               measurementSource := "cited measurements of Handunkanda et al." },
    intake := arXiv_2611_22538_intake }

/-- Comparison of the dressed- and bare-vertex corrected local-stability lines over temperature. -/
def Re53a9e28be0b5457 : Record CorrectedLocalStabilityLineComparison :=
  { value := { material := "scandium trifluoride", bothCorrectionsLowerPressure := true,
               largerShiftFrom := .bare, closerToMeasuredTransition := .bare,
               how := "same fixed-volume SSCHA Hessian data remapped with the two corrected equations of state, compared with the uncorrected SSCHA line and cited experimental transition pressures; this paper" },
    intake := arXiv_2611_22538_intake }

/-- Claim 2: In ScF$_3$, the variational optimization on the full Born-Oppenheimer potential accounts for most of the shift in the thermal-expansion crossover temperature between negative and positive values relative to self-consistent phonon theory with a fourth-order potential.

    "The shift" is read as the paper's total shift from quartic SCP to SSCHA plus the
    dressed-vertex correction; "most" as more than half of it: twice the SCP→SSCHA
    shift exceeds the SCP→(SSCHA+dressed bubble) shift. -/
theorem arXiv_2611_22538_claim_2 :
    2 * (Rc70d4f8f1ded47fb.value.kelvin - R35d5dfb69a804289.value.kelvin) >
      R8393702cd0c69afb.value.kelvin - R35d5dfb69a804289.value.kelvin := by
  decide +kernel

/-- Claim 3: The connected correction changes the crossover modestly, but its volume derivative appreciably shifts the pressure-remapped cubic local-stability limit.

    "Modestly" uses the paper's own comparison: the correction's crossover shift is
    positive but smaller than the shift from the full-potential SSCHA over quartic SCP
    ("comparatively small"). The pressure shifts arise only from the volume derivative
    because both mappings use the same fixed-volume Hessian data (recorded in `how`).
    not stated: appreciably: the paper gives no threshold or comparison for an appreciable shift of the local-stability pressure; only that the pressure is lowered is proved -/
theorem arXiv_2611_22538_claim_3 :
    (0 < R8393702cd0c69afb.value.kelvin - Rc70d4f8f1ded47fb.value.kelvin ∧
      R8393702cd0c69afb.value.kelvin - Rc70d4f8f1ded47fb.value.kelvin <
        Rc70d4f8f1ded47fb.value.kelvin - R35d5dfb69a804289.value.kelvin) ∧
    (R8d846cfc2b9cf6d8.value.gigapascal < Rfa5d0faf0585ee52.value.gigapascal ∧
      R7fabd7d2341423ba.value.gigapascal < R2904452c3e78b391.value.gigapascal) := by
  decide +kernel

/-- Claim 4: Using the bare cubic vertex appears to improve agreement with the thermodynamic measurements, yet it systematically underestimates the measured zone-boundary tilt-mode energies at high temperatures.

    Thermodynamic agreement: the bare-vertex crossover lies closer to the cited onset
    than the dressed-vertex crossover, and the bare-vertex local-stability line is
    reported closer to the measured transition pressures. Tilt modes: at the paper's
    high temperature, 300 K, the bare-vertex energies underestimate the measured ones for
    both the M- and R-point modes. -/
theorem arXiv_2611_22538_claim_4 :
    (absGap R86f0e0a2c215f607.value.kelvin Rdc621763abd73eaf.value.kelvin <
        absGap R86f0e0a2c215f607.value.kelvin R8393702cd0c69afb.value.kelvin ∧
      Re53a9e28be0b5457.value.closerToMeasuredTransition = .bare) ∧
    (Rb778eaad23e5cf2a.value.vertex = .bare ∧
      Rb778eaad23e5cf2a.value.relation = .underestimates ∧
      ZoneBoundaryTiltMode.mPoint ∈ Rb778eaad23e5cf2a.value.modes ∧
      ZoneBoundaryTiltMode.rPoint ∈ Rb778eaad23e5cf2a.value.modes ∧
      Rb778eaad23e5cf2a.value.kelvin = 300) := by
  decide +kernel

/-- Claim 5: The fluctuation-dressed interaction gives more moderate thermodynamic corrections but yields phonon energies in better agreement with experiments.

    More moderate: the dressed-vertex crossover correction is smaller than the
    bare-vertex one, and the bare vertex is reported to give the larger local-stability
    pressure shift. Better agreement: at the same temperature the dressed-vertex energies
    are reported close to measurement while the bare-vertex ones underestimate it. -/
theorem arXiv_2611_22538_claim_5 :
    (R8393702cd0c69afb.value.kelvin - Rc70d4f8f1ded47fb.value.kelvin <
        Rdc621763abd73eaf.value.kelvin - Rc70d4f8f1ded47fb.value.kelvin ∧
      Re53a9e28be0b5457.value.largerShiftFrom = .bare) ∧
    (R48f6e919a119e63d.value.relation = .closeTo ∧
      Rb778eaad23e5cf2a.value.relation = .underestimates ∧
      R48f6e919a119e63d.value.kelvin = Rb778eaad23e5cf2a.value.kelvin) := by
  decide +kernel

/-- Claim 6: These results show that connected non-Gaussian correlations can significantly affect free-energy derivatives and soft-mode dynamics near a structural instability

    Free-energy derivatives: adding the connected correction to the equation of state
    changes the cubic local-stability pressure at both temperatures. Soft-mode dynamics:
    the choice of cubic vertex in the connected bubble changes how the tilt-mode energies
    compare with measurement at 300 K.
    not stated: significantly: the paper gives no criterion for a significant effect on free-energy derivatives or soft-mode dynamics; only that the effect is nonzero is proved -/
theorem arXiv_2611_22538_claim_6 :
    (R8d846cfc2b9cf6d8.value.gigapascal ≠ Rfa5d0faf0585ee52.value.gigapascal ∧
      R7fabd7d2341423ba.value.gigapascal ≠ R2904452c3e78b391.value.gigapascal) ∧
    R48f6e919a119e63d.value.relation ≠ Rb778eaad23e5cf2a.value.relation := by
  decide +kernel

end Organum

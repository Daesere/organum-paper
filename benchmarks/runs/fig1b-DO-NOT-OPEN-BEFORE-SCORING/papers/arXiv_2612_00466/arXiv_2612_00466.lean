import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_00466_intake : Intake :=
  { source := "sha256:77990251dc8818fc2416ac6f5331d332111f234068ded7240f3c0dfc5aab8206", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- where a recorded value comes from: obtained in the paper itself, or taken from cited work. -/
inductive ValueProvenance where
  /-- computed or measured in the paper that reports it -/
  | thisPaper
  /-- taken from the cited work -/
  | cited (reference : String)
  deriving Repr

/-- a closed temperature interval `[lo, hi]` in kelvin, as a paper states it. -/
structure KelvinInterval where
  /-- lower end, K -/
  lo : Rat
  /-- upper end, K -/
  hi : Rat

/-- a two-dimensional carrier concentration, written as `mantissa × 10^exponent10` carriers per cm². -/
structure ArealCarrierDensityCm2 where
  /-- mantissa -/
  mantissa : Rat
  /-- power of ten -/
  exponent10 : Int

/-- the solution of the linearized electron Boltzmann transport equation used to compute a transport coefficient. -/
inductive LinearizedBTESolution where
  /-- relaxation time approximation: only the diagonal of the scattering matrix is kept -/
  | rta
  /-- exact solution by diagonalizing the full symmetrized scattering matrix (relaxons) -/
  | relaxons
  deriving Repr, DecidableEq

/-- the outcome of comparing the relaxation times of one group of eigenmodes of a scattering
    matrix with those of the remaining eigenmodes. -/
inductive RelaxationTimescaleComparison where
  /-- the group relaxes on a timescale set apart from the rest -/
  | separated
  /-- the group relaxes on essentially the same timescale as the rest -/
  | sameTimescale
  deriving Repr, DecidableEq

/-- an observation, read from the eigenvalue spectrum (relaxation times `τ_α`) of a computed
    electron scattering matrix, of whether the relaxation times of one group of relaxon
    eigenmodes are set apart from those of the other eigenmodes. -/
structure RelaxonTimescaleObservation where
  /-- the material system -/
  system : String
  /-- temperature of the calculation, K -/
  temperatureK : Rat
  /-- carrier concentration, when the paper states it for this analysis -/
  carrierDensity : Option ArealCarrierDensityCm2
  /-- the matrix whose spectrum is analysed -/
  matrix : String
  /-- eigenmodes left out of the comparison -/
  excludedModes : String
  /-- the group of eigenmodes whose relaxation times are compared -/
  group : String
  /-- what the group is compared with -/
  comparedWith : String
  /-- the outcome of the comparison -/
  outcome : RelaxationTimescaleComparison
  /-- the size of the separation, in the paper's words -/
  separationPhrase : String
  /-- the size of the separation in orders of magnitude, when given as a number -/
  separationOrdersOfMagnitude : Option Nat
  /-- how the spectrum was obtained -/
  method : String
  /-- where the observation comes from -/
  provenance : ValueProvenance

/-- the paper's stated signature of the tomographic regime: the relaxation times of the
    odd-order angular-harmonic modes are separated from those of the rest. The paper says the
    regime can emerge "due to a separation of the relaxation times of even and odd modes of charge transport"
    (after Gurzhi), and calls the separation it finds at low temperature what "one would expect
    in a tomographic regime of transport". -/
def TomographicTimescaleSignature (o : RelaxonTimescaleObservation) : Prop :=
  o.outcome = RelaxationTimescaleComparison.separated

/-- exponents `λ` of power-law fits `∝ T^(−λ)` to computed temperature-dependent shear
    viscosities (dynamic `η_xyxy` and kinematic `ν_xyxy`) over a full, a low and a high
    temperature range. -/
structure ShearViscosityPowerLawExponents where
  /-- the material system -/
  system : String
  /-- carrier concentration -/
  carrierDensity : ArealCarrierDensityCm2
  /-- solution of the linearized BTE -/
  solution : LinearizedBTESolution
  /-- band structure used -/
  electronicStructure : String
  /-- full fit range, K -/
  fullRange : KelvinInterval
  /-- low-temperature fit range, K -/
  lowRange : KelvinInterval
  /-- high-temperature fit range, K -/
  highRange : KelvinInterval
  /-- λ of the dynamic shear viscosity, low range -/
  dynamicLow : Rat
  /-- λ of the dynamic shear viscosity, high range -/
  dynamicHigh : Rat
  /-- λ of the dynamic shear viscosity, full range -/
  dynamicFull : Rat
  /-- λ of the kinematic shear viscosity, low range -/
  kinematicLow : Rat
  /-- λ of the kinematic shear viscosity, high range -/
  kinematicHigh : Rat
  /-- λ of the kinematic shear viscosity, full range -/
  kinematicFull : Rat
  /-- how the exponents were obtained -/
  method : String
  /-- where they come from -/
  provenance : ValueProvenance

/-- whether a computed temperature dependence changes under a control modification of the calculation. -/
inductive TemperatureDependenceChange where
  /-- the temperature dependence remains unchanged -/
  | unchanged
  /-- the temperature dependence changes -/
  | changed
  deriving Repr, DecidableEq

/-- the outcome of a control calculation in which one ingredient of a computation is replaced,
    compared with the unmodified calculation. -/
structure ControlCalculationComparison where
  /-- the material system -/
  system : String
  /-- the compared quantity -/
  quantity : String
  /-- the modification made -/
  modification : String
  /-- the constant value the interaction matrix elements are set to -/
  interactionMatrixElementValue : Rat
  /-- the carrier concentration, in the paper's words -/
  dopingDescription : String
  /-- the carrier concentration as a number, when the passage states it -/
  carrierDensity : Option ArealCarrierDensityCm2
  /-- the outcome -/
  outcome : TemperatureDependenceChange
  /-- where it comes from -/
  provenance : ValueProvenance

/-- Relaxon spectrum of doped graphene at 8 K: odd-order angular harmonics separated in decay
    time from the remaining modes (momentum eigenvectors excluded). -/
def R42be7e97d22bcfc1 : Record RelaxonTimescaleObservation :=
  { value :=
      { system := "doped monolayer graphene"
        temperatureK := 8
        carrierDensity := none
        matrix := "symmetrized electron-electron scattering matrix of the linearized Boltzmann transport equation"
        excludedModes := "momentum eigenvectors, which are zero modes within numerical precision"
        group := "relaxon eigenmodes that are odd-order angular harmonics of the Fermi surface"
        comparedWith := "the remaining relaxon eigenmodes"
        outcome := RelaxationTimescaleComparison.separated
        separationPhrase := "several orders of magnitude"
        separationOrdersOfMagnitude := none
        method := "first-principles: diagonalization of the full scattering matrix built from GW quasiparticle bands and Wannier-interpolated screened Coulomb matrix elements; relaxation times are inverse eigenvalues"
        provenance := ValueProvenance.thisPaper }
    intake := arXiv_2612_00466_intake }

/-- Power-law exponents of the shear viscosity, relaxon solution, lower electron doping. -/
def Rd5b93602b4083e59 : Record ShearViscosityPowerLawExponents :=
  { value :=
      { system := "electron-doped monolayer graphene"
        carrierDensity := { mantissa := 2, exponent10 := 11 }
        solution := LinearizedBTESolution.relaxons
        electronicStructure := "GW quasiparticle band structure"
        fullRange := { lo := 5, hi := 300 }
        lowRange := { lo := 5, hi := 75 }
        highRange := { lo := 100, hi := 300 }
        dynamicLow := 1.863
        dynamicHigh := 0.876
        dynamicFull := 1.591
        kinematicLow := 1.869
        kinematicHigh := 1.074
        kinematicFull := 1.639
        method := "power-law fit of computed shear viscosity versus temperature over each range"
        provenance := ValueProvenance.thisPaper }
    intake := arXiv_2612_00466_intake }

/-- Power-law exponents of the shear viscosity, RTA solution, lower electron doping. -/
def Rae59b03347ecb3ca : Record ShearViscosityPowerLawExponents :=
  { value :=
      { system := "electron-doped monolayer graphene"
        carrierDensity := { mantissa := 2, exponent10 := 11 }
        solution := LinearizedBTESolution.rta
        electronicStructure := "GW quasiparticle band structure"
        fullRange := { lo := 5, hi := 300 }
        lowRange := { lo := 5, hi := 75 }
        highRange := { lo := 100, hi := 300 }
        dynamicLow := 1.833
        dynamicHigh := 1.391
        dynamicFull := 1.724
        kinematicLow := 1.839
        kinematicHigh := 1.588
        kinematicFull := 1.772
        method := "power-law fit of computed shear viscosity versus temperature over each range"
        provenance := ValueProvenance.thisPaper }
    intake := arXiv_2612_00466_intake }

/-- Power-law exponents of the shear viscosity, relaxon solution, higher electron doping. -/
def Ra0e31cb7eb59bec0 : Record ShearViscosityPowerLawExponents :=
  { value :=
      { system := "electron-doped monolayer graphene"
        carrierDensity := { mantissa := 1, exponent10 := 12 }
        solution := LinearizedBTESolution.relaxons
        electronicStructure := "GW quasiparticle band structure"
        fullRange := { lo := 5, hi := 300 }
        lowRange := { lo := 5, hi := 75 }
        highRange := { lo := 100, hi := 300 }
        dynamicLow := 1.964
        dynamicHigh := 1.425
        dynamicFull := 1.845
        kinematicLow := 1.966
        kinematicHigh := 1.473
        kinematicFull := 1.856
        method := "power-law fit of computed shear viscosity versus temperature over each range"
        provenance := ValueProvenance.thisPaper }
    intake := arXiv_2612_00466_intake }

/-- Power-law exponents of the shear viscosity, RTA solution, higher electron doping. -/
def R3dc6c955a856253d : Record ShearViscosityPowerLawExponents :=
  { value :=
      { system := "electron-doped monolayer graphene"
        carrierDensity := { mantissa := 1.0, exponent10 := 12 }
        solution := LinearizedBTESolution.rta
        electronicStructure := "GW quasiparticle band structure"
        fullRange := { lo := 5, hi := 300 }
        lowRange := { lo := 5, hi := 75 }
        highRange := { lo := 100, hi := 300 }
        dynamicLow := 1.848
        dynamicHigh := 1.683
        dynamicFull := 1.822
        kinematicLow := 1.850
        kinematicHigh := 1.732
        kinematicFull := 1.834
        method := "power-law fit of computed shear viscosity versus temperature over each range"
        provenance := ValueProvenance.thisPaper }
    intake := arXiv_2612_00466_intake }

/-- Control calculation with constant interaction matrix elements: the temperature dependence
    of the viscosity remains unchanged. -/
def Rd3cc66ac86a24b1d : Record ControlCalculationComparison :=
  { value :=
      { system := "electron-doped monolayer graphene"
        quantity := "temperature dependence of the computed viscosity"
        modification := "el-el interaction matrix elements Γ set to a constant, leaving only the scattering phase space"
        interactionMatrixElementValue := 1
        dopingDescription := "the lower electron doping"
        carrierDensity := none
        outcome := TemperatureDependenceChange.unchanged
        provenance := ValueProvenance.thisPaper }
    intake := arXiv_2612_00466_intake }

/-- Claim 1: Through a spectral analysis of the scattering matrix, we observe a separation of the decay times of odd and even eigenmodes of the matrix, providing evidence for a tomographic regime at low temperatures.

    Stated over the relaxon spectrum at 8 K: the relaxation times of the odd-order angular
    harmonics are separated from those of the remaining modes, which is the paper's stated
    tomographic signature, and that temperature lies in the paper's low-temperature range
    (the low-T fit range). The paper groups the modes by the parity of the angular-harmonic
    order, as recorded. -/
theorem arXiv_2612_00466_claim_1 :
    TomographicTimescaleSignature R42be7e97d22bcfc1.value ∧
    Rd5b93602b4083e59.value.lowRange.lo ≤ R42be7e97d22bcfc1.value.temperatureK ∧
    R42be7e97d22bcfc1.value.temperatureK ≤ Rd5b93602b4083e59.value.lowRange.hi :=
  ⟨by unfold TomographicTimescaleSignature; decide +kernel, by decide +kernel, by decide +kernel⟩

end Organum

import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_04976_intake : Intake :=
  { source := "sha256:82d1f4f3e654d3560ff10fa180067ec1bd1a83018fddecb185b8804d5aae3dff", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- One row of a table of debris-disc inputs and steady-state collisional-cascade results
    (ARKS XII, Table A.1). The input columns are adopted from cited work: stellar mass,
    luminosity, age, fractional luminosity, belt centre radius (centre of a fitted Gaussian
    surface density), width (FWHM of that Gaussian) and dust mass (assuming q = 3.5,
    grains 1 um to 1 cm) from Marino et al. (2026); aspect ratio (HWHM of the vertical
    profile over radius, from parametric fits) from Zawadzki et al. (2026). The last three
    columns are computed in this paper: collision velocity v_rel = 2 sqrt 3 h v_K, and the
    radius and unit-log-bin mass of the planetesimals feeding the cascade, for a primordial
    power-law size distribution of slope q_p = 3, basalt disruption law, bulk density
    2.6 g/cm^3, solved from t_frag(s_pl) = t_age. -/
structure ArksCascadeRow where
  /-- system name as printed -/
  system : String
  /-- stellar mass, solar masses (cited) -/
  stellarMassSolar : Rat
  /-- stellar luminosity, solar luminosities (cited) -/
  stellarLuminositySolar : Rat
  /-- stellar age, Myr (cited) -/
  ageMyr : Rat
  /-- disc fractional luminosity, in units of 10^-4 (cited) -/
  fractionalLuminosityScaled : Rat
  /-- stellocentric radius of peak dust surface density, au (cited) -/
  centralRadiusAu : Rat
  /-- disc radial width (FWHM), au (cited) -/
  radialWidthAu : Rat
  /-- disc aspect ratio, dimensionless (cited) -/
  aspectRatio : Rat
  /-- millimetre dust mass, Earth masses (cited) -/
  dustMassEarth : Rat
  /-- average collision velocity, km/s (computed in this paper) -/
  collisionVelocityKmPerS : Rat
  /-- radius of the planetesimals feeding the cascade for q_p = 3, km (computed here) -/
  planetesimalRadiusKm : Rat
  /-- mass in the unit log-bin of size around that radius for q_p = 3, Earth masses
      (computed here) -/
  planetesimalMassEarth : Rat

/-- a number as a paper states it, with whether the paper marks it approximate ("~"). -/
structure StatedNumber where
  /-- the number as stated -/
  value : Rat
  /-- true when the paper marks it as approximate -/
  approximate : Bool

/-- an upper bound as a paper states it; `strict` when stated as "less than"/"lower than",
    unlike `StatedNumber`, which carries no direction. -/
structure StatedUpperBound where
  /-- the bound as stated -/
  value : Rat
  /-- true for a strict ("less than") bound -/
  strict : Bool

/-- a paper's summary, across its sample, of the planetesimals feeding steady-state
    collisional cascades: which primordial slopes q_p it covers, the size range in the
    paper's words, and a stated upper bound on the total mass in those planetesimals
    (Earth masses). -/
structure CascadeTopSummary where
  /-- primordial size-distribution slopes covered -/
  primordialSlopes : List Rat
  /-- size range in the paper's words -/
  sizeRangeWords : String
  /-- stated bound on total planetesimal mass, Earth masses -/
  totalMassUpperEarth : StatedUpperBound

/-- a paper's stated range, across its sample, of the radius of planetesimals feeding
    steady-state collisional cascades (the minimum size of primordial bodies). -/
structure CascadeTopSizeRange where
  /-- lower end, metres -/
  lowerMetres : StatedNumber
  /-- upper end, kilometres -/
  upperKm : StatedNumber

/-- tolerance within which two estimates are reported to agree. -/
inductive AgreementTolerance where
  /-- within a factor of an order of magnitude -/
  | withinOrderOfMagnitude
  deriving DecidableEq

/-- a hedge a paper attaches to a reported finding, kept as the paper's qualifier and not
    quantified. -/
inductive Hedge where
  /-- no hedge -/
  | none
  /-- "largely": the paper gives no count of exceptions -/
  | largely
  deriving DecidableEq

/-- a reported comparison of two estimates of the same quantity over a sample. -/
structure EstimateAgreement where
  /-- the quantity estimated -/
  quantity : String
  /-- first estimate's basis -/
  firstEstimate : String
  /-- second estimate's basis -/
  secondEstimate : String
  /-- the second estimate is reported to tend to be somewhat lower than the first -/
  secondTendsSomewhatLower : Bool
  /-- reported agreement tolerance -/
  tolerance : AgreementTolerance
  /-- hedge on the agreement -/
  hedge : Hedge

/-- a prescription for the solid mass of a protoplanetary disc as dust-to-gas ratio times
    total disc mass, the latter a fraction of the stellar mass. -/
structure SolidMassPrescription where
  /-- dust-to-gas mass ratio -/
  dustToGasRatio : Rat
  /-- total protoplanetary disc mass over stellar mass -/
  discToStellarMassRatio : Rat
  /-- where the prescription is taken from -/
  source : String

/-- Earth masses per solar mass. A physical constant (IAU 2015 nominal GM_sun/GM_earth,
    rounded down), not a value from the paper; used only to convert the stellar-mass-based
    solid-mass prescription into Earth masses. -/
def earthMassesPerSolarMass : Rat := 332946

/-- expected protoplanetary solid mass, in Earth masses, for a star of the given mass in
    solar masses. -/
def expectedSolidMassEarth (p : SolidMassPrescription) (mStarSolar : Rat) : Rat :=
  p.dustToGasRatio * p.discToStellarMassRatio * mStarSolar * earthMassesPerSolarMass

/-- a finding a paper reports as shared with cited work: an upper bound on a quantity. -/
structure SharedBoundFinding where
  /-- the quantity bounded -/
  quantity : String
  /-- the bound, Earth masses -/
  upperEarth : StatedNumber
  /-- stated as strict ("smaller than") -/
  strict : Bool
  /-- the paper states the finding is as in the cited work -/
  agreesWithCited : Bool
  /-- the cited work -/
  citedWork : String

/-- regime of gravitational stirring by embedded bodies. -/
inductive StirringRegime where
  /-- dispersion-dominated (super-Hill) -/
  | dispersionDominated
  /-- shear-dominated (sub-Hill) -/
  | shearDominated
  deriving DecidableEq

/-- outcome of solving a set of constraints on stirrer mass and surface density. -/
inductive ConstraintOutcome where
  /-- the constraints leave finite, non-empty ranges -/
  | finiteRanges
  /-- constraints were obtained; their extent is not stated in words -/
  | constraintsObtained
  /-- no combination satisfies all constraints -/
  | noCombination
  deriving DecidableEq

/-- reported result of constraining the mass and surface density of stirrers embedded in a
    debris disc that have stirred it from negligible excitation over the system age. -/
structure StirrerConstraintResult where
  /-- discs the result covers -/
  discs : String
  /-- stirring regime assumed -/
  regime : StirringRegime
  /-- collisional damping of dust included -/
  collisionalDampingIncluded : Bool
  /-- constraints applied -/
  constraints : List String
  /-- whether total stirrer mass is capped by the protoplanetary solid mass (unknown if
      not stated) -/
  totalMassCappedBySolidMass : Option Bool
  /-- outcome -/
  outcome : ConstraintOutcome

/-- Tabulated inputs and cascade results for HD 10647. -/
def Red901b3915969fb0 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 10647",
        stellarMassSolar := 1.1,
        stellarLuminositySolar := 1.6,
        ageMyr := 1700,
        fractionalLuminosityScaled := 2.6,
        centralRadiusAu := 104,
        radialWidthAu := 65,
        aspectRatio := 0.053,
        dustMassEarth := 0.03,
        collisionVelocityKmPerS := 0.6,
        planetesimalRadiusKm := 3.9,
        planetesimalMassEarth := 9.7 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 131835. -/
def R0488ab3decd63165 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 131835",
        stellarMassSolar := 1.7,
        stellarLuminositySolar := 8.9,
        ageMyr := 16,
        fractionalLuminosityScaled := 23,
        centralRadiusAu := 77,
        radialWidthAu := 65,
        aspectRatio := 0.022,
        dustMassEarth := 0.45,
        collisionVelocityKmPerS := 0.3,
        planetesimalRadiusKm := 0.6,
        planetesimalMassEarth := 23.3 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 14055. -/
def R7ada22df9438dfd4 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 14055",
        stellarMassSolar := 2.2,
        stellarLuminositySolar := 29.0,
        ageMyr := 300,
        fractionalLuminosityScaled := 0.89,
        centralRadiusAu := 169,
        radialWidthAu := 162,
        aspectRatio := 0.054,
        dustMassEarth := 0.05,
        collisionVelocityKmPerS := 0.6,
        planetesimalRadiusKm := 0.02,
        planetesimalMassEarth := 0.2 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 15115. -/
def Rb0da41b55bd129ee : Record ArksCascadeRow :=
  { value :=
      { system := "HD 15115",
        stellarMassSolar := 1.4,
        stellarLuminositySolar := 3.7,
        ageMyr := 45,
        fractionalLuminosityScaled := 4.7,
        centralRadiusAu := 81,
        radialWidthAu := 14,
        aspectRatio := 0.022,
        dustMassEarth := 0.07,
        collisionVelocityKmPerS := 0.3,
        planetesimalRadiusKm := 1.0,
        planetesimalMassEarth := 5.6 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 161868. -/
def Ra9e422e636b7547f : Record ArksCascadeRow :=
  { value :=
      { system := "HD 161868",
        stellarMassSolar := 2.1,
        stellarLuminositySolar := 24.0,
        ageMyr := 300,
        fractionalLuminosityScaled := 0.65,
        centralRadiusAu := 121,
        radialWidthAu := 134,
        aspectRatio := 0.19,
        dustMassEarth := 0.03,
        collisionVelocityKmPerS := 2.6,
        planetesimalRadiusKm := 1.7,
        planetesimalMassEarth := 5.5 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 197481 (AU Mic). -/
def R11eeea473e331944 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 197481 (AU Mic)",
        stellarMassSolar := 0.6,
        stellarLuminositySolar := 0.1,
        ageMyr := 23,
        fractionalLuminosityScaled := 3.9,
        centralRadiusAu := 34,
        radialWidthAu := 13,
        aspectRatio := 0.0028,
        dustMassEarth := 0.012,
        collisionVelocityKmPerS := 0.04,
        planetesimalRadiusKm := 0.003,
        planetesimalMassEarth := 0.03 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 32297. -/
def Rf939b80352a31479 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 32297",
        stellarMassSolar := 1.6,
        stellarLuminositySolar := 7.0,
        ageMyr := 30,
        fractionalLuminosityScaled := 61,
        centralRadiusAu := 116,
        radialWidthAu := 37,
        aspectRatio := 0.009,
        dustMassEarth := 0.87,
        collisionVelocityKmPerS := 0.1,
        planetesimalRadiusKm := 0.3,
        planetesimalMassEarth := 17.1 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 39060 (beta Pic). -/
def Rfd3b12ca8df9c3eb : Record ArksCascadeRow :=
  { value :=
      { system := "HD 39060 (beta Pic)",
        stellarMassSolar := 1.7,
        stellarLuminositySolar := 8.7,
        ageMyr := 23,
        fractionalLuminosityScaled := 25,
        centralRadiusAu := 104,
        radialWidthAu := 97,
        aspectRatio := 0.112,
        dustMassEarth := 0.12,
        collisionVelocityKmPerS := 1.5,
        planetesimalRadiusKm := 0.4,
        planetesimalMassEarth := 4.6 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 61005. -/
def Rf855e1c090273781 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 61005",
        stellarMassSolar := 0.9,
        stellarLuminositySolar := 0.6,
        ageMyr := 45,
        fractionalLuminosityScaled := 25,
        centralRadiusAu := 72,
        radialWidthAu := 36,
        aspectRatio := 0.015,
        dustMassEarth := 0.15,
        collisionVelocityKmPerS := 0.2,
        planetesimalRadiusKm := 0.4,
        planetesimalMassEarth := 4.3 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 76582. -/
def R481136394b84eba9 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 76582",
        stellarMassSolar := 1.6,
        stellarLuminositySolar := 9.9,
        ageMyr := 1200,
        fractionalLuminosityScaled := 2,
        centralRadiusAu := 204,
        radialWidthAu := 176,
        aspectRatio := 0.192,
        dustMassEarth := 0.12,
        collisionVelocityKmPerS := 1.8,
        planetesimalRadiusKm := 3.3,
        planetesimalMassEarth := 39.4 },
    intake := arXiv_2611_04976_intake }

/-- Tabulated inputs and cascade results for HD 9672 (49 Ceti). -/
def R4935dcb7dfa8c440 : Record ArksCascadeRow :=
  { value :=
      { system := "HD 9672 (49 Ceti)",
        stellarMassSolar := 2.0,
        stellarLuminositySolar := 15.0,
        ageMyr := 45,
        fractionalLuminosityScaled := 7.2,
        centralRadiusAu := 135,
        radialWidthAu := 158,
        aspectRatio := 0.046,
        dustMassEarth := 0.21,
        collisionVelocityKmPerS := 0.6,
        planetesimalRadiusKm := 0.02,
        planetesimalMassEarth := 0.9 },
    intake := arXiv_2611_04976_intake }

/-- the eleven tabulated rows, in table order. -/
def arksCascadeRows : List ArksCascadeRow :=
  [Red901b3915969fb0.value, R0488ab3decd63165.value, R7ada22df9438dfd4.value,
   Rb0da41b55bd129ee.value, Ra9e422e636b7547f.value, R11eeea473e331944.value,
   Rf939b80352a31479.value, Rfd3b12ca8df9c3eb.value, Rf855e1c090273781.value,
   R481136394b84eba9.value, R4935dcb7dfa8c440.value]

/-- Summary, over the sample and both primordial slopes, of the planetesimals feeding the
    cascades (computed in this paper): size range in words and total-mass bound. -/
def Rc5b9a9bc19a97807 : Record CascadeTopSummary :=
  { value :=
      { primordialSlopes := [3, 4],
        sizeRangeWords := "from a few metres to ten kilometres",
        totalMassUpperEarth := { value := 200, strict := true } },
    intake := arXiv_2611_04976_intake }

/-- Stated range of the (minimum) sizes of the primordial planetesimals feeding the
    cascades, over the sample (computed in this paper). -/
def Re2f599e28794ac83 : Record CascadeTopSizeRange :=
  { value :=
      { lowerMetres := { value := 10, approximate := true },
        upperKm := { value := 10, approximate := false } },
    intake := arXiv_2611_04976_intake }

/-- Reported comparison of minimum initial cascade masses estimated from millimetre dust
    masses and from fractional luminosities (computed in this paper). -/
def R2ec59e2edf2d067c : Record EstimateAgreement :=
  { value :=
      { quantity := "minimum initial disc mass in the collisional cascade, sample discs",
        firstEstimate := "from millimetre dust masses",
        secondEstimate := "from fractional luminosities (blowout-sized grains)",
        secondTendsSomewhatLower := true,
        tolerance := AgreementTolerance.withinOrderOfMagnitude,
        hedge := Hedge.largely },
    intake := arXiv_2611_04976_intake }

/-- Prescription for the protoplanetary solid mass, taken from cited work. -/
def R500c4aa5337bcbd6 : Record SolidMassPrescription :=
  { value :=
      { dustToGasRatio := 0.01,
        discToStellarMassRatio := 0.1,
        source := "cited work (Williams)" },
    intake := arXiv_2611_04976_intake }

/-- Reported bound on total planetesimal masses, stated as shared with cited work. -/
def R391cd611c934157b : Record SharedBoundFinding :=
  { value :=
      { quantity := "total mass in planetesimals feeding the cascades",
        upperEarth := { value := 100, approximate := true },
        strict := true,
        agreesWithCited := true,
        citedWork := "Krivov et al." },
    intake := arXiv_2611_04976_intake }

/-- Reported outcome of the damping-free dispersion-dominated stirrer constraints. -/
def R5aa9b9754adf932a : Record StirrerConstraintResult :=
  { value :=
      { discs := "the sample discs",
        regime := StirringRegime.dispersionDominated,
        collisionalDampingIncluded := false,
        constraints := ["stirred to the present inclination dispersion within the system age",
          "at least one whole stirrer within its stirring width",
          "excitation not above the stirrer escape velocity",
          "total stirrer mass below the protoplanetary solid mass"],
        totalMassCappedBySolidMass := some true,
        outcome := ConstraintOutcome.finiteRanges },
    intake := arXiv_2611_04976_intake }

/-- Reported outcome of the stirrer constraints with stirring balanced by collisional
    damping, for the two discs where damping is efficient. -/
def Rea25492f82a74379 : Record StirrerConstraintResult :=
  { value :=
      { discs := "HD 197481 and HD 32297",
        regime := StirringRegime.dispersionDominated,
        collisionalDampingIncluded := true,
        constraints := ["stirring rate equal to collisional damping rate of dust"],
        totalMassCappedBySolidMass := none,
        outcome := ConstraintOutcome.constraintsObtained },
    intake := arXiv_2611_04976_intake }

/-- Claim 1: We find that planetesimals feeding the collisional cascades are less than 20 km in size, while the total masses in the planetesimals are lower than 200 M$_\oplus$.
    Shown over the tabulated q_p = 3 results for every disc, over the stated size range
    (upper end 10 km) covering both q_p, and over the stated strict total-mass bound. -/
theorem arXiv_2611_04976_claim_1 :
    (∀ r ∈ arksCascadeRows, r.planetesimalRadiusKm < 20 ∧ r.planetesimalMassEarth < 200) ∧
    Re2f599e28794ac83.value.upperKm.value < 20 ∧
    Rc5b9a9bc19a97807.value.totalMassUpperEarth.value ≤ 200 ∧
    Rc5b9a9bc19a97807.value.totalMassUpperEarth.strict = true := by
  decide +kernel

/-- Claim 2: There is a good agreement between minimum disc masses inferred from millimetre and infrared observations.
    "Infrared" is the fractional-luminosity estimate; the paper's measure of agreement is
    "within an order of magnitude", which it reports with the hedge "largely". -/
theorem arXiv_2611_04976_claim_2 :
    R2ec59e2edf2d067c.value.tolerance = AgreementTolerance.withinOrderOfMagnitude ∧
    R2ec59e2edf2d067c.value.hedge = Hedge.largely := by
  decide +kernel

/-- Claim 4: In agreement with previous work, the observed dust masses can be explained by steady-state collisional models with reasonable disc masses.
    "Can be explained": the q_p = 3 steady-state model yields planetesimals feeding the
    cascade for every disc. "Reasonable": below the expected protoplanetary solid mass
    (dust-to-gas ratio times total disc mass fraction times stellar mass), the budget the
    paper uses. "In agreement with previous work": the paper's bound shared with Krivov et
    al., which every tabulated mass satisfies. Uses the physical constant
    `earthMassesPerSolarMass`, not given in the paper. -/
theorem arXiv_2611_04976_claim_4 :
    (∀ r ∈ arksCascadeRows, 0 < r.planetesimalRadiusKm ∧
      r.planetesimalMassEarth < expectedSolidMassEarth R500c4aa5337bcbd6.value r.stellarMassSolar) ∧
    (∀ r ∈ arksCascadeRows, r.planetesimalMassEarth < R391cd611c934157b.value.upperEarth.value) ∧
    R391cd611c934157b.value.agreesWithCited = true := by
  decide +kernel

/-- Claim 5: The measured vertical scale-heights can be explained by gravitational stirring from embedded large bodies of reasonable properties.
    "Reasonable": the constraint set caps total stirrer mass by the protoplanetary solid
    mass, the paper's criterion; the damping-free dispersion-dominated constraints leave
    finite ranges, and the two damped discs still receive stirrer constraints (whether the
    cap is applied there is not stated). -/
theorem arXiv_2611_04976_claim_5 :
    R5aa9b9754adf932a.value.regime = StirringRegime.dispersionDominated ∧
    R5aa9b9754adf932a.value.outcome = ConstraintOutcome.finiteRanges ∧
    R5aa9b9754adf932a.value.totalMassCappedBySolidMass = some true ∧
    Rea25492f82a74379.value.outcome = ConstraintOutcome.constraintsObtained := by
  decide +kernel

end Organum

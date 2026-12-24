import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_19060_intake : Intake :=
  { source := "sha256:b2711968717747811352fe2306661a1e7bac2eed3187d0fee75f0c3fbd88066e", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- a chemical element that occurs as matrix, precipitate former or solute in
    Fe-based alloys such as low-alloy steels, named by its element symbol. -/
inductive FeAlloyElement where
  | Fe | Cu | Ni | Mn | Si | P
  deriving DecidableEq, Repr

/-- an interface coefficient (J/m^2) that depends on particle size, reported as
    the span of values it takes over a range of particle sizes. Unlike a single
    interface energy, it records the lowest and highest value over the sizes,
    the temperature of evaluation and the size range when stated. -/
structure InterfaceCoefficientSpan where
  interface    : String
  quantity     : String
  minJPerM2    : Rat
  maxJPerM2    : Rat
  temperatureK : Rat
  radiusMinNm  : Option Rat
  radiusMaxNm  : Option Rat
  method       : String
  source       : String

/-- lowest value of the work of adhesion W = gamma_M/C + gamma_M/P - gamma_C/P
    of a precipitate P attached to a precipitate C in a matrix M, when each
    coefficient may take any value in its reported span (arguments: M/C, M/P, C/P). -/
def workOfAdhesionLowest (mc mp cp : InterfaceCoefficientSpan) : Rat :=
  mc.minJPerM2 + mp.minJPerM2 - cp.maxJPerM2

/-- highest value of the spreading parameter S_P = gamma_M/C - gamma_C/P - gamma_M/P
    when each coefficient may take any value in its reported span
    (arguments: M/C, M/P, C/P). -/
def spreadingParameterHighest (mc mp cp : InterfaceCoefficientSpan) : Rat :=
  mc.maxJPerM2 - cp.minJPerM2 - mp.minJPerM2

/-- the endpoint of a Gibbs adsorption integral for one solute at a precipitate
    interface: the solute's interfacial (Gibbsian) excess and the relative change
    of interfacial free energy reached at a stated matrix content, relative to a
    near-zero matrix content. Differs from a plain excess measurement by carrying
    the integrated free-energy change. -/
structure GibbsAdsorptionEndpoint where
  species             : FeAlloyElement
  interface           : String
  excessAtomsPerNm2   : Rat
  deltaGammaJPerM2    : Rat
  particleRadiusNm    : Rat
  matrixContentAtPct  : Rat
  otherSolutesPresent : List FeAlloyElement
  temperatureK        : Option Rat
  dividingSurface     : String
  method              : String
  source              : String

/-- the slope of one solute's interfacial excess against another solute's
    interfacial excess (dimensionless, atoms per area over atoms per area),
    relative to a stated reference state. -/
structure ExcessResponseSlope where
  resident  : FeAlloyElement
  driver    : FeAlloyElement
  interface : String
  slope     : Rat
  reference : String
  method    : String
  source    : String

/-- an effective co-segregation interaction coefficient (kJ/mol) relating the
    change in segregation free energy of one solute to the interfacial coverage
    of a partner solute; in the Guttmann-type form a negative value denotes
    attractive co-segregation. -/
structure CosegregationInteraction where
  segregating   : FeAlloyElement
  partner       : FeAlloyElement
  interface     : String
  alphaKJPerMol : Rat
  model         : String
  method        : String
  source        : String

/-- an interfacial excess (atoms/nm^2) reported as the span of values over a set
    of conditions, together with the span of matrix contents those conditions had. -/
structure InterfacialExcessSpan where
  species                 : FeAlloyElement
  interface               : String
  lowerAtomsPerNm2        : Rat
  upperAtomsPerNm2        : Rat
  matrixContentLowerAtPct : Rat
  matrixContentUpperAtPct : Rat
  spannedOver             : String
  nominalContent          : String
  method                  : String
  source                  : String

/-- a qualitative thickness class of an interfacial enrichment layer. -/
inductive InterfacialLayerThickness where
  | approximatelyOneMonolayer
  | severalMonolayers
  | diffuseGradient
  deriving DecidableEq, Repr

/-- the observed thickness of a solute-enriched layer at an interface, with the
    approximate distance (nm) over which the enrichment is confined. -/
structure InterfacialEnrichmentLayer where
  species             : FeAlloyElement
  interface           : String
  thickness           : InterfacialLayerThickness
  enrichmentExtentNm  : Rat
  extentIsApproximate : Bool
  holdsFor            : String
  method              : String
  source              : String

/-- Warren-Cowley-type correlations between Ni and Mn-Si occupations in the first
    and second neighbour shells of a bcc solute population, as mean and standard
    deviation over independent simulations. Negative values favour unlike bonds,
    positive values favour like bonds. -/
structure NeighborShellCorrelation where
  solutesPresent    : List FeAlloyElement
  totalNiAtPct      : Rat
  mnAtPct           : Rat
  siAtPct           : Rat
  particleRadiusNm  : Rat
  firstShellMean    : Rat
  firstShellSd      : Rat
  secondShellMean   : Rat
  secondShellSd     : Rat
  population        : String
  method            : String
  source            : String

/-- the local B2-like correlation index S_B2 = (rho_second - rho_first)/2 built
    from first- and second-shell correlations; zero for random occupation and one
    for an equiatomic ideal B2 domain. -/
def b2CorrelationIndex (rhoFirst rhoSecond : Rat) : Rat :=
  (rhoSecond - rhoFirst) / 2

/-- the spread of an order index over random reassignments of the same species
    to the same sites: the largest absolute mean and the range of standard deviations. -/
structure RandomReferenceSpread where
  index        : String
  totalNiAtPct : Rat
  maxAbsMean   : Rat
  sdLower      : Rat
  sdUpper      : Rat
  method       : String
  source       : String

/-- the direction in which one quantity changes as another increases. -/
inductive TrendDirection where
  | increasing
  | decreasing
  | nonmonotonic
  deriving DecidableEq, Repr

/-- a reported qualitative trend: how a response quantity changes as a driver
    quantity increases, under stated conditions. -/
structure TrendObservation where
  response   : String
  driver     : String
  direction  : TrendDirection
  conditions : String
  method     : String
  source     : String

/-- clean coherent Fe/CRP gamma_path span over the growth path. -/
def R2b0d641775018c42 : Record InterfaceCoefficientSpan :=
  { value :=
      { interface := "bcc Fe matrix / coherent Cu-rich precipitate (bcc Cu endmember reference), no other solutes"
        quantity := "gamma_path, local slope of excess internal energy against equivalent-sphere area along the growth path, averaged over orientations in the rigid lattice approximation"
        minJPerM2 := 0.50
        maxJPerM2 := 0.52
        temperatureK := 573
        radiusMinNm := some 0.66
        radiusMaxNm := some 1.41
        method := "canonical Metropolis Monte Carlo growth of one curved precipitate with a DFT-trained cluster expansion on a rigid bcc lattice, capillarity fit of excess internal energy"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- Fe/MNSP gamma_path span over the growth path. -/
def Rb943e9bef61b46cd : Record InterfaceCoefficientSpan :=
  { value :=
      { interface := "bcc Fe matrix / ordered Mn-Ni-Si-rich precipitate (bcc mapping of the G-phase with structural vacancies)"
        quantity := "gamma_path, local slope of excess internal energy against equivalent-sphere area along the growth path, averaged over orientations in the rigid lattice approximation"
        minJPerM2 := 0.52
        maxJPerM2 := 0.62
        temperatureK := 0
        radiusMinNm := some 0.712
        radiusMaxNm := some 2.082
        method := "growth of one ordered precipitate with a DFT-trained cluster expansion on a rigid bcc lattice, ordered reference state, capillarity fit of excess internal energy"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- coherent bcc Cu/MNSP gamma_path span over the growth path. -/
def R577ce21b7bf948c8 : Record InterfaceCoefficientSpan :=
  { value :=
      { interface := "coherent bcc Cu / ordered Mn-Ni-Si-rich precipitate (bcc mapping of the G-phase with structural vacancies), representing the CRP/MNSP boundary"
        quantity := "gamma_path, local slope of excess internal energy against equivalent-sphere area along the growth path, averaged over orientations in the rigid lattice approximation"
        minJPerM2 := 0.30
        maxJPerM2 := 0.36
        temperatureK := 0
        radiusMinNm := none
        radiusMaxNm := none
        method := "growth of one ordered precipitate with a DFT-trained cluster expansion on a rigid bcc lattice, ordered reference state, capillarity fit of excess internal energy"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- Ni Gibbs adsorption endpoint at the Fe/CRP interface. -/
def R4c05146e61671760 : Record GibbsAdsorptionEndpoint :=
  { value :=
      { species := FeAlloyElement.Ni
        interface := "bcc Fe matrix / Cu-rich precipitate"
        excessAtomsPerNm2 := 10.72
        deltaGammaJPerM2 := -0.150
        particleRadiusNm := 1.0
        matrixContentAtPct := 1
        otherSolutesPresent := []
        temperatureK := some 573
        dividingSurface := "Gibbs dividing surface with zero Cu excess"
        method := "Gibbs adsorption integral of the interfacial excess over the Fe-Ni diffusion potential from homogeneous semigrand-canonical Monte Carlo, relative to the endpoint with near-zero matrix Ni; excess from a canonical alloying scan with one solute varied"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- Mn Gibbs adsorption endpoint at the Fe/CRP interface, Mn alone. -/
def R6f8425ea0979a7e9 : Record GibbsAdsorptionEndpoint :=
  { value :=
      { species := FeAlloyElement.Mn
        interface := "bcc Fe matrix / Cu-rich precipitate"
        excessAtomsPerNm2 := 0.58
        deltaGammaJPerM2 := -0.004
        particleRadiusNm := 1.0
        matrixContentAtPct := 1
        otherSolutesPresent := []
        temperatureK := none
        dividingSurface := "Gibbs dividing surface with zero Cu excess"
        method := "Gibbs adsorption integral along the Mn diffusion-potential path relative to near-zero matrix Mn; excess from a canonical alloying scan with one solute varied"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- Si Gibbs adsorption endpoint at the Fe/CRP interface, Si alone. -/
def Ra8d9b4f0a28c2761 : Record GibbsAdsorptionEndpoint :=
  { value :=
      { species := FeAlloyElement.Si
        interface := "bcc Fe matrix / Cu-rich precipitate"
        excessAtomsPerNm2 := -0.21
        deltaGammaJPerM2 := 0.002
        particleRadiusNm := 1.0
        matrixContentAtPct := 1
        otherSolutesPresent := []
        temperatureK := none
        dividingSurface := "Gibbs dividing surface with zero Cu excess"
        method := "Gibbs adsorption integral along the Si diffusion-potential path relative to near-zero matrix Si; excess from a canonical alloying scan with one solute varied"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- slope of the Mn interfacial excess against the Ni interfacial excess. -/
def R6dc79f24ae721dcf : Record ExcessResponseSlope :=
  { value :=
      { resident := FeAlloyElement.Mn
        driver := FeAlloyElement.Ni
        interface := "bcc Fe matrix / Cu-rich precipitate"
        slope := 0.061
        reference := "the corresponding state without Ni for the same chemistry; the Mn excess starts from a positive baseline"
        method := "binary co-segregation growth calculations, cluster-expansion lattice Monte Carlo"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- slope of the Si interfacial excess against the Ni interfacial excess. -/
def R64923e275e44772f : Record ExcessResponseSlope :=
  { value :=
      { resident := FeAlloyElement.Si
        driver := FeAlloyElement.Ni
        interface := "bcc Fe matrix / Cu-rich precipitate"
        slope := 0.128
        reference := "the corresponding state without Ni for the same chemistry; the Si excess changes from depletion to enrichment as Ni excess rises"
        method := "binary co-segregation growth calculations, cluster-expansion lattice Monte Carlo"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- effective interaction coefficient for Mn segregation with Ni. -/
def Rcc3d58409a819dd9 : Record CosegregationInteraction :=
  { value :=
      { segregating := FeAlloyElement.Mn
        partner := FeAlloyElement.Ni
        interface := "bcc Fe matrix / Cu-rich precipitate"
        alphaKJPerMol := -7.1
        model := "change in segregation free energy relative to the one-solute reference, linear in the partner's interfacial coverage"
        method := "binary co-segregation calculations, cluster-expansion lattice Monte Carlo"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- effective interaction coefficient for Ni segregation with Si. -/
def R0a2237ef46e1833d : Record CosegregationInteraction :=
  { value :=
      { segregating := FeAlloyElement.Ni
        partner := FeAlloyElement.Si
        interface := "bcc Fe matrix / Cu-rich precipitate"
        alphaKJPerMol := -30.8
        model := "change in segregation free energy relative to the one-solute reference, linear in the partner's interfacial coverage"
        method := "binary co-segregation calculations, cluster-expansion lattice Monte Carlo"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- span of Ni interfacial excess at the highest nominal Ni over the fixed-Cu-count sizes. -/
def R9620ef684795ab3c : Record InterfacialExcessSpan :=
  { value :=
      { species := FeAlloyElement.Ni
        interface := "bcc Fe matrix / Cu-rich precipitate"
        lowerAtomsPerNm2 := 7.4
        upperAtomsPerNm2 := 9.6
        matrixContentLowerAtPct := 0.35
        matrixContentUpperAtPct := 0.79
        spannedOver := "the five particle sizes of the fixed Cu count calculations"
        nominalContent := "highest nominal Ni content of the series"
        method := "canonical lattice Monte Carlo with fixed Cu counts, cluster expansion; excess with zero-Cu-excess dividing surface"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- width class and extent of the Ni-enriched layer at the Fe/CRP boundary. -/
def R6866be761f9f3b3f : Record InterfacialEnrichmentLayer :=
  { value :=
      { species := FeAlloyElement.Ni
        interface := "bcc Fe matrix / Cu-rich precipitate"
        thickness := InterfacialLayerThickness.approximatelyOneMonolayer
        enrichmentExtentNm := 0.3
        extentIsApproximate := true
        holdsFor := "the nominal Ni contents sampled; peak height rises with nominal Ni and with decreasing particle size"
        method := "radial Ni concentration profiles from cluster-expansion lattice Monte Carlo"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- first- and second-shell Ni versus Mn-Si correlations in the attached shell, Mn-Ni-Si condition. -/
def Rb3bb90781057f533 : Record NeighborShellCorrelation :=
  { value :=
      { solutesPresent := [FeAlloyElement.Mn, FeAlloyElement.Ni, FeAlloyElement.Si]
        totalNiAtPct := 1
        mnAtPct := 1
        siAtPct := 1
        particleRadiusNm := 1.0
        firstShellMean := -0.49
        firstShellSd := 0.02
        secondShellMean := 0.53
        secondShellSd := 0.03
        population := "solute components attached to the strict Cu core; mean and standard deviation over the ten simulation averages, each averaged over sampled configurations"
        method := "canonical lattice Monte Carlo with a single Cu precipitate, cluster expansion; Warren-Cowley-type shell correlation"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- spread of S_B2 over random reassignments of species on the attached sites. -/
def R9dca5040ba524b3f : Record RandomReferenceSpread :=
  { value :=
      { index := "S_B2 for the Mn-Ni, Ni-Si and Mn-Ni-Si systems"
        totalNiAtPct := 1
        maxAbsMean := 0.012
        sdLower := 0.05
        sdUpper := 0.06
        method := "random reassignment of species among the same attached sites with species counts fixed, over all sampled configurations"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- trend of the Fe/CRP gamma_path with Ni interfacial excess. -/
def R741bf32a8ff3d07e : Record TrendObservation :=
  { value :=
      { response := "Fe/CRP gamma_path"
        driver := "Ni interfacial excess"
        direction := TrendDirection.decreasing
        conditions := "all chemistries containing Ni: Ni alone and Ni with Mn, Si or both; growth calculations with fixed Cu counts"
        method := "cluster-expansion lattice Monte Carlo"
        source := "this paper" },
    intake := arXiv_2611_19060_intake }

/-- Claim 1: The three coefficients based on excess internal energy follow gamma_Cu/MNSP < gamma_Fe/CRP <~ gamma_Fe/MNSP and give a positive work of adhesion and a negative spreading parameter, consistent with favorable Mn-Ni-Si attachment to a CRP and partial coverage.

    Stated over the reported spans: every Cu/MNSP value is below every Fe/CRP
    value, every Fe/CRP value is at most every Fe/MNSP value, and over all value
    combinations the paper's work of adhesion is positive and its spreading
    parameter negative; the paper's own criterion (W_adh > 0 and S_P < 0) is what
    it calls consistent with attachment and partial coverage. -/
theorem arXiv_2611_19060_claim_1 :
    R577ce21b7bf948c8.value.maxJPerM2 < R2b0d641775018c42.value.minJPerM2 ∧
    R2b0d641775018c42.value.maxJPerM2 ≤ Rb943e9bef61b46cd.value.minJPerM2 ∧
    0 < workOfAdhesionLowest R2b0d641775018c42.value Rb943e9bef61b46cd.value R577ce21b7bf948c8.value ∧
    spreadingParameterHighest R2b0d641775018c42.value Rb943e9bef61b46cd.value R577ce21b7bf948c8.value < 0 := by
  decide +kernel

/-- Claim 2: Only Ni segregates to the Fe/CRP boundary.

    Negation proved: Mn, a solute other than Ni, has a positive interfacial
    excess (the paper's measure of segregation) at the Fe/CRP boundary when
    simulated on its own, so not only Ni segregates. -/
theorem arXiv_2611_19060_claim_2 :
    R6f8425ea0979a7e9.value.species ≠ FeAlloyElement.Ni ∧
    R6f8425ea0979a7e9.value.otherSolutesPresent = [] ∧
    0 < R6f8425ea0979a7e9.value.excessAtomsPerNm2 := by
  decide +kernel

/-- Claim 3: Mn and Si segregate weakly on their own but become more enriched when Ni is present and co-segregate with Ni at the boundary.

    Negation proved: on its own Si has a negative interfacial excess (it is
    depleted), so "Si segregates on its own" fails; the negated statement drops
    "weakly", which makes the negation stronger. The other parts (positive
    excess slopes against Ni excess, attractive interaction coefficients) hold. -/
theorem arXiv_2611_19060_claim_3 :
    ¬ (0 < R6f8425ea0979a7e9.value.excessAtomsPerNm2 ∧
       0 < Ra8d9b4f0a28c2761.value.excessAtomsPerNm2 ∧
       0 < R6dc79f24ae721dcf.value.slope ∧
       0 < R64923e275e44772f.value.slope ∧
       Rcc3d58409a819dd9.value.alphaKJPerMol < 0 ∧
       R0a2237ef46e1833d.value.alphaKJPerMol < 0) := by
  decide +kernel

/-- Claim 4: Ni forms an interfacial layer about one monolayer thick with an excess of 7.4-9.6 atoms/nm^2, develops B2-like local order and shows an energy reduction that increases with Ni coverage.

    B2-like order is tested by the paper's criterion: a reversal between shells
    (unlike pairs favoured at the first shell, like pairs at the second) and S_B2
    above the random reference, shown for the Mn-Ni-Si attached shell. The energy
    reduction increasing with coverage is the reported decrease of gamma_path
    as the Ni excess increases. -/
theorem arXiv_2611_19060_claim_4 :
    R6866be761f9f3b3f.value.species = FeAlloyElement.Ni ∧
    R6866be761f9f3b3f.value.thickness = InterfacialLayerThickness.approximatelyOneMonolayer ∧
    R9620ef684795ab3c.value.species = FeAlloyElement.Ni ∧
    R9620ef684795ab3c.value.lowerAtomsPerNm2 = 7.4 ∧
    R9620ef684795ab3c.value.upperAtomsPerNm2 = 9.6 ∧
    Rb3bb90781057f533.value.firstShellMean < 0 ∧
    0 < Rb3bb90781057f533.value.secondShellMean ∧
    R9dca5040ba524b3f.value.maxAbsMean <
      b2CorrelationIndex Rb3bb90781057f533.value.firstShellMean Rb3bb90781057f533.value.secondShellMean ∧
    R741bf32a8ff3d07e.value.direction = TrendDirection.decreasing := by
  decide +kernel

/-- Claim 5: At 1 at.% matrix Ni, a Gibbs adsorption analysis gives a Fe/CRP free-energy reduction of about 0.15 J/m^2. -/
theorem arXiv_2611_19060_claim_5 :
    R4c05146e61671760.value.species = FeAlloyElement.Ni ∧
    R4c05146e61671760.value.matrixContentAtPct = 1 ∧
    -R4c05146e61671760.value.deltaGammaJPerM2 = 0.15 := by
  decide +kernel

end Organum

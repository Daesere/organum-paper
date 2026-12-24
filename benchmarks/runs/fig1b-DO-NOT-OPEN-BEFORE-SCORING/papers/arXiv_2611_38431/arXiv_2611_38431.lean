import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_38431_intake : Intake :=
  { source := "sha256:551fc21649e80189b3c0fcef4ee8233c092c0cb9dbb56c6a4d6cbef766ca94cb", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+677d2e11455a", submitter := "organum-reader" }

/-- the sign of a feature of an x-ray magnetic circular dichroism (XMCD) spectrum, as plotted by the authors. -/
inductive XmcdFeatureSign where
  /-- plotted above zero -/
  | positive
  /-- plotted below zero -/
  | negative
  deriving DecidableEq, Repr

/-- the opposite XMCD sign. -/
def XmcdFeatureSign.flip : XmcdFeatureSign → XmcdFeatureSign
  | .positive => .negative
  | .negative => .positive

/-- the two Fe cation sites of the garnet structure: tetrahedrally (Td) and octahedrally (Oh) coordinated. -/
inductive GarnetFeSite where
  /-- tetrahedrally coordinated (Td) site -/
  | tetrahedral
  /-- octahedrally coordinated (Oh) site -/
  | octahedral
  deriving DecidableEq, Repr

/-- the other of the two garnet Fe sites. -/
def GarnetFeSite.other : GarnetFeSite → GarnetFeSite
  | .tetrahedral => .octahedral
  | .octahedral => .tetrahedral

/-- how the authors rank the intensity of a spectral peak among the peaks they list. -/
inductive PeakProminence where
  /-- named the most intense or the strongest -/
  | mostIntense
  /-- named strong, but not the most intense -/
  | strong
  /-- named weaker than the others -/
  | weaker
  /-- no ranking stated -/
  | notStated
  deriving DecidableEq, Repr

/-- one peak of an XMCD spectrum: photon energy, sign, intensity ranking and the Fe site the authors assign it to (`none` when the passage assigns none). -/
structure XmcdPeak where
  /-- photon energy of the peak, eV -/
  energy_eV : Rat
  /-- sign of the dichroism at the peak -/
  sign : XmcdFeatureSign
  /-- intensity ranking given by the authors -/
  prominence : PeakProminence
  /-- Fe site the authors assign the peak to, if any -/
  site : Option GarnetFeSite

/-- the peaks of an XMCD spectrum over one absorption edge of one sample, with how it was measured. -/
structure XmcdPeakSet where
  /-- the sample measured -/
  sample : String
  /-- the absorption edge -/
  edge : String
  /-- how the spectrum was measured -/
  method : String
  /-- applied magnetic field, tesla -/
  field_T : Rat
  /-- the peaks the authors list -/
  peaks : List XmcdPeak

/-- whether two spectra show the same or reversed dichroism signs. -/
inductive SignRelation where
  /-- same signs -/
  | same
  /-- reversed signs -/
  | reversed
  deriving DecidableEq, Repr

/-- a stated comparison of the signs of the site-assigned XMCD peaks of a sample with those of a reference sample. -/
structure SiteSignComparison where
  /-- the sample -/
  sample : String
  /-- the reference sample -/
  reference : String
  /-- the sites whose peaks are compared -/
  sites : List GarnetFeSite
  /-- the stated relation of signs -/
  relation : SignRelation

/-- orientation of a sublattice moment relative to the applied field. -/
inductive FieldAlignment where
  /-- parallel to the applied field -/
  | parallel
  /-- antiparallel to the applied field -/
  | antiparallel
  deriving DecidableEq, Repr

/-- a stated orientation of an Fe sublattice moment relative to the applied field, with the XMCD peak that represents it when stated, and whether the authors call it the dominant species. -/
structure SublatticeAlignment where
  /-- the sample -/
  sample : String
  /-- the Fe site -/
  site : GarnetFeSite
  /-- its stated alignment -/
  alignment : FieldAlignment
  /-- sign of the peak said to represent it, if stated -/
  peakSign : Option XmcdFeatureSign
  /-- energy of that peak, eV, if stated -/
  peakEnergy_eV : Option Rat
  /-- whether the passage calls this sublattice the dominant species -/
  namedDominant : Bool

/-- how a stated tolerance on a percentage share is read. -/
inductive ToleranceReading where
  /-- the tolerance is in percentage points of the share -/
  | percentagePoints
  /-- the tolerance is a percent of each fitted share -/
  | relativePercent
  deriving DecidableEq, Repr

/-- relative Fe3+ site occupations (percent) from fitting a multiplet calculation to a measured spectrum, with the stated tolerance and how it is read. -/
structure SiteOccupationFit where
  /-- the sample -/
  sample : String
  /-- how the shares were obtained -/
  method : String
  /-- Td share, percent -/
  tetrahedralShare : Rat
  /-- Oh share, percent -/
  octahedralShare : Rat
  /-- stated tolerance on each share -/
  tolerance : Rat
  /-- how the tolerance is read -/
  reading : ToleranceReading

/-- half-width of the tolerance interval around a fitted share `v`. -/
def SiteOccupationFit.halfWidth (f : SiteOccupationFit) (v : Rat) : Rat :=
  match f.reading with
  | .percentagePoints => f.tolerance
  | .relativePercent => v * f.tolerance / 100

/-- whether a fitted share's tolerance interval contains an expected share. -/
def SiteOccupationFit.admits (f : SiteOccupationFit) (fitted expected : Rat) : Bool :=
  decide (fitted - f.halfWidth fitted ≤ expected) && decide (expected ≤ fitted + f.halfWidth fitted)

/-- a Td:Oh ratio of Fe sites, with what it is for and its basis. -/
structure SiteRatio where
  /-- the material -/
  material : String
  /-- Td part of the ratio -/
  tetrahedral : Rat
  /-- Oh part of the ratio -/
  octahedral : Rat
  /-- the basis of the ratio -/
  basis : String

/-- the share of a site in a ratio, in percent. -/
def SiteRatio.percent (r : SiteRatio) (s : GarnetFeSite) : Rat :=
  match s with
  | .tetrahedral => 100 * r.tetrahedral / (r.tetrahedral + r.octahedral)
  | .octahedral => 100 * r.octahedral / (r.tetrahedral + r.octahedral)

/-- a stated relation between two magnitudes. -/
inductive MagnitudeRelation where
  /-- an order of magnitude smaller -/
  | orderOfMagnitudeSmaller
  /-- similar -/
  | similar
  /-- larger -/
  | larger
  deriving DecidableEq, Repr

/-- a stated comparison of a quantity between a sample and a reference sample. -/
structure MagnitudeComparison where
  /-- the sample -/
  subject : String
  /-- the reference sample -/
  reference : String
  /-- the compared quantity -/
  quantity : String
  /-- the stated relation -/
  relation : MagnitudeRelation
  /-- further remarks in the same sentence -/
  note : String

/-- the stated effect of an annealing step on a measured quantity. -/
inductive AnnealEffect where
  /-- essentially unchanged -/
  | essentiallyUnchanged
  /-- changed -/
  | changed
  deriving DecidableEq, Repr

/-- the effect stated for one annealing temperature. -/
structure AnnealOutcome where
  /-- annealing temperature, degrees Celsius -/
  annealTemperature_C : Rat
  /-- stated effect -/
  effect : AnnealEffect

/-- a stated comparison of a measured quantity across an annealing series, relative to a reference state. -/
structure AnnealSeriesComparison where
  /-- the samples -/
  sample : String
  /-- the reference state -/
  reference : String
  /-- the compared quantity -/
  quantity : String
  /-- how the anneals were done -/
  annealing : String
  /-- stated effect per temperature -/
  outcomes : List AnnealOutcome
  /-- stated size of the quantity across the series -/
  magnitude : String

/-- the stated effect at annealing temperature `t`, if listed. -/
def AnnealSeriesComparison.effectAt (a : AnnealSeriesComparison) (t : Rat) : Option AnnealEffect :=
  (a.outcomes.find? (fun o => decide (o.annealTemperature_C = t))).map (fun o => o.effect)

/-- structural state of films across an annealing series from x-ray diffraction: amorphous at or below a temperature, film Bragg reflection at listed temperatures. -/
structure XrdPhaseSeries where
  /-- the samples -/
  sample : String
  /-- the method -/
  method : String
  /-- films annealed at or below this temperature (C) remained amorphous -/
  amorphousAtOrBelow_C : Rat
  /-- annealing temperatures (C) at which an epitaxial film reflection is seen -/
  epitaxialReflectionAt_C : List Rat

/-- direction of a stated intensity change. -/
inductive IntensityChange where
  /-- enhanced -/
  | enhanced
  /-- reduced -/
  | reduced
  /-- unchanged -/
  | unchanged
  deriving DecidableEq, Repr

/-- a stated change of dichroism in an energy region on cooling. -/
structure CoolingDichroismChange where
  /-- the sample -/
  sample : String
  /-- the absorption edge -/
  edge : String
  /-- lower end of the region, eV -/
  regionLow_eV : Rat
  /-- upper end of the region, eV -/
  regionHigh_eV : Rat
  /-- temperature cooled to, K -/
  cooledTo_K : Rat
  /-- direction of the intensity change -/
  change : IntensityChange
  /-- whether the change is called non-linear -/
  nonLinear : Bool
  /-- whether the region broadens -/
  broadens : Bool
  /-- whether a further spectral feature starts to be resolved -/
  newFeatureResolves : Bool
  /-- the authors' adjective for the size of the change -/
  magnitudeWord : String

/-- a stated response of spectral peaks to temperature. -/
inductive TemperatureResponse where
  /-- relatively insensitive to temperature -/
  | relativelyInsensitive
  /-- strongly dependent on temperature -/
  | stronglyDependent
  deriving DecidableEq, Repr

/-- the stated temperature response of the XMCD peaks of given Fe sites. -/
structure SiteTemperatureResponse where
  /-- the sample -/
  sample : String
  /-- the sites -/
  sites : List GarnetFeSite
  /-- stated response -/
  response : TemperatureResponse

/-- a feature of a difference spectrum XMCD(low T) minus XMCD(high T). -/
structure DifferenceSpectrumFeature where
  /-- the sample -/
  sample : String
  /-- the lower temperature, K -/
  lowTemperature_K : Rat
  /-- the higher temperature, K -/
  highTemperature_K : Rat
  /-- the edge -/
  edge : String
  /-- feature energy, eV -/
  energy_eV : Rat
  /-- whether the energy is given as approximate -/
  approximate : Bool
  /-- feature sign -/
  sign : XmcdFeatureSign

/-- a stated amount of spectral weight at a position. -/
inductive SpectralWeight where
  /-- negligible -/
  | negligible
  /-- significant -/
  | significant
  deriving DecidableEq, Repr

/-- how the L3 weight of a difference spectrum is distributed, as stated. -/
structure DifferenceWeightDistribution where
  /-- the sample -/
  sample : String
  /-- whether the L3 weight is concentrated almost entirely in a single low-energy feature -/
  concentratedInSingleLowEnergyFeature : Bool
  /-- Td Fe3+ peak position, eV -/
  tetrahedralFe3PeakPosition_eV : Rat
  /-- weight at the Td Fe3+ peak position -/
  weightAtTetrahedralPeak : SpectralWeight
  /-- Oh Fe3+ peak position, eV -/
  octahedralFe3PeakPosition_eV : Rat
  /-- weight at the Oh Fe3+ peak position -/
  weightAtOctahedralPeak : SpectralWeight

/-- an energy range taken from cited work. -/
structure CitedEnergyRange where
  /-- the quantity -/
  quantity : String
  /-- lower end, eV -/
  low_eV : Rat
  /-- upper end, eV -/
  high_eV : Rat
  /-- whether given as approximate -/
  approximate : Bool
  /-- where it comes from -/
  source : String

/-- Fe valence of a calculated ion. -/
inductive FeValence where
  /-- Fe2+ -/
  | fe2
  /-- Fe3+ -/
  | fe3
  deriving DecidableEq, Repr

/-- point symmetry used in a crystal-field multiplet calculation. -/
inductive CrystalFieldSymmetry where
  /-- tetragonal (C4) symmetry -/
  | tetragonalC4
  /-- cubic octahedral -/
  | octahedral
  /-- cubic tetrahedral -/
  | tetrahedral
  deriving DecidableEq, Repr

/-- the lowest one-electron 3d orbital of the minority-spin electron in a calculation. -/
inductive LowestOneElectronOrbital where
  /-- d z-squared -/
  | dz2
  /-- the (dxz, dyz) doublet -/
  | dxzDyz
  /-- dxy -/
  | dxy
  /-- cubic t2g -/
  | t2gCubic
  deriving DecidableEq, Repr

/-- a lineshape feature of an XMCD or difference-XMCD spectrum over the Fe L edges. -/
inductive DichroismLineshapeFeature where
  /-- a single dominant negative L3 peak -/
  | singleDominantNegativeL3Peak
  /-- a weak negative feature on the low-energy side of that peak -/
  | weakNegativeLowEnergySideFeature
  /-- a strong positive L2 contribution -/
  | strongPositiveL2Contribution
  deriving DecidableEq, Repr

/-- an atomic multiplet calculation of Fe L-edge XMCD: ion, symmetry, crystal-field parameters, settings and the results stated. -/
structure MultipletCalculation where
  /-- calculated ion -/
  ion : FeValence
  /-- code used -/
  code : String
  /-- point symmetry -/
  symmetry : CrystalFieldSymmetry
  /-- cubic crystal field 10Dq, eV -/
  tenDq_eV : Rat
  /-- tetragonal parameter Ds, eV -/
  ds_eV : Rat
  /-- tetragonal parameter Dt, eV -/
  dt_eV : Rat
  /-- lowest orbital of the minority-spin electron -/
  lowestOrbital : LowestOneElectronOrbital
  /-- other settings -/
  settings : String
  /-- integrated |L2/L3| ratio -/
  absL2L3 : Rat
  /-- lineshape features of the calculated spectrum stated by the authors -/
  features : List DichroismLineshapeFeature
  /-- stated bound on the distance of the calculated L3 peak from the experimental feature, eV (approximate) -/
  l3PeakOffsetWithin_eV : Rat

/-- the measured lineshape of a difference XMCD spectrum: its integrated |L2/L3| ratio and principal features as stated. -/
structure DifferenceLineshape where
  /-- the sample -/
  sample : String
  /-- the difference taken -/
  difference : String
  /-- integrated |L2/L3| ratio -/
  absL2L3 : Rat
  /-- whether given as approximate -/
  approximate : Bool
  /-- principal features stated -/
  principalFeatures : List DichroismLineshapeFeature

/-- the kind of a stated upper bound. -/
inductive BoundKind where
  /-- much less than -/
  | muchLessThan
  /-- less than -/
  | lessThan
  deriving DecidableEq, Repr

/-- a stated upper bound on a fraction, in percent. -/
structure FractionBound where
  /-- the bounded quantity -/
  quantity : String
  /-- the sample -/
  sample : String
  /-- how the bound was obtained -/
  method : String
  /-- the kind of bound -/
  kind : BoundKind
  /-- the bound, percent -/
  bound_percent : Rat

/-- an observation of an Fe K pre-edge XANES feature: whether spectral features occur below an energy, and the fitted centroid. -/
structure PreEdgeObservation where
  /-- the samples -/
  sample : String
  /-- the method -/
  method : String
  /-- whether spectral features are present below the threshold energy -/
  featuresBelowThresholdPresent : Bool
  /-- threshold energy, eV -/
  threshold_eV : Rat
  /-- fitted energy centroid, eV -/
  centroid_eV : Rat
  /-- uncertainty of the centroid, eV -/
  centroidUncertainty_eV : Rat

/-- a XANES reference spectrum from cited work with its Fe3+/total Fe ratio and a stated property. -/
structure CitedXanesReference where
  /-- where it comes from -/
  source : String
  /-- its Fe3+/total Fe ratio -/
  fe3Ratio : Rat
  /-- whether it skews towards lower x-ray energies -/
  skewTowardLowerEnergy : Bool
  /-- energy the skew is measured from, eV -/
  skewFrom_eV : Rat
  /-- the authors' adjective for the skew -/
  skewWord : String

/-- the probing depth of a measurement technique on these films. -/
structure ProbingDepth where
  /-- the technique -/
  technique : String
  /-- the depth, nm -/
  depth_nm : Rat
  /-- whether given as approximate -/
  approximate : Bool
  /-- whether it averages over the whole film thickness -/
  wholeFilm : Bool

/-- a reduced magnetisation computed from the Brillouin function for given spin, g-factor, field and temperature. -/
structure BrillouinPolarisation where
  /-- the system modelled -/
  system : String
  /-- spin quantum number -/
  spin : Rat
  /-- g-factor -/
  gFactor : Rat
  /-- whether the g-factor is approximate -/
  gApproximate : Bool
  /-- field, tesla -/
  field_T : Rat
  /-- temperature, K -/
  temperature_K : Rat
  /-- reduced magnetisation M over M_sat -/
  reducedMagnetisation : Rat
  /-- whether given as approximate -/
  approximate : Bool

/-- the sign of the first listed peak assigned to site `s` that is not ranked `weaker` (the site's main peak), if any. -/
def mainPeakSign (ps : List XmcdPeak) (s : GarnetFeSite) : Option XmcdFeatureSign :=
  (ps.find? (fun p => p.site == some s && p.prominence != PeakProminence.weaker)).map (fun p => p.sign)

/-- the site sign implied by a sign comparison with a reference: reversed or kept for the compared sites, unknown otherwise. -/
def comparedSiteSign (c : SiteSignComparison) (refSign : GarnetFeSite → Option XmcdFeatureSign)
    (s : GarnetFeSite) : Option XmcdFeatureSign :=
  if c.sites.contains s then
    match c.relation with
    | .same => refSign s
    | .reversed => (refSign s).map XmcdFeatureSign.flip
  else none

/-- site `s` dominates the net moment of a two-site Fe network by the sign criterion the paper uses: its main XMCD peak has the sign `par` tied to alignment parallel to the field, and the other site's main peak has the opposite sign (antiparallel). It reads only peak signs, not magnetometry. -/
def dominatesBySign (signOf : GarnetFeSite → Option XmcdFeatureSign) (par : XmcdFeatureSign)
    (s : GarnetFeSite) : Bool :=
  signOf s == some par && signOf s.other == some par.flip

/-- whether two peak lists have a peak at the same energy with opposite signs. -/
def sharesEnergyWithOppositeSign (a b : List XmcdPeak) : Bool :=
  a.any (fun p => b.any (fun q => decide (p.energy_eV = q.energy_eV) && p.sign != q.sign))

/-- every anneal that changed the quantity is one at which the film shows an epitaxial reflection, and every anneal leaving it unchanged is at or below the amorphous limit. -/
def changesOnlyOnRecrystallisation (a : AnnealSeriesComparison) (x : XrdPhaseSeries) : Bool :=
  a.outcomes.all (fun o =>
    match o.effect with
    | AnnealEffect.changed => x.epitaxialReflectionAt_C.contains o.annealTemperature_C
    | AnnealEffect.essentiallyUnchanged => decide (o.annealTemperature_C ≤ x.amorphousAtOrBelow_C))

/-- the paper's condition for a strong axial elongation that places d z-squared lowest: Ds + 10 Dt > 10Dq. -/
def strongAxialElongation (ds dt tenDq : Rat) : Bool :=
  decide (tenDq < ds + 10 * dt)

/-- Fe L3 XMCD peaks of the crystalline YIG/YAG control film (this paper). -/
def R76f326c57a3299bb : Record XmcdPeakSet :=
  { value :=
      { sample := "crystalline YIG/YAG control film: YIG grown amorphous by pulsed laser deposition on YAG, then annealed at 650 C to achieve long range crystalline order",
        edge := "Fe L3 edge",
        method := "XMCD in total electron yield at normal incidence, field collinear with the x-ray helicity vector; the passage gives no sample temperature",
        field_T := 5,
        peaks := [
          { energy_eV := 708.8, sign := XmcdFeatureSign.negative, prominence := PeakProminence.mostIntense, site := some GarnetFeSite.tetrahedral },
          { energy_eV := 709.5, sign := XmcdFeatureSign.positive, prominence := PeakProminence.strong, site := some GarnetFeSite.octahedral },
          { energy_eV := 707.6, sign := XmcdFeatureSign.positive, prominence := PeakProminence.weaker, site := some GarnetFeSite.octahedral } ] },
    intake := arXiv_2611_38431_intake }

/-- Fe L3 XMCD peaks of the as-deposited amorphous YIG/YAG film (this paper). -/
def R28a24134c674cb69 : Record XmcdPeakSet :=
  { value :=
      { sample := "as-deposited amorphous YIG (a-YIG) film on YAG",
        edge := "Fe L3 edge",
        method := "XMCD in total electron yield at normal incidence, field collinear with the x-ray helicity vector; the passage gives no sample temperature",
        field_T := 5,
        peaks := [
          { energy_eV := 708.4, sign := XmcdFeatureSign.positive, prominence := PeakProminence.notStated, site := none },
          { energy_eV := 707.8, sign := XmcdFeatureSign.negative, prominence := PeakProminence.notStated, site := none },
          { energy_eV := 709.5, sign := XmcdFeatureSign.negative, prominence := PeakProminence.mostIntense, site := none } ] },
    intake := arXiv_2611_38431_intake }

/-- the Oh and Td XMCD peaks of a-YIG have reversed sign compared with crystalline YIG (this paper). -/
def R133facc8103c816d : Record SiteSignComparison :=
  { value :=
      { sample := "as-deposited a-YIG/YAG film",
        reference := "crystalline YIG/YAG film",
        sites := [GarnetFeSite.octahedral, GarnetFeSite.tetrahedral],
        relation := SignRelation.reversed },
    intake := arXiv_2611_38431_intake }

/-- in crystalline YIG the Td Fe3+ sublattice is the dominant species aligned parallel to the field, represented by the negative peak at 708.8 eV (this paper). -/
def R43a168b1451b3dd0 : Record SublatticeAlignment :=
  { value :=
      { sample := "crystalline YIG/YAG film, Fe L3 XMCD from 300 to 10 K",
        site := GarnetFeSite.tetrahedral,
        alignment := FieldAlignment.parallel,
        peakSign := some XmcdFeatureSign.negative,
        peakEnergy_eV := some 708.8,
        namedDominant := true },
    intake := arXiv_2611_38431_intake }

/-- in a-YIG the alignment is inverted, with the Oh Fe3+ sublattice aligning parallel to the field (this paper). -/
def R3f92f3d36cb2f763 : Record SublatticeAlignment :=
  { value :=
      { sample := "a-YIG/YAG film of the Fe L3 XMCD temperature series; the passage does not say which anneal state",
        site := GarnetFeSite.octahedral,
        alignment := FieldAlignment.parallel,
        peakSign := none,
        peakEnergy_eV := none,
        namedDominant := false },
    intake := arXiv_2611_38431_intake }

/-- multiplet fit of the crystalline YIG/YAG L3 XMCD: Td:Oh = 62:38 with a 5% tolerance on each, reading the tolerance as percentage points (this paper). -/
def Rf9ced8c3b203cbda : Record SiteOccupationFit :=
  { value :=
      { sample := "crystalline YIG/YAG film",
        method := "CTM4XAS atomic multiplet calculations for Fe3+ Td and Oh sites (Slater parameter reduction 80%, 10Dq 1.6 eV for Oh and minus 0.6 eV for Td) compared with the measured Fe L3 XMCD; shares are relative occupations of Fe3+ Td and Fe3+ Oh in percent",
        tetrahedralShare := 62,
        octahedralShare := 38,
        tolerance := 5,
        reading := ToleranceReading.percentagePoints },
    intake := arXiv_2611_38431_intake }

/-- the same fit, reading the 5% tolerance as relative to each share (this paper). -/
def Rb5cb8e2f32dd9542 : Record SiteOccupationFit :=
  { value :=
      { sample := "crystalline YIG/YAG film",
        method := "CTM4XAS atomic multiplet calculations for Fe3+ Td and Oh sites (Slater parameter reduction 80%, 10Dq 1.6 eV for Oh and minus 0.6 eV for Td) compared with the measured Fe L3 XMCD; shares are relative occupations of Fe3+ Td and Fe3+ Oh in percent",
        tetrahedralShare := 62,
        octahedralShare := 38,
        tolerance := 5,
        reading := ToleranceReading.relativePercent },
    intake := arXiv_2611_38431_intake }

/-- the expected Td:Oh Fe3+ ratio in stoichiometric YIG, 3:2, as stated by the paper. -/
def R813d559bafb0dc74 : Record SiteRatio :=
  { value :=
      { material := "stoichiometric YIG, Fe3+ Td and Oh sites",
        tetrahedral := 3,
        octahedral := 2,
        basis := "stated by the authors as the expected ratio, without a citation" },
    intake := arXiv_2611_38431_intake }

/-- the a-YIG XMCD magnitude is an order of magnitude smaller than that of crystalline YIG (this paper). -/
def R3fb693593c517b54 : Record MagnitudeComparison :=
  { value :=
      { subject := "as-deposited a-YIG/YAG film",
        reference := "crystalline YIG/YAG film",
        quantity := "Fe L-edge XMCD magnitude in the applied field",
        relation := MagnitudeRelation.orderOfMagnitudeSmaller,
        note := "the same sentence says the a-YIG XMCD vanishes in zero applied field and ends with a citation to Yu2024" },
    intake := arXiv_2611_38431_intake }

/-- XMCD of a-YIG essentially unchanged by anneals at 200 C and 400 C, compared with the change on recrystallising at 650 C (this paper). -/
def R27cc6aefff8f941d : Record AnnealSeriesComparison :=
  { value :=
      { sample := "a-YIG films on YAG, as-deposited or ex-situ annealed",
        reference := "as-deposited a-YIG film; the change on recrystallising at 650 C is the scale of comparison",
        quantity := "Fe L-edge XMCD (called magnetism by the authors); the measurement temperature is given only in a figure caption",
        annealing := "ex-situ in atmospheric conditions for 3 hours, each film at one temperature",
        outcomes := [
          { annealTemperature_C := 200, effect := AnnealEffect.essentiallyUnchanged },
          { annealTemperature_C := 400, effect := AnnealEffect.essentiallyUnchanged },
          { annealTemperature_C := 650, effect := AnnealEffect.changed } ],
        magnitude := "similarly small in all cases" },
    intake := arXiv_2611_38431_intake }

/-- x-ray diffraction of the anneal series: amorphous at or below 550 C, epitaxial YIG reflection at 600 C and 650 C (this paper). -/
def R26a6d146a52d9c6a : Record XrdPhaseSeries :=
  { value :=
      { sample := "a-YIG films on YAG, ex-situ annealed at different temperatures",
        method := "theta-omega x-ray diffraction scans",
        amorphousAtOrBelow_C := 550,
        epitaxialReflectionAt_C := [600, 650] },
    intake := arXiv_2611_38431_intake }

/-- on cooling to 10 K the 706-708 eV region of the L3 edge is enhanced non-linearly and a further feature starts to be resolved (this paper). -/
def Rfe0662e8d57b76d1 : Record CoolingDichroismChange :=
  { value :=
      { sample := "a-YIG/YAG film of the temperature series; the passage does not say which anneal state",
        edge := "Fe L3 edge",
        regionLow_eV := 706,
        regionHigh_eV := 708,
        cooledTo_K := 10,
        change := IntensityChange.enhanced,
        nonLinear := true,
        broadens := true,
        newFeatureResolves := true,
        magnitudeWord := "massive" },
    intake := arXiv_2611_38431_intake }

/-- the Td and Oh Fe3+ peaks of a-YIG are relatively insensitive to temperature (this paper). -/
def Rfcbb6543331257f0 : Record SiteTemperatureResponse :=
  { value :=
      { sample := "a-YIG/YAG film of the temperature series",
        sites := [GarnetFeSite.tetrahedral, GarnetFeSite.octahedral],
        response := TemperatureResponse.relativelyInsensitive },
    intake := arXiv_2611_38431_intake }

/-- the difference XMCD(10 K) minus XMCD(300 K) shows a negative L3 feature at about 707.2 eV (this paper). -/
def R84860d71a81c8112 : Record DifferenceSpectrumFeature :=
  { value :=
      { sample := "a-YIG/YAG film of the temperature series",
        lowTemperature_K := 10,
        highTemperature_K := 300,
        edge := "Fe L3 edge",
        energy_eV := 707.2,
        approximate := true,
        sign := XmcdFeatureSign.negative },
    intake := arXiv_2611_38431_intake }

/-- the L3 weight of the difference XMCD is almost entirely in the single low-energy feature, negligible at the Td (708.8 eV) and Oh (709.5 eV) Fe3+ positions (this paper). -/
def Rdd7d168fbaf1a610 : Record DifferenceWeightDistribution :=
  { value :=
      { sample := "a-YIG/YAG film of the temperature series",
        concentratedInSingleLowEnergyFeature := true,
        tetrahedralFe3PeakPosition_eV := 708.8,
        weightAtTetrahedralPeak := SpectralWeight.negligible,
        octahedralFe3PeakPosition_eV := 709.5,
        weightAtOctahedralPeak := SpectralWeight.negligible },
    intake := arXiv_2611_38431_intake }

/-- the main L3 peak energy difference of Fe2+ and Fe3+, about 1.5 to 1.7 eV, from cited work. -/
def R688752155fb82080 : Record CitedEnergyRange :=
  { value :=
      { quantity := "energy difference between the main L3 peaks of Fe2+ and Fe3+",
        low_eV := 1.5,
        high_eV := 1.7,
        approximate := true,
        source := "cited: Miedema2013, vanAken2002" },
    intake := arXiv_2611_38431_intake }

/-- the Fe2+ multiplet calculation in C4 symmetry compared with the difference XMCD (run F2-6, this paper). -/
def R2209c9ae4575c4c9 : Record MultipletCalculation :=
  { value :=
      { ion := FeValence.fe2,
        code := "CTM4XAS",
        symmetry := CrystalFieldSymmetry.tetragonalC4,
        tenDq_eV := 0.6,
        ds_eV := 0.15,
        dt_eV := 0.06,
        lowestOrbital := LowestOneElectronOrbital.dz2,
        settings := "exchange field along the fourfold axis; Slater integrals reduced to 80% of atomic values; Lorentzian broadening 0.3 eV below 715 eV and 0.4 eV above; Gaussian broadening 0.2 eV; T = 10 K; exchange field M = 10 meV, so the saturated limit, compared with experiment in lineshape only; spectra shifted by minus 1 eV",
        absL2L3 := 0.96,
        features := [
          DichroismLineshapeFeature.singleDominantNegativeL3Peak,
          DichroismLineshapeFeature.weakNegativeLowEnergySideFeature,
          DichroismLineshapeFeature.strongPositiveL2Contribution ],
        l3PeakOffsetWithin_eV := 0.1 },
    intake := arXiv_2611_38431_intake }

/-- the measured difference XMCD lineshape: principal features and integrated |L2/L3| of about 0.93 (this paper). -/
def R2a5e780c1c5af7dc : Record DifferenceLineshape :=
  { value :=
      { sample := "a-YIG/YAG film of the temperature series",
        difference := "XMCD at 10 K minus XMCD at 300 K",
        absL2L3 := 0.93,
        approximate := true,
        principalFeatures := [
          DichroismLineshapeFeature.singleDominantNegativeL3Peak,
          DichroismLineshapeFeature.weakNegativeLowEnergySideFeature,
          DichroismLineshapeFeature.strongPositiveL2Contribution ] },
    intake := arXiv_2611_38431_intake }

/-- Fe K-edge XANES limits Fe2+ to much less than 13% of total Fe, averaged over the film thickness (this paper). -/
def Raa75d4e825589df6 : Record FractionBound :=
  { value :=
      { quantity := "Fe2+ fraction of the total Fe, averaged over the film thickness",
        sample := "films on YAG measured by Fe K-edge XANES: as-grown and annealed at 400, 500, 550, 600 and 650 C; the passage does not single out one film",
        method := "Fe K pre-edge XANES compared with a literature spectrum",
        kind := BoundKind.muchLessThan,
        bound_percent := 13 },
    intake := arXiv_2611_38431_intake }

/-- Fe K pre-edge: no spectral features below 7113 eV; fitted centroid 7114.4 +- 0.2 eV (this paper). -/
def Rf31fb8f1e06c8d9d : Record PreEdgeObservation :=
  { value :=
      { sample := "films on YAG measured by Fe K-edge XANES: as-grown and annealed at 400, 500, 550, 600 and 650 C",
        method := "Fe K-edge XANES at Diamond Light Source; pre-edge isolated by spline subtraction and fitted with pseudo-Voigt functions",
        featuresBelowThresholdPresent := false,
        threshold_eV := 7113,
        centroid_eV := 7114.4,
        centroidUncertainty_eV := 0.2 },
    intake := arXiv_2611_38431_intake }

/-- a literature XANES spectrum with Fe3+/total Fe = 0.87 shows significant skew from 7114 eV to lower energies (cited). -/
def Ref22646dc37d8455 : Record CitedXanesReference :=
  { value :=
      { source := "cited: Berry2003XANESGlass",
        fe3Ratio := 0.87,
        skewTowardLowerEnergy := true,
        skewFrom_eV := 7114,
        skewWord := "significant" },
    intake := arXiv_2611_38431_intake }

/-- total electron yield probes only about the top 6 nm (this paper). -/
def R2e0ec5840f4bc15e : Record ProbingDepth :=
  { value :=
      { technique := "total electron yield (Fe L-edge XAS and XMCD)",
        depth_nm := 6,
        approximate := true,
        wholeFilm := false },
    intake := arXiv_2611_38431_intake }

/-- Fe K-edge XANES averages over the full 80 nm film thickness (this paper). -/
def R9c08b70898be2c46 : Record ProbingDepth :=
  { value :=
      { technique := "Fe K-edge XANES",
        depth_nm := 80,
        approximate := false,
        wholeFilm := true },
    intake := arXiv_2611_38431_intake }

/-- Brillouin reduced magnetisation of isolated S = 2, g about 2 spins in 5 T at 300 K: about 0.02 (computed in this paper). -/
def R75f1b2d6f3bfe684 : Record BrillouinPolarisation :=
  { value :=
      { system := "isolated Fe2+ spins, Brillouin function evaluated by the authors",
        spin := 2,
        gFactor := 2,
        gApproximate := true,
        field_T := 5,
        temperature_K := 300,
        reducedMagnetisation := 0.02,
        approximate := true },
    intake := arXiv_2611_38431_intake }

/-- Brillouin reduced magnetisation of isolated S = 2, g about 2 spins in 5 T at 10 K: about 0.57 (computed in this paper). -/
def R337f565c33b78c4c : Record BrillouinPolarisation :=
  { value :=
      { system := "isolated Fe2+ spins, Brillouin function evaluated by the authors",
        spin := 2,
        gFactor := 2,
        gApproximate := true,
        field_T := 5,
        temperature_K := 10,
        reducedMagnetisation := 0.57,
        approximate := true },
    intake := arXiv_2611_38431_intake }

/-- the main XMCD peak sign of each garnet Fe site in the crystalline YIG/YAG film. -/
def arXiv_2611_38431_crystallineSiteSign : GarnetFeSite → Option XmcdFeatureSign :=
  mainPeakSign R76f326c57a3299bb.value.peaks

/-- the main XMCD peak sign of each garnet Fe site in a-YIG, from the stated sign reversal relative to crystalline YIG. -/
def arXiv_2611_38431_amorphousSiteSign : GarnetFeSite → Option XmcdFeatureSign :=
  comparedSiteSign R133facc8103c816d.value arXiv_2611_38431_crystallineSiteSign

/-- Claim 1: The magnetic environment of the amorphous material is shown to be different to that in the crystalline state.
Stated over the Fe L3 XMCD the paper uses as evidence: the a-YIG spectrum has a peak at an energy where crystalline YIG has a peak of opposite sign, and its XMCD magnitude is an order of magnitude smaller. -/
theorem arXiv_2611_38431_claim_1 :
    sharesEnergyWithOppositeSign R76f326c57a3299bb.value.peaks R28a24134c674cb69.value.peaks = true ∧
    R3fb693593c517b54.value.relation = MagnitudeRelation.orderOfMagnitudeSmaller := by
  decide +kernel

/-- Claim 2: The inverted XMCD lineshape indicates that a-YIG magnetism is dominated by Oh-coordinated Fe species, in contrast to crystalline YIG, for which atomic multiplet calculations using CTM4XAS give a Td:Oh ratio approaching the expected 3:2.
Dominance uses the paper's sign criterion (the negative peak marks the field-parallel dominant sublattice in crystalline YIG). "Approaching" uses the paper's criterion "within error", under the percentage-point reading of the 5% tolerance (record ...f06); under the relative reading (record ...f07) the Oh share 38 with tolerance 1.9 does not reach 40. -/
theorem arXiv_2611_38431_claim_2 :
    R133facc8103c816d.value.relation = SignRelation.reversed ∧
    R43a168b1451b3dd0.value.site = GarnetFeSite.tetrahedral ∧
    R43a168b1451b3dd0.value.alignment = FieldAlignment.parallel ∧
    R43a168b1451b3dd0.value.peakSign = some XmcdFeatureSign.negative ∧
    R3f92f3d36cb2f763.value.site = GarnetFeSite.octahedral ∧
    R3f92f3d36cb2f763.value.alignment = FieldAlignment.parallel ∧
    dominatesBySign arXiv_2611_38431_amorphousSiteSign XmcdFeatureSign.negative GarnetFeSite.octahedral = true ∧
    dominatesBySign arXiv_2611_38431_crystallineSiteSign XmcdFeatureSign.negative GarnetFeSite.tetrahedral = true ∧
    Rf9ced8c3b203cbda.value.admits Rf9ced8c3b203cbda.value.tetrahedralShare
      (R813d559bafb0dc74.value.percent GarnetFeSite.tetrahedral) = true ∧
    Rf9ced8c3b203cbda.value.admits Rf9ced8c3b203cbda.value.octahedralShare
      (R813d559bafb0dc74.value.percent GarnetFeSite.octahedral) = true := by
  decide +kernel

/-- Claim 3: Oh dominated Fe magnetism is shown to be weak and stable with thermal annealing, up to at least 400 \degree C, changing significantly only upon recrystallisation of the YIG (650 \ degree C), where Td Fe3+ dominates over Oh Fe species, as evidenced by XMCD.
"Weak" is the paper's comparison: an order of magnitude smaller than crystalline YIG. "Only" ranges over the anneals measured by XMCD.
not stated: significantly: the paper reports "essentially unchanged" at 200 and 400 C against "the change" at 650 C without any quantitative threshold; the theorem uses those verdicts. -/
theorem arXiv_2611_38431_claim_3 :
    R3fb693593c517b54.value.relation = MagnitudeRelation.orderOfMagnitudeSmaller ∧
    dominatesBySign arXiv_2611_38431_amorphousSiteSign XmcdFeatureSign.negative GarnetFeSite.octahedral = true ∧
    R27cc6aefff8f941d.value.effectAt 200 = some AnnealEffect.essentiallyUnchanged ∧
    R27cc6aefff8f941d.value.effectAt 400 = some AnnealEffect.essentiallyUnchanged ∧
    R27cc6aefff8f941d.value.effectAt 650 = some AnnealEffect.changed ∧
    changesOnlyOnRecrystallisation R27cc6aefff8f941d.value R26a6d146a52d9c6a.value = true ∧
    R26a6d146a52d9c6a.value.epitaxialReflectionAt_C.contains 650 = true ∧
    dominatesBySign arXiv_2611_38431_crystallineSiteSign XmcdFeatureSign.negative GarnetFeSite.tetrahedral = true := by
  decide +kernel

/-- Claim 4: On cooling to 10 K, an additional, strongly temperature-dependent dichroic signal emerges on the low-energy side of the Fe L3 edge.
The signal is the difference-XMCD feature at about 707.2 eV, inside the 706-708 eV low-energy region and below both Fe3+ peak positions, whose peaks are relatively insensitive to temperature.
not stated: strongly: the paper calls the enhancement "massive, non-linear" but gives no measured magnitude or threshold for strong temperature dependence. -/
theorem arXiv_2611_38431_claim_4 :
    Rfe0662e8d57b76d1.value.cooledTo_K = 10 ∧
    Rfe0662e8d57b76d1.value.change = IntensityChange.enhanced ∧
    Rfe0662e8d57b76d1.value.newFeatureResolves = true ∧
    R84860d71a81c8112.value.lowTemperature_K = 10 ∧
    Rfe0662e8d57b76d1.value.regionLow_eV ≤ R84860d71a81c8112.value.energy_eV ∧
    R84860d71a81c8112.value.energy_eV ≤ Rfe0662e8d57b76d1.value.regionHigh_eV ∧
    R84860d71a81c8112.value.energy_eV < Rdd7d168fbaf1a610.value.tetrahedralFe3PeakPosition_eV ∧
    R84860d71a81c8112.value.energy_eV < Rdd7d168fbaf1a610.value.octahedralFe3PeakPosition_eV ∧
    Rfcbb6543331257f0.value.response = TemperatureResponse.relativelyInsensitive := by
  decide +kernel

/-- Claim 5: We attribute this to a minority, Curie-paramagnetic population of magnetically decoupled Fe2+ ions at strongly distorted, under-coordinated sites.
Stated over the grounds the paper names: the feature lies below the Td Fe3+ peak by an amount within the cited Fe2+/Fe3+ shift; the difference XMCD has negligible weight at the Fe3+ peak positions; it grows non-linearly on cooling; the Fe2+ calculation compared with it has d z-squared lowest by the paper's strong-elongation condition Ds + 10Dt > 10Dq; and XANES bounds Fe2+ below 13% (a minority), averaged over the film thickness.
not stated: Curie-paramagnetic: the paper gives no fit of the measured temperature dependence to a Curie or Brillouin law, only qualitative growth on cooling.
not stated: magnetically decoupled: the paper argues decoupling from the Fe3+ L = 0 ground state but gives no measurement of it.
not stated: under-coordinated: the reduced 10Dq is an input chosen to represent under-coordination, not a measured coordination. -/
theorem arXiv_2611_38431_claim_5 :
    R688752155fb82080.value.low_eV ≤
      Rdd7d168fbaf1a610.value.tetrahedralFe3PeakPosition_eV - R84860d71a81c8112.value.energy_eV ∧
    Rdd7d168fbaf1a610.value.tetrahedralFe3PeakPosition_eV - R84860d71a81c8112.value.energy_eV ≤
      R688752155fb82080.value.high_eV ∧
    Rdd7d168fbaf1a610.value.concentratedInSingleLowEnergyFeature = true ∧
    Rdd7d168fbaf1a610.value.weightAtTetrahedralPeak = SpectralWeight.negligible ∧
    Rdd7d168fbaf1a610.value.weightAtOctahedralPeak = SpectralWeight.negligible ∧
    Rfe0662e8d57b76d1.value.change = IntensityChange.enhanced ∧
    Rfe0662e8d57b76d1.value.nonLinear = true ∧
    R2209c9ae4575c4c9.value.ion = FeValence.fe2 ∧
    R2209c9ae4575c4c9.value.lowestOrbital = LowestOneElectronOrbital.dz2 ∧
    strongAxialElongation R2209c9ae4575c4c9.value.ds_eV R2209c9ae4575c4c9.value.dt_eV
      R2209c9ae4575c4c9.value.tenDq_eV = true ∧
    Raa75d4e825589df6.value.bound_percent < 50 := by
  decide +kernel

/-- Claim 6: Atomic multiplet calculations for Fe2+ in tetragonal symmetry reproduce the lineshape of this signal.
"Reproduce" uses the paper's criterion: every principal feature of the difference XMCD is a feature of the calculated Fe2+ spectrum in C4 symmetry. -/
theorem arXiv_2611_38431_claim_6 :
    R2209c9ae4575c4c9.value.ion = FeValence.fe2 ∧
    R2209c9ae4575c4c9.value.symmetry = CrystalFieldSymmetry.tetragonalC4 ∧
    R2a5e780c1c5af7dc.value.principalFeatures.all
      (fun f => R2209c9ae4575c4c9.value.features.contains f) = true := by
  decide +kernel

/-- Claim 7: Bulk-sensitive Fe K-edge x-ray absorption near-edge structure (XANES) shows an Fe3+/ΣFe ratio close to 1, confining Fe2+ to a small fraction of the total Fe.
Proved: XANES averages over the whole film (deeper than total electron yield); no pre-edge features below 7113 eV, whereas a cited spectrum with Fe3+/ΣFe = 0.87 skews to lower energies; the resulting bound on Fe2+ is "much less than" 13%, the complement of that reference ratio.
not stated: close to 1: the paper places the ratio above the 0.87 reference by an unquantified margin only.
not stated: small: the bound is "much less than 13%" with no quantified margin. -/
theorem arXiv_2611_38431_claim_7 :
    R9c08b70898be2c46.value.wholeFilm = true ∧
    R2e0ec5840f4bc15e.value.depth_nm < R9c08b70898be2c46.value.depth_nm ∧
    Rf31fb8f1e06c8d9d.value.featuresBelowThresholdPresent = false ∧
    Ref22646dc37d8455.value.skewTowardLowerEnergy = true ∧
    Raa75d4e825589df6.value.kind = BoundKind.muchLessThan ∧
    1 - Raa75d4e825589df6.value.bound_percent / 100 = Ref22646dc37d8455.value.fe3Ratio := by
  decide +kernel

/-- Claim 8: This minority nevertheless dominates the low-temperature XMCD because, unlike the largely compensated Fe3+ network, it is strongly polarised at low temperature.
Proved: isolated Fe2+ spins in 5 T have reduced magnetisation 0.57 at 10 K against 0.02 at 300 K (computed); the temperature-dependent (difference) XMCD is almost entirely in the low-energy feature with negligible weight at the Fe3+ positions; the Fe3+ peaks are relatively insensitive to temperature; and the Fe2+ population is a minority (below 13%).
not stated: dominates: the paper shows only that the difference XMCD is concentrated in the feature, with no comparison of its weight to the full low-temperature XMCD.
not stated: largely compensated: the paper gives no measure of the compensation of the Fe3+ network. -/
theorem arXiv_2611_38431_claim_8 :
    R337f565c33b78c4c.value.temperature_K = 10 ∧
    R75f1b2d6f3bfe684.value.temperature_K = 300 ∧
    R75f1b2d6f3bfe684.value.reducedMagnetisation < R337f565c33b78c4c.value.reducedMagnetisation ∧
    Rdd7d168fbaf1a610.value.concentratedInSingleLowEnergyFeature = true ∧
    Rdd7d168fbaf1a610.value.weightAtTetrahedralPeak = SpectralWeight.negligible ∧
    Rdd7d168fbaf1a610.value.weightAtOctahedralPeak = SpectralWeight.negligible ∧
    Rfcbb6543331257f0.value.response = TemperatureResponse.relativelyInsensitive ∧
    Raa75d4e825589df6.value.bound_percent < 50 := by
  decide +kernel

end Organum

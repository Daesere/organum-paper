import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_17985_intake : Intake :=
  { source := "sha256:6885e26d464e4d0a7e22a5dd0754ac43d35ef057f81a6ed92987f96e8e697ebd", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+0a07e8c7c9a6", submitter := "organum-reader" }

/-- compounds of the Pr–Ca–Mn–O manganite family that the paper compares. -/
inductive PrCaManganite where
  /-- the three-dimensional perovskite Pr(1-x)Ca(x)MnO3 (PCMO). -/
  | perovskite
  /-- the single-layer (n = 1) Ruddlesden-Popper phase Pr0.5Ca1.5MnO4. -/
  | rpSingleLayer
  /-- the double-layer (n = 2) Ruddlesden-Popper phase PrCa2Mn2O7. -/
  | rpDoubleLayer
  deriving DecidableEq

/-- the form of the sample a value refers to. -/
inductive SampleForm where
  /-- bulk single crystal. -/
  | singleCrystal
  /-- epitaxial thin film. -/
  | thinFilm
  /-- the passage does not say. -/
  | notStated
  deriving DecidableEq

/-- where a recorded value comes from. -/
inductive ValueSource where
  /-- measured or computed in this paper. -/
  | thisPaper
  /-- taken from the cited works, by citation key. -/
  | cited (keys : List String)
  /-- obtained in this paper, partly relying on the cited works (by citation key). -/
  | thisPaperWithCited (keys : List String)

/-- whether a value is stated exactly or as approximate. -/
inductive StatedPrecision where
  /-- stated without qualification. -/
  | asStated
  /-- stated as approximate ("about", "≈"). -/
  | approximate
  deriving DecidableEq

/-- temperatures (kelvin) of charge / orbital ordering transitions reported for one compound
    and sample form; one entry per reported transition. -/
structure ChargeOrbitalOrderingTemperatures where
  compound   : PrCaManganite
  sample     : SampleForm
  doping     : Option String
  kelvins    : List Rat
  precision  : StatedPrecision
  observable : String
  method     : Option String
  source     : ValueSource

/-- outcome of a qualitative comparison of a quantity between two compounds. -/
inductive ComparisonResult where
  /-- the subject has more of the quantity than the reference. -/
  | greater
  /-- comparable. -/
  | similar
  /-- the subject has less of the quantity than the reference. -/
  | smaller
  deriving DecidableEq

/-- a qualitative comparison of one quantity between two compounds, as stated in words. -/
structure CompoundComparison where
  quantity  : String
  subject   : PrCaManganite
  reference : PrCaManganite
  sample    : SampleForm
  result    : ComparisonResult
  method    : Option String
  source    : ValueSource

/-- lattice mismatch Δ = (a_SC − a_S)/a_S, in percent, between the single-crystal lattice
    parameter of a film material and a substrate, for one alignment. -/
structure LatticeMismatchToSubstrate where
  compound                 : PrCaManganite
  substrate                : String
  alignment                : String
  coincidenceCells         : Option Nat
  substrateLatticeAngstrom : Rat
  mismatchPercent          : Rat
  basis                    : String
  source                   : ValueSource

/-- measured thin-film lattice parameter along one axis with its stated uncertainty, and the
    thin-film strain ε = (x_F − x_SC)/x_SC in percent. -/
structure ThinFilmStrain where
  compound                   : PrCaManganite
  axis                       : String
  latticeAngstrom            : Rat
  latticeUncertaintyAngstrom : Rat
  strainPercent              : Rat
  filmThicknessNm            : Option Rat
  method                     : String
  source                     : ValueSource

/-- how a thin film was deposited. -/
inductive DepositionMethod where
  /-- ion beam sputtering. -/
  | ionBeamSputtering
  /-- another method, by name. -/
  | other (name : String)
  deriving DecidableEq

/-- a thin-film deposition: compound, method, substrate and substrate temperature. -/
structure FilmDeposition where
  compound                    : PrCaManganite
  method                      : DepositionMethod
  substrate                   : String
  substrateTemperatureCelsius : Option Rat
  source                      : ValueSource

/-- how many out-of-plane film orientations a diffraction scan shows. -/
inductive ObservedOrientations where
  /-- one orientation only. -/
  | single
  /-- more than one orientation. -/
  | several
  deriving DecidableEq

/-- the out-of-plane orientation of a film seen in an out-of-plane diffraction scan. -/
structure OutOfPlaneOrientation where
  compound                     : PrCaManganite
  observed                     : ObservedOrientations
  nearSingleCrystalReflections : List String
  method                       : String
  source                       : ValueSource

/-- in-plane film directions found parallel to substrate directions, as pairs
    (film direction, substrate direction). -/
structure InPlaneOrientationRelation where
  compound           : PrCaManganite
  substrate          : String
  parallelDirections : List (String × String)
  method             : String
  source             : ValueSource

/-- the larger of two rationals. -/
def ratMax2 (a b : Rat) : Rat := if a < b then b else a

/-- the largest entry of a list of rationals (0 for the empty list). -/
def ratListMax : List Rat → Rat
  | [] => 0
  | x :: xs => ratMax2 x (ratListMax xs)

/-- absolute value of a rational. -/
def ratAbsVal (q : Rat) : Rat := if q < 0 then -q else q

/-- misfit strain in percent, defined in the paper as the negative of the lattice mismatch. -/
def misfitStrainPercent (m : LatticeMismatchToSubstrate) : Rat := - m.mismatchPercent

/-- a film is relaxed below its misfit strain along an axis when the magnitude of its measured
    thin-film strain is smaller than the magnitude of the misfit strain for that alignment
    (the comparison the paper makes between misfit strain and thin-film strain). -/
def StrainRelaxedBelowMisfit (m : LatticeMismatchToSubstrate) (f : ThinFilmStrain) : Prop :=
  ratAbsVal f.strainPercent < ratAbsVal (misfitStrainPercent m)

/-- a film has a determined epitaxial orientation relation to its substrate when one
    out-of-plane orientation is observed and at least two in-plane film directions are found
    parallel to substrate directions; the paper calls such a pair of parallel in-plane
    directions the epitaxial relationship. -/
def EpitaxialOrientationDetermined (o : OutOfPlaneOrientation) (r : InPlaneOrientationRelation) : Prop :=
  o.observed = .single ∧ 2 ≤ r.parallelDirections.length

/-- the charge / orbital order of the subject has reduced spatial coherence compared to the
    reference when its superstructure reflections are the more diffuse ones; the paper takes
    diffuse superlattice reflections as the indication of a reduced coherence length. -/
def ReducedOrderCoherence (c : CompoundComparison) : Prop :=
  c.result = .greater

/-- PCMO: maximum ordering temperature ≈240 K around half doping (cited). -/
def Rbaba1fb6e1f54905 : Record ChargeOrbitalOrderingTemperatures :=
  { value := { compound := .perovskite, sample := .notStated,
               doping := some "maximum over the doping range x=0.3 to x=0.9, around half doping",
               kelvins := [240], precision := .approximate,
               observable := "ordering temperature of the transition from a paramagnetic polaron liquid to a 3D polaronic charge / orbital ordered state",
               method := none, source := .cited ["PhysRevB.103.235122"] },
    intake := arXiv_2611_17985_intake }

/-- Pr0.5Ca1.5MnO4 at half doping: T_CO about 320 K (cited). -/
def R6e8a5c9a40d4eae8 : Record ChargeOrbitalOrderingTemperatures :=
  { value := { compound := .rpSingleLayer, sample := .notStated, doping := some "half doping",
               kelvins := [320], precision := .approximate,
               observable := "charge / orbital ordering temperature T_CO",
               method := none, source := .cited ["Mathieu_2007"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7: two charge / orbital ordering transitions at about 370 K and 320 K (cited). -/
def Rcfafe0127f8eaf10 : Record ChargeOrbitalOrderingTemperatures :=
  { value := { compound := .rpDoubleLayer, sample := .notStated, doping := none,
               kelvins := [370, 320], precision := .approximate,
               observable := "charge / orbital ordering transition temperatures",
               method := none, source := .cited ["PhysRevB.77.064428"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 single crystals: charge / orbital ordering seen by TEM up to ≈370 K (cited). -/
def Rcea2b24e29995c10 : Record ChargeOrbitalOrderingTemperatures :=
  { value := { compound := .rpDoubleLayer, sample := .singleCrystal, doping := none,
               kelvins := [370], precision := .approximate,
               observable := "highest temperature up to which charge / orbital ordering is observed",
               method := some "transmission electron microscopy",
               source := .cited ["PhysRevB.77.064428", "Li_2009"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 thin film: SAED satellite reflections disappear at ≈320 K (this paper). -/
def Rfdde10d2f6d3659a : Record ChargeOrbitalOrderingTemperatures :=
  { value := { compound := .rpDoubleLayer, sample := .thinFilm, doping := none,
               kelvins := [320], precision := .approximate,
               observable := "temperature at which the superlattice satellite reflections disappear on heating",
               method := some "temperature-dependent selected area electron diffraction along the [001] zone axis of a 300 nm thick film on STO, recorded with a cooling holder between 83 K and 343 K",
               source := .thisPaper },
    intake := arXiv_2611_17985_intake }

/-- stacking-fault density: higher in PrCa2Mn2O7 films than in Pr0.5Ca1.5MnO4 films. -/
def Rbc1fca833d07ba23 : Record CompoundComparison :=
  { value := { quantity := "density of Ruddlesden-Popper stacking faults",
               subject := .rpDoubleLayer, reference := .rpSingleLayer, sample := .thinFilm,
               result := .greater, method := none,
               source := .thisPaperWithCited ["10.1063.5.0208123"] },
    intake := arXiv_2611_17985_intake }

/-- SAED superstructure reflections: more diffuse in PrCa2Mn2O7 than in Pr0.5Ca1.5MnO4 films. -/
def R570bc5c0400ca0c8 : Record CompoundComparison :=
  { value := { quantity := "diffuseness of the superstructure reflections in selected area electron diffraction images",
               subject := .rpDoubleLayer, reference := .rpSingleLayer, sample := .thinFilm,
               result := .greater, method := some "selected area electron diffraction",
               source := .thisPaperWithCited ["10.1063.5.0208123"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 lattice mismatch to STO for (110) STO ∥ (010) film in-plane: −1.23 %. -/
def R035882fde1d54cba : Record LatticeMismatchToSubstrate :=
  { value := { compound := .rpDoubleLayer, substrate := "STO",
               alignment := "(110) of STO parallel to (010) of the film, in-plane",
               coincidenceCells := none, substrateLatticeAngstrom := 3.905,
               mismatchPercent := -1.23,
               basis := "computed from the ideal single crystal lattice parameter of the film material and the substrate lattice parameter",
               source := .thisPaperWithCited ["EDWARDS1970573"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 lattice mismatch to STO for a hypothetical coincidence of five (001) STO cells
    with the film c axis: −1.65 %. -/
def R5001260511ef906d : Record LatticeMismatchToSubstrate :=
  { value := { compound := .rpDoubleLayer, substrate := "STO",
               alignment := "five (001) STO cells parallel to (001) of the film, in-plane",
               coincidenceCells := some 5, substrateLatticeAngstrom := 3.905,
               mismatchPercent := -1.65,
               basis := "hypothetical coincidence lattice of five substrate unit cells per film unit cell along c, from the ideal single crystal lattice parameter",
               source := .thisPaperWithCited ["EDWARDS1970573"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 film, in-plane b axis: 5.469 ± 0.095 Å, strain 0.2713 %. -/
def R3bf9d9823ac6fb39 : Record ThinFilmStrain :=
  { value := { compound := .rpDoubleLayer, axis := "b, in-plane (b_f,i)",
               latticeAngstrom := 5.469, latticeUncertaintyAngstrom := 0.095,
               strainPercent := 0.2713, filmThicknessNm := some 300,
               method := "X-ray theta-two-theta scans on a tilted sample, strain relative to the bulk single-crystal lattice parameter",
               source := .thisPaperWithCited ["10.1063/1.4953143"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 film, in-plane c axis: 19.201 ± 0.512 Å, strain −0.012 %. -/
def Rb0fc067ac789aaf6 : Record ThinFilmStrain :=
  { value := { compound := .rpDoubleLayer, axis := "c, in-plane (c_f,i)",
               latticeAngstrom := 19.201, latticeUncertaintyAngstrom := 0.512,
               strainPercent := -0.012, filmThicknessNm := some 300,
               method := "X-ray theta-two-theta scans on a tilted sample, strain relative to the bulk single-crystal lattice parameter",
               source := .thisPaperWithCited ["10.1063/1.4953143"] },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 thin films grown by ion beam sputtering on STO (110) at 750 °C. -/
def Rd2a10d259eaea6ca : Record FilmDeposition :=
  { value := { compound := .rpDoubleLayer, method := .ionBeamSputtering,
               substrate := "STO (110)", substrateTemperatureCelsius := some 750,
               source := .thisPaper },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 film: one out-of-plane orientation, reflection near (200)/(020). -/
def Rec5007a451796503 : Record OutOfPlaneOrientation :=
  { value := { compound := .rpDoubleLayer, observed := .single,
               nearSingleCrystalReflections := ["(200)", "(020)"],
               method := "out-of-plane theta-two-theta X-ray diffraction",
               source := .thisPaper },
    intake := arXiv_2611_17985_intake }

/-- PrCa2Mn2O7 film in-plane orientation relation to STO, from STEM-HAADF. -/
def R964ff7ed2b58371a : Record InPlaneOrientationRelation :=
  { value := { compound := .rpDoubleLayer, substrate := "STO",
               parallelDirections := [("[100]/[010]", "[1\\bar{1}0]"), ("[001]", "[001]")],
               method := "STEM-HAADF imaging of two differently oriented lamellas",
               source := .thisPaper },
    intake := arXiv_2611_17985_intake }

/-- Claim 1: the layered Ruddlesden-Popper systems Pr$_0.5$Ca$_1.5$MnO$_4$ and PrCa$_2$Mn$_2$O$_7$ at half doping exhibit much higher transition temperatures for the formation of charge and orbital ordered phases of $T_c$ = 320 K and $T_c$ up to 370 K, respectively, compared to the half doped non-layered system Pr$_{1-x}$Ca$_{x}$MnO$_3$ (PCMO) with $T_c$ = 240 K

    Stated over the cited values: 320 K (single layer), the highest of the reported
    double-layer transitions 370 K, and 240 K (PCMO); both layered values exceed 240 K.
    not stated: much: the paper says only "significantly higher" and gives no threshold for how much higher counts. -/
theorem arXiv_2611_17985_claim_1 :
    ratListMax R6e8a5c9a40d4eae8.value.kelvins = 320
    ∧ ratListMax Rcfafe0127f8eaf10.value.kelvins = 370
    ∧ ratListMax Rbaba1fb6e1f54905.value.kelvins = 240
    ∧ ratListMax Rbaba1fb6e1f54905.value.kelvins < ratListMax R6e8a5c9a40d4eae8.value.kelvins
    ∧ ratListMax Rbaba1fb6e1f54905.value.kelvins < ratListMax Rcfafe0127f8eaf10.value.kelvins := by
  decide +kernel

/-- Claim 2: we demonstrate the successful growth of epitaxial PrCa$_2$Mn$_2$O$_7$ thin films by ion beam sputtering

    Stated as: the PrCa2Mn2O7 films were deposited by ion beam sputtering, and their
    epitaxial orientation relation to the substrate is determined (one out-of-plane
    orientation, two in-plane directions parallel to substrate directions).
    not stated: successful: the paper gives no criterion for when a growth counts as successful beyond the observed epitaxial orientation. -/
theorem arXiv_2611_17985_claim_2 :
    Rd2a10d259eaea6ca.value.compound = .rpDoubleLayer
    ∧ Rd2a10d259eaea6ca.value.method = .ionBeamSputtering
    ∧ Rec5007a451796503.value.compound = .rpDoubleLayer
    ∧ R964ff7ed2b58371a.value.compound = .rpDoubleLayer
    ∧ EpitaxialOrientationDetermined Rec5007a451796503.value R964ff7ed2b58371a.value := by
  unfold EpitaxialOrientationDetermined
  decide +kernel

/-- Claim 3: An enhanced density of Ruddlesden-Popper type of stacking faults is identified as a relaxation channel for misfit strain in PrCa$_2$Mn$_2$O$_7$ and seems to be the origin for the reduced $T_c$ = 320 K and the reduced spatial coherence of charge and orbital order in comparison to Pr$_0.5$Ca$_1.5$MnO$_4$

    Stated over the records: the stacking-fault density is higher in PrCa2Mn2O7 than in
    Pr0.5Ca1.5MnO4 films; the PrCa2Mn2O7 film strain is below the misfit strain along b and
    along c (five-cell coincidence); the film ordering temperature is 320 K, below the 370 K
    reported for single crystals; and its superstructure reflections are more diffuse than in
    Pr0.5Ca1.5MnO4 films (reduced coherence). "Reduced T_c" is read as reduced relative to the
    single-crystal value, as the paper's discussion does; the single-layer film also orders at
    about 320 K, so a reading comparing T_c with Pr0.5Ca1.5MnO4 is not the one proved.
    not stated: identified as a relaxation channel: the paper names several relaxation mechanisms (point defects, plastic zones, stacking faults, interfacial layer) and gives no test assigning the observed relaxation to the stacking faults.
    not stated: seems to be the origin: the paper gives no test of the causal link between the stacking faults and the reduced T_c or coherence. -/
theorem arXiv_2611_17985_claim_3 :
    (Rbc1fca833d07ba23.value.subject = .rpDoubleLayer
      ∧ Rbc1fca833d07ba23.value.reference = .rpSingleLayer
      ∧ Rbc1fca833d07ba23.value.result = .greater)
    ∧ StrainRelaxedBelowMisfit R035882fde1d54cba.value R3bf9d9823ac6fb39.value
    ∧ StrainRelaxedBelowMisfit R5001260511ef906d.value Rb0fc067ac789aaf6.value
    ∧ ratListMax Rfdde10d2f6d3659a.value.kelvins = 320
    ∧ ratListMax Rfdde10d2f6d3659a.value.kelvins < ratListMax Rcea2b24e29995c10.value.kelvins
    ∧ (R570bc5c0400ca0c8.value.subject = .rpDoubleLayer
      ∧ R570bc5c0400ca0c8.value.reference = .rpSingleLayer
      ∧ ReducedOrderCoherence R570bc5c0400ca0c8.value) := by
  unfold StrainRelaxedBelowMisfit ReducedOrderCoherence
  decide +kernel

end Organum

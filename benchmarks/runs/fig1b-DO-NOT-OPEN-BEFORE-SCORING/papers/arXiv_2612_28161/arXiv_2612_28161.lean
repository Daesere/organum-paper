import Organum.Core
import Organum.arXiv_2611_10271
import Organum.arXiv_2612_15932

namespace Organum

/-- how this file came in. -/
def arXiv_2612_28161_intake : Intake :=
  { source := "sha256:993643d3e103f7ff2dcd593a6ce42ac6f9ae489b5f5b6d688e3a7316802bba14", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- The crystal structure in which a set of exchange couplings was computed. -/
inductive CouplingStructure where
  /-- relaxed in this paper with PBEsol, a Hubbard U on the metal d shell and spin-orbit coupling -/
  | relaxedPBEsolUSOC
  /-- a measured (refined) crystal structure -/
  | measured
  /-- the PBE structure of the database, not relaxed further -/
  | pbeDatabase
  deriving DecidableEq, Repr

/-- The cluster from which the nearest-neighbour exchange couplings were extracted. -/
inductive ExchangeClusterKind where
  /-- one bond, two metal sites -/
  | twoSite
  /-- six-site clusters: the bridge cluster for nearest neighbours, the hexagon for longer range -/
  | sixSite
  deriving DecidableEq, Repr

/-- A magnetic order pattern of a ground state on the honeycomb lattice. -/
inductive SpinOrderPattern where
  /-- zigzag antiferromagnetic order -/
  | zigzag
  /-- ferromagnetic order -/
  | ferromagnetic
  /-- Néel antiferromagnetic order -/
  | neel
  /-- stripy antiferromagnetic order -/
  | stripy
  /-- a spiral -/
  | spiral
  /-- an incommensurate order -/
  | incommensurate
  deriving DecidableEq, Repr

/-- A set of computed exchange couplings of a pseudospin-one-half honeycomb or
    hyperhoneycomb magnet: nearest-neighbour Heisenberg J, Kitaev K and symmetric
    off-diagonal Gamma and Gamma' (means over the bonds), isotropic second- and
    third-neighbour couplings, all in meV with positive values antiferromagnetic,
    the mean metal–ligand–metal bridge angle in degrees, and the Kitaev fraction
    (the share of the squared K in the sum of the squared couplings, squares
    averaged over bonds) with its uncertainty range. No library word holds spin
    exchange couplings; the closest, `StatedQuantity`, is a single number. -/
structure KitaevExchangeSet where
  /-- the compound -/
  compound : String
  /-- the crystal structure the couplings were computed in -/
  structureSource : CouplingStructure
  /-- the cluster the nearest-neighbour couplings come from -/
  cluster : ExchangeClusterKind
  /-- true when the exchange through the ligands is included -/
  ligandExchange : Bool
  /-- mean bridge angle, degrees -/
  bridgeAngleDeg : Rat
  /-- Heisenberg coupling, meV -/
  jMeV : Rat
  /-- Kitaev coupling, meV -/
  kMeV : Rat
  /-- off-diagonal Gamma, meV -/
  gammaMeV : Rat
  /-- off-diagonal Gamma', meV -/
  gammaPrimeMeV : Rat
  /-- isotropic second-neighbour coupling, meV -/
  j2MeV : Rat
  /-- isotropic third-neighbour coupling, meV -/
  j3MeV : Rat
  /-- Kitaev fraction, central parameters -/
  kitaevFraction : Rat
  /-- lower end of the Kitaev-fraction range -/
  kitaevFractionLow : Rat
  /-- upper end of the Kitaev-fraction range -/
  kitaevFractionHigh : Rat
  /-- Kitaev fraction without the exchange through the ligands, where given -/
  kitaevFractionWithoutLigandExchange : Option Rat
  /-- marked as having no published magnetic measurement or exchange couplings -/
  noPublishedMeasurement : Bool
  /-- marked undetermined (Kitaev fraction spanning more than the paper's limit) -/
  undetermined : Bool
  /-- marked as having one Wannier fit only, of poor quality -/
  poorWannierFit : Bool
  /-- how the values were obtained and where they come from -/
  method : String

/-- Kitaev coupling, third-neighbour coupling and Kitaev fraction of one compound
    from two-site and from six-site clusters, central parameters. Differs from
    `KitaevExchangeSet` in pairing the two cluster sizes for one structure. -/
structure ClusterSizeComparison where
  /-- the compound -/
  compound : String
  /-- the structure -/
  structureSource : CouplingStructure
  /-- K from two-site clusters, meV -/
  kTwoSiteMeV : Rat
  /-- K from six-site clusters, meV -/
  kSixSiteMeV : Rat
  /-- third-neighbour coupling from two-site clusters, meV -/
  j3TwoSiteMeV : Rat
  /-- third-neighbour coupling from six-site clusters, meV -/
  j3SixSiteMeV : Rat
  /-- Kitaev fraction from two-site clusters -/
  kitaevFractionTwoSite : Rat
  /-- Kitaev fraction from six-site clusters -/
  kitaevFractionSixSite : Rat
  /-- how the values were obtained -/
  method : String

/-- The ground state of a pseudospin model solved by exact diagonalization on a
    finite cluster, with its hexagon flux and the scale at which it leaves the
    Kitaev spin liquid when all couplings other than K are multiplied by t. -/
structure SpinModelGroundState where
  /-- the compound -/
  compound : String
  /-- the structure whose couplings were used -/
  structureSource : CouplingStructure
  /-- number of sites of the periodic cluster -/
  clusterSites : Nat
  /-- which couplings enter the model -/
  couplings : String
  /-- the ground-state order -/
  order : SpinOrderPattern
  /-- expectation value of the hexagon flux, where given -/
  hexagonFlux : Option Rat
  /-- the scale t_c at which the ground state leaves the spin liquid -/
  spinLiquidExitScale : Rat
  /-- how the values were obtained -/
  method : String

/-- Whether a compound lies on a stated computed convex hull. -/
structure HullPosition where
  /-- the compound -/
  compound : String
  /-- which convex hull -/
  hull : String
  /-- true when the compound lies on it -/
  onHull : Bool

/-- Whether a compound is reported as synthesized, and on what basis. -/
structure SynthesisReport where
  /-- the compound -/
  compound : String
  /-- true when a synthesis is reported -/
  reportedSynthesized : Bool
  /-- the basis of the statement -/
  basis : String

/-- A computed electronic band gap in eV, with the method and magnetic order of the
    calculation. Differs from `StatedQuantity` by fixing the unit and carrying them. -/
structure ComputedBandGap where
  /-- the compound -/
  compound : String
  /-- how the gap was computed -/
  method : String
  /-- the magnetic order of the calculation -/
  magneticOrder : SpinOrderPattern
  /-- the gap, eV -/
  gapEV : Rat

/-- The overlap of a computed single-ion ground doublet with an ideal reference doublet. -/
structure DoubletOverlap where
  /-- the compound -/
  compound : String
  /-- the model the doublet comes from -/
  model : String
  /-- the reference doublet -/
  reference : String
  /-- the overlap -/
  overlap : Rat

/-- A check of a stated rule over a set of computed models: how many were checked
    and how many obey it. -/
structure RuleCheckCount where
  /-- the rule -/
  rule : String
  /-- the models checked -/
  scope : String
  /-- number checked -/
  checked : Nat
  /-- number obeying the rule -/
  obeying : Nat

/-- The bridge angle at which a computed hopping changes sign, as stated. -/
structure HoppingSignChangeAngle where
  /-- the hopping -/
  hopping : String
  /-- the compounds it refers to -/
  scope : String
  /-- the angle as stated -/
  angle : StatedQuantity
  /-- how it was obtained -/
  method : String

/-- The range of computed energy costs of a point-defect pair, in eV per pair. -/
structure DefectPairEnergyRange where
  /-- the material -/
  material : String
  /-- the defect pair -/
  defect : String
  /-- lower end, eV per pair -/
  lowEV : Rat
  /-- upper end, eV per pair -/
  highEV : Rat
  /-- how it was obtained -/
  method : String

/-- The equilibrium fraction of defect sites at a temperature, as stated. -/
structure EquilibriumDefectFraction where
  /-- the material -/
  material : String
  /-- the defect -/
  defect : String
  /-- the temperature, K -/
  temperatureK : Rat
  /-- the fraction as stated -/
  fraction : StatedQuantity
  /-- how it was obtained -/
  method : String

/-- Couplings of a cell containing a defect against the ordered cell relaxed the same way. -/
structure DefectCellCouplings where
  /-- the material -/
  material : String
  /-- the defect cell and how it was relaxed -/
  cell : String
  /-- opening of the bridge angle of the bonds around the defect, degrees -/
  bondOpeningDeg : Rat
  /-- Gamma of the ordered cell, meV, where given -/
  gammaOrderedMeV : Option Rat
  /-- Gamma of the bonds around the defect, meV -/
  gammaDefectMeV : Rat
  /-- Gamma' of the ordered cell, meV -/
  gammaPrimeOrderedMeV : Rat
  /-- Gamma' of the bonds around the defect, meV -/
  gammaPrimeDefectMeV : Rat
  /-- third-neighbour coupling of the ordered cell, meV -/
  j3OrderedMeV : Rat
  /-- third-neighbour coupling of the defect cell, meV -/
  j3DefectMeV : Rat
  /-- Kitaev fraction of the ordered cell -/
  kitaevFractionOrdered : Rat
  /-- Kitaev fraction of the defect cell -/
  kitaevFractionDefect : Rat
  /-- how the values were obtained -/
  method : String

/-- absolute value of a rational. -/
private def absQ (q : Rat) : Rat := if q < 0 then -q else q

/-- the rhodate with Li in the honeycomb layer. -/
private def rhodateName : String := "Na3Li(RhO3)2"

/-- the ruthenium chloride reference compound. -/
private def rutheniumChlorideName : String := "alpha-RuCl3"

/-- how the d-five couplings of the relaxed table were obtained. -/
private def d5Method : String :=
  "this paper: Wannier model of non-magnetic PBE hoppings and exact diagonalization of two-site clusters with the Kanamori interaction on the t2g shell; structure relaxed with PBEsol, a Hubbard U on the metal d shell and spin-orbit coupling; means over the nearest-neighbour bonds, isotropic second- and third-neighbour couplings, central interaction parameters; the Kitaev-fraction range covers the scan of U and J_H"

/-- a row of the relaxed two-site table of the d-five compounds. -/
private def d5Row (compound : String) (noMeasurement : Bool)
    (angle j k g gp j2 j3 f lo hi : Rat) : KitaevExchangeSet :=
  { compound := compound, structureSource := .relaxedPBEsolUSOC, cluster := .twoSite,
    ligandExchange := false, bridgeAngleDeg := angle, jMeV := j, kMeV := k,
    gammaMeV := g, gammaPrimeMeV := gp, j2MeV := j2, j3MeV := j3,
    kitaevFraction := f, kitaevFractionLow := lo, kitaevFractionHigh := hi,
    kitaevFractionWithoutLigandExchange := none,
    noPublishedMeasurement := noMeasurement, undetermined := false, poorWannierFit := false,
    method := d5Method }

/-- how the cobalt couplings were obtained. -/
private def coMethod : String :=
  "this paper: PBE structure; Wannier model of the five d orbitals per ion and two-site clusters with the spherical Slater interaction on the full d shell; Goodenough-Kanamori exchange through the ligands of the cited Winter et al. added on the edge-sharing bonds and projected on the full single-ion doublet; means over the nearest-neighbour bonds, central parameters; the Kitaev-fraction range includes the two other projections of the ligand exchange"

/-- a row of the edge-sharing part of the cobalt table. -/
private def coRow (compound : String) (noMeasurement undet poorFit : Bool)
    (angle j k g gp j2 j3 fd f lo hi : Rat) : KitaevExchangeSet :=
  { compound := compound, structureSource := .pbeDatabase, cluster := .twoSite,
    ligandExchange := true, bridgeAngleDeg := angle, jMeV := j, kMeV := k,
    gammaMeV := g, gammaPrimeMeV := gp, j2MeV := j2, j3MeV := j3,
    kitaevFraction := f, kitaevFractionLow := lo, kitaevFractionHigh := hi,
    kitaevFractionWithoutLigandExchange := some fd,
    noPublishedMeasurement := noMeasurement, undetermined := undet, poorWannierFit := poorFit,
    method := coMethod }

/-- Na3Li(IrO3)2, relaxed, two-site. -/
def R7374088a1199fd9b : Record KitaevExchangeSet :=
  { value := d5Row "Na3Li(IrO3)2" false 98.2 (-0.08) (-21.43) 3.20 (-1.59) (-0.78) 0.37 0.97 0.97 0.97,
    intake := arXiv_2612_28161_intake }

/-- beta-Na2IrO3, relaxed, two-site. -/
def Rc6d69fd3e8e28933 : Record KitaevExchangeSet :=
  { value := d5Row "beta-Na2IrO3" false 100.8 0.72 (-27.86) (-4.60) (-3.66) (-0.81) 0.48 0.95 0.94 0.95,
    intake := arXiv_2612_28161_intake }

/-- Na3Li(RhO3)2, relaxed, two-site. -/
def R82468d04522d10f8 : Record KitaevExchangeSet :=
  { value := d5Row "Na3Li(RhO3)2" true 98.3 0.25 (-11.98) (-1.39) (-2.37) (-0.72) 0.49 0.94 0.93 0.95,
    intake := arXiv_2612_28161_intake }

/-- alpha-Na2IrO3, relaxed, two-site. -/
def R3a33662051bcac4e : Record KitaevExchangeSet :=
  { value := d5Row "alpha-Na2IrO3" false 100.4 2.44 (-28.51) (-4.39) (-5.65) (-1.08) 1.28 0.93 0.92 0.94,
    intake := arXiv_2612_28161_intake }

/-- RuBr3, relaxed, two-site. -/
def R69bd5cb20687e5ea : Record KitaevExchangeSet :=
  { value := d5Row "RuBr3" false 94.4 (-0.82) (-12.86) 1.87 (-3.05) (-0.57) 0.97 0.92 0.91 0.93,
    intake := arXiv_2612_28161_intake }

/-- alpha-Li2RhO3, relaxed, two-site. -/
def R9e15ffafc369b45d : Record KitaevExchangeSet :=
  { value := d5Row "alpha-Li2RhO3" false 94.5 (-0.43) (-10.20) 2.27 (-1.73) (-0.57) 0.75 0.92 0.91 0.93,
    intake := arXiv_2612_28161_intake }

/-- K2Mg(RhO3)2, relaxed, two-site. -/
def R4b9901b28b2909fe : Record KitaevExchangeSet :=
  { value := d5Row "K2Mg(RhO3)2" true 99.0 2.20 (-8.16) (-0.78) 1.12 (-0.61) 0.72 0.89 0.84 0.92,
    intake := arXiv_2612_28161_intake }

/-- RuI3, relaxed, two-site. -/
def Re890eb95c7c85de5 : Record KitaevExchangeSet :=
  { value := d5Row "RuI3" false 94.8 0.54 (-9.39) (-1.54) (-2.62) (-1.01) 0.92 0.89 0.86 0.90,
    intake := arXiv_2612_28161_intake }

/-- alpha-RuCl3, relaxed, two-site. -/
def Ra2a99efcd5d135f1 : Record KitaevExchangeSet :=
  { value := d5Row "alpha-RuCl3" false 95.0 (-1.54) (-15.57) 3.72 (-3.86) (-0.39) 0.83 0.88 0.87 0.90,
    intake := arXiv_2612_28161_intake }

/-- beta-Li2RhO3, relaxed, two-site. -/
def R1075db05c69d32ed : Record KitaevExchangeSet :=
  { value := d5Row "beta-Li2RhO3" true 94.0 (-0.95) (-8.64) 2.31 (-1.28) (-0.46) 0.43 0.87 0.86 0.89,
    intake := arXiv_2612_28161_intake }

/-- K2Ca(RhO3)2, relaxed, two-site. -/
def Rf45ef92c3db34440 : Record KitaevExchangeSet :=
  { value := d5Row "K2Ca(RhO3)2" true 101.8 (-1.93) (-21.67) (-7.80) (-4.92) (-0.72) 2.07 0.83 0.81 0.85,
    intake := arXiv_2612_28161_intake }

/-- Ag3LiIr2O6, relaxed, two-site. -/
def R8bb02a00f3f69bb0 : Record KitaevExchangeSet :=
  { value := d5Row "Ag3LiIr2O6" false 98.3 4.63 (-11.92) 0.61 (-4.72) 1.14 0.31 0.76 0.67 0.80,
    intake := arXiv_2612_28161_intake }

/-- alpha-Na2RhO3, relaxed, two-site. -/
def R5dc40a4422d29a8f : Record KitaevExchangeSet :=
  { value := d5Row "alpha-Na2RhO3" true 100.4 (-2.12) (-14.11) (-6.11) (-6.62) (-1.09) 1.05 0.69 0.68 0.71,
    intake := arXiv_2612_28161_intake }

/-- beta-Na2RhO3, relaxed, two-site. -/
def Re8cbdc5f049afca0 : Record KitaevExchangeSet :=
  { value := d5Row "beta-Na2RhO3" true 100.9 (-1.82) (-7.53) (-3.75) (-2.25) (-0.68) 0.25 0.55 0.49 0.57,
    intake := arXiv_2612_28161_intake }

/-- Cu3LiRh2O6, relaxed, two-site. -/
def R874d8a2a1d49432e : Record KitaevExchangeSet :=
  { value := d5Row "Cu3LiRh2O6" true 97.7 (-0.94) (-2.82) (-1.45) (-3.09) 1.00 0.47 0.37 0.35 0.37,
    intake := arXiv_2612_28161_intake }

/-- K3Na(RhO3)2, relaxed, two-site. -/
def R7b6e7295bfa8695e : Record KitaevExchangeSet :=
  { value := d5Row "K3Na(RhO3)2" true 103.1 (-5.80) (-10.21) (-9.72) (-7.70) (-1.31) 0.49 0.36 0.35 0.36,
    intake := arXiv_2612_28161_intake }

/-- alpha-Li2IrO3, relaxed, two-site. -/
def Rc7391cf9a2323815 : Record KitaevExchangeSet :=
  { value := d5Row "alpha-Li2IrO3" false 94.1 (-5.41) (-10.03) 12.60 (-1.22) (-0.60) 0.87 0.35 0.34 0.36,
    intake := arXiv_2612_28161_intake }

/-- Ag3LiRh2O6, relaxed, two-site. -/
def R78a2cfd381a9a289 : Record KitaevExchangeSet :=
  { value := d5Row "Ag3LiRh2O6" false 98.5 (-0.57) (-3.85) (-2.98) (-4.61) 1.07 0.66 0.32 0.31 0.32,
    intake := arXiv_2612_28161_intake }

/-- Na2Mg(RhO3)2, relaxed, two-site. -/
def Rfd60409fafeaf0d7 : Record KitaevExchangeSet :=
  { value := d5Row "Na2Mg(RhO3)2" true 96.6 2.48 (-1.93) 2.93 0.41 (-0.63) 1.15 0.21 0.18 0.26,
    intake := arXiv_2612_28161_intake }

/-- beta-Li2IrO3, relaxed, two-site. -/
def Rba02055f7b7259b7 : Record KitaevExchangeSet :=
  { value := d5Row "beta-Li2IrO3" false 93.8 (-6.14) (-7.19) 13.66 (-0.88) (-0.48) 0.75 0.21 0.20 0.22,
    intake := arXiv_2612_28161_intake }

/-- NaAg3(RhO3)2, relaxed, two-site. -/
def R20064342950324d9 : Record KitaevExchangeSet :=
  { value := d5Row "NaAg3(RhO3)2" true 101.3 (-9.41) (-4.20) (-10.04) (-11.78) 0.45 0.81 0.05 0.05 0.05,
    intake := arXiv_2612_28161_intake }

/-- the d-five compounds of the relaxed two-site table, in table order. -/
def arXiv_2612_28161_d5Relaxed : List KitaevExchangeSet :=
  [R7374088a1199fd9b.value, Rc6d69fd3e8e28933.value, R82468d04522d10f8.value,
   R3a33662051bcac4e.value, R69bd5cb20687e5ea.value, R9e15ffafc369b45d.value,
   R4b9901b28b2909fe.value, Re890eb95c7c85de5.value, Ra2a99efcd5d135f1.value,
   R1075db05c69d32ed.value, Rf45ef92c3db34440.value, R8bb02a00f3f69bb0.value,
   R5dc40a4422d29a8f.value, Re8cbdc5f049afca0.value, R874d8a2a1d49432e.value,
   R7b6e7295bfa8695e.value, Rc7391cf9a2323815.value, R78a2cfd381a9a289.value,
   Rfd60409fafeaf0d7.value, Rba02055f7b7259b7.value, R20064342950324d9.value]

/-- PbCo2F6, edge-sharing, PBE structure, with ligand exchange. -/
def R56ced11cfdea9e40 : Record KitaevExchangeSet :=
  { value := coRow "PbCo2F6" true true false 99.4 (-0.19) (-0.42) 0.22 0.14 0.10 0.02 0.03 0.61 0.07 0.82,
    intake := arXiv_2612_28161_intake }

/-- BaCo2F6, edge-sharing, PBE structure, with ligand exchange. -/
def Re704f5aeecb874e2 : Record KitaevExchangeSet :=
  { value := coRow "BaCo2F6" true true false 99.8 0.66 (-0.76) 0.40 (-0.18) 0.04 0.01 0.05 0.48 0.19 0.69,
    intake := arXiv_2612_28161_intake }

/-- Co2P2O7, edge-sharing, PBE structure, with ligand exchange. -/
def R9a9bcf8728d1a355 : Record KitaevExchangeSet :=
  { value := coRow "Co2P2O7" true false false 101.9 0.50 (-1.59) 0.25 (-0.24) 0.04 0.73 0.37 0.38 0.26 0.47,
    intake := arXiv_2612_28161_intake }

/-- Co2As2O7, edge-sharing, PBE structure, with ligand exchange. -/
def R94e933c71170e306 : Record KitaevExchangeSet :=
  { value := coRow "Co2As2O7" true false false 104.0 5.48 (-0.81) (-1.95) (-1.37) 0.23 0.42 0.25 0.26 0.24 0.32,
    intake := arXiv_2612_28161_intake }

/-- CoAgF3, edge-sharing, PBE structure, with ligand exchange. -/
def Rf2f087eb007b34c1 : Record KitaevExchangeSet :=
  { value := coRow "CoAgF3" true true false 99.8 1.19 (-0.63) 0.65 0.17 0.20 0.17 0.04 0.16 0.09 0.54,
    intake := arXiv_2612_28161_intake }

/-- Li2Co2TeO6, edge-sharing, PBE structure, with ligand exchange. -/
def R6a6c1540f380b68e : Record KitaevExchangeSet :=
  { value := coRow "Li2Co2TeO6" true true false 91.6 (-1.88) (-0.68) 0.72 0.54 0.17 3.26 0.15 0.14 0.02 0.39,
    intake := arXiv_2612_28161_intake }

/-- Li3Co2TaO6, edge-sharing, PBE structure, with ligand exchange. -/
def R1d1edbbef33e15a1 : Record KitaevExchangeSet :=
  { value := coRow "Li3Co2TaO6" true false false 90.3 (-12.25) 3.54 4.97 2.07 0.23 2.25 0.17 0.07 0.04 0.07,
    intake := arXiv_2612_28161_intake }

/-- Na2Co2TeO6, edge-sharing, PBE structure, with ligand exchange. -/
def Rc688367d020114e0 : Record KitaevExchangeSet :=
  { value := coRow "Na2Co2TeO6" false false false 92.3 (-2.25) (-0.55) 0.83 0.67 0.26 3.34 0.07 0.07 0.02 0.15,
    intake := arXiv_2612_28161_intake }

/-- SrCo2F6, edge-sharing, PBE structure, with ligand exchange. -/
def R8704be7a6e4066cd : Record KitaevExchangeSet :=
  { value := coRow "SrCo2F6" true true false 98.4 (-0.74) (-0.27) 0.65 0.19 0.03 0.02 0.02 0.07 0.00 0.57,
    intake := arXiv_2612_28161_intake }

/-- CoTiO3, edge-sharing, PBE structure, with ligand exchange. -/
def R46ff15f92eefbe77 : Record KitaevExchangeSet :=
  { value := coRow "CoTiO3" false false false 90.1 (-6.04) 1.84 3.19 1.19 0.45 0.16 0.32 0.07 0.03 0.09,
    intake := arXiv_2612_28161_intake }

/-- Na3Co2TaO6, edge-sharing, PBE structure, with ligand exchange. -/
def Ra99ebe79af456917 : Record KitaevExchangeSet :=
  { value := coRow "Na3Co2TaO6" true false false 91.8 (-8.09) 2.10 3.58 1.63 0.22 2.14 0.16 0.05 0.02 0.09,
    intake := arXiv_2612_28161_intake }

/-- BaCo2(PO4)2, edge-sharing, PBE structure, with ligand exchange. -/
def R7762c2a7c5e8085d : Record KitaevExchangeSet :=
  { value := coRow "BaCo2(PO4)2" false false false 84.1 (-11.84) 2.85 2.39 1.80 0.21 3.12 0.07 0.05 0.03 0.05,
    intake := arXiv_2612_28161_intake }

/-- BaCo2(AsO4)2, edge-sharing, PBE structure, with ligand exchange. -/
def R64c39786c3218f0c : Record KitaevExchangeSet :=
  { value := coRow "BaCo2(AsO4)2" false false false 88.2 (-9.98) 2.37 2.83 1.41 0.28 3.79 0.07 0.04 0.03 0.04,
    intake := arXiv_2612_28161_intake }

/-- KCoGe2O5F, edge-sharing, PBE structure, with ligand exchange. -/
def Ra209e9bce2b49a6a : Record KitaevExchangeSet :=
  { value := coRow "KCoGe2O5F" true true false 100.9 1.47 0.40 1.30 1.54 0.25 0.05 0.06 0.04 0.02 0.79,
    intake := arXiv_2612_28161_intake }

/-- CoTeO3, edge-sharing, PBE structure, with ligand exchange. -/
def R85f21a1223ef1a1f : Record KitaevExchangeSet :=
  { value := coRow "CoTeO3" true false false 90.8 (-2.59) 0.86 1.39 0.77 2.67 2.58 0.05 0.03 0.00 0.09,
    intake := arXiv_2612_28161_intake }

/-- Li3Co2SbO6, edge-sharing, PBE structure, with ligand exchange. -/
def R3d191e23d4dee249 : Record KitaevExchangeSet :=
  { value := coRow "Li3Co2SbO6" false false false 91.1 (-5.89) 0.87 2.29 1.39 0.08 2.19 0.06 0.03 0.01 0.06,
    intake := arXiv_2612_28161_intake }

/-- Ag2Co2TeO6, edge-sharing, PBE structure, with ligand exchange. -/
def R859d0a08e1854f96 : Record KitaevExchangeSet :=
  { value := coRow "Ag2Co2TeO6" true false false 94.1 (-1.82) (-0.05) 0.57 0.41 0.48 3.27 0.01 0.01 0.01 0.03,
    intake := arXiv_2612_28161_intake }

/-- HgCo2F6, edge-sharing, PBE structure, with ligand exchange. -/
def Rcc5c612e507504e7 : Record KitaevExchangeSet :=
  { value := coRow "HgCo2F6" true false true 98.9 1.06 (-0.16) (-0.25) (-0.70) 0.37 0.65 0.00 0.01 0.00 0.02,
    intake := arXiv_2612_28161_intake }

/-- Na3Co2BiO6, edge-sharing, PBE structure, with ligand exchange. -/
def R7c6ff1bd26d76a07 : Record KitaevExchangeSet :=
  { value := coRow "Na3Co2BiO6" true false false 94.8 (-10.30) (-0.31) 3.46 3.28 0.02 1.53 0.08 0.01 0.00 0.03,
    intake := arXiv_2612_28161_intake }

/-- Ag3Co2SbO6, edge-sharing, PBE structure, with ligand exchange. -/
def R4d11b4b8804dc0c5 : Record KitaevExchangeSet :=
  { value := coRow "Ag3Co2SbO6" false false false 95.6 (-1.47) (-0.31) 0.49 0.41 0.46 3.11 0.01 0.01 0.00 0.03,
    intake := arXiv_2612_28161_intake }

/-- CaCo2F6, edge-sharing, PBE structure, with ligand exchange. -/
def R67b1275921891701 : Record KitaevExchangeSet :=
  { value := coRow "CaCo2F6" true false false 97.0 (-2.33) 0.22 1.11 0.66 0.02 0.05 0.18 0.01 0.00 0.03,
    intake := arXiv_2612_28161_intake }

/-- AlCo2SbO6, edge-sharing, PBE structure, with ligand exchange. -/
def R81608fadfc6babd1 : Record KitaevExchangeSet :=
  { value := coRow "AlCo2SbO6" true false false 90.1 (-4.06) 0.37 1.50 1.09 0.19 0.70 0.03 0.01 0.00 0.02,
    intake := arXiv_2612_28161_intake }

/-- CoGeO3, edge-sharing, PBE structure, with ligand exchange. -/
def R755ce0d7ae039ce7 : Record KitaevExchangeSet :=
  { value := coRow "CoGeO3" true false false 88.6 (-3.67) 0.24 1.24 1.05 0.32 0.93 0.02 0.00 0.00 0.02,
    intake := arXiv_2612_28161_intake }

/-- Na3Co2SbO6, edge-sharing, PBE structure, with ligand exchange. -/
def R87d052d55a35c559 : Record KitaevExchangeSet :=
  { value := coRow "Na3Co2SbO6" false false false 92.7 (-4.12) 0.23 1.71 1.06 0.16 2.33 0.01 0.00 0.00 0.03,
    intake := arXiv_2612_28161_intake }

/-- the edge-sharing cobalt compounds of the cobalt table, in table order. -/
def arXiv_2612_28161_coEdgeSharing : List KitaevExchangeSet :=
  [R56ced11cfdea9e40.value, Re704f5aeecb874e2.value, R9a9bcf8728d1a355.value,
   R94e933c71170e306.value, Rf2f087eb007b34c1.value, R6a6c1540f380b68e.value,
   R1d1edbbef33e15a1.value, Rc688367d020114e0.value, R8704be7a6e4066cd.value,
   R46ff15f92eefbe77.value, Ra99ebe79af456917.value, R7762c2a7c5e8085d.value,
   R64c39786c3218f0c.value, Ra209e9bce2b49a6a.value, R85f21a1223ef1a1f.value,
   R3d191e23d4dee249.value, R859d0a08e1854f96.value, Rcc5c612e507504e7.value,
   R7c6ff1bd26d76a07.value, R4d11b4b8804dc0c5.value, R67b1275921891701.value,
   R81608fadfc6babd1.value, R755ce0d7ae039ce7.value, R87d052d55a35c559.value]

/-- Na3Li(RhO3)2 in its relaxed structure, two-site against six-site clusters. -/
def R91b1c365bf279725 : Record ClusterSizeComparison :=
  { value :=
      { compound := "Na3Li(RhO3)2", structureSource := .relaxedPBEsolUSOC,
        kTwoSiteMeV := -12.0, kSixSiteMeV := -8.1, j3TwoSiteMeV := 0.5, j3SixSiteMeV := 2.8,
        kitaevFractionTwoSite := 0.94, kitaevFractionSixSite := 0.84,
        method := "this paper: central parameters; six-site nearest-neighbour couplings from the bridge cluster, longer-range couplings from the hexagon" },
    intake := arXiv_2612_28161_intake }

/-- alpha-RuCl3 in its measured structure, two-site against six-site clusters. -/
def R42a57dde4720f233 : Record ClusterSizeComparison :=
  { value :=
      { compound := "alpha-RuCl3", structureSource := .measured,
        kTwoSiteMeV := -10.1, kSixSiteMeV := -7.9, j3TwoSiteMeV := 0.8, j3SixSiteMeV := 2.8,
        kitaevFractionTwoSite := 0.66, kitaevFractionSixSite := 0.55,
        method := "this paper: central parameters; refined single-crystal structure of the cited Cao et al.; six-site nearest-neighbour couplings from the bridge cluster, longer-range couplings from the hexagon" },
    intake := arXiv_2612_28161_intake }

/-- ground state of the rhodate's six-site spin model by exact diagonalization. -/
def Red977c6c010568da : Record SpinModelGroundState :=
  { value :=
      { compound := rhodateName, structureSource := .relaxedPBEsolUSOC, clusterSites := 24,
        couplings := "six-site couplings averaged over the bonds",
        order := .zigzag, hexagonFlux := some (-0.18), spinLiquidExitScale := 0.13,
        method := "this paper: Lanczos diagonalization on the periodic hexagonal cluster; couplings other than K multiplied by t from the Kitaev model; t_c at the peak of the fidelity susceptibility" },
    intake := arXiv_2612_28161_intake }

/-- ground state of the ruthenium chloride six-site spin model (measured structure)
    by exact diagonalization. The zigzag statement covers the three compounds solved
    without naming the chloride's structure. -/
def R19744168e2f5b4ea : Record SpinModelGroundState :=
  { value :=
      { compound := rutheniumChlorideName, structureSource := .measured, clusterSites := 24,
        couplings := "six-site couplings averaged over the bonds; measured structure",
        order := .zigzag, hexagonFlux := none, spinLiquidExitScale := 0.07,
        method := "this paper: Lanczos diagonalization on the periodic hexagonal cluster; couplings other than K multiplied by t from the Kitaev model; t_c at the peak of the fidelity susceptibility" },
    intake := arXiv_2612_28161_intake }

/-- position of the rhodate relative to the convex hull of Alexandria. -/
def R439f2a24f0a179fb : Record HullPosition :=
  { value := { compound := rhodateName, hull := "PBE convex hull of the Alexandria database", onHull := true },
    intake := arXiv_2612_28161_intake }

/-- synthesis status of the rhodate. -/
def R23f8be6b409c3b3d : Record SynthesisReport :=
  { value := { compound := rhodateName, reportedSynthesized := false,
               basis := "to the best of the authors' knowledge" },
    intake := arXiv_2612_28161_intake }

/-- band gap of the rhodate with U and spin-orbit coupling. -/
def Rcc9fced8d25e969d : Record ComputedBandGap :=
  { value := { compound := rhodateName,
               method := "this paper: PBEsol with a Hubbard U on the metal d shell and spin-orbit coupling, relaxed structure",
               magneticOrder := .zigzag, gapEV := 0.49 },
    intake := arXiv_2612_28161_intake }

/-- overlap of the rhodate's single-ion ground doublet with the ideal j_eff doublet. -/
def R2772148e6e62faca : Record DoubletOverlap :=
  { value := { compound := rhodateName, model := "single-ion part of the Wannier model of this paper",
               reference := "ideal j_eff one-half Kramers doublet", overlap := 0.99 },
    intake := arXiv_2612_28161_intake }

/-- the check of the perturbative sign rule for Gamma over the Wannier models. -/
def Ra007f85c3e926972 : Record RuleCheckCount :=
  { value := { rule := "sign of Gamma equals sign of t1 - t3, since t2 is positive, in second-order perturbation theory",
               scope := "the d-five compounds, Wannier models of this paper",
               checked := 21, obeying := 21 },
    intake := arXiv_2612_28161_intake }

/-- the bridge angle at which the xy–xy hopping changes sign. -/
def R7deee066a4a16bdb : Record HoppingSignChangeAngle :=
  { value := { hopping := "t3, between the xy orbitals of neighbouring metal ions: a negative direct part across the shared edge plus a part through the ligands that vanishes at a right angle and grows as the angle opens",
               scope := "the d-five honeycomb compounds",
               angle := { value := (97 : Rat), unit := "degrees", approximate := true },
               method := "this paper: Wannier models of non-magnetic PBE" },
    intake := arXiv_2612_28161_intake }

/-- the energy cost of exchanging a honeycomb-layer Li with a Na of the neighbouring layer in the rhodate. -/
def Rd5ae86f33713346e : Record DefectPairEnergyRange :=
  { value := { material := rhodateName,
               defect := "Li of the honeycomb layer exchanged with a Na of the neighbouring Na layer (antisite pair)",
               lowEV := 0.55, highEV := 0.58,
               method := "this paper: supercell with atoms relaxed at fixed cell with PBEsol+U, energy against the ordered supercell, for the nearest and for the farthest Na; which end of the range belongs to which pair is not stated" },
    intake := arXiv_2612_28161_intake }

/-- equilibrium fraction of hexagon centres of the rhodate that hold a Na. -/
def R183181c164dba04f : Record EquilibriumDefectFraction :=
  { value := { material := rhodateName, defect := "Na on a hexagon centre of the honeycomb layer",
               temperatureK := 1000,
               fraction := { value := (6 : Rat), unit := "percent of the hexagon centres", approximate := true },
               method := "this paper: configurational entropy of one Li site and three Na sites per formula unit against the energy of the farther antisite pair" },
    intake := arXiv_2612_28161_intake }

/-- couplings of the rhodate cell with one antisite pair against the ordered cell. -/
def Rc8b4cef6fb5a3d8a : Record DefectCellCouplings :=
  { value := { material := rhodateName,
               cell := "supercell with one antisite pair, one hexagon centre in four holding a Na, about four times the equilibrium fraction; Wannier model of the whole cell; compared with the ordered cell relaxed the same way, without spin-orbit coupling",
               bondOpeningDeg := 0.3, gammaOrderedMeV := none, gammaDefectMeV := -1.1,
               gammaPrimeOrderedMeV := -1.4, gammaPrimeDefectMeV := -2.3,
               j3OrderedMeV := 0.5, j3DefectMeV := 0.8,
               kitaevFractionOrdered := 0.85, kitaevFractionDefect := 0.79,
               method := "this paper; the bond values refer to the six bonds around the Na" },
    intake := arXiv_2612_28161_intake }

/-!
Claim 1: Up to now, every candidate material studied in this context orders magnetically, because other exchange couplings compete with the Kitaev coupling K.

No theorem: the sentence is a universal statement about every candidate studied
in the literature and a causal explanation. The paper gives cited examples
(Na2IrO3 and RuCl3 order in zigzag) but no survey of all candidates, so it cannot
be stated over records without changing its meaning.
-/

/-- Claim 2: In the d5 compounds, we found that the off-diagonal coupling Γ is positive when the metal-ligand-metal bridge angle is small, and negative when it is larger than about 98°.

Over every d-five compound of the relaxed two-site table, with the paper's own
bounds: Gamma is positive for all bridge angles below 94.8 degrees (the smallest
angle at which Gamma is negative) and negative for all angles above 98.3 degrees
(the largest angle at which Gamma is positive; it rounds to the stated 98). -/
theorem arXiv_2612_28161_claim_2 :
    ∀ r ∈ arXiv_2612_28161_d5Relaxed,
      (r.bridgeAngleDeg < (94.8 : Rat) → 0 < r.gammaMeV) ∧
      ((98.3 : Rat) < r.bridgeAngleDeg → r.gammaMeV < 0) := by
  decide +kernel

/-- Claim 3: The sign change comes from the hopping between the xy orbitals of neighbouring ions, which changes sign near 97°.

The perturbative rule that the sign of Gamma is the sign of t1 - t3 (t3 being the
xy–xy hopping) holds in every compound checked, and the xy–xy hopping changes sign
at a bridge angle stated as about 97 degrees.
not stated: comes from: the hoppings are not printed; the attribution of the sign change of t1 - t3 to t3 rather than t1 rests on the paper's qualitative argument, with no printed test. -/
theorem arXiv_2612_28161_claim_3 :
    Ra007f85c3e926972.value.obeying = Ra007f85c3e926972.value.checked ∧
    R7deee066a4a16bdb.value.angle.value = (97 : Rat) ∧
    R7deee066a4a16bdb.value.angle.approximate = true := by
  decide +kernel

/-- Claim 4: Incorporating lithium in the honeycomb layer of Na2 IrO3 and Na2 RhO3 closes the bridge angle by about 2° and brings Γ close to zero.

Relaxed two-site values. The bridge angle closes from alpha-Na2RhO3 to the rhodate
and from alpha-Na2IrO3 to the iridate by amounts that round to 2 degrees at whole
degrees. The magnitude of Gamma falls in both cases, and after substitution it is
below one fifth of the magnitude of K. That bound is the one the paper gives for
the small-Gamma compounds at these angles. -/
theorem arXiv_2612_28161_claim_4 :
    WithinHalfUnit (R5dc40a4422d29a8f.value.bridgeAngleDeg - R82468d04522d10f8.value.bridgeAngleDeg) 2 1 ∧
    WithinHalfUnit (R3a33662051bcac4e.value.bridgeAngleDeg - R7374088a1199fd9b.value.bridgeAngleDeg) 2 1 ∧
    absQ R82468d04522d10f8.value.gammaMeV < absQ R5dc40a4422d29a8f.value.gammaMeV ∧
    absQ R7374088a1199fd9b.value.gammaMeV < absQ R3a33662051bcac4e.value.gammaMeV ∧
    absQ R82468d04522d10f8.value.gammaMeV < absQ R82468d04522d10f8.value.kMeV / 5 ∧
    absQ R7374088a1199fd9b.value.gammaMeV < absQ R7374088a1199fd9b.value.kMeV / 5 := by
  decide +kernel

/-- Claim 5: The resulting rhodate Na3 Li(RhO3)2 , which lies on the convex hull but has not yet been synthesized, is a Mott insulator with jeff = 1/2 moments.

The rhodate lies on the PBE convex hull of Alexandria, is not reported as
synthesized, and is insulating: its gap with U and spin-orbit coupling in zigzag
order is positive.
not stated: Mott: the paper gives no test that separates a Mott insulator from other insulators beyond the gap computed with U and spin-orbit coupling.
not stated: jeff = 1/2 moments: the paper reports an overlap of the single-ion doublet with the ideal doublet but gives no threshold for when a doublet counts as j_eff one-half. -/
theorem arXiv_2612_28161_claim_5 :
    R439f2a24f0a179fb.value.onHull = true ∧
    R23f8be6b409c3b3d.value.reportedSynthesized = false ∧
    (0 : Rat) < Rcc9fced8d25e969d.value.gapEV := by
  decide +kernel

/-- Claim 6: Exchanging its Li and Na costs 0.55 eV per pair, and the antisites that form at equilibrium change the couplings little.

The computed cost of the antisite pair starts at 0.55 eV per pair (the range is
0.55 to 0.58), and antisites form at equilibrium (a positive fraction of hexagon
centres holds a Na at the stated temperature).
not stated: little: the paper computes the couplings only for a cell with about four times the equilibrium antisite fraction and gives no criterion for when a change of the couplings counts as little. -/
theorem arXiv_2612_28161_claim_6 :
    Rd5ae86f33713346e.value.lowEV = (0.55 : Rat) ∧
    (0 : Rat) < R183181c164dba04f.value.fraction.value := by
  decide +kernel

/-- Claim 7: The Kitaev fraction of Na3Li(RhO3)2 , the share of K in the couplings, is 0.84 with six-site clusters, against 0.55 for α-RuCl3 in its measured structure. -/
theorem arXiv_2612_28161_claim_7 :
    R91b1c365bf279725.value.structureSource = .relaxedPBEsolUSOC ∧
    R91b1c365bf279725.value.kitaevFractionSixSite = (0.84 : Rat) ∧
    R42a57dde4720f233.value.structureSource = .measured ∧
    R42a57dde4720f233.value.kitaevFractionSixSite = (0.55 : Rat) := by
  decide +kernel

/-- Claim 8: Exact diagonalization on 24 sites gives both compounds a zigzag ground state, but Na3 Li(RhO3)2 has a considerably more robust spin liquid phase.

"Both compounds" are the rhodate and RuCl3 in its measured structure, as in the
preceding claim. Robustness is the paper's measure, the scale t_c at which the
ground state leaves the spin liquid. It is larger for the rhodate.
not stated: considerably: the paper reports the two t_c values but gives no criterion for when a difference in robustness counts as considerable. -/
theorem arXiv_2612_28161_claim_8 :
    Red977c6c010568da.value.clusterSites = 24 ∧
    R19744168e2f5b4ea.value.clusterSites = 24 ∧
    Red977c6c010568da.value.order = .zigzag ∧
    R19744168e2f5b4ea.value.order = .zigzag ∧
    R19744168e2f5b4ea.value.structureSource = .measured ∧
    R19744168e2f5b4ea.value.spinLiquidExitScale < Red977c6c010568da.value.spinLiquidExitScale := by
  decide +kernel

/-- Claim 9: Finally, in the edge-sharing cobaltates the exchange through the ligands makes the Heisenberg coupling ferromagnetic and larger than K.

Negation proved. Read over the edge-sharing cobaltates of the cobalt table, with
the exchange through the ligands included, the sentence says each has a
ferromagnetic J (negative) of magnitude larger than that of K. This fails: some
have an antiferromagnetic J (e.g. Co2As2O7, Co2P2O7, BaCo2F6) or a J smaller in
magnitude than K. The paper's body restricts the statement to most edge-sharing
oxides. -/
theorem arXiv_2612_28161_claim_9 :
    ¬ ∀ r ∈ arXiv_2612_28161_coEdgeSharing, r.jMeV < 0 ∧ absQ r.kMeV < absQ r.jMeV := by
  decide +kernel

end Organum

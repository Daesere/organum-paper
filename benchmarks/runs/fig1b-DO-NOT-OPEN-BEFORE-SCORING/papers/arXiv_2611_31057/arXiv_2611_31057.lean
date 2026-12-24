import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_31057_intake : Intake :=
  { source := "sha256:adfa0fb946f1dbdac515e18e5702caa0ea596fc7b445dd265a685e60497ed706", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+677d2e11455a", submitter := "organum-reader" }

/-- A quantity printed as a central value with separate upper and lower
    uncertainties, `central^{+upper}_{-lower}`, in the unit named by the field
    that holds it. A symmetric `±` value is not this: here the two sides may differ. -/
structure AsymUncValue where
  central : Rat
  upper : Rat
  lower : Rat

/-- The companions of M dwarfs that have a row in Table 4 of arXiv:2611.31057
    ("Key parameters of 13 cold Jupiters and one brown dwarf around M dwarfs with
    robust orbital solutions"). `GJ508_2b` is GJ 508.2b. -/
inductive MDwarfColdCompanion where
  | GJ179b | GJ317b | GJ328b | GJ463b | GJ508_2b | GJ649b | GJ676Ab | GJ676Ac
  | GJ832b | GJ849b | GJ849c | GJ9066c | HIP79431B | HIP88962b
  deriving DecidableEq

/-- The host stars (systems) of the companions in `MDwarfColdCompanion`.
    `GJ508_2` is GJ 508.2. -/
inductive MDwarfColdCompanionHost where
  | GJ179 | GJ317 | GJ328 | GJ463 | GJ508_2 | GJ649 | GJ676A | GJ832 | GJ849
  | GJ9066 | HIP79431 | HIP88962
  deriving DecidableEq

/-- The system each companion belongs to, as named in the paper. -/
def MDwarfColdCompanion.host : MDwarfColdCompanion → MDwarfColdCompanionHost
  | .GJ179b => .GJ179
  | .GJ317b => .GJ317
  | .GJ328b => .GJ328
  | .GJ463b => .GJ463
  | .GJ508_2b => .GJ508_2
  | .GJ649b => .GJ649
  | .GJ676Ab => .GJ676A
  | .GJ676Ac => .GJ676A
  | .GJ832b => .GJ832
  | .GJ849b => .GJ849
  | .GJ849c => .GJ849
  | .GJ9066c => .GJ9066
  | .HIP79431B => .HIP79431
  | .HIP88962b => .HIP88962

/-- Which branch of a joint-fit posterior a solution row belongs to: `unique`
    when one solution is printed, otherwise the prograde (inclination below 90 deg)
    or retrograde (inclination above 90 deg) branch of a degenerate pair. -/
inductive InclinationBranch where
  | unique
  | prograde
  | retrograde

/-- Which absolute astrometry entered a joint fit together with the RVs:
    Hipparcos intermediate astrometric data plus Gaia DR2 and DR3 catalogue
    astrometry, or Gaia DR2 and DR3 only (systems without Hipparcos IAD). -/
inductive JointFitAstrometrySet where
  | hipparcosIADAndGaiaDR2DR3
  | gaiaDR2DR3Only

/-- One printed row of Table 4 of arXiv:2611.31057: the companion's parameters
    from this paper's joint fit of ground-based radial velocities with absolute
    astrometry (`astrometry`), posterior sampled with ptemcee, isotropic
    inclination prior, host mass from the paper's Table 1 with Gaussian
    uncertainty. Mass in Jupiter masses, period in days, semi-major axis in AU,
    inclination in degrees, eccentricity and companion-to-host mass ratio
    dimensionless; each as printed, central value with upper and lower
    uncertainties. -/
structure CompanionJointFitSolution where
  companion : MDwarfColdCompanion
  branch : InclinationBranch
  astrometry : JointFitAstrometrySet
  massMJup : AsymUncValue
  periodDays : AsymUncValue
  semiMajorAxisAU : AsymUncValue
  inclinationDeg : AsymUncValue
  eccentricity : AsymUncValue
  massRatio : AsymUncValue

/-- Table 4 row for GJ 179b (this work). -/
def R1ca2aded4637c8ef : Record CompanionJointFitSolution :=
  { value := { companion := .GJ179b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨0.982, 0.156, 0.128⟩, periodDays := ⟨2318.5, 26.3, 23.9⟩,
               semiMajorAxisAU := ⟨2.449, 0.048, 0.048⟩, inclinationDeg := ⟨133.0, 7.8, 9.9⟩,
               eccentricity := ⟨0.147, 0.033, 0.033⟩, massRatio := ⟨0.0026, 0.0004, 0.0003⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 first row for GJ 317b: the prograde-orbit solution (inclination below 90 deg), Gaia DR2+DR3 with RVs (this work). -/
def R137889879fc74fef : Record CompanionJointFitSolution :=
  { value := { companion := .GJ317b, branch := .prograde, astrometry := .gaiaDR2DR3Only,
               massMJup := ⟨2.855, 0.513, 0.477⟩, periodDays := ⟨695.0, 0.5, 0.3⟩,
               semiMajorAxisAU := ⟨1.156, 0.014, 0.029⟩, inclinationDeg := ⟨37.8, 10.3, 6.9⟩,
               eccentricity := ⟨0.078, 0.007, 0.009⟩, massRatio := ⟨0.0065, 0.0014, 0.0011⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 second row for GJ 317b: the retrograde-orbit solution (inclination above 90 deg), Gaia DR2+DR3 with RVs (this work). -/
def R1d9c57ef95d7137f : Record CompanionJointFitSolution :=
  { value := { companion := .GJ317b, branch := .retrograde, astrometry := .gaiaDR2DR3Only,
               massMJup := ⟨2.316, 0.329, 0.283⟩, periodDays := ⟨695.0, 0.3, 0.3⟩,
               semiMajorAxisAU := ⟨1.154, 0.019, 0.019⟩, inclinationDeg := ⟨130.7, 7.4, 10.1⟩,
               eccentricity := ⟨0.079, 0.008, 0.008⟩, massRatio := ⟨0.0052, 0.0007, 0.0006⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 328b (this work). -/
def R4f54d90974ff6db4 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ328b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨2.310, 0.155, 0.129⟩, periodDays := ⟨3766.8, 17.6, 17.7⟩,
               semiMajorAxisAU := ⟨4.062, 0.045, 0.045⟩, inclinationDeg := ⟨96.9, 13.0, 15.3⟩,
               eccentricity := ⟨0.228, 0.015, 0.015⟩, massRatio := ⟨0.0035, 0.0002, 0.0002⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 first row for GJ 463b: the prograde-orbit solution (this work). -/
def R86ce35bff58b5f39 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ463b, branch := .prograde, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨3.178, 0.279, 0.274⟩, periodDays := ⟨3464.6, 21.8, 20.9⟩,
               semiMajorAxisAU := ⟨3.496, 0.051, 0.051⟩, inclinationDeg := ⟨31.1, 3.2, 2.7⟩,
               eccentricity := ⟨0.138, 0.016, 0.016⟩, massRatio := ⟨0.0064, 0.0005, 0.0005⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 second row for GJ 463b: the retrograde-orbit solution (this work). -/
def R370b8d61fade4e25 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ463b, branch := .retrograde, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨2.919, 0.253, 0.255⟩, periodDays := ⟨3463.6, 20.8, 19.5⟩,
               semiMajorAxisAU := ⟨3.496, 0.052, 0.051⟩, inclinationDeg := ⟨145.8, 3.0, 3.7⟩,
               eccentricity := ⟨0.138, 0.016, 0.016⟩, massRatio := ⟨0.0059, 0.0005, 0.0005⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 508.2b (this work). -/
def R393b1c2e0d253e76 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ508_2b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨5.835, 1.129, 1.090⟩, periodDays := ⟨8591.8, 1333.3, 1259.4⟩,
               semiMajorAxisAU := ⟨6.661, 0.869, 0.825⟩, inclinationDeg := ⟨19.2, 3.4, 2.0⟩,
               eccentricity := ⟨0.530, 0.050, 0.059⟩, massRatio := ⟨0.0105, 0.0015, 0.0015⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 649b (this work). -/
def R0b9d44a59039b8d2 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ649b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨0.835, 0.223, 0.212⟩, periodDays := ⟨600.3, 1.5, 1.5⟩,
               semiMajorAxisAU := ⟨1.116, 0.014, 0.015⟩, inclinationDeg := ⟨18.4, 7.4, 4.0⟩,
               eccentricity := ⟨0.118, 0.040, 0.040⟩, massRatio := ⟨0.0016, 0.0004, 0.0004⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 676Ab (this work). -/
def Rc30cef427b15f26b : Record CompanionJointFitSolution :=
  { value := { companion := .GJ676Ab, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨5.353, 0.244, 0.232⟩, periodDays := ⟨1052.9, 0.6, 0.6⟩,
               semiMajorAxisAU := ⟨1.737, 0.019, 0.019⟩, inclinationDeg := ⟨125.1, 3.0, 3.3⟩,
               eccentricity := ⟨0.316, 0.004, 0.004⟩, massRatio := ⟨0.0082, 0.0003, 0.0003⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 676Ac (this work). -/
def Ra423b4d7b8515abf : Record CompanionJointFitSolution :=
  { value := { companion := .GJ676Ac, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨9.254, 0.358, 0.360⟩, periodDays := ⟨11038.6, 1059.0, 720.6⟩,
               semiMajorAxisAU := ⟨8.361, 0.532, 0.377⟩, inclinationDeg := ⟨113.3, 3.7, 4.6⟩,
               eccentricity := ⟨0.137, 0.047, 0.037⟩, massRatio := ⟨0.0141, 0.0005, 0.0005⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 832b (this work). -/
def R4ac994f99020b311 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ832b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨0.938, 0.038, 0.038⟩, periodDays := ⟨3736.7, 13.1, 13.2⟩,
               semiMajorAxisAU := ⟨3.580, 0.053, 0.056⟩, inclinationDeg := ⟨54.1, 2.1, 2.0⟩,
               eccentricity := ⟨0.013, 0.013, 0.009⟩, massRatio := ⟨0.0020, 0.0001, 0.0001⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 849b (this work). -/
def Rbea568b2e91392c8 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ849b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨0.929, 0.056, 0.037⟩, periodDays := ⟨1921.6, 4.3, 4.3⟩,
               semiMajorAxisAU := ⟨2.338, 0.034, 0.035⟩, inclinationDeg := ⟨89.7, 13.5, 16.0⟩,
               eccentricity := ⟨0.048, 0.012, 0.012⟩, massRatio := ⟨0.0019, 0.0001, 0.0001⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for GJ 849c (this work). -/
def R748b43c36856e893 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ849c, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨0.947, 0.086, 0.054⟩, periodDays := ⟨5873.0, 93.4, 86.6⟩,
               semiMajorAxisAU := ⟨4.926, 0.090, 0.087⟩, inclinationDeg := ⟨93.3, 17.3, 19.6⟩,
               eccentricity := ⟨0.058, 0.024, 0.022⟩, massRatio := ⟨0.0020, 0.0002, 0.0001⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 first row for GJ 9066c: the prograde-orbit solution, Gaia DR2+DR3 with RVs (this work). -/
def Ra4a7f6260ba0e930 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ9066c, branch := .prograde, astrometry := .gaiaDR2DR3Only,
               massMJup := ⟨0.296, 0.128, 0.075⟩, periodDays := ⟨769.4, 3.9, 2.9⟩,
               semiMajorAxisAU := ⟨0.875, 0.035, 0.040⟩, inclinationDeg := ⟨46.5, 28.0, 16.2⟩,
               eccentricity := ⟨0.467, 0.070, 0.076⟩, massRatio := ⟨0.0019, 0.0008, 0.0005⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 second row for GJ 9066c: the retrograde-orbit solution, Gaia DR2+DR3 with RVs (this work). -/
def R8dc2c765cfb53b44 : Record CompanionJointFitSolution :=
  { value := { companion := .GJ9066c, branch := .retrograde, astrometry := .gaiaDR2DR3Only,
               massMJup := ⟨0.404, 0.169, 0.129⟩, periodDays := ⟨769.4, 3.8, 3.0⟩,
               semiMajorAxisAU := ⟨0.874, 0.037, 0.041⟩, inclinationDeg := ⟨148.6, 9.9, 18.0⟩,
               eccentricity := ⟨0.461, 0.067, 0.075⟩, massRatio := ⟨0.0026, 0.0011, 0.0008⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for HIP 79431B (this work). -/
def R16402714b8e03201 : Record CompanionJointFitSolution :=
  { value := { companion := .HIP79431B, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨31.321, 8.459, 9.653⟩, periodDays := ⟨109.919, 0.008, 0.008⟩,
               semiMajorAxisAU := ⟨0.358, 0.005, 0.006⟩, inclinationDeg := ⟨176.3, 0.8, 1.6⟩,
               eccentricity := ⟨0.332, 0.010, 0.010⟩, massRatio := ⟨0.0628, 0.0169, 0.0194⟩ },
    intake := arXiv_2611_31057_intake }

/-- Table 4 row for HIP 88962b (this work). -/
def R1fd27ac6360fcd9d : Record CompanionJointFitSolution :=
  { value := { companion := .HIP88962b, branch := .unique, astrometry := .hipparcosIADAndGaiaDR2DR3,
               massMJup := ⟨4.830, 0.630, 0.517⟩, periodDays := ⟨7054.9, 693.3, 482.3⟩,
               semiMajorAxisAU := ⟨6.154, 0.461, 0.396⟩, inclinationDeg := ⟨90.7, 22.1, 23.1⟩,
               eccentricity := ⟨0.718, 0.032, 0.029⟩, massRatio := ⟨0.0074, 0.0008, 0.0005⟩ },
    intake := arXiv_2611_31057_intake }

/-- All Table 4 solution rows of this paper. -/
def jointFitSolutions : List CompanionJointFitSolution :=
  [R1ca2aded4637c8ef.value, R137889879fc74fef.value, R1d9c57ef95d7137f.value,
   R4f54d90974ff6db4.value, R86ce35bff58b5f39.value, R370b8d61fade4e25.value,
   R393b1c2e0d253e76.value, R0b9d44a59039b8d2.value, Rc30cef427b15f26b.value,
   Ra423b4d7b8515abf.value, R4ac994f99020b311.value, Rbea568b2e91392c8.value,
   R748b43c36856e893.value, Ra4a7f6260ba0e930.value, R8dc2c765cfb53b44.value,
   R16402714b8e03201.value, R1fd27ac6360fcd9d.value]

/-- The paper's operational limit for a robust orbital solution: both the upper
    and the lower inclination uncertainty must be smaller than this many degrees
    (Section 5 of the paper). -/
def robustInclinationUncertaintyLimitDeg : Rat := 30

/-- The paper's robustness test: both inclination uncertainties of a solution
    row are below `robustInclinationUncertaintyLimitDeg`. -/
def CompanionJointFitSolution.robust (s : CompanionJointFitSolution) : Bool :=
  decide (s.inclinationDeg.upper < robustInclinationUncertaintyLimitDeg) &&
  decide (s.inclinationDeg.lower < robustInclinationUncertaintyLimitDeg)

/-- Lower end, in Jupiter masses, of the giant-planet mass range the paper uses
    to select planets (sample criterion (3)). -/
def giantPlanetMassLowerMJup : Rat := 0.2

/-- Upper end, in Jupiter masses, of the giant-planet mass range the paper uses
    to select planets (sample criterion (3)) and to define the comparison samples
    of Section 6.2. -/
def giantPlanetMassUpperMJup : Rat := 13.6

/-- Whether a mass in Jupiter masses lies in the paper's giant-planet range. -/
def inGiantPlanetMassRange (m : Rat) : Bool :=
  decide (giantPlanetMassLowerMJup ≤ m) && decide (m ≤ giantPlanetMassUpperMJup)

/-- The Table 4 rows whose central companion mass lies in the paper's
    giant-planet mass range. -/
def planetSolutions : List CompanionJointFitSolution :=
  jointFitSolutions.filter (fun s => inGiantPlanetMassRange s.massMJup.central)

/-- Boolean membership in a list. -/
private def memList {α : Type} [DecidableEq α] (a : α) : List α → Bool
  | [] => false
  | b :: bs => if a = b then true else memList a bs

/-- A list with repeated entries removed. -/
private def dedupList {α : Type} [DecidableEq α] : List α → List α
  | [] => []
  | a :: as => if memList a as then dedupList as else a :: dedupList as

/-- Whether a value reported in earlier work is a minimum mass `M_p sin i`
    (from radial velocities alone) or an absolute (true) mass. -/
inductive ReportedMassKind where
  | minimumMass
  | absoluteMass
  deriving DecidableEq

/-- A mass value in Jupiter masses as printed: `c ± e`, `c^{+u}_{-l}`, or
    "about v". -/
inductive StatedMassValue where
  | plusMinus (central err : Rat)
  | asymmetric (central upper lower : Rat)
  | approximately (v : Rat)

/-- The nominal (central or approximate) value of a stated mass. -/
def StatedMassValue.nominal : StatedMassValue → Rat
  | .plusMinus c _ => c
  | .asymmetric c _ _ => c
  | .approximately v => v

/-- A companion mass from earlier work, as this paper reports it when reviewing
    the literature: which companion, whether minimum or absolute mass, the value in
    Jupiter masses, and the cited work(s) by citation key. -/
structure CitedCompanionMass where
  companion : MDwarfColdCompanion
  kind : ReportedMassKind
  massMJup : StatedMassValue
  citedWork : String

/-- GJ 328b minimum mass from Robertson et al. (2013), as reported in this paper. -/
def R4074061613ee645a : Record CitedCompanionMass :=
  { value := { companion := .GJ328b, kind := .minimumMass, massMJup := .plusMinus 2.30 0.13,
               citedWork := "Robertson2013" },
    intake := arXiv_2611_31057_intake }

/-- GJ 328b minimum mass from Pinamonti et al. (2023), as reported in this paper. -/
def Rb95260bd9e077a4c : Record CitedCompanionMass :=
  { value := { companion := .GJ328b, kind := .minimumMass, massMJup := .plusMinus 2.51 0.23,
               citedWork := "Pinamonti2023" },
    intake := arXiv_2611_31057_intake }

/-- GJ 649b minimum mass from Johnson et al. (2010), as reported in this paper. -/
def R93e1a37db0909b87 : Record CitedCompanionMass :=
  { value := { companion := .GJ649b, kind := .minimumMass, massMJup := .plusMinus 0.328 0.032,
               citedWork := "Johnson2010" },
    intake := arXiv_2611_31057_intake }

/-- GJ 649b minimum mass from Rosenthal et al. (2021), as reported in this paper. -/
def R4c73a7cf90f592f4 : Record CitedCompanionMass :=
  { value := { companion := .GJ649b, kind := .minimumMass, massMJup := .asymmetric 0.275 0.022 0.021,
               citedWork := "Rosenthal2021" },
    intake := arXiv_2611_31057_intake }

/-- GJ 649b minimum mass from Pinamonti et al. (2023), as reported in this paper. -/
def Rd2a7b61e04ca256e : Record CitedCompanionMass :=
  { value := { companion := .GJ649b, kind := .minimumMass, massMJup := .asymmetric 0.258 0.023 0.022,
               citedWork := "Pinamonti2023" },
    intake := arXiv_2611_31057_intake }

/-- GJ 849b approximate minimum mass from the works the paper cites for it. -/
def R1752e85f468cc9a8 : Record CitedCompanionMass :=
  { value := { companion := .GJ849b, kind := .minimumMass, massMJup := .approximately 0.9,
               citedWork := "Butler2006catalog, Bonfils2013, Montet2014, Feng2015, Rosenthal2021, Pinamonti2023" },
    intake := arXiv_2611_31057_intake }

/-- GJ 849c minimum mass from Montet et al. (2014), as reported in this paper. -/
def Rd02a29097d1dc9dc : Record CitedCompanionMass :=
  { value := { companion := .GJ849c, kind := .minimumMass, massMJup := .asymmetric 0.702 0.344 0.203,
               citedWork := "Montet2014" },
    intake := arXiv_2611_31057_intake }

/-- GJ 849c minimum mass from Rosenthal et al. (2021), as reported in this paper. -/
def Re6019e64c9ca9753 : Record CitedCompanionMass :=
  { value := { companion := .GJ849c, kind := .minimumMass, massMJup := .plusMinus 1.079 0.053,
               citedWork := "Rosenthal2021" },
    intake := arXiv_2611_31057_intake }

/-- GJ 849c minimum mass from Pinamonti et al. (2023), as reported in this paper. -/
def Rf1f5ef1cecfeb0b3 : Record CitedCompanionMass :=
  { value := { companion := .GJ849c, kind := .minimumMass, massMJup := .plusMinus 0.99 0.11,
               citedWork := "Pinamonti2023" },
    intake := arXiv_2611_31057_intake }

/-- GJ 9066c approximate minimum mass from Feng et al. (2020), as reported in this paper. -/
def Rd9bbaa2eab630058 : Record CitedCompanionMass :=
  { value := { companion := .GJ9066c, kind := .minimumMass, massMJup := .approximately 0.2,
               citedWork := "Feng2020" },
    intake := arXiv_2611_31057_intake }

/-- GJ 9066c approximate minimum mass from Quirrenbach et al. (2022), as reported in this paper. -/
def R0f3ebe5b9e6e8e53 : Record CitedCompanionMass :=
  { value := { companion := .GJ9066c, kind := .minimumMass, massMJup := .approximately 0.2,
               citedWork := "Quirrenbach2022" },
    intake := arXiv_2611_31057_intake }

/-- HIP 79431B approximate minimum mass from Apps et al. (2010), who reported it
    as a planet, as reported in this paper. -/
def Ree97399fa6681ec8 : Record CitedCompanionMass :=
  { value := { companion := .HIP79431B, kind := .minimumMass, massMJup := .approximately 2.1,
               citedWork := "Apps2010" },
    intake := arXiv_2611_31057_intake }

/-- All earlier-work companion masses recorded from this paper's literature review. -/
def citedCompanionMasses : List CitedCompanionMass :=
  [R4074061613ee645a.value, Rb95260bd9e077a4c.value, R93e1a37db0909b87.value,
   R4c73a7cf90f592f4.value, Rd2a7b61e04ca256e.value, R1752e85f468cc9a8.value,
   Rd02a29097d1dc9dc.value, Re6019e64c9ca9753.value, Rf1f5ef1cecfeb0b3.value,
   Rd9bbaa2eab630058.value, R0f3ebe5b9e6e8e53.value, Ree97399fa6681ec8.value]

/-- The transiting comparison sample of Section 6.1: confirmed transiting giant
    planets around M dwarfs with absolute masses (number of systems), and the
    systems the paper names as lying beyond 0.1 AU. -/
structure TransitMDwarfGiantSample where
  systems : Nat
  namedBeyondTenthAU : List String

/-- The transiting sample: 41 systems, with TOI-1899b and K2-419Ab named as the
    exceptions to semi-major axes within 0.1 AU. -/
def Rdf898a0a21de0c7e : Record TransitMDwarfGiantSample :=
  { value := { systems := 41, namedBeyondTenthAU := ["TOI-1899b", "K2-419Ab"] },
    intake := arXiv_2611_31057_intake }

/-- Two readings of how many of the transiting systems are hot Jupiters (within
    0.1 AU): all except the named exceptions, or only "the majority". -/
inductive HotJupiterCountReading where
  | allButNamedExceptions
  | majorityOnly

/-- The least number of hot Jupiters in the transiting sample under a reading. -/
def TransitMDwarfGiantSample.hotJupiterLowerBound (s : TransitMDwarfGiantSample) :
    HotJupiterCountReading → Nat
  | .allButNamedExceptions => s.systems - s.namedBeyondTenthAU.length
  | .majorityOnly => s.systems / 2 + 1

/-- The transiting hot Jupiters around M stars that the paper names as having
    planet-to-star mass ratios above 4×10^-3 ("only five of them"). -/
structure NamedHighMassRatioHotJupiters where
  planets : List String

/-- The five named transiting hot Jupiters around M stars with mass ratio above 4×10^-3. -/
def R20e642e30fa192a0 : Record NamedHighMassRatioHotJupiters :=
  { value := { planets := ["TOI-4201b", "TIC 46432937b", "TOI-2379b", "TOI-6303b", "TOI-6330b"] },
    intake := arXiv_2611_31057_intake }

/-- The paper's threshold for a high planet-to-star mass ratio, q > 4×10^-3. -/
def highMassRatioThreshold : Rat := (4 : Rat) / (10 * 10 * 10)

/-- A p-value as printed: a decimal, or mantissa × 10^exponent. -/
inductive StatedPValue where
  | decimal (v : Rat)
  | scientific (mantissa : Rat) (exponent : Int)

/-- A two-sample Kolmogorov–Smirnov test this paper reports: the two samples,
    the quantity compared, and the p-value as printed. -/
structure TwoSampleKSTestReport where
  sampleA : String
  sampleB : String
  quantity : String
  pValue : StatedPValue

/-- KS test of mass ratios, transiting vs microlensing giant planets around M dwarfs (SciPy). -/
def Rde7c66b6587a432a : Record TwoSampleKSTestReport :=
  { value := { sampleA := "transiting giant planets around M dwarfs",
               sampleB := "microlensing cold Jupiters around M dwarfs with unique orbital solutions",
               quantity := "planet-to-star mass ratio", pValue := .scientific 2.9 (-3) },
    intake := arXiv_2611_31057_intake }

/-- KS test of mass ratios, transiting giant planets vs this paper's RV+Astrometry cold Jupiters (SciPy). -/
def R27404424eb780da5 : Record TwoSampleKSTestReport :=
  { value := { sampleA := "transiting giant planets around M dwarfs",
               sampleB := "RV+Astrometry cold Jupiters around M dwarfs from this work",
               quantity := "planet-to-star mass ratio", pValue := .scientific 4.9 (-5) },
    intake := arXiv_2611_31057_intake }

/-- The microlensing comparison sample of Section 6.1: number of microlensing
    cold-Jupiter systems around M dwarfs reported with unique orbital solutions. -/
structure MicrolensingMDwarfColdJupiterSample where
  uniqueSolutionSystems : Nat

/-- Microlensing cold Jupiters around M dwarfs with unique orbital solutions: 42 systems. -/
def R2c2af89955b9c156 : Record MicrolensingMDwarfColdJupiterSample :=
  { value := { uniqueSolutionSystems := 42 },
    intake := arXiv_2611_31057_intake }

/-- The two cold-Jupiter samples compared in Section 6.2: the 13 cold Jupiters
    around M stars (host mass at most 0.65 solar masses) from this work, and the
    177 cold Jupiters around hosts above 0.65 solar masses from the NASA
    Exoplanet Archive; both with 0.2 < M_p < 13.6 Jupiter masses and a > 0.5 AU. -/
inductive ColdJupiterHostSample where
  | mDwarfHostsThisWork
  | moreMassiveHostsArchive

/-- The median absolute planet mass, in Jupiter masses, the paper reports for a sample. -/
structure SampleMedianPlanetMass where
  sample : ColdJupiterHostSample
  medianMJup : Rat

/-- Median planet mass of the cold Jupiters orbiting M stars: 2.3 Jupiter masses. -/
def R4421a8dc54e7f9fb : Record SampleMedianPlanetMass :=
  { value := { sample := .mDwarfHostsThisWork, medianMJup := 2.3 },
    intake := arXiv_2611_31057_intake }

/-- Median planet mass of the cold Jupiters around more massive stars: 5.1 Jupiter masses. -/
def Rcf70e03fc0a1e0f3 : Record SampleMedianPlanetMass :=
  { value := { sample := .moreMassiveHostsArchive, medianMJup := 5.1 },
    intake := arXiv_2611_31057_intake }

/-- How many planets of a sample have absolute mass above a threshold (Jupiter
    masses), out of how many, with the percentage as printed. -/
structure SampleMassAboveCount where
  sample : ColdJupiterHostSample
  thresholdMJup : Rat
  countAbove : Nat
  total : Nat
  percentStated : Rat

/-- 7 of 13 (53.8%) cold Jupiters orbiting M stars have absolute masses above 1 Jupiter mass. -/
def R08dff363eca367bb : Record SampleMassAboveCount :=
  { value := { sample := .mDwarfHostsThisWork, thresholdMJup := 1, countAbove := 7, total := 13,
               percentStated := 53.8 },
    intake := arXiv_2611_31057_intake }

/-- 169 of 177 (95.5%) cold Jupiters orbiting more massive stars have absolute masses above 1 Jupiter mass. -/
def Rdfcb8533a364b1d7 : Record SampleMassAboveCount :=
  { value := { sample := .moreMassiveHostsArchive, thresholdMJup := 1, countAbove := 169, total := 177,
               percentStated := 95.5 },
    intake := arXiv_2611_31057_intake }

/-- KS test of planet masses, cold Jupiters around M stars vs around more massive stars. -/
def Ra4ac6d4a8921fa34 : Record TwoSampleKSTestReport :=
  { value := { sampleA := "cold Jupiters around M stars from this work",
               sampleB := "cold Jupiters around more massive stars from the NASA Exoplanet Archive",
               quantity := "absolute planet mass", pValue := .decimal 0.02 },
    intake := arXiv_2611_31057_intake }

/-- The distinct planets among the Table 4 rows in the giant-planet mass range. -/
def planetCompanions : List MDwarfColdCompanion :=
  dedupList (planetSolutions.map (fun s => s.companion))

/-- How many of those planets have every printed solution with central mass
    ratio above `highMassRatioThreshold`. -/
def highMassRatioColdCount : Nat :=
  (planetCompanions.filter (fun c =>
    (planetSolutions.filter (fun s => s.companion == c)).all
      (fun s => decide (highMassRatioThreshold < s.massRatio.central)))).length

/-- Claim 1: we derive robust absolute masses and orbital solutions for 13 planets in 11 systems with companion inclination uncertainties lower than 30 degrees

    Over the Table 4 rows whose central mass is in the paper's giant-planet range
    (0.2–13.6 Jupiter masses): they cover 13 distinct planets in 11 distinct
    systems, and every printed solution (both branches of degenerate pairs) has
    upper and lower inclination uncertainties below 30 degrees, the paper's
    robustness criterion. -/
theorem arXiv_2611_31057_claim_1 :
    (dedupList (planetSolutions.map (fun s => s.companion))).length = 13 ∧
    (dedupList (planetSolutions.map (fun s => s.companion.host))).length = 11 ∧
    planetSolutions.all (fun s => s.robust) = true := by
  decide +kernel

/-- Claim 2: These include first mass measurements for five planets: GJ 328b, GJ 649b, GJ 849b and c, and GJ 9066c.

    For each of the five: it is among the robust planet solutions of this work
    (an absolute mass is derived here), and every earlier mass for it that the
    paper reports from the literature is a minimum mass M_p sin i.
    not stated: first: the paper gives no exhaustive record of earlier work; its only support is the earlier results it cites, so the theorem is stated over those. -/
theorem arXiv_2611_31057_claim_2 :
    [MDwarfColdCompanion.GJ328b, MDwarfColdCompanion.GJ649b, MDwarfColdCompanion.GJ849b,
     MDwarfColdCompanion.GJ849c, MDwarfColdCompanion.GJ9066c].all (fun c =>
      planetSolutions.any (fun s => s.companion == c) &&
      (jointFitSolutions.filter (fun s => s.companion == c)).all (fun s => s.robust) &&
      (citedCompanionMasses.filter (fun d => d.companion == c)).all
        (fun d => d.kind == ReportedMassKind.minimumMass)) = true := by
  decide +kernel

/-- Claim 3: We also reclassify one object, HIP 79431B, as a brown dwarf.

    The earlier minimum mass of HIP 79431B (Apps et al. 2010) lies in the paper's
    giant-planet mass range, while its true mass from this paper's joint fit lies
    above the paper's upper planetary limit of 13.6 Jupiter masses.
    not stated: brown dwarf: the paper gives no mass range defining a brown dwarf (no upper limit separating brown dwarfs from stars); the theorem proves the mass exceeds the paper's planetary upper limit. -/
theorem arXiv_2611_31057_claim_3 :
    citedCompanionMasses.any (fun d => d.companion == MDwarfColdCompanion.HIP79431B &&
        d.kind == ReportedMassKind.minimumMass && inGiantPlanetMassRange d.massMJup.nominal) = true ∧
    jointFitSolutions.any (fun s => s.companion == MDwarfColdCompanion.HIP79431B &&
        decide (giantPlanetMassUpperMJup < s.massMJup.central)) = true := by
  decide +kernel

/-- Claim 4: there is likely a deficiency of high-mass-ratio hot Jupiters around M dwarfs compared with cold Jupiters

    "High mass ratio" is the paper's q > 4×10^-3. Under either reading of how many
    transiting systems are hot Jupiters (all but the two named exceptions, or only
    a majority), the fraction of hot Jupiters with high mass ratio (five named,
    over at least the reading's lower bound) is below the fraction of this paper's
    RV+Astrometry cold Jupiters whose every solution has q > 4×10^-3:
    5 × (planets) < (high-q cold Jupiters) × (lower bound on hot Jupiters).
    The comparison is with the RV+Astrometry cold Jupiters because the paper prints
    no high-q count for the microlensing sample.
    not stated: likely: the paper reports KS p-values and a 3-4 sigma rejection but states no significance threshold that makes the deficiency "likely". -/
theorem arXiv_2611_31057_claim_4 :
    [HotJupiterCountReading.allButNamedExceptions, HotJupiterCountReading.majorityOnly].all (fun r =>
      decide (R20e642e30fa192a0.value.planets.length * planetCompanions.length <
              highMassRatioColdCount * Rdf898a0a21de0c7e.value.hotJupiterLowerBound r)) = true := by
  decide +kernel

/-- Claim 6: Cold Jupiters orbiting stars with masses above $0.65~M_\odot$ tend to be more massive than those around M dwarfs.

    Stated as the paper does: the median planet mass of the cold Jupiters around
    more massive hosts exceeds that of the cold Jupiters around M stars. -/
theorem arXiv_2611_31057_claim_6 :
    R4421a8dc54e7f9fb.value.medianMJup < Rcf70e03fc0a1e0f3.value.medianMJup := by
  decide +kernel

end Organum

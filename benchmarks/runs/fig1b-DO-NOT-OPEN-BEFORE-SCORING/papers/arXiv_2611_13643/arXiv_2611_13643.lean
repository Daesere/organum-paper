import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_13643_intake : Intake :=
  { source := "sha256:7e0312c57e4ed8d760a908d71430c3bebb82b4a3f8c6b3dbe5c6e6ce97baec1f", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+566329cb4e42", submitter := "organum-reader" }

/-- The three lowest bottomonium vector states, which tag an event when
    reconstructed through their dimuon decay. -/
inductive UpsilonState where
  /-- the ground state Upsilon(1S). -/
  | upsilonOneS
  /-- the first excited state Upsilon(2S). -/
  | upsilonTwoS
  /-- the second excited state Upsilon(3S). -/
  | upsilonThreeS
  deriving DecidableEq, Repr

/-- The kind of a quoted plus-or-minus uncertainty, when the paper says it. -/
inductive UncertaintyKind where
  /-- statistical and systematic combined. -/
  | total
  /-- statistical only. -/
  | statistical
  /-- systematic only. -/
  | systematic
  deriving DecidableEq, Repr

/-- An interval of the dimuon (Upsilon candidate) transverse momentum,
    in GeV, as the paper identifies it: whether it is the lowest measured
    interval, and its edges where the paper states them (`none` = not stated). -/
structure DimuonPtInterval where
  /-- whether this is the lowest measured interval of the analysis. -/
  isLowestMeasured : Bool
  /-- lower edge in GeV, if stated. -/
  lowerGeV : Option Rat
  /-- upper edge in GeV, if stated. -/
  upperGeV : Option Rat
  deriving DecidableEq

/-- The kinematic selection of the primary charged particles that are counted:
    transverse-momentum window (GeV) and pseudorapidity bound. -/
structure ChargedParticleSelection where
  /-- lower transverse-momentum bound in GeV (exclusive). -/
  ptMinGeV : Rat
  /-- upper transverse-momentum bound in GeV (exclusive). -/
  ptMaxGeV : Rat
  /-- bound on the absolute pseudorapidity (exclusive). -/
  absEtaMax : Rat
  deriving DecidableEq

/-- The collision data set an Upsilon-tagged measurement is made in. -/
structure ColliderDataSet where
  /-- colliding system. -/
  system : String
  /-- centre-of-mass energy in TeV. -/
  sqrtSTeV : Rat
  /-- integrated luminosity in inverse femtobarns. -/
  integratedLuminosityInvFb : Rat
  /-- experiment and data-taking description. -/
  experiment : String
  deriving DecidableEq

/-- The mean number of charged particles accompanying a reconstructed Upsilon
    meson of a given state, in one dimuon transverse-momentum interval. -/
structure UpsilonTaggedMeanMultiplicity where
  /-- the Upsilon state tagging the events. -/
  tag : UpsilonState
  /-- the data set. -/
  dataSet : ColliderDataSet
  /-- bound on the absolute dimuon rapidity (exclusive). -/
  dimuonAbsRapidityMax : Rat
  /-- the dimuon transverse-momentum interval. -/
  dimuonPt : DimuonPtInterval
  /-- the counted charged particles. -/
  tracks : ChargedParticleSelection
  /-- the mean charged-particle multiplicity (number of charged particles). -/
  mean : Rat
  /-- the stated plus-or-minus uncertainty (charged particles). -/
  plusMinus : Rat
  /-- the kind of that uncertainty, if stated. -/
  uncertaintyKind : Option UncertaintyKind
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- How much lower the mean charged-particle multiplicity accompanying one
    Upsilon state (`compared`) is than that accompanying another (`reference`),
    in one dimuon transverse-momentum interval: `amount` = reference mean minus
    compared mean, in charged particles. -/
structure UpsilonTaggedMultiplicityDifference where
  /-- the state whose sample is the reference. -/
  reference : UpsilonState
  /-- the state whose multiplicity is stated as lower by `amount`. -/
  compared : UpsilonState
  /-- the data set. -/
  dataSet : ColliderDataSet
  /-- bound on the absolute dimuon rapidity (exclusive). -/
  dimuonAbsRapidityMax : Rat
  /-- the dimuon transverse-momentum interval. -/
  dimuonPt : DimuonPtInterval
  /-- the counted charged particles. -/
  tracks : ChargedParticleSelection
  /-- reference mean minus compared mean (charged particles). -/
  amount : Rat
  /-- the stated plus-or-minus uncertainty (charged particles). -/
  plusMinus : Rat
  /-- the kind of that uncertainty, if stated. -/
  uncertaintyKind : Option UncertaintyKind
  /-- how the value was obtained. -/
  method : String
  /-- where the value comes from. -/
  origin : String

/-- The direction in which an observed quantity changes as a control variable increases. -/
inductive TrendDirection where
  /-- the quantity decreases. -/
  | decreasing
  /-- the quantity increases. -/
  | increasing
  /-- the quantity stays constant. -/
  | flat
  deriving DecidableEq, Repr

/-- A reported qualitative dependence of Upsilon-state multiplicity differences
    (each pair: reference state, compared state; difference = reference mean
    minus compared mean) on the dimuon transverse momentum. -/
structure MultiplicityDifferenceTrendVsDimuonPt where
  /-- the differences the trend is stated for. -/
  differences : List (UpsilonState × UpsilonState)
  /-- the direction of change as the dimuon transverse momentum increases. -/
  trend : TrendDirection
  /-- whether the dependences of the differences are stated similar within uncertainties. -/
  similarWithinUncertainties : Bool
  /-- whether the difference is stated to remain above zero in the highest measured interval. -/
  aboveZeroInHighestInterval : Bool
  /-- the data set. -/
  dataSet : ColliderDataSet
  /-- the counted charged particles. -/
  tracks : ChargedParticleSelection
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  origin : String

/-- Upsilon(1S)-tagged mean charged-particle multiplicity in the lowest measured
    dimuon transverse-momentum interval (upper edge 4 GeV). -/
def Rf1f8830b7262f7cb : Record UpsilonTaggedMeanMultiplicity :=
  { value :=
      { tag := .upsilonOneS
        dataSet := { system := "proton-proton", sqrtSTeV := 13, integratedLuminosityInvFb := 139,
                     experiment := "ATLAS, complete LHC Run-two data set" }
        dimuonAbsRapidityMax := 1.6
        dimuonPt := { isLowestMeasured := true, lowerGeV := none, upperGeV := some 4 }
        tracks := { ptMinGeV := 0.5, ptMaxGeV := 10, absEtaMax := 2.5 }
        mean := 29.5
        plusMinus := 0.7
        uncertaintyKind := none
        method := "measured; Upsilon candidates reconstructed in mu+ mu- decays; per-state charged-particle distributions obtained from dimuon mass-fit signal fractions with side-band background interpolation; pile-up subtracted; corrected for detector effects with simulation"
        origin := "this paper (ATLAS Collaboration)" }
    intake := arXiv_2611_13643_intake }

/-- Difference between the Upsilon(1S)- and Upsilon(2S)-tagged mean
    charged-particle multiplicities in the lowest measured interval. -/
def R72d8fa5df544ea6e : Record UpsilonTaggedMultiplicityDifference :=
  { value :=
      { reference := .upsilonOneS
        compared := .upsilonTwoS
        dataSet := { system := "proton-proton", sqrtSTeV := 13, integratedLuminosityInvFb := 139,
                     experiment := "ATLAS, complete LHC Run-two data set" }
        dimuonAbsRapidityMax := 1.6
        dimuonPt := { isLowestMeasured := true, lowerGeV := none, upperGeV := some 4 }
        tracks := { ptMinGeV := 0.5, ptMaxGeV := 10, absEtaMax := 2.5 }
        amount := 3.6
        plusMinus := 0.4
        uncertaintyKind := none
        method := "measured; difference of per-state mean multiplicities extracted from the dimuon mass fit and side-band subtraction"
        origin := "this paper (ATLAS Collaboration)" }
    intake := arXiv_2611_13643_intake }

/-- Difference between the Upsilon(1S)- and Upsilon(3S)-tagged mean
    charged-particle multiplicities in the lowest measured interval. -/
def Rd7302a03c6d17cd4 : Record UpsilonTaggedMultiplicityDifference :=
  { value :=
      { reference := .upsilonOneS
        compared := .upsilonThreeS
        dataSet := { system := "proton-proton", sqrtSTeV := 13, integratedLuminosityInvFb := 139,
                     experiment := "ATLAS, complete LHC Run-two data set" }
        dimuonAbsRapidityMax := 1.6
        dimuonPt := { isLowestMeasured := true, lowerGeV := none, upperGeV := some 4 }
        tracks := { ptMinGeV := 0.5, ptMaxGeV := 10, absEtaMax := 2.5 }
        amount := 4.9
        plusMinus := 1.1
        uncertaintyKind := none
        method := "measured; difference of per-state mean multiplicities extracted from the dimuon mass fit and side-band subtraction"
        origin := "this paper (ATLAS Collaboration)" }
    intake := arXiv_2611_13643_intake }

/-- The reported dependence on the dimuon transverse momentum of the
    Upsilon(1S) minus Upsilon(2S) and Upsilon(1S) minus Upsilon(3S)
    mean-multiplicity differences. -/
def R8209a4cb32cfd8c4 : Record MultiplicityDifferenceTrendVsDimuonPt :=
  { value :=
      { differences := [(.upsilonOneS, .upsilonTwoS), (.upsilonOneS, .upsilonThreeS)]
        trend := .decreasing
        similarWithinUncertainties := true
        aboveZeroInHighestInterval := true
        dataSet := { system := "proton-proton", sqrtSTeV := 13, integratedLuminosityInvFb := 139,
                     experiment := "ATLAS, complete LHC Run-two data set" }
        tracks := { ptMinGeV := 0.5, ptMaxGeV := 10, absEtaMax := 2.5 }
        method := "measured mean multiplicities in intervals of dimuon transverse momentum; trend stated qualitatively"
        origin := "this paper (ATLAS Collaboration)" }
    intake := arXiv_2611_13643_intake }

/-- Claim 1: At low transverse momentum, the associated charged-particle multiplicity is observed to be systematically lower in collisions where $Υ$(2S) or $Υ$(3S) is produced compared to $Υ$(1S), with the difference decreasing as the $Υ$ transverse momentum increases.

    Read as: in the lowest measured dimuon transverse-momentum interval, the
    Upsilon(2S)- and Upsilon(3S)-tagged mean multiplicities (Upsilon(1S) mean
    minus the stated reduction) are below the Upsilon(1S)-tagged mean, and both
    differences decrease as the dimuon transverse momentum increases.

    not stated: systematically: the paper gives no criterion (e.g. a significance threshold) for a difference to count as systematic; only the sign of the stated differences is proved. -/
theorem arXiv_2611_13643_claim_1 :
    Rf1f8830b7262f7cb.value.tag = .upsilonOneS ∧
    Rf1f8830b7262f7cb.value.dimuonPt.isLowestMeasured = true ∧
    R72d8fa5df544ea6e.value.dimuonPt.isLowestMeasured = true ∧
    Rd7302a03c6d17cd4.value.dimuonPt.isLowestMeasured = true ∧
    R72d8fa5df544ea6e.value.reference = .upsilonOneS ∧
    R72d8fa5df544ea6e.value.compared = .upsilonTwoS ∧
    Rf1f8830b7262f7cb.value.mean - R72d8fa5df544ea6e.value.amount < Rf1f8830b7262f7cb.value.mean ∧
    Rd7302a03c6d17cd4.value.reference = .upsilonOneS ∧
    Rd7302a03c6d17cd4.value.compared = .upsilonThreeS ∧
    Rf1f8830b7262f7cb.value.mean - Rd7302a03c6d17cd4.value.amount < Rf1f8830b7262f7cb.value.mean ∧
    R8209a4cb32cfd8c4.value.differences =
      [(.upsilonOneS, .upsilonTwoS), (.upsilonOneS, .upsilonThreeS)] ∧
    R8209a4cb32cfd8c4.value.trend = .decreasing := by
  decide +kernel

end Organum

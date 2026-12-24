import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_22913_intake : Intake :=
  { source := "sha256:e48084802d48f4f1a0c06e6d5771fdf1d78c14b33675c0dbf5cd4af235a7bfca", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- a number as a paper prints it in scientific notation, mantissa × 10^exponent.
    Unlike a plain `Rat`, it keeps the printed mantissa and exponent, so the
    recorded digits are the paper's own. -/
structure ScientificDecimal where
  /-- the printed mantissa. -/
  mantissa : Rat
  /-- the printed power of ten. -/
  exponent : Int

/-- ten to a natural power, as a rational. -/
private def tenPow : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * tenPow n

/-- the value of a number in scientific notation. -/
def ScientificDecimal.toRat (x : ScientificDecimal) : Rat :=
  if 0 ≤ x.exponent then x.mantissa * tenPow x.exponent.toNat
  else x.mantissa / tenPow (-x.exponent).toNat

/-- the dimensionless parameters of an alpha-viscous, constant-aspect-ratio
    gas disk model held fixed across a set of simulations: the
    Shakura–Sunyaev viscosity parameter and the disk Mach number (the inverse
    aspect ratio r/H). -/
structure AlphaMachDisk where
  /-- the Shakura–Sunyaev viscosity parameter α. -/
  alpha : Rat
  /-- the disk Mach number 𝓜 = r/H. -/
  mach : Rat
  /-- the studies in which these values are used, and whether they are varied. -/
  scope : String

/-- a paper's own qualitative verdict on how closely two methods' radial
    profiles agree, given where the paper states no quantitative agreement
    measure. -/
inductive QualitativeProfileAgreement where
  /-- the profiles are reported as broadly similar, main features included. -/
  | broadlySimilar
  /-- the profiles are reported to share some qualitative features while
      their detailed shapes differ more pronouncedly. -/
  | sharedFeaturesDetailsDiffer
  deriving DecidableEq, Repr

/-- a comparison of steady-state radial dust surface-density profiles from
    two methods over a band of constant Stokes numbers at fixed planet and
    disk parameters, with the paper's qualitative verdict on agreement. -/
structure StokesBandMethodComparison where
  /-- the first method compared. -/
  methodA : String
  /-- the second method compared. -/
  methodB : String
  /-- the profile compared and how it is normalised. -/
  profile : String
  /-- the planet-to-star mass ratio q, held fixed, as printed. -/
  massRatio : ScientificDecimal
  /-- the disk parameters, held fixed. -/
  disk : AlphaMachDisk
  /-- the lower end of the Stokes-number band. -/
  stokesLow : Rat
  /-- whether the lower end is included (`none`: not stated). -/
  stokesLowIncluded : Option Bool
  /-- the upper end of the Stokes-number band. -/
  stokesHigh : Rat
  /-- whether the upper end is included (`none`: not stated). -/
  stokesHighIncluded : Option Bool
  /-- which Stokes numbers inside the band were run. -/
  sampledStokes : String
  /-- the reported verdict on agreement. -/
  agreement : QualitativeProfileAgreement
  /-- how the verdict was reached. -/
  judgedBy : String

/-- a dust-gap-opening boundary in Stokes number, linear in the
    planet-to-star mass ratio q and the viscosity α: a dust gap is reported
    for St ≲ 𝓜²(a·q − b·α/𝓜²), with coefficients a and b fitted to a
    parameter survey. -/
structure DriftRateGapCriterion where
  /-- the coefficient a of q. -/
  qCoefficient : Rat
  /-- the coefficient b of α/𝓜². -/
  alphaCoefficient : Rat
  /-- the criterion is stated for Stokes numbers below this value. -/
  stokesBelow : Rat
  /-- how the form of the criterion was obtained. -/
  derivation : String
  /-- what the coefficients were fitted to. -/
  obtainedFrom : String

/-- the Stokes-number boundary of a drift-rate gap criterion at mass ratio
    `q` in disk `d`: 𝓜²(a·q − b·α/𝓜²). -/
def DriftRateGapCriterion.boundary (c : DriftRateGapCriterion) (d : AlphaMachDisk) (q : Rat) : Rat :=
  d.mach * d.mach * (c.qCoefficient * q - c.alphaCoefficient * d.alpha / (d.mach * d.mach))

/-- a planet-to-star mass ratio above which a paper reports that its
    empirical criteria break down; whether the bound is sharp is not stated. -/
structure CriterionBreakdownMassRatio where
  /-- the criteria that break down. -/
  criteria : String
  /-- the mass ratio above which they break down (approximate), as printed. -/
  massRatio : ScientificDecimal
  /-- the reason the paper gives. -/
  reason : String

/-- the single viscosity parameter and Mach number of all the paper's studies. -/
def R9c0a7fbd8d02aaa9 : Record AlphaMachDisk :=
  { value :=
      { alpha := (0.005 : Rat),
        mach := (10 : Rat),
        scope := "all studies of the paper (code tests, method comparison, parameter survey); a single combination, not varied" },
    intake := arXiv_2611_22913_intake }

/-- the comparison of GRTM and dust-fluid profiles for Stokes numbers below one. -/
def R0ef48b7dcf438e39 : Record StokesBandMethodComparison :=
  { value :=
      { methodA := "Grain Residence-Time Method of this paper: particles integrated through the prescribed FARGO3D gas velocity field, profile reconstructed from residence times",
        methodB := "pressureless dust-fluid implementation of the FARGO3D code, dust back-reaction neglected",
        profile := "azimuthally averaged steady-state radial dust surface density; for each Stokes number the GRTM profile is normalised to the FARGO3D profile at the outer boundary",
        massRatio := { mantissa := (3 : Rat), exponent := -4 },
        disk :=
          { alpha := (0.005 : Rat),
            mach := (10 : Rat),
            scope := "all studies of the paper (code tests, method comparison, parameter survey); a single combination, not varied" },
        stokesLow := (0.01 : Rat),
        stokesLowIncluded := some true,
        stokesHigh := (1 : Rat),
        stokesHighIncluded := some false,
        sampledStokes := "not listed in the text; shown only in a figure",
        agreement := QualitativeProfileAgreement.broadlySimilar,
        judgedBy := "visual comparison of plotted profiles by the authors; no quantitative agreement measure stated; agreement reported as particularly good away from the planet, with similar depletion features near it" },
    intake := arXiv_2611_22913_intake }

/-- the comparison of GRTM and dust-fluid profiles for Stokes numbers between
    one and ten. -/
def Rba5c1c4a23316c78 : Record StokesBandMethodComparison :=
  { value :=
      { methodA := "Grain Residence-Time Method of this paper: particles integrated through the prescribed FARGO3D gas velocity field, profile reconstructed from residence times",
        methodB := "pressureless dust-fluid implementation of the FARGO3D code, dust back-reaction neglected",
        profile := "azimuthally averaged steady-state radial dust surface density; for each Stokes number the GRTM profile is normalised to the FARGO3D profile at the outer boundary",
        massRatio := { mantissa := (3 : Rat), exponent := -4 },
        disk :=
          { alpha := (0.005 : Rat),
            mach := (10 : Rat),
            scope := "all studies of the paper (code tests, method comparison, parameter survey); a single combination, not varied" },
        stokesLow := (1 : Rat),
        stokesLowIncluded := some false,
        stokesHigh := (10 : Rat),
        stokesHighIncluded := some false,
        sampledStokes := "not listed in the text; shown only in a figure",
        agreement := QualitativeProfileAgreement.sharedFeaturesDetailsDiffer,
        judgedBy := "visual comparison of plotted profiles by the authors; common pile-ups and depletions, detailed radial profiles differ more pronouncedly" },
    intake := arXiv_2611_22913_intake }

/-- the paper's semi-empirical low-Stokes-number dust-gap criterion. -/
def R924cd365db12ea3d : Record DriftRateGapCriterion :=
  { value :=
      { qCoefficient := (2.2 : Rat),
        alphaCoefficient := (1.5 : Rat),
        stokesBelow := (1 : Rat),
        derivation := "requiring the dust drift rate v_d/v_K to be less than the q coefficient times q; the q coefficient is entirely empirical",
        obtainedFrom := "the paper's GRTM parameter survey over planet-to-star mass ratio and Stokes number, unsoftened planetary potential, single viscosity and Mach number; gap regime defined by a mean gap diagnostic above a chosen threshold" },
    intake := arXiv_2611_22913_intake }

/-- the mass ratio above which the paper's empirical scalings break down. -/
def R55fabeb41ff1ff34 : Record CriterionBreakdownMassRatio :=
  { value :=
      { criteria := "both empirical scalings of the paper's parameter survey (trapping scaling and low-Stokes gap criterion)",
        massRatio := { mantissa := (6 : Rat), exponent := -4 },
        reason := "the planet opens a gap in the gas, expected to lead to a gap or cavity in the dust" },
    intake := arXiv_2611_22913_intake }

/-- Claim 1: find very good agreement over a wide range of parameter space

    Stated over the paper's comparison records: for Stokes numbers from 0.01
    up to (not including) 1, at fixed q, α and 𝓜, the paper reports the
    GRTM and FARGO3D dust-fluid profiles as broadly similar.
    not stated: very good: the paper judges agreement only visually from plotted profiles and gives no quantitative measure or threshold for good agreement.
    not stated: wide range of parameter space: the paper gives no test of what range counts as wide; only the Stokes number is varied in the comparison, with q, α and 𝓜 fixed. -/
theorem arXiv_2611_22913_claim_1 :
    R0ef48b7dcf438e39.value.agreement = QualitativeProfileAgreement.broadlySimilar ∧
    R0ef48b7dcf438e39.value.stokesLow = (0.01 : Rat) ∧
    R0ef48b7dcf438e39.value.stokesHigh = (1 : Rat) ∧
    R0ef48b7dcf438e39.value.stokesLow < R0ef48b7dcf438e39.value.stokesHigh := by
  decide +kernel

/-- Claim 2: we have discovered a new regime of gap opening for small grains with $St \lesssim 10^{-2}$ and for planet mass well below Jupiter's, which is likely very relevant for gaps seen in ALMA images

    Stated over the paper's low-Stokes gap criterion: at a mass ratio below
    the paper's breakdown threshold, St = 10⁻² lies on the gap side of
    St ≲ 𝓜²(2.2 q − 1.5 α/𝓜²) for the paper's α and 𝓜, inside the criterion's
    St < 1 range.
    not stated: new: the paper gives no test of novelty against prior work.
    not stated: well below Jupiter's: Jupiter's mass ratio is not printed and the paper gives no threshold for "well below".
    not stated: likely very relevant for gaps seen in ALMA images: the paper makes no comparison with observations. -/
theorem arXiv_2611_22913_claim_2 :
    ∃ q : Rat, 0 < q ∧ q < R55fabeb41ff1ff34.value.massRatio.toRat ∧
      (1 : Rat) / 100 < R924cd365db12ea3d.value.stokesBelow ∧
      (1 : Rat) / 100 < R924cd365db12ea3d.value.boundary R9c0a7fbd8d02aaa9.value q :=
  ⟨(1 : Rat) / 10000, by decide +kernel⟩

end Organum

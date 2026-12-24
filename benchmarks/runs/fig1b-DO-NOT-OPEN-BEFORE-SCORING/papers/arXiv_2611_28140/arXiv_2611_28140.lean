import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_28140_intake : Intake :=
  { source := "sha256:ce204df80623caa478641c740d17e27ae20be7700b1604c9a2def07266faf666", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+51622df0a3ea", submitter := "organum-reader" }

/-- A local feature (a minimum or a maximum) of an elastic differential cross
    section dσ/dt as a function of |t|. It is either located at a stated |t|,
    stated by the source to be absent, or not reported. This is unlike a bare
    `Option`, which cannot tell "absent" apart from "not reported". -/
inductive DipBumpFeature where
  /-- the feature is present at this |t|, in GeV^2. -/
  | atAbsT (gev2 : Rat)
  /-- the source states that the feature is absent. -/
  | absent
  /-- the source does not report the feature. -/
  | notReported

/-- The dip–bump structure of an elastic proton–proton differential cross
    section dσ/dt, either measured or computed in a model. It gives the first
    minimum in |t|, the maximum that follows it, and the ratio of the
    cross-section values at the two (bump over dip). -/
structure DipBumpStructure where
  /-- what the structure belongs to (data set or model). -/
  subject : String
  /-- the collision conditions. -/
  conditions : String
  /-- how the values were obtained. -/
  method : String
  /-- where the values come from. -/
  provenance : String
  /-- the first minimum of dσ/dt in |t|. -/
  firstMinimum : DipBumpFeature
  /-- the maximum following the first minimum. -/
  followingMaximum : DipBumpFeature
  /-- dσ/dt at the following maximum divided by dσ/dt at the first minimum, if reported. -/
  maximumOverMinimum : Option Rat

/-- Set C′: a two-component (two Gaussian) opacity with signature phase,
    calibrated to σ_tot and r, with f and k fitted to all 290 TOTEM bins. -/
def Rb9bf2061622a04be : Record DipBumpStructure :=
  { value :=
      { subject := "two-component eikonal model, set C' (two Gaussian opacity components, each with the signature phase)"
        conditions := "pp elastic scattering at sqrt(s) = 13 TeV"
        method := "H and lambda_1 calibrated to central sigma_tot and r of TOTEM; f and k from an equal-weight least-squares fit of ln(dsigma/dt), bin-averaged, to all 290 TOTEM bins; amplitude by numerical Hankel transform"
        provenance := "this paper"
        firstMinimum := DipBumpFeature.atAbsT (0.397 : Rat)
        followingMaximum := DipBumpFeature.atAbsT (0.531 : Rat)
        maximumOverMinimum := some (1.56 : Rat) }
    intake := arXiv_2611_28140_intake }

/-- Set C: the two-component opacity fitted to the bins with |t| < 1 GeV^2.
    The minimum is replaced by a shoulder; the following maximum and the
    ratio are not reported. -/
def R7851d04db024c433 : Record DipBumpStructure :=
  { value :=
      { subject := "two-component eikonal model, set C (two Gaussian opacity components, each with the signature phase)"
        conditions := "pp elastic scattering at sqrt(s) = 13 TeV"
        method := "H and lambda_1 calibrated to central sigma_tot and r of TOTEM; f and k from an equal-weight least-squares fit of ln(dsigma/dt), bin-averaged, to the TOTEM bins with |t| < 1 GeV^2"
        provenance := "this paper"
        firstMinimum := DipBumpFeature.absent
        followingMaximum := DipBumpFeature.notReported
        maximumOverMinimum := none }
    intake := arXiv_2611_28140_intake }

/-- The TOTEM 13 TeV data: the tabulated bins with the smallest value and the
    following largest value, and the ratio of the two tabulated values. -/
def Ra04dc7847ac9ff2a : Record DipBumpStructure :=
  { value :=
      { subject := "measured elastic pp differential cross section, TOTEM"
        conditions := "pp elastic scattering at sqrt(s) = 13 TeV, 290 bins in 0.03763 < |t| < 4.03464 GeV^2"
        method := "representative |t| of the tabulated bin with the single minimum and of the following maximum bin, and the ratio of the two tabulated values, as read by this paper from Tables 5-10 of the cited reference"
        provenance := "TOTEM Collaboration, Eur. Phys. J. C 79, 861 (2019), arXiv:1812.08283"
        firstMinimum := DipBumpFeature.atAbsT (0.468 : Rat)
        followingMaximum := DipBumpFeature.atAbsT (0.632 : Rat)
        maximumOverMinimum := some (1.772 : Rat) }
    intake := arXiv_2611_28140_intake }

end Organum

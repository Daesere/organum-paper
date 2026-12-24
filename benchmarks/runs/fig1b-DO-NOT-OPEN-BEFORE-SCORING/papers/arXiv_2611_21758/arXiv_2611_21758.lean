import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_21758_intake : Intake :=
  { source := "sha256:0d4b445e729d32fca765169f1e982d70a289e7e9e85f50e7693f1e4a3161fd87", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+0a07e8c7c9a6", submitter := "organum-reader" }

/-- where a reported value comes from: obtained in the paper itself, or taken
    from a cited work. No library word records the provenance of a value. -/
inductive ValueProvenance where
  /-- measured or computed in this paper. -/
  | thisPaper
  /-- taken from the cited work. -/
  | citedWork (reference : String)
  deriving DecidableEq

/-- a count reported by a survey (of star-sectors, signals, candidates, or
    expected false alarms), with what is counted, how, and over which sample.
    The library has no word for a reported count. -/
structure SurveyCount where
  /-- what is counted. -/
  subject : String
  /-- the count as stated. -/
  count : Nat
  /-- true when the paper gives the count as an expectation or approximation. -/
  approximate : Bool
  /-- the unit of counting. -/
  unit : String
  /-- how the count was obtained. -/
  method : String
  /-- the sample the count is taken over. -/
  sample : String
  /-- where the count comes from. -/
  provenance : ValueProvenance

/-- which side of a Multiple Event Statistic (MES) bound a count refers to. -/
inductive MESSide where
  /-- MES strictly below the bound. -/
  | below
  /-- MES at or above the bound. -/
  | atOrAbove
  deriving DecidableEq

/-- a count restricted to one side of a Multiple Event Statistic bound.
    Differs from `SurveyCount` by carrying the MES bound and side. -/
structure MESBinCount where
  /-- what is counted. -/
  subject : String
  /-- the count as stated. -/
  count : Nat
  /-- true when the paper gives the count as an expectation or approximation. -/
  approximate : Bool
  /-- the MES bound. -/
  mesBound : Rat
  /-- the side of the bound counted. -/
  side : MESSide
  /-- the unit of counting. -/
  unit : String
  /-- how the count was obtained. -/
  method : String
  /-- where the count comes from. -/
  provenance : ValueProvenance

/-- a reported closed range of a quantity over a sample (smallest and largest
    value). No library word for a range. -/
structure ValueRange where
  /-- the quantity whose range is given. -/
  subject : String
  /-- smallest value. -/
  lo : Rat
  /-- largest value. -/
  hi : Rat
  /-- unit of the values. -/
  unit : String
  /-- the sample. -/
  sample : String
  /-- where it comes from. -/
  provenance : ValueProvenance

/-- the number of candidates given one TRICERATOPS label, with the label's
    criterion and what it implies. Differs from `SurveyCount` by recording
    the label's meaning as words. -/
structure TriceratopsLabelCount where
  /-- the label. -/
  label : String
  /-- the criterion of the label, in words. -/
  criterion : String
  /-- whether the label requires an eclipse on a resolved neighbor to be excluded. -/
  nearbyEclipseExcluded : Bool
  /-- whether the label is one for which a planetary origin is favored. -/
  planetaryOriginFavored : Bool
  /-- number of candidates with the label. -/
  count : Nat
  /-- the evaluated sample. -/
  sample : String
  /-- where it comes from. -/
  provenance : ValueProvenance

/-- whether a reported value is a point estimate or a lower limit. -/
inductive BoundKind where
  /-- a point estimate. -/
  | pointEstimate
  /-- a lower limit. -/
  | lowerLimit
  deriving DecidableEq

/-- a reported estimate with optional upper and lower uncertainties.
    No library word for an estimate with asymmetric errors. -/
structure ReportedEstimate where
  /-- what is estimated. -/
  subject : String
  /-- central value. -/
  value : Rat
  /-- upward uncertainty, if stated. -/
  errUp : Option Rat
  /-- downward uncertainty, if stated. -/
  errDown : Option Rat
  /-- unit. -/
  unit : String
  /-- point estimate or lower limit. -/
  bound : BoundKind
  /-- how it was obtained. -/
  method : String
  /-- the sample. -/
  sample : String
  /-- where it comes from. -/
  provenance : ValueProvenance

/-- a planet occurrence rate over a period-radius region, with its weighting.
    Differs from `ReportedEstimate` by fixing the region and weighting. -/
structure OccurrenceRate where
  /-- the rate, planets per star. -/
  rate : Rat
  /-- upward uncertainty (68% range). -/
  errUp : Rat
  /-- downward uncertainty (68% range). -/
  errDown : Rat
  /-- point estimate or lower limit. -/
  bound : BoundKind
  /-- smallest orbital period of the region, days. -/
  periodLo : Rat
  /-- largest orbital period of the region, days. -/
  periodHi : Rat
  /-- smallest planet radius of the region, Earth radii. -/
  radiusLo : Rat
  /-- largest planet radius of the region, Earth radii. -/
  radiusHi : Rat
  /-- weight of each detection. -/
  weighting : String
  /-- number of PC detections in the region. -/
  detections : Nat
  /-- how it was obtained. -/
  method : String
  /-- where it comes from. -/
  provenance : ValueProvenance

/-- the transit geometry at which synthetic transits were injected. -/
structure InjectionGeometry where
  /-- impact parameter of every injection. -/
  impactParameter : Rat
  /-- orbital inclination of every injection, degrees. -/
  inclinationDeg : Rat
  /-- which injections. -/
  appliesTo : String
  /-- where it comes from. -/
  provenance : ValueProvenance

/-- whether any injection in a region of the injection grid was recovered. -/
structure InjectionRecoveryRegion where
  /-- smallest period of the region, days, if stated. -/
  periodLo : Option Rat
  /-- largest period of the region, days, if stated. -/
  periodHi : Option Rat
  /-- smallest injected radius of the region, Earth radii. -/
  radiusLo : Rat
  /-- largest injected radius of the region, Earth radii. -/
  radiusHi : Rat
  /-- injections per native cell, if stated. -/
  injectionsPerCell : Option Nat
  /-- whether any injection in the region was recovered. -/
  anyRecovered : Bool
  /-- where it comes from. -/
  provenance : ValueProvenance

/-- threshold crossing events of the blind survey. -/
def Rada10024bd612727 : Record SurveyCount :=
  { value := { subject := "threshold crossing events of the blind survey", count := 23339,
               approximate := false, unit := "star-sectors",
               method := "Stage A: LEO-Vetter multiple event statistic above its distributed detection floor and at least three distinct TLS transits",
               sample := "searched single-sector light curves of nearby M dwarfs in TESS Primary Mission full-frame images",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- PC detections of the blind survey. -/
def Rfed6e85f1215f7df : Record SurveyCount :=
  { value := { subject := "threshold crossing events labeled planet candidate (PC detections)", count := 558,
               approximate := false, unit := "star-sectors",
               method := "Stage B automated LEO-Vetter disposition with the NEMESIS centroid motion gate, no visual inspection",
               sample := "threshold crossing events of the blind survey", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- distinct signals with converged transit fits. -/
def Rfb763a5649d73744 : Record SurveyCount :=
  { value := { subject := "distinct signals with converged transit fits (catalog candidates)", count := 525,
               approximate := false, unit := "signals",
               method := "cross-sector reconciliation of PC detections, dropping signals whose jaxoplanet transit fits do not converge",
               sample := "PC detections of the blind survey", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- orbital period range of the catalog candidates. -/
def R6500e1f905b1e43c : Record ValueRange :=
  { value := { subject := "orbital periods of the catalog candidates from their transit fits", lo := 0.51, hi := 9.10,
               unit := "days", sample := "catalog candidates", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- catalog candidates on stars without TOI, CTOI or Archive transiting planet. -/
def Re1ca1c606c0d6c3f : Record SurveyCount :=
  { value := { subject := "catalog candidates on stars with no TOI, CTOI, or transiting planet in the NASA Exoplanet Archive",
               count := 482, approximate := false, unit := "candidates",
               method := "host match by TIC identifier alone against the TOI, CTOI and NASA Exoplanet Archive lists",
               sample := "catalog candidates", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- expected false alarms among the PC detections. -/
def R1d89777411d84592 : Record SurveyCount :=
  { value := { subject := "expected false alarms among the PC detections", count := 329,
               approximate := true, unit := "PC detections",
               method := "orbit-scrambling false alarm reliability applied per MES bin and summed bin by bin",
               sample := "PC detections of the blind survey", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- expected false alarms among PC detections at or above the MES bound. -/
def R62bcb7ed9ad9e50f : Record MESBinCount :=
  { value := { subject := "expected false alarms among PC detections", count := 14, approximate := true,
               mesBound := 8, side := .atOrAbove, unit := "PC detections",
               method := "orbit-scrambling false alarm reliability applied per MES bin and summed bin by bin",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- PC detections below the MES bound. -/
def R74c21d4c3c69635e : Record MESBinCount :=
  { value := { subject := "PC detections", count := 408, approximate := false,
               mesBound := 8, side := .below, unit := "PC detections",
               method := "LEO-Vetter multiple event statistic of each PC detection",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- catalog candidates evaluated with TRICERATOPS. -/
def Rb9de1f4666e2daf2 : Record SurveyCount :=
  { value := { subject := "catalog candidates evaluated with TRICERATOPS", count := 525,
               approximate := false, unit := "candidates",
               method := "TRICERATOPS false positive probabilities, every catalog candidate evaluated",
               sample := "catalog candidates", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- candidates for which TRICERATOPS favors a planetary origin. -/
def Rd0c0cce0f7b79708 : Record SurveyCount :=
  { value := { subject := "candidates for which TRICERATOPS favors a planetary origin (likely planet or inconclusive with a nearby star not ruled out)",
               count := 262, approximate := false, unit := "candidates",
               method := "TRICERATOPS labels across trials", sample := "catalog candidates evaluated with TRICERATOPS",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- new planet candidates. -/
def Rfa4c8e25bc26c78b : Record SurveyCount :=
  { value := { subject := "TRICERATOPS-favored planet candidates on stars with no TOI, CTOI, or transiting planet in the NASA Exoplanet Archive",
               count := 232, approximate := false, unit := "candidates",
               method := "TRICERATOPS labels and host match by TIC identifier", sample := "TRICERATOPS-favored planet candidates",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- candidates labeled likely planet by TRICERATOPS. -/
def R8360d6fb6a9de45e : Record TriceratopsLabelCount :=
  { value := { label := "likely planet",
               criterion := "FPP and NFPP below their thresholds at the 84th percentile across trials",
               nearbyEclipseExcluded := true, planetaryOriginFavored := true, count := 105,
               sample := "catalog candidates evaluated with TRICERATOPS", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- vetting survival of known planets and candidates relative to injections. -/
def Rae10abbb78413e9d : Record ReportedEstimate :=
  { value := { subject := "rate at which known planets and TOI candidates detected as TCEs survive vetting, relative to the injection pass rate of their MES bins",
               value := 1.01, errUp := some 0.07, errDown := some 0.07,
               unit := "ratio of observed to injection-predicted PC labels", bound := .pointEstimate,
               method := "each matched known planet given the injection pass rate of its MES bin; expected PC labels summed",
               sample := "TCEs matching a TOI at the published period with a confirmed, known or candidate planet disposition",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- integrated occurrence rate with both weights. -/
def R9d18ff741f8b2bd2 : Record OccurrenceRate :=
  { value := { rate := 0.81, errUp := 0.42, errDown := 0.44, bound := .lowerLimit,
               periodLo := 1.0, periodHi := 10.0, radiusLo := 0.5, radiusHi := 11.0,
               weighting := "false-alarm reliability of its MES bin times one minus its median TRICERATOPS FPP",
               detections := 477,
               method := "weighted PC detections divided by effective number of searched star-sectors with star-by-star detection efficiency, summed over the injection grid",
               provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- geometry of the injected transits. -/
def R3b1d139346fb7d67 : Record InjectionGeometry :=
  { value := { impactParameter := 0, inclinationDeg := 90,
               appliesTo := "all injections of the injection-recovery experiment", provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- the smallest-radius row of the injection grid. -/
def R4f3a878efc16cde2 : Record InjectionRecoveryRegion :=
  { value := { periodLo := none, periodHi := none, radiusLo := 0.50, radiusHi := 0.84,
               injectionsPerCell := none, anyRecovered := false, provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- the lower-limit cell of the injection grid. -/
def R25425dcc500ab81e : Record InjectionRecoveryRegion :=
  { value := { periodLo := some 2.15, periodHi := some 2.61, radiusLo := 0.84, radiusHi := 1.08,
               injectionsPerCell := some 137, anyRecovered := false, provenance := .thisPaper },
    intake := arXiv_2611_21758_intake }

/-- Claim 1: yielding 23,339 threshold crossing events -/
theorem arXiv_2611_21758_claim_1 : Rada10024bd612727.value.count = 23339 := by decide +kernel

/-- Claim 2: retains 558 detections corresponding to 525 distinct signals with converged transit fits and periods of 0.51-9.10 days -/
theorem arXiv_2611_21758_claim_2 :
    Rfed6e85f1215f7df.value.count = 558 ∧ Rfb763a5649d73744.value.count = 525 ∧
    R6500e1f905b1e43c.value.lo = 0.51 ∧ R6500e1f905b1e43c.value.hi = 9.10 := by decide +kernel

/-- Claim 3: Of these, 482 lie on stars without TOI, CTOI, or NASA Exoplanet Archive transiting-planet entries -/
theorem arXiv_2611_21758_claim_3 :
    Re1ca1c606c0d6c3f.value.count = 482 ∧
    Re1ca1c606c0d6c3f.value.count ≤ Rfb763a5649d73744.value.count := by decide +kernel

/-- Claim 4: Orbit-scrambling predicts 329 false alarms among the 558 detections, all but 14 of them among the 408 below Multiple Event Statistic 8 -/
theorem arXiv_2611_21758_claim_4 :
    R1d89777411d84592.value.count = 329 ∧ Rfed6e85f1215f7df.value.count = 558 ∧
    R62bcb7ed9ad9e50f.value.count = 14 ∧ R62bcb7ed9ad9e50f.value.side = MESSide.atOrAbove ∧
    R62bcb7ed9ad9e50f.value.mesBound = 8 ∧
    R74c21d4c3c69635e.value.count = 408 ∧ R74c21d4c3c69635e.value.side = MESSide.below ∧
    R74c21d4c3c69635e.value.mesBound = 8 ∧
    R1d89777411d84592.value.count - R62bcb7ed9ad9e50f.value.count ≤ R74c21d4c3c69635e.value.count := by
  decide +kernel

/-- Claim 5: TRICERATOPS favors a planetary origin for 262 of 525 candidates (232 new) -/
theorem arXiv_2611_21758_claim_5 :
    Rd0c0cce0f7b79708.value.count = 262 ∧ Rb9de1f4666e2daf2.value.count = 525 ∧
    Rd0c0cce0f7b79708.value.count ≤ Rb9de1f4666e2daf2.value.count ∧
    Rfa4c8e25bc26c78b.value.count = 232 ∧
    Rfa4c8e25bc26c78b.value.count ≤ Rd0c0cce0f7b79708.value.count := by decide +kernel

/-- Claim 6: it also excludes resolved-neighbor eclipses for 105 -/
theorem arXiv_2611_21758_claim_6 :
    R8360d6fb6a9de45e.value.count = 105 ∧ R8360d6fb6a9de45e.value.nearbyEclipseExcluded = true ∧
    R8360d6fb6a9de45e.value.planetaryOriginFavored = true := by decide +kernel

/-- Claim 7: Known planets and TOI candidates survive vetting at 1.01 +/- 0.07 of the injection-predicted rate
    (Lean reads the sign in the claim as opening a nested comment; this note closes it: -/ -/
theorem arXiv_2611_21758_claim_7 :
    Rae10abbb78413e9d.value.value = 1.01 ∧ Rae10abbb78413e9d.value.errUp = some 0.07 ∧
    Rae10abbb78413e9d.value.errDown = some 0.07 := by decide +kernel

/-- Claim 8: we infer 0.81 +/- 0.44 planets per star for periods between 1.0-10.0 days and planet radii between 0.5-11.0 Earth radii
    The paper reports +0.42 and -0.44; the symmetric plus-or-minus 0.44 is read as the larger of the two sides.
    (Lean reads the sign in the claim as opening a nested comment; this note closes it: -/ -/
theorem arXiv_2611_21758_claim_8 :
    R9d18ff741f8b2bd2.value.rate = 0.81 ∧ R9d18ff741f8b2bd2.value.errDown = 0.44 ∧
    R9d18ff741f8b2bd2.value.errUp ≤ 0.44 ∧
    R9d18ff741f8b2bd2.value.periodLo = 1.0 ∧ R9d18ff741f8b2bd2.value.periodHi = 10.0 ∧
    R9d18ff741f8b2bd2.value.radiusLo = 0.5 ∧ R9d18ff741f8b2bd2.value.radiusHi = 11.0 := by
  decide +kernel

/-- Claim 9: This is a lower limit, because our injections recover few or no planets near and below 1 Earth radii and assume central transits
    Proved: the rate is reported as a lower limit; no injection was recovered in the grid cell spanning 1 Earth radius that holds detections, nor in the row below it; all injections have impact parameter zero.
    not stated: few: the paper gives no recovery fraction that counts as "few"; only the "no" part is proved, for the recorded cells. -/
theorem arXiv_2611_21758_claim_9 :
    R9d18ff741f8b2bd2.value.bound = BoundKind.lowerLimit ∧
    R25425dcc500ab81e.value.anyRecovered = false ∧
    R25425dcc500ab81e.value.radiusLo ≤ 1 ∧ 1 ≤ R25425dcc500ab81e.value.radiusHi ∧
    R4f3a878efc16cde2.value.anyRecovered = false ∧ R4f3a878efc16cde2.value.radiusHi ≤ 1 ∧
    R3b1d139346fb7d67.value.impactParameter = 0 := by decide +kernel

end Organum

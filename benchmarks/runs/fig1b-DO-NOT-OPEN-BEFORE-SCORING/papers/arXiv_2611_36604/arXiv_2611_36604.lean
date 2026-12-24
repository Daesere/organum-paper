import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_36604_intake : Intake :=
  { source := "sha256:4a3a032e0e345141ef6ec2e7b8176a4c2c492b6c288e351e8c3b311c32e84db4", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+0a07e8c7c9a6", submitter := "organum-reader" }

/-- how the text qualifies a reported number. `asStated`: printed with no qualifier.
    `approximately`: printed with a qualifier such as `~`, `≈`, `≳`, "approximately" or "about". -/
inductive NumberQualifier where
  | asStated
  | approximately
  deriving DecidableEq

/-- which orbital distance a separation range refers to: the semi-major axis, the
    projected separation, or not stated in the text. -/
inductive SeparationKind where
  | semiMajorAxis
  | projected
  | unstated
  deriving DecidableEq

/-- a range of orbital separations of companions around a host star, from `lowAu`
    to `highAu`, in astronomical units (au). -/
structure AuRange where
  kind   : SeparationKind
  lowAu  : Rat
  highAu : Rat
  deriving DecidableEq

/-- which companions a sensitivity or occurrence statement covers: those above a
    mass in Jupiter masses, or those above an effective temperature in kelvin. -/
inductive CompanionCut where
  | massAboveMJup (mJup : Rat)
  | teffAboveK (kelvin : Rat)
  deriving DecidableEq

/-- an occurrence rate with its unit: a fraction of 1, or a percentage. -/
inductive RateValue where
  | fraction (x : Rat)
  | percent (x : Rat)
  deriving DecidableEq

/-- a rate value expressed in per cent. -/
def RateValue.asPercent : RateValue → Rat
  | .fraction x => x * 100
  | .percent x => x

/-- the outcome of a search for companions over a sample of host stars: how many
    targets were searched and which companions were confirmed as physically
    associated with their hosts. -/
structure CompanionSearchOutcome where
  hosts               : String
  instrument          : String
  targets             : Nat
  confirmedCompanions : List String
  source              : String

/-- a region of the companion mass and separation plane over which a survey's
    detection probability is reported to exceed a level (in per cent). -/
structure DetectionProbabilityRegion where
  survey              : String
  map                 : String
  evolutionaryModel   : String
  method              : String
  exceedsPercent      : Rat
  massAboveMJup       : Rat
  massQualifier       : NumberQualifier
  separation          : AuRange
  separationQualifier : NumberQualifier
  source              : String

/-- an upper limit, at a stated confidence (per cent), on the fraction of host stars
    that have companions of a kind over a separation range. -/
structure OccurrenceUpperLimit where
  hosts               : String
  survey              : String
  cut                 : CompanionCut
  cutQualifier        : NumberQualifier
  separation          : AuRange
  separationQualifier : NumberQualifier
  limit               : RateValue
  limitQualifier      : NumberQualifier
  confidencePercent   : Rat
  method              : String
  source              : String

/-- how an occurrence-rate upper limit (per cent) changes when it is recomputed
    for a sample under a stated scenario. -/
structure UpperLimitChange where
  survey            : String
  region            : String
  confidencePercent : Rat
  beforePercent     : Rat
  afterPercent      : Rat
  qualifier         : NumberQualifier
  hosts             : String
  scenario          : String
  method            : String
  source            : String

/-- outcome of the ERIS/NIX survey: targets searched and confirmed substellar companions (none). -/
def R49ae93d78d23b6bf : Record CompanionSearchOutcome :=
  { value :=
      { hosts := "high-mass white dwarfs, remnants of intermediate-mass stars"
        instrument := "ERIS/NIX at the VLT, high-contrast imaging"
        targets := 19
        confirmedCompanions := []
        source := "this paper" },
    intake := arXiv_2611_36604_intake }

/-- region of the sample-averaged detection probability map (ATMO NEQ strong) where detection probability exceeds the stated level. -/
def R5ebc8c761e8aa316 : Record DetectionProbabilityRegion :=
  { value :=
      { survey := "ERIS/NIX H-band high-contrast imaging survey of high-mass white dwarfs"
        map := "sample-averaged detection probability map in the mass and semi-major-axis plane"
        evolutionaryModel := "ATMO NEQ strong"
        method := "EXO-DMC orbital realizations per grid point, isotropic inclinations, eccentricity uniform; detectable if inside the field of view and above the minimum detectable mass at that separation"
        exceedsPercent := 50
        massAboveMJup := 12
        massQualifier := .asStated
        separation := { kind := .semiMajorAxis, lowAu := 20, highAu := 250 }
        separationQualifier := .approximately
        source := "this paper" },
    intake := arXiv_2611_36604_intake }

/-- the survey's upper limit on the substellar companion occurrence rate in its most sensitive region. -/
def R0d2bca80719b64a2 : Record OccurrenceUpperLimit :=
  { value :=
      { hosts := "high-mass white dwarfs observed in this survey"
        survey := "ERIS/NIX H-band high-contrast imaging survey"
        cut := .massAboveMJup 12
        cutQualifier := .approximately
        separation := { kind := .semiMajorAxis, lowAu := 50, highAu := 100 }
        separationQualifier := .approximately
        limit := .fraction 0.16
        limitQualifier := .approximately
        confidencePercent := 95
        method := "binomial zero-detection probability combining the detection probability maps of all targets (ATMO NEQ strong), assuming no confirmed companions were detected"
        source := "this paper" },
    intake := arXiv_2611_36604_intake }

/-- change of the upper limit when potential merger products are accounted for statistically. -/
def R050817a191aa2896 : Record UpperLimitChange :=
  { value :=
      { survey := "ERIS/NIX H-band high-contrast imaging survey"
        region := "region of highest survey sensitivity"
        confidencePercent := 95
        beforePercent := 16
        afterPercent := 26
        qualifier := .approximately
        hosts := "putative non-merger subsamples, white dwarfs formed through single-star evolution"
        scenario := "limiting scenario in which merger remnants do not retain substellar companions; mass-dependent merger probability for a small common envelope efficiency from Temmink et al."
        method := "merger flags drawn per mass realisation; upper limit recomputed on each non-merger subsample and averaged over realisations"
        source := "this paper" },
    intake := arXiv_2611_36604_intake }

/-- the DODO survey's upper limit on wide companions to white dwarfs, as reported by this paper. -/
def R5c8119644251853f : Record OccurrenceUpperLimit :=
  { value :=
      { hosts := "nearby white dwarfs of the DODO survey"
        survey := "DODO survey, multi-epoch J-band imaging"
        cut := .teffAboveK 500
        cutQualifier := .approximately
        separation := { kind := .projected, lowAu := 60, highAu := 200 }
        separationQualifier := .asStated
        limit := .percent 5
        limitQualifier := .asStated
        confidencePercent := 90
        method := "completeness analysis; tentatively inferred"
        source := "cited: Hogan et al. (DODO)" },
    intake := arXiv_2611_36604_intake }

/-- the NICI campaign's upper limit on planets above four Jupiter masses around B- and A-type stars. -/
def R965f5bf5bc1992d2 : Record OccurrenceUpperLimit :=
  { value :=
      { hosts := "young B- and A-type stars"
        survey := "Gemini NICI Planet-Finding Campaign"
        cut := .massAboveMJup 4
        cutQualifier := .asStated
        separation := { kind := .unstated, lowAu := 59, highAu := 460 }
        separationQualifier := .asStated
        limit := .percent 20
        limitQualifier := .asStated
        confidencePercent := 95
        method := "Monte Carlo simulations"
        source := "cited: Nielsen et al. (NICI)" },
    intake := arXiv_2611_36604_intake }

/-- the NICI campaign's upper limit on planets above ten Jupiter masses around B- and A-type stars. -/
def R5fdadd7409524642 : Record OccurrenceUpperLimit :=
  { value :=
      { hosts := "young B- and A-type stars"
        survey := "Gemini NICI Planet-Finding Campaign"
        cut := .massAboveMJup 10
        cutQualifier := .asStated
        separation := { kind := .unstated, lowAu := 38, highAu := 650 }
        separationQualifier := .asStated
        limit := .percent 10
        limitQualifier := .asStated
        confidencePercent := 95
        method := "Monte Carlo simulations"
        source := "cited: Nielsen et al. (NICI)" },
    intake := arXiv_2611_36604_intake }

/-- Claim 1: We find no confirmed substellar companions. -/
theorem arXiv_2611_36604_claim_1 :
    R49ae93d78d23b6bf.value.confirmedCompanions = [] := by
  decide +kernel

/-- Claim 2: Detection probabilities exceed $50\%$ for companions more massive than $\sim12\,M_{\rm Jup}$ at $\sim20$--$250$ au. -/
theorem arXiv_2611_36604_claim_2 :
    R5ebc8c761e8aa316.value.exceedsPercent = 50 ∧
    R5ebc8c761e8aa316.value.massAboveMJup = 12 ∧
    R5ebc8c761e8aa316.value.separation.lowAu = 20 ∧
    R5ebc8c761e8aa316.value.separation.highAu = 250 := by
  decide +kernel

/-- Claim 3: The $95\%$ confidence upper limit on their occurrence rate is $\sim16\%$ at $50$--$100$ au. -/
theorem arXiv_2611_36604_claim_3 :
    R0d2bca80719b64a2.value.confidencePercent = 95 ∧
    R0d2bca80719b64a2.value.limit.asPercent = 16 ∧
    R0d2bca80719b64a2.value.separation.lowAu = 50 ∧
    R0d2bca80719b64a2.value.separation.highAu = 100 := by
  decide +kernel

/-- Claim 4: Accounting statistically for potential merger products raises the limit for the putative population of WDs resulting from isolated stellar evolution to $\sim26\%$. -/
theorem arXiv_2611_36604_claim_4 :
    R050817a191aa2896.value.beforePercent < R050817a191aa2896.value.afterPercent ∧
    R050817a191aa2896.value.afterPercent = 26 := by
  decide +kernel

/-- Claim 5: The inferred occurrence rate is broadly consistent with previous constraints, although differences in sensitivity and orbital coverage limit direct comparisons.
    not stated: broadly consistent: the paper gives no test of when an upper limit is consistent with previous limits or measured rates.
    Proved part: the separation coverage and the companion selection of this survey's limit differ from those of the DODO and NICI limits it is compared with. -/
theorem arXiv_2611_36604_claim_5 :
    (R0d2bca80719b64a2.value.separation.lowAu, R0d2bca80719b64a2.value.separation.highAu) ≠
      (R5c8119644251853f.value.separation.lowAu, R5c8119644251853f.value.separation.highAu) ∧
    (R0d2bca80719b64a2.value.separation.lowAu, R0d2bca80719b64a2.value.separation.highAu) ≠
      (R965f5bf5bc1992d2.value.separation.lowAu, R965f5bf5bc1992d2.value.separation.highAu) ∧
    (R0d2bca80719b64a2.value.separation.lowAu, R0d2bca80719b64a2.value.separation.highAu) ≠
      (R5fdadd7409524642.value.separation.lowAu, R5fdadd7409524642.value.separation.highAu) ∧
    R0d2bca80719b64a2.value.cut ≠ R5c8119644251853f.value.cut ∧
    R0d2bca80719b64a2.value.cut ≠ R965f5bf5bc1992d2.value.cut ∧
    R0d2bca80719b64a2.value.cut ≠ R5fdadd7409524642.value.cut := by
  decide +kernel

end Organum

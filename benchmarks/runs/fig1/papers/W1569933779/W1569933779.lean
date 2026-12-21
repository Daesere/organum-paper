import Organum.Core

namespace Organum

/-- how this file came in. -/
def W1569933779_intake : Intake :=
  { source := "sha256:4869a28b383dc10c2a4bca0a2a7288ce04bfd86338c7e150faac4a64465c6714", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- A span of fishing seasons that a reported fishery figure refers to,
    in the form the source gives it. -/
inductive FishingSeasons where
  /-- The spring seasons of the listed calendar years. -/
  | springs (years : List Nat)
  /-- The season a stated number of years before a stated reference year.
      The source words it this way and does not give the calendar year
      directly. -/
  | yearsBefore (years : Nat) (reference : Nat)
  deriving DecidableEq

/-- The English ordinal word that names the denominator of a fraction stated
    in words, such as the "tenth" in "one-tenth". -/
inductive FractionOrdinal where
  /-- "half": denominator two. -/
  | half
  /-- "third": denominator three. -/
  | third
  /-- "quarter" or "fourth": denominator four. -/
  | quarter
  /-- "fifth": denominator five. -/
  | fifth
  /-- "sixth": denominator six. -/
  | sixth
  /-- "seventh": denominator seven. -/
  | seventh
  /-- "eighth": denominator eight. -/
  | eighth
  /-- "ninth": denominator nine. -/
  | ninth
  /-- "tenth": denominator ten. -/
  | tenth
  /-- "eleventh": denominator eleven. -/
  | eleventh
  /-- "twelfth": denominator twelve. -/
  | twelfth
  deriving DecidableEq

/-- The denominator an English fraction ordinal names. -/
def FractionOrdinal.denominator : FractionOrdinal → Nat
  | .half => 2
  | .third => 3
  | .quarter => 4
  | .fifth => 5
  | .sixth => 6
  | .seventh => 7
  | .eighth => 8
  | .ninth => 9
  | .tenth => 10
  | .eleventh => 11
  | .twelfth => 12

/-- A fraction as the source states it in words: a cardinal numerator and
    an ordinal denominator word (e.g. "one-tenth" is numerator one and
    ordinal `tenth`). It keeps the source's wording; its numeric value is
    given by `SpokenFraction.value`. -/
structure SpokenFraction where
  /-- The numerator, as the cardinal the source states. -/
  numerator : Nat
  /-- The ordinal word naming the denominator. -/
  ordinal : FractionOrdinal
  deriving DecidableEq

/-- The numeric value of a fraction stated in words. -/
def SpokenFraction.value (f : SpokenFraction) : Rat :=
  (f.numerator : Rat) / (f.ordinal.denominator : Rat)

/-- How a figure about one river's shad run was obtained from fishermen's
    recollection of their own catches, with who was asked and how. -/
structure FishermenRecall where
  /-- The river the figure is about. -/
  river : String
  /-- The stretch of that river, as the source words it. -/
  stretch : String
  /-- How many fishermen were interviewed on this stretch; `none` if not stated. -/
  fishermenInterviewed : Option Nat
  /-- Who counted as a respondent. -/
  respondents : String
  /-- How the answers were collected and turned into the figure. -/
  procedure : String

/-- A stated ratio of the shad run on one river stretch in recent seasons to
    the run in past seasons, as a fraction in words, recent over past. It has
    no unit. -/
structure ShadRunRatio where
  /-- How the ratio was obtained. -/
  basis : FishermenRecall
  /-- What was compared between the two periods. -/
  quantity : String
  /-- The recent seasons. -/
  recent : FishingSeasons
  /-- The past seasons. -/
  past : FishingSeasons
  /-- The ratio as stated, recent over past. -/
  ratio : SpokenFraction

/-- A stated number of shad taken per net on one river stretch in recent
    seasons and in past seasons. The unit is shad per net. The time span
    the count covers (per day's fishing, per season, ...) is recorded only
    if the source gives it. -/
structure ShadPerNetComparison where
  /-- How the figures were obtained. -/
  basis : FishermenRecall
  /-- The time span over which shad per net were counted; `none` if not stated. -/
  timeBasis : Option String
  /-- The recent seasons. -/
  recent : FishingSeasons
  /-- Shad taken per net in the recent seasons. -/
  recentPerNet : Rat
  /-- The past seasons. -/
  past : FishingSeasons
  /-- Shad taken per net in the past seasons. -/
  pastPerNet : Rat

/-- Respondent selection common to the 1917 Maryland river survey (my wording). -/
private def snyderRespondents : String :=
  "actual shad fishermen using pound nets or gill nets who had fished successively for fifteen or more years, urged to answer honestly and conservatively"

/-- Collection procedure common to the 1917 Maryland river survey (my wording). -/
private def snyderProcedure : String :=
  "each man individually recalled his smallest, largest and average catch per day's fishing in the recent springs and in the past springs, some consulting their own written records; the answers were tabulated and averages worked out by the author; how the stated figure was derived from the averages is not given"

/-- Pocomoke River, 1917 survey: shad reaching their natural spawning beds
    in 1916 and 1917 were one-tenth as many as in 1902 and 1903. The figure
    comes from the recollection of seventeen fishermen. Source: this paper. -/
def R1ed41590eef195c8 : Record ShadRunRatio :=
  { value :=
      { basis :=
          { river := "Pocomoke River"
            stretch := "from Pocomoke City to Snowhill"
            fishermenInterviewed := some 17
            respondents := snyderRespondents
            procedure := snyderProcedure }
        quantity := "number of shad reaching their natural spawning beds on the river"
        recent := FishingSeasons.springs [1916, 1917]
        past := FishingSeasons.springs [1902, 1903]
        ratio := { numerator := 1, ordinal := FractionOrdinal.tenth } }
    intake := W1569933779_intake }

/-- Wicomico River, 1917 survey: shad returning in 1917 were one-twelfth as
    many as fifteen years before that date. The figure comes from the
    recollection of nineteen fishermen. Source: this paper. -/
def Rf9faf5fbaae4d40d : Record ShadRunRatio :=
  { value :=
      { basis :=
          { river := "Wicomico River"
            stretch := "from Salisbury to eight miles below that city"
            fishermenInterviewed := some 19
            respondents := snyderRespondents
            procedure := snyderProcedure }
        quantity := "number of shad returning to the river"
        recent := FishingSeasons.springs [1917]
        past := FishingSeasons.yearsBefore 15 1917
        ratio := { numerator := 1, ordinal := FractionOrdinal.twelfth } }
    intake := W1569933779_intake }

/-- Nanticoke River, 1917 survey: one shad taken per net in 1916 and 1917,
    against fifteen in the springs of 1902 and 1903. The figures come from
    the information given by twenty fishermen. The time span per net is not
    stated. Source: this paper. -/
def Re9023da0c4bdd8c9 : Record ShadPerNetComparison :=
  { value :=
      { basis :=
          { river := "Nanticoke River"
            stretch := "from Woodland, Del., to Sharptown, Md."
            fishermenInterviewed := some 20
            respondents := snyderRespondents
            procedure := snyderProcedure }
        timeBasis := none
        recent := FishingSeasons.springs [1916, 1917]
        recentPerNet := 1
        past := FishingSeasons.springs [1902, 1903]
        pastPerNet := 15 }
    intake := W1569933779_intake }

/-- Claim 1: It was shown from the testimony of these men that only one-tenth as many shad reached their natural spawning beds on that river in 1916 and 1917, as compared with 1902 and 1903. -/
theorem W1569933779_claim_1 :
    R1ed41590eef195c8.value.basis.river = "Pocomoke River" ∧
    R1ed41590eef195c8.value.basis.fishermenInterviewed = some 17 ∧
    R1ed41590eef195c8.value.recent = FishingSeasons.springs [1916, 1917] ∧
    R1ed41590eef195c8.value.past = FishingSeasons.springs [1902, 1903] ∧
    R1ed41590eef195c8.value.ratio = { numerator := 1, ordinal := FractionOrdinal.tenth } ∧
    R1ed41590eef195c8.value.ratio.value = 1 / 10 :=
  ⟨rfl, rfl, rfl, rfl, rfl, by decide +kernel⟩

/-- Claim 2: On the Wicomico River from Salisbury to eight miles below that city, according to the testimony of nineteen fishermen, but one-twelfth as many shad returned in 1917 as did fifteen years before that date. -/
theorem W1569933779_claim_2 :
    Rf9faf5fbaae4d40d.value.basis.river = "Wicomico River" ∧
    Rf9faf5fbaae4d40d.value.basis.fishermenInterviewed = some 19 ∧
    Rf9faf5fbaae4d40d.value.recent = FishingSeasons.springs [1917] ∧
    Rf9faf5fbaae4d40d.value.past = FishingSeasons.yearsBefore 15 1917 ∧
    Rf9faf5fbaae4d40d.value.ratio = { numerator := 1, ordinal := FractionOrdinal.twelfth } ∧
    Rf9faf5fbaae4d40d.value.ratio.value = 1 / 12 :=
  ⟨rfl, rfl, rfl, rfl, rfl, by decide +kernel⟩

/-- Claim 3: According to the information given but one shad was taken per net in 1916 and 1917 as compared with fifteen during the springs of 1902 and 1903. -/
theorem W1569933779_claim_3 :
    Re9023da0c4bdd8c9.value.basis.river = "Nanticoke River" ∧
    Re9023da0c4bdd8c9.value.recent = FishingSeasons.springs [1916, 1917] ∧
    Re9023da0c4bdd8c9.value.recentPerNet = 1 ∧
    Re9023da0c4bdd8c9.value.past = FishingSeasons.springs [1902, 1903] ∧
    Re9023da0c4bdd8c9.value.pastPerNet = 15 :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

end Organum

import Organum.Core
import Organum.W3214805603

/-!
# W3125483365

LDL cholesterol of 28 people with obesity in Ujungloe sub-district, Bulukumba,
Indonesia, counted by level (normal, high limit, high). The paper gives four
sets of counts that do not all agree: 12, 13, 3 and then 9, 17, 2 in the
abstract, and 10, 16, 2 in Table 2 and in the Discussion, where two of the
percentages differ from those of the table. Each set is a record. The claim is
the first set of the abstract, and the theorem states it over that record only;
it does not settle which set is right.
-/

namespace Organum

/-- how this file came in. -/
def W3125483365_intake : Intake :=
  { source := "sha256:1788073dfdd85cc624410b1538bfce24b8ef40d6b8ad78701ee032665312874b", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9a8e7e783245+organum@v0.2.0+3b9d37b95732", submitter := "organum-reader" }

/-- the people examined in a cross-sectional study: who they are, where, the
    population they were taken from, the design, how they were selected, the
    criteria stated, the period of the study, and how many there were. `none`
    means the paper does not say. Unlike `SurveyedGroup`, the period may be
    unknown and no questionnaire or phases of data collection are implied. -/
structure CrossSectionSample where
  people      : String
  setting     : String
  population  : Option String
  design      : String
  howSelected : Option String
  criteria    : List String
  period      : Option (CalendarDay × CalendarDay)
  size        : Nat

/-- how the concentration of a substance was determined: the substance, the
    specimen, the method, the instrument and the unit of the result. `none`
    means the paper does not say. Unlike `SerumAssay`, it does not require a
    wavelength or an instrument and is not limited to serum. -/
structure AnalyteDetermination where
  analyte    : String
  specimen   : Option String
  method     : Option String
  instrument : Option String
  unit       : Option String

/-- the limits printed for a class of concentrations, in the unit of the
    determination: below a number, or from a lowest to a highest number.
    Unlike the limits in `ReferenceLimitReport`, they define a class and need
    not describe normal values. -/
inductive ConcentrationLimits where
  | below (upper : Rat)
  | range (lowest highest : Rat)

/-- a class into which measured concentrations are sorted: its label and its
    limits (`none`: not stated where the class is used). Unlike `AnswerRange`,
    it is about a measured concentration, not answers to a question. -/
structure ConcentrationClass where
  label  : String
  limits : Option ConcentrationLimits

/-- how many of those examined fall into one class of concentrations, with the
    percentage printed beside the count (`none`: none printed). Unlike
    `AssayMeanSD`, it is a count and not a mean. -/
structure ConcentrationClassCount where
  category : ConcentrationClass
  count    : Nat
  percent  : Option PrintedNumber

/-- one report of how a sample is distributed over classes of a measured
    concentration: the sample, the determination, what is counted, the total
    the counts are out of, the count in each class, and where the report
    stands. Unlike `SerumPanelSummary`, it holds counts by class and not means
    and standard deviations. -/
structure ConcentrationDistribution where
  sample   : CrossSectionSample
  measured : AnalyteDetermination
  counted  : String
  total    : Nat
  rows     : List ConcentrationClassCount
  origin   : ValueOrigin

/-- the report `d` gives the count `k` for the class `c`. -/
def ConcentrationDistribution.HasCount (d : ConcentrationDistribution)
    (c : ConcentrationClass) (k : Nat) : Prop :=
  ∃ r, r ∈ d.rows ∧ r.category = c ∧ r.count = k

/-- the 28 people with obesity examined in this paper. -/
def bulukumbaObeseSample : CrossSectionSample :=
  { people := "people with obesity"
    setting := "Ujungloe sub-district, Bulukumba Regency, Indonesia"
    population := some "all people with obesity in Bulukumba Regency"
    design := "descriptive, observational, cross-sectional"
    howSelected := some "purposive sampling"
    criteria := ["body mass index given as from 25.0 to over 30 kg/m²"]
    period := none
    size := 28 }

/-- the determination of LDL cholesterol in this paper. -/
def bulukumbaLdlDetermination : AnalyteDetermination :=
  { analyte := "low-density lipoprotein (LDL) cholesterol"
    specimen := some "serum"
    method := some "fully automatic method; cholesterol determined after enzymatic hydrolysis and oxidation"
    instrument := none
    unit := some "mg/dl" }

/-- the class of normal LDL cholesterol, as the abstract uses it, without
    stating limits. -/
def ldlNormalUnstated : ConcentrationClass :=
  { label := "normal", limits := none }

/-- the class of LDL cholesterol at the high limit, as the abstract uses it,
    without stating limits. -/
def ldlHighLimitUnstated : ConcentrationClass :=
  { label := "high limit", limits := none }

/-- the class of high LDL cholesterol, as the abstract uses it, without stating
    limits. -/
def ldlHighUnstated : ConcentrationClass :=
  { label := "high", limits := none }

/-- the class of normal LDL cholesterol with the limit printed in Table 2 and
    the Discussion: below 100 mg/dl. -/
def ldlNormalBelow100 : ConcentrationClass :=
  { label := "normal", limits := some (.below 100) }

/-- the class of LDL cholesterol at the high limit with the limits printed in
    Table 2 and the Discussion: 129 to 159 mg/dl. -/
def ldlHighLimit129To159 : ConcentrationClass :=
  { label := "high limit", limits := some (.range 129 159) }

/-- the class of high LDL cholesterol with the limits printed in Table 2 and
    the Discussion: 160 to 190 mg/dl. -/
def ldlHigh160To190 : ConcentrationClass :=
  { label := "high", limits := some (.range 160 190) }

/-- a report of this paper on the LDL cholesterol classes of its 28 people. -/
def bulukumbaLdlReport (counted : String) (rows : List ConcentrationClassCount)
    (place : String) : ConcentrationDistribution :=
  { sample := bulukumbaObeseSample
    measured := bulukumbaLdlDetermination
    counted := counted
    total := 28
    rows := rows
    origin := .thisPaper place }

/-- the first set of counts in the abstract: 12 normal, 13 high limit, 3 high. -/
def Ree0d80f3574dabe5 : Record ConcentrationDistribution :=
  { value := bulukumbaLdlReport "samples"
      [ { category := ldlNormalUnstated, count := 12, percent := none },
        { category := ldlHighLimitUnstated, count := 13, percent := none },
        { category := ldlHighUnstated, count := 3, percent := none } ]
      "abstract, first of the two sets of counts given there"
    intake := W3125483365_intake }

/-- the second set of counts in the abstract: 9 normal, 17 high limit, 2 high.
    The paper does not say how it relates to the first set. -/
def Rdf2feef8dd40c36c : Record ConcentrationDistribution :=
  { value := bulukumbaLdlReport "serum samples"
      [ { category := ldlNormalUnstated, count := 9, percent := none },
        { category := ldlHighLimitUnstated, count := 17, percent := none },
        { category := ldlHighUnstated, count := 2, percent := none } ]
      "abstract, second of the two sets of counts given there"
    intake := W3125483365_intake }

/-- the counts of Table 2: 10 normal, 16 high limit, 2 high. -/
def R1f3416d1daa3ce0b : Record ConcentrationDistribution :=
  { value := bulukumbaLdlReport "respondents"
      [ { category := ldlNormalBelow100, count := 10, percent := some ⟨35.7, 1⟩ },
        { category := ldlHighLimit129To159, count := 16, percent := some ⟨57.1, 1⟩ },
        { category := ldlHigh160To190, count := 2, percent := some ⟨7.1, 1⟩ } ]
      "Table 2 (headed cholesterol; the text below it says LDL cholesterol)"
    intake := W3125483365_intake }

/-- the counts of the Discussion: 10 normal, 16 high limit, 2 high. The first
    two percentages printed there, 32.1 and 60.7, differ from Table 2. -/
def Rf6f3c6ff9c003ef2 : Record ConcentrationDistribution :=
  { value := bulukumbaLdlReport "people"
      [ { category := ldlNormalBelow100, count := 10, percent := some ⟨32.1, 1⟩ },
        { category := ldlHighLimit129To159, count := 16, percent := some ⟨60.7, 1⟩ },
        { category := ldlHigh160To190, count := 2, percent := some ⟨7.1, 1⟩ } ]
      "Discussion, first paragraph"
    intake := W3125483365_intake }

/-- the claim, as the abstract reports it: of the LDL cholesterol results in 28
    people with obesity, 12 were normal, 13 at the high limit and 3 high. It is
    stated over the abstract's first set of counts; the other records of this
    file hold the different counts the paper gives elsewhere. -/
theorem W3125483365_claim :
    Ree0d80f3574dabe5.value.sample = bulukumbaObeseSample ∧
    Ree0d80f3574dabe5.value.measured = bulukumbaLdlDetermination ∧
    Ree0d80f3574dabe5.value.total = 28 ∧
    Ree0d80f3574dabe5.value.HasCount ldlNormalUnstated 12 ∧
    Ree0d80f3574dabe5.value.HasCount ldlHighLimitUnstated 13 ∧
    Ree0d80f3574dabe5.value.HasCount ldlHighUnstated 3 :=
  ⟨rfl, rfl, rfl,
   ⟨_, List.Mem.head _, rfl, rfl⟩,
   ⟨_, List.Mem.tail _ (List.Mem.head _), rfl, rfl⟩,
   ⟨_, List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)), rfl, rfl⟩⟩

end Organum

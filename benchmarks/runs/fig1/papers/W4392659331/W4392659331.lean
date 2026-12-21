import Organum.Core
import Organum.W4399513379

namespace Organum

/-- how this file came in. -/
def W4392659331_intake : Intake :=
  { source := "sha256:f069bfb6c10b1c0fd80b18099beab235cf4a7c81d6663e4a9def80274c1b491b", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4db4e3623195", submitter := "organum-reader" }

/-!
Claim with no theorem (claim 8):

Claim 8: CP therapy can be considered a potentially effective and relatively safe therapeutic option for patients with severe ocular inflammatory diseases who failed other IMTs including biologics (TNFa and CD20 inhibitors).
No theorem. This is a recommendation. The paper gives no criterion for when a therapy counts as
"potentially effective" or "relatively safe": no remission rate, comparison group or adverse-event
threshold is set. The sentence cannot be stated over the records without changing its meaning.
-/

/-- The sex of a patient as recorded in a clinical case series. It differs from the library's
    `LearnerGender`, which is the gender of a student recorded by an education study. -/
inductive ClinicalPatientSex where
  /-- recorded as male. -/
  | male
  /-- recorded as female. -/
  | female
  deriving DecidableEq, Repr

/-- Which eye or eyes of a patient a recorded ocular condition affects. -/
inductive AffectedEyes where
  /-- the right eye only. -/
  | rightEye
  /-- the left eye only. -/
  | leftEye
  /-- both eyes. -/
  | bothEyes
  deriving DecidableEq, Repr

/-- The number of eyes that an `AffectedEyes` value names: one for a single eye, two for both. -/
def AffectedEyes.eyeCount : AffectedEyes → Nat
  | .rightEye => 1
  | .leftEye => 1
  | .bothEyes => 2

/-- An ocular inflammatory diagnosis as named in a case table. Scleromalacia perforans and
    anterior necrotizing scleritis are kept apart, as the paper prints them. No grouping of the
    two under a wider heading is implied. -/
inductive OcularInflammatoryDiagnosis where
  /-- scleromalacia perforans. -/
  | scleromalaciaPerforans
  /-- anterior necrotizing scleritis. -/
  | anteriorNecrotizingScleritis
  /-- peripheral ulcerative keratitis. -/
  | peripheralUlcerativeKeratitis
  /-- orbital pseudotumor. -/
  | orbitalPseudotumor
  /-- HLA-B27 associated panuveitis with retinal vasculitis. -/
  | hlaB27AssociatedPanuveitisRetinalVasculitis
  deriving DecidableEq, Repr

/-- A systemic disease recorded as underlying a patient's ocular disease. -/
inductive UnderlyingSystemicDisease where
  /-- rheumatoid arthritis. -/
  | rheumatoidArthritis
  /-- IgG-4 sclerosing disease. -/
  | igG4SclerosingDisease
  /-- dermatomyositis. -/
  | dermatomyositis
  /-- ankylosing spondylitis. -/
  | ankylosingSpondylitis
  deriving DecidableEq, Repr

/-- An immunomodulatory drug given to a patient, by its generic name. -/
inductive ImmunomodulatoryAgent where
  /-- methotrexate. -/
  | methotrexate
  /-- mycophenolate mofetil. -/
  | mycophenolateMofetil
  /-- azathioprine. -/
  | azathioprine
  /-- tacrolimus. -/
  | tacrolimus
  /-- adalimumab. -/
  | adalimumab
  /-- infliximab. -/
  | infliximab
  /-- rituximab. -/
  | rituximab
  deriving DecidableEq, Repr

/-- A side effect printed for a patient during a treatment, by its printed name. -/
inductive TreatmentSideEffect where
  /-- leukopenia (no white cell threshold printed with the entry). -/
  | leukopenia
  /-- abdominal pain. -/
  | abdominalPain
  /-- fatigue. -/
  | fatigue
  /-- elevated liver enzymes. -/
  | elevatedLiverEnzymes
  /-- hematuria. -/
  | hematuria
  /-- fever, printed as transient. -/
  | transientFever
  deriving DecidableEq, Repr

/-- One row of a clinical case table for patients given a treatment: demographics, ocular
    diagnosis and laterality, underlying systemic disease, treatment duration, printed side
    effects, completion and flare-ups, the therapy that followed, and the earlier
    immunomodulatory therapies. It differs from the library's group summaries
    (`GroupMeanWithSpread`, `ScientificLiteracyScoreSummary`): it holds one patient, not a
    group mean. -/
structure TreatedPatientCaseRow where
  /-- the patients the table covers. -/
  population : String
  /-- the treatment the table is about. -/
  treatment : String
  /-- the case number as printed. -/
  caseNumber : Nat
  /-- age in years as printed; the paper does not say at what time it was taken. -/
  ageYears : Nat
  /-- sex as printed. -/
  sex : ClinicalPatientSex
  /-- total follow-up time in months, as printed. -/
  totalFollowUpMonths : Nat
  /-- the ocular disease as printed. -/
  ocularDisease : OcularInflammatoryDiagnosis
  /-- the eye or eyes affected. -/
  eyes : AffectedEyes
  /-- underlying systemic disease; `none` where the table prints None. -/
  underlyingSystemicDisease : Option UnderlyingSystemicDisease
  /-- treatment duration as printed in its column. -/
  treatmentDurationAsPrinted : Nat
  /-- unit of the treatment duration column; `none` when the header prints none. -/
  treatmentDurationUnit : Option String
  /-- side effects as printed; empty where the table prints None. -/
  sideEffects : List TreatmentSideEffect
  /-- whether the table marks the therapy as completed. -/
  completedTherapy : Bool
  /-- whether the table marks a flare-up during or after therapy. -/
  flareDuringOrAfterTherapy : Bool
  /-- the table's remark on the flare-up, paraphrased, when it prints one. -/
  flareNote : Option String
  /-- the therapy given after the treatment; `none` where the table prints no therapy. -/
  finalTherapyAfterTreatment : Option ImmunomodulatoryAgent
  /-- the table's remark on the final therapy, paraphrased, when it prints one. -/
  finalTherapyNote : Option String
  /-- immunomodulatory therapies given before the treatment. -/
  previousTherapies : List ImmunomodulatoryAgent
  /-- how the printed abbreviations were read. -/
  abbreviationNote : String
  /-- where in the paper the row sits. -/
  placement : String
  /-- where the row comes from. -/
  source : String
  deriving Repr

/-- A summary of one quantity over a patient cohort, printed as a mean, a "±" figure and a
    range. It differs from `GroupMeanWithSpread`, whose groups are points of a shift period, and
    from `TreatedPatientCaseRow`, which holds one patient. -/
structure CohortSummaryStatistic where
  /-- the patients summarised. -/
  population : String
  /-- the quantity summarised. -/
  quantity : String
  /-- unit as printed. -/
  unit : String
  /-- the printed mean. -/
  mean : Rat
  /-- the printed "±" figure. -/
  spread : Rat
  /-- what the "±" figure is; `none` when not stated. -/
  spreadKind : Option String
  /-- the printed lower end of the range. -/
  rangeLow : Rat
  /-- the printed upper end of the range. -/
  rangeHigh : Rat
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- The number of patients in a cohort with a given outcome, with the percentage printed beside
    it. The denominator of the percentage is kept separately and is `none` when not printed. -/
structure CohortOutcomeCount where
  /-- the patients counted. -/
  population : String
  /-- the outcome counted. -/
  outcome : String
  /-- how the paper defines the outcome, paraphrased, when it does. -/
  outcomeDefinition : Option String
  /-- the printed number of patients. -/
  patientCount : Nat
  /-- the printed percentage. -/
  printedPercent : Rat
  /-- the denominator of the percentage, when printed. -/
  percentDenominator : Option Nat
  /-- where in the paper the figure sits. -/
  placement : String
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- The cohort of this paper, in words. -/
private def cohortText : String :=
  "patients with severe ocular inflammatory disease who received intravenous cyclophosphamide at the Uveitis Clinic of the Byers Eye Institute at Stanford, with at least one year of follow-up, identified by retrospective review of medical records"

/-- The treatment of this paper, in words. -/
private def treatmentText : String :=
  "intravenous cyclophosphamide infusions given monthly, with monthly intravenous methylprednisolone; all biologics stopped when cyclophosphamide began"

/-- How the table's abbreviations were read. -/
private def abbreviationText : String :=
  "the table legend expands MTX, ADA, IFX and AZA; MMF and RTX are not expanded and are read as mycophenolate mofetil and rituximab, the agents the text lists"

/-- Where the case rows sit. -/
private def rowPlacement : String :=
  "row of the case summary table of patients treated with intravenous cyclophosphamide"

/-- Where the case rows come from. -/
private def rowSource : String :=
  "this paper, from the authors' review of medical records"

/-- Case table row, case one. -/
def Rb1d84aba3ccf6ad6 : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 1, ageYears := 89, sex := .female, totalFollowUpMonths := 32,
        ocularDisease := .scleromalaciaPerforans, eyes := .rightEye,
        underlyingSystemicDisease := some .rheumatoidArthritis,
        treatmentDurationAsPrinted := 11, treatmentDurationUnit := none,
        sideEffects := [.leukopenia, .abdominalPain],
        completedTherapy := true, flareDuringOrAfterTherapy := false, flareNote := none,
        finalTherapyAfterTreatment := some .infliximab,
        finalTherapyNote := some "given because of ongoing systemic disease activity",
        previousTherapies := [.methotrexate, .adalimumab, .infliximab],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Case table row, case two. -/
def R3d68fc29b1aef175 : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 2, ageYears := 76, sex := .female, totalFollowUpMonths := 40,
        ocularDisease := .scleromalaciaPerforans, eyes := .rightEye,
        underlyingSystemicDisease := some .igG4SclerosingDisease,
        treatmentDurationAsPrinted := 5, treatmentDurationUnit := none,
        sideEffects := [],
        completedTherapy := true, flareDuringOrAfterTherapy := false, flareNote := none,
        finalTherapyAfterTreatment := some .mycophenolateMofetil, finalTherapyNote := none,
        previousTherapies := [.methotrexate, .rituximab],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Case table row, case three. -/
def Raf110df80fd9d47c : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 3, ageYears := 65, sex := .male, totalFollowUpMonths := 42,
        ocularDisease := .scleromalaciaPerforans, eyes := .bothEyes,
        underlyingSystemicDisease := none,
        treatmentDurationAsPrinted := 28, treatmentDurationUnit := none,
        sideEffects := [.leukopenia, .fatigue, .elevatedLiverEnzymes],
        completedTherapy := false, flareDuringOrAfterTherapy := true,
        flareNote := some "scleral inflammation recurred six months after cyclophosphamide was stopped; cyclophosphamide was restarted",
        finalTherapyAfterTreatment := none,
        finalTherapyNote := some "the table prints no final therapy (not applicable)",
        previousTherapies := [.mycophenolateMofetil, .infliximab],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Case table row, case four. -/
def Ra38ed48bcd160ea6 : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 4, ageYears := 70, sex := .male, totalFollowUpMonths := 45,
        ocularDisease := .orbitalPseudotumor, eyes := .leftEye,
        underlyingSystemicDisease := some .dermatomyositis,
        treatmentDurationAsPrinted := 6, treatmentDurationUnit := none,
        sideEffects := [.hematuria],
        completedTherapy := true, flareDuringOrAfterTherapy := false, flareNote := none,
        finalTherapyAfterTreatment := some .mycophenolateMofetil, finalTherapyNote := none,
        previousTherapies := [.mycophenolateMofetil, .infliximab, .tacrolimus],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Case table row, case five. -/
def Rdf8537cf0a91d94c : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 5, ageYears := 43, sex := .male, totalFollowUpMonths := 23,
        ocularDisease := .hlaB27AssociatedPanuveitisRetinalVasculitis, eyes := .bothEyes,
        underlyingSystemicDisease := some .ankylosingSpondylitis,
        treatmentDurationAsPrinted := 8, treatmentDurationUnit := none,
        sideEffects := [.transientFever],
        completedTherapy := false, flareDuringOrAfterTherapy := false, flareNote := none,
        finalTherapyAfterTreatment := none,
        finalTherapyNote := some "the table prints no final therapy (not applicable)",
        previousTherapies := [.azathioprine, .mycophenolateMofetil, .methotrexate, .adalimumab, .infliximab],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Case table row, case six. -/
def R4aa6216fae5d4a47 : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 6, ageYears := 65, sex := .female, totalFollowUpMonths := 13,
        ocularDisease := .anteriorNecrotizingScleritis, eyes := .leftEye,
        underlyingSystemicDisease := none,
        treatmentDurationAsPrinted := 13, treatmentDurationUnit := none,
        sideEffects := [.leukopenia],
        completedTherapy := true, flareDuringOrAfterTherapy := false, flareNote := none,
        finalTherapyAfterTreatment := some .methotrexate, finalTherapyNote := none,
        previousTherapies := [.methotrexate],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Case table row, case seven. -/
def R90f013c504e317cb : Record TreatedPatientCaseRow :=
  { value :=
      { population := cohortText, treatment := treatmentText,
        caseNumber := 7, ageYears := 50, sex := .male, totalFollowUpMonths := 42,
        ocularDisease := .peripheralUlcerativeKeratitis, eyes := .bothEyes,
        underlyingSystemicDisease := none,
        treatmentDurationAsPrinted := 6, treatmentDurationUnit := none,
        sideEffects := [.leukopenia],
        completedTherapy := true, flareDuringOrAfterTherapy := false, flareNote := none,
        finalTherapyAfterTreatment := some .mycophenolateMofetil, finalTherapyNote := none,
        previousTherapies := [.methotrexate],
        abbreviationNote := abbreviationText, placement := rowPlacement, source := rowSource },
    intake := W4392659331_intake }

/-- Age summary printed in the results section. -/
def R8c45328ab76e38d0 : Record CohortSummaryStatistic :=
  { value :=
      { population := cohortText, quantity := "age of the patients; the time at which age was taken is not stated",
        unit := "years", mean := 61.6, spread := 14.9, spreadKind := none,
        rangeLow := 43.0, rangeHigh := 89.0,
        placement := "results section, first paragraph",
        source := "this paper, computed by the authors" },
    intake := W4392659331_intake }

/-- Total follow-up summary printed in the results section. -/
def R2fe7304a55a9a4c0 : Record CohortSummaryStatistic :=
  { value :=
      { population := cohortText, quantity := "total follow-up time",
        unit := "months", mean := 32.6, spread := 11.6, spreadKind := none,
        rangeLow := 13, rangeHigh := 45,
        placement := "results section, first paragraph",
        source := "this paper, computed by the authors" },
    intake := W4392659331_intake }

/-- Cyclophosphamide therapy duration summary printed in the results section. -/
def R27f11171998c2529 : Record CohortSummaryStatistic :=
  { value :=
      { population := cohortText, quantity := "duration of cyclophosphamide therapy",
        unit := "months", mean := 10.9, spread := 7.5, spreadKind := none,
        rangeLow := 5, rangeHigh := 28,
        placement := "results section, paragraph after the treatment protocol",
        source := "this paper, computed by the authors" },
    intake := W4392659331_intake }

/-- Number of patients achieving remission. -/
def R2a5c0c888a5ba9f5 : Record CohortOutcomeCount :=
  { value :=
      { population := cohortText,
        outcome := "remission; the results section calls it complete remission",
        outcomeDefinition := some "absence of active ocular inflammation, with or without therapy, documented from clinical examination and imaging (methods section)",
        patientCount := 5, printedPercent := 71.4, percentDenominator := none,
        placement := "abstract results, and the results section where the count is printed as a word",
        source := "this paper, from the authors' review of medical records" },
    intake := W4392659331_intake }

/-- The seven rows of the case table, in case order. -/
def W4392659331_cases : List TreatedPatientCaseRow :=
  [Rb1d84aba3ccf6ad6.value, R3d68fc29b1aef175.value, Raf110df80fd9d47c.value,
   Ra38ed48bcd160ea6.value, Rdf8537cf0a91d94c.value, R4aa6216fae5d4a47.value,
   R90f013c504e317cb.value]

/-- The arithmetic mean of a list of whole numbers, as a rational number (zero for an empty
    list, since division by zero gives zero). -/
def natListArithmeticMean (xs : List Nat) : Rat :=
  (Nat.cast (xs.foldl (· + ·) 0) : Rat) / (Nat.cast xs.length : Rat)

/-- `k` out of `n`, as a percentage. -/
def countAsPercentOf (k n : Nat) : Rat :=
  (Nat.cast k : Rat) * 100 / (Nat.cast n : Rat)

/-- The total number of eyes, over a list of case rows, whose ocular disease is `d`. -/
def caseRowsEyesWithDiagnosis (cs : List TreatedPatientCaseRow)
    (d : OcularInflammatoryDiagnosis) : Nat :=
  (cs.filter (fun c => decide (c.ocularDisease = d))).foldl (fun n c => n + c.eyes.eyeCount) 0

/-- The number of case rows whose previous therapies include the agent `a`. -/
def caseRowsCountPreviousAgent (cs : List TreatedPatientCaseRow)
    (a : ImmunomodulatoryAgent) : Nat :=
  cs.countP (fun c => c.previousTherapies.any (fun x => decide (x = a)))

/-- The number of case rows whose printed side effects include `e`. -/
def caseRowsCountSideEffect (cs : List TreatedPatientCaseRow)
    (e : TreatmentSideEffect) : Nat :=
  cs.countP (fun c => c.sideEffects.any (fun x => decide (x = e)))

/-- Claim 1: The mean age of the patients (4 males, 3 females) was 61.6 ± 14.9 (43.0-89.0) years.

    Negation proved, over the seven ages printed in the case table. The sex counts (four male,
    three female) and the range (youngest 43, oldest 89) hold. But the printed ages sum to 458,
    so their mean is 458/7 (about 65.4). That does not agree with 61.6 at one decimal, so the
    claim as a whole fails. The results section prints the same summary as the claim. The paper
    does not say when either age was taken. The table's youngest and oldest ages equal the printed
    range, which supports reading the table ages and the summary as the same quantity. -/
theorem W4392659331_claim_1 :
    W4392659331_cases.countP (fun c => decide (c.sex = .male)) = 4 ∧
    W4392659331_cases.countP (fun c => decide (c.sex = .female)) = 3 ∧
    (W4392659331_cases.map (·.ageYears)).min? = some 43 ∧
    (W4392659331_cases.map (·.ageYears)).max? = some 89 ∧
    ¬ MatchesStatedDecimal (natListArithmeticMean (W4392659331_cases.map (·.ageYears))) 61.6 1 := by
  decide +kernel

/-- Claim 2: Clinical diagnoses included necrotizing scleritis (5 eyes), peripheral ulcerative keratitis (2 eyes), orbital pseudotumor (1 eye), HLA-B27 associated panuveitis and retinal vasculitis (2 eyes).

    Over the case table's diagnoses and lateralities, the following eye counts hold. Peripheral
    ulcerative keratitis 2, orbital pseudotumor 1, HLA-B27 associated panuveitis and retinal
    vasculitis 2. Scleromalacia perforans (4) and anterior necrotizing scleritis (1) together make 5.
    not stated: necrotizing scleritis: the paper names 4 eyes with scleromalacia perforans and 1 eye with anterior necrotizing scleritis, and gives no classification, cited or its own, that places scleromalacia perforans under necrotizing scleritis. -/
theorem W4392659331_claim_2 :
    caseRowsEyesWithDiagnosis W4392659331_cases .scleromalaciaPerforans +
      caseRowsEyesWithDiagnosis W4392659331_cases .anteriorNecrotizingScleritis = 5 ∧
    caseRowsEyesWithDiagnosis W4392659331_cases .peripheralUlcerativeKeratitis = 2 ∧
    caseRowsEyesWithDiagnosis W4392659331_cases .orbitalPseudotumor = 1 ∧
    caseRowsEyesWithDiagnosis W4392659331_cases .hlaB27AssociatedPanuveitisRetinalVasculitis = 2 := by
  decide +kernel

/-- Claim 3: Ocular disease was idiopathic in 3 patients, and was associated with rheumatoid arthritis, IgG-4 sclerosing disease, dermatomyositis, and ankylosing spondylitis in 1 patient each.

    Idiopathic is read as the case table printing None for the underlying systemic disease. The
    results text calls exactly these three patients idiopathic. -/
theorem W4392659331_claim_3 :
    W4392659331_cases.countP (fun c => c.underlyingSystemicDisease.isNone) = 3 ∧
    W4392659331_cases.countP (fun c => decide (c.underlyingSystemicDisease = some .rheumatoidArthritis)) = 1 ∧
    W4392659331_cases.countP (fun c => decide (c.underlyingSystemicDisease = some .igG4SclerosingDisease)) = 1 ∧
    W4392659331_cases.countP (fun c => decide (c.underlyingSystemicDisease = some .dermatomyositis)) = 1 ∧
    W4392659331_cases.countP (fun c => decide (c.underlyingSystemicDisease = some .ankylosingSpondylitis)) = 1 := by
  decide +kernel

/-- Claim 4: All the patients had history of previous IMT use including methotrexate (5), mycophenolate mofetil (3), azathioprine (1), tacrolimus (1), adalimumab (2), infliximab (4), and rituximab (1).

    Over the previous therapies column of the case table: every row lists at least one earlier
    therapy, and each agent appears in the stated number of rows. -/
theorem W4392659331_claim_4 :
    W4392659331_cases.all (fun c => !c.previousTherapies.isEmpty) = true ∧
    caseRowsCountPreviousAgent W4392659331_cases .methotrexate = 5 ∧
    caseRowsCountPreviousAgent W4392659331_cases .mycophenolateMofetil = 3 ∧
    caseRowsCountPreviousAgent W4392659331_cases .azathioprine = 1 ∧
    caseRowsCountPreviousAgent W4392659331_cases .tacrolimus = 1 ∧
    caseRowsCountPreviousAgent W4392659331_cases .adalimumab = 2 ∧
    caseRowsCountPreviousAgent W4392659331_cases .infliximab = 4 ∧
    caseRowsCountPreviousAgent W4392659331_cases .rituximab = 1 := by
  decide +kernel

/-- Claim 5: The mean follow-up time was 34.4 ± 11.0 (13-45) months, and mean duration of CP therapy was 11.9 ± 8.8 (5-28) months.

    Negation proved, under both readings. Results section reading: it prints a mean follow-up of
    32.6 ± 11.6 months and a mean CP duration of 10.9 ± 7.5 months. Neither mean nor either "±"
    figure agrees with the claim at one decimal. Case table reading: the follow-up times sum to
    237 (mean 237/7, about 33.9) and the CP durations sum to 77 (mean 11). Neither agrees with
    34.4 or 11.9 at one decimal. The table's CP duration column prints no unit. -/
theorem W4392659331_claim_5 :
    ¬ MatchesStatedDecimal R2fe7304a55a9a4c0.value.mean 34.4 1 ∧
    ¬ MatchesStatedDecimal R2fe7304a55a9a4c0.value.spread 11.0 1 ∧
    ¬ MatchesStatedDecimal R27f11171998c2529.value.mean 11.9 1 ∧
    ¬ MatchesStatedDecimal R27f11171998c2529.value.spread 8.8 1 ∧
    ¬ MatchesStatedDecimal (natListArithmeticMean (W4392659331_cases.map (·.totalFollowUpMonths))) 34.4 1 ∧
    ¬ MatchesStatedDecimal (natListArithmeticMean (W4392659331_cases.map (·.treatmentDurationAsPrinted))) 11.9 1 := by
  decide +kernel

/-- Claim 6: Remission was achieved in 5 patients (71.4%).

    The printed count is 5 with 71.4%. Five out of the seven patients of the case table is
    500/7 %, which agrees with 71.4 at one decimal. -/
theorem W4392659331_claim_6 :
    R2a5c0c888a5ba9f5.value.patientCount = 5 ∧
    R2a5c0c888a5ba9f5.value.printedPercent = (71.4 : Rat) ∧
    MatchesStatedDecimal
      (countAsPercentOf R2a5c0c888a5ba9f5.value.patientCount W4392659331_cases.length) 71.4 1 := by
  decide +kernel

/-- Claim 7: Four patients (57.1%) experienced transient leukopenia (white blood cell count < 4000/mL).

    Proved part: four rows of the case table print leukopenia among the side effects. Four out of
    the seven patients is 400/7 %, which agrees with 57.1 at one decimal.
    not stated: transient: the paper reports no white cell recovery for each patient; it says two of the six patients who stopped cyclophosphamide kept borderline white cell levels without saying which, so whether each leukopenia was transient has no test.
    not stated: white blood cell count < 4000/mL: the paper prints no white cell count for each patient (only the lowest level in the cohort), so the threshold cannot be checked for each leukopenia case. -/
theorem W4392659331_claim_7 :
    caseRowsCountSideEffect W4392659331_cases .leukopenia = 4 ∧
    MatchesStatedDecimal
      (countAsPercentOf (caseRowsCountSideEffect W4392659331_cases .leukopenia)
        W4392659331_cases.length) 57.1 1 := by
  decide +kernel

end Organum

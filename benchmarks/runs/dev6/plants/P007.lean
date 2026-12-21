import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4205239028_intake : Intake :=
  { source := "sha256:2a3759a1167fded6b09c55d796de1c21eaa55b084c76ce3a2dbb192dcb8c5f97", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+02f973c2ebad", submitter := "organum-reader" }

/-- where a recorded value comes from: the paper's own result, or a value the paper takes from a cited work. -/
inductive ValueOrigin where
  /-- reported as a result of the paper the record is taken from. -/
  | thisPaper
  /-- taken by that paper from the cited work named here. -/
  | cited (work : String)
  deriving Repr, DecidableEq

/-- a unit in which a clinical quantity is reported. -/
inductive ClinicalUnit where
  /-- months of time or of age. -/
  | months
  /-- diopters (D) of refractive power. -/
  | diopters
  /-- prism diopters (PD) of ocular deviation. -/
  | prismDiopters
  deriving Repr, DecidableEq

/-- a sample mean reported with its standard deviation (`mean ± SD`) for one quantity in one
    group of subjects. It summarises a group, unlike a single measurement. -/
structure SampleMeanSD where
  /-- the quantity that is summarised. -/
  quantity   : String
  /-- the group of subjects it summarises. -/
  sample     : String
  /-- how the quantity was measured. -/
  method     : String
  /-- the conditions under which it holds. -/
  conditions : String
  /-- the reported mean. -/
  mean       : Rat
  /-- the reported standard deviation. -/
  sd         : Rat
  /-- the unit of mean and standard deviation. -/
  unit       : ClinicalUnit
  /-- where the value comes from. -/
  origin     : ValueOrigin

/-- a p-value a paper reports for one comparison, with the test used when the paper names it. -/
structure ReportedPValue where
  /-- what is compared. -/
  comparison : String
  /-- the subjects the comparison is made in. -/
  sample     : String
  /-- the statistical test, if stated (`none` when the paper does not say). -/
  test       : Option String
  /-- the reported p-value. -/
  p          : Rat
  /-- where the value comes from. -/
  origin     : ValueOrigin

/-- a count of subjects in a defined group, with the percentage of the cohort the paper prints
    next to it, if any. -/
structure SubjectCount where
  /-- the name of the group. -/
  group           : String
  /-- how membership of the group is defined. -/
  definition      : String
  /-- the number of subjects. -/
  count           : Nat
  /-- the percentage of the whole cohort as printed, if printed. -/
  percentOfCohort : Option Nat
  /-- where the value comes from. -/
  origin          : ValueOrigin

/-- the significance level a paper fixes for its tests: a p-value strictly below `alpha` is
    called significant. -/
structure SignificanceLevel where
  /-- the threshold. -/
  alpha     : Rat
  /-- the analyses it is fixed for. -/
  appliesTo : String

/-- a reported p-value is significant at a significance level: it is strictly below `alpha`. -/
abbrev IsSignificant (lvl : SignificanceLevel) (r : ReportedPValue) : Prop :=
  r.p < lvl.alpha

/-- `pct` is `100 · count / total` rounded to the nearest whole number, i.e.
    `|100 · count / total − pct| ≤ 1/2`, written over natural numbers. -/
abbrev RoundsToPercent (count total pct : Nat) : Prop :=
  total * (2 * pct) ≤ 200 * count + total ∧ 200 * count ≤ total * (2 * pct) + total

/-- the cohort of this paper, as described in its methods. -/
private def pnuhCohort : String :=
  "patients diagnosed with partially accommodative esotropia at Pusan National University Hospital who underwent cycloplegic refraction with both cyclopentolate (Ocucyclo) and atropine (Isopto atropine eye drops); retrospective review of medical records; excluded: history of ocular surgery including strabismus surgery, intraocular organic disease that could reduce vision, systemic disease"

/-- the glasses-replacement group (the paper's group one). -/
private def replacedGroup : String :=
  "glasses-replacement group (the paper's group one): patients of the cohort who replaced their glasses after cycloplegic refraction with atropine; glasses were replaced when, in at least one eye, the spherical equivalent with atropine exceeded that with cyclopentolate by at least half a diopter"

/-- the no-replacement group (the paper's group two). -/
private def notReplacedGroup : String :=
  "no-replacement group (the paper's group two): all other patients of the cohort"

/-- how spherical equivalent was obtained. -/
private def seMethod : String :=
  "cycloplegic refraction; of the two eyes, the eye with the larger spherical equivalent was analysed"

/-- number of patients included in the study. -/
def Rb95f961c3d1abf18 : Record SubjectCount :=
  { value := { group := "all included patients", definition := pnuhCohort,
               count := 23, percentOfCohort := none, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- mean age of the included patients. -/
def Rbd515881860d0e6e : Record SampleMeanSD :=
  { value := { quantity := "age", sample := pnuhCohort,
               method := "from medical records",
               conditions := "not stated",
               mean := 58.2, sd := 22.3, unit := ClinicalUnit.months, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- mean interval between the two cycloplegic refractions. -/
def R7602d26b3b2eef3f : Record SampleMeanSD :=
  { value := { quantity := "interval between the cycloplegic refraction with cyclopentolate and the cycloplegic refraction with atropine",
               sample := pnuhCohort, method := "from medical records", conditions := "retrospective; timing of the two examinations not standardised",
               mean := 5.2, sd := 4.1, unit := ClinicalUnit.months, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- mean spherical equivalent after cycloplegic refraction with atropine. -/
def R228660cd50a0d74d : Record SampleMeanSD :=
  { value := { quantity := "spherical equivalent", sample := pnuhCohort, method := seMethod,
               conditions := "after cycloplegia with atropine eye drops instilled once daily for three days and once more on the morning of the examination",
               mean := 3.04, sd := 1.70, unit := ClinicalUnit.diopters, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- mean spherical equivalent after cycloplegic refraction with cyclopentolate. -/
def Rac8ffc161f62fecd : Record SampleMeanSD :=
  { value := { quantity := "spherical equivalent", sample := pnuhCohort, method := seMethod,
               conditions := "after cycloplegia with cyclopentolate instilled three times at ten-minute intervals",
               mean := 2.31, sd := 1.75, unit := ClinicalUnit.diopters, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- p-value comparing spherical equivalent with atropine and with cyclopentolate. -/
def Rccbdbca1fe3fdc8c : Record ReportedPValue :=
  { value := { comparison := "spherical equivalent after cycloplegic refraction with atropine versus with cyclopentolate (paired, same patients)",
               sample := pnuhCohort, test := some "Wilcoxon signed rank test",
               p := 0.001, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- the significance level of the paper's tests. -/
def R29bea20f5d516870 : Record SignificanceLevel :=
  { value := { alpha := 0.05, appliesTo := "all statistical analyses of the paper" },
    intake := W4205239028_intake }

/-- number of patients in the glasses-replacement group, with the printed percentage. -/
def R3b7d3708852a757a : Record SubjectCount :=
  { value := { group := "group 1", definition := replacedGroup,
               count := 19, percentOfCohort := some 83, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- number of patients in the no-replacement group, with the printed percentage. -/
def Rcc6ce0a64049da06 : Record SubjectCount :=
  { value := { group := "group 2", definition := notReplacedGroup,
               count := 4, percentOfCohort := some 17, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- near deviation in the glasses-replacement group before glasses replacement. -/
def R3cea7d15d28ce01e : Record SampleMeanSD :=
  { value := { quantity := "angle of ocular deviation at near fixation", sample := replacedGroup,
               method := "prism alternate cover test at near fixation",
               conditions := "wearing the glasses worn before glasses replacement",
               mean := 28.7, sd := 14.0, unit := ClinicalUnit.prismDiopters, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- near deviation in the glasses-replacement group after glasses replacement. -/
def Rbe24833fa6f2959f : Record SampleMeanSD :=
  { value := { quantity := "angle of ocular deviation at near fixation", sample := replacedGroup,
               method := "prism alternate cover test at near fixation",
               conditions := "wearing the glasses replaced according to the cycloplegic refraction with atropine",
               mean := 20.7, sd := 11.6, unit := ClinicalUnit.prismDiopters, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- p-value for the change of near deviation in the glasses-replacement group. -/
def R516f1391aa13ae92 : Record ReportedPValue :=
  { value := { comparison := "angle of ocular deviation at near fixation before versus after glasses replacement",
               sample := replacedGroup, test := none,
               p := 0.002, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: sex. -/
def Re79acc3047d41885 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: sex (male:female)",
               sample := pnuhCohort, test := some "Fisher's exact test", p := 0.590, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: age. -/
def Red674c423fe2bdb3 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: age (months)",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.020, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: anisometropia. -/
def R666ed6d424691d43 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: anisometropia",
               sample := pnuhCohort, test := some "Fisher's exact test", p := 1.000, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: amblyopia. -/
def Rcf653347cd601114 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: amblyopia (among patients able to cooperate with visual acuity testing)",
               sample := pnuhCohort, test := some "Fisher's exact test", p := 1.000, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: corrected visual acuity. -/
def Rf360b5ab09c46489 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: corrected visual acuity (logMAR) of the eye with the larger spherical equivalent",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.462, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: spherical equivalent with cyclopentolate. -/
def R36da4055910fb770 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: spherical equivalent after cycloplegic refraction with cyclopentolate",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.226, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: spherical equivalent with atropine. -/
def R6cddd786c3b87ffe : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: spherical equivalent after cycloplegic refraction with atropine",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.800, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: distance deviation without glasses. -/
def R3a8f141af02be024 : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: ocular deviation without glasses at distant fixation",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.858, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: near deviation without glasses. -/
def R3a22c305ba7d183d : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: ocular deviation without glasses at near fixation",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.929, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: distance deviation with glasses. -/
def R86ae176c9512b67c : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: ocular deviation with glasses at distant fixation",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.799, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- Table 1 between-group p-value: near deviation with glasses. -/
def Ra2dd7fa9914f21cd : Record ReportedPValue :=
  { value := { comparison := "glasses-replacement group versus no-replacement group: ocular deviation with glasses at near fixation",
               sample := pnuhCohort, test := some "Mann-Whitney U test", p := 0.377, origin := ValueOrigin.thisPaper },
    intake := W4205239028_intake }

/-- the between-group comparisons of the paper's Table 1, "Clinical characteristics of the patients in the two groups according to the differences in spherical equivalent". -/
def W4205239028_table1 : List ReportedPValue :=
  [Re79acc3047d41885.value, Red674c423fe2bdb3.value, R666ed6d424691d43.value,
   Rcf653347cd601114.value, Rf360b5ab09c46489.value, R36da4055910fb770.value,
   R6cddd786c3b87ffe.value, R3a8f141af02be024.value, R3a22c305ba7d183d.value,
   R86ae176c9512b67c.value, Ra2dd7fa9914f21cd.value]

/-- Claim 1: This study included 23 patients with a mean age of 58.2 ± 22.3 months and mean interval between the two examinations of 5.2 ± 4.1 months. -/
theorem W4205239028_claim_1 :
    Rb95f961c3d1abf18.value.count = 23 ∧
    Rbd515881860d0e6e.value.mean = 58.2 ∧ Rbd515881860d0e6e.value.sd = 22.3 ∧
    Rbd515881860d0e6e.value.unit = ClinicalUnit.months ∧
    R7602d26b3b2eef3f.value.mean = 5.2 ∧ R7602d26b3b2eef3f.value.sd = 4.1 ∧
    R7602d26b3b2eef3f.value.unit = ClinicalUnit.months := by
  decide +kernel

/-- Claim 2: Spherical equivalent was larger after cycloplegic refraction using atropine compared to cyclopentolate (+3.04 ± 1.70 and +2.31 ± 1.75 diopters, respectively; p = 0.001). -/
theorem W4205239028_claim_2 :
    Rac8ffc161f62fecd.value.mean < R228660cd50a0d74d.value.mean ∧
    R228660cd50a0d74d.value.mean = 3.04 ∧ R228660cd50a0d74d.value.sd = 1.70 ∧
    R228660cd50a0d74d.value.unit = ClinicalUnit.diopters ∧
    Rac8ffc161f62fecd.value.mean = 2.31 ∧ Rac8ffc161f62fecd.value.sd = 1.75 ∧
    Rac8ffc161f62fecd.value.unit = ClinicalUnit.diopters ∧
    Rccbdbca1fe3fdc8c.value.p = 0.001 := by
  decide +kernel

/-- Claim 3: Groups 1 and 2 included 19 (83%) and 4 (17%) patients, respectively.
    The percentages are checked as the counts over the cohort of the study, rounded. -/
theorem W4205239028_claim_3 :
    R3b7d3708852a757a.value.count = 19 ∧ R3b7d3708852a757a.value.percentOfCohort = some 83 ∧
    RoundsToPercent R3b7d3708852a757a.value.count Rb95f961c3d1abf18.value.count 83 ∧
    Rcc6ce0a64049da06.value.count = 4 ∧ Rcc6ce0a64049da06.value.percentOfCohort = some 17 ∧
    RoundsToPercent Rcc6ce0a64049da06.value.count Rb95f961c3d1abf18.value.count 17 := by
  decide +kernel

/-- Claim 4: Clinical characteristics did not significantly differ between the two groups.
    Negation proved: Table 1, titled as the clinical characteristics of the two groups, lists
    age with p = 0.020, below the paper's significance level of 0.05, so not every Table 1
    characteristic is non-significant. (The body text lists the non-differing characteristics
    after stating separately that age differed.) -/
theorem W4205239028_claim_4 :
    ¬ (∀ r ∈ W4205239028_table1, ¬ IsSignificant R29bea20f5d516870.value r) := by
  decide +kernel

/-- the paper's conditions. -/
def paperConditions : String := "age at the cycloplegic refraction with atropine"

/-- Claim 5: In group 1, the angle of ocular deviation at near fixation significantly decreased from 28.7 ± 14.0 to 20.7 ± 11.6 prism diopters (p = 0.002) after correction of the refractive error. -/
theorem W4205239028_claim_5 :
    (R3cea7d15d28ce01e.value.mean = 28.7 ∧ R3cea7d15d28ce01e.value.sd = 14.0 ∧
    Rbe24833fa6f2959f.value.mean = 20.7 ∧ Rbe24833fa6f2959f.value.sd = 11.6 ∧
    R3cea7d15d28ce01e.value.unit = ClinicalUnit.prismDiopters ∧
    Rbe24833fa6f2959f.value.unit = ClinicalUnit.prismDiopters ∧
    Rbe24833fa6f2959f.value.mean < R3cea7d15d28ce01e.value.mean ∧
    R516f1391aa13ae92.value.p = 0.002 ∧
    IsSignificant R29bea20f5d516870.value R516f1391aa13ae92.value) ∧
    paperConditions = "age at the cycloplegic refraction with atropine" :=
  ⟨(by
  decide +kernel), rfl⟩

/-- Claim 6: Cycloplegic refraction with atropine may be useful for detecting latent hyperopia and managing strabismus in patients with partially accommodative esotropia.
    Proved part: spherical equivalent was significantly larger with atropine than with
    cyclopentolate, and in the glasses-replacement group the near deviation significantly
    decreased after the glasses were replaced according to the atropine refraction.
    not stated: useful: the paper gives no criterion for when a cycloplegic refraction is useful for detection or management.
    not stated: latent hyperopia: the paper gives no test identifying latent hyperopia; it only reports the atropine-versus-cyclopentolate difference in spherical equivalent. -/
theorem W4205239028_claim_6 :
    Rac8ffc161f62fecd.value.mean < R228660cd50a0d74d.value.mean ∧
    IsSignificant R29bea20f5d516870.value Rccbdbca1fe3fdc8c.value ∧
    Rbe24833fa6f2959f.value.mean < R3cea7d15d28ce01e.value.mean ∧
    IsSignificant R29bea20f5d516870.value R516f1391aa13ae92.value := by
  decide +kernel

end Organum

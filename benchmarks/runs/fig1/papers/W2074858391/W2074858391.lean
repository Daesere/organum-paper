import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2074858391_intake : Intake :=
  { source := "sha256:535b5849417a50d30526b78fc8ad5a33d53022e32682d64aaeec0626289ee744", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+8d33999d9099", submitter := "organum-reader" }

/-- The pregnancy group a woman (and her placenta) belongs to in a clinical
    placenta study. No library word names pregnancy outcome groups. -/
inductive PregnancyOutcomeGroup where
  /-- normal pregnancy: the mother had normal blood pressure, no proteinuria,
      and no medical or pregnancy complications -/
  | normal
  /-- intrauterine growth restriction: birth weight below the 5th percentile
      for gestational age and fetal sex, against a Taiwanese reference
      population, without preeclampsia -/
  | iugr
  /-- preeclampsia without growth restriction -/
  | preeclampsia
  /-- preeclampsia together with intrauterine growth restriction -/
  | preeclampsiaWithIugr
  deriving DecidableEq, Repr

/-- A molecular readout of autophagy or apoptosis measured in placental
    tissue or in cultured trophoblasts. No library word names these markers. -/
inductive AutophagyApoptosisMarker where
  /-- the lipidated, membrane-bound form II of microtubule-associated protein
      light chain 3B (LC3B-II), protein level -/
  | lc3bII
  /-- beclin-1 protein level -/
  | beclin1Protein
  /-- damage-regulated autophagy modulator (DRAM) protein level -/
  | dramProtein
  /-- p53 level -/
  | p53
  /-- M30: the caspase-cleaved cytokeratin 18 neoepitope, a readout of apoptosis -/
  | m30
  /-- Bax mRNA expression level -/
  | baxMRNA
  deriving DecidableEq, Repr

/-- The outcome of a comparison of a quantity between a group and its
    reference group, as the paper words it. It differs from a numeric effect
    size in holding only what the sentence says: the direction, and whether
    the sentence says the difference was significant. -/
inductive ReportedDifference where
  /-- reported as significantly higher than the reference group -/
  | significantlyHigher
  /-- reported as higher or increased than the reference, without the
      sentence saying whether the difference was significant -/
  | higherSignificanceNotStated
  /-- reported as reduced relative to the reference, without the sentence
      saying whether the difference was significant -/
  | lowerSignificanceNotStated
  /-- reported as showing no significant difference from the reference -/
  | noSignificantDifference
  /-- reported as returned to, or similar to, the level of the reference -/
  | similarToReference
  deriving DecidableEq, Repr

/-- whether a reported difference says the group was higher than its reference
    (significantly or with significance unstated). -/
def ReportedDifference.isHigher : ReportedDifference → Bool
  | .significantlyHigher => true
  | .higherSignificanceNotStated => true
  | _ => false

/-- How many independent experiments a cell-culture result rests on. -/
inductive ExperimentReplicates where
  /-- exactly this many individual experiments -/
  | exactly (n : Nat)
  /-- at least this many individual experiments -/
  | atLeast (n : Nat)
  deriving DecidableEq, Repr

/-- The gene targeted by a small interfering RNA (siRNA) knockdown. -/
inductive SiRNAKnockdownTarget where
  /-- microtubule-associated protein light chain 3B -/
  | lc3b
  /-- beclin-1 -/
  | beclin1
  /-- damage-regulated autophagy modulator -/
  | dram
  /-- Bcl-2 -/
  | bcl2
  /-- Bax -/
  | bax
  deriving DecidableEq, Repr

/-- A culture condition for primary cytotrophoblasts isolated from normal
    term placentas. -/
inductive TrophoblastCultureCondition where
  /-- standard conditions: humidified atmosphere, 5% CO2 with balanced air, 48 h -/
  | standard
  /-- hypoxia: 2% O2 / 5% CO2 / balanced N2, 48 h -/
  | hypoxia
  /-- hypoxia with the p53 stimulator nutlin-3 (concentration printed as 10 mM), 48 h -/
  | hypoxiaNutlin3
  /-- hypoxia with the p53 inhibitor pifithrin-alpha (concentration printed as 10 mM), 48 h -/
  | hypoxiaPifithrinAlpha
  /-- the hypoxic control group of the siRNA studies (serum-free, 48 h at 2% O2).
      The paper describes it variously as cells given control (scrambled)
      siRNA, cells "without" specific siRNA, and "untreated hypoxic cells";
      it does not settle which. -/
  | hypoxiaSiRNAControl
  /-- transfection with siRNA against the target, then serum-free culture for
      48 h at 2% O2 -/
  | hypoxiaSiRNA (target : SiRNAKnockdownTarget)
  deriving DecidableEq, Repr

/-- A comparison of a marker in placental villous tissue between a pregnancy
    group and a reference group. The placentas were collected at elective
    cesarean delivery before the onset of labor, sampled at random sites on
    the maternal side, and processed within minutes of delivery. -/
structure PlacentalGroupComparison where
  /-- what was measured -/
  marker : AutophagyApoptosisMarker
  /-- the group compared -/
  group : PregnancyOutcomeGroup
  /-- number of women in that group, if stated -/
  groupN : Option Nat
  /-- the reference group -/
  reference : PregnancyOutcomeGroup
  /-- number of women in the reference group, if stated -/
  referenceN : Option Nat
  /-- the statistical test, if stated -/
  test : Option String
  /-- the outcome as reported -/
  outcome : ReportedDifference
  /-- where the observation comes from -/
  origin : String

/-- whether a placental comparison reports the marker higher in group `g`
    than in reference group `ref`. -/
def PlacentalGroupComparison.higherIn (c : PlacentalGroupComparison)
    (m : AutophagyApoptosisMarker) (g ref : PregnancyOutcomeGroup) : Bool :=
  c.marker == m && c.group == g && c.reference == ref && c.outcome.isHigher

/-- A comparison of a marker in cultured primary cytotrophoblasts (isolated
    from normal term placentas) between a culture condition and a reference
    condition. -/
structure TrophoblastCultureComparison where
  /-- what was measured -/
  marker : AutophagyApoptosisMarker
  /-- the condition compared -/
  condition : TrophoblastCultureCondition
  /-- the reference condition -/
  reference : TrophoblastCultureCondition
  /-- the statistical test, if stated -/
  test : Option String
  /-- how many individual experiments -/
  replicates : ExperimentReplicates
  /-- the outcome as reported -/
  outcome : ReportedDifference
  /-- where the observation comes from -/
  origin : String

/-- whether a culture comparison reports the marker higher under `cond` than
    under the reference `ref`. -/
def TrophoblastCultureComparison.higherIn (c : TrophoblastCultureComparison)
    (m : AutophagyApoptosisMarker) (cond ref : TrophoblastCultureCondition) : Bool :=
  c.marker == m && c.condition == cond && c.reference == ref && c.outcome.isHigher

/-- whether a culture comparison reports the marker under `cond` as returned
    to, or similar to, its level under the reference `ref`. -/
def TrophoblastCultureComparison.similarIn (c : TrophoblastCultureComparison)
    (m : AutophagyApoptosisMarker) (cond ref : TrophoblastCultureCondition) : Bool :=
  c.marker == m && c.condition == cond && c.reference == ref &&
    c.outcome == .similarToReference

/-- Placental LC3B-II: significantly higher in IUGR (n = 14) than in normal
    pregnancies (n = 14). -/
def R152eb679b08c56fd : Record PlacentalGroupComparison :=
  { value := { marker := .lc3bII, group := .iugr, groupN := some 14,
               reference := .normal, referenceN := some 14,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               outcome := .significantlyHigher, origin := "this paper" },
    intake := W2074858391_intake }

/-- Placental beclin-1 protein: significantly increased in IUGR compared with
    normal pregnancies. -/
def Rb55c2d8affdd7d5a : Record PlacentalGroupComparison :=
  { value := { marker := .beclin1Protein, group := .iugr, groupN := some 14,
               reference := .normal, referenceN := some 14,
               test := some "Mann-Whitney U-test",
               outcome := .significantlyHigher, origin := "this paper" },
    intake := W2074858391_intake }

/-- Placental (villous) DRAM protein: significantly higher in IUGR than in
    normal pregnancies. -/
def Rb9f34d3a037d2398 : Record PlacentalGroupComparison :=
  { value := { marker := .dramProtein, group := .iugr, groupN := some 14,
               reference := .normal, referenceN := some 14,
               test := some "Mann-Whitney U-test",
               outcome := .significantlyHigher, origin := "this paper" },
    intake := W2074858391_intake }

/-- Placental p53: significantly higher in IUGR than in normal placentas. -/
def R0ab7ea60549df0c2 : Record PlacentalGroupComparison :=
  { value := { marker := .p53, group := .iugr, groupN := some 14,
               reference := .normal, referenceN := some 14,
               test := some "Mann-Whitney U-test",
               outcome := .significantlyHigher, origin := "this paper" },
    intake := W2074858391_intake }

/-- Placental M30 (caspase-cleaved cytokeratin 18 neoepitope): significantly
    higher in IUGR placentas than in normal placentas. -/
def Re516c9abebdc42b7 : Record PlacentalGroupComparison :=
  { value := { marker := .m30, group := .iugr, groupN := some 14,
               reference := .normal, referenceN := some 14,
               test := some "Mann-Whitney U-test",
               outcome := .significantlyHigher, origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast LC3B-II: significantly increased under hypoxia compared
    with standard culture. -/
def Rd9e7bbfcdef3de3f : Record TrophoblastCultureComparison :=
  { value := { marker := .lc3bII, condition := .hypoxia, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .significantlyHigher,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast LC3B-II: significantly increased under hypoxia with
    nutlin-3 compared with standard culture. -/
def R8b0bd4ce150b7f84 : Record TrophoblastCultureComparison :=
  { value := { marker := .lc3bII, condition := .hypoxiaNutlin3, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .significantlyHigher,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast LC3B-II: under hypoxia with pifithrin-alpha, returned to
    the level observed under standard culture. -/
def R8cd548bd54e0939b : Record TrophoblastCultureComparison :=
  { value := { marker := .lc3bII, condition := .hypoxiaPifithrinAlpha, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .similarToReference,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast M30: higher under hypoxia than under standard culture
    (significance not stated in the sentence). -/
def R625322cf6cfceca3 : Record TrophoblastCultureComparison :=
  { value := { marker := .m30, condition := .hypoxia, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast M30: higher under hypoxia with nutlin-3 than under
    standard culture (significance not stated in the sentence). -/
def R04a1aca30c16c46d : Record TrophoblastCultureComparison :=
  { value := { marker := .m30, condition := .hypoxiaNutlin3, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast M30: under hypoxia with pifithrin-alpha, returned to the
    level observed under standard culture. -/
def R5b35e16d282132e6 : Record TrophoblastCultureComparison :=
  { value := { marker := .m30, condition := .hypoxiaPifithrinAlpha, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .similarToReference,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast Bax mRNA: increased under hypoxia compared with standard
    culture (significance not stated in the sentence). -/
def R957c9d6739a693b4 : Record TrophoblastCultureComparison :=
  { value := { marker := .baxMRNA, condition := .hypoxia, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast Bax mRNA: increased under hypoxia with nutlin-3 compared
    with standard culture (significance not stated in the sentence). -/
def Re216733a5b82638c : Record TrophoblastCultureComparison :=
  { value := { marker := .baxMRNA, condition := .hypoxiaNutlin3, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .atLeast 14, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast DRAM protein: increased under hypoxia compared with
    standard culture (significance not stated in the sentence). -/
def Rda0f59ae1fcf8aea : Record TrophoblastCultureComparison :=
  { value := { marker := .dramProtein, condition := .hypoxia, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .exactly 12, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast DRAM protein: increased under hypoxia with nutlin-3
    compared with standard culture (significance not stated in the sentence). -/
def R3948b4a0d5fc0564 : Record TrophoblastCultureComparison :=
  { value := { marker := .dramProtein, condition := .hypoxiaNutlin3, reference := .standard,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .exactly 12, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Cytotrophoblast DRAM protein: reduced by pifithrin-alpha under hypoxia,
    relative to hypoxia alone. The paper does not compare it with standard
    culture. -/
def R8048062f75abfbcf : Record TrophoblastCultureComparison :=
  { value := { marker := .dramProtein, condition := .hypoxiaPifithrinAlpha, reference := .hypoxia,
               test := some "Kruskal-Wallis test followed by Dunn's multiple comparison test",
               replicates := .exactly 12, outcome := .lowerSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Hypoxic cytotrophoblast M30 after LC3B siRNA: higher than in the hypoxic
    controls (significance not stated in the sentence). -/
def R143002e5d858bbfd : Record TrophoblastCultureComparison :=
  { value := { marker := .m30, condition := .hypoxiaSiRNA .lc3b, reference := .hypoxiaSiRNAControl,
               test := some "Mann-Whitney U-test",
               replicates := .exactly 10, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Hypoxic cytotrophoblast M30 after beclin-1 siRNA: higher than in the
    hypoxic controls (significance not stated in the sentence). -/
def R330932c7f5e17884 : Record TrophoblastCultureComparison :=
  { value := { marker := .m30, condition := .hypoxiaSiRNA .beclin1, reference := .hypoxiaSiRNAControl,
               test := some "Mann-Whitney U-test",
               replicates := .exactly 10, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Hypoxic cytotrophoblast M30 after DRAM siRNA: higher than in the hypoxic
    controls (significance not stated in the sentence). -/
def R52b5c12806db8d58 : Record TrophoblastCultureComparison :=
  { value := { marker := .m30, condition := .hypoxiaSiRNA .dram, reference := .hypoxiaSiRNAControl,
               test := some "Mann-Whitney U-test",
               replicates := .exactly 10, outcome := .higherSignificanceNotStated,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Hypoxic cytotrophoblast LC3B-II after Bcl-2 siRNA: no significant
    difference from the hypoxic controls. -/
def R99249cdeee01d2ee : Record TrophoblastCultureComparison :=
  { value := { marker := .lc3bII, condition := .hypoxiaSiRNA .bcl2, reference := .hypoxiaSiRNAControl,
               test := some "Mann-Whitney U-test",
               replicates := .exactly 10, outcome := .noSignificantDifference,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Hypoxic cytotrophoblast LC3B-II after Bax siRNA: no significant difference
    from the hypoxic controls. -/
def R106a5c9c4fad5d3d : Record TrophoblastCultureComparison :=
  { value := { marker := .lc3bII, condition := .hypoxiaSiRNA .bax, reference := .hypoxiaSiRNAControl,
               test := some "Mann-Whitney U-test",
               replicates := .exactly 10, outcome := .noSignificantDifference,
               origin := "this paper" },
    intake := W2074858391_intake }

/-- Claim 1: Compared with normal pregnant women, women with IUGR had higher placental levels of autophagy-related proteins LC3B-II, beclin-1, and damage-regulated autophagy modulator (DRAM), with increased p53 and caspase-cleaved cytokeratin 18 (M30). -/
theorem W2074858391_claim_1 :
    R152eb679b08c56fd.value.higherIn .lc3bII .iugr .normal = true ∧
    Rb55c2d8affdd7d5a.value.higherIn .beclin1Protein .iugr .normal = true ∧
    Rb9f34d3a037d2398.value.higherIn .dramProtein .iugr .normal = true ∧
    R0ab7ea60549df0c2.value.higherIn .p53 .iugr .normal = true ∧
    Re516c9abebdc42b7.value.higherIn .m30 .iugr .normal = true := by
  decide

/-- Claim 2: Furthermore, cytotrophoblasts cultured under hypoxia (2% oxygen) in the presence or absence of nutlin-3 (a p53 activity stimulator) had higher levels of LC3B-II, DRAM, and M30 proteins and increased Bax mRNA expression compared with controls cultured under standard conditions. -/
theorem W2074858391_claim_2 :
    Rd9e7bbfcdef3de3f.value.higherIn .lc3bII .hypoxia .standard = true ∧
    R8b0bd4ce150b7f84.value.higherIn .lc3bII .hypoxiaNutlin3 .standard = true ∧
    Rda0f59ae1fcf8aea.value.higherIn .dramProtein .hypoxia .standard = true ∧
    R3948b4a0d5fc0564.value.higherIn .dramProtein .hypoxiaNutlin3 .standard = true ∧
    R625322cf6cfceca3.value.higherIn .m30 .hypoxia .standard = true ∧
    R04a1aca30c16c46d.value.higherIn .m30 .hypoxiaNutlin3 .standard = true ∧
    R957c9d6739a693b4.value.higherIn .baxMRNA .hypoxia .standard = true ∧
    Re216733a5b82638c.value.higherIn .baxMRNA .hypoxiaNutlin3 .standard = true := by
  decide

/-- Claim 3: In contrast, administration of pifithrin-α (a p53 activity inhibitor) during hypoxia resulted in protein levels that were similar to those of the control groups.
    Reading proved: "protein levels" are the LC3B-II and M30 protein levels,
    which is how the paper's own restatement of this result in the Discussion
    words it. On a second reading that also includes DRAM, the DRAM part
    cannot be proved: the paper reports only that pifithrin-alpha reduced
    DRAM relative to hypoxia alone (record R8048062f75abfbcf). It never
    compares that level with standard culture. -/
theorem W2074858391_claim_3 :
    R8cd548bd54e0939b.value.similarIn .lc3bII .hypoxiaPifithrinAlpha .standard = true ∧
    R5b35e16d282132e6.value.similarIn .m30 .hypoxiaPifithrinAlpha .standard = true := by
  decide

/-- Claim 4: Moreover, cytotrophoblasts transfected with LC3B, beclin-1, or DRAM siRNA had higher levels of M30 compared with the controls under hypoxia. -/
theorem W2074858391_claim_4 :
    R143002e5d858bbfd.value.higherIn .m30 (.hypoxiaSiRNA .lc3b) .hypoxiaSiRNAControl = true ∧
    R330932c7f5e17884.value.higherIn .m30 (.hypoxiaSiRNA .beclin1) .hypoxiaSiRNAControl = true ∧
    R52b5c12806db8d58.value.higherIn .m30 (.hypoxiaSiRNA .dram) .hypoxiaSiRNAControl = true := by
  decide

/-- Claim 5: However, transfection with Bcl-2 or Bax siRNA did not cause any significant change in the levels of LC3B-II in hypoxic cytotrophoblasts. -/
theorem W2074858391_claim_5 :
    (R99249cdeee01d2ee.value.marker = .lc3bII ∧
      R99249cdeee01d2ee.value.condition = .hypoxiaSiRNA .bcl2 ∧
      R99249cdeee01d2ee.value.reference = .hypoxiaSiRNAControl ∧
      R99249cdeee01d2ee.value.outcome = .noSignificantDifference) ∧
    (R106a5c9c4fad5d3d.value.marker = .lc3bII ∧
      R106a5c9c4fad5d3d.value.condition = .hypoxiaSiRNA .bax ∧
      R106a5c9c4fad5d3d.value.reference = .hypoxiaSiRNAControl ∧
      R106a5c9c4fad5d3d.value.outcome = .noSignificantDifference) := by
  decide

/-- Claim 6: Together, these results suggest that there is a crosstalk between autophagy and apoptosis in IUGR and that p53 plays a pivotal and complex role in regulating trophoblast cell turnover in response to hypoxic stress.
    Part proved, the results the sentence draws on: (a) both the autophagy
    marker LC3B-II and the apoptosis marker M30 were higher in IUGR than in
    normal placentas; (b) knocking down the autophagy genes LC3B, beclin-1 or
    DRAM in hypoxic cytotrophoblasts raised M30; (c) under hypoxia, with or
    without the p53 stimulator nutlin-3, LC3B-II and M30 were higher than
    under standard culture, while the p53 inhibitor pifithrin-alpha returned
    both to the standard-culture levels, i.e. both turnover readouts follow
    p53 activity under hypoxia.
    not stated: crosstalk: the paper gives no operational test for when autophagy and apoptosis count as being in crosstalk; it is an interpretation of the knockdown and placental results
    not stated: pivotal: the paper gives no criterion for when a role of p53 counts as pivotal
    not stated: complex: the paper gives no criterion for when a role of p53 counts as complex -/
theorem W2074858391_claim_6 :
    (R152eb679b08c56fd.value.higherIn .lc3bII .iugr .normal = true ∧
      Re516c9abebdc42b7.value.higherIn .m30 .iugr .normal = true) ∧
    (R143002e5d858bbfd.value.higherIn .m30 (.hypoxiaSiRNA .lc3b) .hypoxiaSiRNAControl = true ∧
      R330932c7f5e17884.value.higherIn .m30 (.hypoxiaSiRNA .beclin1) .hypoxiaSiRNAControl = true ∧
      R52b5c12806db8d58.value.higherIn .m30 (.hypoxiaSiRNA .dram) .hypoxiaSiRNAControl = true) ∧
    (Rd9e7bbfcdef3de3f.value.higherIn .lc3bII .hypoxia .standard = true ∧
      R8b0bd4ce150b7f84.value.higherIn .lc3bII .hypoxiaNutlin3 .standard = true ∧
      R8cd548bd54e0939b.value.similarIn .lc3bII .hypoxiaPifithrinAlpha .standard = true ∧
      R625322cf6cfceca3.value.higherIn .m30 .hypoxia .standard = true ∧
      R04a1aca30c16c46d.value.higherIn .m30 .hypoxiaNutlin3 .standard = true ∧
      R5b35e16d282132e6.value.similarIn .m30 .hypoxiaPifithrinAlpha .standard = true) := by
  decide

end Organum

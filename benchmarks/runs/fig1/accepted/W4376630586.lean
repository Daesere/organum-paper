import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4376630586_intake : Intake :=
  { source := "sha256:f93911e5bd995118833c9c6237e8c35f61e5ac02ef6533ec97cd22f9c9a26517", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+39cbffa9fbca", submitter := "organum-reader" }

/-- The part of a protein a set of multi-residue deletions sits in: loop/coil regions,
    the other (non-loop) regions, or both pooled. No library word covers the location
    of protein deletions. -/
inductive DeletionRegionSubset where
  /-- deletions located in loops or coils. -/
  | loop
  /-- deletions located outside loops. -/
  | nonLoop
  /-- loop and non-loop deletions pooled. -/
  | allRegions
  deriving DecidableEq, Repr

/-- A per-residue property computed from an elastic network model of the wild-type
    protein, evaluated over the residues a deletion removes. No library word names
    elastic-network dynamics features. -/
inductive DeletionDynamicsFeature where
  /-- mean-square fluctuations in the softest (global) Gaussian network modes. -/
  | msfGlobalModes
  /-- mean-square fluctuations in the highest-frequency (local) Gaussian network modes. -/
  | msfLocalModes
  /-- sensitivity to perturbations, from perturbation response scanning. -/
  | sensitivity
  /-- effectiveness in transmitting signals, from perturbation response scanning. -/
  | effectiveness
  /-- effective resistance to uniaxial tension. -/
  | mechanicalStiffness
  /-- essential site scanning analysis score. -/
  | essentiality
  deriving DecidableEq, Repr

/-- The medians of one dynamics feature in the positive deletions (known to keep the
    wild-type fold) and in the unlabeled deletions (effect on the fold unknown), for
    one region subset. It differs from a single-group summary because it holds the two
    groups' medians of the same statistic side by side, as the paper prints them. -/
structure PositiveUnlabeledMedianComparison where
  /-- the dynamics feature summarised. -/
  feature : DeletionDynamicsFeature
  /-- the region subset of deletions. -/
  region : DeletionRegionSubset
  /-- what the median is taken over. -/
  statistic : String
  /-- the deletions and how they were selected. -/
  population : String
  /-- how the feature was computed. -/
  method : String
  /-- median in the positive deletions. -/
  positiveMedian : Rat
  /-- median in the unlabeled deletions. -/
  unlabeledMedian : Rat
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- Which features a deletion-foldability classifier was trained on. -/
inductive DeletionClassifierFeatureSet where
  /-- elastic-network dynamics features only (computed with ProDy). -/
  | dynamicsOnly
  /-- the sequence, structure and environment features of the Profound classifier only. -/
  | profoundOnly
  /-- dynamics and Profound features together. -/
  | consolidated
  deriving DecidableEq, Repr

/-- The cross-validated recall and fall-out rates of a positive-unlabeled classifier of
    deletions, in percent, with their standard deviations when printed. Recall is the
    percentage of positive deletions identified as positive; fall-out the percentage of
    unlabeled deletions predicted positive. No library word covers classifier rates. -/
structure CrossValidatedRecallFallout where
  /-- the features the classifier was trained on. -/
  featureSet : DeletionClassifierFeatureSet
  /-- the region subset of deletions. -/
  region : DeletionRegionSubset
  /-- how the classifier was built and evaluated. -/
  method : String
  /-- the deletions used. -/
  population : String
  /-- recall, percent. -/
  recallPercent : Rat
  /-- standard deviation of the recall, percent. -/
  recallStdDevPercent : Option Rat
  /-- fall-out rate, percent. -/
  falloutPercent : Rat
  /-- standard deviation of the fall-out rate, percent. -/
  falloutStdDevPercent : Option Rat
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A group of input features of a deletion-foldability classifier. -/
inductive DeletionClassifierFeatureGroup where
  /-- the elastic-network dynamics features (ProDy). -/
  | dynamicsBased
  /-- the features adopted from the Profound classifier. -/
  | profoundBased
  deriving DecidableEq, Repr

/-- The share, in percent, of a random forest classifier's feature importance that one
    group of its features takes together. It differs from a per-feature importance
    because it is the agglomerated contribution of a whole group. -/
structure FeatureGroupImportanceShare where
  /-- the feature group. -/
  group : DeletionClassifierFeatureGroup
  /-- the features the classifier was trained on. -/
  featureSet : DeletionClassifierFeatureSet
  /-- the region subset of deletions, when stated. -/
  region : Option DeletionRegionSubset
  /-- how the importance was computed. -/
  method : String
  /-- the group's share of the importance, percent. -/
  sharePercent : Rat
  /-- where the figure comes from. -/
  source : String
  deriving Repr

private def delPopulation : String :=
  "deletions of multiple contiguous amino acids from the dataset compiled for the Profound classifier; positive: wild type and deletion mutant both deposited in the PDB, the mutant keeping the wild-type fold by TM-align; unlabeled: deletions introduced at random into PDB structures, effect on the fold unknown"

private def delSource : String :=
  "this paper, computed by the authors on a dataset compiled in earlier work it cites"

/-- MSF in global modes, loop deletions. -/
def R1a82596f4aee7358 : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .msfGlobalModes, region := .loop,
        statistic := "median over deletions of the mean over the deleted residues (mean Z-score) of the MSF in global modes, before deletion",
        population := delPopulation,
        method := "Gaussian network model of the wild-type structure, computed with ProDy",
        positiveMedian := 0.83, unlabeledMedian := -0.07,
        source := delSource },
    intake := W4376630586_intake }

/-- MSF in global modes, non-loop deletions. -/
def Rc257a2c133af381a : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .msfGlobalModes, region := .nonLoop,
        statistic := "median over deletions of the mean over the deleted residues (mean Z-score) of the MSF in global modes, before deletion",
        population := delPopulation,
        method := "Gaussian network model of the wild-type structure, computed with ProDy",
        positiveMedian := 0.44, unlabeledMedian := -0.25,
        source := delSource },
    intake := W4376630586_intake }

/-- Mechanical stiffness, loop deletions. -/
def R63342dcc28e446ee : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .mechanicalStiffness, region := .loop,
        statistic := "median over deletions of the mean Z-score of the mechanical stiffness over the deleted residues",
        population := delPopulation,
        method := "effective resistance of residue pairs to uniaxial tension, Mechstiff module of ProDy, wild-type structure",
        positiveMedian := -0.65, unlabeledMedian := 0.04,
        source := delSource },
    intake := W4376630586_intake }

/-- Mechanical stiffness, non-loop deletions. -/
def Rdd391ba44dadaaad : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .mechanicalStiffness, region := .nonLoop,
        statistic := "median over deletions of the mean Z-score of the mechanical stiffness over the deleted residues",
        population := delPopulation,
        method := "effective resistance of residue pairs to uniaxial tension, Mechstiff module of ProDy, wild-type structure",
        positiveMedian := -0.46, unlabeledMedian := 0.11,
        source := delSource },
    intake := W4376630586_intake }

/-- Mechanical stiffness, all deletions. -/
def Rcbcd4eb3641cbb6e : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .mechanicalStiffness, region := .allRegions,
        statistic := "median over deletions of the mean Z-score of the mechanical stiffness over the deleted residues",
        population := delPopulation,
        method := "effective resistance of residue pairs to uniaxial tension, Mechstiff module of ProDy, wild-type structure",
        positiveMedian := -0.49, unlabeledMedian := 0.08,
        source := delSource },
    intake := W4376630586_intake }

/-- Signaling effectiveness, loop deletions. -/
def R9041e6142329ed74 : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .effectiveness, region := .loop,
        statistic := "median over deletions of the mean Z-score of the signaling effectiveness over the deleted residues",
        population := delPopulation,
        method := "perturbation response scanning with ProDy on the wild-type structure",
        positiveMedian := -0.84, unlabeledMedian := -0.51,
        source := delSource },
    intake := W4376630586_intake }

/-- Signaling effectiveness, non-loop deletions. -/
def R331793cff23010eb : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .effectiveness, region := .nonLoop,
        statistic := "median over deletions of the mean Z-score of the signaling effectiveness over the deleted residues",
        population := delPopulation,
        method := "perturbation response scanning with ProDy on the wild-type structure",
        positiveMedian := -0.71, unlabeledMedian := -0.05,
        source := delSource },
    intake := W4376630586_intake }

/-- Signaling effectiveness, all deletions (consolidated set). -/
def R8131a73806085b4e : Record PositiveUnlabeledMedianComparison :=
  { value :=
      { feature := .effectiveness, region := .allRegions,
        statistic := "median over deletions of the mean Z-score of the signaling effectiveness over the deleted residues",
        population := delPopulation,
        method := "perturbation response scanning with ProDy on the wild-type structure",
        positiveMedian := -0.79, unlabeledMedian := -0.33,
        source := delSource },
    intake := W4376630586_intake }

/-- Recall and fall-out of the consolidated-feature classifier, all deletions. -/
def R53bb260d3d83404c : Record CrossValidatedRecallFallout :=
  { value :=
      { featureSet := .consolidated, region := .allRegions,
        method := "positive-unlabeled learning with two random forest classifiers (scikit-learn), stratified 10-fold cross-validation",
        population := delPopulation,
        recallPercent := 84.3, recallStdDevPercent := some 9.2,
        falloutPercent := 18.3, falloutStdDevPercent := some 1.4,
        source := delSource },
    intake := W4376630586_intake }

/-- Share of feature importance taken by the dynamics-based features, consolidated classifier. -/
def Rb4984e144c3b3fa3 : Record FeatureGroupImportanceShare :=
  { value :=
      { group := .dynamicsBased, featureSet := .consolidated, region := none,
        method := "random forest feature importances (mean decrease in impurity), agglomerated over the feature group",
        sharePercent := 72.3,
        source := delSource },
    intake := W4376630586_intake }

/-- Share of feature importance taken by the Profound features, consolidated classifier. -/
def Rd1fccafd57970d56 : Record FeatureGroupImportanceShare :=
  { value :=
      { group := .profoundBased, featureSet := .consolidated, region := none,
        method := "random forest feature importances (mean decrease in impurity), agglomerated over the feature group",
        sharePercent := 27.7,
        source := delSource },
    intake := W4376630586_intake }

/-- Claim 1: Our analysis reveals that the mutant retains the native fold when the mAA-del obeys well-defined structural dynamics properties: localization in intrinsically flexible regions, showing low resistance to mechanical stress, and separation from allosteric signaling paths.

    Proved part, against the paper's own comparison with the unlabeled (control)
    deletions: positive deletions have higher median MSF in global modes (loop and
    non-loop), lower median mechanical stiffness and lower median signaling
    effectiveness (loop, non-loop and all regions) than unlabeled deletions.
    not stated: retains the native fold when: the paper compares deletions known to keep the fold with unlabeled ones; it tests no rule that deletions with these properties keep the fold.
    not stated: well-defined: the paper gives no criterion for when the properties are well defined. -/
theorem W4376630586_claim_1 :
    R1a82596f4aee7358.value.feature = .msfGlobalModes ∧
    Rc257a2c133af381a.value.feature = .msfGlobalModes ∧
    R63342dcc28e446ee.value.feature = .mechanicalStiffness ∧
    Rdd391ba44dadaaad.value.feature = .mechanicalStiffness ∧
    Rcbcd4eb3641cbb6e.value.feature = .mechanicalStiffness ∧
    R9041e6142329ed74.value.feature = .effectiveness ∧
    R331793cff23010eb.value.feature = .effectiveness ∧
    R8131a73806085b4e.value.feature = .effectiveness ∧
    R1a82596f4aee7358.value.unlabeledMedian < R1a82596f4aee7358.value.positiveMedian ∧
    Rc257a2c133af381a.value.unlabeledMedian < Rc257a2c133af381a.value.positiveMedian ∧
    R63342dcc28e446ee.value.positiveMedian < R63342dcc28e446ee.value.unlabeledMedian ∧
    Rdd391ba44dadaaad.value.positiveMedian < Rdd391ba44dadaaad.value.unlabeledMedian ∧
    Rcbcd4eb3641cbb6e.value.positiveMedian < Rcbcd4eb3641cbb6e.value.unlabeledMedian ∧
    R9041e6142329ed74.value.positiveMedian < R9041e6142329ed74.value.unlabeledMedian ∧
    R331793cff23010eb.value.positiveMedian < R331793cff23010eb.value.unlabeledMedian ∧
    R8131a73806085b4e.value.positiveMedian < R8131a73806085b4e.value.unlabeledMedian := by
  decide +kernel

/-- Claim 2: Trained on a consolidated set of features, including those reflecting the intrinsic dynamics of the regions where the mAA-dels occur, the new classifier yields a high recall of 84.3% for identifying mAA-dels that are stably tolerated by the protein.

    Proved part: the classifier trained on the consolidated (dynamics and Profound)
    features has a cross-validated recall of 84.3% on all deletions.
    not stated: high: the paper gives no threshold for a high recall. -/
theorem W4376630586_claim_2 :
    R53bb260d3d83404c.value.featureSet = .consolidated ∧
    R53bb260d3d83404c.value.region = .allRegions ∧
    R53bb260d3d83404c.value.recallPercent = (84.3 : Rat) := by
  decide +kernel

/-- Claim 3: The comparative examination of the relative contribution of different features to the prediction reveals the dominant role of structural dynamics in enabling the adaptation of the mutant to mAA-del without disrupting the native fold.

    Proved part: in the classifier trained on the consolidated features, the
    dynamics-based features take 72.3% of the feature importance, more than the
    Profound features (27.7%), the paper's comparison for calling them the largest
    contributors.
    not stated: enabling the adaptation: feature importance measures contribution to the classification; the paper gives no test that the dynamics cause the adaptation. -/
theorem W4376630586_claim_3 :
    Rb4984e144c3b3fa3.value.group = .dynamicsBased ∧
    Rd1fccafd57970d56.value.group = .profoundBased ∧
    Rb4984e144c3b3fa3.value.featureSet = .consolidated ∧
    Rd1fccafd57970d56.value.featureSet = .consolidated ∧
    Rb4984e144c3b3fa3.value.sharePercent = (72.3 : Rat) ∧
    Rd1fccafd57970d56.value.sharePercent < Rb4984e144c3b3fa3.value.sharePercent := by
  decide +kernel

end Organum

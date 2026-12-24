import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_13222_intake : Intake :=
  { source := "sha256:d405a93fc7d8f4dc4f1c96de4ca9a720457c0d30abdc072743a8a383165664f7", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- kind of silicon-tracker layer a detector hit comes from. No library word
    names tracker layer kinds; this one separates pixel from the two strip kinds. -/
inductive SiliconTrackerLayerKind where
  /-- pixel layers -/
  | pixel
  /-- short-strip layers -/
  | shortStrip
  /-- long-strip layers -/
  | longStrip

/-- the transverse-momentum selection placed on the target particles a tracking
    result is scored against. Differs from a cut on input hits: hits of
    unselected particles may still be in the input. -/
inductive TargetPtSelection where
  /-- no threshold is imposed on the targets beyond what the simulated sample contains -/
  | noThreshold
  /-- only particles above the given transverse momentum (GeV) are targets -/
  | aboveGeV (gev : Rat)
  /-- the paper does not say which selection applies -/
  | unstated

/-- a number kept in the printed form mantissa times ten to the exponent. -/
structure MantissaPow10 where
  /-- the printed mantissa -/
  mantissa : Rat
  /-- the printed power of ten -/
  exponent : Nat

/-- a TrackML score (the TrackML challenge's weighted hit-to-track assignment
    score, 1 = perfect) reported for a tracking system on a stated event sample. -/
structure TrackMLScoreResult where
  /-- the tracking system whose hit assignment is scored -/
  system : String
  /-- the TrackML score -/
  score : Rat
  /-- true if the paper states the value only approximately -/
  approximate : Bool
  /-- the events the score is computed on -/
  sample : String
  /-- true if each event is processed whole, with all its hits at once -/
  wholeEvents : Bool
  /-- tracker layer kinds whose hits are input -/
  inputLayers : List SiliconTrackerLayerKind
  /-- transverse-momentum selection on the target particles -/
  targetSelection : TargetPtSelection
  /-- lowest particle transverse momentum (GeV) present in the simulated sample, if stated -/
  sampleFloorGeV : Option Rat
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  origin : String

/-- composition of the event sample of a tracking dataset. -/
structure TrackingEventSample where
  /-- dataset name and its cited source -/
  dataset : String
  /-- simulated physics process -/
  process : String
  /-- mean number of pileup interactions per event -/
  meanPileup : Rat
  /-- tracker layer kinds present -/
  layers : List SiliconTrackerLayerKind
  /-- mean number of hits per event -/
  meanHitsPerEvent : MantissaPow10
  /-- largest number of hits in an event -/
  maxHitsPerEvent : MantissaPow10
  /-- where the values come from -/
  origin : String

/-- an interval of absolute pseudorapidity. -/
inductive AbsEtaInterval where
  /-- |eta| below the bound -/
  | below (hi : Rat)
  /-- lo at most |eta|, below hi -/
  | between (lo hi : Rat)
  /-- |eta| at least the bound -/
  | atLeast (lo : Rat)

/-- a TrackML score computed on the particles of one |eta| interval. -/
structure EtaSliceTrackMLScore where
  /-- the |eta| interval -/
  slice : AbsEtaInterval
  /-- the TrackML score in that interval -/
  score : Rat

/-- TrackML scores of one system in slices of |eta|. -/
structure EtaSlicedTrackMLScores where
  /-- the tracking system -/
  system : String
  /-- the events the scores are computed on -/
  sample : String
  /-- transverse-momentum selection on the target particles -/
  targetSelection : TargetPtSelection
  /-- the slices, in printed order -/
  slices : List EtaSliceTrackMLScore
  /-- where the values come from -/
  origin : String

/-- an approximate TrackML score stated for particles above a transverse momentum. -/
structure ApproxTrackMLScoreAbovePt where
  /-- the tracking system -/
  system : String
  /-- particles above this transverse momentum (GeV) -/
  ptAboveGeV : Rat
  /-- the approximate score as stated -/
  approxScore : Rat
  /-- selection on target particles of the underlying score -/
  targetSelection : TargetPtSelection
  /-- where the value comes from -/
  origin : String

/-- which reconstruction or classification output a figure is about. -/
inductive CollisionRecoTask where
  /-- charged-particle tracks -/
  | tracks
  /-- jets -/
  | jets
  /-- jet flavour -/
  | jetFlavour
  /-- event-level observables such as H_T or missing transverse momentum -/
  | eventObservable
  /-- event class (signal versus background) -/
  | eventClass

/-- the class of detector information a reconstruction receives. -/
inductive RecoInputClass where
  /-- silicon tracker hits only -/
  | trackerHitsOnly
  /-- silicon tracker hits plus calorimeter towers -/
  | trackerHitsAndCaloTowers
  /-- Delphes tracker-only reconstruction chain -/
  | delphesTracksOnly
  /-- Delphes full chain of calorimeters and tracks -/
  | delphesCaloAndTracks

/-- one scalar performance figure of a reconstruction or classification system. -/
structure RecoPerformanceFigure where
  /-- the system -/
  system : String
  /-- information the system receives -/
  inputs : RecoInputClass
  /-- which output is measured -/
  task : CollisionRecoTask
  /-- what is measured -/
  quantity : String
  /-- the value -/
  figure : Rat
  /-- unit of the value -/
  unitLabel : String
  /-- the events the value is computed on -/
  sample : String
  /-- where the value comes from -/
  origin : String

/-- a jet-finding operating point: efficiency and fake rate against truth jets. -/
structure JetFindingPoint where
  /-- the system -/
  system : String
  /-- information the system receives -/
  inputs : RecoInputClass
  /-- fraction of truth jets found, percent -/
  efficiencyPercent : Rat
  /-- fraction of found jets that are fake, percent -/
  fakeRatePercent : Rat
  /-- existence threshold of the operating point; none if not stated or not applicable -/
  existenceThreshold : Option Rat
  /-- the events the values are computed on -/
  sample : String
  /-- the truth jets -/
  truthJets : String
  /-- where the values come from -/
  origin : String

/-- background rejection (inverse of the fraction of background jets kept) of a
    b-tagger at a b-jet efficiency. -/
structure BTagRejectionPoint where
  /-- the system -/
  system : String
  /-- information the system receives -/
  inputs : RecoInputClass
  /-- b-jet efficiency, percent -/
  bEfficiencyPercent : Rat
  /-- light-jet rejection -/
  lightRejection : Rat
  /-- c-jet rejection -/
  cRejection : Rat
  /-- where the values come from -/
  origin : String

/-- range of the ratio of a b-tagger's rejection to a reference tagger's
    rejection, over working points from a stated b-efficiency on. -/
structure BTagRejectionRatioRange where
  /-- the system -/
  system : String
  /-- information the system receives -/
  inputs : RecoInputClass
  /-- the reference tagger in the denominator -/
  reference : String
  /-- the range holds from this b-efficiency (percent) on -/
  fromBEfficiencyPercent : Rat
  /-- lowest light-jet rejection ratio -/
  lightLo : Rat
  /-- highest light-jet rejection ratio -/
  lightHi : Rat
  /-- lowest c-jet rejection ratio -/
  cLo : Rat
  /-- highest c-jet rejection ratio -/
  cHi : Rat
  /-- where the values come from -/
  origin : String

/-- rejection ratios to a reference tagger at one b-efficiency. -/
structure BTagRejectionRatioPoint where
  /-- b-efficiency, percent -/
  bEfficiencyPercent : Rat
  /-- light-jet rejection ratio -/
  light : Rat
  /-- c-jet rejection ratio -/
  c : Rat

/-- rejection ratios of a tagger to a reference tagger at several b-efficiencies. -/
structure BTagRejectionRatioSeries where
  /-- the system -/
  system : String
  /-- information the system receives -/
  inputs : RecoInputClass
  /-- the reference tagger in the denominator -/
  reference : String
  /-- the points -/
  points : List BTagRejectionRatioPoint
  /-- how the points were read -/
  reading : String
  /-- where the values come from -/
  origin : String

/-- the AlphaHits jointly fine-tuned one-shot model on tracker hits only: nine
    heads read one shared hit encoder in one forward pass. -/
def alphaHitsOneShotHits : String :=
  "AlphaHits stage-2 jointly fine-tuned one-shot model, tracker hits only, nine heads on one shared hit encoder"

/-- the AlphaHits model with calorimeter towers as additional input. -/
def alphaHitsOneShotTowers : String :=
  "AlphaHits stage-2 model with calorimeter towers as additional input through gated cross-attention adapters"

/-- the AlphaHits test split description. -/
def alphaHitsTestSplit : String :=
  "AlphaHits test split of ttH (H to bb) and ttbar events without pileup; Delphes references on the same events"

/-- TrackML score of the full AlphaHits-TrackFormer pipeline over all particles. -/
def Rede79acde3904c95 : Record TrackMLScoreResult :=
  { value :=
      { system := "AlphaHits-TrackFormer full pipeline: 18-layer Tracker, charge-aware preconditioner and Refiner, no Gate"
        score := 0.959
        approximate := false
        sample := "the 820 TrackML test events"
        wholeEvents := true
        inputLayers := [SiliconTrackerLayerKind.pixel, SiliconTrackerLayerKind.shortStrip, SiliconTrackerLayerKind.longStrip]
        targetSelection := TargetPtSelection.noThreshold
        sampleFloorGeV := some 0.15
        method := "TrackML score over all reconstructable particles of the test events"
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- the TrackML event sample used by AlphaHits-TrackFormer. -/
def Ra5d4496ee31b492b : Record TrackingEventSample :=
  { value :=
      { dataset := "TrackML dataset (Amrouche2020TrackML, Kiehn2019TrackMLKaggle)"
        process := "ttbar"
        meanPileup := 200
        layers := [SiliconTrackerLayerKind.pixel, SiliconTrackerLayerKind.shortStrip, SiliconTrackerLayerKind.longStrip]
        meanHitsPerEvent := { mantissa := 1.1, exponent := 5 }
        maxHitsPerEvent := { mantissa := 1.5, exponent := 5 }
        origin := "cited TrackML dataset; hit counts as stated in this paper" }
    intake := arXiv_2611_13222_intake }

/-- TrackML scores of the full pipeline in |eta| slices, for particles above 0.9 GeV. -/
def R5e2f42637a8d7dea : Record EtaSlicedTrackMLScores :=
  { value :=
      { system := "AlphaHits-TrackFormer full pipeline, Refiner, no Gate"
        sample := "the 820 TrackML test events"
        targetSelection := TargetPtSelection.aboveGeV 0.9
        slices :=
          [ { slice := AbsEtaInterval.below 1, score := 0.973 },
            { slice := AbsEtaInterval.between 1 2, score := 0.975 },
            { slice := AbsEtaInterval.between 2 3, score := 0.992 },
            { slice := AbsEtaInterval.atLeast 3, score := 0.989 } ]
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- approximate TrackML score of the best AlphaHits-TrackFormer model for high-pT particles. -/
def R5cc5532bc260d98e : Record ApproxTrackMLScoreAbovePt :=
  { value :=
      { system := "best AlphaHits-TrackFormer model (18L Tracker + Refiner)"
        ptAboveGeV := 10
        approxScore := 0.93
        targetSelection := TargetPtSelection.unstated
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- tracking score of the AlphaHits one-shot model on hits. -/
def R3fb44b45a5116cb7 : Record RecoPerformanceFigure :=
  { value :=
      { system := alphaHitsOneShotHits
        inputs := RecoInputClass.trackerHitsOnly
        task := CollisionRecoTask.tracks
        quantity := "TrackML score with the equal-token decode"
        figure := 0.806
        unitLabel := "dimensionless"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- jet finding of the AlphaHits one-shot model on hits. -/
def Rf0318391b3ff0820 : Record JetFindingPoint :=
  { value :=
      { system := alphaHitsOneShotHits
        inputs := RecoInputClass.trackerHitsOnly
        efficiencyPercent := 83.0
        fakeRatePercent := 2.0
        existenceThreshold := some 0.85
        sample := alphaHitsTestSplit
        truthJets := "Delphes GenJets"
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- jet finding of the Delphes tracker-only chain (track jets). -/
def Rb05a01b457182638 : Record JetFindingPoint :=
  { value :=
      { system := "Delphes tracker-only chain, track jets"
        inputs := RecoInputClass.delphesTracksOnly
        efficiencyPercent := 61.7
        fakeRatePercent := 0.9
        existenceThreshold := none
        sample := alphaHitsTestSplit
        truthJets := "Delphes GenJets"
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- jet finding of the AlphaHits model with calorimeter towers. -/
def R51f13b2f714f4c51 : Record JetFindingPoint :=
  { value :=
      { system := alphaHitsOneShotTowers
        inputs := RecoInputClass.trackerHitsAndCaloTowers
        efficiencyPercent := 86.4
        fakeRatePercent := 1.5
        existenceThreshold := none
        sample := alphaHitsTestSplit
        truthJets := "Delphes GenJets"
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- jet finding of the full Delphes chain. -/
def Rf60a6bff84b73d48 : Record JetFindingPoint :=
  { value :=
      { system := "Delphes full chain of calorimeter and tracks"
        inputs := RecoInputClass.delphesCaloAndTracks
        efficiencyPercent := 86.7
        fakeRatePercent := 2.3
        existenceThreshold := none
        sample := alphaHitsTestSplit
        truthJets := "Delphes GenJets"
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- absolute light and c rejection of the hits-only AlphaHits jet flavour output. -/
def Rb14bb75e14d08fec : Record BTagRejectionPoint :=
  { value :=
      { system := alphaHitsOneShotHits
        inputs := RecoInputClass.trackerHitsOnly
        bEfficiencyPercent := 77
        lightRejection := 38
        cRejection := 5
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- rejection ratios of the towers model to the Delphes calorimeter-jet tagger. -/
def R15f1d157112d651c : Record BTagRejectionRatioRange :=
  { value :=
      { system := alphaHitsOneShotTowers
        inputs := RecoInputClass.trackerHitsAndCaloTowers
        reference := "Delphes calorimeter-jet tagger, truth-seeded parametrisation"
        fromBEfficiencyPercent := 77
        lightLo := 0.9
        lightHi := 1.0
        cLo := 1.0
        cHi := 1.2
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- rejection ratios of the hits-only model to the Delphes track-jet tagger. -/
def Rabb2a2a3bd1f95ce : Record BTagRejectionRatioSeries :=
  { value :=
      { system := alphaHitsOneShotHits
        inputs := RecoInputClass.trackerHitsOnly
        reference := "Delphes track-jet tagger, truth-seeded parametrisation"
        points :=
          [ { bEfficiencyPercent := 77, light := 1.0, c := 1.0 },
            { bEfficiencyPercent := 80, light := 1.0, c := 1.1 },
            { bEfficiencyPercent := 85, light := 1.3, c := 1.3 },
            { bEfficiencyPercent := 70, light := 0.68, c := 0.88 },
            { bEfficiencyPercent := 60, light := 0.41, c := 0.67 } ]
        reading := "the pairs at the tighter working points are read as light then c, in the order of the first parenthesis"
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- H_T deviation of the hits-only AlphaHits model. -/
def Rcfecea3f8f190c2b : Record RecoPerformanceFigure :=
  { value :=
      { system := alphaHitsOneShotHits
        inputs := RecoInputClass.trackerHitsOnly
        task := CollisionRecoTask.eventObservable
        quantity := "H_T: median deviation of the prediction from the true value"
        figure := 49
        unitLabel := "GeV"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- missing transverse momentum deviation of the hits-only AlphaHits model. -/
def R4398653000209b52 : Record RecoPerformanceFigure :=
  { value :=
      { system := alphaHitsOneShotHits
        inputs := RecoInputClass.trackerHitsOnly
        task := CollisionRecoTask.eventObservable
        quantity := "missing transverse momentum: median deviation of the prediction from the true value"
        figure := 20
        unitLabel := "GeV"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- missing transverse momentum deviation of the Delphes tracker-only chain. -/
def R233bd1671ed59ffd : Record RecoPerformanceFigure :=
  { value :=
      { system := "Delphes tracker-only chain"
        inputs := RecoInputClass.delphesTracksOnly
        task := CollisionRecoTask.eventObservable
        quantity := "missing transverse momentum: deviation from the true value; the sentence does not name the statistic"
        figure := 36
        unitLabel := "GeV"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- missing transverse momentum deviation of the AlphaHits model with towers. -/
def R26c88da1f09976ff : Record RecoPerformanceFigure :=
  { value :=
      { system := alphaHitsOneShotTowers
        inputs := RecoInputClass.trackerHitsAndCaloTowers
        task := CollisionRecoTask.eventObservable
        quantity := "missing transverse momentum: median deviation of the prediction from the true value"
        figure := 14
        unitLabel := "GeV"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- missing transverse momentum deviation of the full Delphes chain. -/
def R9f6f41ea0b6e9a54 : Record RecoPerformanceFigure :=
  { value :=
      { system := "Delphes full chain of calorimeter and tracks"
        inputs := RecoInputClass.delphesCaloAndTracks
        task := CollisionRecoTask.eventObservable
        quantity := "missing transverse momentum: median deviation from the true value"
        figure := 15
        unitLabel := "GeV"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- Higgs event-classification AUC of the AlphaHits model with towers. -/
def Rffc5b73099b88d13 : Record RecoPerformanceFigure :=
  { value :=
      { system := alphaHitsOneShotTowers
        inputs := RecoInputClass.trackerHitsAndCaloTowers
        task := CollisionRecoTask.eventClass
        quantity := "ROC AUC, ttH (H to bb) versus ttbar"
        figure := 0.944
        unitLabel := "dimensionless"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- Higgs event-classification AUC of a Particle Transformer on Delphes tracker and calorimeter objects;
    its b-tag working point is not stated in the recorded sentence. -/
def R95fb8d71f9158d3d : Record RecoPerformanceFigure :=
  { value :=
      { system := "Particle Transformer (ParT) on Delphes objects, tracker and calorimeter"
        inputs := RecoInputClass.delphesCaloAndTracks
        task := CollisionRecoTask.eventClass
        quantity := "ROC AUC, ttH (H to bb) versus ttbar"
        figure := 0.924
        unitLabel := "dimensionless"
        sample := alphaHitsTestSplit
        origin := "this paper" }
    intake := arXiv_2611_13222_intake }

/-- Claim 1: AlphaHits-TrackFormer reconstructs the full charged-particle content of complete TrackML events without imposing a transverse-momentum selection on the target tracks. -/
theorem arXiv_2611_13222_claim_1 :
    Rede79acde3904c95.value.targetSelection = TargetPtSelection.noThreshold ∧
    Rede79acde3904c95.value.wholeEvents = true ∧
    Rede79acde3904c95.value.score = 0.959 :=
  ⟨rfl, rfl, rfl⟩

/-- Claim 2: It processes both pixel and strip hits in events containing up to $1.5\times10^5$ hits under HL-LHC-like pileup conditions and assigns hits to individual reconstructed trajectories across its kinematic range.
    not stated: HL-LHC-like: the paper gives the mean pileup of 200 but no pileup criterion for the term. -/
theorem arXiv_2611_13222_claim_2 :
    Rede79acde3904c95.value.inputLayers =
      [SiliconTrackerLayerKind.pixel, SiliconTrackerLayerKind.shortStrip, SiliconTrackerLayerKind.longStrip] ∧
    Ra5d4496ee31b492b.value.maxHitsPerEvent.mantissa = 1.5 ∧
    Ra5d4496ee31b492b.value.maxHitsPerEvent.exponent = 5 ∧
    Ra5d4496ee31b492b.value.meanPileup = 200 ∧
    Rede79acde3904c95.value.wholeEvents = true ∧
    List.map EtaSliceTrackMLScore.slice R5e2f42637a8d7dea.value.slices =
      [AbsEtaInterval.below 1, AbsEtaInterval.between 1 2, AbsEtaInterval.between 2 3, AbsEtaInterval.atLeast 3] ∧
    R5cc5532bc260d98e.value.ptAboveGeV = 10 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 3: It achieves a TrackML score of 0.959 over all reconstructable tracks, representing, to our knowledge, the highest reported TrackML score for full-detector, inclusive charged-particle reconstruction.
    not stated: highest reported: the paper prints no other TrackML score for full-detector inclusive reconstruction to compare against. -/
theorem arXiv_2611_13222_claim_3 :
    Rede79acde3904c95.value.score = 0.959 ∧
    Rede79acde3904c95.value.targetSelection = TargetPtSelection.noThreshold ∧
    Rede79acde3904c95.value.inputLayers =
      [SiliconTrackerLayerKind.pixel, SiliconTrackerLayerKind.shortStrip, SiliconTrackerLayerKind.longStrip] :=
  ⟨rfl, rfl, rfl⟩

/-- Claim 4: From a shared hit-level representation, it predicts tracks, jets, jet flavour, and event-level observables. -/
theorem arXiv_2611_13222_claim_4 :
    R3fb44b45a5116cb7.value.task = CollisionRecoTask.tracks ∧
    R3fb44b45a5116cb7.value.figure = 0.806 ∧
    R3fb44b45a5116cb7.value.system = alphaHitsOneShotHits ∧
    R3fb44b45a5116cb7.value.inputs = RecoInputClass.trackerHitsOnly ∧
    Rf0318391b3ff0820.value.efficiencyPercent = 83.0 ∧
    Rf0318391b3ff0820.value.system = alphaHitsOneShotHits ∧
    Rb14bb75e14d08fec.value.lightRejection = 38 ∧
    Rb14bb75e14d08fec.value.system = alphaHitsOneShotHits ∧
    Rcfecea3f8f190c2b.value.task = CollisionRecoTask.eventObservable ∧
    Rcfecea3f8f190c2b.value.figure = 49 ∧
    Rcfecea3f8f190c2b.value.system = alphaHitsOneShotHits :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 5: AlphaHits achieves an AUC of 0.944 for Higgs event classification, with performance comparable to a Particle Transformer (ParT) baseline using fully reconstructed inputs.
    not stated: comparable: the paper gives no criterion for how close two AUCs must be to count as comparable. -/
theorem arXiv_2611_13222_claim_5 :
    Rffc5b73099b88d13.value.figure = 0.944 ∧
    Rffc5b73099b88d13.value.task = CollisionRecoTask.eventClass ∧
    Rffc5b73099b88d13.value.inputs = RecoInputClass.trackerHitsAndCaloTowers ∧
    R95fb8d71f9158d3d.value.figure = 0.924 ∧
    R95fb8d71f9158d3d.value.inputs = RecoInputClass.delphesCaloAndTracks :=
  ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Claim 6: It also achieves performance comparable to Delphes-based baselines for jet reconstruction, jet flavour classification, and missing transverse momentum regression.
    Two readings are recorded: the towers model against the full Delphes chain, and the hits-only model against the tracker-only chain.
    not stated: comparable: the paper gives no criterion for how close a figure must be to a Delphes baseline to count as comparable. -/
theorem arXiv_2611_13222_claim_6 :
    R51f13b2f714f4c51.value.efficiencyPercent = 86.4 ∧
    R51f13b2f714f4c51.value.fakeRatePercent = 1.5 ∧
    Rf60a6bff84b73d48.value.efficiencyPercent = 86.7 ∧
    Rf60a6bff84b73d48.value.fakeRatePercent = 2.3 ∧
    R15f1d157112d651c.value.lightLo = 0.9 ∧
    R15f1d157112d651c.value.lightHi = 1.0 ∧
    R15f1d157112d651c.value.cLo = 1.0 ∧
    R15f1d157112d651c.value.cHi = 1.2 ∧
    R26c88da1f09976ff.value.figure = 14 ∧
    R9f6f41ea0b6e9a54.value.figure = 15 ∧
    Rf0318391b3ff0820.value.efficiencyPercent = 83.0 ∧
    Rf0318391b3ff0820.value.fakeRatePercent = 2.0 ∧
    Rb05a01b457182638.value.efficiencyPercent = 61.7 ∧
    Rb05a01b457182638.value.fakeRatePercent = 0.9 ∧
    List.map BTagRejectionRatioPoint.bEfficiencyPercent Rabb2a2a3bd1f95ce.value.points = [77, 80, 85, 70, 60] ∧
    List.map BTagRejectionRatioPoint.light Rabb2a2a3bd1f95ce.value.points = [1.0, 1.0, 1.3, 0.68, 0.41] ∧
    List.map BTagRejectionRatioPoint.c Rabb2a2a3bd1f95ce.value.points = [1.0, 1.1, 1.3, 0.88, 0.67] ∧
    R4398653000209b52.value.figure = 20 ∧
    R233bd1671ed59ffd.value.figure = 36 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end Organum

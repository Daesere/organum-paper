import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_25133_intake : Intake :=
  { source := "sha256:f571019d5d5ee8f25cfb98ebe65614160635487588e469a38582df8edf9027c3", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- the threshold level of double matching (DM) between a reconstructed track
    and a truth particle. A track matches a particle if its purity (the fraction
    of the track's hits from the particle) and its completeness (the fraction of
    the particle's hits on the track) are both at least the threshold. -/
inductive DoubleMatchingLevel where
  /-- loose DM: purity and completeness both at least 50 percent. -/
  | loose
  /-- tight DM: purity and completeness both at least 90 percent. -/
  | tight
  deriving DecidableEq, Repr

/-- a track-finding pipeline compared in a common-evaluation benchmark of
    HL-LHC track finders on ColliderML events. -/
inductive TrackFinderPipeline where
  /-- the GNN4ITk edge-classifying graph neural network pipeline (Acorn),
      with a module-map graph and the FastWalkthrough track builder. -/
  | gnn
  /-- a MaskFormer whose encoder attends along the module-map graph with an
      edge-aware graph transformer. -/
  | graphMF
  /-- a MaskFormer whose encoder attends within a (phi, eta) box with a rotary
      position encoding, without the module-map graph. -/
  | ropeMF
  /-- GraphMF with dynamic kNN attention in the hidden state joined with the
      module-map graph. -/
  | graphMFkNN
  /-- the published MaskFormer of Van Stroud et al., trained with this paper's
      recipe. -/
  | vanillaMF
  /-- the combinatorial-Kalman-filter tracks of ACTS published with the
      ColliderML dataset. -/
  | ckfTracks
  deriving DecidableEq, Repr

/-- how a track-finding efficiency was evaluated: on which events, for which
    truth particles, with which matching and at which stage of the chain. -/
structure TrackFindingEvaluation where
  /-- the simulated sample. -/
  sample : String
  /-- which events of the sample were evaluated. -/
  events : String
  /-- which truth particles count in the efficiency denominator. -/
  particleSelection : String
  /-- the double-matching level a track must reach to match a particle. -/
  matching : DoubleMatchingLevel
  /-- the stage of the reconstruction chain the tracks are taken at. -/
  stage : String
  /-- how the efficiency was computed. -/
  method : String

/-- a reported track-finding efficiency of one pipeline, in percent. -/
structure TrackFindingEfficiency where
  /-- the pipeline whose tracks are evaluated. -/
  pipeline : TrackFinderPipeline
  /-- how the efficiency was evaluated. -/
  evaluation : TrackFindingEvaluation
  /-- the efficiency as printed, in percent. -/
  efficiencyPercent : Rat
  /-- the printed uncertainty, in percent, if any. -/
  uncertaintyPercent : Option Rat
  /-- what kind of uncertainty is printed. -/
  uncertaintyKind : String
  /-- where the value comes from. -/
  provenance : String

/-- a printed row of track-finding efficiencies of several pipelines, in
    percent, for truth particles in one interval of truth transverse momentum. -/
structure TrackFindingEfficiencyPtBinRow where
  /-- how the efficiencies were evaluated. -/
  evaluation : TrackFindingEvaluation
  /-- lower edge of the truth transverse-momentum interval, in GeV. -/
  truthPtLowGeV : Rat
  /-- upper edge of the truth transverse-momentum interval, in GeV. -/
  truthPtHighGeV : Rat
  /-- which interval edges are inclusive, as far as stated. -/
  edgeInclusion : String
  /-- the efficiency of each pipeline in the interval, in percent. -/
  entries : List (TrackFinderPipeline × Rat)
  /-- where the values come from. -/
  provenance : String

/-- pipeline `p` is listed, and its value is strictly higher than the value of
    every other pipeline listed. -/
abbrev StrictlyHighestAmong (entries : List (TrackFinderPipeline × Rat))
    (p : TrackFinderPipeline) : Prop :=
  (∃ g ∈ entries, g.1 = p) ∧
  ∀ e ∈ entries, ∀ g ∈ entries, g.1 = p → e.1 ≠ p → e.2 < g.2

/-- the evaluation behind the paper's pattern-recognition comparison at
    pileup 200 with tight double matching and the technical selection. -/
private def pu200TightTechnical : TrackFindingEvaluation :=
  { sample := "ColliderML Release 1 top-quark pair events at sqrt(s) = 14 TeV with a mean pileup of 200, Geant4 simulation in the Open Data Detector",
    events := "the test events of the test split",
    particleSelection := "technical selection: charged primary particles from all collision vertices with pT at least 1 GeV, |eta| < 3, production radius at most 2 mm, production |z| at most 200 mm, at least 7 measurements",
    matching := DoubleMatchingLevel.tight,
    stage := "pattern recognition, before the Kalman fit; tracks with at least 7 hits; shared hits allowed",
    method := "ACTS truth matching: fraction of selected truth particles matched to at least one track with purity and completeness both at least 90 percent" }

/-- the technical tight-DM efficiency of the GNN pipeline before the fit. -/
def R8e3316c19645d94e : Record TrackFindingEfficiency :=
  { value :=
      { pipeline := TrackFinderPipeline.gnn,
        evaluation := pu200TightTechnical,
        efficiencyPercent := (92.73 : Rat),
        uncertaintyPercent := some (0.01 : Rat),
        uncertaintyKind := "binomial",
        provenance := "this paper, table of pattern recognition metrics for the technical selection; one training run" },
    intake := arXiv_2612_25133_intake }

/-- the technical tight-DM efficiency of GraphMF before the fit. -/
def R37dba83e25e40fae : Record TrackFindingEfficiency :=
  { value :=
      { pipeline := TrackFinderPipeline.graphMF,
        evaluation := pu200TightTechnical,
        efficiencyPercent := (90.34 : Rat),
        uncertaintyPercent := some (0.01 : Rat),
        uncertaintyKind := "binomial",
        provenance := "this paper, table of pattern recognition metrics for the technical selection; one training run" },
    intake := arXiv_2612_25133_intake }

/-- the technical tight-DM efficiency of RopeMF before the fit. -/
def R2f88220b2268834c : Record TrackFindingEfficiency :=
  { value :=
      { pipeline := TrackFinderPipeline.ropeMF,
        evaluation := pu200TightTechnical,
        efficiencyPercent := (87.30 : Rat),
        uncertaintyPercent := some (0.01 : Rat),
        uncertaintyKind := "binomial",
        provenance := "this paper, table of pattern recognition metrics for the technical selection; one training run" },
    intake := arXiv_2612_25133_intake }

/-- the technical tight-DM efficiency of GraphMF-kNN before the fit. -/
def R87051584ca3e6139 : Record TrackFindingEfficiency :=
  { value :=
      { pipeline := TrackFinderPipeline.graphMFkNN,
        evaluation := pu200TightTechnical,
        efficiencyPercent := (93.31 : Rat),
        uncertaintyPercent := some (0.01 : Rat),
        uncertaintyKind := "binomial",
        provenance := "this paper, table of pattern recognition metrics for the technical selection; one training run" },
    intake := arXiv_2612_25133_intake }

/-- the technical tight-DM efficiency of the published CKF tracks, evaluated
    with the same evaluation as the ML tracks. -/
def R87ce7f0a7415dfd2 : Record TrackFindingEfficiency :=
  { value :=
      { pipeline := TrackFinderPipeline.ckfTracks,
        evaluation := pu200TightTechnical,
        efficiencyPercent := (82.92 : Rat),
        uncertaintyPercent := some (0.01 : Rat),
        uncertaintyKind := "binomial",
        provenance := "tracks published with the ColliderML dataset (cited), evaluated in this paper; table of pattern recognition metrics for the technical selection" },
    intake := arXiv_2612_25133_intake }

/-- the technical tight-DM efficiencies of all six pipelines in the lower
    high-transverse-momentum interval. -/
def Rde17f3c0ce3107ac : Record TrackFindingEfficiencyPtBinRow :=
  { value :=
      { evaluation := pu200TightTechnical,
        truthPtLowGeV := (8.1 : Rat),
        truthPtHighGeV := (15.2 : Rat),
        edgeInclusion := "not stated",
        entries :=
          [(TrackFinderPipeline.gnn, (88.31 : Rat)),
           (TrackFinderPipeline.graphMF, (88.10 : Rat)),
           (TrackFinderPipeline.ropeMF, (82.99 : Rat)),
           (TrackFinderPipeline.graphMFkNN, (91.55 : Rat)),
           (TrackFinderPipeline.vanillaMF, (69.03 : Rat)),
           (TrackFinderPipeline.ckfTracks, (93.27 : Rat))],
        provenance := "this paper, table of technical efficiency in intervals of truth pT; uncertainties not printed" },
    intake := arXiv_2612_25133_intake }

/-- the technical tight-DM efficiencies of all six pipelines in the highest
    transverse-momentum interval. -/
def R0cd76e21eee2f4c8 : Record TrackFindingEfficiencyPtBinRow :=
  { value :=
      { evaluation := pu200TightTechnical,
        truthPtLowGeV := (15.2 : Rat),
        truthPtHighGeV := (100 : Rat),
        edgeInclusion := "not stated",
        entries :=
          [(TrackFinderPipeline.gnn, (84.36 : Rat)),
           (TrackFinderPipeline.graphMF, (84.58 : Rat)),
           (TrackFinderPipeline.ropeMF, (77.61 : Rat)),
           (TrackFinderPipeline.graphMFkNN, (89.79 : Rat)),
           (TrackFinderPipeline.vanillaMF, (63.73 : Rat)),
           (TrackFinderPipeline.ckfTracks, (93.10 : Rat))],
        provenance := "this paper, table of technical efficiency in intervals of truth pT; uncertainties not printed" },
    intake := arXiv_2612_25133_intake }

/-- Claim 1: With a matching that requires a track-particle overlap of at least 90%, the most performant of the configurations achieves 93.31% efficiency, compared with 92.73% for the GNN pipeline and 82.92% for the CKF tracks.

    The matching is tight double matching (purity and completeness both at
    least 90 percent). "The configurations" are read as the three MaskFormers
    selected and trained at pileup 200 (GraphMF, RopeMF, GraphMF-kNN); the most
    performant is GraphMF-kNN, whose technical tight efficiency is 93.31 percent
    and exceeds those of GraphMF and RopeMF. -/
theorem arXiv_2612_25133_claim_1 :
    R87051584ca3e6139.value.pipeline = TrackFinderPipeline.graphMFkNN ∧
    R87051584ca3e6139.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    R87051584ca3e6139.value.efficiencyPercent = (93.31 : Rat) ∧
    R37dba83e25e40fae.value.pipeline = TrackFinderPipeline.graphMF ∧
    R37dba83e25e40fae.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    R37dba83e25e40fae.value.efficiencyPercent < R87051584ca3e6139.value.efficiencyPercent ∧
    R2f88220b2268834c.value.pipeline = TrackFinderPipeline.ropeMF ∧
    R2f88220b2268834c.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    R2f88220b2268834c.value.efficiencyPercent < R87051584ca3e6139.value.efficiencyPercent ∧
    R8e3316c19645d94e.value.pipeline = TrackFinderPipeline.gnn ∧
    R8e3316c19645d94e.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    R8e3316c19645d94e.value.efficiencyPercent = (92.73 : Rat) ∧
    R87ce7f0a7415dfd2.value.pipeline = TrackFinderPipeline.ckfTracks ∧
    R87ce7f0a7415dfd2.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    R87ce7f0a7415dfd2.value.efficiencyPercent = (82.92 : Rat) := by
  decide +kernel

/-- Claim 2: At high transverse momentum, the CKF tracks are still the most efficient.

    Read at tight double matching, the matching of the preceding sentence of the
    abstract, with the technical selection. The paper's high-pT range (8.1 to
    100 GeV) is covered by the two highest intervals of its pT table, 8.1–15.2
    and 15.2–100 GeV; in each, the CKF tracks have a strictly higher technical
    tight efficiency than every other pipeline listed (GNN, GraphMF, RopeMF,
    GraphMF-kNN, VanillaMF). At loose double matching the GNN is more efficient
    than the CKF tracks in both intervals, so that reading would not hold; it is
    not the one stated here. -/
theorem arXiv_2612_25133_claim_2 :
    Rde17f3c0ce3107ac.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    Rde17f3c0ce3107ac.value.truthPtLowGeV = (8.1 : Rat) ∧
    Rde17f3c0ce3107ac.value.truthPtHighGeV = (15.2 : Rat) ∧
    StrictlyHighestAmong Rde17f3c0ce3107ac.value.entries TrackFinderPipeline.ckfTracks ∧
    R0cd76e21eee2f4c8.value.evaluation.matching = DoubleMatchingLevel.tight ∧
    R0cd76e21eee2f4c8.value.truthPtLowGeV = (15.2 : Rat) ∧
    R0cd76e21eee2f4c8.value.truthPtHighGeV = (100 : Rat) ∧
    StrictlyHighestAmong R0cd76e21eee2f4c8.value.entries TrackFinderPipeline.ckfTracks := by
  decide +kernel

end Organum

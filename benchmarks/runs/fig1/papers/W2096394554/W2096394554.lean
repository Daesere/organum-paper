import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2096394554_intake : Intake :=
  { source := "sha256:dc561a95bbe4920c889e4b7c4b00a9600674ac71e01b500cd2fc8206a037262d", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4787d4f2795f", submitter := "organum-reader" }

/-!
Claim 2 is read with the paper's own test for similarity between methods: membership of
the methods' paths in one cluster of their own in the hierarchical clustering of
pairwise path distances. The paper itself calls these four methods the "ENM cluster".
A second reading counts all five methods that Table 2 classes as elastic-network based,
including MinActionPath (MAP). The paper places MAP's paths with the Morph paths
instead. That reading is not formalised here.
-/

/-- A protein whose conformational transition paths are generated and compared. No
    library word names the studied macromolecule of a path-sampling comparison. -/
inductive TransitionStudyProtein where
  /-- adenylate kinase of Escherichia coli, ligand-free. -/
  | adenylateKinase
  /-- diphtheria toxin. -/
  | diphtheriaToxin
  deriving DecidableEq, Repr

/-- A method that generates conformational transition paths of a macromolecule between
    two given end structures, as named in a path-sampling comparison. Restrained
    targeted MD is split by pulling speed, as the paper reports the two speeds apart. -/
inductive TransitionPathMethod where
  /-- dynamic importance sampling molecular dynamics. -/
  | dims
  /-- restrained targeted MD at slow pulling speed. -/
  | rtmdSlow
  /-- restrained targeted MD at fast pulling speed. -/
  | rtmdFast
  /-- Maxwell-Demon discrete molecular dynamics. -/
  | mdDMD
  /-- coarse-grained discrete molecular dynamics with a Go-like potential. -/
  | goDMD
  /-- Framework Rigidity Optimized Dynamics Algorithm, geometric targeting. -/
  | froda
  /-- ANMPathway. -/
  | anmp
  /-- interpolated elastic network model. -/
  | ienm
  /-- MinActionPath. -/
  | map
  /-- mixed elastic network model, steepest-descent mode. -/
  | menmSD
  /-- mixed elastic network model, saddle-point path mode. -/
  | menmSP
  /-- Yale morph server. -/
  | morph
  /-- explicit linear interpolation between the end states. -/
  | linInt
  deriving DecidableEq, Repr

/-- The method belongs to the coarse-grained elastic-network-model group, as the paper
    classes ANMP, iENM, MAP, MENM-SD and MENM-SP in its table of path-generation
    approaches. -/
def TransitionPathMethod.isElasticNetworkBased : TransitionPathMethod → Bool
  | .anmp | .ienm | .map | .menmSD | .menmSP => true
  | _ => false

/-- A metric between two paths, each a sequence of conformers. -/
inductive PathSimilarityMetric where
  /-- the Hausdorff distance. -/
  | hausdorff
  /-- the discrete Fréchet distance. -/
  | discreteFrechet
  deriving DecidableEq, Repr

/-- The mean of a path metric over a set of path pairs drawn from one or two path
    ensembles. If `firstMethod = secondMethod`, the pairs are within that method's
    ensemble. Otherwise each pair holds one path from each method. -/
structure MeanPathDistanceOverEnsembles where
  /-- the protein whose transition the paths describe. -/
  system : TransitionStudyProtein
  /-- the direction of the transition. -/
  transition : String
  /-- the method of the first path of each pair. -/
  firstMethod : TransitionPathMethod
  /-- the method of the second path of each pair. -/
  secondMethod : TransitionPathMethod
  /-- the path metric averaged. -/
  metric : PathSimilarityMetric
  /-- the distance between conformers on which the path metric is built. -/
  pointMetric : String
  /-- number of paths generated per method for this protein. -/
  pathsPerMethod : Nat
  /-- the printed mean, in ångström. -/
  meanAngstrom : Rat
  /-- the figure printed after the plus-minus sign, in ångström; the paper does not say
      whether it is a standard deviation, a standard error or another spread. -/
  plusMinusAngstrom : Rat
  /-- where the figure comes from. -/
  source : String
  deriving Repr

/-- A cluster of transition paths that the authors report from a clustered heat map of
    pairwise path distances. `ownCluster` is true when the paper says the listed
    methods' paths form a cluster with no other method's paths. -/
structure ReportedPathCluster where
  /-- the protein whose transition the paths describe. -/
  system : TransitionStudyProtein
  /-- the direction of the transition. -/
  transition : String
  /-- how many paths per method entered the clustering. -/
  sampleDescription : String
  /-- the path metric clustered. -/
  metric : PathSimilarityMetric
  /-- the clustering algorithm and linkage. -/
  clustering : String
  /-- the methods whose paths make up the cluster. -/
  members : List TransitionPathMethod
  /-- the cluster holds paths from these methods only. -/
  ownCluster : Bool
  /-- where the finding comes from. -/
  source : String
  deriving Repr

/-- A charged amino-acid residue, by one-letter code and sequence number. -/
structure ChargedResidue where
  /-- one-letter amino-acid code. -/
  residueType : String
  /-- residue number in the sequence. -/
  number : Nat
  deriving DecidableEq, Repr

/-- A salt bridge, given by its acidic and basic residues. -/
structure SaltBridgeResiduePair where
  /-- the acidic residue. -/
  acidic : ChargedResidue
  /-- the basic residue. -/
  basic : ChargedResidue
  deriving DecidableEq, Repr

/-- Whether salt bridges are formed in a conformer. -/
inductive SaltBridgeState where
  /-- the salt bridges are intact. -/
  | intact
  /-- the salt bridges are broken. -/
  | broken
  deriving DecidableEq, Repr

/-- Which statistic of the Hausdorff distance picks one path pair out of a comparison set. -/
inductive HausdorffPairStatistic where
  /-- the pair at the median Hausdorff distance. -/
  | median
  /-- the pair at the maximum Hausdorff distance. -/
  | maximum
  deriving DecidableEq, Repr

/-- A Hausdorff pair: the two conformers, one on each of two paths, whose distance is the
    Hausdorff distance between the paths. The path pair is chosen among all pairs with one
    path from each ensemble, by a statistic of the Hausdorff distance. -/
structure HausdorffPairSelection where
  /-- the protein whose transition the paths describe. -/
  system : TransitionStudyProtein
  /-- the method of the first ensemble. -/
  firstEnsemble : TransitionPathMethod
  /-- the method of the second ensemble. -/
  secondEnsemble : TransitionPathMethod
  /-- the statistic that picks the path pair. -/
  statistic : HausdorffPairStatistic
  deriving DecidableEq, Repr

/-- The salt bridges observed in one conformer of a Hausdorff pair. `saltBridges` is
    `none` when the text does not list which salt bridges are meant. -/
structure HausdorffPairConformerSaltBridges where
  /-- the Hausdorff pair the conformer belongs to. -/
  pair : HausdorffPairSelection
  /-- the method whose path supplied the conformer. -/
  conformerFrom : TransitionPathMethod
  /-- the salt bridges, when listed. -/
  saltBridges : Option (List SaltBridgeResiduePair)
  /-- whether the text calls them evolutionarily conserved; `none` when it does not say. -/
  evolutionarilyConserved : Option Bool
  /-- the state of the salt bridges in the conformer. -/
  state : SaltBridgeState
  /-- where in the protein, and when in the transition, as stated. -/
  locus : String
  /-- where the observation comes from. -/
  source : String
  deriving Repr

/-- How a path-generation method treats energetics, as described in the paper's methods.
    Each `Option` is `none` when the passage does not say. -/
structure PathMethodEnergetics where
  /-- the method described. -/
  method : TransitionPathMethod
  /-- the force field named for the method; `none` when the passage names none. -/
  forceField : Option String
  /-- whether the method uses a potential energy function. -/
  usesPotentialEnergyFunction : Option Bool
  /-- whether the method neglects Coulomb interactions. -/
  neglectsCoulombInteractions : Option Bool
  /-- the description given. -/
  description : String
  /-- where the description comes from. -/
  source : String
  deriving Repr

/-- Mean Fréchet distance within the ensemble of DIMS paths of the adenylate kinase transition. -/
def Rc0d8d270b1f4beda : Record MeanPathDistanceOverEnsembles :=
  { value :=
      { system := .adenylateKinase, transition := "closed to open",
        firstMethod := .dims, secondMethod := .dims,
        metric := .discreteFrechet,
        pointMetric := "root mean square distance (rmsd) between aligned conformers",
        pathsPerMethod := 200,
        meanAngstrom := 1.4, plusMinusAngstrom := 0.2,
        source := "this paper, computed by the authors" },
    intake := W2096394554_intake }

/-- Mean Fréchet distance within the ensemble of FRODA paths of the adenylate kinase transition. -/
def R3790e1dfe752f89d : Record MeanPathDistanceOverEnsembles :=
  { value :=
      { system := .adenylateKinase, transition := "closed to open",
        firstMethod := .froda, secondMethod := .froda,
        metric := .discreteFrechet,
        pointMetric := "root mean square distance (rmsd) between aligned conformers",
        pathsPerMethod := 200,
        meanAngstrom := 2.2, plusMinusAngstrom := 0.1,
        source := "this paper, computed by the authors" },
    intake := W2096394554_intake }

/-- Mean Fréchet distance between DIMS and FRODA paths of the adenylate kinase transition. -/
def R74a26b8dc42bc2b7 : Record MeanPathDistanceOverEnsembles :=
  { value :=
      { system := .adenylateKinase, transition := "closed to open",
        firstMethod := .dims, secondMethod := .froda,
        metric := .discreteFrechet,
        pointMetric := "root mean square distance (rmsd) between aligned conformers",
        pathsPerMethod := 200,
        meanAngstrom := 2.9, plusMinusAngstrom := 0.1,
        source := "this paper, computed by the authors" },
    intake := W2096394554_intake }

/-- The cluster formed by four elastic-network methods in the methods comparison. -/
def Ra6e88c7ab75d9cbc : Record ReportedPathCluster :=
  { value :=
      { system := .adenylateKinase, transition := "closed to open",
        sampleDescription := "three paths per method, six for restrained targeted MD, one linear interpolation path",
        metric := .discreteFrechet,
        clustering := "agglomerative hierarchical clustering of the pairwise distance matrix with Ward linkage",
        members := [.ienm, .menmSD, .menmSP, .anmp],
        ownCluster := true,
        source := "this paper, read by the authors from the clustered heat map" },
    intake := W2096394554_intake }

/-- Salt bridges in the DIMS conformer of the median DIMS-FRODA Hausdorff pair. -/
def R32b09219e67948df : Record HausdorffPairConformerSaltBridges :=
  { value :=
      { pair := { system := .adenylateKinase, firstEnsemble := .dims,
                  secondEnsemble := .froda, statistic := .median },
        conformerFrom := .dims,
        saltBridges := some
          [ { acidic := { residueType := "D", number := 33 }, basic := { residueType := "R", number := 156 } },
            { acidic := { residueType := "D", number := 158 }, basic := { residueType := "R", number := 36 } },
            { acidic := { residueType := "D", number := 54 }, basic := { residueType := "K", number := 157 } } ],
        evolutionarilyConserved := some true,
        state := .intact,
        locus := "between the NMP and LID domains; persisted late into the transition",
        source := "this paper, observed by the authors in the Hausdorff-pair conformer" },
    intake := W2096394554_intake }

/-- Salt bridges in the FRODA conformer of the median DIMS-FRODA Hausdorff pair. -/
def R9eeebf1fa5d1ea63 : Record HausdorffPairConformerSaltBridges :=
  { value :=
      { pair := { system := .adenylateKinase, firstEnsemble := .dims,
                  secondEnsemble := .froda, statistic := .median },
        conformerFrom := .froda,
        saltBridges := none,
        evolutionarilyConserved := none,
        state := .broken,
        locus := "inter-LID/NMP region",
        source := "this paper, observed by the authors in the Hausdorff-pair conformer" },
    intake := W2096394554_intake }

/-- Energetics of DIMS molecular dynamics as described in the methods. -/
def Rd5edc34400a07f22 : Record PathMethodEnergetics :=
  { value :=
      { method := .dims,
        forceField := some "CHARMM22/CMAP",
        usesPotentialEnergyFunction := none,
        neglectsCoulombInteractions := none,
        description := "dynamic importance sampling molecular dynamics, implemented in CHARMM, with the all-atom force field",
        source := "this paper, describing its simulation setup" },
    intake := W2096394554_intake }

/-- Energetics of FRODA as described in the paper. -/
def R2da0c8748e8c8b5f : Record PathMethodEnergetics :=
  { value :=
      { method := .froda,
        forceField := none,
        usesPotentialEnergyFunction := some false,
        neglectsCoulombInteractions := some true,
        description := "satisfies rigidity constraints; operates on purely geometric principles",
        source := "this paper, describing the method" },
    intake := W2096394554_intake }

/-- Claim 1: paths produced by a given method are more similar to each other than to those from another method

    Stated over the only within- and between-method path distances the text prints. These
    are the mean Fréchet distances of the two ensembles of adenylate kinase transitions,
    DIMS and FRODA. The mean within each ensemble is below the mean between the two
    ensembles. The distances among the eleven methods of the methods comparison appear only
    in the heat map and its supplementary annotated version, so they are not recorded. -/
theorem W2096394554_claim_1 :
    Rc0d8d270b1f4beda.value.system = .adenylateKinase ∧
    R3790e1dfe752f89d.value.system = .adenylateKinase ∧
    R74a26b8dc42bc2b7.value.system = .adenylateKinase ∧
    Rc0d8d270b1f4beda.value.firstMethod = .dims ∧
    Rc0d8d270b1f4beda.value.secondMethod = .dims ∧
    R3790e1dfe752f89d.value.firstMethod = .froda ∧
    R3790e1dfe752f89d.value.secondMethod = .froda ∧
    R74a26b8dc42bc2b7.value.firstMethod = .dims ∧
    R74a26b8dc42bc2b7.value.secondMethod = .froda ∧
    Rc0d8d270b1f4beda.value.meanAngstrom < R74a26b8dc42bc2b7.value.meanAngstrom ∧
    R3790e1dfe752f89d.value.meanAngstrom < R74a26b8dc42bc2b7.value.meanAngstrom := by
  decide +kernel

/-- Claim 2: the ENM-based methods produced relatively similar paths

    Read with the paper's test for similarity between methods: the methods' paths form a
    cluster of their own in the Ward clustering of pairwise Fréchet distances (adenylate
    kinase, closed to open). The four elastic-network methods iENM, MENM-SD, MENM-SP and
    ANMP form such a cluster, and every member is elastic-network based. The fifth such
    method, MAP, is not covered by this reading (see the file note). -/
theorem W2096394554_claim_2 :
    Ra6e88c7ab75d9cbc.value.system = .adenylateKinase ∧
    Ra6e88c7ab75d9cbc.value.members = [.ienm, .menmSD, .menmSP, .anmp] ∧
    Ra6e88c7ab75d9cbc.value.ownCluster = true ∧
    Ra6e88c7ab75d9cbc.value.members.all TransitionPathMethod.isElasticNetworkBased = true := by
  decide +kernel

/-- Claim 3: For the AdK transition, the new concept of a Hausdorff-pair map enabled us to extract the molecular structural determinants responsible for differences in pathways, namely a set of conserved salt bridges whose charge-charge interactions are fully modelled in DIMS MD but not in FRODA.

    Proved part: take the median Hausdorff pair between the adenylate kinase DIMS and FRODA
    ensembles. In its DIMS conformer, a listed set of salt bridges, called evolutionarily
    conserved, is intact. In its FRODA conformer, salt bridges are broken. DIMS runs with a
    named all-atom force field, and FRODA neglects Coulomb interactions.
    not stated: responsible: the paper gives no test that the salt bridges cause the path differences (no run with them removed or with electrostatics added to FRODA).
    not stated: fully modelled: the paper only names the force field used by DIMS and gives no criterion for charge-charge interactions being fully modelled. -/
theorem W2096394554_claim_3 :
    R32b09219e67948df.value.pair = R9eeebf1fa5d1ea63.value.pair ∧
    R32b09219e67948df.value.pair.system = .adenylateKinase ∧
    R32b09219e67948df.value.pair.firstEnsemble = .dims ∧
    R32b09219e67948df.value.pair.secondEnsemble = .froda ∧
    R32b09219e67948df.value.conformerFrom = .dims ∧
    R9eeebf1fa5d1ea63.value.conformerFrom = .froda ∧
    R32b09219e67948df.value.saltBridges.isSome = true ∧
    R32b09219e67948df.value.evolutionarilyConserved = some true ∧
    R32b09219e67948df.value.state = .intact ∧
    R9eeebf1fa5d1ea63.value.state = .broken ∧
    Rd5edc34400a07f22.value.method = .dims ∧
    Rd5edc34400a07f22.value.forceField.isSome = true ∧
    R2da0c8748e8c8b5f.value.method = .froda ∧
    R2da0c8748e8c8b5f.value.neglectsCoulombInteractions = some true := by
  decide +kernel

end Organum

import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4319655793_intake : Intake :=
  { source := "sha256:eebd7cc1054cce3cb0c41cabd72d87eec0589a1b25d09b3e55ae984bbdbca09c", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+8d33999d9099", submitter := "organum-reader" }

/-- A graph kernel used to compare graphs pairwise. Each kernel produces a
    normalised similarity matrix with values in [0, 1]. The four kernels named
    here are the ones in the GraKel Python library. -/
inductive GraphKernel where
  /-- Vertex Histogram: compares only node labels. -/
  | vertexHistogram
  /-- Shortest-Path: compares shortest-path lengths and their endpoint labels. -/
  | shortestPath
  /-- Weisfeiler-Lehman subtree kernel: compares labelled subtrees. -/
  | weisfeilerLehman
  /-- Pyramid Match: compares node embeddings within each label. -/
  | pyramidMatch
  deriving Repr, DecidableEq

/-- The setup of a supervised classification evaluation run on the output of
    graph kernels: which organisms are classified, where their data come from,
    which classifier is used, and how it is validated and scored. -/
structure KernelClassificationSetup where
  /-- the organisms whose graphs are classified -/
  organisms     : String
  /-- how many organisms are classified -/
  organismCount : Nat
  /-- how each organism is represented and where the data come from -/
  representation : String
  /-- the classifier, applied to the kernel similarity matrix -/
  classifier    : String
  /-- the validation scheme -/
  validation    : String
  /-- the number of folds of the cross-validation -/
  folds         : Nat
  /-- the evaluation measure and how it is reported -/
  metric        : String
  deriving Repr

/-- The SVM evaluation setup used on abstract metabolic networks built from
    KEGG data: an SVM (scikit-learn) on the normalised kernel similarity
    matrix, stratified k-fold cross-validation, scored by balanced accuracy
    in percent. The organisms, their count and the number of folds are given. -/
def amnSvmSetup (organisms : String) (organismCount folds : Nat) : KernelClassificationSetup :=
  { organisms := organisms
    organismCount := organismCount
    representation := "abstract metabolic network: undirected graph, one node per KEGG metabolic pathway labelled with its KEGG identifier, an edge when two pathways share one or more compounds, ubiquitous compounds excluded"
    classifier := "support vector machine (scikit-learn) on the normalised kernel similarity matrix"
    validation := "stratified k-fold cross-validation"
    folds := folds
    metric := "balanced accuracy, mean over folds, reported as a percentage" }

/-- A balanced accuracy, in percent, that a supervised classifier reaches when
    it assigns organisms to given classes from the similarity matrix of one
    graph kernel. Balanced accuracy is the fraction of correct predictions with
    each sample weighted by the inverse prevalence of its true class. -/
structure KernelBalancedAccuracy where
  /-- how the classification was run -/
  setup   : KernelClassificationSetup
  /-- the classes the classifier has to tell apart -/
  classes : String
  /-- the graph kernel whose similarity matrix is classified -/
  kernel  : GraphKernel
  /-- the balanced accuracy, as a percentage (0 to 100) -/
  balancedAccuracyPercent : Rat
  deriving Repr

/-- Whole dataset of KEGG organisms (this paper), Eukaryotes vs Prokaryotes,
    Vertex Histogram kernel. -/
def R5d5711b4ef75db62 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "Eukaryotes vs Prokaryotes",
               kernel := .vertexHistogram, balancedAccuracyPercent := (99.93 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), Eukaryotes vs Prokaryotes,
    Shortest-Path kernel. -/
def Rc7a25dcec350b85e : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "Eukaryotes vs Prokaryotes",
               kernel := .shortestPath, balancedAccuracyPercent := (98.47 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), Eukaryotes vs Prokaryotes,
    Weisfeiler-Lehman kernel. -/
def Rca3ec9ca69f9a7bb : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "Eukaryotes vs Prokaryotes",
               kernel := .weisfeilerLehman, balancedAccuracyPercent := (99.05 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), Eukaryotes vs Prokaryotes,
    Pyramid Match kernel. -/
def R862b2b5d3a9bce5a : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "Eukaryotes vs Prokaryotes",
               kernel := .pyramidMatch, balancedAccuracyPercent := (99.18 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), kingdoms, Vertex Histogram
    kernel. -/
def Rdfa4fbec893481a1 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "kingdoms: Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea",
               kernel := .vertexHistogram, balancedAccuracyPercent := (98.63 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), kingdoms, Shortest-Path
    kernel. -/
def Rd915193d2cc5092f : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "kingdoms: Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea",
               kernel := .shortestPath, balancedAccuracyPercent := (97.42 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), kingdoms, Weisfeiler-Lehman
    kernel. -/
def Rd0a3b7b8d81b9b51 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "kingdoms: Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea",
               kernel := .weisfeilerLehman, balancedAccuracyPercent := (97.04 : Rat) },
    intake := W4319655793_intake }

/-- Whole dataset of KEGG organisms (this paper), kingdoms, Pyramid Match
    kernel. -/
def R7c94a46472e68f27 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG organisms (Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea), metabolic data from the KEGG database" 7141 5,
               classes := "kingdoms: Animals, Protophotophytes, Fungi, Protists, Bacteria, Archaea",
               kernel := .pyramidMatch, balancedAccuracyPercent := (97.36 : Rat) },
    intake := W4319655793_intake }

/-- KEGG Eukaryotes (this paper), eukaryotic kingdoms, Vertex Histogram
    kernel. -/
def R30fa3fde66ddf6c7 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG Eukaryotes (Animals, Protophotophytes, Fungi, Protists), metabolic data from the KEGG database" 687 5,
               classes := "eukaryotic kingdoms: Animals, Protophotophytes, Fungi, Protists",
               kernel := .vertexHistogram, balancedAccuracyPercent := (96.93 : Rat) },
    intake := W4319655793_intake }

/-- KEGG Eukaryotes (this paper), eukaryotic kingdoms, Shortest-Path kernel. -/
def R5d8da8261dfd1c3f : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG Eukaryotes (Animals, Protophotophytes, Fungi, Protists), metabolic data from the KEGG database" 687 5,
               classes := "eukaryotic kingdoms: Animals, Protophotophytes, Fungi, Protists",
               kernel := .shortestPath, balancedAccuracyPercent := (96.61 : Rat) },
    intake := W4319655793_intake }

/-- KEGG Eukaryotes (this paper), eukaryotic kingdoms, Weisfeiler-Lehman
    kernel. -/
def R8ce7cfa7804ab0e4 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG Eukaryotes (Animals, Protophotophytes, Fungi, Protists), metabolic data from the KEGG database" 687 5,
               classes := "eukaryotic kingdoms: Animals, Protophotophytes, Fungi, Protists",
               kernel := .weisfeilerLehman, balancedAccuracyPercent := (95.68 : Rat) },
    intake := W4319655793_intake }

/-- KEGG Eukaryotes (this paper), eukaryotic kingdoms, Pyramid Match kernel. -/
def R7adcf5c13fd2b4d8 : Record KernelBalancedAccuracy :=
  { value := { setup := amnSvmSetup "all considered KEGG Eukaryotes (Animals, Protophotophytes, Fungi, Protists), metabolic data from the KEGG database" 687 5,
               classes := "eukaryotic kingdoms: Animals, Protophotophytes, Fungi, Protists",
               kernel := .pyramidMatch, balancedAccuracyPercent := (96.26 : Rat) },
    intake := W4319655793_intake }

/-- Claim 1: The results show that abstract metabolic networks discriminate macro evolutionary events, indicating that they are expressive enough to capture key steps in metabolism evolution.

    What is proved is the part the paper tests. The paper ties the
    Eukaryote/Prokaryote split to the transition to a nucleus and organelles,
    and the kingdom split to multicellularity and nutrition. Its stated criteria
    for discriminating these splits are SVM balanced accuracies "above 98% for
    all kernels" (Eukaryotes/Prokaryotes), "above 97% in all cases" (kingdoms,
    whole dataset), and "above 95% in all cases" (eukaryotic kingdoms). The
    theorem states that each of the four kernels exceeds these thresholds.
    not stated: expressive enough: the paper gives no test or threshold for when a representation is expressive enough.
    not stated: key steps: the paper gives no criterion for which steps of metabolism evolution count as key. -/
theorem W4319655793_claim_1 :
    R5d5711b4ef75db62.value.balancedAccuracyPercent > 98 ∧
    Rc7a25dcec350b85e.value.balancedAccuracyPercent > 98 ∧
    Rca3ec9ca69f9a7bb.value.balancedAccuracyPercent > 98 ∧
    R862b2b5d3a9bce5a.value.balancedAccuracyPercent > 98 ∧
    Rdfa4fbec893481a1.value.balancedAccuracyPercent > 97 ∧
    Rd915193d2cc5092f.value.balancedAccuracyPercent > 97 ∧
    Rd0a3b7b8d81b9b51.value.balancedAccuracyPercent > 97 ∧
    R7c94a46472e68f27.value.balancedAccuracyPercent > 97 ∧
    R30fa3fde66ddf6c7.value.balancedAccuracyPercent > 95 ∧
    R5d8da8261dfd1c3f.value.balancedAccuracyPercent > 95 ∧
    R8ce7cfa7804ab0e4.value.balancedAccuracyPercent > 95 ∧
    R7adcf5c13fd2b4d8.value.balancedAccuracyPercent > 95 := by
  decide +kernel

end Organum

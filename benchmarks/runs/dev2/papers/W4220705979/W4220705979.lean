import Organum.Core
import Organum.W2898260170

namespace Organum

/-- how this file came in. -/
def W4220705979_intake : Intake :=
  { source := "sha256:f1bb453c34b97523f78c4286263e494469bca3037f24a5ceb8c0f3adc9f18f2b", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0+39497f070407", submitter := "organum-reader" }

/-- the kind of depiction a set of images consists of, ordered by visual abstraction. -/
inductive DepictionDomain where
  /-- natural images, including photographs of objects cropped from their background -/
  | naturalImages
  /-- drawings of objects -/
  | drawings
  /-- sketches: depictions with less detail than drawings and with distorted contours or
      feature sizes -/
  | sketches

/-- a set of images with category labels, used to train or to test a classifier. It differs
    from `PatientCohort`, which describes a group of patients. -/
structure LabelledImageSet where
  /-- the name used in the paper -/
  name : String
  /-- the kind of depiction -/
  domain : DepictionDomain
  /-- how many images there are, as stated -/
  size : String
  /-- what the images are and how they were made or selected, as stated -/
  description : String
  /-- where the set comes from -/
  origin : ReportedOrigin

/-- a trained image classifier. It differs from `PrognosticModel`, which predicts a patient's
    outcome: this one assigns category labels to images, and is identified together with
    the images it was trained on. -/
structure ImageClassifier where
  /-- the name used in the paper -/
  name : String
  /-- the architecture, as stated -/
  architecture : String
  /-- the image sets it was trained on, in order -/
  trainedOn : List LabelledImageSet
  /-- further details of the version used, as stated -/
  version : String
  /-- where the trained classifier comes from -/
  origin : ReportedOrigin

/-- a coarse position of layers within a feedforward network, as papers name it. -/
inductive LayerStage where
  /-- early layers -/
  | early
  /-- intermediate layers -/
  | intermediate
  /-- late layers -/
  | late

/-- a fine-tuning of a trained classifier: some layers keep their weights, the others are
    trained further on new images. -/
structure FineTuningRun where
  /-- the classifier before fine-tuning -/
  start : ImageClassifier
  /-- the classifier after fine-tuning -/
  result : ImageClassifier
  /-- the images used for fine-tuning -/
  images : LabelledImageSet
  /-- the stages whose weights were kept, in the paper's words for them -/
  frozen : List LayerStage
  /-- the particular layers whose weights were kept, as stated -/
  frozenLayers : String
  /-- the stages whose weights were trained further, in the paper's words for them -/
  adjusted : List LayerStage
  /-- the particular layers whose weights were trained further, as stated -/
  adjustedLayers : String
  /-- the training procedure, as stated -/
  procedure : String
  /-- the parts of the paper that say so -/
  statedIn : String

/-- a reported accuracy of an image classifier on a set of images, as a fraction between
    0 and 1. It differs from `AccuracyEstimate`, which concerns the prediction of a timed
    outcome and carries a confidence interval. -/
structure ImageSetAccuracy where
  /-- the classifier assessed -/
  classifier : ImageClassifier
  /-- the images it was assessed on -/
  images : LabelledImageSet
  /-- the measure of accuracy -/
  measure : String
  /-- the value as stated, a fraction -/
  value : Rat
  /-- how it was obtained -/
  method : String
  /-- the part of the paper that gives the value -/
  statedIn : String

/-- what a paper says in words about the outcome of a comparison, for the first side
    relative to the second. It differs from `SignificanceRule`, which is a numerical rule:
    this is the paper's own verdict, usable when no level is stated. -/
inductive WordedVerdict where
  /-- the first is said to be significantly higher -/
  | significantlyHigher
  /-- the first is said to be significantly lower -/
  | significantlyLower
  /-- it is said that no significant difference was found -/
  | noSignificantDifference
  /-- the two are said to be comparable -/
  | comparable

/-- a reported statistical comparison of two accuracies of image classifiers, which may differ
    in the classifier or in the images. It differs from `AccuracyComparison`, which compares
    two prognostic models on one outcome and holds no verdict or test statistic. -/
structure ImageAccuracyTest where
  /-- the classifier on the first side -/
  classifierA : ImageClassifier
  /-- the images on the first side -/
  imagesA : LabelledImageSet
  /-- the classifier on the second side -/
  classifierB : ImageClassifier
  /-- the images on the second side -/
  imagesB : LabelledImageSet
  /-- the measure of accuracy compared -/
  measure : String
  /-- the paper's verdict in words, first side relative to second -/
  verdict : WordedVerdict
  /-- the statistical test -/
  test : String
  /-- the degrees of freedom of the chi-squared statistic -/
  degreesOfFreedom : Nat
  /-- the chi-squared statistic as printed -/
  chiSquared : Rat
  /-- the P value as printed -/
  pValue : PrintedP
  /-- the correction for multiple comparisons applied to the P value -/
  correction : String
  /-- the part of the paper that reports the comparison -/
  statedIn : String

/-- the test `t` compares the accuracies `a` (first side) and `b` (second side). -/
def ImageAccuracyTest.Compares (t : ImageAccuracyTest) (a b : ImageSetAccuracy) : Prop :=
  t.classifierA = a.classifier ∧ t.imagesA = a.images ∧
  t.classifierB = b.classifier ∧ t.imagesB = b.images ∧
  t.measure = a.measure ∧ t.measure = b.measure

/-- performance on target images, impaired relative to reference images before a change of the
    classifier, is restored after it: before, the target accuracy is reported as significantly
    lower than the reference accuracy (`gap`); after, it is reported as significantly higher
    than before (`gain`) and as comparable to the reference accuracy (`parity`). The
    verdicts are the paper's; no margin is set. -/
def PerformanceRestored
    (refBefore tgtBefore refAfter tgtAfter : ImageSetAccuracy)
    (gap gain parity : ImageAccuracyTest) : Prop :=
  gap.Compares tgtBefore refBefore ∧ gap.verdict = .significantlyLower ∧
  tgtBefore.value < refBefore.value ∧
  gain.Compares tgtAfter tgtBefore ∧ gain.verdict = .significantlyHigher ∧
  tgtBefore.value < tgtAfter.value ∧
  parity.Compares tgtAfter refAfter ∧ parity.verdict = .comparable

/-- the fine-tuning `r` trained just the stages `stages`, on images of the domain `target`, and
    took the classifier from its state before to its state after a restoration of
    performance on test images of that domain, in the sense of `PerformanceRestored`. -/
def RestoredByFineTuning (r : FineTuningRun) (stages : List LayerStage)
    (target : DepictionDomain)
    (refBefore tgtBefore refAfter tgtAfter : ImageSetAccuracy)
    (gap gain parity : ImageAccuracyTest) : Prop :=
  r.adjusted = stages ∧ r.images.domain = target ∧
  tgtBefore.classifier = r.start ∧ tgtAfter.classifier = r.result ∧
  tgtBefore.images.domain = target ∧ tgtAfter.images.domain = target ∧
  PerformanceRestored refBefore tgtBefore refAfter tgtAfter gap gain parity

/-- the classifier resulting from `r` keeps, in the stages `stages`, the features its
    predecessor had learned from a single image set, of the domain `source`. -/
def FineTuningRun.KeepsFeatures (r : FineTuningRun) (stages : List LayerStage)
    (source : DepictionDomain) : Prop :=
  r.frozen = stages ∧ r.start.trainedOn.map LabelledImageSet.domain = [source]

/-- the ILSVRC2012 training images. -/
def ilsvrc2012Images : LabelledImageSet :=
  { name := "ILSVRC2012 dataset"
    domain := .naturalImages
    size := "1.4 million examples"
    description := "examples from ImageNet (Deng et al., 2009), in 1,000 classes"
    origin := .cited "Russakovsky, O., Deng, J., Su, H., et al. (2015). Imagenet large scale visual recognition challenge. International Journal of Computer Vision, 115(3), 211-252." }

/-- the ImageNet-Sketch images, which the paper describes as drawings. -/
def imageNetSketchImages : LabelledImageSet :=
  { name := "ImageNet-Sketch"
    domain := .drawings
    size := "approximately 51,000 training images"
    description := "approximately 50 training examples of drawings for each of the 1,000 ImageNet classes"
    origin := .cited "Wang, H., Ge, S., Xing, E. P., & Lipton, Z. C. (2019). Learning Robust Global Representations by Penalizing Local Predictive Power. ArXiv:1905.13549." }

/-- the "photos" of the paper's stimulus set. -/
def singerPhotoStimuli : LabelledImageSet :=
  { name := "photos"
    domain := .naturalImages
    size := "42 object categories (21 manmade, 21 natural), each depicted in all three types of depiction; 126 stimuli in total over the three types"
    description := "natural photographs of objects, cropped from their background"
    origin := .thisPaper }

/-- the "drawings" of the paper's stimulus set. -/
def singerDrawingStimuli : LabelledImageSet :=
  { name := "drawings"
    domain := .drawings
    size := "42 object categories (21 manmade, 21 natural), each depicted in all three types of depiction; 126 stimuli in total over the three types"
    description := "line drawings of the same objects as the photos, drawn by a professional artist for this study; color and texture information strongly altered, contour-level information highly similar to the photos"
    origin := .thisPaper }

/-- VGG-16 trained on ILSVRC2012, the network before fine-tuning. -/
def vgg16ImageNet : ImageClassifier :=
  { name := "VGG-16 IN (ImageNet-trained VGG-16)"
    architecture := "VGG-16: 16-layer network with five convolutional blocks, each followed by a max-pooling layer, then three fully connected layers, the last being the softmax layer for the 1,000-way classification task"
    trainedOn := [ilsvrc2012Images]
    version := "standard implementation, pretrained, without batch normalization"
    origin := .cited "Simonyan, K., & Zisserman, A. (2015). Very Deep Convolutional Networks for Large-Scale Image Recognition. ArXiv:1409.1556." }

/-- VGG-16 trained on ILSVRC2012 and then fine-tuned on ImageNet-Sketch. -/
def vgg16FineTuned : ImageClassifier :=
  { name := "VGG-16 FT (VGG-16 fine-tuned on ImageNet-Sketch)"
    architecture := "VGG-16: 16-layer network with five convolutional blocks, each followed by a max-pooling layer, then three fully connected layers, the last being the softmax layer for the 1,000-way classification task"
    trainedOn := [ilsvrc2012Images, imageNetSketchImages]
    version := "the standard pretrained implementation of Experiment 1, with fine-tuning of the weights of the late layers"
    origin := .thisPaper }

/-- the measure of classification accuracy used in the paper. -/
def topOneAccuracyMeasure : String :=
  "top-1 accuracy (fraction of images classified correctly)"

/-- how the paper counts a response as correct. -/
def wordNetTopOneMethod : String :=
  "from the outputs of the softmax layer; a response was correct if the highest scoring label matched the given category label or any of its hyponyms in the WordNet 3.0 hierarchy; the paper notes this may slightly overestimate overall performance"

/-- the fine-tuning of the late layers of VGG-16 on drawings. -/
def R1d1e10ccd719a5b9 : Record FineTuningRun :=
  { value :=
      { start := vgg16ImageNet
        result := vgg16FineTuned
        images := imageNetSketchImages
        frozen := [.early, .intermediate]
        frozenLayers := "conv1-1 to conv4-3 (up to pooling layer 4)"
        adjusted := [.late]
        adjustedLayers := "conv5-1 to conv5-3 and the fully-connected layers (the layers after pooling layer 4)"
        procedure := "stochastic gradient descent (SGD); learning rate 0.001 and momentum 0.7, found by a hyperparameter search"
        statedIn := "Methods, Fine-tuning; Results, Experiment 3; the naming of the stages as early, intermediate and later layers in Discussion" }
    intake := W4220705979_intake }

/-- accuracy on photos before fine-tuning. -/
def R4f7931f4f1731c3e : Record ImageSetAccuracy :=
  { value :=
      { classifier := vgg16ImageNet
        images := singerPhotoStimuli
        measure := topOneAccuracyMeasure
        value := 0.79
        method := wordNetTopOneMethod
        statedIn := "Results, Experiment 1, Similarity in terms of classification performance" }
    intake := W4220705979_intake }

/-- accuracy on drawings before fine-tuning. -/
def R1fd955ffd65010ed : Record ImageSetAccuracy :=
  { value :=
      { classifier := vgg16ImageNet
        images := singerDrawingStimuli
        measure := topOneAccuracyMeasure
        value := 0.14
        method := wordNetTopOneMethod
        statedIn := "Results, Experiment 1, Similarity in terms of classification performance" }
    intake := W4220705979_intake }

/-- accuracy on photos after fine-tuning. -/
def R44983b33c4f42965 : Record ImageSetAccuracy :=
  { value :=
      { classifier := vgg16FineTuned
        images := singerPhotoStimuli
        measure := topOneAccuracyMeasure
        value := 0.86
        method := wordNetTopOneMethod
        statedIn := "Results, Experiment 3, Restored performance on drawings after fine-tuning" }
    intake := W4220705979_intake }

/-- accuracy on drawings after fine-tuning. -/
def R9041dc921804d3f4 : Record ImageSetAccuracy :=
  { value :=
      { classifier := vgg16FineTuned
        images := singerDrawingStimuli
        measure := topOneAccuracyMeasure
        value := 0.79
        method := wordNetTopOneMethod
        statedIn := "Results, Experiment 3, Restored performance on drawings after fine-tuning" }
    intake := W4220705979_intake }

/-- drawings against photos before fine-tuning. -/
def R7c30cc99ab4ec7b2 : Record ImageAccuracyTest :=
  { value :=
      { classifierA := vgg16ImageNet
        imagesA := singerDrawingStimuli
        classifierB := vgg16ImageNet
        imagesB := singerPhotoStimuli
        measure := topOneAccuracyMeasure
        verdict := .significantlyLower
        test := "McNemar test of homogeneity"
        degreesOfFreedom := 1
        chiSquared := 33.44
        pValue := .lessThan 0.001
        correction := "Benjamini-Hochberg false discovery rate (FDR)"
        statedIn := "Results, Experiment 1, Similarity in terms of classification performance" }
    intake := W4220705979_intake }

/-- drawings after fine-tuning against drawings before it. -/
def Rd38867c28e5184b7 : Record ImageAccuracyTest :=
  { value :=
      { classifierA := vgg16FineTuned
        imagesA := singerDrawingStimuli
        classifierB := vgg16ImageNet
        imagesB := singerDrawingStimuli
        measure := topOneAccuracyMeasure
        verdict := .significantlyHigher
        test := "McNemar test of homogeneity"
        degreesOfFreedom := 1
        chiSquared := 33.44
        pValue := .lessThan 0.001
        correction := "Benjamini-Hochberg false discovery rate (FDR)"
        statedIn := "Results, Experiment 3, Restored performance on drawings after fine-tuning" }
    intake := W4220705979_intake }

/-- drawings against photos after fine-tuning. -/
def Re5c140bdada9ee6f : Record ImageAccuracyTest :=
  { value :=
      { classifierA := vgg16FineTuned
        imagesA := singerDrawingStimuli
        classifierB := vgg16FineTuned
        imagesB := singerPhotoStimuli
        measure := topOneAccuracyMeasure
        verdict := .comparable
        test := "McNemar test of homogeneity"
        degreesOfFreedom := 1
        chiSquared := 0.30
        pValue := .equals 0.59
        correction := "Benjamini-Hochberg false discovery rate (FDR)"
        statedIn := "Results, Experiment 3, Restored performance on drawings after fine-tuning" }
    intake := W4220705979_intake }

/-- photos after fine-tuning against photos before it. The theorem does not use this record;
    it shows that the level drawings are compared with did not significantly change. -/
def R54d203051cccb64d : Record ImageAccuracyTest :=
  { value :=
      { classifierA := vgg16FineTuned
        imagesA := singerPhotoStimuli
        classifierB := vgg16ImageNet
        imagesB := singerPhotoStimuli
        measure := topOneAccuracyMeasure
        verdict := .noSignificantDifference
        test := "McNemar test of homogeneity"
        degreesOfFreedom := 1
        chiSquared := 0.30
        pValue := .equals 0.59
        correction := "Benjamini-Hochberg false discovery rate (FDR)"
        statedIn := "Results, Experiment 3, Restored performance on drawings after fine-tuning" }
    intake := W4220705979_intake }

/-- The claim: fine-tuning the late layers with object drawings largely restores performance on
    drawings, which demonstrates the utility, for recognizing drawings, of the features
    learned on natural images in early and intermediate layers. The paper gives no margin for
    "largely restored"; what it reports, and what is stated here, is that accuracy on
    drawings was significantly lower than on photos before, and after fine-tuning is
    significantly higher than before and comparable to photos. The utility of the features is
    stated as the paper argues it: the network whose performance is restored keeps, in its
    early and intermediate layers, the features learned on natural images. -/
theorem W4220705979_claim :
    RestoredByFineTuning R1d1e10ccd719a5b9.value [.late] .drawings
      R4f7931f4f1731c3e.value R1fd955ffd65010ed.value
      R44983b33c4f42965.value R9041dc921804d3f4.value
      R7c30cc99ab4ec7b2.value Rd38867c28e5184b7.value Re5c140bdada9ee6f.value ∧
    R1d1e10ccd719a5b9.value.KeepsFeatures [.early, .intermediate] .naturalImages := by
  have hlow : R1fd955ffd65010ed.value.value < R4f7931f4f1731c3e.value.value := by
    show (0.14 : Rat) < (0.79 : Rat)
    decide +kernel
  have hgain : R1fd955ffd65010ed.value.value < R9041dc921804d3f4.value.value := by
    show (0.14 : Rat) < (0.79 : Rat)
    decide +kernel
  have c1 : R7c30cc99ab4ec7b2.value.Compares
      R1fd955ffd65010ed.value R4f7931f4f1731c3e.value := by
    unfold ImageAccuracyTest.Compares
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  have c2 : Rd38867c28e5184b7.value.Compares
      R9041dc921804d3f4.value R1fd955ffd65010ed.value := by
    unfold ImageAccuracyTest.Compares
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  have c3 : Re5c140bdada9ee6f.value.Compares
      R9041dc921804d3f4.value R44983b33c4f42965.value := by
    unfold ImageAccuracyTest.Compares
    exact ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  have hrest : PerformanceRestored
      R4f7931f4f1731c3e.value R1fd955ffd65010ed.value
      R44983b33c4f42965.value R9041dc921804d3f4.value
      R7c30cc99ab4ec7b2.value Rd38867c28e5184b7.value Re5c140bdada9ee6f.value := by
    unfold PerformanceRestored
    exact ⟨c1, rfl, hlow, c2, rfl, hgain, c3, rfl⟩
  unfold RestoredByFineTuning FineTuningRun.KeepsFeatures
  exact ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, hrest⟩, ⟨rfl, rfl⟩⟩

end Organum

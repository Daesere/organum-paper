import Organum.Core

namespace Organum

/-- how this file came in. -/
def W3041841572_intake : Intake :=
  { source := "sha256:82827f93d8e91cf63b4768f2350f37c244e15506f6bd8ffe4f7d7dc6a99e8351", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5424c4dc11c5", submitter := "organum-reader" }

/-!
Claims of this paper with no theorem (claims 3 and 4):

Claim 3: The accuracy of patella was lower than that of cervical vertebra.
No theorem. The paper reports a mean error and a standard deviation for each of the three
rotation angles. It gives no measure of accuracy that combines the three angles. The records
point in different directions. The patella's x-rotation mean error and standard deviation
exceed the cervical vertebra's. Its y- and z-rotation mean errors are smaller than the
cervical vertebra's. Stating the claim would need a criterion the paper does not give.

Claim 4: Spectrums depend on estimation of 3D kinetic.
No theorem. The paper shows the P-type Fourier descriptor spectra only as a figure, with no
values. It offers the link between the spectra and the estimation error as an explanation
("considered"), not as a measured dependence.
-/

/-- A bone whose three-dimensional position and orientation is estimated from a plain
    X-ray (or simulated projection) image by matching its outline against a library of
    projected model images. No library word names bones; the closest library words describe
    shift workers, retail pricing and lamb survival. -/
inductive XRayPoseTargetBone where
  /-- the patella (kneecap). -/
  | patella
  /-- a cervical vertebra. -/
  | cervicalVertebra
  deriving DecidableEq, Repr

/-- The error of one estimated rotation angle, summarised over a set of test images as a
    mean and a standard deviation, both in degrees. It differs from the library's
    `GroupMeanWithSpread`, which summarises a physiological indicator measured on a group of
    people at a point in a shift period. This summarises an estimation method's error against
    known true angles, and its spread is stated to be a standard deviation. -/
structure RotationErrorMeanSD where
  /-- mean error, degrees. -/
  meanDeg : Rat
  /-- standard deviation of the error, degrees. -/
  sdDeg : Rat
  deriving DecidableEq, Repr

/-- The accuracy of a 2D-to-3D pose estimation method for one bone, tested on simulated
    images whose true pose is known. It gives the mean error ± standard deviation for the
    rotation angles about the x, y and z axes. `errorKind` says whether the error is signed or
    absolute, and is `none` when the paper does not say. -/
structure SimulatedPoseEstimationError where
  /-- the bone whose pose is estimated. -/
  bone : XRayPoseTargetBone
  /-- which bone exactly, as the paper specifies it. -/
  boneDetail : String
  /-- what the test images are. -/
  testImages : String
  /-- number of test images, as printed. -/
  imageCount : Nat
  /-- how the pose was estimated. -/
  method : String
  /-- whether the error is signed or absolute; `none` when not stated. -/
  errorKind : Option String
  /-- error of the rotation angle about the x axis. -/
  rotationX : RotationErrorMeanSD
  /-- error of the rotation angle about the y axis. -/
  rotationY : RotationErrorMeanSD
  /-- error of the rotation angle about the z axis. -/
  rotationZ : RotationErrorMeanSD
  /-- how the printed characters were read as numbers. -/
  transcription : String
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- Patella: mean error (± standard deviation) of the three estimated rotation angles over
    the simulation images. -/
def R66aac85f0cf915c7 : Record SimulatedPoseEstimationError :=
  { value :=
      { bone := .patella,
        boneDetail := "patella",
        testImages := "simulation images whose correct values are known",
        imageCount := 34,
        method := "template pattern matching against a library of projected model images, outlines described by P-type Fourier descriptors of three open curves divided at feature points, compared by normalized Euclidean distance between spectra",
        errorKind := none,
        rotationX := { meanDeg := 1.00, sdDeg := 0.84 },
        rotationY := { meanDeg := 0.55, sdDeg := 0.65 },
        rotationZ := { meanDeg := 0.62, sdDeg := 0.12 },
        transcription := "the text layer renders some zeros as the letter o, a decimal point as a comma and the plus-minus signs as other characters; the figures are read as two-decimal values in degrees, the y and z values also printed with clean decimal points in the abstract",
        placement := "results and discussion text, stated as mean error with standard deviation in parentheses; repeated in the abstract",
        source := "this paper, computed by the authors" },
    intake := W3041841572_intake }

/-- Cervical vertebra (the fifth, as representative): mean error (± standard deviation) of
    the three estimated rotation angles over the simulation images. -/
def Rd59beadee6841ae1 : Record SimulatedPoseEstimationError :=
  { value :=
      { bone := .cervicalVertebra,
        boneDetail := "the fifth cervical vertebra, examined as the representative of the cervical joints",
        testImages := "simulation images",
        imageCount := 50,
        method := "template pattern matching against a library of projected model images, outlines described by P-type Fourier descriptors of three open curves divided at feature points, compared by normalized Euclidean distance between spectra",
        errorKind := none,
        rotationX := { meanDeg := 0.36, sdDeg := 0.11 },
        rotationY := { meanDeg := 0.84, sdDeg := 0.38 },
        rotationZ := { meanDeg := 0.72, sdDeg := 0.25 },
        transcription := "the text layer renders the leading zero of the z mean error as the letter o and the decimal point of the z standard deviation as an ideographic comma; the abstract prints the z standard deviation with a clean decimal point; the figures are read as two-decimal values in degrees",
        placement := "results and discussion text, stated as mean error with standard deviation in parentheses; repeated in the abstract",
        source := "this paper, computed by the authors" },
    intake := W3041841572_intake }

/-- Claim 1: the standard deviation of errors of patella were θx=1.00±0.84 deg, θy=0.55±0.65deg, θz=0.62±0.12deg.

    The paper's body gives each figure as mean error (± standard deviation), in degrees, over
    the simulation images of the patella. The theorem states the recorded mean and standard
    deviation of each rotation angle. -/
theorem W3041841572_claim_1 :
    R66aac85f0cf915c7.value.bone = .patella ∧
    R66aac85f0cf915c7.value.rotationX = { meanDeg := (1.00 : Rat), sdDeg := (0.84 : Rat) } ∧
    R66aac85f0cf915c7.value.rotationY = { meanDeg := (0.55 : Rat), sdDeg := (0.65 : Rat) } ∧
    R66aac85f0cf915c7.value.rotationZ = { meanDeg := (0.62 : Rat), sdDeg := (0.12 : Rat) } := by
  decide +kernel

/-- Claim 2: the standard deviation of errors of cervical vertebra were θx=0.36±0.11 deg, θy=0.84±0.38deg, θz=0.72±0.25deg.

    The paper's body gives each figure as mean error (± standard deviation), in degrees, over
    the simulation images of the fifth cervical vertebra. The theorem states the recorded mean
    and standard deviation of each rotation angle. -/
theorem W3041841572_claim_2 :
    Rd59beadee6841ae1.value.bone = .cervicalVertebra ∧
    Rd59beadee6841ae1.value.rotationX = { meanDeg := (0.36 : Rat), sdDeg := (0.11 : Rat) } ∧
    Rd59beadee6841ae1.value.rotationY = { meanDeg := (0.84 : Rat), sdDeg := (0.38 : Rat) } ∧
    Rd59beadee6841ae1.value.rotationZ = { meanDeg := (0.72 : Rat), sdDeg := (0.25 : Rat) } := by
  decide +kernel

end Organum

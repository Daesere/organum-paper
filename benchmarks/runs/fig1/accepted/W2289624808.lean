import Organum.Core

namespace Organum

/-- how this file came in. -/
def W2289624808_intake : Intake :=
  { source := "sha256:41deff212298eed95cfd4e7b55beb2b99af9f6d67c910af260248dd2f3bfcd25", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- A block of airborne SAR images used as one unit for block adjustment: the
    sensor, band and site, how many strips and images it has, the image size,
    the resolution and the overlap between images. `imageWidth` and
    `imageHeight` are kept without a unit because the paper gives none.
    `overlapMoreThanPercent` is a lower bound: the overlap exceeds this
    percentage. -/
structure SARImageBlock where
  /-- the SAR system that acquired the images -/
  system : String
  /-- the radar band -/
  band : String
  /-- the platform type -/
  platform : String
  /-- where the imaged area lies -/
  studyArea : String
  /-- number of flight strips -/
  strips : Nat
  /-- number of images in each strip -/
  imagesPerStrip : Nat
  /-- total number of images in the block -/
  images : Nat
  /-- image width, unit not stated in the paper -/
  imageWidth : Nat
  /-- image height, unit not stated in the paper -/
  imageHeight : Nat
  /-- image resolution in metres -/
  resolutionMetres : Rat
  /-- the overlap between images is more than this percentage -/
  overlapMoreThanPercent : Rat
  deriving Repr

/-- An existing digital elevation model used as auxiliary terrain information:
    its map scale (as printed), its grid resolution in metres, and an upper
    bound on its height error in metres (the paper says "better than"). -/
structure AuxiliaryDEM where
  /-- the map scale of the DEM, as printed -/
  mapScale : String
  /-- grid resolution in metres -/
  resolutionMetres : Rat
  /-- the height accuracy is better than this many metres -/
  heightAccuracyBetterThanMetres : Rat
  deriving Repr

/-- Platform track data from a position and orientation system: an upper bound
    on its error in metres (the paper says "better than") and the processing
    state it holds for. -/
structure PlatformTrackData where
  /-- the system that acquired the track -/
  system : String
  /-- the track accuracy is better than this many metres -/
  accuracyBetterThanMetres : Rat
  /-- the processing state the accuracy holds for -/
  processing : String
  deriving Repr

/-- The outcome of extracting image tie points (ITPs) for a block: the method
    used, whether extraction was automatic, and how many ITPs were obtained. -/
structure TiePointExtraction where
  /-- the method used -/
  method : String
  /-- whether the ITPs were extracted without manual measurement -/
  automatic : Bool
  /-- the number of ITPs extracted for the block -/
  tiePoints : Nat
  deriving Repr

/-- The image-point residuals of a block adjustment: which tie points it used,
    whether it was carried out with them, how many ground control points it
    used (unknown if the paper does not say), and the root mean square of the
    image point residuals in azimuth and in range, in pixels. -/
structure BlockAdjustmentResiduals where
  /-- the tie points the adjustment used -/
  tiePointsUsed : String
  /-- whether the adjustment was carried out with the extracted tie points -/
  usesExtractedTiePoints : Bool
  /-- number of ground control points used; `none` if not stated -/
  groundControlPoints : Option Nat
  /-- RMS of image point residuals in azimuth, pixels -/
  rmsAzimuthPixels : Rat
  /-- RMS of image point residuals in range, pixels -/
  rmsRangePixels : Rat
  deriving Repr

/-- The precision needs of topographic mapping at a map scale, as a standard a
    paper invokes. `maxResidualRMSPixels` is the largest allowed RMS of image
    point residuals; it is `none` when the paper does not print the standard. -/
structure MappingPrecisionStandard where
  /-- the map scale, as printed -/
  mapScale : String
  /-- the allowed RMS residual in pixels, if printed -/
  maxResidualRMSPixels : Option Rat
  deriving Repr

/-- An assessment reported in a paper of whether a result meets a mapping
    precision standard: what was assessed, the standard, the verdict, and who
    made it. It differs from a comparison done over records: here the verdict
    is the one the paper states, because the threshold is not printed. -/
structure ReportedStandardAssessment where
  /-- what result was assessed -/
  assessed : String
  /-- the standard it was assessed against -/
  standard : MappingPrecisionStandard
  /-- whether the paper reports that the result meets the standard -/
  meets : Bool
  /-- who made the assessment -/
  assessedBy : String
  deriving Repr

/-- The image block used in the experiment. -/
def R3a53f64d512f8711 : Record SARImageBlock :=
  { value :=
      { system := "CASMSAR (Chinese airborne SAR system)"
        band := "X band"
        platform := "airborne"
        studyArea := "Ruoergai, Sichuan Province"
        strips := 11
        imagesPerStrip := 20
        images := 440
        imageWidth := 16384
        imageHeight := 8192
        resolutionMetres := (0.5 : Rat)
        overlapMoreThanPercent := (60 : Rat) }
    intake := W2289624808_intake }

/-- The auxiliary DEM used in matching. -/
def R484bc484aee4e32f : Record AuxiliaryDEM :=
  { value :=
      { mapScale := "1:50 000"
        resolutionMetres := (25 : Rat)
        heightAccuracyBetterThanMetres := (14 : Rat) }
    intake := W2289624808_intake }

/-- The accuracy of the platform track data used for rectification. -/
def Rcbf733e5ed437204 : Record PlatformTrackData :=
  { value :=
      { system := "Position and Orientation System (POS) of CASMSAR"
        accuracyBetterThanMetres := (2 : Rat)
        processing := "after post-treatment" }
    intake := W2289624808_intake }

/-- The ITPs extracted for the block with the paper's method. -/
def Re23cd654c4ad718b : Record TiePointExtraction :=
  { value :=
      { method := "SAR image matching integrating multi-information (this paper)"
        automatic := true
        tiePoints := 652 }
    intake := W2289624808_intake }

/-- The residuals of the block adjustment carried out with the extracted ITPs. -/
def Rc5f24e3f83d680df : Record BlockAdjustmentResiduals :=
  { value :=
      { tiePointsUsed := "the ITPs extracted with the method of this paper for the block"
        usesExtractedTiePoints := true
        groundControlPoints := none
        rmsAzimuthPixels := (3.1 : Rat)
        rmsRangePixels := (2.7 : Rat) }
    intake := W2289624808_intake }

/-- The paper's assessment of the adjustment result against the precision
    needs of 1:10 000 scale mapping, whose threshold the paper does not print. -/
def R38274420a2ee4762 : Record ReportedStandardAssessment :=
  { value :=
      { assessed := "block adjustment residuals with the automatically extracted ITPs"
        standard := { mapScale := "1:10 000", maxResidualRMSPixels := none }
        meets := true
        assessedBy := "the authors of this paper" }
    intake := W2289624808_intake }

/-- The paper's criterion for the method being effective for block adjustment:
    ITPs were extracted automatically and some were obtained, block adjustment
    was carried out with them, and the adjustment result is reported to meet
    the precision standard of the stated map scale. -/
def W2289624808_effectiveForBlockAdjustment
    (e : TiePointExtraction) (a : BlockAdjustmentResiduals)
    (s : ReportedStandardAssessment) : Prop :=
  e.automatic = true ∧ 0 < e.tiePoints ∧ a.usesExtractedTiePoints = true ∧ s.meets = true

/-- Claim 1: The result had showed that the method is effective for block adjustment of SAR data.
    Stated relative to the precision needs of 1:10 000 scale mapping, the
    standard the paper invokes but does not print; the verdict against it is
    the one the paper reports. -/
theorem W2289624808_claim_1 :
    W2289624808_effectiveForBlockAdjustment
      Re23cd654c4ad718b.value Rc5f24e3f83d680df.value R38274420a2ee4762.value := by
  unfold W2289624808_effectiveForBlockAdjustment
  exact ⟨rfl, by decide, rfl, rfl⟩

end Organum

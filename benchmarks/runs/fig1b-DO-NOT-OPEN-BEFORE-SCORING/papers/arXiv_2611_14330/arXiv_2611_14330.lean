import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2611_14330_intake : Intake :=
  { source := "sha256:03205eb00f6fb93de4fcab375f85cd6d5be5d73096f3a8cf34b149cfeb18e2d5", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A count of the objects in a stated population that meet a stated
    criterion, as a paper reports it. It differs from `StatedQuantity` in two
    ways. The value is an exact whole number. The record also keeps the
    population and the criterion, so a count of one sample cannot be read as a
    count of another. -/
structure ReportedObjectCount where
  /-- the population the count is taken over -/
  population : String
  /-- the criterion an object meets to be counted -/
  criterion : String
  /-- the number of objects, as stated -/
  count : Nat
  /-- how the count was obtained -/
  method : String
  /-- where the count comes from -/
  provenance : String

/-- The members of a stated population that meet a stated criterion, as a
    paper lists them by identifier. It differs from `ReportedObjectCount` by
    keeping the identifiers. The count is then the length of the list, and
    the identifiers can be checked against other records. -/
structure ListedObjectSubset where
  /-- the population the members are drawn from -/
  population : String
  /-- the criterion the listed members meet -/
  criterion : String
  /-- the identifiers of the members, as printed -/
  members : List String
  /-- how the members were determined -/
  method : String
  /-- where the list comes from -/
  provenance : String

/-- An archival recovery of an object that was discovered and designated
    recently. It records the discovery arc on which the published orbit
    rests, and the earliest year of that arc as stated. It also records the
    archival positions found for the object and the years or length they
    span. -/
structure ArchivalPrecoveryOfDesignatedObject where
  /-- the designation of the object, as printed -/
  designation : String
  /-- the arc on which the published (JPL) orbit rests, in words -/
  discoveryArc : String
  /-- the earliest year of the discovery arcs, as stated -/
  discoveryArcEarliestYear : Nat
  /-- what the archival positions are and how they were measured -/
  archivalPositions : String
  /-- the first year of the archival positions -/
  archivalFirstYear : Nat
  /-- the last year of the archival positions, when the text states it -/
  archivalLastYear : Option Nat
  /-- the length of the archival arc, when the text states it -/
  archivalArc : Option StatedQuantity
  /-- how the archival positions were tied to the designated object -/
  identification : String
  /-- where the finding comes from -/
  provenance : String

/-- The number of objects in the paper's catalogue. -/
def R6afa5f9461645eb0 : Record ReportedObjectCount :=
  { value :=
      { population := "the catalogue of this paper (NSC DR2 search plus one shift-and-stack candidate)"
        criterion := "listed as a catalogue object"
        count := 81
        method := "archival linking of NSC DR2 single-night detections, vetting and archival confirmation"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The number of catalogue objects not identified with designated objects. -/
def Rd15cbac8327da25a : Record ReportedObjectCount :=
  { value :=
      { population := "the catalogue of this paper"
        criterion := "not identified with a designated object (evidence classes A, B and C together)"
        count := 77
        method := "identification checks against known objects; evidence classes assigned per object"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The number of evidence class A candidates. -/
def R96d1a984fab3c577 : Record ReportedObjectCount :=
  { value :=
      { population := "catalogue objects not identified with designated objects"
        criterion := "evidence class A (multi-opposition, at least nine nights)"
        count := 53
        method := "evidence classes defined after the unused-exposure test"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The number of evidence class B candidates. -/
def R970d93a720ad5fd3 : Record ReportedObjectCount :=
  { value :=
      { population := "catalogue objects not identified with designated objects"
        criterion := "evidence class B"
        count := 12
        method := "evidence classes defined after the unused-exposure test"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The catalogue objects identified with designated objects. -/
def Raaed817d17e90e51 : Record ListedObjectSubset :=
  { value :=
      { population := "the catalogue of this paper; none of the other candidates had a designation as of 2026 November 9"
        criterion := "identified with a designated object"
        members := ["GCT0012", "GCT0046", "GCT0071", "GCT0074"]
        method := "identification with known objects at the detection epochs, forward propagation and an inverse screen against SBDB orbits, followed by joint fits"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The number of designated objects in the table of archival recoveries of designated objects. -/
def R69fce55bb6d262b2 : Record ReportedObjectCount :=
  { value :=
      { population := "designated objects recovered by the same chain, in the table of archival recoveries of designated objects"
        criterion := "designated object with archival positions published in full"
        count := 14
        method := "blind orbits from archival positions compared with JPL orbits"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The further catalogue objects identified with designated objects by joint fits with their MPC observations. -/
def R27fd27976ddef6f2 : Record ListedObjectSubset :=
  { value :=
      { population := "catalogue objects not in the table of archival recoveries of designated objects"
        criterion := "identified with a designated object after the inverse SBDB screen, by joint Find_Orb fits with their MPC observations"
        members := ["GCT0046", "GCT0071", "GCT0074"]
        method := "joint Find_Orb fits judged by criteria written before the fits"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The candidate L4 Neptune Trojans among the class A and B candidates. -/
def R3aa44973f4a602c7 : Record ListedObjectSubset :=
  { value :=
      { population := "class A and B candidates"
        criterion := "dynamical class L4 Trojan in the 10-Myr integrations"
        members := ["GCT0014", "GCT0015", "GCT0044", "GCT0077"]
        method := "REBOUND integrations of the nominal orbit and clones"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- The retrograde objects of the catalogue. -/
def R38eaa43acae5d998 : Record ListedObjectSubset :=
  { value :=
      { population := "the catalogue of this paper"
        criterion := "retrograde orbit"
        members := ["GCT0084"]
        method := "barycentric Find_Orb orbit fit"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- Archival positions of the recently designated 2026 GM21. -/
def Re25dadba123b8825 : Record ArchivalPrecoveryOfDesignatedObject :=
  { value :=
      { designation := "2026 GM21"
        discoveryArc := "JPL orbit resting on an arc of a few weeks; the object is one of those designated in 2025--2026 and is a Rubin discovery that the backward identification had missed"
        discoveryArcEarliestYear := 2025
        archivalPositions := "archival DECam positions of this work (CP-image PSF centroids and NSC DR2 measurements)"
        archivalFirstYear := 2015
        archivalLastYear := some 2021
        archivalArc := none
        identification := "joint fit of the archival positions with pseudo-observations from the JPL orbit"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- Archival positions of the recently designated 2025 OK697. -/
def Rf88ea0b07885f57c : Record ArchivalPrecoveryOfDesignatedObject :=
  { value :=
      { designation := "2025 OK697"
        discoveryArc := "41-day JPL arc; the JPL orbits of the short-arc designated objects rest on arcs from 2025--2026"
        discoveryArcEarliestYear := 2025
        archivalPositions := "forced positions in tracked DECam stacks from the shift-and-stack searches"
        archivalFirstYear := 2021
        archivalLastYear := none
        archivalArc := some { value := (2.3 : Rat), unit := "years", approximate := false }
        identification := "recovered in the shift-and-stack searches; joint fit with JPL ephemeris positions"
        provenance := "this paper" },
    intake := arXiv_2611_14330_intake }

/-- Claim 4: The catalogue has 498 objects with image-verified positions in two or more oppositions that had no designation when I registered them
    Negation proved: the catalogue holds 81 objects in all. That is fewer than
    498, so it cannot contain 498 objects of any kind. -/
theorem arXiv_2611_14330_claim_4 :
    R6afa5f9461645eb0.value.count < 498 := by
  decide +kernel

/-- Claim 5: 75 have been designated since, most from Rubin observations, and 423 remain candidates
    Negation proved. Four catalogue objects are identified with designated
    objects. The objects remaining number 77, or 53 + 12 counting only classes
    A and B. Under either reading the pair (75, 423) does not hold. -/
theorem arXiv_2611_14330_claim_5 :
    ¬ (Raaed817d17e90e51.value.members.length = 75 ∧
       (Rd15cbac8327da25a.value.count = 423 ∨
        R96d1a984fab3c577.value.count + R970d93a720ad5fd3.value.count = 423)) := by
  decide +kernel

/-- Claim 6: Of the designated objects, 72 were identified by joint fits in which my positions are consistent with independent published astrometry
    Negation proved. Under the reading "designated catalogue objects" there
    are four of them. Under the reading "all designated objects the paper
    reports", there are at most 14 + 3. Under either reading fewer than 72
    can have been identified. -/
theorem arXiv_2611_14330_claim_6 :
    Raaed817d17e90e51.value.members.length < 72 ∧
    R69fce55bb6d262b2.value.count + R27fd27976ddef6f2.value.members.length < 72 := by
  decide +kernel

/-- Claim 8: Six are L4 Neptune Trojans (four tested for libration only on earlier orbits), three are retrograde and eleven have a>150 au.
    Negation proved. The candidate L4 Neptune Trojans number four, not six.
    The retrograde objects number one, not three. Either fact alone refutes
    the conjunction. The count of objects with a>150 au is not recorded and
    is not needed. -/
theorem arXiv_2611_14330_claim_8 :
    ¬ (R3aa44973f4a602c7.value.members.length = 6 ∧
       R38eaa43acae5d998.value.members.length = 3) := by
  decide +kernel

/-- Claim 9: Archival images yield multi-opposition orbits and earlier arcs for recent discoveries.
    Proved for the earlier-arc part. For the recently designated 2026 GM21 and
    2025 OK697, the archival positions begin in years before the earliest
    year of the discovery arcs.
    not stated: multi-opposition: the paper never gives a test for what counts as a multi-opposition orbit -/
theorem arXiv_2611_14330_claim_9 :
    Re25dadba123b8825.value.archivalFirstYear < Re25dadba123b8825.value.discoveryArcEarliestYear ∧
    Rf88ea0b07885f57c.value.archivalFirstYear < Rf88ea0b07885f57c.value.discoveryArcEarliestYear := by
  decide +kernel

end Organum

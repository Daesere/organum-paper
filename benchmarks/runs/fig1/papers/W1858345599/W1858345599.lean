import Organum.Core

namespace Organum

/-- how this file came in. -/
def W1858345599_intake : Intake :=
  { source := "sha256:bb80b336268a5ca18f2f3d9f16e86c0c1245704707f43dbe136f90a15068b7c4", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-- A review's three-level rating of whether a vessel traffic simulation model represents
    the influence of infrastructure design and of encounters with other vessels on how
    vessels navigate. The rating is given by the reviewers from the model's published
    description. No library word rates this; it is a rating scale, not a measured quantity. -/
inductive VesselNavigationInfluenceRating where
  /-- the model includes interaction with both the infrastructure and other ships
      (legend: "Vessel navigation influence") -/
  | infrastructureAndEncounters
  /-- the model includes interaction only in encountering situations
      (legend: "Vessel navigation influence in encounters") -/
  | encountersOnly
  /-- the model includes neither (legend: "No vessel navigation influence") -/
  | noInfluence
  deriving DecidableEq, Repr

/-- A review's three-level rating of how a vessel traffic simulation model represents the
    choice of a vessel's path while sailing. The rating is given by the reviewers from the
    model's published description. No library word rates this. -/
inductive VesselPathChoiceRating where
  /-- legend: "Freedom of movement and path choice" -/
  | freeMovementAndPath
  /-- legend: "Movement fixed, but path choice generated" -/
  | fixedMovementGeneratedPath
  /-- legend: "Fixed movement and path" -/
  | fixedMovementAndPath
  deriving DecidableEq, Repr

/-- One row of a review's assessment table of vessel traffic simulation models: the model,
    identified by the citation the review gives for it, with the review's ratings of it for
    the influence of infrastructure design or vessel encounters on navigation and for path
    choice. The ratings are the reviewers' judgement from the model's published description,
    which the reviewers assume agrees with the model's real implementation. -/
structure SimulationModelNavigationRating where
  /-- the model, as the citation the review gives for it -/
  model : String
  /-- the review's rating for influence on vessel navigation -/
  influence : VesselNavigationInfluenceRating
  /-- the review's rating for path choice -/
  pathChoice : VesselPathChoiceRating

/-- A reviewed simulation model that the review reports as developed for a scenario other
    than a port, with that scenario as the review names it. -/
structure OtherScenarioModel where
  /-- the model, as the citation the review gives for it -/
  model : String
  /-- the scenario the model was developed for, as named by the review -/
  scenario : String

/-- Table 2 (navigational behaviour assessment) of this review: ratings of the model of
    Groenveld (Harboursim). -/
def R5a598c0fb684eb79 : Record SimulationModelNavigationRating :=
  { value := { model := "Groenveld, 1983", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Park and Noh. -/
def Rd6c4906568d6759e : Record SimulationModelNavigationRating :=
  { value := { model := "Park and Noh, 1987", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Hassan. -/
def R58bccdcc6074f915 : Record SimulationModelNavigationRating :=
  { value := { model := "Hassan, 1993", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Thiers and Gerrit (Port of Antwerp). -/
def R5cbdaf9c2e735a90 : Record SimulationModelNavigationRating :=
  { value := { model := "Thiers and Gerrit, 1998", influence := .encountersOnly,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Demirci. -/
def Rdf60057886bc526d : Record SimulationModelNavigationRating :=
  { value := { model := "Demirci, 2003", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Yeo et al. (port of Busan). -/
def Rfbf8e8854b64c77c : Record SimulationModelNavigationRating :=
  { value := { model := "Yeo et al., 2007", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Almaz and Altiok (Delaware River). -/
def Rf133f94c25b4841c : Record SimulationModelNavigationRating :=
  { value := { model := "Almaz and Altiok, 2012", influence := .noInfluence,
               pathChoice := .fixedMovementGeneratedPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Piccoli. -/
def Rd32b43c2869be53b : Record SimulationModelNavigationRating :=
  { value := { model := "Piccoli, 2014", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Hasegawa et al. (Osaka Bay). -/
def R47ff7b6ce5d05584 : Record SimulationModelNavigationRating :=
  { value := { model := "Hasegawa et al., 2001", influence := .infrastructureAndEncounters,
               pathChoice := .freeMovementAndPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Goerlandt and Kujala. -/
def Raf005b31b9dc2110 : Record SimulationModelNavigationRating :=
  { value := { model := "Goerlandt and Kujala, 2011", influence := .noInfluence,
               pathChoice := .fixedMovementGeneratedPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Huang et al. -/
def R85414cd5357f67de : Record SimulationModelNavigationRating :=
  { value := { model := "Huang et al., 2013", influence := .encountersOnly,
               pathChoice := .fixedMovementGeneratedPath },
    intake := W1858345599_intake }

/-- Table 2 of this review: ratings of the model of Rayo. -/
def R768a3714e4f751c5 : Record SimulationModelNavigationRating :=
  { value := { model := "Rayo, 2013", influence := .noInfluence,
               pathChoice := .fixedMovementAndPath },
    intake := W1858345599_intake }

/-- The four reviewed simulation models that this review reports as developed for scenarios
    other than a port, with the scenario it names for each. -/
def R2409418dbc9c9c7b : Record (List OtherScenarioModel) :=
  { value := [ { model := "Hasegawa et al., 2001", scenario := "bay" },
               { model := "Goerlandt and Kujala, 2011", scenario := "gulf" },
               { model := "Huang et al., 2013", scenario := "waterway network" },
               { model := "Rayo, 2013", scenario := "waterway approach channel" } ],
    intake := W1858345599_intake }

/-- All rows of Table 2 (navigational behaviour assessment) of this review, as records. -/
def W1858345599_table2 : List SimulationModelNavigationRating :=
  [R5a598c0fb684eb79.value, Rd6c4906568d6759e.value, R58bccdcc6074f915.value,
   R5cbdaf9c2e735a90.value, Rdf60057886bc526d.value, Rfbf8e8854b64c77c.value,
   Rf133f94c25b4841c.value, Rd32b43c2869be53b.value, R47ff7b6ce5d05584.value,
   Raf005b31b9dc2110.value, R85414cd5357f67de.value, R768a3714e4f751c5.value]

/-- Claim 1: This review shows that the influence of infrastructure design or vessel encounter on vessel navigation behaviour and free path choice have not been implemented in port simulations.

    Stated over Table 2 of the review. An element counts as implemented in a model when the
    review gives the model the rating for the element itself: "Vessel navigation influence"
    (interaction with both infrastructure and other ships) for the influence, and
    "Freedom of movement and path choice" for free path choice. Port simulations are all
    models in Table 2 except the four the review reports as developed for a scenario other
    than a port. The Delaware River model of Almaz and Altiok, which the review assesses
    with the port models, is kept in, which makes the statement stronger. Under a reading in
    which an encounter-only rating ("Vessel navigation influence in encounters") also counts
    as implemented, the Thiers and Gerrit row would refute the first part. -/
theorem W1858345599_claim_1 :
    ∀ a ∈ W1858345599_table2,
      (∀ o ∈ R2409418dbc9c9c7b.value, o.model ≠ a.model) →
      a.influence ≠ VesselNavigationInfluenceRating.infrastructureAndEncounters ∧
        a.pathChoice ≠ VesselPathChoiceRating.freeMovementAndPath := by
  intro a ha hnot
  simp only [W1858345599_table2, List.mem_cons] at ha
  rcases ha with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | h
  all_goals first
    | exact ⟨by decide, by decide⟩
    | exact ((hnot _ (List.Mem.head _)) rfl).elim
    | exact ((hnot _ (List.Mem.tail _ (List.Mem.head _))) rfl).elim
    | exact ((hnot _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))) rfl).elim
    | exact ((hnot _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))))) rfl).elim
    | cases h
    | exact absurd h (List.not_mem_nil _)
    | exact absurd h List.not_mem_nil
    | simp at h

end Organum

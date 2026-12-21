import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4405330505_intake : Intake :=
  { source := "sha256:aaec7fbb5b3b1e963530c305f9f4a42a5aa25bab1c8407fad4be4d12b708ddd2", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4db4e3623195", submitter := "organum-reader" }

/-- An aquatic animal group named in early modern sources on the Americas. It names
    the group as the sources do, not a resolved species. -/
inductive AquaticAnimalGroup where
  /-- manatee or peixe-boi (Trichechus sp.). -/
  | manatee
  /-- freshwater or marine turtle (Order Testudines). -/
  | turtle
  /-- pirarucu (Arapaima gigas). -/
  | arapaima
  deriving DecidableEq, Repr

/-- A kind of dealing between people and animals that a historical source reports. -/
inductive AnimalUsePractice where
  /-- newcomers observed how local or indigenous people dealt with the animal. -/
  | observationOfLocalPractice
  /-- the dealing required indigenous knowledge or indigenous labour. -/
  | dependenceOnIndigenousKnowledge
  /-- animals were caught or taken from the wild. -/
  | capture
  /-- the animal or its parts were made into food products or objects. -/
  | processingIntoProduct
  /-- the animal or its meat was sold. -/
  | sale
  /-- live animals or their parts were sent across an ocean. -/
  | longDistanceShipment
  deriving DecidableEq, Repr

/-- A dealing with aquatic animals as reported by a historical study. It holds the
    animals, the practices, the place and years as given, the source that reports
    it, and a description in the formaliser's words. -/
structure HistoricalAnimalUseReport where
  /-- the animal groups the report is about. -/
  animals     : List AquaticAnimalGroup
  /-- the practices the report describes. -/
  practices   : List AnimalUsePractice
  /-- the place the report concerns, as given. -/
  place       : String
  /-- the years the report gives, empty when it gives none. -/
  years       : List Nat
  /-- who reports it: the paper itself, or the source the paper cites. -/
  reportedIn  : String
  /-- what the report says, in the formaliser's words. -/
  description : String

/-- Turtle, manatee and pirarucu capture in Brazil required indigenous knowledge and labour. -/
def R96cb826ac97dfcc7 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle, .manatee, .arapaima]
        practices := [.dependenceOnIndigenousKnowledge, .capture]
        place := "Brazil, best capture points organised as Royal Treasury fisheries or religious missions"
        years := []
        reportedIn := "this paper, citing secondary historical studies and an Overseas Historical Archive document"
        description := "capture of turtles, manatees or pirarucu required indigenous knowledge and labour" }
    intake := W4405330505_intake }

/-- Yves d'Evreux observed local turtle-capture practices in Maranhão. -/
def Re31aa3a311184968 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle]
        practices := [.observationOfLocalPractice]
        place := "Maranhão"
        years := [1613, 1614]
        reportedIn := "this paper, citing d'Evreux's account of his expedition"
        description := "the French naturalist Yves d'Evreux observed local turtle-capture practices during his expedition" }
    intake := W4405330505_intake }

/-- Varnhagen's description of how Amazon dwellers caught turtles. -/
def Rd5f10fa2825e9733 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle]
        practices := [.capture]
        place := "banks of the Amazon"
        years := []
        reportedIn := "this paper, citing Varnhagen's História Geral do Brasil"
        description := "turtles were awaited when they came to lay eggs, turned over with a stake, carried by canoe tied through a hole in the shell, and kept in closed pools until killed" }
    intake := W4405330505_intake }

/-- Cristóvão de Lisboa on manatee use for food and butter making. -/
def R444c59741c45e010 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.manatee]
        practices := [.processingIntoProduct]
        place := "Maranhão (the subject of Cristóvão de Lisboa's work)"
        years := []
        reportedIn := "this paper, citing Cristóvão de Lisboa's História dos Animais e Árvores do Maranhão"
        description := "the whole body of the manatee was used for consumption and for making butter" }
    intake := W4405330505_intake }

/-- Taylor's manuscript on turtles kept in sea pens at Port Royal until sold. -/
def Re756aceae17a10e1 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle]
        practices := [.sale]
        place := "Chocolatahole, at the entrance to Port Royal Harbour, Jamaica"
        years := []
        reportedIn := "this paper, quoting John Taylor's manuscript as edited by Buisseret"
        description := "turtles were kept in pens built with piles in the sea and fed sea grass until sold to the butcher" }
    intake := W4405330505_intake }

/-- Turtle shell made into objects of commercial value. -/
def R5e581be254dc1d34 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle]
        practices := [.processingIntoProduct]
        place := "not stated in the passage"
        years := []
        reportedIn := "this paper, citing Sales"
        description := "many objects of commercial value, such as boxes or combs, were produced from turtles" }
    intake := W4405330505_intake }

/-- A cage of live turtles arrived in Lisbon for the Royal Cabinet. -/
def R729e10911d2ea9bb : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle]
        practices := [.longDistanceShipment]
        place := "sent from the Americas to Lisbon, Real Gabinete"
        years := [1788]
        reportedIn := "this paper, citing an Overseas Historical Archive document"
        description := "a cage with live turtles arrived in Lisbon for the Royal Cabinet" }
    intake := W4405330505_intake }

/-- Large turtles arrived in England for exhibition and consumption. -/
def R9a9153c06449c670 : Record HistoricalAnimalUseReport :=
  { value :=
      { animals := [.turtle]
        practices := [.longDistanceShipment]
        place := "England"
        years := [1753, 1754]
        reportedIn := "this paper, citing Parsons"
        description := "large turtles arrived in England for exhibition and consumption" }
    intake := W4405330505_intake }

/-- The reports this file records. -/
def W4405330505_reports : List HistoricalAnimalUseReport :=
  [R96cb826ac97dfcc7.value, Re31aa3a311184968.value, Rd5f10fa2825e9733.value,
   R444c59741c45e010.value, Re756aceae17a10e1.value, R5e581be254dc1d34.value,
   R729e10911d2ea9bb.value, R9a9153c06449c670.value]

/-- Some report in the list describes the given practice. -/
def reportsAnimalUsePractice (rs : List HistoricalAnimalUseReport) (p : AnimalUsePractice) : Bool :=
  rs.any (fun r => r.practices.contains p)

/-- Every animal group shipped over long distances in the list also appears in some
    report of capture. This is the sense in which long-distance shipment rests on
    extraction. -/
def shipmentRestsOnCapture (rs : List HistoricalAnimalUseReport) : Bool :=
  rs.all (fun r =>
    !(r.practices.contains .longDistanceShipment) ||
      r.animals.all (fun a => rs.any (fun s => s.practices.contains .capture && s.animals.contains a)))

/-- Claim 1: In this way, we show how aquatic animals have been systematically appropriated, exploited, transformed and commodified, hinting at some of the social, political, economic and environmental implications for the early modern Atlantic.
    The records hold instances of appropriation (observation of local practice or
    dependence on indigenous knowledge), exploitation (capture), transformation
    (processing into products) and commodification (sale).
    not stated: systematically: the paper gives no criterion for when appropriation or exploitation counts as systematic.
    not stated: implications: the paper only hints at the implications and gives no test of them. -/
theorem W4405330505_claim_1 :
    (reportsAnimalUsePractice W4405330505_reports .observationOfLocalPractice ||
       reportsAnimalUsePractice W4405330505_reports .dependenceOnIndigenousKnowledge) = true ∧
    reportsAnimalUsePractice W4405330505_reports .capture = true ∧
    reportsAnimalUsePractice W4405330505_reports .processingIntoProduct = true ∧
    reportsAnimalUsePractice W4405330505_reports .sale = true := by
  decide

/-- Claim 2: These long-distance pre-industrial interactions and relationships, the so-called oceanic teleconnections, are underpinned by the utilization and extraction of animals with impacts on open sea, coastal and estuarine ecosystems
    The records hold long-distance shipments of animals, and every shipped animal group
    is also one whose capture is recorded.
    not stated: pre-industrial: the paper's text gives no date that bounds the industrial period.
    not stated: impacts on open sea, coastal and estuarine ecosystems: the paper says the captures may or may not have impacted environments and defers counting the captured animals to a future study. -/
theorem W4405330505_claim_2 :
    reportsAnimalUsePractice W4405330505_reports .longDistanceShipment = true ∧
    shipmentRestsOnCapture W4405330505_reports = true := by
  decide

end Organum

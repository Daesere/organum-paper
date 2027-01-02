import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R38

/-- a fact that may be missing: fine when missing, otherwise it must pass `p`. -/
def missingOr {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => true
  | some v => p v

/-- a fact that may be missing: it must be there and pass `p`. -/
def knownAnd {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => false
  | some v => p v

/-- `low ≤ x ≤ high`. -/
def within (low high x : Rat) : Bool := decide (low ≤ x) && decide (x ≤ high)

/-- how many of these are true. -/
def howMany (l : List Bool) : Nat := (l.filter fun b => b).length

/-- every one of `needed` is in `l`. -/
def coversAll {α : Type} [DecidableEq α] (needed l : List α) : Bool :=
  needed.all fun n => l.any fun x => decide (x = n)

/-- how many different values `l` has. -/
def howManyDifferent {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | x :: l => (if l.any (fun y => decide (y = x)) then 0 else 1) + howManyDifferent l

/-- the sum of a list. -/
def total (l : List Rat) : Rat := l.foldr (fun x s => x + s) 0


/-- Where the researchers obtained the account. -/
inductive «ResidentAccountsSource» where
  /-- Field interview -/
  | «fieldInterview»
  /-- Inventory project -/
  | «inventoryProject»
  /-- Published account -/
  | «publishedAccount»
  /-- Other source -/
  | «otherSource»
  deriving DecidableEq, Repr

/-- The activity the resident described. -/
inductive «ResidentAccountsActivity» where
  /-- Dam construction -/
  | «damConstruction»
  /-- Building or occupying a home -/
  | «buildingOrOccupyingAHome»
  /-- Fishing -/
  | «fishing»
  /-- Floodplain farming -/
  | «floodplainFarming»
  /-- Community gatherings -/
  | «communityGatherings»
  /-- Other activity -/
  | «otherActivity»
  deriving DecidableEq, Repr

/-- What the resident recalled people doing in response to a government rule. -/
inductive «ResidentAccountsResponseToRules» where
  /-- Following the rule -/
  | «followingTheRule»
  /-- Negotiating with officials -/
  | «negotiatingWithOfficials»
  /-- Working around the rule -/
  | «workingAroundTheRule»
  /-- Challenging the rule -/
  | «challengingTheRule»
  /-- Stopping the activity -/
  | «stoppingTheActivity»
  /-- No response described -/
  | «noResponseDescribed»
  deriving DecidableEq, Repr

/-- How the resident came to know about the events described. -/
inductive «ResidentAccountsMemorySource» where
  /-- Personal experience -/
  | «personalExperience»
  /-- Family stories -/
  | «familyStories»
  /-- Other residents’ stories -/
  | «otherResidentsStories»
  /-- Multiple sources -/
  | «multipleSources»
  deriving DecidableEq, Repr

/-- one of: Experiences residents described in their accounts of life around the dam. -/
structure «ResidentAccountsItem» where
  /-- Where the researchers obtained the account. -/
  «source» : Option («ResidentAccountsSource»)
  /-- The activity the resident described. -/
  «activity» : «ResidentAccountsActivity»
  /-- What the resident recalled people doing in response to a government rule. -/
  «responseToRules» : «ResidentAccountsResponseToRules»
  /-- How the resident came to know about the events described. -/
  «memorySource» : Option («ResidentAccountsMemorySource»)
  /-- Whether the resident described the activity as part of what made them a member of the dam community. -/
  «groupIdentity» : Bool
  deriving DecidableEq, Repr

/-- A historical and field study that traces government management of the dam area and documents residents’ accounts of life there. -/
structure Answer where
  /-- The first calendar year covered by the historical study. -/
  «startYear» : Option (Rat)
  /-- The last calendar year covered by the study. -/
  «endYear» : Option (Rat)
  /-- Whether the researchers reviewed published histories of the dam area. -/
  «literatureReview» : Bool
  /-- Whether the researchers examined records from Brazil’s National Department of Works Against Drought (DNOCS). -/
  «agencyRecords» : Bool
  /-- Whether the researchers used material from the Participatory Inventory Project. -/
  «inventoryUse» : Bool
  /-- The number of visits researchers made to the dam area. -/
  «fieldVisits» : Option (Rat)
  /-- The number of residents whose accounts the study examined. -/
  «residentCount» : Option (Rat)
  /-- Whether people who came to build the dam settled on the banks of the reservoir. -/
  «workerSettlement» : Bool
  /-- Whether DNOCS granted residents the right to occupy plots around the reservoir. -/
  «landTenure» : Bool
  /-- Whether government rules covered fishing in the reservoir. -/
  «fishingRules» : Bool
  /-- Whether government rules covered farming on land exposed when the water receded. -/
  «farmingRules» : Bool
  /-- Whether the dam had been listed as a cultural heritage site by the time of the fieldwork. -/
  «heritageListing» : Bool
  /-- Experiences residents described in their accounts of life around the dam. -/
  «residentAccounts» : List «ResidentAccountsItem»
  deriving DecidableEq, Repr

/-- Rule 1: at least 2 accounts, and at least 3 when more than 20 residents are reported. -/
def hasEnoughAccounts (a : Answer) : Bool :=
  decide (2 ≤ a.residentAccounts.length) &&
  missingOr a.residentCount (fun (n : Rat) =>
    decide (n ≤ 20) || decide (3 ≤ a.residentAccounts.length))

/-- Rule 2: the number of residents, if given, is at least 2. -/
def hasSeveralResidents (a : Answer) : Bool :=
  missingOr a.residentCount (fun (n : Rat) => decide (2 ≤ n))

/-- Rule 3: at least one rule on land tenure, fishing or farming is present. -/
def hasLivingOrWorkingRule (a : Answer) : Bool :=
  a.landTenure || a.fishingRules || a.farmingRules

/-- The account is about fishing or floodplain farming. -/
def isWorkAccount (r : ResidentAccountsItem) : Bool :=
  r.activity == ResidentAccountsActivity.fishing ||
  r.activity == ResidentAccountsActivity.floodplainFarming

/-- The account is about building or occupying a home. -/
def isHomeAccount (r : ResidentAccountsItem) : Bool :=
  r.activity == ResidentAccountsActivity.buildingOrOccupyingAHome

/-- Rule 4: at least one account is about fishing or floodplain farming. -/
def coversWorking (a : Answer) : Bool :=
  a.residentAccounts.any (fun (r : ResidentAccountsItem) => isWorkAccount r)

/-- Rule 5: a home account, or land tenure together with at least two different activities. -/
def coversLiving (a : Answer) : Bool :=
  (a.residentAccounts.any (fun (r : ResidentAccountsItem) => isHomeAccount r)) ||
  (a.landTenure &&
    decide (2 ≤ howManyDifferent
      (a.residentAccounts.map (fun (r : ResidentAccountsItem) => r.activity))))

/-- Rule 6: one single account is about home, fishing or farming and describes a response to a rule. -/
def linksRulesToLives (a : Answer) : Bool :=
  a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
    (isHomeAccount r || isWorkAccount r) &&
    !(r.responseToRules == ResidentAccountsResponseToRules.noResponseDescribed))

/-- Rule 7: published histories or agency records were examined. -/
def hasDocumentaryBasis (a : Answer) : Bool :=
  a.literatureReview || a.agencyRecords

/-- Rule 8a: the number of field visits is given and is at least 1. -/
def originByVisits (a : Answer) : Bool :=
  knownAnd a.fieldVisits (fun (v : Rat) => decide (1 ≤ v))

/-- Rule 8b: at least one account comes from a field interview or the inventory project. -/
def originByDirectSource (a : Answer) : Bool :=
  a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
    r.source == some ResidentAccountsSource.fieldInterview ||
    r.source == some ResidentAccountsSource.inventoryProject)

/-- Rule 8c: the inventory was used, and the resident count or some account's source is given. -/
def originByInventory (a : Answer) : Bool :=
  a.inventoryUse &&
  (knownAnd a.residentCount (fun (_ : Rat) => true) ||
    (a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
      knownAnd r.source (fun (_ : ResidentAccountsSource) => true))))

/-- Rule 8d: at least 4 accounts come from published accounts or other sources. -/
def originByManyReprints (a : Answer) : Bool :=
  decide (4 ≤ (a.residentAccounts.filter (fun (r : ResidentAccountsItem) =>
    r.source == some ResidentAccountsSource.publishedAccount ||
    r.source == some ResidentAccountsSource.otherSource)).length)

/-- Rule 8: at least one of the four ways to trace the accounts holds. -/
def hasTraceableOrigin (a : Answer) : Bool :=
  originByVisits a || originByDirectSource a || originByInventory a || originByManyReprints a

/-- Rule 9: at least one account has a memory source that is missing or is not only other residents' stories. -/
def notOnlyHearsay (a : Answer) : Bool :=
  a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
    missingOr r.memorySource (fun (m : ResidentAccountsMemorySource) =>
      m == ResidentAccountsMemorySource.personalExperience ||
      m == ResidentAccountsMemorySource.familyStories ||
      m == ResidentAccountsMemorySource.multipleSources))

/-- Rule 10: the last year, if given, lies from 1965 to 2030. -/
def reachesRememberedPeriod (a : Answer) : Bool :=
  missingOr a.endYear (fun (e : Rat) => within 1965 2030 e)

/-- Rule 11: the first year, if given, lies from 1700 to 1980. -/
def startsEarlyEnough (a : Answer) : Bool :=
  missingOr a.startYear (fun (s : Rat) => within 1700 1980 s)

/-- Rule 12: if both years are given, they are at least 20 years apart. -/
def periodLongEnough (a : Answer) : Bool :=
  missingOr a.startYear (fun (s : Rat) =>
    missingOr a.endYear (fun (e : Rat) => decide (20 ≤ e - s)))

/-- An answer is accepted when it meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  hasEnoughAccounts a &&
  hasSeveralResidents a &&
  hasLivingOrWorkingRule a &&
  coversWorking a &&
  coversLiving a &&
  linksRulesToLives a &&
  hasDocumentaryBasis a &&
  hasTraceableOrigin a &&
  notOnlyHearsay a &&
  reachesRememberedPeriod a &&
  startsEarlyEnough a &&
  periodLongEnough a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «startYear» := some ((1906 : Rat)), «endYear» := some ((2020 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := true, «fieldVisits» := some ((10 : Rat)), «residentCount» := some ((33 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1890 : Rat)), «endYear» := some ((2010 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((4 : Rat)), «residentCount» := some ((18 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1884 : Rat)), «endYear» := some ((2023 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := true, «fieldVisits» := some ((15 : Rat)), «residentCount» := some ((64 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«challengingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«otherSource»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«challengingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«stoppingTheActivity», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := none, «endYear» := none, «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := true, «fieldVisits» := some ((3 : Rat)), «residentCount» := some ((16 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1950 : Rat)), «endYear» := some ((2016 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((6 : Rat)), «residentCount» := some ((21 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1930 : Rat)), «endYear» := some ((2018 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((19 : Rat)), «residentCount» := some ((9 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«stoppingTheActivity», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1906 : Rat)), «endYear» := some ((2021 : Rat)), «literatureReview» := true, «agencyRecords» := false, «inventoryUse» := true, «fieldVisits» := some ((3 : Rat)), «residentCount» := some ((16 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := false, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1884 : Rat)), «endYear» := some ((2024 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := true, «fieldVisits» := some ((2 : Rat)), «residentCount» := some ((57 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«stoppingTheActivity», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1906 : Rat)), «endYear» := some ((2023 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := true, «fieldVisits» := some ((4 : Rat)), «residentCount» := some ((20 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«stoppingTheActivity», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«otherActivity», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1906 : Rat)), «endYear» := some ((2022 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((7 : Rat)), «residentCount» := some ((23 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := none, «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := none, «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := none, «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«challengingTheRule», «memorySource» := none, «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := none, «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := none, «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «startYear» := some ((1884 : Rat)), «endYear» := some ((2022 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((9 : Rat)), «residentCount» := some ((0 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [] } : Answer),
   ({ «startYear» := some ((1977 : Rat)), «endYear» := some ((2023 : Rat)), «literatureReview» := true, «agencyRecords» := false, «inventoryUse» := true, «fieldVisits» := some ((16 : Rat)), «residentCount» := some ((52 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«multipleSources»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«communityGatherings», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1906 : Rat)), «endYear» := some ((2019 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((3 : Rat)), «residentCount» := some ((1 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«stoppingTheActivity», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1884 : Rat)), «endYear» := some ((2020 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := true, «fieldVisits» := some ((4 : Rat)), «residentCount» := some ((26 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«inventoryProject»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1888 : Rat)), «endYear» := some ((1906 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((2 : Rat)), «residentCount» := some ((8 : Rat)), «workerSettlement» := true, «landTenure» := false, «fishingRules» := false, «farmingRules» := false, «heritageListing» := false, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«damConstruction», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((2022 : Rat)), «endYear» := some ((2022 : Rat)), «literatureReview» := false, «agencyRecords» := false, «inventoryUse» := false, «fieldVisits» := some ((11 : Rat)), «residentCount» := some ((46 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1945 : Rat)), «endYear» := some ((2021 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((8 : Rat)), «residentCount» := some ((35 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«noResponseDescribed», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := false } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := some ((1890 : Rat)), «endYear» := some ((2020 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((2 : Rat)), «residentCount» := some ((0 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [] } : Answer),
   ({ «startYear» := some ((1884 : Rat)), «endYear» := some ((2021 : Rat)), «literatureReview» := true, «agencyRecords» := true, «inventoryUse» := false, «fieldVisits» := some ((0 : Rat)), «residentCount» := some ((17 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«negotiatingWithOfficials», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«personalExperience»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«publishedAccount»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«familyStories»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer),
   ({ «startYear» := none, «endYear» := none, «literatureReview» := false, «agencyRecords» := false, «inventoryUse» := false, «fieldVisits» := some ((5 : Rat)), «residentCount» := some ((19 : Rat)), «workerSettlement» := true, «landTenure» := true, «fishingRules» := true, «farmingRules» := true, «heritageListing» := true, «residentAccounts» := [({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«buildingOrOccupyingAHome», «responseToRules» := «ResidentAccountsResponseToRules».«followingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«fishing», «responseToRules» := «ResidentAccountsResponseToRules».«workingAroundTheRule», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»), ({ «source» := some («ResidentAccountsSource».«fieldInterview»), «activity» := «ResidentAccountsActivity».«floodplainFarming», «responseToRules» := «ResidentAccountsResponseToRules».«challengingTheRule», «memorySource» := some («ResidentAccountsMemorySource».«otherResidentsStories»), «groupIdentity» := true } : «ResidentAccountsItem»)] } : Answer)]

/-- How did government rules for living and working around the Cedro Dam in Quixadá, Brazil, shape what residents remember about the area and how they see themselves as a community? -/
def tried : Organum.Spec.Tried :=
  ⟨"How did government rules for living and working around the Cedro Dam in Quixadá, Brazil, shape what residents remember about the area and how they see themselves as a community?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R38.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R38

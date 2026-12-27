import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R38

/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => false

/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => true

/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool :=
  match o with
  | some _ => false
  | none => true

/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat := (xs.filter (fun b => b)).length

/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat := xs.foldl (fun n x => if x.1 then n + x.2 else n) 0

/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat := xs.foldl (fun s x => s + x) 0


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

/-- An account of home life, fishing or farming around the reservoir. -/
def isDailyLife (r : ResidentAccountsItem) : Bool :=
  (r.activity == .buildingOrOccupyingAHome) || (r.activity == .fishing)
    || (r.activity == .floodplainFarming)

/-- The account tells how people reacted to a rule. -/
def hasResponse (r : ResidentAccountsItem) : Bool :=
  !(r.responseToRules == .noResponseDescribed)

/-- The account reacts to a fishing or farming rule that the study says did not exist. -/
def clashesWithRules (a : Answer) (r : ResidentAccountsItem) : Bool :=
  (hasResponse r) &&
    (((r.activity == .fishing) && (!a.fishingRules))
      || ((r.activity == .floodplainFarming) && (!a.farmingRules)))

/-- Someone claims to have personally built a dam that was finished in 1906. -/
def impossibleMemory (r : ResidentAccountsItem) : Bool :=
  (r.activity == .damConstruction) && (r.memorySource == some .personalExperience)

/-- All accounts are about one and the same given activity. -/
def onlyAbout (a : Answer) (k : ResidentAccountsActivity) : Bool :=
  a.residentAccounts.all (fun (r : ResidentAccountsItem) => r.activity == k)

def accepts (a : Answer) : Bool :=
  -- No accounts, or a single one: nothing on what residents as a community remember.
  let tooFewAccounts : Bool := decide (a.residentAccounts.length < 2)
  -- Only dam building, gatherings or unnamed activities: life under the rules is absent.
  let noDailyLife : Bool := !(a.residentAccounts.any isDailyLife)
  -- No account of life after construction ties a memory to a rule the study found.
  let noLinkToRules : Bool :=
    !(a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
        (hasResponse r) && (!(r.activity == .damConstruction)) && (!(clashesWithRules a r))))
  -- No rules on plots, fishing or farming: nothing that could have shaped memory.
  let noRules : Bool := (!a.landTenure) && (!a.fishingRules) && (!a.farmingRules)
  -- The living half is wholly absent: no right to plots, and every account is on one kind of work.
  let livingAbsent : Bool :=
    (!a.landTenure) && ((onlyAbout a .fishing) || (onlyAbout a .floodplainFarming))
  -- The working half is absent: no rule on fishing or farming, and no other
  -- activity in which people reacted to a rule.
  let workingAbsent : Bool :=
    (!a.fishingRules) && (!a.farmingRules)
      && (!(a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
            (r.activity == .otherActivity) && (hasResponse r))))
  -- Neither histories nor agency records: the rules rest on recollection alone.
  let noDocuments : Bool := (!a.literatureReview) && (!a.agencyRecords)
  -- One person (or nobody) cannot speak for a community.
  let noCommunity : Bool := !(ifStated a.residentCount (fun (n : Rat) => decide (n ≥ 2)))
  -- Field interviews are reported although nobody ever went there.
  let interviewsWithoutVisit : Bool :=
    (stated a.fieldVisits (fun (n : Rat) => decide (n < 1)))
      && (a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
            r.source == some .fieldInterview))
  -- The history starts so late that generations of rules are missing, or centuries too early.
  let badStart : Bool :=
    !(ifStated a.startYear (fun (y : Rat) => within 1700 1985 y))
  -- The history stops before the period residents can remember, or lies in the future.
  let badEnd : Bool :=
    !(ifStated a.endYear (fun (y : Rat) => within 1950 2027 y))
  -- The period is reversed or far too short to show how rules shaped memory.
  let badSpan : Bool :=
    stated a.startYear (fun (s : Rat) =>
      stated a.endYear (fun (e : Rat) => decide (e - s < 20)))
  -- Half or more of the testimony is first-hand memory of building a dam finished in 1906.
  let impossibleTestimony : Bool :=
    (a.residentAccounts.any impossibleMemory)
      && (decide (2 * (a.residentAccounts.filter impossibleMemory).length
            ≥ a.residentAccounts.length))
  -- The reader cannot tell what the study rests on.
  let unclearStudy : Bool :=
    decide (howMany [
      missing a.startYear,
      missing a.endYear,
      missing a.fieldVisits,
      missing a.residentCount,
      a.residentAccounts.all (fun (r : ResidentAccountsItem) => missing r.source),
      a.residentAccounts.all (fun (r : ResidentAccountsItem) => missing r.memorySource)
    ] ≥ 4)
  -- Weaknesses that are forgiven alone.
  let tooWeak : Bool :=
    decide (weight [
      -- only two residents
      (stated a.residentCount (fun (n : Rat) => decide (n < 3)), 2),
      -- a very narrow set of accounts
      ((decide (a.residentAccounts.length < 3))
        || (onlyAbout a .fishing) || (onlyAbout a .floodplainFarming)
        || (onlyAbout a .buildingOrOccupyingAHome), 1),
      -- only one kind of document behind the rules
      ((!a.agencyRecords) || (!a.literatureReview), 1),
      -- hardly any fieldwork, and no inventory to make up for it
      ((stated a.fieldVisits (fun (n : Rat) => decide (n < 2))) && (!a.inventoryUse), 1),
      -- a plainly recent study that conflicts with the known federal listing of the dam
      ((!a.heritageListing)
        && (a.inventoryUse || (stated a.endYear (fun (y : Rat) => decide (y ≥ 1990)))), 2),
      -- some account conflicts with the rules found, the sources used or the age of the dam
      ((a.residentAccounts.any (clashesWithRules a))
        || (a.residentAccounts.any impossibleMemory)
        || ((!a.inventoryUse)
            && (a.residentAccounts.any (fun (r : ResidentAccountsItem) =>
                  r.source == some .inventoryProject))), 2)
    ] ≥ 4)
  (!tooFewAccounts) && (!noDailyLife) && (!noLinkToRules) && (!noRules)
    && (!livingAbsent) && (!workingAbsent) && (!noDocuments) && (!noCommunity)
    && (!interviewsWithoutVisit) && (!badStart) && (!badEnd) && (!badSpan)
    && (!impossibleTestimony) && (!unclearStudy) && (!tooWeak)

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
  ⟨"How did government rules for living and working around the Cedro Dam in Quixadá, Brazil, shape what residents remember about the area and how they see themselves as a community?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R38.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Alone.R38

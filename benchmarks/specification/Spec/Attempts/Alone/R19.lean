import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R19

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


/-- When the workstation needs a network connection to use the software. -/
inductive «NetworkAccess» where
  /-- never -/
  | «never»
  /-- at setup only -/
  | «atSetupOnly»
  /-- periodically -/
  | «periodically»
  /-- throughout use -/
  | «throughoutUse»
  deriving DecidableEq, Repr

/-- What kind of confidentiality agreement the vendor requires before granting access. -/
inductive «ConfidentialityAgreement» where
  /-- none -/
  | «none»
  /-- one-way -/
  | «oneWay»
  /-- mutual -/
  | «mutual_»
  deriving DecidableEq, Repr

/-- A trial offer for one lab that spells out the price, access terms, software included and cost of moving to an annual license. -/
structure Answer where
  /-- The price of the trial in US dollars. -/
  «trialPrice» : Rat
  /-- The length of the trial in days. -/
  «trialLength» : Rat
  /-- The number of workstations covered by the trial. -/
  «workstationCount» : Rat
  /-- When the workstation needs a network connection to use the software. -/
  «networkAccess» : «NetworkAccess»
  /-- Whether the vendor accepts an institutional purchasing card for the trial. -/
  «purchaseCard» : Option (Bool)
  /-- Whether the lab can inspect the source code during the trial. -/
  «sourceAccess» : Bool
  /-- The number of instrument configurations the lab can access during the trial. -/
  «configurationCount» : Option (Rat)
  /-- What kind of confidentiality agreement the vendor requires before granting access. -/
  «confidentialityAgreement» : «ConfidentialityAgreement»
  /-- Whether the lab must sign a deemed-export attestation before receiving the software. -/
  «exportAttestation» : Option (Bool)
  /-- The price of a single-lab license in US dollars per year before any trial credit. -/
  «annualPrice» : Rat
  /-- The percentage of the trial fee credited toward a single-lab annual license. -/
  «trialCredit» : Rat
  /-- The number of days after the trial ends that the lab has to claim the credit. -/
  «creditWindow» : Option (Rat)
  deriving DecidableEq, Repr

/-- The part of the fee that comes back is worth something: at least half is credited,
and the time to claim it is not practically nil. -/
def creditHelps (a : Answer) : Bool :=
  (decide (a.trialCredit ≥ 50)) && (ifStated a.creditWindow (fun d => decide (d ≥ 5)))

/-- The machine is offline: software that must check in from time to time, or stay
connected, stops working on it. Connecting once at setup is tolerable. -/
def needsNetwork (a : Answer) : Bool :=
  (a.networkAccess == .periodically) || (a.networkAccess == .throughoutUse)

/-- In fewer than five days a lab can hardly install the software and connect an instrument. -/
def tooShort (a : Answer) : Bool :=
  decide (a.trialLength < 5)

/-- Well over a year is no longer a trial before an annual license. -/
def tooLong (a : Answer) : Bool :=
  decide (a.trialLength > 400)

/-- No whole workstation is covered, so there is nowhere to run it. -/
def noWorkstation (a : Answer) : Bool :=
  decide (a.workstationCount < 1)

/-- No instrument configuration is available, so there is nothing to control. -/
def noConfiguration (a : Answer) : Bool :=
  !(ifStated a.configurationCount (fun c => decide (c ≥ 1)))

/-- A fee as high as the annual price, or nearly so: they would simply buy the license,
whatever is credited. A free trial is never caught here, and tiny sums only
when the year costs no more than the trial. -/
def costsAsMuchAsYear (a : Answer) : Bool :=
  (decide (a.trialPrice > 0)) &&
  ((decide (a.trialPrice ≥ a.annualPrice)) ||
   ((decide (a.trialPrice > 100)) && (decide (a.trialPrice * 5 ≥ a.annualPrice * 4))))

/-- More than half of the annual price, with little of it coming back, makes trying first
senseless. Small sums are forgiven. -/
def dearAgainstYear (a : Answer) : Bool :=
  (decide (a.trialPrice > 500)) &&
  (decide (a.trialPrice * 2 > a.annualPrice)) &&
  (!(creditHelps a))

/-- A fee far beyond what a lab spends just to try software, unless the license costs
several times more and most of the fee is credited. -/
def dearInItself (a : Answer) : Bool :=
  (decide (a.trialPrice > 12000)) ||
  ((decide (a.trialPrice > 5000)) &&
   (!((decide (a.annualPrice ≥ a.trialPrice * 3)) && (creditHelps a))))

/-- An annual license that no single lab could pay, or one without a real price,
leaves no purchase to decide about. -/
def annualPriceUseless (a : Answer) : Bool :=
  (decide (a.annualPrice ≤ 0)) || (decide (a.annualPrice > 100000))

/-- Terms that make no sense: a negative fee, a credit outside 0 to 100 percent,
or a negative time to claim it. -/
def nonsenseTerms (a : Answer) : Bool :=
  (decide (a.trialPrice < 0)) ||
  (!(within 0 100 a.trialCredit)) ||
  (!(ifStated a.creditWindow (fun d => decide (d ≥ 0))))

/-- How many of the facts that can be missing are missing.
The credit window counts only if there is a credit to claim. -/
def missingCount (a : Answer) : Nat :=
  howMany [
    missing a.purchaseCard,
    missing a.configurationCount,
    missing a.exportAttestation,
    (missing a.creditWindow) && (decide (a.trialCredit > 0)) && (decide (a.trialPrice > 0))
  ]

/-- All of them are missing: the offer is too vague. -/
def tooVague (a : Answer) : Bool :=
  decide (missingCount a ≥ 4)

/-- A sizeable fee, in itself or next to the annual price, that mostly does not come back. -/
def feeHeavy (a : Answer) : Bool :=
  (decide (a.trialPrice > 1000)) &&
  ((decide (a.trialPrice * 4 > a.annualPrice)) || (decide (a.trialPrice > 3000))) &&
  (!(creditHelps a))

/-- A sizeable fee that is lost, for only about a week of use: not worth paying. -/
def dearForTheTime (a : Answer) : Bool :=
  (decide (a.trialLength < 10)) && (feeHeavy a)

/-- A mutual agreement together with another administrative hurdle.
How to pay does not matter when the trial is free. -/
def paperworkHeavy (a : Answer) : Bool :=
  (a.confidentialityAgreement == .mutual_) &&
  ((a.exportAttestation == some true) ||
   ((a.purchaseCard == some false) && (decide (a.trialPrice > 0))))

/-- The lab gets a single configuration, or can hardly tell what it gets. -/
def thinContent (a : Answer) : Bool :=
  (stated a.configurationCount (fun c => decide (c < 2))) ||
  (decide (missingCount a ≥ 3))

/-- Weaknesses that are each forgiven alone. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    (feeHeavy a, 2),
    (decide (a.trialLength < 14), 1),
    (thinContent a, 1),
    (paperworkHeavy a, 1),
    (a.networkAccess == .atSetupOnly, 1),
    (decide (a.annualPrice > 60000), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(needsNetwork a)) &&
  (!(tooShort a)) &&
  (!(tooLong a)) &&
  (!(noWorkstation a)) &&
  (!(noConfiguration a)) &&
  (!(costsAsMuchAsYear a)) &&
  (!(dearAgainstYear a)) &&
  (!(dearInItself a)) &&
  (!(dearForTheTime a)) &&
  (!(annualPriceUseless a)) &&
  (!(nonsenseTerms a)) &&
  (!(tooVague a)) &&
  (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «trialPrice» := (0 : Rat), «trialLength» := (180 : Rat), «workstationCount» := (4 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := none, «sourceAccess» := true, «configurationCount» := some ((10 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«mutual_», «exportAttestation» := some (true), «annualPrice» := (32000 : Rat), «trialCredit» := (0 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (1000 : Rat), «trialLength» := (60 : Rat), «workstationCount» := (2 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (false), «sourceAccess» := true, «configurationCount» := some ((5 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«mutual_», «exportAttestation» := some (true), «annualPrice» := (10000 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (0 : Rat), «trialLength» := (14 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := none, «sourceAccess» := false, «configurationCount» := some ((1 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (2400 : Rat), «trialCredit» := (0 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (950 : Rat), «trialLength» := (21 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((3 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«oneWay», «exportAttestation» := none, «annualPrice» := (9500 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((60 : Rat)) } : Answer),
   ({ «trialPrice» := (0 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (3 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := none, «sourceAccess» := true, «configurationCount» := some ((4 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«mutual_», «exportAttestation» := some (true), «annualPrice» := (9500 : Rat), «trialCredit» := (0 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (2400 : Rat), «trialLength» := (120 : Rat), «workstationCount» := (2 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (false), «sourceAccess» := false, «configurationCount» := some ((12 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«mutual_», «exportAttestation» := some (false), «annualPrice» := (8400 : Rat), «trialCredit» := (25 : Rat), «creditWindow» := some ((45 : Rat)) } : Answer),
   ({ «trialPrice» := (250 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := true, «configurationCount» := some ((1 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (4800 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((14 : Rat)) } : Answer),
   ({ «trialPrice» := (2000 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((3 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«oneWay», «exportAttestation» := some (false), «annualPrice» := (16000 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (99 : Rat), «trialLength» := (10 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((2 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (995 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((14 : Rat)) } : Answer),
   ({ «trialPrice» := (1250 : Rat), «trialLength» := (60 : Rat), «workstationCount» := (2 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (false), «sourceAccess» := true, «configurationCount» := some ((8 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«oneWay», «exportAttestation» := some (true), «annualPrice» := (12000 : Rat), «trialCredit» := (50 : Rat), «creditWindow» := some ((90 : Rat)) } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «trialPrice» := (250 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«periodically», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((4 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (3600 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((30 : Rat)) } : Answer),
   ({ «trialPrice» := (1000 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (0 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((2 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (10500 : Rat), «trialCredit» := (50 : Rat), «creditWindow» := some ((30 : Rat)) } : Answer),
   ({ «trialPrice» := (500 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«throughoutUse», «purchaseCard» := some (true), «sourceAccess» := true, «configurationCount» := some ((3 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«mutual_», «exportAttestation» := some (true), «annualPrice» := (6000 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((60 : Rat)) } : Answer),
   ({ «trialPrice» := (450 : Rat), «trialLength» := (21 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((0 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«oneWay», «exportAttestation» := some (false), «annualPrice» := (4200 : Rat), «trialCredit» := (50 : Rat), «creditWindow» := some ((30 : Rat)) } : Answer),
   ({ «trialPrice» := (800 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((0 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (9000 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((30 : Rat)) } : Answer),
   ({ «trialPrice» := (2000 : Rat), «trialLength» := (90 : Rat), «workstationCount» := (4 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (false), «sourceAccess» := true, «configurationCount» := some ((0 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«oneWay», «exportAttestation» := some (true), «annualPrice» := (15000 : Rat), «trialCredit» := (0 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (800 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := some (true), «sourceAccess» := true, «configurationCount» := some ((0 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«mutual_», «exportAttestation» := some (true), «annualPrice» := (7500 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((60 : Rat)) } : Answer),
   ({ «trialPrice» := (1800 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«periodically», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((4 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (14000 : Rat), «trialCredit» := (50 : Rat), «creditWindow» := some ((30 : Rat)) } : Answer),
   ({ «trialPrice» := (0 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (2 : Rat), «networkAccess» := «NetworkAccess».«never», «purchaseCard» := none, «sourceAccess» := false, «configurationCount» := some ((0 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«none», «exportAttestation» := some (false), «annualPrice» := (5400 : Rat), «trialCredit» := (0 : Rat), «creditWindow» := none } : Answer),
   ({ «trialPrice» := (1200 : Rat), «trialLength» := (30 : Rat), «workstationCount» := (1 : Rat), «networkAccess» := «NetworkAccess».«throughoutUse», «purchaseCard» := some (true), «sourceAccess» := false, «configurationCount» := some ((3 : Rat)), «confidentialityAgreement» := «ConfidentialityAgreement».«oneWay», «exportAttestation» := some (false), «annualPrice» := (11000 : Rat), «trialCredit» := (100 : Rat), «creditWindow» := some ((30 : Rat)) } : Answer)]

/-- What would it cost our lab to try out real-time instrument control software on an offline workstation before buying an annual license? -/
def tried : Organum.Spec.Tried :=
  ⟨"What would it cost our lab to try out real-time instrument control software on an offline workstation before buying an annual license?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R19.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Alone.R19

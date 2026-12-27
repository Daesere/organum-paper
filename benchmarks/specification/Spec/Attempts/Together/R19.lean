import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R19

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

/-- Rule 1: expects a network connection never or at setup only. -/
def offlineUse (a : Answer) : Bool :=
  a.networkAccess == NetworkAccess.never || a.networkAccess == NetworkAccess.atSetupOnly

/-- Rule 2: expects at least one workstation to be covered. -/
def workstationCovered (a : Answer) : Bool :=
  decide (1 ≤ a.workstationCount)

/-- Rule 3: expects a trial of at least 7 days. -/
def enoughTime (a : Answer) : Bool :=
  decide (7 ≤ a.trialLength)

/-- Rule 4: expects at least one instrument configuration, if the number is stated. -/
def instrumentControllable (a : Answer) : Bool :=
  missingOr a.configurationCount (fun c => decide (1 ≤ c))

/-- Rule 5: expects a trial price from 0 to 10000. -/
def trialFeeSuitable (a : Answer) : Bool :=
  within 0 10000 a.trialPrice

/-- Rule 6: expects an annual price from 0 to 100000. -/
def annualPriceWithinReach (a : Answer) : Bool :=
  within 0 100000 a.annualPrice

/-- Rule 7: expects a free trial, or a trial price of at most 0.8 of the annual price. -/
def cheaperThanYear (a : Answer) : Bool :=
  decide (a.trialPrice = 0) || decide (a.trialPrice ≤ (4/5 : Rat) * a.annualPrice)

/-- Used by rules 8 and 9: expects a credit of at least 50 percent, and a claim deadline
that is missing or falls at least 21 days after the start of the trial. -/
def creditRecoverable (a : Answer) : Bool :=
  decide (50 ≤ a.trialCredit) &&
  missingOr a.creditWindow (fun w => decide (21 ≤ a.trialLength + w))

/-- When rule 8 applies: the fee is above 500 and above half the annual price. -/
def feeIsHeavy (a : Answer) : Bool :=
  decide (500 < a.trialPrice) && decide ((1/2 : Rat) * a.annualPrice < a.trialPrice)

/-- Rule 8: expects a heavy fee to be recoverable through the credit. -/
def heavyFeeComesBack (a : Answer) : Bool :=
  (!(feeIsHeavy a)) || creditRecoverable a

/-- When rule 9 applies: under 14 days, with a fee above 500 and above a quarter
of the annual price. -/
def shortAndSteep (a : Answer) : Bool :=
  decide (a.trialLength < 14) && decide (500 < a.trialPrice) &&
  decide ((1/4 : Rat) * a.annualPrice < a.trialPrice)

/-- Rule 9: expects a short and steeply priced trial to be recoverable through the credit. -/
def shortTrialFairlyPriced (a : Answer) : Bool :=
  (!(shortAndSteep a)) || creditRecoverable a

/-- Rule 10: expects at least 14 days, or a trial price of at most 2500. -/
def noLargeFeeForBriefLook (a : Answer) : Bool :=
  decide (14 ≤ a.trialLength) || decide (a.trialPrice ≤ 2500)

/-- Accepts an answer exactly when all ten rules are met. -/
def accepts (a : Answer) : Bool :=
  offlineUse a &&
  workstationCovered a &&
  enoughTime a &&
  instrumentControllable a &&
  trialFeeSuitable a &&
  annualPriceWithinReach a &&
  cheaperThanYear a &&
  heavyFeeComesBack a &&
  shortTrialFairlyPriced a &&
  noLargeFeeForBriefLook a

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
  ⟨"What would it cost our lab to try out real-time instrument control software on an offline workstation before buying an annual license?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R19.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R19

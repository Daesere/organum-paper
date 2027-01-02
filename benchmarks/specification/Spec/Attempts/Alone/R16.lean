import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R16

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


/-- Who coordinates the handover. -/
inductive «HandoverLead» where
  /-- Sending provider -/
  | «sendingProvider»
  /-- Receiving provider -/
  | «receivingProvider»
  /-- Joint team -/
  | «jointTeam»
  /-- Independent coordinator -/
  | «independentCoordinator»
  deriving DecidableEq, Repr

/-- How staff record the person's response to the proposed transfer. -/
inductive «ConsentRecord» where
  /-- Signed form -/
  | «signedForm»
  /-- Staff note -/
  | «staffNote»
  /-- Audio or video recording -/
  | «audioOrVideoRecording»
  /-- Choice of formats -/
  | «choiceOfFormats»
  /-- No record -/
  | «noRecord»
  deriving DecidableEq, Repr

/-- What staff collect as confirmation that the receiving provider will take responsibility. -/
inductive «TakeoverConfirmation» where
  /-- Verbal agreement -/
  | «verbalAgreement»
  /-- Written acceptance -/
  | «writtenAcceptance»
  /-- Signed handover agreement -/
  | «signedHandoverAgreement»
  /-- Several accepted formats -/
  | «severalAcceptedFormats»
  /-- No confirmation -/
  | «noConfirmation»
  deriving DecidableEq, Repr

/-- Who is assigned to provide support if the transfer falls through. -/
inductive «BackupProvider» where
  /-- Sending provider -/
  | «sendingProvider»
  /-- Alternative provider -/
  | «alternativeProvider»
  /-- Emergency service -/
  | «emergencyService»
  /-- Named case by case -/
  | «namedCaseByCase»
  /-- No one assigned -/
  | «noOneAssigned»
  deriving DecidableEq, Repr

/-- Who reviews the sending provider's request to close the case. -/
inductive «ClosureReviewer» where
  /-- Case worker -/
  | «caseWorker»
  /-- Sending provider's supervisor -/
  | «sendingProviderSSupervisor»
  /-- Receiving provider -/
  | «receivingProvider»
  /-- Independent reviewer -/
  | «independentReviewer»
  /-- Joint panel -/
  | «jointPanel»
  /-- No reviewer -/
  | «noReviewer»
  deriving DecidableEq, Repr

/-- A handover checklist that specifies what staff record, who reviews the transfer and what happens if the receiving provider cannot take over. -/
structure Answer where
  /-- Who coordinates the handover. -/
  «handoverLead» : «HandoverLead»
  /-- Whether staff record how the person prefers to be contacted. -/
  «personContact» : Bool
  /-- Whether staff record which needs require immediate attention. -/
  «urgentNeeds» : Bool
  /-- Whether staff record what help the person needs to understand and take part in the handover. -/
  «communicationSupport» : Bool
  /-- How staff record the person's response to the proposed transfer. -/
  «consentRecord» : «ConsentRecord»
  /-- Whether the checklist calls for a separate safeguarding review when a child is involved. -/
  «childReview» : Bool
  /-- Whether staff ask about risks of violence or abuse linked to the person's gender. -/
  «genderRisks» : Bool
  /-- Whether staff list which records will be shared with the receiving provider. -/
  «informationSharing» : Bool
  /-- Whether staff record promised funding separately from money already available to pay for services. -/
  «fundingRecord» : Bool
  /-- What staff collect as confirmation that the receiving provider will take responsibility. -/
  «takeoverConfirmation» : «TakeoverConfirmation»
  /-- Whether staff record the planned start date for each continuing service. -/
  «serviceStart» : Bool
  /-- Who is assigned to provide support if the transfer falls through. -/
  «backupProvider» : «BackupProvider»
  /-- Who reviews the sending provider's request to close the case. -/
  «closureReviewer» : «ClosureReviewer»
  /-- Number of days after the transfer scheduled for the first follow-up with the person. -/
  «followUpInterval» : Option (Rat)
  /-- Whether the checklist lists circumstances that trigger reopening a closed case. -/
  «reopening» : Bool
  deriving DecidableEq, Repr

/-- Needs that cannot wait (medication, safety, housing) would be missed on day one. -/
def urgentNeedsLeftOut (a : Answer) : Bool :=
  !a.urgentNeeds

/-- The request is about people who need extra support; without this they cannot understand or take part. -/
def supportToTakePartLeftOut (a : Answer) : Bool :=
  !a.communicationSupport

/-- The person is moved without any trace of whether they agreed. -/
def noTraceOfConsent (a : Answer) : Bool :=
  a.consentRecord == .noRecord

/-- Knowing which records pass to the new provider is the core of a handover. -/
def recordsLeftOut (a : Answer) : Bool :=
  !a.informationSharing

/-- Nobody knows whether the new provider has really taken over. -/
def takeoverNotConfirmed (a : Answer) : Bool :=
  a.takeoverConfirmation == .noConfirmation

/-- Without start dates, gaps between the old and the new services stay hidden. -/
def startDatesLeftOut (a : Answer) : Bool :=
  !a.serviceStart

/-- The promised fallback is empty: nobody supports the person if the transfer fails. -/
def nobodyStepsIn (a : Answer) : Bool :=
  a.backupProvider == .noOneAssigned

/-- A first check at or before the move checks nothing; one after about a quarter of a year
comes when a failed transfer has already done its harm. A missing number can be filled in. -/
def followUpPointless (a : Answer) : Bool :=
  !(ifStated a.followUpInterval (fun d => (decide (d > 0)) && (decide (d ≤ 75))))

/-- The case can be closed on a spoken promise that nobody looks at. -/
def closedOnUncheckedWord (a : Answer) : Bool :=
  (a.takeoverConfirmation == .verbalAgreement) && (a.closureReviewer == .noReviewer)

/-- How many of the smaller items the checklist leaves out. -/
def smallerItemsLeftOut (a : Answer) : Nat :=
  howMany [
    !a.personContact,
    !a.childReview,
    !a.genderRisks,
    !a.fundingRecord,
    !a.reopening
  ]

/-- Nearly all the smaller items are absent, so the checklist is too thin to work from. -/
def tooThin (a : Answer) : Bool :=
  decide (smallerItemsLeftOut a ≥ 4)

/-- The first follow-up is late, or no time is given for it. -/
def followUpLateOrUnstated (a : Answer) : Bool :=
  !(stated a.followUpInterval (fun d => decide (d ≤ 45)))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def weaknesses (a : Answer) : Nat :=
  weight [
    -- a spoken agreement leaves no proof
    (a.takeoverConfirmation == .verbalAgreement, 2),
    -- nobody checks the closing of the case
    (a.closureReviewer == .noReviewer, 2),
    -- emergency services do not give ongoing support
    (a.backupProvider == .emergencyService, 2),
    -- a failed transfer is noticed late
    (followUpLateOrUnstated a, 2),
    -- several smaller items are absent
    (decide (smallerItemsLeftOut a ≥ 3), 1),
    -- a recording as the only format is intrusive and awkward to store
    (a.consentRecord == .audioOrVideoRecording, 1)
  ]

def accepts (a : Answer) : Bool :=
  (!(urgentNeedsLeftOut a))
  && (!(supportToTakePartLeftOut a))
  && (!(noTraceOfConsent a))
  && (!(recordsLeftOut a))
  && (!(takeoverNotConfirmed a))
  && (!(startDatesLeftOut a))
  && (!(nobodyStepsIn a))
  && (!(followUpPointless a))
  && (!(closedOnUncheckedWord a))
  && (!(tooThin a))
  && (decide (weaknesses a < 4))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «handoverLead» := «HandoverLead».«sendingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«choiceOfFormats», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«independentReviewer», «followUpInterval» := some ((30 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«receivingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«signedForm», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«jointPanel», «followUpInterval» := some ((1 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«independentCoordinator», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«severalAcceptedFormats», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«receivingProvider», «followUpInterval» := some ((5 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«jointTeam», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«jointPanel», «followUpInterval» := some ((7 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«independentCoordinator», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«independentReviewer», «followUpInterval» := some ((14 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«jointTeam», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«choiceOfFormats», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«severalAcceptedFormats», «serviceStart» := true, «backupProvider» := «BackupProvider».«namedCaseByCase», «closureReviewer» := «ClosureReviewer».«sendingProviderSSupervisor», «followUpInterval» := some ((0 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«sendingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«signedForm», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«sendingProviderSSupervisor», «followUpInterval» := some ((7 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«receivingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«receivingProvider», «followUpInterval» := some ((14 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«jointTeam», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«choiceOfFormats», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«severalAcceptedFormats», «serviceStart» := true, «backupProvider» := «BackupProvider».«namedCaseByCase», «closureReviewer» := «ClosureReviewer».«jointPanel», «followUpInterval» := some ((3 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«sendingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«choiceOfFormats», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«severalAcceptedFormats», «serviceStart» := true, «backupProvider» := «BackupProvider».«namedCaseByCase», «closureReviewer» := «ClosureReviewer».«receivingProvider», «followUpInterval» := some ((1 : Rat)), «reopening» := true } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «handoverLead» := «HandoverLead».«sendingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«audioOrVideoRecording», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«noOneAssigned», «closureReviewer» := «ClosureReviewer».«sendingProviderSSupervisor», «followUpInterval» := some ((14 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«jointTeam», «personContact» := true, «urgentNeeds» := false, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«signedForm», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«jointPanel», «followUpInterval» := some ((7 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«jointTeam», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«noReviewer», «followUpInterval» := some ((7 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«sendingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«noRecord», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«sendingProviderSSupervisor», «followUpInterval» := some ((1 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«receivingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«choiceOfFormats», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«noReviewer», «followUpInterval» := some ((3 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«sendingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«choiceOfFormats», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«noOneAssigned», «closureReviewer» := «ClosureReviewer».«sendingProviderSSupervisor», «followUpInterval» := some ((3 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«independentCoordinator», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«noRecord», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«signedHandoverAgreement», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«independentReviewer», «followUpInterval» := some ((5 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«receivingProvider», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«verbalAgreement», «serviceStart» := false, «backupProvider» := «BackupProvider».«emergencyService», «closureReviewer» := «ClosureReviewer».«receivingProvider», «followUpInterval» := some ((14 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«jointTeam», «personContact» := true, «urgentNeeds» := true, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«staffNote», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«noConfirmation», «serviceStart» := true, «backupProvider» := «BackupProvider».«alternativeProvider», «closureReviewer» := «ClosureReviewer».«jointPanel», «followUpInterval» := some ((7 : Rat)), «reopening» := true } : Answer),
   ({ «handoverLead» := «HandoverLead».«independentCoordinator», «personContact» := true, «urgentNeeds» := false, «communicationSupport» := true, «consentRecord» := «ConsentRecord».«signedForm», «childReview» := true, «genderRisks» := true, «informationSharing» := true, «fundingRecord» := true, «takeoverConfirmation» := «TakeoverConfirmation».«writtenAcceptance», «serviceStart» := true, «backupProvider» := «BackupProvider».«sendingProvider», «closureReviewer» := «ClosureReviewer».«independentReviewer», «followUpInterval» := some ((7 : Rat)), «reopening» := true } : Answer)]

/-- Can you design a handover checklist for social services to use when someone who needs extra support moves from one provider to another? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can you design a handover checklist for social services to use when someone who needs extra support moves from one provider to another?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R16.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Alone.R16

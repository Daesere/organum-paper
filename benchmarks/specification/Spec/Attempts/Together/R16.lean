import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R16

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

/-- Rule 1: expects a real confirmation of takeover; `noConfirmation` is refused. -/
def takeoverConfirmedOk (a : Answer) : Bool :=
  a.takeoverConfirmation == TakeoverConfirmation.verbalAgreement
    || a.takeoverConfirmation == TakeoverConfirmation.writtenAcceptance
    || a.takeoverConfirmation == TakeoverConfirmation.signedHandoverAgreement
    || a.takeoverConfirmation == TakeoverConfirmation.severalAcceptedFormats

/-- Rule 2: expects a real backup; `noOneAssigned` and `emergencyService` are refused. -/
def backupOk (a : Answer) : Bool :=
  a.backupProvider == BackupProvider.sendingProvider
    || a.backupProvider == BackupProvider.alternativeProvider
    || a.backupProvider == BackupProvider.namedCaseByCase

/-- Rule 3: expects urgent needs to be recorded. -/
def urgentNeedsOk (a : Answer) : Bool :=
  a.urgentNeeds == true

/-- Rule 4: expects the person's response to be recorded; `noRecord` is refused. -/
def consentRecordOk (a : Answer) : Bool :=
  a.consentRecord == ConsentRecord.signedForm
    || a.consentRecord == ConsentRecord.staffNote
    || a.consentRecord == ConsentRecord.audioOrVideoRecording
    || a.consentRecord == ConsentRecord.choiceOfFormats

/-- Rule 5: expects the shared records to be listed. -/
def informationSharingOk (a : Answer) : Bool :=
  a.informationSharing == true

/-- Rule 6: expects service start dates to be recorded. -/
def serviceStartOk (a : Answer) : Bool :=
  a.serviceStart == true

/-- Rule 7: expects communication support to be recorded, whatever the consent record is. -/
def communicationSupportOk (a : Answer) : Bool :=
  a.communicationSupport == true

/-- Rule 8: expects a first follow-up that is given, from 0 to 45 days, both ends allowed. -/
def followUpOk (a : Answer) : Bool :=
  knownAnd a.followUpInterval (fun d => within 0 45 d)

/-- Rule 9: expects someone to review case closure; `noReviewer` is refused. -/
def closureReviewedOk (a : Answer) : Bool :=
  a.closureReviewer == ClosureReviewer.caseWorker
    || a.closureReviewer == ClosureReviewer.sendingProviderSSupervisor
    || a.closureReviewer == ClosureReviewer.receivingProvider
    || a.closureReviewer == ClosureReviewer.independentReviewer
    || a.closureReviewer == ClosureReviewer.jointPanel

/-- Rule 10: expects a child safeguarding review or a question about gender-linked risks. -/
def safeguardingPromptOk (a : Answer) : Bool :=
  a.childReview || a.genderRisks

/-- Rule 11: refuses only a verbal agreement together with the case worker as closure reviewer. -/
def notOneWorkersWordOk (a : Answer) : Bool :=
  !(a.takeoverConfirmation == TakeoverConfirmation.verbalAgreement
    && a.closureReviewer == ClosureReviewer.caseWorker)

/-- Rule 12: expects a recorded contact preference or a question about gender-linked risks. -/
def safeContactPromptOk (a : Answer) : Bool :=
  a.personContact || a.genderRisks

/-- Accepts an answer exactly when it meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  takeoverConfirmedOk a
    && backupOk a
    && urgentNeedsOk a
    && consentRecordOk a
    && informationSharingOk a
    && serviceStartOk a
    && communicationSupportOk a
    && followUpOk a
    && closureReviewedOk a
    && safeguardingPromptOk a
    && notOneWorkersWordOk a
    && safeContactPromptOk a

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
  ⟨"Can you design a handover checklist for social services to use when someone who needs extra support moves from one provider to another?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R16.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 0 := by decide +kernel

end Organum.Spec.Attempts.Together.R16

import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7252708843_intake : Intake :=
  { source := "sha256:c72e35f8f99e428b1c7cf5dfed9cac0a5d281854c36a2e261e79e5f0129364f2", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+484ac0640dc7", submitter := "organum-reader" }

/-- an Indonesian statute (Undang-Undang), identified by its number and its year. -/
structure IndonesianStatute where
  /-- the statute's number -/
  number : Nat
  /-- the statute's year -/
  year : Nat
  deriving DecidableEq

/-- an Indonesian public body acting in the financial sector, as named in a source. -/
inductive IndonesianFinancialBody
  /-- Otoritas Jasa Keuangan (OJK), the Financial Services Authority -/
  | ojk
  /-- Bank Indonesia, the central bank -/
  | bankIndonesia
  deriving DecidableEq

/-- the legal status a source assigns to a public institution. -/
inductive InstitutionStatus
  /-- an independent state agency (lembaga negara independen) -/
  | independentStateAgency
  deriving DecidableEq

/-- the part of the financial services sector a power covers, as a source gives it. -/
inductive FinancialSectorScope
  /-- the whole financial services sector: financial services institutions and actors
      generally, not limited to one named sub-sector -/
  | wholeFinancialServicesSector
  /-- banking only -/
  | banking
  deriving DecidableEq

/-- a power or function of a financial regulator, as named in a statute or in legal writing. -/
inductive FinancialRegulatorPower
  /-- regulation (pengaturan) -/
  | regulation
  /-- supervision (pengawasan), without further qualification -/
  | supervision
  /-- microprudential supervision of individual institutions -/
  | microprudentialSupervision
  /-- examination (pemeriksaan) -/
  | examination
  /-- investigation of criminal acts (penyidikan) -/
  | investigation
  /-- consumer protection (perlindungan konsumen) -/
  | consumerProtection
  /-- other actions (tindakan lain) -/
  | otherActions
  /-- setting operational supervision policy -/
  | setOperationalSupervisionPolicy
  /-- overseeing supervision carried out by executive heads -/
  | overseeExecutiveHeads
  /-- giving written orders -/
  | writtenOrders
  /-- appointing a statutory manager -/
  | appointStatutoryManager
  /-- setting the use of a statutory manager -/
  | setStatutoryManagerUse
  /-- imposing administrative sanctions -/
  | administrativeSanctions
  /-- granting and/or revoking permits, registrations, approvals and similar decisions -/
  | grantOrRevokePermits
  deriving DecidableEq

/-- a power assigned to an institution, with the sector scope the source gives
    (`none` when the source gives none). -/
structure PowerAssignment where
  /-- the power -/
  power : FinancialRegulatorPower
  /-- the sector scope the source gives -/
  scope : Option FinancialSectorScope
  deriving DecidableEq

/-- where a legal statement comes from. -/
inductive LegalProvenance
  /-- the paper reproduces the text of an article of a statute -/
  | statuteTextReproduced (statute : IndonesianStatute) (article : Nat)
  /-- the paper's own description of the law, naming the listed statutes as basis
      (empty when the passage names none) -/
  | paperReading (basis : List IndonesianStatute)
  /-- the view of an author the paper cites by name -/
  | citedAuthorView (author : String)
  deriving DecidableEq

/-- what a source says about an institution's legal construction: its status, whether
    its functions are exercised in an integrated way, the powers the source names,
    and the statute the source says established it. -/
structure InstitutionalMandate where
  /-- the institution -/
  institution : IndonesianFinancialBody
  /-- the legal status the source gives (`none` if it gives none) -/
  status : Option InstitutionStatus
  /-- whether the source says the functions are exercised in an integrated way -/
  integrated : Option Bool
  /-- the powers the source names (empty if it names none) -/
  powers : List PowerAssignment
  /-- the statutes the source says established the institution -/
  establishedBy : List IndonesianStatute
  /-- where the statement comes from -/
  provenance : LegalProvenance

/-- whether a mandate names a given power, in any scope. -/
def InstitutionalMandate.holdsPower (m : InstitutionalMandate) (p : FinancialRegulatorPower) : Bool :=
  m.powers.any (fun a => decide (a.power = p))

/-- whether a mandate names a given power over the whole financial services sector
    (cross-sector). -/
def InstitutionalMandate.holdsPowerAcrossSector (m : InstitutionalMandate)
    (p : FinancialRegulatorPower) : Bool :=
  m.powers.any (fun a => decide (a.power = p) && decide (a.scope = some .wholeFinancialServicesSector))

/-- whether an institution held a given power in a given role, as a source states it. -/
structure PowerHolding where
  /-- the institution -/
  institution : IndonesianFinancialBody
  /-- the role in which the institution is considered -/
  role : String
  /-- the power -/
  power : FinancialRegulatorPower
  /-- whether it held the power -/
  held : Bool
  /-- where the statement comes from -/
  provenance : LegalProvenance

/-- the paper's test of a new power: the mandate names the power and the prior holder
    of the supervisory role did not hold it. -/
def InstitutionalMandate.newRelativeTo (m : InstitutionalMandate) (prior : PowerHolding) : Bool :=
  m.holdsPower prior.power && !prior.held

/-- the domain of offences an investigative authority is directed at. -/
inductive OffenceDomain
  /-- criminal acts in the financial services sector (tindak pidana di sektor jasa keuangan) -/
  | criminalActsInFinancialServicesSector
  deriving DecidableEq

/-- a power within an investigative authority. -/
inductive InvestigativePower
  /-- receiving reports, notifications or complaints of a crime -/
  | receiveReports
  /-- verifying the truth of reports or information -/
  | verifyReports
  /-- inquiring into persons suspected of involvement -/
  | inquireIntoSuspects
  /-- summoning and examining suspects and witnesses, requesting evidence -/
  | summonAndQuestion
  /-- examining books, records and documents -/
  | examineRecords
  /-- searching places -/
  | search
  /-- seizing evidence -/
  | seize
  /-- requesting data from telecommunication providers -/
  | requestTelecomData
  /-- requesting an official to prevent a suspect from leaving -/
  | requestTravelPrevention
  /-- requesting assistance of other law enforcement officers -/
  | requestLawEnforcementAssistance
  /-- requesting information from banks on a suspect's finances -/
  | requestBankInformation
  /-- blocking accounts -/
  | blockAccounts
  /-- requesting expert assistance -/
  | requestExpertAssistance
  /-- declaring the start and end of an investigation -/
  | declareStartAndEnd
  /-- finding suspects -/
  | discoverSuspects
  /-- arresting suspects -/
  | arrest
  /-- detaining suspects -/
  | detain
  deriving DecidableEq

/-- what a source says an investigative authority comprises. -/
structure InvestigativeMandate where
  /-- the institution holding it (`none` when the source speaks of investigative authority in general) -/
  institution : Option IndonesianFinancialBody
  /-- the offence domain it is directed at (`none` if not given) -/
  object : Option OffenceDomain
  /-- the powers the source lists -/
  powers : List InvestigativePower
  /-- whether the source calls these powers coercive (`none` if it does not say) -/
  characterisedAsCoercive : Option Bool
  /-- where the statement comes from -/
  provenance : LegalProvenance

/-- whether a source says an institution's staff have civil-servant (PNS) status. -/
structure CivilServiceStatus where
  /-- the institution -/
  institution : IndonesianFinancialBody
  /-- whether it has civil-servant status (`none` if not said) -/
  civilServant : Option Bool
  /-- where the statement comes from -/
  provenance : LegalProvenance

/-- OJK as an independent state agency established by Law 21/2011, exercising regulation,
    supervision, examination and investigation in an integrated way across the whole
    financial services sector (paper's reading of the law). -/
def R6bc0b27c4c4103c5 : Record InstitutionalMandate :=
  { value := { institution := .ojk, status := some .independentStateAgency, integrated := some true,
               powers := [⟨.regulation, some .wholeFinancialServicesSector⟩,
                          ⟨.supervision, some .wholeFinancialServicesSector⟩,
                          ⟨.examination, some .wholeFinancialServicesSector⟩,
                          ⟨.investigation, some .wholeFinancialServicesSector⟩],
               establishedBy := [⟨21, 2011⟩], provenance := .paperReading [⟨21, 2011⟩] },
    intake := W7252708843_intake }

/-- OJK constructed as an independent state agency, established by Law 21/2011 and
    strengthened by Law 4/2023 (paper's reading of the law). -/
def Red98e9e4c6e2234f : Record InstitutionalMandate :=
  { value := { institution := .ojk, status := some .independentStateAgency, integrated := none,
               powers := [], establishedBy := [⟨21, 2011⟩],
               provenance := .paperReading [⟨21, 2011⟩, ⟨4, 2023⟩] },
    intake := W7252708843_intake }

/-- OJK carries out regulation, microprudential supervision, investigation and consumer
    protection (paper's theoretical account; no statute named in the passage). -/
def R5c0226d04b352407 : Record InstitutionalMandate :=
  { value := { institution := .ojk, status := none, integrated := none,
               powers := [⟨.regulation, none⟩, ⟨.microprudentialSupervision, none⟩,
                          ⟨.investigation, none⟩, ⟨.consumerProtection, none⟩],
               establishedBy := [], provenance := .paperReading [] },
    intake := W7252708843_intake }

/-- microprudential supervision of individual banks and legal protection of consumers are
    under OJK's authority under Law 21/2011 jo. Law 4/2023 (paper's reading of the law). -/
def R50b2fe1e4744b8ee : Record InstitutionalMandate :=
  { value := { institution := .ojk, status := none, integrated := none,
               powers := [⟨.microprudentialSupervision, some .banking⟩, ⟨.consumerProtection, none⟩],
               establishedBy := [], provenance := .paperReading [⟨21, 2011⟩, ⟨4, 2023⟩] },
    intake := W7252708843_intake }

/-- OJK's authorities under Article 9 of Law 21/2011, as the paper reproduces them;
    item (c) is exercised over financial services institutions, actors and supporters
    generally. -/
def Re536f3f4a2f4b0a2 : Record InstitutionalMandate :=
  { value := { institution := .ojk, status := none, integrated := none,
               powers := [⟨.setOperationalSupervisionPolicy, none⟩,
                          ⟨.overseeExecutiveHeads, none⟩,
                          ⟨.supervision, some .wholeFinancialServicesSector⟩,
                          ⟨.examination, some .wholeFinancialServicesSector⟩,
                          ⟨.investigation, some .wholeFinancialServicesSector⟩,
                          ⟨.consumerProtection, some .wholeFinancialServicesSector⟩,
                          ⟨.otherActions, some .wholeFinancialServicesSector⟩,
                          ⟨.writtenOrders, none⟩,
                          ⟨.appointStatutoryManager, none⟩,
                          ⟨.setStatutoryManagerUse, none⟩,
                          ⟨.administrativeSanctions, none⟩,
                          ⟨.grantOrRevokePermits, none⟩],
               establishedBy := [], provenance := .statuteTextReproduced ⟨21, 2011⟩ 9 },
    intake := W7252708843_intake }

/-- Bank Indonesia, as bank supervisor before the OJK Law, did not hold investigative
    authority (it could only conduct inquiries on suspecting a crime). -/
def R32fc86f4a512046c : Record PowerHolding :=
  { value := { institution := .bankIndonesia, role := "bank supervisor before the OJK Law",
               power := .investigation, held := false, provenance := .paperReading [] },
    intake := W7252708843_intake }

/-- the powers comprised in OJK's investigative authority, directed at criminal acts in
    the financial services sector, as the paper lists them. -/
def Ra58429e8e435e77f : Record InvestigativeMandate :=
  { value := { institution := some .ojk, object := some .criminalActsInFinancialServicesSector,
               powers := [.receiveReports, .verifyReports, .inquireIntoSuspects, .summonAndQuestion,
                          .examineRecords, .search, .seize, .requestTelecomData,
                          .requestTravelPrevention, .requestLawEnforcementAssistance,
                          .requestBankInformation, .blockAccounts, .requestExpertAssistance,
                          .declareStartAndEnd],
               characterisedAsCoercive := none, provenance := .paperReading [] },
    intake := W7252708843_intake }

/-- OJK does not have civil-servant (PNS) status (paper's reading). -/
def Rc979ff6cdc01cf32 : Record CivilServiceStatus :=
  { value := { institution := .ojk, civilServant := some false, provenance := .paperReading [] },
    intake := W7252708843_intake }

/-- per Sundari Ary, investigative authority fundamentally comprises coercive acts:
    search, seizure of evidentiary documents, and finding, arrest and detention of suspects. -/
def Rcb8e71b76e275c0c : Record InvestigativeMandate :=
  { value := { institution := none, object := none,
               powers := [.search, .seize, .discoverSuspects, .arrest, .detain],
               characterisedAsCoercive := some true, provenance := .citedAuthorView "Sundari Ary" },
    intake := W7252708843_intake }

/-- Claim 1: The research results show that OJK is constructed as an independent state agency that integrates microprudential supervision and cross-sector consumer protection functions.
    Stated over the records: OJK is an independent state agency (two passages), its
    functions are exercised in an integrated way, microprudential supervision is among its
    functions (two passages), and Article 9 of Law 21/2011 gives it consumer protection over
    the whole financial services sector. -/
theorem W7252708843_claim_1 :
    R6bc0b27c4c4103c5.value.institution = .ojk ∧
    R6bc0b27c4c4103c5.value.status = some .independentStateAgency ∧
    Red98e9e4c6e2234f.value.status = some .independentStateAgency ∧
    R6bc0b27c4c4103c5.value.integrated = some true ∧
    R5c0226d04b352407.value.holdsPower .microprudentialSupervision = true ∧
    R50b2fe1e4744b8ee.value.holdsPower .microprudentialSupervision = true ∧
    Re536f3f4a2f4b0a2.value.institution = .ojk ∧
    Re536f3f4a2f4b0a2.value.holdsPowerAcrossSector .consumerProtection = true := by
  decide

/-- Claim 2: In addition to broad administrative authority, the OJK Law provides new law enforcement instruments in the form of investigative authority for criminal acts in the financial services sector.
    "new" uses the paper's own test: the OJK Law gives the power and Bank Indonesia, the
    prior bank supervisor, did not hold it.
    not stated: broad: the paper gives no test of how wide an administrative authority must be to count as broad. -/
theorem W7252708843_claim_2 :
    Re536f3f4a2f4b0a2.value.institution = .ojk ∧
    Re536f3f4a2f4b0a2.value.provenance = .statuteTextReproduced ⟨21, 2011⟩ 9 ∧
    Re536f3f4a2f4b0a2.value.holdsPower .administrativeSanctions = true ∧
    Re536f3f4a2f4b0a2.value.holdsPower .grantOrRevokePermits = true ∧
    R32fc86f4a512046c.value.power = .investigation ∧
    Re536f3f4a2f4b0a2.value.newRelativeTo R32fc86f4a512046c.value = true ∧
    Ra58429e8e435e77f.value.institution = some .ojk ∧
    Ra58429e8e435e77f.value.object = some .criminalActsInFinancialServicesSector := by
  decide

end Organum

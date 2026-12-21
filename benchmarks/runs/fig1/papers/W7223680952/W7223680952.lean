import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7223680952_intake : Intake :=
  { source := "sha256:18048b5e50e855b658165ae8a03c1a98c7c22d88615a29dc4f77c0b8ab0cbfd8", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+e1eb80d5582b", submitter := "organum-reader" }

/-!
All three claims of this paper get a theorem. Each proves only the part the paper's
records support. The words with no test in the paper are marked `not stated` in each
theorem's docstring.
-/

/-- A role a user holds in an online reservation information system:
    - the customer who books,
    - the administrator who runs the catalogue and checks payments,
    - the manager who reads reports.

    The library has no word for the roles of software users. The closest library words
    (such as `LearnerGender`) classify the people studied, not the users of a system. -/
inductive ReservationSystemRole where
  /-- a customer or prospective customer who books. -/
  | customer
  /-- an administrator of the system. -/
  | administrator
  /-- a manager or company head who reads reports. -/
  | manager
  deriving DecidableEq, Repr

/-- A function of an online reservation information system that sells offerings (tour
    packages, tickets, rooms and the like). The library has no word for software
    functions. This list is general enough for other booking or ordering systems. -/
inductive ReservationSystemFunction where
  /-- logging in with an account. -/
  | userAuthentication
  /-- a new customer registering an account. -/
  | customerRegistration
  /-- managing the stored data of users. -/
  | userDataManagement
  /-- adding, changing and deleting the offerings sold (catalogue management). -/
  | offeringManagement
  /-- viewing the details of the offerings. -/
  | offeringBrowsing
  /-- booking an offering. -/
  | reservation
  /-- confirming a payment, for example by uploading a transfer receipt. -/
  | paymentConfirmation
  /-- viewing past transactions. -/
  | transactionHistory
  /-- viewing the status of one's orders and payments. -/
  | orderStatusView
  /-- producing reports of transactions. -/
  | transactionReport
  deriving DecidableEq, Repr

/-- The verdict a paper prints for one functional test case. `conformsValid` is the
    verdict printed as conforming and valid: the observed output matched the expected
    one. `other` keeps any other printed verdict word for word. Unlike
    `RankTestSignificant`, this is a pass mark for software, not a statistical test. -/
inductive PrintedTestVerdict where
  /-- printed as conforming and valid. -/
  | conformsValid
  /-- any other verdict, as printed. -/
  | other (printed : String)
  deriving DecidableEq, Repr

/-- One case of a black box (input–output) functional test of a software system, as a
    test table prints it:
    - the function tested,
    - who performs the scenario,
    - the scenario,
    - the expected result,
    - the printed verdict.

    The observed output is a separate field because test tables often print only the
    expected one. No library word records software tests. The closest,
    `TwoGroupRankTestResult`, is a statistical test. -/
structure BlackBoxTestCase where
  /-- the system tested. -/
  system : String
  /-- the function the case tests. -/
  function : ReservationSystemFunction
  /-- the roles any one of which performs the scenario, or `none` when not stated. -/
  performedBy : Option (List ReservationSystemRole)
  /-- the scenario run. -/
  scenario : String
  /-- the expected result as the table prints it. -/
  expectedResult : String
  /-- the roles to whom the expected result is shown, or `none` when not stated. -/
  resultVisibleTo : Option (List ReservationSystemRole)
  /-- the observed output, when printed. -/
  observedResult : Option String
  /-- the printed verdict. -/
  verdict : PrintedTestVerdict
  /-- how the test was done. -/
  method : String
  /-- where the case comes from. -/
  source : String
  deriving Repr

/-- One page of an implemented software system as a paper describes it: which roles may
    open it and which functions it offers. It records a built interface, not a test of
    it (for a test, see `BlackBoxTestCase`). -/
structure ImplementedSystemPage where
  /-- the system. -/
  system : String
  /-- the page, described. -/
  page : String
  /-- the roles that may open the page. -/
  accessibleTo : List ReservationSystemRole
  /-- the functions the page offers. -/
  functions : List ReservationSystemFunction
  /-- what the page shows or does, as described. -/
  description : String
  /-- where the description comes from. -/
  source : String
  deriving Repr

/-- The actors and main functions that a paper's use case diagram gives for a system. It
    is a design model, not a test or an implemented page. -/
structure UseCaseDiagramSummary where
  /-- the system modelled. -/
  system : String
  /-- the actors of the diagram. -/
  actors : List ReservationSystemRole
  /-- the main functions listed. -/
  functions : List ReservationSystemFunction
  /-- where the diagram comes from. -/
  source : String
  deriving Repr

/-- The summary of a user acceptance survey of a software system:
    - who answered,
    - the questionnaire,
    - the aspects asked about,
    - the mean score as printed,
    - the category the paper assigns.

    It differs from `ScientificLiteracyScoreSummary`, which summarises the test scores of
    students, not ratings of a system. -/
structure UserAcceptanceSurveyResult where
  /-- the system rated. -/
  system : String
  /-- number of respondents. -/
  respondents : Nat
  /-- number of respondents who are staff of the company. -/
  staffRespondents : Nat
  /-- the staff roles, as described. -/
  staffRoles : String
  /-- number of respondents standing for end users. -/
  endUserRespondents : Nat
  /-- who the end-user respondents are. -/
  endUserDescription : String
  /-- the questionnaire. -/
  instrument : String
  /-- number of points of the Likert scale. -/
  likertPoints : Nat
  /-- the aspects asked about. -/
  aspects : List String
  /-- the mean satisfaction score exactly as printed. -/
  meanSatisfactionAsPrinted : String
  /-- the category the paper assigns, as printed. -/
  printedCategory : String
  /-- the criterion behind the category. -/
  categoryCriterion : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A unit in which a process duration is stated. -/
inductive StatedDurationUnit where
  /-- seconds. -/
  | second
  /-- minutes. -/
  | minute
  /-- working days, of a length not stated. -/
  | workingDay
  deriving DecidableEq, Repr

/-- A duration as a paper states it. It is one of four forms:
    - an exact amount,
    - a range,
    - an upper bound,
    - "a few" of a unit, with no count. -/
inductive StatedProcessDuration where
  /-- exactly this amount. -/
  | exactly (amount : Rat) (unit : StatedDurationUnit)
  /-- from `low` to `high`. -/
  | between (low high : Rat) (unit : StatedDurationUnit)
  /-- less than `bound`. -/
  | lessThan (bound : Rat) (unit : StatedDurationUnit)
  /-- a few of the unit, with no count stated. -/
  | aFew (unit : StatedDurationUnit)
  deriving Repr

/-- A direction of change that a paper states in words for a duration. -/
inductive StatedDurationChange where
  /-- stated as reduced. -/
  | decreased
  /-- stated as increased. -/
  | increased
  deriving DecidableEq, Repr

/-- `a.surelyShorterThan b` holds when both figures are in the same unit and no value
    that `a` admits is at or above any value that `b` admits. It is false whenever the
    figures alone cannot show this: different units, or "a few" with no count. It is
    written with `<` only. -/
def StatedProcessDuration.surelyShorterThan :
    StatedProcessDuration → StatedProcessDuration → Bool
  | .lessThan b u, .between lo _ v => decide (u = v) && !(decide (lo < b))
  | .lessThan b u, .exactly y v => decide (u = v) && !(decide (y < b))
  | .exactly x u, .exactly y v => decide (u = v) && decide (x < y)
  | .exactly x u, .between lo _ v => decide (u = v) && decide (x < lo)
  | .between _ hi u, .exactly y v => decide (u = v) && decide (hi < y)
  | .between _ hi u, .between lo _ v => decide (u = v) && decide (hi < lo)
  | _, _ => false

/-- A process duration observed before and after a system was introduced, as a paper
    reports it. The process timed before and the process timed after are separate
    fields, because a paper may time different stretches of work. No library word
    records durations of work processes. -/
structure BeforeAfterProcessDuration where
  /-- the organisation. -/
  organisation : String
  /-- the task timed. -/
  task : String
  /-- the stretch of work timed before the system. -/
  beforeProcess : String
  /-- the stretch of work timed after the system. -/
  afterProcess : String
  /-- what one duration is counted per. -/
  measuredPer : String
  /-- the duration before, as stated. -/
  before : StatedProcessDuration
  /-- what kind of summary the before figure is, as stated. -/
  beforeSummary : String
  /-- the duration after, as stated. -/
  after : StatedProcessDuration
  /-- the direction of change stated in words, when stated. -/
  statedChange : Option StatedDurationChange
  /-- how the durations were obtained. -/
  howObtained : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- the system studied. -/
private def systemText : String :=
  "web-based tour and travel package information system built by the authors for CV Antar Tour dan Travel, Bandar Lampung, in PHP with the Laravel framework and a MySQL database"

/-- how the black box tests were done. -/
private def testMethodText : String :=
  "black box testing by the authors: inputs given and outputs checked against the functional requirements; the testers, the number of runs and the observed outputs are not printed; the table prints the scenario, the expected result and a status"

/-- where the test cases come from. -/
private def testSourceText : String :=
  "this paper, table of functional test results, tested by the authors"

/-- where the page descriptions come from. -/
private def pageSourceText : String :=
  "this paper, table of interface structure and module functions, built by the authors"

/-- Black box test case: customer registration. -/
def R2e72fcd5ddf96d2e : Record BlackBoxTestCase :=
  { value :=
      { system := systemText, function := .customerRegistration, performedBy := none,
        scenario := "filling in the full identity of a new customer on the registration form",
        expectedResult := "the data are stored in the MySQL database and the new account is active at once",
        resultVisibleTo := none, observedResult := none, verdict := .conformsValid,
        method := testMethodText, source := testSourceText },
    intake := W7223680952_intake }

/-- Black box test case: tour package management by the administrator. -/
def R217085aea6a38c53 : Record BlackBoxTestCase :=
  { value :=
      { system := systemText, function := .offeringManagement, performedBy := some [.administrator],
        scenario := "the administrator adds, changes and deletes tour package details",
        expectedResult := "the package catalogue is updated at once on the customers' public interface",
        resultVisibleTo := some [.customer], observedResult := none, verdict := .conformsValid,
        method := testMethodText, source := testSourceText },
    intake := W7223680952_intake }

/-- Black box test case: package reservation by a customer. -/
def Rf3b38c4d8f0b3ad0 : Record BlackBoxTestCase :=
  { value :=
      { system := systemText, function := .reservation, performedBy := some [.customer],
        scenario := "the customer chooses a holiday package and sets the number of ticket seats",
        expectedResult := "the system computes the total cost and issues an order number (Order ID)",
        resultVisibleTo := none, observedResult := none, verdict := .conformsValid,
        method := testMethodText, source := testSourceText },
    intake := W7223680952_intake }

/-- Black box test case: payment confirmation by a customer. -/
def R43d2546434368e1f : Record BlackBoxTestCase :=
  { value :=
      { system := systemText, function := .paymentConfirmation, performedBy := some [.customer],
        scenario := "the customer uploads the bank transfer receipt file to the confirmation form",
        expectedResult := "the receipt file is uploaded and the order status changes to in process",
        resultVisibleTo := none, observedResult := none, verdict := .conformsValid,
        method := testMethodText, source := testSourceText },
    intake := W7223680952_intake }

/-- Black box test case: printing the transaction report as PDF. -/
def R738a1fed27e17088 : Record BlackBoxTestCase :=
  { value :=
      { system := systemText, function := .transactionReport,
        performedBy := some [.administrator, .manager],
        scenario := "the administrator or the manager chooses a transaction date period filter and clicks print PDF",
        expectedResult := "the system downloads a PDF transaction recapitulation report ready to print",
        resultVisibleTo := none, observedResult := none, verdict := .conformsValid,
        method := testMethodText, source := testSourceText },
    intake := W7223680952_intake }

/-- Implemented page: the customer dashboard. -/
def R4b798e4b2f91d9d0 : Record ImplementedSystemPage :=
  { value :=
      { system := systemText, page := "user dashboard", accessibleTo := [.customer],
        functions := [.orderStatusView],
        description := "shows a summary of the status of active orders: my orders, orders in process, payment status, and a review form",
        source := pageSourceText },
    intake := W7223680952_intake }

/-- Implemented page: the catalogue and ordering page. -/
def Rc6bdd3ca42d32163 : Record ImplementedSystemPage :=
  { value :=
      { system := systemText, page := "catalogue and ordering", accessibleTo := [.customer],
        functions := [.offeringBrowsing, .reservation],
        description := "shows tour package details (destination, facilities, quota, departure date, ticket price) and an online ordering form",
        source := pageSourceText },
    intake := W7223680952_intake }

/-- Implemented page: tour package management. -/
def Ra411a7da721a8d70 : Record ImplementedSystemPage :=
  { value :=
      { system := systemText, page := "manage tour packages", accessibleTo := [.administrator],
        functions := [.offeringManagement],
        description := "module to create, read, update and delete tour package data, set ticket quotas and update package prices",
        source := pageSourceText },
    intake := W7223680952_intake }

/-- Implemented page: transaction reports. -/
def R5e88dba9e056b715 : Record ImplementedSystemPage :=
  { value :=
      { system := systemText, page := "transaction report", accessibleTo := [.administrator, .manager],
        functions := [.transactionReport],
        description := "presents a periodic recapitulation table of ticket orders with export and print of the report as a PDF document",
        source := pageSourceText },
    intake := W7223680952_intake }

/-- The use case diagram of the system. -/
def R9da021ecc1e353dc : Record UseCaseDiagramSummary :=
  { value :=
      { system := systemText, actors := [.customer, .administrator, .manager],
        functions := [.userAuthentication, .customerRegistration, .userDataManagement,
          .offeringManagement, .reservation, .paymentConfirmation, .transactionHistory,
          .transactionReport],
        source := "this paper, use case diagram designed by the authors" },
    intake := W7223680952_intake }

/-- The user acceptance survey of the system. -/
def R6750c7a0fec83be9 : Record UserAcceptanceSurveyResult :=
  { value :=
      { system := systemText, respondents := 20, staffRespondents := 5,
        staffRoles := "operational administrator, company head, cashier",
        endUserRespondents := 15,
        endUserDescription := "prospective tourists standing for end users (consumers)",
        instrument := "structured questionnaire on a Likert scale",
        likertPoints := 5,
        aspects := ["ease of navigation", "clarity of tour package information",
          "reliability of payment transaction features", "visual appeal of the interface"],
        meanSatisfactionAsPrinted := "91,4%",
        printedCategory := "Sangat Layak",
        categoryCriterion := "cited from other work; the cut-offs and how the percentage was computed are not printed",
        source := "this paper, survey by the authors; scores per aspect and the survey date are not printed" },
    intake := W7223680952_intake }

/-- Booking cycle duration per customer, before and after the system. -/
def Rfef4a59a4ac4e1de : Record BeforeAfterProcessDuration :=
  { value :=
      { organisation := "CV Antar Tour dan Travel",
        task := "one booking cycle of a customer",
        beforeProcess := "from consultation to validation of the transfer receipt, before the system",
        afterProcess := "self-service reservation and upload of the transfer receipt by the customer, after the system",
        measuredPer := "per customer",
        before := .between 20 45 .minute,
        beforeSummary := "stated as the average time, given as a range",
        after := .lessThan 3 .minute,
        statedChange := none,
        howObtained := "business process efficiency analysis by the authors; how the times were measured, on how many bookings and when is not stated",
        source := "this paper" },
    intake := W7223680952_intake }

/-- Time the company head spends on the monthly report recapitulation, before and after the system. -/
def R56e85c549e8c1561 : Record BeforeAfterProcessDuration :=
  { value :=
      { organisation := "CV Antar Tour dan Travel",
        task := "recapitulation of the monthly report by the company head",
        beforeProcess := "manual recapitulation, before the system",
        afterProcess := "automatic export to a PDF document, after the system",
        measuredPer := "per monthly report",
        before := .exactly 2 .workingDay,
        beforeSummary := "stated as the time allocated; not stated whether it is an average",
        after := .aFew .second,
        statedChange := some .decreased,
        howObtained := "business process efficiency analysis by the authors; how the times were measured is not stated",
        source := "this paper" },
    intake := W7223680952_intake }

/-- Claim 1: The results indicate that the developed system enables customers to easily access tour package information, make online reservations, and monitor transaction status.

    Proved part:
    - The catalogue page is open to customers and shows tour package details.
    - The package management test passed, with the updated catalogue shown on the
      customers' interface.
    - The customer reservation test passed.
    - The customer payment confirmation test passed; this test sets the order status.
    - The customer dashboard shows order and payment status.

    not stated: easily: the user acceptance survey prints only one overall satisfaction score over four aspects, with no score for ease of use alone and no criterion for ease. -/
theorem W7223680952_claim_1 :
    Rc6bdd3ca42d32163.value.accessibleTo = [.customer] ∧
    ReservationSystemFunction.offeringBrowsing ∈ Rc6bdd3ca42d32163.value.functions ∧
    R217085aea6a38c53.value.function = .offeringManagement ∧
    R217085aea6a38c53.value.resultVisibleTo = some [.customer] ∧
    R217085aea6a38c53.value.verdict = .conformsValid ∧
    Rf3b38c4d8f0b3ad0.value.function = .reservation ∧
    Rf3b38c4d8f0b3ad0.value.performedBy = some [.customer] ∧
    Rf3b38c4d8f0b3ad0.value.verdict = .conformsValid ∧
    R43d2546434368e1f.value.function = .paymentConfirmation ∧
    R43d2546434368e1f.value.performedBy = some [.customer] ∧
    R43d2546434368e1f.value.verdict = .conformsValid ∧
    R4b798e4b2f91d9d0.value.accessibleTo = [.customer] ∧
    ReservationSystemFunction.orderStatusView ∈ R4b798e4b2f91d9d0.value.functions := by
  decide +kernel

/-- Claim 2: Furthermore, the system assists the company in managing tour packages, customer data, and transaction reports more efficiently, accurately, and in an integrated manner.

    Proved part:
    - The administrator's package management test passed, and the package management
      page is open to the administrator.
    - The use case diagram includes managing user data, and the customer registration
      test passed; this test stores customer data in the database.
    - The PDF report test by the administrator or the manager passed, and the report page
      is open to them.
    - The paper states that the monthly report recapitulation time decreased, from two
      working days to a few seconds.

    not stated: more efficiently: the paper reports a time comparison only for the monthly report recapitulation, and none for managing tour packages or customer data.
    not stated: accurately: the paper measures no error or accuracy rate before or after the system.
    not stated: in an integrated manner: the paper gives no test of integration; it only describes a single relational database. -/
theorem W7223680952_claim_2 :
    R217085aea6a38c53.value.function = .offeringManagement ∧
    R217085aea6a38c53.value.performedBy = some [.administrator] ∧
    R217085aea6a38c53.value.verdict = .conformsValid ∧
    Ra411a7da721a8d70.value.accessibleTo = [.administrator] ∧
    ReservationSystemFunction.offeringManagement ∈ Ra411a7da721a8d70.value.functions ∧
    ReservationSystemFunction.userDataManagement ∈ R9da021ecc1e353dc.value.functions ∧
    R2e72fcd5ddf96d2e.value.function = .customerRegistration ∧
    R2e72fcd5ddf96d2e.value.verdict = .conformsValid ∧
    R738a1fed27e17088.value.function = .transactionReport ∧
    R738a1fed27e17088.value.performedBy = some [.administrator, .manager] ∧
    R738a1fed27e17088.value.verdict = .conformsValid ∧
    R5e88dba9e056b715.value.accessibleTo = [.administrator, .manager] ∧
    ReservationSystemFunction.transactionReport ∈ R5e88dba9e056b715.value.functions ∧
    R56e85c549e8c1561.value.statedChange = some .decreased := by
  decide +kernel

/-- Claim 3: Therefore, the implementation of the web-based information system has proven to improve operational efficiency while enhancing the quality of customer service at CV Antar Tour and Travel.

    Proved part, for operational efficiency (which the paper assesses as business process
    efficiency):
    - The stated booking time after the system (less than three minutes) is below every
      value of the stated time before (twenty to forty-five minutes).
    - The paper states that the monthly report recapitulation time decreased.

    The before and after booking times cover different stretches of work: the after time
    leaves out the administrator's validation.

    not stated: enhancing the quality of customer service: the paper lists customer service indicators but measures none of them before and after the system; its satisfaction survey was taken only after. -/
theorem W7223680952_claim_3 :
    StatedProcessDuration.surelyShorterThan Rfef4a59a4ac4e1de.value.after
      Rfef4a59a4ac4e1de.value.before = true ∧
    R56e85c549e8c1561.value.statedChange = some .decreased := by
  decide +kernel

end Organum

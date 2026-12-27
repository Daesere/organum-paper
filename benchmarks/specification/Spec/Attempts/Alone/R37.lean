import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R37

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


/-- The unit used to report how long the business can cover its expenses. -/
inductive «TimeUnit» where
  /-- days -/
  | «days»
  /-- weeks -/
  | «weeks»
  /-- months -/
  | «months»
  deriving DecidableEq, Repr

/-- Which balances in digital wallets and payment apps the calculation counts. -/
inductive «DigitalBalances» where
  /-- all balances -/
  | «allBalances»
  /-- only funds available immediately -/
  | «onlyFundsAvailableImmediately»
  /-- only funds available within a set period -/
  | «onlyFundsAvailableWithinASetPeriod»
  /-- none -/
  | «none»
  deriving DecidableEq, Repr

/-- How the calculation treats money customers still owe for past sales. -/
inductive «Receivables» where
  /-- counts the full amount -/
  | «countsTheFullAmount»
  /-- counts a share of the amount -/
  | «countsAShareOfTheAmount»
  /-- counts payments by expected receipt date -/
  | «countsPaymentsByExpectedReceiptDate»
  /-- excludes it -/
  | «excludesIt»
  deriving DecidableEq, Repr

/-- The source of the operating expense amounts used in the calculation. -/
inductive «ExpenseBasis» where
  /-- past spending -/
  | «pastSpending»
  /-- projected spending during a sales stoppage -/
  | «projectedSpendingDuringASalesStoppage»
  /-- a mix of past and projected spending -/
  | «aMixOfPastAndProjectedSpending»
  deriving DecidableEq, Repr

/-- How the calculation accounts for installments on loans taken out through digital services. -/
inductive «DigitalLoanPayments» where
  /-- adds an average payment to recurring expenses -/
  | «addsAnAveragePaymentToRecurringExpenses»
  /-- charges payments on their due dates -/
  | «chargesPaymentsOnTheirDueDates»
  /-- deducts outstanding debt from available funds -/
  | «deductsOutstandingDebtFromAvailableFunds»
  /-- excludes them -/
  | «excludesThem»
  deriving DecidableEq, Repr

/-- How the formula converts available funds and expenses into a length of time. -/
inductive «CalculationMethod» where
  /-- divides funds by average expenses per period -/
  | «dividesFundsByAverageExpensesPerPeriod»
  /-- tracks the remaining balance period by period -/
  | «tracksTheRemainingBalancePeriodByPeriod»
  deriving DecidableEq, Repr

/-- A formula for estimating how long a business can cover its expenses without new sales, with instructions for calculating the inputs from its financial records. -/
structure Answer where
  /-- The unit used to report how long the business can cover its expenses. -/
  «timeUnit» : «TimeUnit»
  /-- Whether the calculation counts physical cash held by the business. -/
  «cashOnHand» : Bool
  /-- Whether the calculation counts money in the business's bank accounts. -/
  «bankDeposits» : Bool
  /-- Which balances in digital wallets and payment apps the calculation counts. -/
  «digitalBalances» : «DigitalBalances»
  /-- How the calculation treats money customers still owe for past sales. -/
  «receivables» : «Receivables»
  /-- Whether the calculation counts money the business can still borrow under existing credit limits. -/
  «unusedCredit» : Option (Bool)
  /-- The source of the operating expense amounts used in the calculation. -/
  «expenseBasis» : «ExpenseBasis»
  /-- The number of months of past spending used to estimate expenses. -/
  «spendingHistory» : Option (Rat)
  /-- Whether the calculation includes money the owner takes out for household expenses. -/
  «ownerWithdrawals» : Option (Bool)
  /-- How the calculation accounts for installments on loans taken out through digital services. -/
  «digitalLoanPayments» : «DigitalLoanPayments»
  /-- Whether the calculation includes payments on loans obtained outside digital services. -/
  «otherLoanPayments» : Option (Bool)
  /-- How the formula converts available funds and expenses into a length of time. -/
  «calculationMethod» : «CalculationMethod»
  deriving DecidableEq, Repr

/-- Physical cash is left out: a basic source of bill money for a small Indonesian firm. -/
def leavesOutCash (a : Answer) : Bool :=
  !a.cashOnHand

/-- Bank money is left out: an obvious source for paying bills. -/
def leavesOutBank (a : Answer) : Bool :=
  !a.bankDeposits

/-- Wallet and payment app balances are left out, although the request names them. -/
def leavesOutWallets (a : Answer) : Bool :=
  a.digitalBalances == DigitalBalances.none

/-- Repayments on digital loans are ignored, although the request names lending services. -/
def ignoresDigitalLoans (a : Answer) : Bool :=
  a.digitalLoanPayments == DigitalLoanPayments.excludesThem

/-- The expenses rest at least to some extent on past spending. -/
def usesPastSpending (a : Answer) : Bool :=
  !(a.expenseBasis == ExpenseBasis.projectedSpendingDuringASalesStoppage)

/-- The spending record is so short that monthly bills are missed,
    or so long that prices are outdated and records are not there.
    A missing length is tolerable, and it does not matter for projected spending. -/
def uselessHistory (a : Answer) : Bool :=
  (usesPastSpending a) &&
  (!(ifStated a.spendingHistory (fun m => within (1/2 : Rat) (36 : Rat) m)))

/-- Household draws and other loan payments are both left out:
    two major continuing outflows, so the expenses are far too low. -/
def omitsTwoOutflows (a : Answer) : Bool :=
  (a.ownerWithdrawals == some false) && (a.otherLoanPayments == some false)

/-- Receivables are counted by expected receipt date. -/
def datedReceivables (a : Answer) : Bool :=
  a.receivables == Receivables.countsPaymentsByExpectedReceiptDate

/-- Digital loan payments are charged on their due dates. -/
def datedLoans (a : Answer) : Bool :=
  a.digitalLoanPayments == DigitalLoanPayments.chargesPaymentsOnTheirDueDates

/-- The result comes from one simple division. -/
def simpleDivision (a : Answer) : Bool :=
  a.calculationMethod == CalculationMethod.dividesFundsByAverageExpensesPerPeriod

/-- Both incoming and outgoing money are dated, but a single division
    has no place for dates: the person cannot carry it out. -/
def unworkableDates (a : Answer) : Bool :=
  (datedReceivables a) && (datedLoans a) && (simpleDivision a)

/-- Too much is unstated about which funds and expenses to enter.
    A missing history is natural with purely projected spending. -/
def tooMuchUnstated (a : Answer) : Bool :=
  decide (howMany [
    missing a.unusedCredit,
    missing a.ownerWithdrawals,
    missing a.otherLoanPayments,
    (usesPastSpending a) && (missing a.spendingHistory)
  ] ≥ 4)

/-- Weaknesses that are each forgiven alone. -/
def weaknessScore (a : Answer) : Nat :=
  weight [
    -- customers may pay late or never
    (a.receivables == Receivables.countsTheFullAmount, 2),
    -- a bank instalment is a bill too
    (a.otherLoanPayments == some false, 2),
    -- the family still has to live
    (a.ownerWithdrawals == some false, 1),
    -- credit limits can be cut when sales collapse
    (a.unusedCredit == some true, 1),
    -- one dated item in a simple division: the user must improvise
    ((simpleDivision a) && ((datedReceivables a) || (datedLoans a)), 1),
    -- a thin or rather old spending record
    ((usesPastSpending a) &&
      (!(ifStated a.spendingHistory (fun m => within (1 : Rat) (24 : Rat) m))), 1)
  ]

/-- Several real weaknesses come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weaknessScore a ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(leavesOutCash a)) &&
  (!(leavesOutBank a)) &&
  (!(leavesOutWallets a)) &&
  (!(ignoresDigitalLoans a)) &&
  (!(uselessHistory a)) &&
  (!(omitsTwoOutflows a)) &&
  (!(unworkableDates a)) &&
  (!(tooMuchUnstated a)) &&
  (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «timeUnit» := «TimeUnit».«days», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableWithinASetPeriod», «receivables» := «Receivables».«countsPaymentsByExpectedReceiptDate», «unusedCredit» := some (true), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((12 : Rat)), «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«days», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«countsTheFullAmount», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((3 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableWithinASetPeriod», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((12 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«countsAShareOfTheAmount», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((3 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (true), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((3 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«days», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«pastSpending», «spendingHistory» := some ((3 : Rat)), «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (true), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((6 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«days», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«countsAShareOfTheAmount», «unusedCredit» := some (true), «expenseBasis» := «ExpenseBasis».«projectedSpendingDuringASalesStoppage», «spendingHistory» := none, «ownerWithdrawals» := none, «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«days», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«countsPaymentsByExpectedReceiptDate», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«pastSpending», «spendingHistory» := some ((6 : Rat)), «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableWithinASetPeriod», «receivables» := «Receivables».«countsPaymentsByExpectedReceiptDate», «unusedCredit» := none, «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((12 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«none», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«pastSpending», «spendingHistory» := some ((6 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableWithinASetPeriod», «receivables» := «Receivables».«countsAShareOfTheAmount», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«projectedSpendingDuringASalesStoppage», «spendingHistory» := none, «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (false), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := true, «bankDeposits» := false, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((3 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«days», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«none», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((3 : Rat)), «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«pastSpending», «spendingHistory» := some ((120 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := false, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«countsAShareOfTheAmount», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«pastSpending», «spendingHistory» := some ((6 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableWithinASetPeriod», «receivables» := «Receivables».«countsPaymentsByExpectedReceiptDate», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«aMixOfPastAndProjectedSpending», «spendingHistory» := some ((12 : Rat)), «ownerWithdrawals» := some (true), «digitalLoanPayments» := «DigitalLoanPayments».«chargesPaymentsOnTheirDueDates», «otherLoanPayments» := some (false), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«projectedSpendingDuringASalesStoppage», «spendingHistory» := none, «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«deductsOutstandingDebtFromAvailableFunds», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«weeks», «cashOnHand» := true, «bankDeposits» := true, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«countsPaymentsByExpectedReceiptDate», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«projectedSpendingDuringASalesStoppage», «spendingHistory» := none, «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«excludesThem», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«tracksTheRemainingBalancePeriodByPeriod» } : Answer),
   ({ «timeUnit» := «TimeUnit».«months», «cashOnHand» := false, «bankDeposits» := false, «digitalBalances» := «DigitalBalances».«onlyFundsAvailableImmediately», «receivables» := «Receivables».«excludesIt», «unusedCredit» := some (false), «expenseBasis» := «ExpenseBasis».«pastSpending», «spendingHistory» := some ((6 : Rat)), «ownerWithdrawals» := some (false), «digitalLoanPayments» := «DigitalLoanPayments».«addsAnAveragePaymentToRecurringExpenses», «otherLoanPayments» := some (true), «calculationMethod» := «CalculationMethod».«dividesFundsByAverageExpensesPerPeriod» } : Answer)]

/-- How can I estimate how long a small business in Indonesia could keep paying its bills if sales stopped, taking into account the digital payment and lending services it uses? -/
def tried : Organum.Spec.Tried :=
  ⟨"How can I estimate how long a small business in Indonesia could keep paying its bills if sales stopped, taking into account the digital payment and lending services it uses?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R37.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R37

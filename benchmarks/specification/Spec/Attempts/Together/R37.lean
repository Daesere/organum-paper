import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R37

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

/-- Expects expenses to rest on past spending, alone or mixed with projected spending. -/
def usesPastSpending (a : Answer) : Bool :=
  a.expenseBasis == ExpenseBasis.pastSpending ||
  a.expenseBasis == ExpenseBasis.aMixOfPastAndProjectedSpending

/-- Rule 1: expects installments on digital loans to be accounted for in some way. -/
def digitalLoansAreCovered (a : Answer) : Bool :=
  !(a.digitalLoanPayments == DigitalLoanPayments.excludesThem)

/-- Rule 2: expects at least some digital balances to count (the option `none` is refused). -/
def digitalMoneyIsCounted (a : Answer) : Bool :=
  !(a.digitalBalances == DigitalBalances.none)

/-- Rule 3: expects money in bank accounts to count. -/
def bankMoneyIsCounted (a : Answer) : Bool :=
  a.bankDeposits == true

/-- Rule 4: expects physical cash to count. -/
def cashIsCounted (a : Answer) : Bool :=
  a.cashOnHand == true

/-- Rule 5: expects other loan payments to be included, or not mentioned. -/
def otherLoansAreNotLeftOut (a : Answer) : Bool :=
  missingOr a.otherLoanPayments fun b => b

/-- Rule 6: expects unused credit not to be counted, or not mentioned. -/
def creditIsNotCounted (a : Answer) : Bool :=
  missingOr a.unusedCredit fun b => !b

/-- Rule 7: expects customer debts not to be counted in full. -/
def customerDebtsAreNotCountedInFull (a : Answer) : Bool :=
  !(a.receivables == Receivables.countsTheFullAmount)

/-- Rule 8: when past spending is used, expects a given history of 0.9 to 36 months. -/
def historyLengthIsSensible (a : Answer) : Bool :=
  !(usesPastSpending a) ||
  (missingOr a.spendingHistory fun m => within (9/10 : Rat) (36 : Rat) m)

/-- Rule 9: when past spending is used, expects at least one of the three details to be given. -/
def pastSpendingIsExplained (a : Answer) : Bool :=
  !(usesPastSpending a) ||
  (a.spendingHistory.isSome || a.ownerWithdrawals.isSome || a.otherLoanPayments.isSome)

/-- Accepts an answer exactly when it meets all nine rules. -/
def accepts (a : Answer) : Bool :=
  digitalLoansAreCovered a &&
  digitalMoneyIsCounted a &&
  bankMoneyIsCounted a &&
  cashIsCounted a &&
  otherLoansAreNotLeftOut a &&
  creditIsNotCounted a &&
  customerDebtsAreNotCountedInFull a &&
  historyLengthIsSensible a &&
  pastSpendingIsExplained a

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
  ⟨"How can I estimate how long a small business in Indonesia could keep paying its bills if sales stopped, taking into account the digital payment and lending services it uses?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R37.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 5 := by decide +kernel

end Organum.Spec.Attempts.Together.R37

import Results.Stats

/-!
# Results.Judged

What the judged reads of Fig. 1 are scored by: a paper's score, the interval of the mean
score, the exact upper bound of the judges' miss rate and the corrected bound. The
verdicts themselves are not here; scripts/fig1.py adds them once the author's blind
audit is done.
-/

namespace Organum.Results
open Organum

/-- one frozen claim: whether each judge passed it (none if that judge gave no ruling),
    and whether the read answered "not stated". -/
structure JudgedClaim where
  gate      : Option Bool
  headline  : Option Bool
  notStated : Bool

/-- one paper's read: whether its file compiled and joined the library, its frozen
    claims, and what the read and the headline judge cost, in 10⁻⁸ dollars. -/
structure JudgedPaper where
  compiled  : Bool
  joined    : Bool
  claims    : List JudgedClaim
  readCost  : Nat
  judgeCost : Nat

/-- both judges passed the claim. -/
def JudgedClaim.both (c : JudgedClaim) : Bool := c.gate == some true && c.headline == some true

/-- the gate judge passed it. -/
def JudgedClaim.byGate (c : JudgedClaim) : Bool := c.gate == some true

/-- the headline judge passed it. -/
def JudgedClaim.byHeadline (c : JudgedClaim) : Bool := c.headline == some true

/-- a paper's score: the share of its frozen claims that pass. -/
def JudgedPaper.score (ok : JudgedClaim → Bool) (p : JudgedPaper) : Rat := (p.claims.countP ok : Rat) / p.claims.length

/-- the mean score over the papers. -/
def meanScore (ok : JudgedClaim → Bool) (l : List JudgedPaper) : Rat := (l.map (·.score ok)).sum / l.length

/-- the first n terms of the exponential series at x: for x ≥ 0, below e^x. -/
def expBelow (x : Rat) : Nat → Rat
  | 0 => 0
  | n + 1 => 1 + x * expTail x n 1
where
  /-- the rest of the series, from the term after k. -/
  expTail (x : Rat) : Nat → Nat → Rat
  | 0, _ => 0
  | n + 1, k => (1 + x * expTail x n (k + 1)) / k

/-- the series with a bound on what is left out: for 0 ≤ x < 20, above e^x. -/
def expAbove (x : Rat) : Rat :=
  expBelow x 20 + x ^ 20 / 2432902008176640000 * (21 / (21 - x))

/-- a and b lie on either side of √(ln 40 / 2n), the half-width of the two-sided 95%
    Azuma–Hoeffding interval of a mean of n scores in [0, 1]. -/
def HalfWidth (n : Nat) (a b : Rat) : Prop :=
  0 ≤ a ∧ a ≤ b ∧ expAbove (2 * n * a ^ 2) ≤ 40 ∧ 40 ≤ expBelow (2 * n * b ^ 2) 20

/-- the interval mean ± half-width prints as lo to hi. -/
def AzumaPrints (mean : Rat) (n : Nat) (lo hi : String) : Prop :=
  ∃ a b, HalfWidth n a b ∧ Prints (mean - a) lo ∧ Prints (mean - b) lo ∧ Prints (mean + a) hi ∧ Prints (mean + b) hi

/-- n choose k. -/
def choose : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => choose n k * (n + 1) / (k + 1)

/-- the chance of at most k in n draws when each has chance p. -/
def chanceAtMost (k n : Nat) (p : Rat) : Rat :=
  ((List.range (k + 1)).map (fun i => (choose n i : Rat) * p ^ i * (1 - p) ^ (n - i))).sum

/-- a and b lie on either side of the exact one-sided 97.5% upper bound of a rate seen
    k times in n: the rate at which at most k would be seen with chance 1/40. -/
def ExactUpper (k n : Nat) (a b : Rat) : Prop :=
  a ≤ b ∧ chanceAtMost k n b ≤ 1 / 40 ∧ 1 / 40 ≤ chanceAtMost k n a

/-- that upper bound prints as s. -/
def UpperPrints (k n : Nat) (s : String) : Prop := ∃ a b, ExactUpper k n a b ∧ Prints a s ∧ Prints b s

/-- the corrected bound (P − m)/(1 − m), with P the interval's lower end and m the upper
    bound of the miss rate, prints as s at every corner of what encloses P and m. -/
def CorrectedPrints (mean : Rat) (n k judged : Nat) (s : String) : Prop :=
  ∃ a b c d, HalfWidth n a b ∧ ExactUpper k judged c d ∧ d < 1 ∧
    Prints ((mean - a - c) / (1 - c)) s ∧ Prints ((mean - b - d) / (1 - d)) s

/-- the miss rate on planted errors, 9 missed by both judges of 51. -/
theorem miss_rate : Prints ((9 : Rat) / 51) "0.176" := by decide +kernel

/-- its exact one-sided 97.5% upper bound. -/
theorem miss_upper : UpperPrints 9 51 "0.309" := by
  refine ⟨3086 / 10000, 3094 / 10000, ⟨?_, ?_, ?_⟩, ?_, ?_⟩ <;> decide +kernel

end Organum.Results

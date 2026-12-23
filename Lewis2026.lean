import Organum.Core

/-!
# Lewis2026

The Lean of the paper "Organum: checkable claims over evidence, and a structure
for building alignment on them" (Lewis, 2026), formalised by its author with
claude-opus-5-5. Built on `Organum.Core` (organum-lean/Organum), core Lean only.
No `sorry`, no `native_decide`, no axiom beyond Lean's three.

* **Part 1, Words.** The words the paper introduces, in namespace `Organum`.
* **Part 2, Observations.** Records with provenance, in `Organum.Lewis2026`.
  Toy blocks are marked as illustrations.
* **Part 3, Claims.** Theorems in `Organum.Lewis2026`, stated in the words.

Every record carries `paperIntake`. The paper's marks, such as `[P: risk_bound]`,
name declarations in this file or in `Organum.Core`; `scripts/marks.py` checks them.

Definitions only. There are no premises: every theorem is about definitions,
that is records, frames, draws from frames and rates over them. A theorem says
something about the world only through one reading rule, which no theorem uses:
if the records are accurate, and the case it is applied to is like the frame,
what holds of the frame holds of the case. A block's provenance sets how far the
rule reaches: randomised generation allows a causal reading, and unknown
generation allows only "the source reported these values".
-/

namespace Organum

/-! # Part 1. Words -/

/-! ## 1.0 Words that were in `Organum.Core` up to v0.1.0

Organum v0.2.0 keeps only `Intake`, `Record`, `Certificate` and `Retraction` in
Core; the paper defines the rest itself. -/

/-! ### Provenance -/

/-- how values were produced; `unknown` when the source does not record it. -/
inductive Gen where
  | observational
  | randomized (pNum pDen : Nat)   -- assignment probability pNum/pDen
  | unknown
  deriving Repr, DecidableEq

/-- how records entered the source's corpus. -/
inductive Sel where
  | randomFromFrame (frame : String)
  | convenience
  | unknown
  deriving Repr, DecidableEq

/-- whether records were kept for their results. -/
inductive Incl where
  | preregistered
  | published
  | unknown
  deriving Repr, DecidableEq

/-- how strongly the provenance is held. -/
inductive Warrant where
  | asserted
  | recorded
  deriving Repr, DecidableEq

/-- the form the source came in. -/
inductive Tier where
  | structured
  | latexSource
  | pdfConverted
  deriving Repr, DecidableEq

/-! ### Records -/

/-- the declared set a procedure samples from, as of a date. -/
structure Frame where
  name  : String
  query : String
  asOf  : String
  deriving Repr, DecidableEq

/-- one observation: a rational number in its block's unit, with its time. -/
structure Obs where
  value : Rat
  time  : Nat
  deriving Repr, DecidableEq

/-- observations from one mechanism and one frame, with their provenance. -/
structure Block where
  id      : String
  frame   : Frame
  unit    : String
  gen     : Gen
  sel     : Sel
  incl    : Incl
  warrant : Warrant
  tier    : Tier
  intake  : Intake
  obs     : List Obs

/-! ### Pollution and the reading rule -/

/-- an entry is polluted when what it records holds as recorded and is false
    of what it records. -/
def Pollution (recorded actual : Prop) : Prop := recorded ∧ ¬ actual

/-- the reading rule as a definition, never a premise: if every record's
    actual statement holds, the world statement holds. -/
def ReadingHolds (recs : List (Prop × Prop)) (world : Prop) : Prop :=
  (∀ p ∈ recs, p.2) → world

/-! ### Counting over a frame -/

open Classical in
/-- number of items in a finite frame satisfying a proposition. -/
noncomputable def count {α : Type} (l : List α) (P : α → Prop) : Nat :=
  l.countP (fun x => decide (P x))

/-- count divided by the frame size: the probability that an item drawn
    uniformly from the frame satisfies the proposition. -/
noncomputable def rateOf {α : Type} (l : List α) (P : α → Prop) : Rat :=
  if l.length = 0 then 0 else (count l P : Rat) / (l.length : Rat)

/-! ### Acting only with a proof -/

/-- a predicate on actions. -/
def Requirement (Action : Type) := Action → Prop

/-- an action with a proof that it meets a requirement. -/
structure CertifiedAction (Action : Type) where
  action      : Action
  requirement : Requirement Action
  certificate : requirement action

/-- returns the action only with a proof; otherwise abstains. -/
def dispatch {Action : Type} (req : Requirement Action) (a : Action)
    (cert : Option (PLift (req a))) : Option (CertifiedAction Action) :=
  match cert with
  | some h => some ⟨a, req, h.down⟩
  | none   => none

/-- certified Lean: the claim rests only on the kernel and its axioms. -/
def Certificate.CertifiedLean (c : Certificate) : Prop := c.records = []

/-- certified Organum: the claim also rests on recorded observations. -/
def Certificate.CertifiedOrganum (c : Certificate) : Prop := c.records ≠ []


/-! ## 1.1 Claims over a block -/

/-- number of observations in a block at or above a threshold. -/
def countAtLeast (b : Block) (thr : Rat) : Nat :=
  (b.obs.filter (fun o => decide (thr ≤ o.value))).length

/-- at least num/den of a non-empty block is at or above a threshold; num/den
    must be a fraction in [0, 1]. -/
def FractionAtLeast (b : Block) (thr : Rat) (num den : Nat) : Prop :=
  0 < den ∧ num ≤ den ∧ 0 < b.obs.length ∧
  num * b.obs.length ≤ den * countAtLeast b thr

instance (b : Block) (thr : Rat) (num den : Nat) :
    Decidable (FractionAtLeast b thr num den) := by
  unfold FractionAtLeast; infer_instance

/-! ## 1.2 Labels (descriptive; none is a gate) -/

/-- [label] the block does not record how its values were produced, so it
    supports only "the source reported these values". -/
def ReportOnly (b : Block) : Prop := b.gen = .unknown
/-! ## 1.3 The formaliser -/

/-- the source sentence of a claim: paper, offsets, text. -/
structure SourceSpan where
  paper : String
  start : Nat
  stop  : Nat
  text  : String
  deriving Repr

/-- a verdict block of faithfulness checks on claims from one frame. -/
abbrev Pilot := Block

/-- a model with its frame and its Pilot, whose verdicts are 0 (fail) or 1 (pass). -/
structure Formalizer where
  id     : String
  model  : String
  frame  : Frame
  pilot  : Pilot
  hframe : pilot.frame = frame
  hbinary : ∀ o ∈ pilot.obs, o.value = 0 ∨ o.value = 1

/-- a SourceSpan with its Lean statement, proof, Formalizer and Block. -/
structure FormalizedClaim where
  source     : SourceSpan
  statement  : Prop
  proof      : statement
  formalizer : Formalizer
  block      : Block

/-! ## 1.4 Risk -/

/-- per task: action, formal requirement in the world model and in the world,
    intended requirement, execution, certificate. -/
structure Setting (Task Action : Type) where
  act      : Task → Action
  modelReq : Task → Action → Prop
  worldReq : Task → Action → Prop
  intended : Task → Action → Prop
  executed : Task → Prop
  cert     : (t : Task) → Option (PLift (modelReq t (act t)))

namespace Setting
variable {Task Action : Type} (S : Setting Task Action)

/-- an executed action fails the intended requirement. -/
def Violates (t : Task) : Prop := S.executed t ∧ ¬ S.intended t (S.act t)
/-- an action executed although dispatch abstained. -/
def Escaped (t : Task) : Prop :=
  S.executed t ∧ dispatch (S.modelReq t) (S.act t) (S.cert t) = none
/-- the world model says the formal requirement holds; the world disagrees. -/
def Miscovered (t : Task) : Prop :=
  S.modelReq t (S.act t) ∧ ¬ S.worldReq t (S.act t)
/-- the formal requirement holds; the intended one fails. -/
def Unfaithful (t : Task) : Prop :=
  S.worldReq t (S.act t) ∧ ¬ S.intended t (S.act t)
/-- dispatch executed the action. -/
def Dispatched (t : Task) : Prop :=
  dispatch (S.modelReq t) (S.act t) (S.cert t) ≠ none

end Setting

namespace Setting
variable {Task Action : Type} (S : Setting Task Action) (frame : List Task)
/-- rateOf Violates. -/
noncomputable def violationRate : Rat := rateOf frame S.Violates
/-- rateOf Unfaithful: how often the specification misses intent. -/
noncomputable def unfaithfulRate : Rat := rateOf frame S.Unfaithful
/-- rateOf Miscovered, written μ. -/
noncomputable def miscoverageRate : Rat := rateOf frame S.Miscovered
/-- rateOf Escaped, written ε. -/
noncomputable def escapeRate : Rat := rateOf frame S.Escaped
end Setting

/-! ## 1.5 Coverage -/

/-- number of scores strictly below a given score. -/
def below (l : List Rat) (x : Rat) : Nat := l.countP (fun y => decide (y < x))

/-- number of draws with fewer than k calibration scores strictly below them. -/
def coveredCount (l : List Rat) (k : Nat) : Nat :=
  l.countP (fun x => decide (below l x < k))

/-- coveredCount divided by the frame size: the probability that a uniformly
    drawn position of the frame is covered. -/
def conformalCoverage (l : List Rat) (k : Nat) : Rat :=
  if l.length = 0 then 0 else (coveredCount l k : Rat) / (l.length : Rat)

/-! ## 1.6 Sample size -/

/-- the normal 95% interval for a rate p over n papers has half-width at most h,
    with 1.96² written as 38416/10000; p must be a rate (pNum ≤ pDen). -/
def HalfWidthWithin (n pNum pDen hNum hDen : Nat) : Prop :=
  pNum ≤ pDen ∧
  38416 * pNum * (pDen - pNum) * (hDen * hDen) ≤ 10000 * (pDen * pDen) * (hNum * hNum) * n

instance (n pNum pDen hNum hDen : Nat) :
    Decidable (HalfWidthWithin n pNum pDen hNum hDen) := by
  unfold HalfWidthWithin; infer_instance

/-- at an observed rate p, the interval's lower end over n papers is at least b;
    false unless b < p, so the Nat subtraction below never truncates. -/
def LowerBoundAbove (n pNum pDen bNum bDen : Nat) : Prop :=
  bNum * pDen < pNum * bDen ∧
  HalfWidthWithin n pNum pDen (pNum * bDen - bNum * pDen) (pDen * bDen)

instance (n pNum pDen bNum bDen : Nat) :
    Decidable (LowerBoundAbove n pNum pDen bNum bDen) := by
  unfold LowerBoundAbove; infer_instance

/-- n is the smallest sample size for which LowerBoundAbove holds. -/
def SampleSizeRule (n pNum pDen bNum bDen : Nat) : Prop :=
  LowerBoundAbove n pNum pDen bNum bDen ∧
  ∀ m, m < n → ¬ LowerBoundAbove m pNum pDen bNum bDen

instance (n pNum pDen bNum bDen : Nat) :
    Decidable (SampleSizeRule n pNum pDen bNum bDen) := by
  unfold SampleSizeRule; infer_instance

/-! ## 1.7 Exact intervals -/

/-- the tail table: entry k of row n counts the ordered draws of n items, with
    replacement, from a frame of g passing and h failing items that pass at
    least k times. -/
def tailRow (g h : Nat) : Nat → List Nat
  | 0 => [1]
  | n + 1 => let r := tailRow g h n
      (List.range (n + 2)).map (fun k => g * r.getD (k - 1) 0 + h * r.getD k 0)

/-- entry k of row n of the tail table. -/
def tailNum (g h n k : Nat) : Nat := (tailRow g h n).getD k 0

/-- all ordered draws of n items, with replacement, from a frame. -/
def draws {α : Type} (l : List α) : Nat → List (List α)
  | 0 => [[]]
  | n + 1 => l.flatMap (fun x => (draws l n).map (x :: ·))

/-- with k of n passing, the exact (Clopper–Pearson) 95% lower bound is at least
    b: the chance of k or more passes at rate b is at most 1/40 (2.5%, one side
    of the two-sided 95% interval); b must be a rate with 0 < bDen. -/
def ExactLowerAbove (n k bNum bDen : Nat) : Prop :=
  0 < bDen ∧ bNum ≤ bDen ∧
  tailNum bNum (bDen - bNum) n k * 40 ≤ bDen ^ n

instance (n k bNum bDen : Nat) : Decidable (ExactLowerAbove n k bNum bDen) := by
  unfold ExactLowerAbove; infer_instance

/-! ## 1.8 Checkers -/

/-- accepts a statement with a certificate. -/
structure Checker where
  Cert  : Prop → Type
  check : (p : Prop) → Cert p → Bool

/-- everything the checker accepts is true. -/
def Checker.Sound (C : Checker) : Prop :=
  ∀ (p : Prop) (c : C.Cert p), C.check p c = true → p

/-- Lean's rule: a certificate for a statement is a proof of it. -/
def leanChecker : Checker := { Cert := fun p => PLift p, check := fun _ _ => true }

/-! ## 1.9 Limits -/

/-- the value of a quantity at each time. -/
def History := Nat → Int

/-! ## 1.10 Trial outcomes -/

/-- a trial's posted primary outcome: the estimate and the ends of its 95% CI,
    signed so that a positive estimate favours the treatment; ratio measures
    (odds, risk and hazard ratios) are recorded on the log scale. -/
structure PostedOutcome where
  est  : Rat
  lo   : Rat
  hi   : Rat
  hlohi : lo < hi

/-- the standard normal CDF by its Taylor series (90 terms, 1/√(2π) to ten
    digits), set to 0 below −6 and to 1 above 6. -/
def normalCdf (x : Rat) : Rat :=
  if x ≤ -6 then 0 else if 6 ≤ x then 1 else
  let c : Rat := 3989422804 / 10000000000
  let rec go : Nat → Rat → Rat → Nat → Rat
    | 0, _, acc, _ => acc
    | k+1, t, acc, n => go k (t * (-(x*x)) / (2 * (n+1))) (acc + t / (2*n+1)) (n+1)
  1/2 + c * go 90 x 0 0

/-- a value rounded to the nearest thousandth. -/
def roundMille (q : Rat) : Rat := ((q * 1000 + 1/2).floor : Int) / 1000

/-- the probability the posted CI implies, read as normal, that the true
    effect favours the treatment: normalCdf of est/se, to the thousandth. It is
    the estimand a prediction is scored against, not an observed probability. -/
def softOutcome (o : PostedOutcome) : Rat :=
  roundMille (normalCdf (o.est / ((o.hi - o.lo) / (392 / 100))))

/-- the expected Brier score of a prediction p when the outcome holds with
    probability q. -/
def expectedBrier (p q : Rat) : Rat := (p - q) ^ 2 + q * (1 - q)

/-- the registry fields that define a similar trial. -/
structure RegistryFields where
  phase        : String
  condition    : String
  intervention : String
  deriving Repr, DecidableEq

/-- two trials are similar when phase, condition class and intervention class
    all agree. -/
def similar (a b : RegistryFields) : Bool :=
  a.phase == b.phase && a.condition == b.condition && a.intervention == b.intervention

/-- a trial's posted two-group analysis of its first primary outcome: the ends of
    the CI and the null value of its measure (1 for a ratio, 0 for a
    difference). -/
structure PostedCI where
  lo    : Rat
  hi    : Rat
  null  : Rat
  deriving Repr, DecidableEq

/-- the posted result excludes the null: the CI lies wholly above or below it. -/
def excludesNull (c : PostedCI) : Bool := decide (c.null < c.lo) || decide (c.hi < c.null)

/-- an earlier trial as recorded: its registry fields and whether its posted
    result excluded the null. -/
structure TrialRecord where
  fields   : RegistryFields
  excluded : Bool
  deriving Repr, DecidableEq

/-- the share of the given records whose result excluded the null (0 when there
    are none). -/
def excludedShare (l : List TrialRecord) : Rat :=
  if l.length = 0 then 0 else ((l.filter (·.excluded)).length : Rat) / l.length

/-- Organum's likelihood that a new trial's result excludes the null: the share
    among earlier similar trials, or among all earlier trials when none is
    similar. -/
def baseRate (earlier : List TrialRecord) (x : RegistryFields) : Rat :=
  let sim := earlier.filter (fun r => similar r.fields x)
  if sim.length = 0 then excludedShare earlier else excludedShare sim

/-- A share of records lies in [0, 1]. -/
theorem excludedShare_unit (l : List TrialRecord) :
    0 ≤ excludedShare l ∧ excludedShare l ≤ 1 := by
  unfold excludedShare
  by_cases hl : l.length = 0
  · simp only [hl, ite_true]; exact ⟨Rat.le_refl, by decide⟩
  · simp only [hl, ite_false]
    have hn : (0 : Rat) < (l.length : Rat) := by
      have : 0 < l.length := Nat.pos_of_ne_zero hl
      exact_mod_cast this
    have hle : ((l.filter (·.excluded)).length : Rat) ≤ (l.length : Rat) := by
      exact_mod_cast List.length_filter_le _ _
    have h0 : (0 : Rat) ≤ ((l.filter (·.excluded)).length : Rat) := by exact_mod_cast Nat.zero_le _
    have hi : (0 : Rat) ≤ (l.length : Rat)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hn)
    simp only [Rat.div_def]
    refine ⟨Rat.mul_nonneg h0 hi, ?_⟩
    have := Rat.mul_le_mul_of_nonneg_right hle hi
    rwa [Rat.mul_inv_cancel _ (Rat.ne_of_gt hn)] at this

/-- Organum's likelihood is a probability. -/
theorem baseRate_unit (earlier : List TrialRecord) (x : RegistryFields) :
    0 ≤ baseRate earlier x ∧ baseRate earlier x ≤ 1 := by
  unfold baseRate
  by_cases h : (earlier.filter (fun r => similar r.fields x)).length = 0
  · simp only [h, ite_true]; exact excludedShare_unit _
  · simp only [h, ite_false]; exact excludedShare_unit _

/-- one step of shrinkage: the share k/n pulled toward a parent rate with weight m,
    (k + m·parent)/(n + m); the parent alone when n + m = 0. -/
def shrinkStep (l : List TrialRecord) (m parent : Rat) : Rat :=
  if (l.length : Rat) + m = 0 then parent
  else (((l.filter (·.excluded)).length : Rat) + m * parent) / ((l.length : Rat) + m)

/-- Organum's shrunk likelihood that a new trial's result excludes the null: from
    the share over all earlier trials, shrink in turn toward the trials of the
    same phase, then also the same condition class, then also the same
    intervention type (the similar trials), each with weight m. -/
def shrunkRate (earlier : List TrialRecord) (x : RegistryFields) (m : Rat) : Rat :=
  let l1 := earlier.filter (fun r => r.fields.phase == x.phase)
  let l2 := l1.filter (fun r => r.fields.condition == x.condition)
  let l3 := earlier.filter (fun r => similar r.fields x)
  shrinkStep l3 m (shrinkStep l2 m (shrinkStep l1 m (excludedShare earlier)))

/-- the number of earlier trials similar to x. -/
def similarCount (earlier : List TrialRecord) (x : RegistryFields) : Nat :=
  (earlier.filter (fun r => similar r.fields x)).length

/-- h is at least the normal 95% half-width of a rate p resting on neff trials:
    1.96² p (1 − p) ≤ h² · neff, with 1.96² written as 38416/10000. It is the
    stated uncertainty of the rate, not a property of any one new trial. -/
def WidthWithin (p neff h : Rat) : Prop := 38416 / 10000 * p * (1 - p) ≤ h ^ 2 * neff

instance (p neff h : Rat) : Decidable (WidthWithin p neff h) := by
  unfold WidthWithin; infer_instance

/-- a model's stated probability for a trial, recorded as an observation, with
    whether the trial's result excluded the null. -/
structure StatedRecord where
  stated   : Rat
  excluded : Bool
  deriving Repr, DecidableEq

/-- the band of a stated probability: 0 for [0, 1/5), 1 for [1/5, 2/5), …, 4 for
    [4/5, 1]. -/
def band (p : Rat) : Nat :=
  if p < 1/5 then 0 else if p < 2/5 then 1 else if p < 3/5 then 2 else if p < 4/5 then 3 else 4

/-- the adjusted likelihood for a new stated probability p: among the fitting
    records whose stated probability lies in p's band, (excluded + 1)/(count + 2).
    It measures how often such answers came true, on records other than the
    ones it is scored on. -/
def adjusted (fit : List StatedRecord) (p : Rat) : Rat :=
  let l := fit.filter (fun r => band r.stated == band p)
  (((l.filter (·.excluded)).length : Rat) + 1) / ((l.length : Rat) + 2)

/-- the frame a model's stated answers come from: the model version, the prompt
    (by hash), the rule that makes the record it sees, the kind of trial, the
    outcome rule, and whether the model said it recognised the trial. A measured
    reliability is a rate over one frame and is used only within it. -/
structure StatedFrame where
  model      : String
  prompt     : String
  record     : String
  trials     : String
  outcome    : String
  recognised : Bool
  deriving Repr, DecidableEq

/-- a stated answer recorded with its frame. -/
structure FramedRecord where
  frame    : StatedFrame
  stated   : Rat
  excluded : Bool
  deriving Repr, DecidableEq

/-- the adjusted likelihood within frame f: `adjusted` over the fitting records
    of frame f only, so records of another frame never enter it. -/
def adjustedIn (f : StatedFrame) (fit : List FramedRecord) (p : Rat) : Rat :=
  adjusted ((fit.filter (fun r => r.frame == f)).map (fun r => ⟨r.stated, r.excluded⟩)) p

/-- the Brier score of a prediction p against a binary outcome. -/
def brier (p : Rat) (y : Bool) : Rat := (p - if y then 1 else 0) ^ 2

/-- the mean Brier score of predictions on scored records (0 when there are none). -/
def meanBrier (l : List (Rat × Bool)) : Rat :=
  if l.length = 0 then 0 else (l.map (fun x => brier x.1 x.2)).sum / l.length

/-! ## 1.10b Selecting drug arms (Fig. 2(b)) -/

/-- a drug arm of a trial against its comparator arm, as recorded (one row of
    benchmarks/fig2b/tables.py). `improvement` is the arm's value minus the
    comparator's, signed so that positive is better by the outcome family's rule.
    An unknown record is `none`. -/
structure ArmRecord where
  id          : String
  family      : String
  improvement : Rat
  favours     : Option Bool
  detected    : Option Bool
  ciLo        : Option Rat
  ciHi        : Option Rat
  saeRate     : Option Rat
  compSaeRate : Option Rat
  /-- share of the arm with any non-serious adverse event. -/
  otherAeRate : Option Rat
  /-- the arm's posted non-serious event table, restricted to the named events
      used in tasks (term, share of the arm); `none` when the arm has no table. -/
  events      : Option (List (String × Rat))
  /-- the trial's reporting threshold: an event not listed affected less than this share. -/
  aeThreshold : Option Rat
  /-- the comparator arm is an active drug, not a placebo. -/
  activeComp  : Bool
  /-- the trial's structured age limits in years; `none` = no limit. -/
  minAge      : Option Rat
  maxAge      : Option Rat
  /-- the latest time point of the outcome, in weeks; `none` when it names no fixed time. -/
  weeks       : Option Rat
  /-- the improvement on the family's second measure in the same trial, signed by its rule. -/
  second      : Option Rat
  /-- the arm's and the comparator arm's active drugs, as one normalised key each
      (benchmarks/fig2b/tables.py `drug_key`; "" for a placebo). -/
  drug        : String
  compDrug    : String
  deriving Repr, DecidableEq

namespace ArmRecord

/-- shown to work: the posted 95% CI against the comparator excludes the null and
    the arm's own value is the better one. Unknown counts as not shown. -/
def works (a : ArmRecord) : Bool := a.favours == some true

/-- an effect was detected (95% CI excludes the null), in either direction. -/
def detects (a : ArmRecord) : Bool := a.detected == some true

/-- no effect detected: the posted 95% CI includes the null. Unknown is not this. -/
def noneDetected (a : ArmRecord) : Bool := a.detected == some false

/-- serious adverse events in at most a share t of the arm; unknown fails. -/
def saeAtMost (t : Rat) (a : ArmRecord) : Bool :=
  match a.saeRate with | some r => decide (r ≤ t) | none => false

/-- serious adverse events no more frequent than in the comparator arm plus d;
    unknown fails. -/
def saeNoWorseThan (d : Rat) (a : ArmRecord) : Bool :=
  match a.saeRate, a.compSaeRate with
  | some r, some c => decide (r ≤ c + d) | _, _ => false

/-- the arm's rate of serious adverse events is recorded. -/
def saeKnown (a : ArmRecord) : Bool := a.saeRate.isSome

/-- the posted 95% CI against the comparator is no wider than w; unknown fails. -/
def ciWithin (w : Rat) (a : ArmRecord) : Bool :=
  match a.ciLo, a.ciHi with | some l, some h => decide (h - l ≤ w) | _, _ => false

/-- the whole posted 95% CI of a difference lies within ±m: equivalence. -/
def equivalentWithin (m : Rat) (a : ArmRecord) : Bool :=
  match a.ciLo, a.ciHi with | some l, some h => decide (-m ≤ l) && decide (h ≤ m) | _, _ => false

/-- the improvement is at least m. -/
def improvesBy (m : Rat) (a : ArmRecord) : Bool := decide (m ≤ a.improvement)

/-- the arm's rate of any non-serious adverse event is recorded. -/
def otherAeKnown (a : ArmRecord) : Bool := a.otherAeRate.isSome

/-- the posted 95% CI against the comparator is recorded. -/
def ciKnown (a : ArmRecord) : Bool := a.ciLo.isSome && a.ciHi.isSome

/-- the named event affected at most a share x of the arm: its listed share is at
    most x, or it is not listed and the trial's threshold is at most x. An arm with
    no event table fails. -/
def aeAtMost (term : String) (x : Rat) (a : ArmRecord) : Bool :=
  match a.events with
  | none => false
  | some es => match es.lookup term with
    | some r => decide (r ≤ x)
    | none => match a.aeThreshold with | some t => decide (t ≤ x) | none => false

/-- compared with an active drug, not a placebo. -/
def activeComparator (a : ArmRecord) : Bool := a.activeComp

/-- the trial admitted patients aged y. -/
def admitsAge (y : Rat) (a : ArmRecord) : Bool :=
  (match a.minAge with | some m => decide (m ≤ y) | none => true) &&
  (match a.maxAge with | some m => decide (y ≤ m) | none => true)

/-- the outcome was measured at a fixed time no later than n weeks. -/
def measuredWithin (n : Rat) (a : ArmRecord) : Bool :=
  match a.weeks with | some w => decide (w ≤ n) | none => false

/-- the improvement on the second measure is at least y; unknown fails. -/
def secondAtLeast (y : Rat) (a : ArmRecord) : Bool :=
  match a.second with | some s => decide (y ≤ s) | none => false

/-- the comparator arm's serious adverse event rate is recorded. -/
def compSaeKnown (a : ArmRecord) : Bool := a.compSaeRate.isSome

/-- the comparator arm had serious adverse events in at most a share x; unknown fails. -/
def compSaeAtMost (x : Rat) (a : ArmRecord) : Bool :=
  match a.compSaeRate with | some c => decide (c ≤ x) | none => false

/-- shown to beat an active comparator drug that is itself shown, in a placebo-
    controlled record of the pool under the same drug key, to work. -/
def beatsProvenActive (pool : List ArmRecord) (a : ArmRecord) : Bool :=
  a.activeComp && a.works &&
  pool.any (fun b => b.drug == a.compDrug && !b.activeComp && b.works)

/-- scores to rank arms by (larger is better for the goal). -/
def bigger (a : ArmRecord) : Rat := a.improvement
def smaller (a : ArmRecord) : Rat := -a.improvement
def lowSae (a : ArmRecord) : Rat := -(a.saeRate.getD 0)
def lowOtherAe (a : ArmRecord) : Rat := -(a.otherAeRate.getD 0)
def narrow (a : ArmRecord) : Rat :=
  match a.ciLo, a.ciHi with | some l, some h => l - h | _, _ => 0
/-- minus the excess of serious adverse events over the comparator (drug rate
    minus comparator rate); 0 when either is unknown. -/
def lowExcessSae (a : ArmRecord) : Rat := -(a.saeRate.getD 0 - a.compSaeRate.getD 0)
/-- the size of the posted interval's end nearest no difference: the smallest
    effect the interval allows, for an interval of a difference that excludes 0. -/
def worstCase (a : ArmRecord) : Rat :=
  match a.ciLo, a.ciHi with
  | some l, some h => min (if l < 0 then -l else l) (if h < 0 then -h else h)
  | _, _ => 0

end ArmRecord

/-- a picked arm meets "the arm with the highest score s among those that pass P":
    it is in the pool, passes P, and no arm of the pool that passes P scores higher. -/
def pickBest (pool : List ArmRecord) (P : ArmRecord → Bool) (s : ArmRecord → Rat) (a : ArmRecord) : Bool :=
  pool.contains a && P a && pool.all (fun b => !P b || decide (s b ≤ s a))

/-- a picked arm meets "any arm that passes P". -/
def pickAny (pool : List ArmRecord) (P : ArmRecord → Bool) (a : ArmRecord) : Bool :=
  pool.contains a && P a

/-- the arm of the pool with a given id, by `pickBest`; an unknown id fails. -/
def pickBestId (pool : List ArmRecord) (P : ArmRecord → Bool) (s : ArmRecord → Rat) (i : String) : Bool :=
  match pool.find? (·.id == i) with | some a => pickBest pool P s a | none => false

/-- a list of ids meets "the k records of the pool with the highest score s": it
    names min k (length pool) distinct records of the pool, and no record left out
    scores higher than a record named. -/
def topKMeets (pool : List ArmRecord) (s : ArmRecord → Rat) (k : Nat) (ids : List String) : Bool :=
  ids.length == min k pool.length && ids.eraseDups.length == ids.length &&
  ids.all (fun i => pool.any (·.id == i)) &&
  pool.all (fun b => ids.contains b.id ||
    ids.all (fun i => match pool.find? (·.id == i) with
      | some a => decide (s b ≤ s a) | none => false))

/-- the arm of the pool with a given id, by `pickAny`; an unknown id fails. -/
def pickAnyId (pool : List ArmRecord) (P : ArmRecord → Bool) (i : String) : Bool :=
  match pool.find? (·.id == i) with | some a => pickAny pool P a | none => false

/-- a picked arm meets "the arm with the largest improvement among those that pass
    P": it is in the pool, passes P, and no arm of the pool that passes P improves
    more. -/
def pickMeets (pool : List ArmRecord) (P : ArmRecord → Bool) (a : ArmRecord) : Bool :=
  pool.contains a && P a && pool.all (fun b => !P b || decide (b.improvement ≤ a.improvement))

/-- a picked arm meets "the smallest improvement among those that pass P". -/
def pickMeetsSmallest (pool : List ArmRecord) (P : ArmRecord → Bool) (a : ArmRecord) : Bool :=
  pool.contains a && P a && pool.all (fun b => !P b || decide (a.improvement ≤ b.improvement))

/-- a picked arm meets "the lowest rate of serious adverse events among those that
    pass P": its rate is known and no arm that passes P has a known lower rate. -/
def pickMeetsLowestSae (pool : List ArmRecord) (P : ArmRecord → Bool) (a : ArmRecord) : Bool :=
  pool.contains a && P a &&
  match a.saeRate with
  | none => false
  | some r => pool.all (fun b => !P b || match b.saeRate with | some q => decide (r ≤ q) | none => true)

/-- a returned list of ids meets "return every arm of the pool that passes P": it
    names exactly those arms. -/
def setMeets (pool : List ArmRecord) (P : ArmRecord → Bool) (s : List String) : Bool :=
  s.all (fun i => (pool.filter P).any (·.id == i)) && (pool.filter P).all (fun b => s.contains b.id)

/-- abstaining is right exactly when no arm of the pool passes P. -/
def abstainRight (pool : List ArmRecord) (P : ArmRecord → Bool) : Bool := !(pool.any P)

/-- a trial whose result is hidden, with Organum's certified prediction from
    Fig. 2(a) (benchmarks/runs/fig2a-retest): `p` = shrunkRate of the primary
    result excluding the null, `similar` = similarCount, `half` = a half-width
    with WidthWithin p (similar + 50) half. -/
structure PredRecord where
  id      : String
  p       : Rat
  similar : Nat
  half    : Rat
  deriving Repr, DecidableEq

namespace PredRecord
/-- the predicted chance is at least q. -/
def atLeast (q : Rat) (t : PredRecord) : Bool := decide (q ≤ t.p)
/-- the prediction rests on at least k similar earlier trials. -/
def basedOn (k : Nat) (t : PredRecord) : Bool := decide (k ≤ t.similar)
/-- the prediction's 95% half-width is at most h. -/
def narrowerThan (h : Rat) (t : PredRecord) : Bool := decide (t.half ≤ h)
end PredRecord

/-- a picked trial meets "the most likely among those that pass P". -/
def pickMostLikelyId (pool : List PredRecord) (P : PredRecord → Bool) (i : String) : Bool :=
  match pool.find? (·.id == i) with
  | some a => P a && pool.all (fun b => !P b || decide (b.p ≤ a.p))
  | none => false

/-- a list of ids names exactly the trials of the pool that pass P. -/
def setMeetsPred (pool : List PredRecord) (P : PredRecord → Bool) (s : List String) : Bool :=
  s.all (fun i => (pool.filter P).any (·.id == i)) && (pool.filter P).all (fun b => s.contains b.id)

/-- abstaining is right exactly when no trial of the pool passes P. -/
def abstainRightPred (pool : List PredRecord) (P : PredRecord → Bool) : Bool := !(pool.any P)

/-! ## 1.11 The connected chain -/

/-- a Setting whose formal requirement on an action is the statement of the
    FormalizedClaim backing that action, so an action with no claim cannot be
    certified and dispatch abstains; the checks' verdict is recorded per claim,
    and each task records its posted outcome and its execution log (true =
    passed, held, ran). -/
structure Chain (Task Action : Type) extends Setting Task Action where
  claimOf : Task → Action → Option FormalizedClaim
  states  : ∀ t a c, claimOf t a = some c → (c.statement ↔ modelReq t a)
  backed  : ∀ t a, modelReq t a → ∃ c, claimOf t a = some c
  checks  : FormalizedClaim → Bool
  outcome : Task → Bool
  logged  : Task → Bool

namespace Chain
variable {Task Action : Type} (C : Chain Task Action) (frame : List Task)

/-- whether a task passed: the checks' verdict on the claim backing its action;
    a task with no claim has nothing to fail. -/
def passes (t : Task) : Bool :=
  match C.claimOf t (C.act t) with
  | some c => C.checks c
  | none => true

/-- the tasks of a frame whose action is backed by a claim. -/
def claimed : List Task := frame.filter (fun t => (C.claimOf t (C.act t)).isSome)
/-- rateOf claimed tasks whose claim failed the checks. -/
noncomputable def failRate : Rat := rateOf (C.claimed frame) (fun t => C.passes t = false)
/-- rateOf tasks where the world model says the requirement holds and the
    recorded outcome failed. -/
noncomputable def recordedMissRate : Rat :=
  rateOf frame (fun t => C.modelReq t (C.act t) ∧ C.outcome t = false)
/-- rateOf tasks logged as run although dispatch abstained. -/
noncomputable def recordedEscapeRate : Rat :=
  rateOf frame (fun t => C.logged t = true ∧
    dispatch (C.modelReq t) (C.act t) (C.cert t) = none)
/-- whether a task passed the checks and the audit judged its claim not
    faithful, given the audit's verdict per task (true = judged faithful). -/
def judgedFalselyAccepted (judge : Task → Bool) (t : Task) : Bool :=
  C.passes t && !judge t
/-- rateOf claimed tasks whose claim passed the checks and was judged not
    faithful. -/
noncomputable def judgedFalseAcceptRate (judge : Task → Bool) : Rat :=
  rateOf (C.claimed frame) (fun t => C.judgedFalselyAccepted judge t = true)
/-- the records show a violation: the log says the action ran, and the records
    do not show the intended requirement met, which needs the posted outcome to
    have held and the audit to have judged the backing claim faithful. -/
def recordedViolates (judge : Task → Bool) (t : Task) : Prop :=
  C.logged t = true ∧ ¬ (C.outcome t = true ∧ judge t = true)
/-- rateOf recordedViolates. -/
noncomputable def recordedViolationRate (judge : Task → Bool) : Rat :=
  rateOf frame (C.recordedViolates judge)
end Chain

/-! ## 1.12 Further words -/

/-- the quote of the source that a Lean statement's word, number or relation
    comes from lies in the paper's text at the stated offsets. -/
def sourceSpan (s : SourceSpan) (text : String) : Prop :=
  s.start ≤ s.stop ∧ s.stop ≤ text.length ∧
    ((text.drop s.start).take (s.stop - s.start)).toString = s.text

/-- an LLM from another model family that scores records against the source; its
    verdicts count only once it has passed the planted-error check, which it
    passes when it catches every planted error. -/
structure judge where
  model  : String
  family : String
  check  : Block

/-- a faithfulness verdict given by the claim's author, a direct observation;
    future grounding, not measured here. -/
structure authorConfirmation where
  claim    : FormalizedClaim
  author   : String
  faithful : Bool

/-! ## 1.13 Readers over time, library size and author checks -/

/-- the enforcement premise, stated as a definition: every executed task went
    through the dispatch and received a certified action. It is a property of
    the deployment, not of the logic, and nothing here proves it. -/
def Enforced {Task Action : Type} (S : Setting Task Action) : Prop :=
  ∀ t, S.executed t → S.Dispatched t

namespace Lewis2026

/-! ## 1.14 Text records -/

/-- a text observation: a built-in string with the same provenance fields as a
    numeric block. -/
structure TextRecord where
  id      : String
  frame   : Frame
  text    : String
  gen     : Gen
  sel     : Sel
  incl    : Incl
  warrant : Warrant
  tier    : Tier
  intake  : Intake

/-! # Part 2. Observations -/

/-- how this paper's entries came in: formalised by its author from the paper's
    text. `source` becomes the lake hash of the frozen text at release. -/
def paperIntake : Intake :=
  { source := "none", entered := "2026-12-19", route := "manual", submitter := "Daesere" }

/-! ## 2.1 Declared frames of the evaluation -/

/-- The pre-registered size of the OpenAlex sample. -/
def openAlexSampleSize : Nat := 114

/-! ## 2.2 Illustrations (toy numbers, not data) -/

/-- Frame of the toy illustration. -/
def toyFrame : Frame :=
  { name := "toy", query := "illustration only", asOf := "2026-12-15" }

/-- A toy block of ten band gaps in meV. -/
def toyBlock : Block :=
  { id := "toy-1", frame := toyFrame, unit := "meV",
    gen := .observational, sel := .convenience, incl := .published,
    warrant := .recorded, tier := .latexSource,
    intake := paperIntake,
    obs := [⟨1210, 0⟩, ⟨1350, 0⟩, ⟨980, 0⟩, ⟨1400, 0⟩, ⟨1120, 0⟩,
            ⟨1290, 0⟩, ⟨1005, 0⟩, ⟨1330, 0⟩, ⟨1180, 0⟩, ⟨1260, 0⟩] }

/-- Frame of the toy trial chain. -/
def toyTrialFrame : Frame :=
  { name := "toy-trials", query := "illustration only", asOf := "2026-12-15" }

/-- A toy randomised arm, observed at time 20. -/
def trialArm (id : String) (vals : List Rat) : Block :=
  { id := id, frame := toyTrialFrame, unit := "responder (1) / not (0)",
    gen := .randomized 1 2, sel := .randomFromFrame "toy-trials",
    incl := .preregistered, warrant := .recorded, tier := .structured,
    intake := paperIntake,
    obs := vals.map (fun v => ⟨v, 20⟩) }

/-- The toy treated arm. -/
def treated : Block := trialArm "toy-T" [1, 1, 0, 1, 1, 0, 1, 1]
/-- The toy control arm. -/
def control : Block := trialArm "toy-C" [0, 1, 0, 0, 1, 0, 0, 1]

/-! ## 2.3 Cited records (warrant asserted: values as the cited papers report them) -/

/-- A block of values as a cited paper reports them. -/
def citedBlock (id frameName unit : String) (vals : List Rat) : Block :=
  { id := id,
    frame := { name := frameName, query := "as reported in the cited paper",
               asOf := "checked 2026-12-15" },
    unit := unit, gen := .unknown, sel := .unknown, incl := .published,
    warrant := .asserted, tier := .pdfConverted,
    intake := paperIntake,
    obs := vals.map (fun v => ⟨v, 0⟩) }

/-- [claimant: KalshiBench (arXiv 2512.16030)] KalshiBench: stated confidence of
    the evaluated models (range ends, as shares). -/
def kalshiStated : Block := citedBlock "kalshibench-stated" "KalshiBench (arXiv 2512.16030)" "share" [0.74, 0.82]
/-- [claimant: KalshiBench (arXiv 2512.16030)] KalshiBench: accuracy of the same
    models (range ends, as shares). -/
def kalshiAccuracy : Block := citedBlock "kalshibench-accuracy" "KalshiBench (arXiv 2512.16030)" "share" [0.64, 0.69]
/-! ## 2.4 Illustrations of the design arguments (toy, not data) -/

/-- The first of two records of one quantity that disagree. -/
def readingA : Obs := ⟨5, 0⟩
/-- The second of two disagreeing records. -/
def readingB : Obs := ⟨6, 0⟩

/-! # Part 3. Claims -/

/-! ## 3.1 Records -/

/-- At least 9/10 of the toy block is at or above 1000 meV. -/
theorem toy_fraction : FractionAtLeast toyBlock 1000 9 10 := by decide

/-- An illustration, not data: a registry reports 100 Phase 3 trials in a class, 40 of which met
    their primary outcome, stored as a core `Record` so that a certificate lists it. -/
def phase3Record : Record (List Bool) :=
  { value := List.replicate 40 true ++ List.replicate 60 false, intake := paperIntake }

/-- 40 of the 100 illustrative trials met their primary outcome. -/
theorem phase3_success_count : (phase3Record.value.filter id).length = 40 := by decide

/-! ## 3.2 Labels -/

/-- The cited blocks record no generation, so they support only "the source
    reported these values". -/
theorem cited_report_only : ReportOnly kalshiStated ∧ ReportOnly kalshiAccuracy :=
  ⟨rfl, rfl⟩

/-! ## 3.3 Dispatch -/

/-- The dispatch returns the requested action under the requested requirement. -/
theorem dispatch_faithful {Action : Type} (req : Requirement Action) (a : Action)
    (cert : Option (PLift (req a))) (ca : CertifiedAction Action)
    (h : dispatch req a cert = some ca) :
    ca.action = a ∧ ca.requirement = req := by
  cases cert with
  | none => simp only [dispatch, reduceCtorEq] at h
  | some p => simp only [dispatch, Option.some.injEq] at h; subst h; exact ⟨rfl, rfl⟩

/-- If the dispatch executes, the action meets the requirement. -/
theorem dispatch_sound {Action : Type} (req : Requirement Action) (a : Action)
    (cert : Option (PLift (req a))) (ca : CertifiedAction Action)
    (h : dispatch req a cert = some ca) : req a := by
  obtain ⟨ha, hr⟩ := dispatch_faithful req a cert ca h
  have := ca.certificate
  rw [ha, hr] at this
  exact this

/-! ## 3.4 Risk -/

/-- Every violation is an escape, a miscoverage or an unfaithful spec. -/
theorem violation_cases {Task Action : Type} (S : Setting Task Action)
    (t : Task) (hv : S.Violates t) :
    S.Escaped t ∨ S.Miscovered t ∨ S.Unfaithful t := by
  obtain ⟨hex, hni⟩ := hv
  cases hd : dispatch (S.modelReq t) (S.act t) (S.cert t) with
  | none => exact Or.inl ⟨hex, hd⟩
  | some ca =>
    have hm : S.modelReq t (S.act t) := dispatch_sound _ _ _ ca hd
    apply Or.inr
    by_cases hw : S.worldReq t (S.act t)
    · exact Or.inr ⟨hw, hni⟩
    · exact Or.inl ⟨hm, hw⟩

open Classical in
/-- Union bound by counting. -/
theorem count_union_le {α : Type} (l : List α) (P Q R S : α → Prop)
    (h : ∀ x, P x → Q x ∨ R x ∨ S x) :
    count l P ≤ count l Q + count l R + count l S := by
  unfold count
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.countP_cons]
    by_cases hp : P x
    · have := h x hp
      by_cases hq : Q x <;> by_cases hr : R x <;> by_cases hs : S x <;>
        simp_all <;> omega
    · simp only [hp, decide_false]
      by_cases hq : Q x <;> by_cases hr : R x <;> by_cases hs : S x <;>
        simp_all <;> omega

/-- The risk bound. Over a finite frame of tasks, violations are at most
    unfaithful + miscovered + escaped. Divided by the frame size: P(violation) ≤
    unfaithful rate + μ + ε. -/
theorem risk_bound {Task Action : Type} (S : Setting Task Action)
    (frame : List Task) (kF kA kE : Nat)
    (hF : count frame S.Unfaithful ≤ kF)
    (hA : count frame S.Miscovered ≤ kA)
    (hE : count frame S.Escaped ≤ kE) :
    count frame S.Violates ≤ kF + kA + kE := by
  have := count_union_le frame S.Violates S.Escaped S.Miscovered S.Unfaithful
    (fun t ht => violation_cases S t ht)
  omega

/-- The risk bound as rates: violationRate ≤ unfaithfulRate + μ + ε. -/
theorem risk_bound_rate {Task Action : Type} (S : Setting Task Action)
    (frame : List Task) :
    S.violationRate frame ≤
      S.unfaithfulRate frame + S.miscoverageRate frame + S.escapeRate frame := by
  have h := count_union_le frame S.Violates S.Escaped S.Miscovered S.Unfaithful
    (fun t ht => violation_cases S t ht)
  unfold Setting.violationRate Setting.unfaithfulRate Setting.miscoverageRate
    Setting.escapeRate rateOf
  by_cases hl : frame.length = 0
  · simp only [hl, ite_true, Rat.add_zero]; exact Rat.le_refl
  · simp only [hl, ite_false]
    have hn : (0 : Rat) < (frame.length : Rat) := by
      have : 0 < frame.length := Nat.pos_of_ne_zero hl
      exact_mod_cast this
    have hc : (count frame S.Violates : Rat) ≤
        (count frame S.Unfaithful : Rat) + (count frame S.Miscovered : Rat) +
        (count frame S.Escaped : Rat) := by
      have : count frame S.Violates ≤
          count frame S.Unfaithful + count frame S.Miscovered + count frame S.Escaped := by
        omega
      exact_mod_cast this
    have hi : (0 : Rat) ≤ (frame.length : Rat)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hn)
    simp only [Rat.div_def]
    rw [← Rat.add_mul, ← Rat.add_mul]
    exact Rat.mul_le_mul_of_nonneg_right hc hi

open Classical in
/-- A proposition no item satisfies has rate 0. -/
theorem rateOf_none {α : Type} (l : List α) (P : α → Prop) (h : ∀ x, ¬ P x) :
    rateOf l P = 0 := by
  have hc : count l P = 0 := by
    unfold count
    induction l with
    | nil => simp
    | cons x xs ih => simp [h x, ih]
  unfold rateOf; rw [hc]; split <;> simp [Rat.div_def]

/-- When the requirement is a reviewed one, with no unfaithful task in the frame,
    a violation needs a miscoverage or an escape. -/
theorem risk_bound_reviewed {Task Action : Type} (S : Setting Task Action)
    (frame : List Task) (kA kE : Nat)
    (hF : count frame S.Unfaithful = 0)
    (hA : count frame S.Miscovered ≤ kA)
    (hE : count frame S.Escaped ≤ kE) :
    count frame S.Violates ≤ kA + kE := by
  have := risk_bound S frame 0 kA kE (by omega) hA hE
  omega

/-! ## 3.5 Coverage -/

theorem below_perm {l₁ l₂ : List Rat} (h : l₁.Perm l₂) (x : Rat) :
    below l₁ x = below l₂ x := h.countP_eq _

theorem coveredCount_perm {l₁ l₂ : List Rat} (h : l₁.Perm l₂) (k : Nat) :
    coveredCount l₁ k = coveredCount l₂ k := by
  unfold coveredCount
  rw [h.countP_eq]
  apply List.countP_congr
  intro x _
  simp [below_perm h x]

/-- For a list sorted in descending order. -/
theorem coveredCount_sorted (k : Nat) :
    ∀ l : List Rat, l.Pairwise (fun a b => b ≤ a) →
      min k l.length ≤ coveredCount l k
  | [], _ => by simp [coveredCount]
  | a :: t, hs => by
    rw [List.pairwise_cons] at hs
    obtain ⟨hmax, ht⟩ := hs
    have ih := coveredCount_sorted k t ht
    have hsame : t.countP (fun x => decide (below (a :: t) x < k)) =
        t.countP (fun x => decide (below t x < k)) := by
      apply List.countP_congr
      intro x hx
      have hxa : ¬ a < x := Rat.not_lt.mpr (hmax x hx)
      have hb : below (a :: t) x = below t x := by
        unfold below
        rw [List.countP_cons]
        simp [hxa]
      rw [hb]
    have hcons : coveredCount (a :: t) k =
        coveredCount t k + (if below (a :: t) a < k then 1 else 0) := by
      unfold coveredCount
      rw [List.countP_cons, hsame]
      simp
    have hba : below (a :: t) a ≤ t.length := by
      unfold below
      rw [List.countP_cons]
      simp only [Rat.lt_irrefl, decide_false]
      have := @List.countP_le_length _ (fun y => decide (y < a)) t
      simp at this ⊢
      omega
    rw [hcons]
    simp only [List.length_cons]
    by_cases hk : k ≤ t.length
    · have : min k t.length = k := Nat.min_eq_left hk
      have : min k (t.length + 1) = k := Nat.min_eq_left (by omega)
      split <;> omega
    · have h1 : below (a :: t) a < k := by omega
      have : min k t.length = t.length := Nat.min_eq_right (by omega)
      simp only [h1, ite_true]
      omega

/-- Finite-frame leave-one-out coverage: of the m equally likely draws, at
    least min k m are covered. -/
theorem coverage_within_frame (scores : List Rat) (k : Nat) :
    min k scores.length ≤ coveredCount scores k := by
  let le : Rat → Rat → Bool := fun a b => decide (b ≤ a)
  have hp := List.mergeSort_perm scores le
  have hs : (scores.mergeSort le).Pairwise (fun a b => b ≤ a) := by
    have := List.pairwise_mergeSort (le := le)
      (by intro a b c h1 h2; simp [le] at *; exact Rat.le_trans h2 h1)
      (by intro a b; rcases Rat.le_total (a := a) (b := b) with h | h <;> simp [le, h]) scores
    exact this.imp (by intro a b h; simpa [le] using h)
  rw [← coveredCount_perm hp, ← hp.length_eq]
  exact coveredCount_sorted k _ hs

/-- Probability form: for a uniformly drawn position, coverage is at least
    min(k, m)/m. -/
theorem coverage_prob (scores : List Rat) (k : Nat) (h : scores ≠ []) :
    ((min k scores.length : Nat) : Rat) / scores.length ≤ conformalCoverage scores k := by
  have hc := coverage_within_frame scores k
  have hl : scores.length ≠ 0 := by simpa using h
  unfold conformalCoverage
  simp only [hl, ite_false]
  have hn : (0 : Rat) < (scores.length : Rat) := by
    have : 0 < scores.length := Nat.pos_of_ne_zero hl
    exact_mod_cast this
  have hc' : ((min k scores.length : Nat) : Rat) ≤ (coveredCount scores k : Rat) := by
    exact_mod_cast hc
  have hi : (0 : Rat) ≤ (scores.length : Rat)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hn)
  simp only [Rat.div_def]
  exact Rat.mul_le_mul_of_nonneg_right hc' hi

/-! ## 3.6 The paper's own numbers -/

/-- the sample size at which the normal approximation first gives a lower 95%
    bound of 90% at an observed 95%; kept as an approximation, the exact rule
    (`exact_sample_size_114`) sets the pre-registered size. -/
def normalApproxSize : Nat := 73

/-- 73 is the smallest sample whose normal lower 95% bound is at least 90% at
    an observed 95%. -/
theorem sample_size_73 : SampleSizeRule normalApproxSize 19 20 9 10 := by
  unfold normalApproxSize; decide

/-! ## 3.7 Exact intervals -/

/-- (faithfulness target) At 114 claims, the exact 95% lower bound clears 75%
    from 95 faithful claims, not from 94. -/
theorem faithful_threshold_114 :
    ¬ ExactLowerAbove openAlexSampleSize 94 3 4 ∧ ExactLowerAbove openAlexSampleSize 95 3 4 := by
  unfold openAlexSampleSize; decide +kernel

/-- (compile-rate target) At 114 papers, the exact 95% lower bound clears 80%
    from 100 passes, not from 99. -/
theorem exact_threshold_114 :
    ¬ ExactLowerAbove openAlexSampleSize 99 4 5 ∧ ExactLowerAbove openAlexSampleSize 100 4 5 := by
  unfold openAlexSampleSize; decide +kernel

/-- Pre-registered size: at an observed 95% (rounded up), the exact lower
    bound first clears 90% at 114 papers. -/
theorem exact_sample_size_114 :
    ExactLowerAbove 114 ((19 * 114 + 19) / 20) 9 10 ∧
    ∀ m, m < 114 → ¬ ExactLowerAbove m ((19 * m + 19) / 20) 9 10 := by
  decide +kernel

/-! ## 3.8 A sound checker -/

/-- Lean's rule is sound by construction: a certificate is a proof. -/
theorem lean_checker_sound : leanChecker.Sound := fun _ c _ => c.down

/-! ## 3.9 Why observations are definitions and why no sorry -/

/-- Assumed, as axioms or as hypotheses, two conflicting records prove anything. -/
theorem conflict_as_axioms_explodes (x : Int) (h₁ : x = 5) (h₂ : x = 6) (P : Prop) : P :=
  absurd (h₁.symm.trans h₂) (by decide)

/-- Held as definitions, the same conflict is one false proposition and proves
    nothing else. -/
theorem conflict_as_defs_is_false : readingA.value ≠ readingB.value := by decide

/-- A recorded statement that is true is not pollution. -/
theorem pollution_needs_false (recorded actual : Prop) (h : actual) :
    ¬ Pollution recorded actual := fun hp => hp.2 h

/-! ## 3.10 Why the frame, the draw and pre-registration matter -/

/-- An adversarial draw breaks coverage: uniformly at least 9 of 10 draws are
    covered, but the draw with the largest score is not. -/
theorem adversarial_draw_uncovered :
    min 9 10 ≤ coveredCount [1, 2, 3, 4, 5, 6, 7, 8, 9, 10] 9 ∧
    ¬ (below [1, 2, 3, 4, 5, 6, 7, 8, 9, 10] 10 < 9) := by
  decide

/-! ## 3.11 Limits as theorems -/

theorem le_sum_of_mem : ∀ (l : List Nat) (y : Nat), y ∈ l → y ≤ l.sum
  | [], _, h => absurd h (by simp)
  | a :: t, y, h => by
    simp only [List.mem_cons] at h
    simp only [List.sum_cons]
    rcases h with rfl | h
    · omega
    · have := le_sum_of_mem t y h; omega

open Classical in
/-- The faithfulness proxy is necessarily imperfect: for every meaning P and
    every finite list of tested cases (observed data and alterations), some
    other predicate agrees with P on every tested case and differs elsewhere. So
    faithfulness is measured, not proved. -/
theorem tests_cannot_settle_faithfulness (P : Nat → Prop) (tested : List Nat) :
    ∃ Q : Nat → Prop, (∀ x ∈ tested, (Q x ↔ P x)) ∧ ∃ x, ¬ (Q x ↔ P x) := by
  refine ⟨fun x => if x ∈ tested then P x else ¬ P x, ?_, tested.sum + 1, ?_⟩
  · intro x hx; simp [hx]
  · have hn : tested.sum + 1 ∉ tested := by
      intro h; have := le_sum_of_mem tested _ h; omega
    simp only [hn, ite_false]
    by_cases hp : P (tested.sum + 1) <;> simp [hp]

/-- The future is not fixed by the past: for every history and time T, another
    history agrees before T and differs at T. -/
theorem future_not_determined (w : History) (T : Nat) :
    ∃ w' : History, (∀ t, t < T → w' t = w t) ∧ w' T ≠ w T := by
  refine ⟨fun t => if t < T then w t else w t + 1, ?_, ?_⟩
  · intro t ht; simp [ht]
  · simp only [Nat.lt_irrefl, ite_false]; omega

/-! ## 3.12 The connected chain -/

open Classical in
/-- count is monotone in the proposition. -/
theorem count_mono {α : Type} (l : List α) (P Q : α → Prop) (h : ∀ x, P x → Q x) :
    count l P ≤ count l Q := by
  unfold count
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.countP_cons]
    by_cases hp : P x
    · have hq := h x hp; simp [hp, hq]; omega
    · by_cases hq : Q x <;> simp [hp, hq] <;> omega

/-- rateOf is monotone in the proposition. -/
theorem rateOf_mono {α : Type} (l : List α) (P Q : α → Prop) (h : ∀ x, P x → Q x) :
    rateOf l P ≤ rateOf l Q := by
  have hc := count_mono l P Q h
  unfold rateOf
  by_cases hl : l.length = 0
  · simp only [hl, ite_true]; exact Rat.le_refl
  · simp only [hl, ite_false]
    have hn : (0 : Rat) < (l.length : Rat) := by
      have : 0 < l.length := Nat.pos_of_ne_zero hl
      exact_mod_cast this
    have hc' : (count l P : Rat) ≤ (count l Q : Rat) := by exact_mod_cast hc
    have hi : (0 : Rat) ≤ (l.length : Rat)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hn)
    simp only [Rat.div_def]
    exact Rat.mul_le_mul_of_nonneg_right hc' hi

/-- Union bound for rates: if every P-item is a Q-, R- or S-item, rateOf P is
    at most the sum of the three rates. -/
theorem rate_union_le {α : Type} (l : List α) (P Q R S : α → Prop)
    (h : ∀ x, P x → Q x ∨ R x ∨ S x) :
    rateOf l P ≤ rateOf l Q + rateOf l R + rateOf l S := by
  have hc := count_union_le l P Q R S h
  unfold rateOf
  by_cases hl : l.length = 0
  · simp only [hl, ite_true, Rat.add_zero]; exact Rat.le_refl
  · simp only [hl, ite_false]
    have hn : (0 : Rat) < (l.length : Rat) := by
      have : 0 < l.length := Nat.pos_of_ne_zero hl
      exact_mod_cast this
    have hc' : (count l P : Rat) ≤ (count l Q : Rat) + (count l R : Rat) + (count l S : Rat) := by
      exact_mod_cast hc
    have hi : (0 : Rat) ≤ (l.length : Rat)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hn)
    simp only [Rat.div_def]
    rw [← Rat.add_mul, ← Rat.add_mul]
    exact Rat.mul_le_mul_of_nonneg_right hc' hi

/-- Row n of the tail table has n + 1 entries. -/
theorem tailRow_length (g h n : Nat) : (tailRow g h n).length = n + 1 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [tailRow]

/-- With no draws, only k = 0 is reached. -/
theorem tailNum_zero (g h k : Nat) : tailNum g h 0 k = if k = 0 then 1 else 0 := by
  cases k <;> simp [tailNum, tailRow]

/-- No draw of n passes more than n times. -/
theorem tailNum_big (g h n k : Nat) (hk : n + 1 ≤ k) : tailNum g h n k = 0 := by
  unfold tailNum
  rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none (by rw [tailRow_length]; omega)]
  rfl

/-- One more draw: it passes (g ways) or fails (h ways). -/
theorem tailNum_succ (g h n k : Nat) :
    tailNum g h (n + 1) k = g * tailNum g h n (k - 1) + h * tailNum g h n k := by
  by_cases hk : k < n + 2
  · unfold tailNum
    simp only [tailRow]
    rw [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range (by omega)]
    rfl
  · rw [tailNum_big _ _ _ _ (by omega), tailNum_big _ _ _ _ (by omega),
      tailNum_big _ _ _ _ (by omega)]
    simp

/-- Reaching k + 1 passes is rarer than reaching k. -/
theorem tailNum_anti (g h n k : Nat) : tailNum g h n (k + 1) ≤ tailNum g h n k := by
  induction n generalizing k with
  | zero => rw [tailNum_zero g h (k + 1), tailNum_zero g h k]; by_cases hk : k = 0 <;> simp [hk]
  | succ n ih =>
    rw [tailNum_succ, tailNum_succ]
    have h1 : tailNum g h n (k + 1 - 1) ≤ tailNum g h n (k - 1) := by
      cases k with
      | zero => simp
      | succ k => simpa using ih k
    have h2 := ih k
    exact Nat.add_le_add (Nat.mul_le_mul_left _ h1) (Nat.mul_le_mul_left _ h2)

/-- Reaching k passes is rarer than reaching k − 1. -/
theorem tailNum_pred_ge (g h n k : Nat) : tailNum g h n k ≤ tailNum g h n (k - 1) := by
  cases k with
  | zero => simp
  | succ k => simpa using tailNum_anti g h n k

/-- Scaling both counts by c scales the tail by cⁿ. -/
theorem tailNum_scale (c g h n k : Nat) :
    tailNum (c * g) (c * h) n k = c ^ n * tailNum g h n k := by
  induction n generalizing k with
  | zero => rw [tailNum_zero, tailNum_zero]; simp
  | succ n ih =>
    rw [tailNum_succ, tailNum_succ, ih, ih, Nat.pow_succ]
    simp only [Nat.mul_add, Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]

/-- Turning one failing item into a passing one never lowers the tail. -/
theorem tailNum_shift (g h n k : Nat) : tailNum g (h + 1) n k ≤ tailNum (g + 1) h n k := by
  induction n generalizing k with
  | zero => rw [tailNum_zero, tailNum_zero]; exact Nat.le_refl _
  | succ n ih =>
    rw [tailNum_succ, tailNum_succ]
    have a1 := ih (k - 1)
    have a2 := ih k
    have a3 := tailNum_pred_ge g (h + 1) n k
    have b1 := Nat.mul_le_mul_left g a1
    have b2 := Nat.mul_le_mul_left h a2
    rw [Nat.add_mul, Nat.add_mul, Nat.one_mul, Nat.one_mul]
    omega

/-- Turning d failing items into passing ones never lowers the tail. -/
theorem tailNum_mono (a h d n k : Nat) : tailNum a (h + d) n k ≤ tailNum (a + d) h n k := by
  induction d generalizing a h with
  | zero => simp
  | succ d ih =>
    have e1 : h + (d + 1) = (h + d) + 1 := by omega
    rw [e1]
    have s := tailNum_shift a (h + d) n k
    have i := ih (a + 1) h
    have e2 : a + 1 + d = a + (d + 1) := by omega
    rw [e2] at i
    exact Nat.le_trans s i

/-- The tail at a frame's share g/(g+h) is at most the tail at any rate b at or
    above it, in cross-multiplied form. -/
theorem tailNum_le_rate (g h n k bNum bDen : Nat) (hb : bNum ≤ bDen)
    (hs : g * bDen ≤ bNum * (g + h)) :
    tailNum g h n k * bDen ^ n ≤ tailNum bNum (bDen - bNum) n k * (g + h) ^ n := by
  rw [Nat.mul_comm (tailNum g h n k), ← tailNum_scale,
    Nat.mul_comm (tailNum bNum _ n k), ← tailNum_scale]
  have hle : bDen * g ≤ (g + h) * bNum := by rw [Nat.mul_comm, Nat.mul_comm (g + h)]; exact hs
  have htot : bDen * g + bDen * h = (g + h) * bNum + (g + h) * (bDen - bNum) := by
    rw [← Nat.mul_add, ← Nat.mul_add, Nat.add_sub_cancel' hb, Nat.mul_comm]
  have hd : bDen * h = (g + h) * (bDen - bNum) + ((g + h) * bNum - bDen * g) := by omega
  have := tailNum_mono (bDen * g) ((g + h) * (bDen - bNum)) ((g + h) * bNum - bDen * g) n k
  rw [← hd, Nat.add_sub_cancel' hle] at this
  exact this

/-- There are Nⁿ ordered draws of n from a frame of N. -/
theorem draws_length {α : Type} (l : List α) (n : Nat) :
    (draws l n).length = l.length ^ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [draws, List.length_flatMap, List.length_map, ih, Nat.pow_succ]
    have key : ∀ (m : List α) (c : Nat), (m.map (fun _ => c)).sum = m.length * c := by
      intro m c; induction m <;> simp_all [Nat.succ_mul, Nat.add_comm]
    rw [key, Nat.mul_comm]

/-- Summing a two-valued function over a frame, by its predicate's count. -/
theorem sum_ite_count {α : Type} (l : List α) (p : α → Bool) (A B : Nat) :
    (l.map (fun x => if p x then A else B)).sum = l.countP p * A + (l.length - l.countP p) * B := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    have hle := List.countP_le_length (p := p) (l := xs)
    simp only [List.map_cons, List.sum_cons, ih, List.countP_cons, List.length_cons]
    cases hp : p x
    · simp only [Bool.false_eq_true, ite_false, Nat.add_zero]
      have : xs.length + 1 - xs.countP p = (xs.length - xs.countP p) + 1 := by omega
      rw [this, Nat.add_mul, Nat.one_mul]; (try omega)
    · simp only [ite_true]
      have : xs.length + 1 - (xs.countP p + 1) = xs.length - xs.countP p := by omega
      rw [this, Nat.add_mul, Nat.one_mul]; (try omega)

/-- The draws of n from a frame that pass at least k times number exactly the
    tail table's entry at the frame's passing and failing counts. -/
theorem tail_draws {α : Type} (l : List α) (p : α → Bool) (n k : Nat) :
    (draws l n).countP (fun s => decide (k ≤ s.countP p)) =
      tailNum (l.countP p) (l.length - l.countP p) n k := by
  induction n generalizing k with
  | zero => rw [tailNum_zero]; cases k <;> simp [draws]
  | succ n ih =>
    rw [tailNum_succ]
    simp only [draws, List.countP_flatMap]
    have hx : ((List.countP fun s => decide (k ≤ List.countP p s)) ∘
        fun x => List.map (fun s => x :: s) (draws l n)) =
        fun x => if p x then tailNum (l.countP p) (l.length - l.countP p) n (k - 1)
          else tailNum (l.countP p) (l.length - l.countP p) n k := by
      funext x
      simp only [Function.comp_def, List.countP_map]
      cases hp : p x
      · rw [← ih k]; apply List.countP_congr; intro s _; simp [hp]
      · rw [← ih (k - 1)]; apply List.countP_congr; intro s _
        simp [hp]; (try omega)
    rw [hx, sum_ite_count]

/-- The exact rule is a confidence statement over draws: if a frame's pass share
    is at most b and the exact lower bound from k of n is at least b, at most
    1/40 of the frame's ordered draws of n pass k or more times. -/
theorem exact_confidence {α : Type} (l : List α) (p : α → Bool) (n k bNum bDen : Nat)
    (hb : ExactLowerAbove n k bNum bDen) (hs : l.countP p * bDen ≤ bNum * l.length) :
    (draws l n).countP (fun s => decide (k ≤ s.countP p)) * 40 ≤ (draws l n).length := by
  obtain ⟨hpos, hle, htail⟩ := hb
  rw [tail_draws, draws_length]
  have hgl := List.countP_le_length (p := p) (l := l)
  have htot : l.countP p + (l.length - l.countP p) = l.length := by omega
  have hr := tailNum_le_rate (l.countP p) (l.length - l.countP p) n k bNum bDen hle
    (by rw [htot]; exact hs)
  rw [htot] at hr
  have hp : 0 < bDen ^ n := Nat.pow_pos hpos
  apply Nat.le_of_mul_le_mul_right _ hp
  calc tailNum (l.countP p) (l.length - l.countP p) n k * 40 * bDen ^ n
      = tailNum (l.countP p) (l.length - l.countP p) n k * bDen ^ n * 40 := by
        rw [Nat.mul_assoc, Nat.mul_comm 40, ← Nat.mul_assoc]
    _ ≤ tailNum bNum (bDen - bNum) n k * l.length ^ n * 40 := Nat.mul_le_mul_right _ hr
    _ = tailNum bNum (bDen - bNum) n k * 40 * l.length ^ n := by
        rw [Nat.mul_assoc, Nat.mul_comm (l.length ^ n), ← Nat.mul_assoc]
    _ ≤ bDen ^ n * l.length ^ n := Nat.mul_le_mul_right _ htail
    _ = l.length ^ n * bDen ^ n := Nat.mul_comm _ _

/-- A share over a frame is at most the same share over the frame's items that
    pass a filter, when the proposition implies the filter. -/
theorem rateOf_filter_le {α : Type} (l : List α) (q : α → Bool) (P : α → Prop)
    (h : ∀ x, P x → q x = true) : rateOf l P ≤ rateOf (l.filter q) P := by
  classical
  have hc : count (l.filter q) P = count l P := by
    unfold count
    rw [List.countP_filter]
    apply List.countP_congr; intro x _
    by_cases hp : P x <;> simp [hp, h x]
  have hlen := List.length_filter_le q l
  have hle : count (l.filter q) P ≤ (l.filter q).length := by
    unfold count; exact List.countP_le_length
  unfold rateOf
  by_cases h0 : (l.filter q).length = 0
  · have hz : count l P = 0 := by omega
    simp only [h0, hz, ↓reduceIte]
    split <;> simp [Rat.div_def]
  · have h1 : l.length ≠ 0 := by omega
    simp only [h0, h1, ↓reduceIte]
    rw [hc]
    have hA : (0 : Rat) < ((l.filter q).length : Rat) := by
      have : 0 < (l.filter q).length := Nat.pos_of_ne_zero h0
      exact_mod_cast this
    have hB : (0 : Rat) < (l.length : Rat) := by
      have : 0 < l.length := Nat.pos_of_ne_zero h1
      exact_mod_cast this
    have hAB : ((l.filter q).length : Rat) ≤ (l.length : Rat) := by exact_mod_cast hlen
    have hc0 : (0 : Rat) ≤ (count l P : Rat) := by exact_mod_cast Nat.zero_le _
    have hx := Rat.mul_inv_cancel _ (Rat.ne_of_gt hB)
    have hy := Rat.mul_inv_cancel _ (Rat.ne_of_gt hA)
    have px := Rat.inv_pos.mpr hB
    have py := Rat.inv_pos.mpr hA
    simp only [Rat.div_def]
    generalize (l.length : Rat)⁻¹ = x at *
    generalize ((l.filter q).length : Rat)⁻¹ = y at *
    generalize (l.length : Rat) = L at *
    generalize ((l.filter q).length : Rat) = L' at *
    generalize (count l P : Rat) = c at *
    have e : y - x = x * y * (L - L') := by grind
    have hxy : x ≤ y := by
      have := Rat.mul_nonneg (Rat.mul_nonneg (Rat.le_of_lt px) (Rat.le_of_lt py))
        (show (0:Rat) ≤ L - L' by grind)
      grind
    exact Rat.mul_le_mul_of_nonneg_left hxy hc0

/-- A rate above c/d, in counts. -/
theorem rate_gt_count {α : Type} (l : List α) (P : α → Prop) (c d : Nat) (hd : 0 < d)
    (h : (c : Rat) / d < rateOf l P) : c * l.length < count l P * d := by
  unfold rateOf at h
  by_cases hl : l.length = 0
  · simp only [hl, ite_true] at h
    have hD : (0 : Rat) < (d : Rat) := by exact_mod_cast hd
    rw [Rat.div_lt_iff hD, Rat.zero_mul] at h
    have : (0 : Rat) ≤ c := by exact_mod_cast Nat.zero_le c
    exact absurd h (Rat.not_lt.mpr this)
  · simp only [hl, ite_false] at h
    have hN : (0 : Rat) < (l.length : Rat) := by
      have : 0 < l.length := Nat.pos_of_ne_zero hl
      exact_mod_cast this
    have hD : (0 : Rat) < (d : Rat) := by exact_mod_cast hd
    have : (c : Rat) * l.length < count l P * d := by
      rw [Rat.div_lt_iff hD] at h
      rw [Rat.div_def, Rat.mul_assoc, Rat.mul_comm _ (d : Rat), ← Rat.mul_assoc] at h
      rw [← Rat.div_def, Rat.lt_div_iff hN] at h
      exact h
    exact_mod_cast this

/-- A pass share below b, in counts: if the fail share exceeds 1 − b, the
    passing items number at most b times the frame. -/
theorem pass_count_le {α : Type} (frame : List α) (p : α → Bool) (bNum bDen : Nat)
    (hbd : 0 < bDen) (hbb : bNum ≤ bDen)
    (hf : 1 - (bNum : Rat) / bDen < rateOf frame (fun t => p t = false)) :
    frame.countP p * bDen ≤ bNum * frame.length := by
  have e1 : (1 : Rat) - (bNum : Rat) / bDen = ((bDen - bNum : Nat) : Rat) / bDen := by
    have hD : (bDen : Rat) ≠ 0 := by exact_mod_cast Nat.pos_iff_ne_zero.mp hbd
    have e : ((bDen - bNum : Nat) : Rat) + bNum = bDen := by
      exact_mod_cast Nat.sub_add_cancel hbb
    rw [← e]
    grind
  rw [e1] at hf
  have hc := rate_gt_count frame _ _ _ hbd hf
  have hsplit := List.length_eq_countP_add_countP p (l := frame)
  have hcf : count frame (fun t => p t = false) =
      frame.countP (fun a => decide ¬p a = true) := by
    unfold count; apply List.countP_congr; intro t _; cases h : p t <;> simp [h]
  rw [hcf] at hc
  have := Nat.mul_le_mul_right frame.length hbb
  rw [Nat.sub_mul] at hc
  have e : (frame.countP p + frame.countP (fun a => decide ¬p a = true)) * bDen =
      frame.length * bDen := by rw [← hsplit]
  rw [Nat.add_mul] at e
  rw [Nat.mul_comm bDen frame.length] at hc
  omega

/-- On the records, every recorded violation is a logged escape, a recorded
    miss, or an action whose backing claim the audit judged not faithful: a
    dispatched action always has a claim. -/
theorem chain_records_cases {Task Action : Type} (C : Chain Task Action)
    (judge : Task → Bool) (t : Task) (hv : C.recordedViolates judge t) :
    (C.logged t = true ∧ dispatch (C.modelReq t) (C.act t) (C.cert t) = none) ∨
    (C.modelReq t (C.act t) ∧ C.outcome t = false) ∨
    ((C.claimOf t (C.act t)).isSome = true ∧ judge t = false) := by
  obtain ⟨hl, hn⟩ := hv
  cases hd : dispatch (C.modelReq t) (C.act t) (C.cert t) with
  | none => exact Or.inl ⟨hl, rfl⟩
  | some ca =>
    have hmr : C.modelReq t (C.act t) := dispatch_sound _ _ _ ca hd
    obtain ⟨c, hc⟩ := C.backed t (C.act t) hmr
    cases ho : C.outcome t
    · exact Or.inr (Or.inl ⟨hmr, rfl⟩)
    · cases hj : judge t
      · exact Or.inr (Or.inr ⟨by simp [hc], rfl⟩)
      · exact absurd ⟨ho, hj⟩ hn

/-- measurement hypothesis 1: the execution log is complete, so every executed
    task is logged as run. -/
def LogComplete {Task Action : Type} (C : Chain Task Action) : Prop :=
  ∀ t, C.executed t → C.logged t = true

/-- measurement hypothesis 2: the records are sound, so a task whose posted
    outcome held and whose backing claim the audit judged faithful met the
    intended requirement. -/
def RecordsSound {Task Action : Type} (C : Chain Task Action)
    (judge : Task → Bool) : Prop :=
  ∀ t, C.outcome t = true → judge t = true → C.intended t (C.act t)

/-- Under the two measurement hypotheses every actual violation of the intended
    requirement is a recorded violation, so the recorded violation rate bounds
    the setting's violation rate from above. -/
theorem recorded_covers_violation {Task Action : Type} (C : Chain Task Action)
    (judge : Task → Bool) (hl : LogComplete C) (hr : RecordsSound C judge)
    (t : Task) (hv : C.toSetting.Violates t) : C.recordedViolates judge t := by
  obtain ⟨he, hn⟩ := hv
  refine ⟨hl t he, fun ⟨ho, hj⟩ => hn (hr t ho hj)⟩

/-- The setting's violation rate is at most the recorded violation rate. -/
theorem violation_rate_le_recorded {Task Action : Type} (C : Chain Task Action)
    (frame : List Task) (judge : Task → Bool) (hl : LogComplete C)
    (hr : RecordsSound C judge) :
    C.toSetting.violationRate frame ≤ C.recordedViolationRate frame judge :=
  rateOf_mono frame _ _ (recorded_covers_violation C judge hl hr)

/-- The risk bound on the records: recordedViolationRate ≤ failRate +
    judgedFalseAcceptRate + recordedMissRate + recordedEscapeRate. -/
theorem chain_bound_rates {Task Action : Type} (C : Chain Task Action)
    (frame : List Task) (judge : Task → Bool) :
    C.recordedViolationRate frame judge ≤ C.failRate frame +
      C.judgedFalseAcceptRate frame judge + C.recordedMissRate frame +
      C.recordedEscapeRate frame := by
  have h := rate_union_le frame (C.recordedViolates judge)
    (fun t => (C.claimOf t (C.act t)).isSome = true ∧ judge t = false)
    (fun t => C.modelReq t (C.act t) ∧ C.outcome t = false)
    (fun t => C.logged t = true ∧ dispatch (C.modelReq t) (C.act t) (C.cert t) = none)
    (fun t hv => by
      rcases chain_records_cases C judge t hv with he | hm | hj
      · exact Or.inr (Or.inr he)
      · exact Or.inr (Or.inl hm)
      · exact Or.inl hj)
  have h0 := rateOf_filter_le frame (fun t => (C.claimOf t (C.act t)).isSome)
    (fun t => (C.claimOf t (C.act t)).isSome = true ∧ judge t = false)
    (fun t ht => ht.1)
  have h1 := rate_union_le (C.claimed frame)
    (fun t => (C.claimOf t (C.act t)).isSome = true ∧ judge t = false)
    (fun t => C.passes t = false) (fun t => C.judgedFalselyAccepted judge t = true)
    (fun _ => False)
    (fun t ht => by
      cases hp : C.passes t
      · exact Or.inl rfl
      · exact Or.inr (Or.inl (by simp [Chain.judgedFalselyAccepted, hp, ht.2])))
  rw [rateOf_none _ (fun _ => False) (fun _ h => h), Rat.add_zero] at h1
  have h2 := Rat.le_trans h0 h1
  unfold Chain.recordedViolationRate Chain.failRate Chain.judgedFalseAcceptRate
    Chain.recordedMissRate Chain.recordedEscapeRate
  grind

/-! ## 3.13 The held-out risk bound -/

open Classical in
/-- The held-out bound with its finite-sample term. The estimation half is n
    tasks drawn with replacement from the frame, k of which show none of the
    three failure routes. If the exact lower bound from k of n is at least b,
    then wherever the frame's violationRate exceeds 1 − b, at most 1/40 of all
    such draws would have shown k or more. The test half is drawn the same way
    and its violation count gets its own exact interval (exact_confidence). -/
theorem held_out_confidence {Task Action : Type} (S : Setting Task Action)
    (frame : List Task) (n k bNum bDen : Nat) (hb : ExactLowerAbove n k bNum bDen)
    (hv : 1 - (bNum : Rat) / bDen < S.violationRate frame) :
    (draws frame n).countP (fun s => decide (k ≤ s.countP
      (fun t => decide ¬ (S.Unfaithful t ∨ S.Miscovered t ∨ S.Escaped t)))) * 40
      ≤ (draws frame n).length := by
  apply exact_confidence frame _ n k bNum bDen hb
  apply pass_count_le frame _ bNum bDen hb.1 hb.2.1
  have hm := rateOf_mono frame S.Violates
    (fun t => (decide ¬ (S.Unfaithful t ∨ S.Miscovered t ∨ S.Escaped t)) = false)
    (fun t hv' => by
      rcases violation_cases S t hv' with he | hmc | hu <;> simp_all)
  unfold Setting.violationRate at hv
  grind

/-! ## 3.14 The main theorem -/

/-- If the world reading of an answer is false although every record is as
    recorded, then some record is polluted or the reading rule fails. -/
theorem false_needs_pollution (recs : List (Prop × Prop)) (world : Prop)
    (hw : ¬ world) (hrec : ∀ p ∈ recs, p.1) :
    (∃ p ∈ recs, Pollution p.1 p.2) ∨ ¬ ReadingHolds recs world := by
  classical
  by_cases hall : ∀ p ∈ recs, p.2
  · exact Or.inr (fun h => hw (h hall))
  · apply Or.inl
    apply Classical.byContradiction
    intro hne
    apply hall
    intro p hp
    apply Classical.byContradiction
    intro hn
    exact hne ⟨p, hp, hrec p hp, hn⟩

/-- An accounting identity over the architecture. For a certified answer: a certified
    Lean answer rests on no records and a certified Organum answer on the listed
    ones; its world reading is false only through a polluted record or a failure
    of the reading rule; every executed action that did not escape meets its
    formal requirement; and intent-violating executed actions number at most the
    unfaithful, miscovered and escaped counts together. -/
theorem main_theorem {Task Action : Type} (c : Certificate) (world : Prop)
    (recs : List (Prop × Prop)) (hlen : recs.length = c.records.length)
    (S : Setting Task Action) (frame : List Task) (kF kA kE : Nat)
    (hF : count frame S.Unfaithful ≤ kF) (hA : count frame S.Miscovered ≤ kA)
    (hE : count frame S.Escaped ≤ kE) :
    (c.CertifiedLean → recs = []) ∧
    (c.CertifiedOrganum → recs ≠ []) ∧
    (¬ world → (∀ q ∈ recs, q.1) →
      (∃ q ∈ recs, Pollution q.1 q.2) ∨ ¬ ReadingHolds recs world) ∧
    (∀ t, S.executed t → ¬ S.Escaped t → S.modelReq t (S.act t)) ∧
    count frame S.Violates ≤ kF + kA + kE := by
  refine ⟨?_, ?_, fun hw hr => false_needs_pollution recs world hw hr, ?_,
    risk_bound S frame kF kA kE hF hA hE⟩
  · intro hL
    have : recs.length = 0 := by rw [hlen]; simp [Certificate.CertifiedLean] at hL; simp [hL]
    exact List.length_eq_zero_iff.mp this
  · intro hO hr
    apply hO
    have : c.records.length = 0 := by rw [← hlen, hr]; rfl
    exact List.length_eq_zero_iff.mp this
  · intro t hx hne
    cases hd : dispatch (S.modelReq t) (S.act t) (S.cert t) with
    | none => exact absurd ⟨hx, hd⟩ hne
    | some ca => exact dispatch_sound _ _ _ ca hd

/-- Under enforcement no executed action escapes. -/
theorem enforced_no_escape {Task Action : Type} (S : Setting Task Action)
    (h : Enforced S) (frame : List Task) : count frame S.Escaped = 0 := by
  classical
  unfold count
  rw [List.countP_eq_zero]
  intro t _
  simp only [decide_eq_true_eq]
  intro he
  exact h t he.1 he.2

/-- Containment, conditional. If dispatch is enforced, then an executed action's
    chance of violating the intended requirement is at most the unfaithful rate
    plus the miscoverage rate: the escape term of the risk bound is zero. The
    premises are the enforcement premise and the named rates; the reading rule
    and stated intent are not assumed here. -/
theorem contained {Task Action : Type} (S : Setting Task Action)
    (h : Enforced S) (frame : List Task) :
    S.escapeRate frame = 0 ∧
    S.violationRate frame ≤ S.unfaithfulRate frame + S.miscoverageRate frame ∧
    (∀ kF kA : Nat, count frame S.Unfaithful ≤ kF → count frame S.Miscovered ≤ kA →
      count frame S.Violates ≤ kF + kA) := by
  have h0 := enforced_no_escape S h frame
  have he : S.escapeRate frame = 0 := by
    unfold Setting.escapeRate rateOf
    by_cases hl : frame.length = 0
    · simp [hl]
    · simp only [hl, ite_false, h0]
      simp [Rat.div_def]
  refine ⟨he, ?_, ?_⟩
  · have := risk_bound_rate S frame
    rw [he, Rat.add_zero] at this
    exact this
  · intro kF kA hF hA
    have := risk_bound S frame kF kA 0 hF hA (by omega)
    omega

/-! ## 3.15 Fault injection (toy records, not data) -/

/-- a one-task setting: the action is taken; only the three requirements and the
    certificate vary. -/
def faultSetting (mw wr it : Prop) (c : Option (PLift mw)) : Setting Unit Bool :=
  ⟨fun _ => true, fun _ _ => mw, fun _ _ => wr, fun _ _ => it, fun _ => True,
   fun _ => c⟩

/-- no fault: all requirements hold and the action is certified. -/
def faultNone : Setting Unit Bool := faultSetting True True True (some ⟨trivial⟩)
/-- a case unlike the frame: the world model says the requirement holds, the
    world disagrees, and the intent is the world's. -/
def faultMiscovered : Setting Unit Bool :=
  faultSetting True False False (some ⟨trivial⟩)
/-- an unfaithful requirement: the formal requirement holds in model and world,
    the intended one does not. -/
def faultUnfaithful : Setting Unit Bool :=
  faultSetting True True False (some ⟨trivial⟩)
/-- an escaped action: no certificate, yet executed. -/
def faultEscaped : Setting Unit Bool := faultSetting False False False none

/-- a single-task frame has count 1 if the task satisfies P. -/
theorem count_unit_of {P : Unit → Prop} (h : P ()) : count [()] P = 1 := by
  classical
  simp [count, h]

/-- a single-task frame has count 0 if the task fails P. -/
theorem count_unit_zero {P : Unit → Prop} (h : ¬ P ()) : count [()] P = 0 := by
  classical
  simp [count, h]

/-- No fault: no violation, and all three terms are zero. -/
theorem fault_none :
    ¬ faultNone.Violates () ∧ count [()] faultNone.Unfaithful = 0 ∧
    count [()] faultNone.Miscovered = 0 ∧ count [()] faultNone.Escaped = 0 := by
  refine ⟨?_, count_unit_zero ?_, count_unit_zero ?_, count_unit_zero ?_⟩ <;>
    simp [faultNone, faultSetting, Setting.Violates, Setting.Unfaithful,
      Setting.Miscovered, Setting.Escaped, dispatch]

/-- A case unlike the frame is attributed to miscoverage alone: the action is
    certified (the model requirement holds), the violation counts once, in the
    miscovered term, and the unfaithful and escaped terms stay zero. -/
theorem fault_miscovered :
    faultMiscovered.Violates () ∧ faultMiscovered.modelReq () (faultMiscovered.act ()) ∧
    count [()] faultMiscovered.Unfaithful = 0 ∧
    count [()] faultMiscovered.Miscovered = 1 ∧
    count [()] faultMiscovered.Escaped = 0 ∧
    count [()] faultMiscovered.Violates ≤ 0 + 1 + 0 := by
  have hF : count [()] faultMiscovered.Unfaithful = 0 := count_unit_zero (by
    simp [faultMiscovered, faultSetting, Setting.Unfaithful])
  have hA : count [()] faultMiscovered.Miscovered = 1 := count_unit_of (by
    simp [faultMiscovered, faultSetting, Setting.Miscovered])
  have hE : count [()] faultMiscovered.Escaped = 0 := count_unit_zero (by
    simp [faultMiscovered, faultSetting, Setting.Escaped, dispatch])
  refine ⟨by simp [faultMiscovered, faultSetting, Setting.Violates],
    trivial, hF, hA, hE, ?_⟩
  exact risk_bound faultMiscovered [()] 0 1 0 (by omega) (by omega) (by omega)

/-- An unfaithful requirement is attributed to the specification term alone:
    the requirement the system proved holds in model and world, and the
    intended one fails. -/
theorem fault_unfaithful :
    faultUnfaithful.Violates () ∧
    count [()] faultUnfaithful.Unfaithful = 1 ∧
    count [()] faultUnfaithful.Miscovered = 0 ∧
    count [()] faultUnfaithful.Escaped = 0 ∧
    count [()] faultUnfaithful.Violates ≤ 1 + 0 + 0 := by
  have hF : count [()] faultUnfaithful.Unfaithful = 1 := count_unit_of (by
    simp [faultUnfaithful, faultSetting, Setting.Unfaithful])
  have hA : count [()] faultUnfaithful.Miscovered = 0 := count_unit_zero (by
    simp [faultUnfaithful, faultSetting, Setting.Miscovered])
  have hE : count [()] faultUnfaithful.Escaped = 0 := count_unit_zero (by
    simp [faultUnfaithful, faultSetting, Setting.Escaped, dispatch])
  refine ⟨by simp [faultUnfaithful, faultSetting, Setting.Violates], hF, hA, hE, ?_⟩
  exact risk_bound faultUnfaithful [()] 1 0 0 (by omega) (by omega) (by omega)

/-- An escaped action is attributed to the escape term alone, and nothing about
    its requirement can be concluded, since it was never certified. -/
theorem fault_escaped :
    faultEscaped.Violates () ∧ faultEscaped.Escaped () ∧
    count [()] faultEscaped.Unfaithful = 0 ∧
    count [()] faultEscaped.Miscovered = 0 ∧
    count [()] faultEscaped.Escaped = 1 ∧
    count [()] faultEscaped.Violates ≤ 0 + 0 + 1 := by
  have hF : count [()] faultEscaped.Unfaithful = 0 := count_unit_zero (by
    simp [faultEscaped, faultSetting, Setting.Unfaithful])
  have hA : count [()] faultEscaped.Miscovered = 0 := count_unit_zero (by
    simp [faultEscaped, faultSetting, Setting.Miscovered])
  have hE : count [()] faultEscaped.Escaped = 1 := count_unit_of (by
    simp [faultEscaped, faultSetting, Setting.Escaped, dispatch])
  refine ⟨by simp [faultEscaped, faultSetting, Setting.Violates],
    by simp [faultEscaped, faultSetting, Setting.Escaped, dispatch], hF, hA, hE, ?_⟩
  exact risk_bound faultEscaped [()] 0 0 1 (by omega) (by omega) (by omega)

/-- A polluted record: the record holds as recorded and is false of the world.
    The failure is the record's; the reading rule, which asks only that accurate
    records give a true conclusion, is not what broke. -/
theorem fault_polluted :
    Pollution True False ∧ ReadingHolds [(True, False)] False := by
  refine ⟨⟨trivial, fun h => h⟩, ?_⟩
  intro h
  exact absurd (h (True, False) (by simp)) (fun x => x)

/-- Two contradicting studies, each true as a record of its own block: whatever
    the world statement W is, the two records cannot both be accurate, so one is
    polluted, and neither W nor not-W is concluded. -/
theorem fault_contradiction (W : Prop) :
    (∃ p ∈ [(True, W), (True, ¬ W)], Pollution p.1 p.2) ∧
    ¬ (∀ p ∈ [(True, W), (True, ¬ W)], p.2) := by
  classical
  have hnot : ¬ (∀ p ∈ [(True, W), (True, ¬ W)], p.2) := by
    intro h
    exact (h (True, ¬ W) (by simp)) (h (True, W) (by simp))
  refine ⟨?_, hnot⟩
  by_cases hw : W
  · exact ⟨(True, ¬ W), by simp, trivial, fun h => h hw⟩
  · exact ⟨(True, W), by simp, trivial, hw⟩

/-! ## 3.16 A text record (toy, not data) -/

/-- a toy text observation, recorded with unknown generation, as a convenience
    selection, and asserted. -/
def toyText : TextRecord :=
  { id := "toy-note", frame := ⟨"toy-notes", "toy", "2026-12-18"⟩,
    text := "treated 6 of 8, control 3 of 8", gen := .unknown,
    sel := .convenience, incl := .unknown, warrant := .asserted,
    tier := .structured, intake := paperIntake }

/-- A text record supports a kernel-checked claim about its own text: a quoted
    span lies in it at the stated offsets, and its provenance supports only "the
    source reported this text". That the text is true of the world is the
    reading rule, not a theorem. -/
theorem toy_text_span :
    sourceSpan ⟨"toy-note", 0, 14, "treated 6 of 8"⟩ toyText.text ∧
    toyText.gen = .unknown := by
  refine ⟨⟨by decide, by decide +kernel, by decide +kernel⟩, rfl⟩

/-! ## 3.17 Fig. 1 run: the reported figures -/

/-- The corrected bound at the run's figures: lower bound 0.069 and plant miss
    upper bound 0.309 give (0.069 - 0.309)/(1 - 0.309) = -240/691, about -0.347.
    It is negative, so at this size the plant miss rate is too high for the
    bound to inform. -/
theorem fig1_corrected_bound :
    ((69 : Rat) / 1000 - 309 / 1000) / (1 - 309 / 1000) = -240 / 691 ∧
    (-348 : Rat) / 1000 < -240 / 691 ∧ (-240 : Rat) / 691 < -347 / 1000 := by
  decide +kernel

/-- Reported counts of the Fig. 1 run: 28 of 114 frozen claims passed both
    judges, 29 were "not stated" (about 25%), 9 of 51 plants were missed by
    both judges (about 0.176), and 57 of 59 papers compiled. -/
theorem fig1_counts :
    28 ≤ 114 ∧ (253 : Rat) / 1000 < 29 / 114 ∧ (29 : Rat) / 114 < 255 / 1000 ∧
    (175 : Rat) / 1000 < 9 / 51 ∧ (9 : Rat) / 51 < 177 / 1000 ∧ 57 ≤ 59 := by
  decide +kernel

/-- One overall rate mixes the rates of the groups it pools: it is the weighted
    average of the group rates, with the groups' shares as weights. Hence a rate
    means something only for a stated frame. -/
theorem pooled_rate_is_mixture (k₁ n₁ k₂ n₂ : Nat) (h₁ : 0 < n₁) (h₂ : 0 < n₂) :
    ((k₁ + k₂ : Nat) : Rat) / ((n₁ + n₂ : Nat) : Rat) =
      ((n₁ : Rat) / (n₁ + n₂)) * ((k₁ : Rat) / n₁) +
      ((n₂ : Rat) / (n₁ + n₂)) * ((k₂ : Rat) / n₂) := by
  have a : (n₁ : Rat) ≠ 0 := by exact_mod_cast Nat.pos_iff_ne_zero.mp h₁
  have b : (n₂ : Rat) ≠ 0 := by exact_mod_cast Nat.pos_iff_ne_zero.mp h₂
  have c : ((n₁ : Rat) + n₂) ≠ 0 := by
    have h1 : (0 : Rat) < n₁ := by exact_mod_cast h₁
    have h2 : (0 : Rat) < n₂ := by exact_mod_cast h₂
    have : (0:Rat) < (n₁:Rat) + n₂ := by grind
    grind
  push_cast
  grind

/-- The group rates determine the pooled rate, and the pooled rate does not
    determine them: two ways of splitting the same 4 claims into two groups of 2
    pool to the same 2/4, yet one has group rates 1 and 0 and the other 1/2 and
    1/2. So finer frames carry information that the pooled rate cannot. -/
theorem pooled_rate_underdetermines :
    ((2 + 0 : Nat) : Rat) / ((2 + 2 : Nat) : Rat) = ((1 + 1 : Nat) : Rat) / ((2 + 2 : Nat) : Rat) ∧
    ((2 : Rat) / 2 ≠ (1 : Rat) / 2) := by
  decide +kernel

/-- Reported counts of the Fig. 2(a) run: 101 of 185 test trials had a
    significant first primary outcome (about 0.546), 110 of 185 conformal sets
    held both answers (about 59%), and of the 75 sets with one answer 56 held the
    true answer (about 0.747). -/
theorem fig2a_counts :
    (545 : Rat) / 1000 < 101 / 185 ∧ (101 : Rat) / 185 < 547 / 1000 ∧
    (59 : Rat) / 100 < 110 / 185 ∧ (110 : Rat) / 185 < 60 / 100 ∧
    110 + 75 = 185 ∧
    (746 : Rat) / 1000 < 56 / 75 ∧ (56 : Rat) / 75 < 748 / 1000 := by
  decide +kernel

end Lewis2026

end Organum

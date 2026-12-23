import Results.Stats
import Results.Raw.Trials0

/-!
# Results.Tally

Counting earlier similar trials quickly enough for the kernel. `rate` is the
paper's `shrunkRate` on recorded trials; `Tally` counts trials by code in one
pass, and `fast_eq` proves the two agree, so nothing here has to be trusted.
-/

namespace Organum.Results
open Organum

/-- counts by code, as a binary tree on the code's digits: how many trials have
    the code, and how many of those excluded the null. -/
inductive Tally where
  | nil
  | node (n k : Nat) (even odd : Tally)

namespace Tally

/-- the count at the root. -/
def top : Tally → Nat × Nat
  | nil => (0, 0)
  | node n k _ _ => (n, k)

/-- the codes with last digit 0. -/
def evens : Tally → Tally
  | nil => nil
  | node _ _ e _ => e

/-- the codes with last digit 1. -/
def odds : Tally → Tally
  | nil => nil
  | node _ _ _ o => o

/-- one more trial of code c (d digits), with outcome y. -/
def add : Nat → Nat → Bool → Tally → Tally
  | 0, _, y, t => node (t.top.1 + 1) (t.top.2 + cond y 1 0) nil nil
  | d + 1, c, y, t =>
    cond (c % 2 == 0) (node 0 0 (add d (c / 2) y t.evens) t.odds)
      (node 0 0 t.evens (add d (c / 2) y t.odds))

/-- the count of code c (d digits). -/
def get : Nat → Nat → Tally → Nat × Nat
  | 0, _, t => t.top
  | d + 1, c, t => cond (c % 2 == 0) (get d (c / 2) t.evens) (get d (c / 2) t.odds)

theorem get_nil (d c : Nat) : get d c nil = (0, 0) := by
  induction d generalizing c with
  | zero => rfl
  | succ d ih => simp only [get, evens, odds, ih]; cases (c % 2 == 0) <;> rfl

theorem get_add (d c c' : Nat) (y : Bool) (t : Tally) (h : c < 2 ^ d) (h' : c' < 2 ^ d) :
    get d c (add d c' y t) =
      if c' = c then ((get d c t).1 + 1, (get d c t).2 + cond y 1 0) else get d c t := by
  induction d generalizing c c' t with
  | zero =>
    have : c' = c := by simp at h h'; omega
    simp [get, add, top, this]
  | succ d ih =>
    have hc : c / 2 < 2 ^ d := by rw [Nat.pow_succ] at h; omega
    have hc' : c' / 2 < 2 ^ d := by rw [Nat.pow_succ] at h'; omega
    simp only [get, add]
    by_cases e : c % 2 = 0 <;> by_cases e' : c' % 2 = 0
    · have q : (c' / 2 = c / 2) ↔ c' = c := by omega
      simp [e, e', evens, ih _ _ _ hc hc', q]
    · have q : c' ≠ c := by omega
      simp [e, e', evens, q]
    · have q : c' ≠ c := by omega
      simp [e, e', odds, q]
    · have q : (c' / 2 = c / 2) ↔ c' = c := by omega
      simp [e, e', odds, ih _ _ _ hc hc', q]

end Tally

namespace Trial

/-- the trial's registry fields, by name. -/
def fields (t : Trial) : RegistryFields :=
  ⟨phases.getD t.phase "", conditions.getD t.condition "", interventions.getD t.intervention ""⟩

/-- the trial as the paper's `TrialRecord`. -/
def record (t : Trial) : TrialRecord := ⟨t.fields, t.excluded⟩

/-- the codes name entries of the three lists. -/
def coded (t : Trial) : Bool :=
  Nat.blt t.phase 5 && Nat.blt t.condition 32 && Nat.blt t.condition conditions.length &&
  Nat.blt t.intervention interventions.length && Nat.blt t.intervention 128

/-- phase and condition as one code. -/
def code2 (t : Trial) : Nat := 32 * t.phase + t.condition
/-- phase, condition and intervention as one code. -/
def code3 (t : Trial) : Nat := 128 * t.code2 + t.intervention

end Trial

/-- the paper's shrunk rate (M = 50) for trial x from recorded earlier trials. -/
def rate (earlier : List Trial) (x : Trial) : Rat :=
  shrunkRate (earlier.map Trial.record) x.fields 50

/-- the running counts: all trials, by phase, by phase and condition, and by all three. -/
structure Counts where
  n  : Nat
  k  : Nat
  t1 : Tally
  t2 : Tally
  t3 : Tally

/-- one more trial. -/
def Counts.add (c : Counts) (t : Trial) : Counts :=
  let y := t.excluded
  ⟨c.n + 1, c.k + cond y 1 0, c.t1.add 3 t.phase y, c.t2.add 8 t.code2 y, c.t3.add 15 t.code3 y⟩

/-- no trials. -/
def Counts.zero : Counts := ⟨0, 0, .nil, .nil, .nil⟩

/-- shrink a parent rate by a count, with weight 50. -/
def shrink (c : Nat × Nat) (parent : Rat) : Rat := ((c.2 : Rat) + 50 * parent) / ((c.1 : Rat) + 50)

/-- the rate from the counts. -/
def Counts.rate (c : Counts) (x : Trial) : Rat :=
  shrink (c.t3.get 15 x.code3) (shrink (c.t2.get 8 x.code2) (shrink (c.t1.get 3 x.phase)
    (if c.n = 0 then 0 else (c.k : Rat) / c.n)))

/-- how many trials pass P, and how many of those excluded the null. -/
def pairCount (l : List Trial) (P : Trial → Bool) : Nat × Nat :=
  (l.countP P, l.countP (fun t => P t && t.excluded))

/-- the counts agree with counting the list. -/
structure Counts.Of (c : Counts) (l : List Trial) : Prop where
  n  : c.n = l.length
  k  : c.k = l.countP Trial.excluded
  t1 : ∀ x, x < 2 ^ 3 → c.t1.get 3 x = pairCount l (fun t => t.phase == x)
  t2 : ∀ x, x < 2 ^ 8 → c.t2.get 8 x = pairCount l (fun t => t.code2 == x)
  t3 : ∀ x, x < 2 ^ 15 → c.t3.get 15 x = pairCount l (fun t => t.code3 == x)

theorem of_zero : Counts.zero.Of [] := by
  constructor <;> simp [Counts.zero, Tally.get_nil, pairCount]

theorem pairCount_snoc (l : List Trial) (t : Trial) (P : Trial → Bool) :
    pairCount (l ++ [t]) P =
      if P t then ((pairCount l P).1 + 1, (pairCount l P).2 + cond t.excluded 1 0) else pairCount l P := by
  unfold pairCount
  cases h : P t <;> cases h' : t.excluded <;> simp [List.countP_append, h, h']

theorem coded_lt {t : Trial} (h : t.coded = true) :
    t.phase < 5 ∧ t.condition < 32 ∧ t.condition < conditions.length ∧
    t.intervention < interventions.length ∧ t.intervention < 128 := by
  simp only [Trial.coded, Bool.and_eq_true, Nat.blt_eq] at h
  omega

theorem of_add {c : Counts} {l : List Trial} (h : c.Of l) (t : Trial) (ht : t.coded = true) :
    (c.add t).Of (l ++ [t]) := by
  have hb := coded_lt ht
  have b2 : t.code2 < 2 ^ 8 := by unfold Trial.code2; omega
  have b3 : t.code3 < 2 ^ 15 := by unfold Trial.code3 Trial.code2; omega
  constructor
  · simp [Counts.add, h.n]
  · simp only [Counts.add, h.k, List.countP_append]; cases h' : t.excluded <;> simp [h']
  · intro x hx
    simp only [Counts.add]
    rw [Tally.get_add _ _ _ _ _ hx (by omega), h.t1 x hx, pairCount_snoc]; simp
  · intro x hx
    simp only [Counts.add]
    rw [Tally.get_add _ _ _ _ _ hx b2, h.t2 x hx, pairCount_snoc]; simp
  · intro x hx
    simp only [Counts.add]
    rw [Tally.get_add _ _ _ _ _ hx b3, h.t3 x hx, pairCount_snoc]; simp

theorem of_addAll {c : Counts} {l : List Trial} (h : c.Of l) (w : List Trial)
    (hw : w.all Trial.coded = true) : (w.foldl Counts.add c).Of (l ++ w) := by
  induction w generalizing c l with
  | nil => simpa using h
  | cons t w ih =>
    simp only [List.all_cons, Bool.and_eq_true] at hw
    have := ih (of_add h t hw.1) hw.2
    simpa using this

/-! ### Codes and names say the same -/

theorem phase_names : ∀ a < 5, ∀ b < 5, phases.getD a "" = phases.getD b "" → a = b := by decide +kernel
theorem condition_names : ∀ a < conditions.length, ∀ b < conditions.length,
    conditions.getD a "" = conditions.getD b "" → a = b := by decide +kernel
theorem intervention_names : ∀ a < interventions.length, ∀ b < interventions.length,
    interventions.getD a "" = interventions.getD b "" → a = b := by decide +kernel

theorem filter_pair (l : List Trial) (P : TrialRecord → Bool) :
    ((l.map Trial.record).filter P).length = (pairCount l (fun t => P t.record)).1 ∧
    (((l.map Trial.record).filter P).filter (·.excluded)).length =
      (pairCount l (fun t => P t.record)).2 := by
  simp only [pairCount, ← List.countP_eq_length_filter, List.filter_map, List.length_map,
    List.filter_filter]
  refine ⟨rfl, ?_⟩
  apply List.countP_congr
  intro t _
  simp [Trial.record, Function.comp, and_comm]

theorem pairCount_congr (l : List Trial) (P Q : Trial → Bool) (h : ∀ t ∈ l, P t = Q t) :
    pairCount l P = pairCount l Q := by
  unfold pairCount
  rw [List.countP_congr (fun t ht => by rw [h t ht]),
    List.countP_congr (p := fun t => P t && t.excluded) (fun t ht => by rw [h t ht])]

theorem shrinkStep_eq (l : List TrialRecord) (c : Nat × Nat) (p : Rat)
    (h1 : l.length = c.1) (h2 : (l.filter (·.excluded)).length = c.2) :
    shrinkStep l 50 p = shrink c p := by
  unfold shrinkStep shrink
  have : ¬ ((l.length : Rat) + 50 = 0) := by
    have : (0 : Rat) ≤ (l.length : Rat) := by exact_mod_cast Nat.zero_le _
    grind
  rw [ite_eq_right this, h1, h2]

/-- the counts give the paper's shrunk rate. -/
theorem fast_eq {c : Counts} {l : List Trial} (h : c.Of l) (hl : l.all Trial.coded = true)
    (x : Trial) (hx : x.coded = true) : c.rate x = rate l x := by
  have bx := coded_lt hx
  have hl' : ∀ t ∈ l, t.coded = true := by simpa using hl
  have e1 : ∀ t ∈ l, (t.record.fields.phase == x.fields.phase) = (t.phase == x.phase) := by
    intro t ht; have b := coded_lt (hl' t ht)
    rw [Bool.eq_iff_iff]; simp only [beq_iff_eq, Trial.record, Trial.fields]
    exact ⟨phase_names _ b.1 _ bx.1, fun e => by rw [e]⟩
  have e2 : ∀ t ∈ l, (t.record.fields.condition == x.fields.condition) = (t.condition == x.condition) := by
    intro t ht; have b := coded_lt (hl' t ht)
    rw [Bool.eq_iff_iff]; simp only [beq_iff_eq, Trial.record, Trial.fields]
    exact ⟨condition_names _ b.2.2.1 _ bx.2.2.1, fun e => by rw [e]⟩
  have e3 : ∀ t ∈ l, (t.record.fields.intervention == x.fields.intervention) = (t.intervention == x.intervention) := by
    intro t ht; have b := coded_lt (hl' t ht)
    rw [Bool.eq_iff_iff]; simp only [beq_iff_eq, Trial.record, Trial.fields]
    exact ⟨intervention_names _ b.2.2.2.1 _ bx.2.2.2.1, fun e => by rw [e]⟩
  have c2 : x.code2 < 2 ^ 8 := by unfold Trial.code2; omega
  have c3 : x.code3 < 2 ^ 15 := by unfold Trial.code3 Trial.code2; omega
  unfold rate shrunkRate Counts.rate
  simp only [List.filter_filter]
  have f1 := filter_pair l (fun r => r.fields.phase == x.fields.phase)
  have f2 := filter_pair l (fun r => r.fields.condition == x.fields.condition && r.fields.phase == x.fields.phase)
  have f3 := filter_pair l (fun r => similar r.fields x.fields)
  rw [pairCount_congr l _ (fun t => t.phase == x.phase) e1] at f1
  rw [pairCount_congr l _ (fun t => t.code2 == x.code2) (by
    intro t ht; have b := coded_lt (hl' t ht)
    simp only [e1 t ht, e2 t ht]
    rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq, Trial.code2]; omega)] at f2
  rw [pairCount_congr l _ (fun t => t.code3 == x.code3) (by
    intro t ht; have b := coded_lt (hl' t ht)
    simp only [similar, e1 t ht, e2 t ht, e3 t ht]
    rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq, Trial.code3, Trial.code2]; omega)] at f3
  rw [shrinkStep_eq _ _ _ f3.1 f3.2, shrinkStep_eq _ _ _ f2.1 f2.2, shrinkStep_eq _ _ _ f1.1 f1.2]
  rw [h.t1 _ (by omega), h.t2 _ c2, h.t3 _ c3, h.n, h.k]
  congr 3
  unfold excludedShare
  simp only [List.length_map, ← List.countP_eq_length_filter, List.countP_map]
  rfl

/-! ### The same rate as one fraction of whole numbers -/

/-- `shrink` on a fraction (numerator, denominator). -/
def shrinkF (c : Nat × Nat) (p : Nat × Nat) : Nat × Nat := (c.2 * p.2 + 50 * p.1, (c.1 + 50) * p.2)

theorem shrinkF_eq (c p : Nat × Nat) (h : 0 < p.2) :
    0 < (shrinkF c p).2 ∧
    ((shrinkF c p).1 : Rat) / (shrinkF c p).2 = shrink c ((p.1 : Rat) / p.2) := by
  refine ⟨Nat.mul_pos (by omega) h, ?_⟩
  have hB : (p.2 : Rat) ≠ 0 := by exact_mod_cast Nat.pos_iff_ne_zero.mp h
  have hC : ((c.1 : Rat) + 50) ≠ 0 := by
    have : (0 : Rat) ≤ (c.1 : Rat) := by exact_mod_cast Nat.zero_le _
    grind
  unfold shrinkF shrink
  push_cast
  grind

/-- the rate from the counts, as a fraction with trial x's outcome. -/
def Counts.frac (c : Counts) (x : Trial) : Frac :=
  let r := shrinkF (c.t3.get 15 x.code3) (shrinkF (c.t2.get 8 x.code2) (shrinkF (c.t1.get 3 x.phase)
    (cond (Nat.beq c.n 0) (0, 1) (c.k, c.n))))
  ⟨r.1, r.2, x.excluded⟩

theorem frac_eq (c : Counts) (x : Trial) :
    0 < (c.frac x).den ∧ (c.frac x).pair = (c.rate x, x.excluded) := by
  have h0 : 0 < (cond (Nat.beq c.n 0) (0, 1) (c.k, c.n) : Nat × Nat).2 := by
    cases h : c.n <;> simp
  have e0 : (((cond (Nat.beq c.n 0) (0, 1) (c.k, c.n) : Nat × Nat).1 : Nat) : Rat) /
      ((cond (Nat.beq c.n 0) (0, 1) (c.k, c.n) : Nat × Nat).2 : Nat) =
      if c.n = 0 then 0 else (c.k : Rat) / c.n := by
    cases h : c.n <;> simp [Rat.div_def]
  have a := shrinkF_eq (c.t1.get 3 x.phase) _ h0
  have b := shrinkF_eq (c.t2.get 8 x.code2) _ a.1
  have d := shrinkF_eq (c.t3.get 15 x.code3) _ b.1
  refine ⟨d.1, ?_⟩
  simp only [Frac.pair, Counts.frac, Counts.rate]
  rw [d.2, b.2, a.2, e0]

end Organum.Results

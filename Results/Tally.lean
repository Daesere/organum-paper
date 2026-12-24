import Results.Stats
import Results.Raw.Trials0

/-!
# Results.Tally

Counting earlier similar trials quickly enough for the kernel. `rate` is the
paper's `shrunkRate` on recorded trials; `Counts` counts trials by code in one
pass, and `fast_eq` proves the two agree, so nothing here has to be trusted.
-/

namespace Organum.Results
open Organum

/-! ### Counts packed in one number

A tally is one whole number read in base 2³²: digit c holds how many trials have
code c, plus 2¹⁶ times how many of those excluded the null. -/

/-- the base. -/
def base : Nat := 4294967296

/-- one more trial of code c, with outcome y. -/
def tallyAdd (c : Nat) (y : Bool) (t : Nat) : Nat := t + base ^ c * cond y 65537 1

/-- digit c. -/
def digit (c t : Nat) : Nat := t / base ^ c % base

/-- the two counts in a digit. -/
def unpack (d : Nat) : Nat × Nat := (d % 65536, d / 65536)

theorem digit_add (c c' v t : Nat) (h : digit c' t + v < base) :
    digit c (t + base ^ c' * v) = if c' = c then digit c t + v else digit c t := by
  have hp : ∀ n, 0 < base ^ n := fun n => Nat.pow_pos (by decide)
  unfold digit at *
  by_cases e : c' = c
  · subst e
    rw [ite_eq_left rfl, Nat.add_mul_div_left _ _ (hp _), Nat.add_mod]
    have hv : v % base = v := Nat.mod_eq_of_lt (by omega)
    rw [hv, Nat.mod_eq_of_lt h]
  · rw [ite_eq_right e]
    by_cases l : c < c'
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_lt l
      have : base ^ (c + j + 1) * v = base ^ c * (base * (base ^ j * v)) := by
        rw [Nat.pow_succ, Nat.pow_add]; simp only [Nat.mul_left_comm, Nat.mul_comm]
      rw [this, Nat.add_mul_div_left _ _ (hp _), Nat.add_mul_mod_self_left]
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_lt (by omega : c' < c)
      have hb : base ^ (c' + j + 1) = base ^ c' * (base * base ^ j) := by
        rw [Nat.pow_succ, Nat.pow_add, Nat.mul_assoc, Nat.mul_comm (base ^ j)]
      rw [hb, ← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul,
        ← Nat.div_div_eq_div_mul, Nat.add_mul_div_left _ _ (hp _)]
      generalize t / base ^ c' = q at *
      have : (q + v) / base = q / base := by
        have := Nat.div_add_mod q base
        have hb0 : 0 < base := by decide
        rw [Nat.div_eq_iff hb0]
        rw [Nat.mul_comm] at this
        omega
      rw [this]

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
  t1 : Nat
  t2 : Nat
  t3 : Nat

/-- one more trial. -/
def Counts.add (c : Counts) (t : Trial) : Counts :=
  let y := t.excluded
  ⟨c.n + 1, c.k + cond y 1 0, tallyAdd t.phase y c.t1, tallyAdd t.code2 y c.t2, tallyAdd t.code3 y c.t3⟩

/-- go on with the counts once they are worked out. -/
def Counts.forced {α : Type} (c : Counts) (k : Counts → α) : α :=
  force c.n fun n => force c.k fun e => force c.t1 fun t1 => force c.t2 fun t2 => force c.t3 fun t3 =>
    k ⟨n, e, t1, t2, t3⟩

theorem Counts.forced_eq {α : Type} (c : Counts) (k : Counts → α) : c.forced k = k c := by
  simp only [forced, force_eq]

/-- all of a list, one at a time. -/
def Counts.addAll : List Trial → Counts → Counts
  | [], c => c
  | t :: w, c => (c.add t).forced (addAll w)

/-- no trials. -/
def Counts.zero : Counts := ⟨0, 0, 0, 0, 0⟩

/-- shrink a parent rate by a count, with weight 50. -/
def shrink (c : Nat × Nat) (parent : Rat) : Rat := ((c.2 : Rat) + 50 * parent) / ((c.1 : Rat) + 50)

/-- the rate from the counts. -/
def Counts.rate (c : Counts) (x : Trial) : Rat :=
  shrink (unpack (digit x.code3 c.t3)) (shrink (unpack (digit x.code2 c.t2)) (shrink (unpack (digit x.phase c.t1))
    (if c.n = 0 then 0 else (c.k : Rat) / c.n)))

/-- how many trials pass P, and how many of those excluded the null. -/
def pairCount (l : List Trial) (P : Trial → Bool) : Nat × Nat :=
  (l.countP P, l.countP (fun t => P t && t.excluded))

/-- the digit that holds a pair of counts. -/
def pack (p : Nat × Nat) : Nat := p.1 + 65536 * p.2

theorem unpack_pack (p : Nat × Nat) (h : p.1 < 65536) : unpack (pack p) = p := by
  obtain ⟨a, b⟩ := p
  simp only [unpack, pack] at *
  rw [Prod.mk.injEq]; omega

theorem pairCount_le (l : List Trial) (P : Trial → Bool) :
    (pairCount l P).1 ≤ l.length ∧ (pairCount l P).2 ≤ (pairCount l P).1 := by
  refine ⟨List.countP_le_length, List.countP_mono_left ?_⟩
  intro x _ h; simp only [Bool.and_eq_true] at h; exact h.1

/-- the counts agree with counting the list. -/
structure Counts.Of (c : Counts) (l : List Trial) : Prop where
  n  : c.n = l.length
  k  : c.k = l.countP Trial.excluded
  t1 : ∀ x, digit x c.t1 = pack (pairCount l (fun t => t.phase == x))
  t2 : ∀ x, digit x c.t2 = pack (pairCount l (fun t => t.code2 == x))
  t3 : ∀ x, digit x c.t3 = pack (pairCount l (fun t => t.code3 == x))

theorem of_zero : Counts.zero.Of [] := by
  constructor <;> simp [Counts.zero, digit, pack, pairCount]

theorem pairCount_snoc (l : List Trial) (t : Trial) (P : Trial → Bool) :
    pairCount (l ++ [t]) P =
      if P t then ((pairCount l P).1 + 1, (pairCount l P).2 + cond t.excluded 1 0) else pairCount l P := by
  unfold pairCount
  cases h : P t <;> cases h' : t.excluded <;> simp [List.countP_append, h, h']

theorem tally_step {l : List Trial} {T : Nat} (code : Trial → Nat) (hl : l.length < 65535)
    (h : ∀ x, digit x T = pack (pairCount l (fun t => code t == x))) (t : Trial) (x : Nat) :
    digit x (tallyAdd (code t) t.excluded T) = pack (pairCount (l ++ [t]) (fun t => code t == x)) := by
  have b := pairCount_le l (fun u => code u == code t)
  have hv : digit (code t) T + cond t.excluded 65537 1 < base := by
    rw [h]; unfold pack base; cases t.excluded <;> simp only [Bool.cond_true, Bool.cond_false] <;> omega
  unfold tallyAdd
  rw [digit_add _ _ _ _ hv, pairCount_snoc, h x]
  by_cases e : code t = x
  · subst e
    simp only [ite_true, beq_self_eq_true, pack]
    cases t.excluded <;> simp only [Bool.cond_true, Bool.cond_false] <;> omega
  · simp [e]

theorem coded_lt {t : Trial} (h : t.coded = true) :
    t.phase < 5 ∧ t.condition < 32 ∧ t.condition < conditions.length ∧
    t.intervention < interventions.length ∧ t.intervention < 128 := by
  simp only [Trial.coded, Bool.and_eq_true, Nat.blt_eq] at h
  omega

theorem of_add {c : Counts} {l : List Trial} (h : c.Of l) (hl : l.length < 65535) (t : Trial) :
    (c.add t).Of (l ++ [t]) := by
  constructor
  · simp [Counts.add, h.n]
  · simp only [Counts.add, h.k, List.countP_append]; cases h' : t.excluded <;> simp [h']
  · exact tally_step Trial.phase hl h.t1 t
  · exact tally_step Trial.code2 hl h.t2 t
  · exact tally_step Trial.code3 hl h.t3 t

theorem of_addAll (w : List Trial) : ∀ {c : Counts} {l : List Trial}, c.Of l →
    l.length + w.length < 65536 → (Counts.addAll w c).Of (l ++ w) := by
  induction w with
  | nil => intro c l h _; simpa [Counts.addAll] using h
  | cons t w ih =>
    intro c l h hl
    simp only [List.length_cons] at hl
    have := ih (of_add h (by omega) t) (by simp; omega)
    simpa [Counts.addAll, Counts.forced_eq] using this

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

/-- counting similar trials by code. -/
theorem similar_count (l : List Trial) (hl : l.all Trial.coded = true) (x : Trial) (hx : x.coded = true) :
    ((l.map Trial.record).filter (fun r => similar r.fields x.fields)).length =
      (pairCount l (fun t => t.code3 == x.code3)).1 ∧
    (((l.map Trial.record).filter (fun r => similar r.fields x.fields)).filter (·.excluded)).length =
      (pairCount l (fun t => t.code3 == x.code3)).2 := by
  have bx := coded_lt hx
  have f3 := filter_pair l (fun r => similar r.fields x.fields)
  rwa [pairCount_congr l _ (fun t => t.code3 == x.code3) (by
    intro t ht; have b := coded_lt (List.all_eq_true.mp hl t ht)
    simp only [similar, Trial.record, Trial.fields]
    rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq, Trial.code3, Trial.code2]
    constructor
    · intro ⟨⟨a, b'⟩, c⟩
      have := phase_names _ b.1 _ bx.1 a
      have := condition_names _ b.2.2.1 _ bx.2.2.1 b'
      have := intervention_names _ b.2.2.2.1 _ bx.2.2.2.1 c
      omega
    · intro e
      have a : t.phase = x.phase := by omega
      have b' : t.condition = x.condition := by omega
      have c : t.intervention = x.intervention := by omega
      rw [a, b', c]; simp)] at f3

/-- the counts give the paper's shrunk rate. -/
theorem fast_eq {c : Counts} {l : List Trial} (h : c.Of l) (hn : l.length < 65536) (hl : l.all Trial.coded = true)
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
  have u : ∀ P : Trial → Bool, unpack (pack (pairCount l P)) = pairCount l P :=
    fun P => unpack_pack _ (Nat.lt_of_le_of_lt (pairCount_le l P).1 hn)
  rw [h.t1, h.t2, h.t3, u, u, u, h.n, h.k]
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

/-- go on with a pair once both its numbers are worked out. -/
def forcePair {α : Type} (p : Nat × Nat) (k : Nat × Nat → α) : α :=
  force p.1 fun a => force p.2 fun b => k (a, b)

theorem forcePair_eq {α : Type} (p : Nat × Nat) (k : Nat × Nat → α) : forcePair p k = k p := by
  simp [forcePair, force_eq]

/-- the rate from the counts, as a fraction with trial x's outcome. -/
def Counts.frac (c : Counts) (x : Trial) : Frac :=
  forcePair (cond (Nat.beq c.n 0) (0, 1) (c.k, c.n)) fun p0 =>
  force x.code2 fun c2 => force (128 * c2 + x.intervention) fun c3 =>
  forcePair (unpack (digit x.phase c.t1)) fun n1 => forcePair (shrinkF n1 p0) fun p1 =>
  forcePair (unpack (digit c2 c.t2)) fun n2 => forcePair (shrinkF n2 p1) fun p2 =>
  forcePair (unpack (digit c3 c.t3)) fun n3 => forcePair (shrinkF n3 p2) fun p3 => ⟨p3.1, p3.2, x.excluded⟩

theorem frac_def (c : Counts) (x : Trial) : c.frac x =
    let r := shrinkF (unpack (digit x.code3 c.t3)) (shrinkF (unpack (digit x.code2 c.t2)) (shrinkF (unpack (digit x.phase c.t1))
      (cond (Nat.beq c.n 0) (0, 1) (c.k, c.n))))
    ⟨r.1, r.2, x.excluded⟩ := by
  simp only [Counts.frac, force_eq, forcePair_eq]; rfl

theorem frac_eq (c : Counts) (x : Trial) :
    0 < (c.frac x).den ∧ (c.frac x).pair = (c.rate x, x.excluded) := by
  have h0 : 0 < (cond (Nat.beq c.n 0) (0, 1) (c.k, c.n) : Nat × Nat).2 := by
    cases h : c.n <;> simp
  have e0 : (((cond (Nat.beq c.n 0) (0, 1) (c.k, c.n) : Nat × Nat).1 : Nat) : Rat) /
      ((cond (Nat.beq c.n 0) (0, 1) (c.k, c.n) : Nat × Nat).2 : Nat) =
      if c.n = 0 then 0 else (c.k : Rat) / c.n := by
    cases h : c.n <;> simp [Rat.div_def]
  have a := shrinkF_eq (unpack (digit x.phase c.t1)) _ h0
  have b := shrinkF_eq (unpack (digit x.code2 c.t2)) _ a.1
  have d := shrinkF_eq (unpack (digit x.code3 c.t3)) _ b.1
  rw [frac_def]
  refine ⟨d.1, ?_⟩
  simp only [Frac.pair, Counts.rate]
  rw [d.2, b.2, a.2, e0]

end Organum.Results

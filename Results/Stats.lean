import Results.Words

/-!
# Results.Stats

The statistics the paper reports for a list of predictions with their outcomes,
and how the kernel works them out: each needs only the sums of p, p², p³, p⁴ and
of p over the trials that came true. `Sums` encloses those sums between whole
numbers, and the theorems below carry the enclosure to each statistic.
-/

namespace Organum.Results
open Organum

/-- predictions with their outcomes. -/
abbrev Scored := List (Rat × Bool)

/-- the share of trials whose result excluded the null. -/
def observed (l : Scored) : Rat := (l.countP (·.2) : Rat) / l.length

/-- the mean prediction. -/
def meanPrediction (l : Scored) : Rat := (l.map (·.1)).sum / l.length

/-- the square of Spiegelhalter's Z: Σ (y − p)(1 − 2p), squared, over
    Σ (1 − 2p)² p (1 − p). -/
def spiegelhalter2 (l : Scored) : Rat :=
  (l.map (fun x => ((if x.2 then 1 else 0) - x.1) * (1 - 2 * x.1))).sum ^ 2 /
  (l.map (fun x => (1 - 2 * x.1) ^ 2 * x.1 * (1 - x.1))).sum

/-- the two-sided p-value of a standard normal z, by the paper's `normalCdf`. -/
def twoSided (z : Rat) : Rat := 2 * (1 - normalCdf z)

/-- a test statistic whose square is z2 has a two-sided p-value that prints as s:
    z lies between two numbers whose p-values both print as s. -/
def PValuePrints (z2 : Rat) (s : String) : Prop :=
  ∃ a b : Rat, 0 ≤ a ∧ 0 ≤ b ∧ a ^ 2 ≤ z2 ∧ z2 ≤ b ^ 2 ∧
    Prints (twoSided a) s ∧ Prints (twoSided b) s

/-- a predicted probability written as a fraction of whole numbers, with its outcome. -/
structure Frac where
  num : Nat
  den : Nat
  y   : Bool

/-- the fraction as a prediction. -/
def Frac.pair (f : Frac) : Rat × Bool := ((f.num : Rat) / f.den, f.y)

/-- one unit in the enclosures below: 10⁻¹². -/
def grid : Nat := 1000000000000

/-- sums over predictions, each times 10¹² and cut to a whole number term by term. -/
structure Sums where
  n  : Nat
  y  : Nat
  p1 : Nat
  p2 : Nat
  p3 : Nat
  p4 : Nat
  yp : Nat
  deriving DecidableEq

/-- the sum of the j-th powers of the predictions. -/
def powSum (j : Nat) (l : Scored) : Rat := (l.map (fun x => x.1 ^ j)).sum
/-- the sum of the predictions over the trials that came true. -/
def hitSum (l : Scored) : Rat := (l.map (fun x => if x.2 then x.1 else 0)).sum

/-- the sums are right to within one unit per trial. -/
structure Sums.Of (s : Sums) (l : Scored) : Prop where
  n   : s.n = l.length
  y   : s.y = l.countP (·.2)
  p1  : (s.p1 : Rat) ≤ grid * powSum 1 l ∧ grid * powSum 1 l ≤ (s.p1 : Rat) + s.n
  p2  : (s.p2 : Rat) ≤ grid * powSum 2 l ∧ grid * powSum 2 l ≤ (s.p2 : Rat) + s.n
  p3  : (s.p3 : Rat) ≤ grid * powSum 3 l ∧ grid * powSum 3 l ≤ (s.p3 : Rat) + s.n
  p4  : (s.p4 : Rat) ≤ grid * powSum 4 l ∧ grid * powSum 4 l ≤ (s.p4 : Rat) + s.n
  yp  : (s.yp : Rat) ≤ grid * hitSum l ∧ grid * hitSum l ≤ (s.yp : Rat) + s.n

/-- add one prediction. -/
def Sums.add (s : Sums) (f : Frac) : Sums :=
  let a := f.num
  let b := f.den
  let g := grid * a
  ⟨s.n + 1, s.y + cond f.y 1 0, s.p1 + g / b, s.p2 + g * a / (b * b),
   s.p3 + g * a * a / (b * b * b), s.p4 + g * a * a * a / (b * b * b * b),
   s.yp + cond f.y (g / b) 0⟩

/-- all sums, forcing each total as it goes so that the kernel never nests deeply. -/
def sums : List Frac → Sums → Sums
  | [], s => s
  | f :: l, s =>
    cond (Nat.beq s.n s.n && Nat.beq s.y s.y && Nat.beq s.p1 s.p1 && Nat.beq s.p2 s.p2 &&
      Nat.beq s.p3 s.p3 && Nat.beq s.p4 s.p4 && Nat.beq s.yp s.yp) (sums l (s.add f)) s

theorem sums_cons (f : Frac) (l : List Frac) (s : Sums) : sums (f :: l) s = sums l (s.add f) := by
  simp [sums]

theorem cut (a b : Nat) (hb : 0 < b) :
    ((a / b : Nat) : Rat) ≤ (a : Rat) / b ∧ (a : Rat) / b ≤ ((a / b : Nat) : Rat) + 1 := by
  have hB : (0 : Rat) < b := by exact_mod_cast hb
  have hi : (0 : Rat) ≤ (b : Rat)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hB)
  have hc : (b : Rat) * (b : Rat)⁻¹ = 1 := Rat.mul_inv_cancel _ (Rat.ne_of_gt hB)
  have e : (a : Rat) = b * ((a / b : Nat) : Rat) + ((a % b : Nat) : Rat) := by
    exact_mod_cast (Nat.div_add_mod a b).symm
  have r0 : (0 : Rat) ≤ ((a % b : Nat) : Rat) := by exact_mod_cast Nat.zero_le _
  have r1 : ((a % b : Nat) : Rat) ≤ b := by exact_mod_cast Nat.le_of_lt (Nat.mod_lt a hb)
  have m0 := Rat.mul_nonneg r0 hi
  have m1 := Rat.mul_le_mul_of_nonneg_right r1 hi
  rw [hc] at m1
  have q : (a : Rat) / b = ((a / b : Nat) : Rat) + ((a % b : Nat) : Rat) * (b : Rat)⁻¹ := by
    rw [Rat.div_def]
    generalize (b : Rat)⁻¹ = i at *
    generalize ((a / b : Nat) : Rat) = q at *
    grind
  constructor <;> grind

theorem Sums.of_add {s : Sums} {l : Scored} (h : s.Of l) (f : Frac) (hf : 0 < f.den) :
    (s.add f).Of (l ++ [f.pair]) := by
  have hB : (f.den : Rat) ≠ 0 := by exact_mod_cast Nat.pos_iff_ne_zero.mp hf
  have c1 := cut (grid * f.num) f.den hf
  have c2 := cut (grid * f.num * f.num) (f.den * f.den) (Nat.mul_pos hf hf)
  have c3 := cut (grid * f.num * f.num * f.num) (f.den * f.den * f.den)
    (Nat.mul_pos (Nat.mul_pos hf hf) hf)
  have c4 := cut (grid * f.num * f.num * f.num * f.num) (f.den * f.den * f.den * f.den)
    (Nat.mul_pos (Nat.mul_pos (Nat.mul_pos hf hf) hf) hf)
  have e1 : ((grid * f.num : Nat) : Rat) / (f.den : Nat) = grid * ((f.num : Rat) / f.den) := by
    push_cast; grind
  have e2 : ((grid * f.num * f.num : Nat) : Rat) / (f.den * f.den : Nat) = grid * ((f.num : Rat) / f.den) ^ 2 := by
    push_cast; grind
  have e3 : ((grid * f.num * f.num * f.num : Nat) : Rat) / (f.den * f.den * f.den : Nat) =
      grid * ((f.num : Rat) / f.den) ^ 3 := by push_cast; grind
  have e4 : ((grid * f.num * f.num * f.num * f.num : Nat) : Rat) / (f.den * f.den * f.den * f.den : Nat) =
      grid * ((f.num : Rat) / f.den) ^ 4 := by push_cast; grind
  rw [e1] at c1; rw [e2] at c2; rw [e3] at c3; rw [e4] at c4
  obtain ⟨hn, hy, h1, h2, h3, h4, h5⟩ := h
  constructor
  · simp [Sums.add, hn]
  · simp only [Sums.add, hy, List.countP_append]; cases h' : f.y <;> simp [Frac.pair, h']
  all_goals
    simp only [Sums.add, powSum, hitSum, List.map_append, List.map_cons, List.map_nil,
      List.sum_append, List.sum_cons, List.sum_nil, Frac.pair] at *
    push_cast
  · grind
  · grind
  · grind
  · grind
  · cases h' : f.y <;> simp <;> grind

theorem sums_of (fs : List Frac) : ∀ (s : Sums) (l : Scored), s.Of l →
    fs.all (fun f => Nat.blt 0 f.den) = true → (sums fs s).Of (l ++ fs.map Frac.pair) := by
  induction fs with
  | nil => intro s l h _; simpa [sums] using h
  | cons f fs ih =>
    intro s l h hd
    simp only [List.all_cons, Bool.and_eq_true, Nat.blt_eq] at hd
    rw [sums_cons]
    simpa using ih _ _ (Sums.of_add h f hd.1) hd.2

/-- the sums of an empty list. -/
def Sums.zero : Sums := ⟨0, 0, 0, 0, 0, 0, 0⟩

theorem Sums.of_zero : Sums.zero.Of [] := by
  constructor <;> simp [Sums.zero, powSum, hitSum] <;> grind

/-- the sums of a list of fractions enclose the sums of its predictions. -/
theorem sums_spec (fs : List Frac) (h : fs.all (fun f => Nat.blt 0 f.den) = true) :
    (sums fs .zero).Of (fs.map Frac.pair) := by
  simpa using sums_of fs _ _ Sums.of_zero h

/-! ## From the sums to each statistic -/

theorem brier_sum (l : Scored) : (l.map (fun x => brier x.1 x.2)).sum =
    powSum 2 l - 2 * hitSum l + l.countP (·.2) := by
  induction l with
  | nil => simp [powSum, hitSum] <;> grind
  | cons x l ih =>
    simp only [powSum, hitSum, List.map_cons, List.sum_cons, List.countP_cons] at *
    rw [ih]; simp only [brier]
    cases x.2 <;> simp <;> grind

theorem spieg_num (l : Scored) :
    (l.map (fun x => ((if x.2 then 1 else 0) - x.1) * (1 - 2 * x.1))).sum =
    l.countP (·.2) - powSum 1 l - 2 * hitSum l + 2 * powSum 2 l := by
  induction l with
  | nil => simp [powSum, hitSum] <;> grind
  | cons x l ih =>
    simp only [powSum, hitSum, List.map_cons, List.sum_cons, List.countP_cons] at *
    rw [ih]
    cases x.2 <;> simp <;> grind

theorem spieg_den (l : Scored) :
    (l.map (fun x => (1 - 2 * x.1) ^ 2 * x.1 * (1 - x.1))).sum =
    powSum 1 l - 5 * powSum 2 l + 8 * powSum 3 l - 4 * powSum 4 l := by
  induction l with
  | nil => simp [powSum] <;> grind
  | cons x l ih =>
    simp only [powSum, List.map_cons, List.sum_cons] at *
    rw [ih]; grind

theorem powSum_one (l : Scored) : powSum 1 l = (l.map (·.1)).sum := by
  unfold powSum; congr 1; apply List.map_congr_left; intro x _; grind

theorem Sums.Of.pos {s : Sums} {l : Scored} (h : s.Of l) (h0 : 0 < s.n) :
    (0 : Rat) < l.length := by rw [h.n] at h0; exact_mod_cast h0

theorem observed_eq {s : Sums} {l : Scored} (h : s.Of l) : observed l = (s.y : Rat) / s.n := by
  unfold observed; rw [h.n, h.y]

theorem div_bounds {a x b n : Rat} (hn : 0 < n) (h1 : a ≤ grid * x) (h2 : grid * x ≤ b) :
    a / (grid * n) ≤ x / n ∧ x / n ≤ b / (grid * n) := by
  have hg : (0 : Rat) < grid := by decide
  have hgn := Rat.mul_pos hg hn
  have e : x / n = (grid * x) / (grid * n) := by grind
  rw [e]
  have hi : (0 : Rat) ≤ (grid * n)⁻¹ := Rat.le_of_lt (Rat.inv_pos.mpr hgn)
  simp only [Rat.div_def]
  exact ⟨Rat.mul_le_mul_of_nonneg_right h1 hi, Rat.mul_le_mul_of_nonneg_right h2 hi⟩

/-- the mean prediction prints as s when both ends of its enclosure do. -/
theorem meanPrediction_prints {s : Sums} {l : Scored} (h : s.Of l) (h0 : 0 < s.n) (t : String)
    (hl : Prints ((s.p1 : Rat) / (grid * s.n)) t) (hh : Prints (((s.p1 : Rat) + s.n) / (grid * s.n)) t) :
    Prints (meanPrediction l) t := by
  have b := div_bounds (h.pos h0) h.p1.1 h.p1.2
  rw [← h.n] at b
  unfold meanPrediction; rw [← h.n, ← powSum_one]
  exact prints_between b.1 b.2 hl hh

/-- observed rate minus mean prediction, within its enclosure. -/
theorem gap_prints {s : Sums} {l : Scored} (h : s.Of l) (h0 : 0 < s.n) (t : String)
    (hl : Prints ((s.y : Rat) / s.n - ((s.p1 : Rat) + s.n) / (grid * s.n)) t)
    (hh : Prints ((s.y : Rat) / s.n - (s.p1 : Rat) / (grid * s.n)) t) :
    Prints (observed l - meanPrediction l) t := by
  have b := div_bounds (h.pos h0) h.p1.1 h.p1.2
  rw [← h.n] at b
  rw [observed_eq h]; unfold meanPrediction; rw [← h.n, ← powSum_one]
  refine prints_between ?_ ?_ hl hh <;> grind

/-- the ends of the Brier score's enclosure. -/
def Sums.brierLo (s : Sums) : Rat := ((s.p2 : Rat) - 2 * (s.yp + s.n) + grid * s.y) / (grid * s.n)
/-- the upper end. -/
def Sums.brierHi (s : Sums) : Rat := ((s.p2 : Rat) + s.n - 2 * s.yp + grid * s.y) / (grid * s.n)

theorem brier_bounds {s : Sums} {l : Scored} (h : s.Of l) (h0 : 0 < s.n) :
    s.brierLo ≤ meanBrier l ∧ meanBrier l ≤ s.brierHi := by
  have hl : l.length ≠ 0 := by rw [← h.n]; omega
  unfold meanBrier Sums.brierLo Sums.brierHi
  rw [ite_eq_right hl, brier_sum, h.n, ← h.y]
  apply div_bounds (h.pos h0)
  · have a := h.p2.1; have b := h.yp.2; rw [h.n] at b; grind
  · have a := h.p2.2; have b := h.yp.1; rw [h.n] at a; grind

/-- the mean Brier score prints as t when both ends of its enclosure do. -/
theorem brier_prints {s : Sums} {l : Scored} (h : s.Of l) (h0 : 0 < s.n) (t : String)
    (hl : Prints s.brierLo t) (hh : Prints s.brierHi t) : Prints (meanBrier l) t :=
  prints_between (brier_bounds h h0).1 (brier_bounds h h0).2 hl hh

end Organum.Results

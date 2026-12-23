import Results.Stats

/-!
# Results.Cox

Cox recalibration: fit outcome ~ a + b · logit(prediction). Core Lean has no real
numbers, so `ln`, `exp` and the logistic function are worked out here on whole
numbers in units of 10⁻¹⁵. How close they are to the real functions is not proved.
A fit is not searched for: a pair (a, b) is given, and `CoxFit` says that it solves
the two equations that define the best fit.
-/

namespace Organum.Results
open Organum

/-- one, in units of 10⁻¹⁵. -/
def one15 : Nat := 1000000000000000

/-- z + z³/3 + z⁵/5 + …, from the powers of z (z2 is z²). -/
def oddSeries : Nat → Nat → Nat → Nat → Nat → Nat
  | 0, _, _, _, total => total
  | j + 1, z2, z, d, total =>
    force (total + z / d) fun total => force (z * z2 / one15) fun z => oddSeries j z2 z (d + 2) total

/-- the natural logarithm of a whole number n ≥ 1: n is 2ᵏ · m with 1 ≤ m < 2, and
    ln m = 2 (z + z³/3 + …) with z = (m − 1)/(m + 1). -/
def ln15 (n : Nat) : Nat :=
  force n.log2 fun k => force (n * one15 / 2 ^ k) fun m =>
  force ((m - one15) * one15 / (m + one15)) fun z => force (z * z / one15) fun z2 =>
  k * 693147180559945 + 2 * oddSeries 16 z2 z 1 0

/-- 1 + s + s²/2 + … -/
def expSeries : Nat → Nat → Nat → Nat → Nat → Nat
  | 0, _, _, _, total => total
  | j + 1, s, t, i, total =>
    force (total + t) fun total => force (t * s / (one15 * i)) fun t => expSeries j s t (i + 1) total

/-- square j times. -/
def squares : Nat → Nat → Nat
  | 0, e => e
  | j + 1, e => force (e * e / one15) (squares j)

/-- the exponential of t ≥ 0: the series at t/256, squared eight times. -/
def exp15 (t : Nat) : Nat :=
  force (t / 256) fun s => force (expSeries 9 s one15 1 0) (squares 8)

/-- the logistic function 1/(1 + e⁻ᵗ). -/
def logistic15 : Int → Nat
  | .ofNat t => force (exp15 t) fun e => one15 * e / (one15 + e)
  | .negSucc t => force (exp15 (t + 1)) fun e => one15 * one15 / (one15 + e)

/-- a prediction in units of 10⁻¹⁵, kept within [0.005, 0.995] as in the locked plan. -/
def clip (u : Nat) : Nat :=
  force (Nat.min (Nat.max u 5000000000000) 995000000000000) id

/-- the sums a fit needs: the two score equations, the information matrix, and the
    log-likelihood gained over predicting as stated (a = 0, b = 1). -/
structure CoxSums where
  score0 : Int
  score1 : Int
  info00 : Nat
  info01 : Int
  info11 : Nat
  gain   : Int
  deriving DecidableEq

/-- all zero. -/
def CoxSums.zero : CoxSums := ⟨0, 0, 0, 0, 0, 0⟩

/-- one trial: u is its prediction, y its outcome; go on with the new sums. -/
def coxStep {α : Type} (a b : Int) (u : Nat) (y : Bool) (c : CoxSums) (k : CoxSums → α) : α :=
  force (ln15 u) fun lu => force (ln15 (one15 - u)) fun lv => forceInt ((lu : Int) - lv) fun x =>
  force (logistic15 (a + b * x / one15)) fun m =>
  force (m * (one15 - m) / one15) fun w => forceInt (cond y ((one15 : Int) - m) (-m)) fun r =>
  forceInt (w * x / one15) fun wx =>
  forceInt (c.score0 + r) fun s0 => forceInt (c.score1 + r * x / one15) fun s1 =>
  force (c.info00 + w) fun h0 => forceInt (c.info01 + wx) fun h1 =>
  force (c.info11 + (wx * x / one15).toNat) fun h2 =>
  forceInt (c.gain + cond y ((ln15 m : Int) - lu) ((ln15 (one15 - m) : Int) - lv)) fun g =>
  k ⟨s0, s1, h0, h1, h2, g⟩

/-- the sums over a list. -/
def coxSums (a b : Int) : List (Nat × Bool) → CoxSums → CoxSums
  | [], c => c
  | (u, y) :: l, c => force u fun u => coxStep a b (clip u) y c (coxSums a b l)

theorem coxStep_eq {α : Type} (a b : Int) (u : Nat) (y : Bool) (c : CoxSums) (k : CoxSums → α) :
    coxStep a b u y c k = k (coxStep a b u y c id) := by
  simp only [coxStep, force_eq, forceInt_eq, id]

theorem coxSums_append (a b : Int) (l1 l2 : List (Nat × Bool)) : ∀ c,
    coxSums a b (l1 ++ l2) c = coxSums a b l2 (coxSums a b l1 c) := by
  induction l1 with
  | nil => intro c; rfl
  | cons x l1 ih =>
    intro c
    obtain ⟨u, y⟩ := x
    simp only [List.cons_append, coxSums, force_eq]
    rw [coxStep_eq a b _ y c (coxSums a b (l1 ++ l2)), coxStep_eq a b _ y c (coxSums a b l1), ih]

/-- predictions in units of 10⁻¹⁵, cut to whole numbers, with their outcomes. -/
def units (l : Scored) : List (Nat × Bool) := l.map (fun x => ((x.1 * ((one15 : Nat) : Rat)).floor.toNat, x.2))

/-- the same from fractions. -/
def fracUnits (l : List Frac) : List (Nat × Bool) := l.map (fun f => (f.num * one15 / f.den, f.y))

theorem floor_frac (a b : Nat) (hb : 0 < b) : ((a : Rat) / b).floor = ((a / b : Nat) : Int) := by
  have h := cut a b hb
  have hB : (0 : Rat) < b := by exact_mod_cast hb
  have lt : (a : Rat) / b < (((a / b : Nat) : Int) + 1 : Int) := by
    rw [Rat.div_lt_iff hB]
    have := Nat.lt_div_mul_add (a := a) hb
    have e : a < (a / b + 1) * b := by rw [Nat.add_mul]; omega
    have : ((a : Nat) : Rat) < (((a / b + 1) * b : Nat) : Rat) := by exact_mod_cast e
    push_cast at *
    exact this
  apply Int.le_antisymm
  · have := Rat.floor_lt_iff.mpr lt; omega
  · exact Rat.le_floor_iff.mpr (by exact_mod_cast h.1)

theorem units_eq (fs : List Frac) (h : fs.all (fun f => Nat.blt 0 f.den) = true) :
    units (fs.map Frac.pair) = fracUnits fs := by
  simp only [units, fracUnits, List.map_map]
  apply List.map_congr_left
  intro f hf
  have hd : 0 < f.den := by simpa using List.all_eq_true.mp h f hf
  have hB : (f.den : Rat) ≠ 0 := by exact_mod_cast Nat.pos_iff_ne_zero.mp hd
  have : ((f.num : Rat) / f.den) * ((one15 : Nat) : Rat) = ((f.num * one15 : Nat) : Rat) / f.den := by
    push_cast; grind
  simp only [Function.comp, Frac.pair]
  rw [this, floor_frac _ _ hd]; rfl

/-- the sums at a and b (in units of 10⁻¹⁵). -/
def cox (l : Scored) (a b : Int) : CoxSums := coxSums a b (units l) .zero

/-- (a, b) solves the equations of the best fit: the errors y − m, and the errors
    times logit p, both sum to nothing, to within a millionth. -/
def CoxFit (l : Scored) (a b : Int) : Prop :=
  (cox l a b).score0.natAbs ≤ 1000000000 ∧ (cox l a b).score1.natAbs ≤ 1000000000

namespace CoxSums

/-- a number in units of 10⁻¹⁵ as a rational. -/
def rat15 (n : Int) : Rat := (n : Rat) / one15

/-- the likelihood-ratio statistic for a = 0 and b = 1. -/
def lr (c : CoxSums) : Rat := 2 * rat15 c.gain

/-- its p-value: with two degrees of freedom the chi-square tail is e^(−LR/2). -/
def pValue (c : CoxSums) : Rat := (one15 : Rat) / (exp15 c.gain.toNat : Nat)

/-- the determinant of the information matrix. -/
def det (c : CoxSums) : Rat := rat15 c.info00 * rat15 c.info11 - rat15 c.info01 ^ 2

/-- the variance of the intercept. -/
def varA (c : CoxSums) : Rat := rat15 c.info11 / c.det

/-- the variance of the slope. -/
def varB (c : CoxSums) : Rat := rat15 c.info00 / c.det

end CoxSums

end Organum.Results

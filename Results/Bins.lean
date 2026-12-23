import Results.Locked
import Results.Gate

/-!
# Results.Bins

Fig. 2's chart: the 5,079 past trials of Part A in the order of their predictions, cut
into five bins of equal size. The kernel sorts all of them; equal predictions keep the
order of the trials, as in the locked scorer. (This matters: at each of the four cuts
the predictions on both sides are equal.)

Imports `Results.Locked` also so that the two are not built at once, which would need
about 14 GB of memory.
-/

namespace Organum.Results
open Organum

/-- go on with a list once every number in it is worked out. -/
def forceFracs {α : Type} : List Frac → (List Frac → α) → α
  | [], k => k []
  | f :: l, k => force f.num fun a => force f.den fun b => forceBool f.y fun y =>
      forceFracs l fun r => k (⟨a, b, y⟩ :: r)

/-- `forceFracs` changes nothing but the order of work. -/
theorem forceFracs_eq {α : Type} (l : List Frac) (k : List Frac → α) : forceFracs l k = k l := by
  induction l generalizing k with
  | nil => rfl
  | cons f l ih => simp only [forceFracs, force_eq, forceBool_eq, ih]

/-- `join` on fractions, compared by whole numbers. -/
def joinF : Nat → List Frac → List Frac → List Frac
  | 0, _, _ => []
  | _ + 1, [], m => m
  | _ + 1, l, [] => l
  | n + 1, x :: l, y :: m =>
    cond (Nat.ble (x.num * y.den) (y.num * x.den)) (x :: joinF n l (y :: m)) (y :: joinF n (x :: l) m)

/-- `sortHalves` on fractions. -/
def sortF : Nat → List Frac → List Frac
  | 0, l => l
  | n + 1, l => cond (Nat.ble l.length 1) l
      (forceFracs (sortF n (l.take (l.length / 2))) fun a => forceFracs (sortF n (l.drop (l.length / 2))) fun b =>
        joinF l.length a b)

/-- comparing two fractions by whole numbers is comparing them as predictions. -/
theorem frac_le {x y : Frac} (hx : 0 < x.den) (hy : 0 < y.den) :
    Nat.ble (x.num * y.den) (y.num * x.den) = decide (x.pair.1 ≤ y.pair.1) := by
  have hX : (0 : Rat) < x.den := by exact_mod_cast hx
  have hY : (0 : Rat) < y.den := by exact_mod_cast hy
  have hXY := Rat.mul_pos hX hY
  have a : x.pair.1 * (x.den * y.den) = ((x.num * y.den : Nat) : Rat) := by
    simp only [Frac.pair]; push_cast; grind
  have b : y.pair.1 * (x.den * y.den) = ((y.num * x.den : Nat) : Rat) := by
    simp only [Frac.pair]; push_cast; grind
  have e : (x.pair.1 ≤ y.pair.1) ↔ x.num * y.den ≤ y.num * x.den := by
    constructor
    · intro h
      have k := Rat.mul_le_mul_of_nonneg_right h (Rat.le_of_lt hXY)
      rw [a, b] at k; exact_mod_cast k
    · intro h
      apply Rat.not_lt.mp; intro c
      have k := Rat.mul_lt_mul_of_pos_right c hXY
      rw [a, b] at k
      have k : y.num * x.den < x.num * y.den := by exact_mod_cast k
      omega
  rw [Bool.eq_iff_iff, decide_eq_true_iff, e, Nat.ble_eq]

/-- `joinF` is `join`, and keeps the denominators positive. -/
theorem joinF_eq (n : Nat) : ∀ l m : List Frac, (∀ f ∈ l, 0 < f.den) → (∀ f ∈ m, 0 < f.den) →
    (joinF n l m).map Frac.pair = join n (l.map Frac.pair) (m.map Frac.pair) ∧ ∀ f ∈ joinF n l m, 0 < f.den := by
  induction n with
  | zero => intro l m _ _; exact ⟨rfl, by simp [joinF]⟩
  | succ n ih =>
    intro l m hl hm
    match l, m with
    | [], m => exact ⟨by simp [joinF, join], hm⟩
    | x :: l, [] => exact ⟨by simp [joinF, join], hl⟩
    | x :: l, y :: m =>
      have hx := List.forall_mem_cons.mp hl
      have hy := List.forall_mem_cons.mp hm
      have a := ih l (y :: m) hx.2 hm
      have b := ih (x :: l) m hl hy.2
      simp only [joinF, frac_le hx.1 hy.1, List.map_cons, join]
      by_cases c : x.pair.1 ≤ y.pair.1
      · simp only [c, decide_true, Bool.cond_true, ite_true, List.map_cons, a.1, List.mem_cons, forall_eq_or_imp]
        exact ⟨trivial, hx.1, a.2⟩
      · simp only [c, decide_false, Bool.cond_false, ite_false, List.map_cons, b.1, List.mem_cons, forall_eq_or_imp]
        exact ⟨trivial, hy.1, b.2⟩

/-- `sortF` is `sortHalves`, and keeps the denominators positive. -/
theorem sortF_eq (n : Nat) : ∀ l : List Frac, (∀ f ∈ l, 0 < f.den) →
    (sortF n l).map Frac.pair = sortHalves n (l.map Frac.pair) ∧ ∀ f ∈ sortF n l, 0 < f.den := by
  induction n with
  | zero => intro l h; exact ⟨rfl, h⟩
  | succ n ih =>
    intro l h
    simp only [sortF, sortHalves, forceFracs_eq, List.length_map]
    cases Nat.ble l.length 1
    · have a := ih (l.take (l.length / 2)) (fun f hf => h f (List.mem_of_mem_take hf))
      have b := ih (l.drop (l.length / 2)) (fun f hf => h f (List.mem_of_mem_drop hf))
      have c := joinF_eq l.length _ _ a.2 b.2
      simp only [Bool.cond_false]
      rw [c.1, a.1, b.1, List.map_take, List.map_drop]
      exact ⟨rfl, c.2⟩
    · exact ⟨rfl, h⟩

/-- bin j of five among n sorted predictions. -/
def cutBin {α : Type} (n j : Nat) (s : List α) : List α := (s.drop (j * n / 5)).take ((j + 1) * n / 5 - j * n / 5)

/-- Part A's predictions as fractions, sorted. -/
def sortedA : List Frac := sortF 5079 (rollingFast start2012 halfYears)

/-- the sums over each of the five bins. -/
def binSums : List Sums :=
  [⟨1015, 331, 354275895427126, 125100466279702, 44654215392389, 16098242458137, 115716953015530⟩,
   ⟨1016, 436, 472500279123964, 220785239948321, 103646044369468, 48875891617028, 203997467263880⟩,
   ⟨1016, 534, 553373841440567, 301712543525336, 164670416486996, 89966830570112, 291645043903065⟩,
   ⟨1016, 587, 625480299569400, 385717937260842, 238265962289065, 147430800736457, 362716153117108⟩,
   ⟨1016, 727, 739658993605570, 540350752750655, 396093940912390, 291315819998295, 531985253288855⟩]

/-- the kernel sorts the 5,079 predictions and adds up each bin. -/
theorem binSums_eq : (List.range 5).map (fun j => sums (cutBin 5079 j sortedA) .zero) = binSums := by
  have h : (forceFracs (rollingFast start2012 halfYears) fun l => forceFracs (sortF 5079 l) fun s =>
      (List.range 5).map (fun j => sums (cutBin 5079 j s) .zero)) = binSums := by decide +kernel
  simpa only [forceFracs_eq, sortedA] using h

/-- how many trials Part A has. -/
theorem partA_length : partA.length = 5079 := sumsA_of.n.symm

/-- bin j of Part A. -/
def binA (j : Nat) : Scored := (fifths partA).getD j []

/-- the sums enclose those of bin j. -/
theorem binA_of (j : Nat) (hj : j < 5) : (binSums.getD j .zero).Of (binA j) := by
  have d : ∀ f ∈ rollingFast start2012 halfYears, 0 < f.den := fun f hf => by
    simpa using List.all_eq_true.mp (rolling_den halfYears start2012) f hf
  have s := sortF_eq 5079 _ d
  have e : binA j = (cutBin 5079 j sortedA).map Frac.pair := by
    have r : sorted partA = sortedA.map Frac.pair := by
      unfold sorted sortedA; rw [partA_length, s.1, ← partA_fast]
    unfold binA fifths cutBin
    simp only [partA_length, r, List.map_take, List.map_drop]
    simp [List.getD, hj]
  have q : binSums.getD j .zero = sums (cutBin 5079 j sortedA) .zero := by
    rw [← binSums_eq]; simp [List.getD, hj]
  rw [e, q]
  refine sums_spec _ (List.all_eq_true.mpr fun f hf => ?_)
  simpa using s.2 f (List.mem_of_mem_drop (List.mem_of_mem_take hf))

/-! ### The first bin -/

/-- how many trials it has. -/
theorem partA_bin1_n : (binA 0).length = 1015 := (binA_of 0 (by decide)).n.symm

/-- how many of them excluded no effect. -/
theorem partA_bin1_hits : (binA 0).countP (·.2) = 331 := (binA_of 0 (by decide)).y.symm

/-- its mean prediction. -/
theorem partA_bin1_mean : Prints (meanPrediction (binA 0)) "0.349040" :=
  meanPrediction_prints (binA_of 0 (by decide)) (by decide) _ (by decide +kernel) (by decide +kernel)

/-- its observed rate. -/
theorem partA_bin1_observed : Prints (observed (binA 0)) "0.326108" := by
  rw [observed_eq (binA_of 0 (by decide))]; decide +kernel

/-- the 95% interval of the observed rate, in percent. -/
theorem partA_bin1_interval : WilsonPrints ((binA 0).countP (·.2)) (binA 0).length "29.8" "35.6" := by
  rw [partA_bin1_n, partA_bin1_hits]; exact wilson_prints (by decide +kernel)

/-! ### The second bin -/

/-- how many trials it has. -/
theorem partA_bin2_n : (binA 1).length = 1016 := (binA_of 1 (by decide)).n.symm

/-- how many of them excluded no effect. -/
theorem partA_bin2_hits : (binA 1).countP (·.2) = 436 := (binA_of 1 (by decide)).y.symm

/-- its mean prediction. -/
theorem partA_bin2_mean : Prints (meanPrediction (binA 1)) "0.465059" :=
  meanPrediction_prints (binA_of 1 (by decide)) (by decide) _ (by decide +kernel) (by decide +kernel)

/-- its observed rate. -/
theorem partA_bin2_observed : Prints (observed (binA 1)) "0.429134" := by
  rw [observed_eq (binA_of 1 (by decide))]; decide +kernel

/-- the 95% interval of the observed rate, in percent. -/
theorem partA_bin2_interval : WilsonPrints ((binA 1).countP (·.2)) (binA 1).length "39.9" "46.0" := by
  rw [partA_bin2_n, partA_bin2_hits]; exact wilson_prints (by decide +kernel)

/-! ### The third bin -/

/-- how many trials it has. -/
theorem partA_bin3_n : (binA 2).length = 1016 := (binA_of 2 (by decide)).n.symm

/-- how many of them excluded no effect. -/
theorem partA_bin3_hits : (binA 2).countP (·.2) = 534 := (binA_of 2 (by decide)).y.symm

/-- its mean prediction. -/
theorem partA_bin3_mean : Prints (meanPrediction (binA 2)) "0.544659" :=
  meanPrediction_prints (binA_of 2 (by decide)) (by decide) _ (by decide +kernel) (by decide +kernel)

/-- its observed rate. -/
theorem partA_bin3_observed : Prints (observed (binA 2)) "0.525591" := by
  rw [observed_eq (binA_of 2 (by decide))]; decide +kernel

/-- the 95% interval of the observed rate, in percent. -/
theorem partA_bin3_interval : WilsonPrints ((binA 2).countP (·.2)) (binA 2).length "49.5" "55.6" := by
  rw [partA_bin3_n, partA_bin3_hits]; exact wilson_prints (by decide +kernel)

/-! ### The fourth bin -/

/-- how many trials it has. -/
theorem partA_bin4_n : (binA 3).length = 1016 := (binA_of 3 (by decide)).n.symm

/-- how many of them excluded no effect. -/
theorem partA_bin4_hits : (binA 3).countP (·.2) = 587 := (binA_of 3 (by decide)).y.symm

/-- its mean prediction. -/
theorem partA_bin4_mean : Prints (meanPrediction (binA 3)) "0.615630" :=
  meanPrediction_prints (binA_of 3 (by decide)) (by decide) _ (by decide +kernel) (by decide +kernel)

/-- its observed rate. -/
theorem partA_bin4_observed : Prints (observed (binA 3)) "0.577756" := by
  rw [observed_eq (binA_of 3 (by decide))]; decide +kernel

/-- the 95% interval of the observed rate, in percent. -/
theorem partA_bin4_interval : WilsonPrints ((binA 3).countP (·.2)) (binA 3).length "54.7" "60.8" := by
  rw [partA_bin4_n, partA_bin4_hits]; exact wilson_prints (by decide +kernel)

/-! ### The fifth bin -/

/-- how many trials it has. -/
theorem partA_bin5_n : (binA 4).length = 1016 := (binA_of 4 (by decide)).n.symm

/-- how many of them excluded no effect. -/
theorem partA_bin5_hits : (binA 4).countP (·.2) = 727 := (binA_of 4 (by decide)).y.symm

/-- its mean prediction. -/
theorem partA_bin5_mean : Prints (meanPrediction (binA 4)) "0.728011" :=
  meanPrediction_prints (binA_of 4 (by decide)) (by decide) _ (by decide +kernel) (by decide +kernel)

/-- its observed rate. -/
theorem partA_bin5_observed : Prints (observed (binA 4)) "0.715551" := by
  rw [observed_eq (binA_of 4 (by decide))]; decide +kernel

/-- the 95% interval of the observed rate, in percent. -/
theorem partA_bin5_interval : WilsonPrints ((binA 4).countP (·.2)) (binA 4).length "68.7" "74.2" := by
  rw [partA_bin5_n, partA_bin5_hits]; exact wilson_prints (by decide +kernel)

end Organum.Results

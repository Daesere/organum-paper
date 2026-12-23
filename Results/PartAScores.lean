import Results.PartA
import Results.Cox

/-!
# Results.PartAScores

Fig. 2, past-trials test, Part A: the scores of the corrected rate on 5,079 trials.
-/

namespace Organum.Results
open Organum

theorem rollingFast_append (w1 w2 : List (List Trial)) : ∀ c,
    rollingFast c (w1 ++ w2) = rollingFast c w1 ++ rollingFast (w1.foldl (fun c w => Counts.addAll w c) c) w2 := by
  induction w1 with
  | nil => intro c; rfl
  | cons w w1 ih =>
    intro c
    simp only [List.cons_append, rollingFast, Counts.forced_eq, ih, List.foldl_cons, List.append_assoc]

/-- the predictions of windows i to j − 1 of a list of windows. -/
def stretchOf (c : Counts) (W : List (List Trial)) (i j : Nat) : List Frac :=
  rollingFast ((W.take i).foldl (fun c w => Counts.addAll w c) c) ((W.take j).drop i)

theorem stretch_append (c : Counts) (W : List (List Trial)) (i j k : Nat) (h1 : i ≤ j) (h2 : j ≤ k)
    (h3 : j ≤ W.length) : stretchOf c W i k = stretchOf c W i j ++ stretchOf c W j k := by
  have a : W.take k = W.take j ++ (W.take k).drop j := by
    have := (List.take_append_drop j (W.take k)).symm
    rwa [List.take_take, Nat.min_eq_left h2] at this
  have hl : i ≤ (W.take j).length := by rw [List.length_take]; omega
  have e : (W.take k).drop i = (W.take j).drop i ++ (W.take k).drop j := by
    have := congrArg (List.drop i) a
    rwa [List.drop_append_of_le_length hl] at this
  have t : W.take j = W.take i ++ (W.take j).drop i := by
    have := (List.take_append_drop i (W.take j)).symm
    rwa [List.take_take, Nat.min_eq_left h1] at this
  unfold stretchOf
  rw [e, rollingFast_append, ← List.foldl_append, ← t]

/-- the predictions of half-years i to j − 1. -/
def stretch (i j : Nat) : List Frac := stretchOf start2012 halfYears i j

theorem stretch_all : rollingFast start2012 halfYears =
    stretch 0 6 ++ (stretch 6 12 ++ (stretch 12 18 ++ stretch 18 23)) := by
  have l : halfYears.length = 23 := rfl
  unfold stretch
  rw [← stretch_append _ _ 12 18 23 (by decide) (by decide) (by rw [l]; decide),
    ← stretch_append _ _ 6 12 23 (by decide) (by decide) (by rw [l]; decide),
    ← stretch_append _ _ 0 6 23 (by decide) (by decide) (by rw [l]; decide)]
  unfold stretchOf
  rw [List.take_of_length_le (Nat.le_of_eq l)]
  simp only [List.take_zero, List.foldl_nil, List.drop_zero]

/-- the fitted intercept, found by Python and checked by `partA_fit` below. -/
def interceptA : Int := -115667087379570
/-- the fitted slope, likewise. -/
def slopeA : Int := 1029208238326125

/-- the sums for the scores and for the Cox fit in one pass. -/
def both (l : List Frac) (s : Sums) (c : CoxSums) : Sums × CoxSums :=
  (sums l s, coxSums interceptA slopeA (fracUnits l) c)

theorem both_append {l1 l2 : List Frac} {s s' s'' : Sums} {c c' c'' : CoxSums}
    (h1 : both l1 s c = (s', c')) (h2 : both l2 s' c' = (s'', c'')) :
    both (l1 ++ l2) s c = (s'', c'') := by
  simp only [both, Prod.mk.injEq] at *
  rw [sums_append, h1.1, fracUnits, List.map_append, coxSums_append]
  exact ⟨h2.1, by rw [show List.map _ l1 = fracUnits l1 from rfl, h1.2]; exact h2.2⟩

/-- the sums over Part A. -/
def sumsA : Sums := ⟨5079, 2615, 2745289309166627, 1573666939764856, 947330579450308, 593687585380029, 1506060870588438⟩
/-- the sums of the Cox fit over Part A. -/
def coxA : CoxSums := ⟨85469, 379874, 1172966643958410578, 192462046330858200, 370969216552296309, 7374072207856357⟩

theorem part1 : both (stretch 0 6) .zero .zero =
    (⟨1215, 671, 690976942299283, 410011636008124, 252138077249275, 159790902314843, 398275438643534⟩,
     ⟨10450619707046801, -1176528649936370, 283122183499951095, 77528453358902608, 87122697389268649, 425974036296624⟩) := by
  decide +kernel
theorem part2 : both (stretch 6 12)
    ⟨1215, 671, 690976942299283, 410011636008124, 252138077249275, 159790902314843, 398275438643534⟩
    ⟨10450619707046801, -1176528649936370, 283122183499951095, 77528453358902608, 87122697389268649, 425974036296624⟩ =
    (⟨2464, 1318, 1381690151659494, 812920315906353, 497879454030600, 315302176125127, 777028186270764⟩,
     ⟨-1620989623496386, -6916316361594602, 572020436574591519, 138698783938119603, 179905347160994847, 3422985887233428⟩) := by
  decide +kernel
theorem part3 : both (stretch 12 18)
    ⟨2464, 1318, 1381690151659494, 812920315906353, 497879454030600, 315302176125127, 777028186270764⟩
    ⟨-1620989623496386, -6916316361594602, 572020436574591519, 138698783938119603, 179905347160994847, 3422985887233428⟩ =
    (⟨4028, 2109, 2212664323230297, 1282472371836942, 777418591097772, 489068528491238, 1226671562484690⟩,
     ⟨-1055994254235385, -4914936169509903, 933131539411697378, 184748678839858360, 291603860373784060, 5731521191640929⟩) := by
  decide +kernel
theorem part4 : both (stretch 18 23)
    ⟨4028, 2109, 2212664323230297, 1282472371836942, 777418591097772, 489068528491238, 1226671562484690⟩
    ⟨-1055994254235385, -4914936169509903, 933131539411697378, 184748678839858360, 291603860373784060, 5731521191640929⟩ =
    (sumsA, coxA) := by
  decide +kernel

theorem whole : both (rollingFast start2012 halfYears) .zero .zero = (sumsA, coxA) := by
  rw [stretch_all]
  exact both_append part1 (both_append part2 (both_append part3 part4))

theorem sumsA_of : sumsA.Of partA := by
  have h := sums_spec _ (rolling_den halfYears start2012)
  rw [← partA_fast, (Prod.mk.inj whole).1] at h
  exact h

theorem coxA_eq : cox partA interceptA slopeA = coxA := by
  unfold cox
  rw [partA_fast, units_eq _ (rolling_den _ _)]
  exact (Prod.mk.inj whole).2

/-! ## The printed numbers -/

/-- how many trials Part A scores. -/
theorem partA_n : Prints partA.length "5,079" := by
  rw [← sumsA_of.n]; decide +kernel

/-- the mean prediction. -/
theorem partA_mean : Prints (meanPrediction partA) "0.541" :=
  meanPrediction_prints sumsA_of (by decide) _ (by decide +kernel) (by decide +kernel)

/-- the observed rate. -/
theorem partA_observed : Prints (observed partA) "0.515" := by
  rw [observed_eq sumsA_of]; decide +kernel

/-- observed minus predicted. -/
theorem partA_gap : Prints (observed partA - meanPrediction partA) "-0.026" :=
  gap_prints sumsA_of (by decide) _ (by decide +kernel) (by decide +kernel)

/-- the lower end of its 95% interval. -/
theorem partA_gap_lo : RootPrints (observed partA - meanPrediction partA) (-1) ((196 / 100) ^ 2 * gapVar partA) "-0.039" :=
  gap_end sumsA_of (by decide) (-1) _ (1320 / 100000) (1321 / 100000) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- the upper end. -/
theorem partA_gap_hi : RootPrints (observed partA - meanPrediction partA) 1 ((196 / 100) ^ 2 * gapVar partA) "-0.012" :=
  gap_end sumsA_of (by decide) 1 _ (1320 / 100000) (1321 / 100000) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- Spiegelhalter's test. -/
theorem partA_spiegelhalter : PValuePrints (spiegelhalter2 partA) "0.58" :=
  spieg_prints sumsA_of _ (5474 / 10000) (5476 / 10000) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- the pair (a, b) solves the equations of the best fit. -/
theorem partA_fit : CoxFit partA interceptA slopeA := by
  unfold CoxFit; rw [coxA_eq]; decide +kernel

/-- the calibration slope. -/
theorem partA_slope : Prints (CoxSums.rat15 slopeA) "1.03" := by decide +kernel
/-- its 95% interval, lower end. -/
theorem partA_slope_lo : RootPrints (CoxSums.rat15 slopeA) (-1) ((196 / 100) ^ 2 * (cox partA interceptA slopeA).varB) "0.92" := by
  rw [coxA_eq]; exact root_prints (by decide +kernel)
/-- its 95% interval, upper end. -/
theorem partA_slope_hi : RootPrints (CoxSums.rat15 slopeA) 1 ((196 / 100) ^ 2 * (cox partA interceptA slopeA).varB) "1.14" := by
  rw [coxA_eq]; exact root_prints (by decide +kernel)

/-- the intercept. -/
theorem partA_intercept : Prints (CoxSums.rat15 interceptA) "-0.116" := by decide +kernel
/-- its 95% interval, lower end. -/
theorem partA_intercept_lo : RootPrints (CoxSums.rat15 interceptA) (-1) ((196 / 100) ^ 2 * (cox partA interceptA slopeA).varA) "-0.175" := by
  rw [coxA_eq]; exact root_prints (by decide +kernel)
/-- its 95% interval, upper end. -/
theorem partA_intercept_hi : RootPrints (CoxSums.rat15 interceptA) 1 ((196 / 100) ^ 2 * (cox partA interceptA slopeA).varA) "-0.056" := by
  rw [coxA_eq]; exact root_prints (by decide +kernel)

/-- the likelihood-ratio statistic. -/
theorem partA_lr : Prints (cox partA interceptA slopeA).lr "14.7" := by rw [coxA_eq]; decide +kernel
/-- its p-value. -/
theorem partA_lr_p : Prints (cox partA interceptA slopeA).pValue "0.0006" := by rw [coxA_eq]; decide +kernel

end Organum.Results

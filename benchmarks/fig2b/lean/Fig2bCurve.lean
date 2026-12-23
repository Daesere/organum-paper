/-!
# Fig. 2(b): the counting facts behind the complexity curve

A task needs `C` checks. A *run* records, for every check, whether it slipped. The answer is right
when no check slipped (the reference answer is reached by doing every check right; one slip may or
may not change the answer, so "no slip" is the safe side and "some slip" bounds the wrong answers).

* `wrong_le_sum`, `wrong_le_length_mul`: with NO independence assumption, over any finite list of
  runs, the runs with some slip number at most the sum over checks of the runs where that check
  slipped, so at most `C * k` when each check slips in at most `k` runs. Divided by the number of
  runs: P(wrong) ≤ C · e.
* `clean_runs`, `clean_runs_replicate`: when slips are independent, i.e. the runs are every
  combination of each check's own outcomes (the product), the clean runs number the product of each
  check's clean outcomes; with the same `n` outcomes and `n - s` clean ones for every check, that is
  `(n - s)^C` of `n^C` runs: P(right) = (1 - e)^C with e = s / n.

Plain Lean (no Mathlib); counts are natural numbers, so nothing is approximated.
-/

namespace Organum.Fig2bCurve

/-- some check of `cs` slipped in run `w`. -/
def anySlip {W C : Type} (slip : W → C → Bool) (cs : List C) (w : W) : Bool := cs.any (slip w)

theorem countP_or_le {W : Type} (ws : List W) (p q : W → Bool) :
    ws.countP (fun w => p w || q w) ≤ ws.countP p + ws.countP q := by
  induction ws with
  | nil => simp
  | cons w ws ih =>
    simp only [List.countP_cons]
    cases p w <;> cases q w <;> simp <;> omega

/-- No independence needed: runs with some slip ≤ Σ over checks of runs where it slipped. -/
theorem wrong_le_sum {W C : Type} (ws : List W) (slip : W → C → Bool) :
    ∀ cs : List C, ws.countP (anySlip slip cs) ≤ (cs.map (fun c => ws.countP (fun w => slip w c))).sum
  | [] => by simp [anySlip]
  | c :: cs => by
    have h := wrong_le_sum ws slip cs
    have e : anySlip slip (c :: cs) = fun w => slip w c || anySlip slip cs w := by
      funext w; simp [anySlip, List.any_cons]
    rw [e]
    have := countP_or_le ws (fun w => slip w c) (anySlip slip cs)
    simp only [List.map_cons, List.sum_cons]
    omega

/-- P(wrong) ≤ C · e: if every check slips in at most `k` of the runs, at most `C * k` runs have a slip. -/
theorem wrong_le_length_mul {W C : Type} (ws : List W) (slip : W → C → Bool) (cs : List C) (k : Nat)
    (h : ∀ c ∈ cs, ws.countP (fun w => slip w c) ≤ k) :
    ws.countP (anySlip slip cs) ≤ cs.length * k := by
  have hs : (cs.map (fun c => ws.countP (fun w => slip w c))).sum ≤ cs.length * k := by
    induction cs with
    | nil => simp
    | cons c cs ih =>
      simp only [List.map_cons, List.sum_cons, List.length_cons]
      have h1 := h c (by simp)
      have h2 := ih (fun c' hc' => h c' (by simp [hc']))
      rw [Nat.succ_mul]; omega
  exact Nat.le_trans (wrong_le_sum ws slip cs) hs

/-- Independent slips: every combination of each check's own outcomes (`true` = slipped). -/
def runs : List (List Bool) → List (List Bool)
  | [] => [[]]
  | l :: ls => l.flatMap (fun b => (runs ls).map (b :: ·))

/-- a run with no slip. -/
def clean (w : List Bool) : Bool := w.all (fun b => !b)

theorem countP_flatMap_cons (l : List Bool) (R : List (List Bool)) (p : List Bool → Bool) :
    (l.flatMap (fun b => R.map (b :: ·))).countP p
      = (l.map (fun b => (R.map (b :: ·)).countP p)).sum := by
  induction l with
  | nil => simp
  | cons b l ih => simp [List.flatMap_cons, List.countP_append, ih, List.sum_cons]

theorem length_flatMap_cons (l : List Bool) (R : List (List Bool)) :
    (l.flatMap (fun b => R.map (b :: ·))).length = l.length * R.length := by
  induction l with
  | nil => simp
  | cons b l ih => simp [List.flatMap_cons, ih, Nat.succ_mul]; omega

theorem sum_clean_split (l : List Bool) (X : Nat) :
    (l.map (fun b => if b then 0 else X)).sum = l.countP (fun b => !b) * X := by
  induction l with
  | nil => simp
  | cons b l ih =>
    cases b
    · simp only [List.map_cons, List.sum_cons, List.countP_cons, ih]; simp [Nat.succ_mul]; omega
    · simp only [List.map_cons, List.sum_cons, List.countP_cons, ih]; simp

/-- the number of runs is the product of the checks' outcome counts. -/
theorem length_runs : ∀ ls : List (List Bool), (runs ls).length = (ls.map List.length).prod
  | [] => by simp [runs]
  | l :: ls => by
    simp only [runs]
    rw [length_flatMap_cons, length_runs ls]
    simp

/-- the clean runs number the product of each check's clean outcomes. -/
theorem clean_runs : ∀ ls : List (List Bool),
    (runs ls).countP clean = (ls.map (fun l => l.countP (fun b => !b))).prod
  | [] => by simp [runs, clean]
  | l :: ls => by
    simp only [runs, countP_flatMap_cons, List.map_cons, List.prod_cons]
    have hb : ∀ b : Bool, ((runs ls).map (b :: ·)).countP clean = if b then 0 else (runs ls).countP clean := by
      intro b
      cases b
      · simp [List.countP_map, clean, Function.comp_def]; rfl
      · simp [List.countP_map, clean, Function.comp_def]
    simp only [hb, sum_clean_split, clean_runs ls]

theorem prod_replicate' (C x : Nat) : (List.replicate C x).prod = x ^ C := by
  induction C with
  | zero => simp
  | succ C ih => simp [List.replicate_succ, List.prod_cons, ih, Nat.pow_succ, Nat.mul_comm]

/-- P(right) = (1 - e)^C: C checks with the same n outcomes, n - s of them clean, give (n - s)^C clean runs of n^C. -/
theorem clean_runs_replicate (C : Nat) (l : List Bool) :
    (runs (List.replicate C l)).countP clean = (l.countP (fun b => !b)) ^ C ∧
    (runs (List.replicate C l)).length = l.length ^ C := by
  constructor
  · rw [clean_runs]; simp only [List.map_replicate]; exact prod_replicate' _ _
  · rw [length_runs]; simp only [List.map_replicate]; exact prod_replicate' _ _

/-- a check of 10 outcomes with 1 slip (e = 1/10), done 3 times: 729 of the 1000 runs are clean (0.9^3). -/
example : (runs (List.replicate 3 [true, false, false, false, false, false, false, false, false, false])).countP clean = 729 :=
  ((clean_runs_replicate 3 _).1).trans (by decide)

/-! ## Retries (the gated arm)

An attempt either fails (`true`) or succeeds (`false`). With `T` independent attempts, each with
the same `n` equally likely outcomes of which `f` fail, the runs are every combination, and the step
is answered right unless all `T` attempts fail: `n^T - f^T` of the `n^T` runs, that is
`1 - (1 - p)^T` with `p = 1 - f / n` the chance one attempt succeeds. (The gate makes an accepted
answer right; this counts how often one is accepted.) -/

/-- every attempt of the run failed. -/
def allFail (w : List Bool) : Bool := w.all id

theorem allFail_runs : ∀ ls : List (List Bool),
    (runs ls).countP allFail = (ls.map (fun l => l.countP id)).prod
  | [] => by simp [runs, allFail]
  | l :: ls => by
    simp only [runs, countP_flatMap_cons, List.map_cons, List.prod_cons]
    have hb : ∀ b : Bool, ((runs ls).map (b :: ·)).countP allFail = if b then (runs ls).countP allFail else 0 := by
      intro b
      cases b
      · simp [List.countP_map, allFail, Function.comp_def]
      · simp [List.countP_map, allFail, Function.comp_def]; rfl
    have hs : ∀ (l : List Bool) (X : Nat), (l.map (fun b => if b then X else 0)).sum = l.countP id * X := by
      intro l X
      induction l with
      | nil => simp
      | cons b l ih =>
        cases b
        · simp only [List.map_cons, List.sum_cons, List.countP_cons, ih]; simp
        · simp only [List.map_cons, List.sum_cons, List.countP_cons, ih]; simp [Nat.succ_mul]; omega
    simp only [hb, hs, allFail_runs ls]

/-- `T` independent attempts: some attempt succeeds in `n^T - f^T` of the `n^T` runs. -/
theorem retries_succeed (T : Nat) (l : List Bool) :
    (runs (List.replicate T l)).countP (fun w => !allFail w)
      = l.length ^ T - (l.countP id) ^ T := by
  have hlen := (clean_runs_replicate T l).2
  have hall : (runs (List.replicate T l)).countP allFail = (l.countP id) ^ T := by
    rw [allFail_runs]; simp only [List.map_replicate]; exact prod_replicate' _ _
  have hsplit := List.length_eq_countP_add_countP allFail (l := runs (List.replicate T l))
  have hneg : (runs (List.replicate T l)).countP (fun w => !allFail w)
      = (runs (List.replicate T l)).countP (fun w => ¬ allFail w = true) := by
    congr 1
  rw [hneg]; omega

/-- one attempt in 10 fails 4 times (p = 0.6), three attempts: 936 of 1000 runs succeed (1 - 0.4^3). -/
example : (runs (List.replicate 3 [true, true, true, true, false, false, false, false, false, false])).countP
    (fun w => !allFail w) = 936 :=
  (retries_succeed 3 _).trans (by decide)

end Organum.Fig2bCurve

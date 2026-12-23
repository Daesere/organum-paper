import Results.Cox
import Results.Tally

/-!
# Results.Groups

Scoring a predictor on a group of recorded trials: Brier score, five bins,
calibration error, Spiegelhalter's test and conformal sets. For groups of a few
hundred trials the kernel works these out exactly.
-/

namespace Organum.Results
open Organum

/-- a trial with everything recorded about it for one experiment: the model's reply,
    the registry regression's prediction (in units of 10⁻¹⁸; 0 where there is none),
    the month it completed (0 where not recorded) and the half it was drawn into. -/
structure Case where
  trial     : Trial
  reply     : Reply
  registry  : Nat
  completed : Nat
  half      : Nat

/-- a predictor's scored predictions on some cases. -/
def score (f : Case → Rat) (l : List Case) : Scored := l.map (fun c => (f c, c.trial.excluded))

/-- the same for a group of the cases, from predictions already written out. -/
def scoreOut (out : List Rat) (l : List Case) (P : Case → Bool) : Scored :=
  ((l.zip out).filter (fun x => P x.1)).map (fun x => (x.2, x.1.trial.excluded))

theorem score_out {f : Case → Rat} {l : List Case} {out : List Rat} (h : l.map f = out) (P : Case → Bool) :
    score f (l.filter P) = scoreOut out l P := by
  subst h
  induction l with
  | nil => rfl
  | cons c l ih =>
    simp only [score, scoreOut, List.map_cons, List.zip_cons_cons] at *
    cases h : P c <;> simp [h, ih]

theorem score_all {f : Case → Rat} {l : List Case} {out : List Rat} (h : l.map f = out) :
    score f l = scoreOut out l (fun _ => true) := by
  rw [← score_out h, List.filter_eq_self.mpr (by simp)]

/-- the model's stated probability. -/
def stated (c : Case) : Rat := c.reply.p
/-- the registry regression's prediction. -/
def registry (c : Case) : Rat := (c.registry : Rat) / 1000000000000000000
/-- the trials the model said it recognised. -/
def recognised (c : Case) : Bool := c.reply.recognised
/-- the trials it said it did not. -/
def unrecognised (c : Case) : Bool := !c.reply.recognised

/-! ## Bins -/

/-- join two sorted lists; on a tie the first list goes first (n steps suffice for n
    predictions in all). -/
def join : Nat → Scored → Scored → Scored
  | 0, _, _ => []
  | _ + 1, [], m => m
  | _ + 1, l, [] => l
  | n + 1, x :: l, y :: m => if x.1 ≤ y.1 then x :: join n l (y :: m) else y :: join n (x :: l) m

/-- sort each half and join them (n halvings). -/
def sortHalves : Nat → Scored → Scored
  | 0, l => l
  | n + 1, l => cond (Nat.ble l.length 1) l
      (join l.length (sortHalves n (l.take (l.length / 2))) (sortHalves n (l.drop (l.length / 2))))

/-- sorted by prediction; equal predictions keep their order. -/
def sorted (l : Scored) : Scored := sortHalves l.length l

/-- five bins of equal size, in the order of the predictions. -/
def fifths (l : Scored) : List Scored :=
  let s := sorted l
  (List.range 5).map (fun j => (s.drop (j * l.length / 5)).take ((j + 1) * l.length / 5 - j * l.length / 5))

/-- the calibration error over the five bins (the reliability term of the Murphy
    decomposition): the mean of (mean prediction − observed rate)², weighted by size. -/
def reliability (l : Scored) : Rat :=
  ((fifths l).map (fun b => b.length * (meanPrediction b - observed b) ^ 2)).sum / l.length

/-- the sharpness that helps (the resolution term). -/
def resolution (l : Scored) : Rat :=
  ((fifths l).map (fun b => b.length * (observed b - observed l) ^ 2)).sum / l.length

/-! ## Deciding a p-value -/

/-- `PValuePrints` with the candidates written in, which the kernel can decide. -/
def pCheck (z2 : Rat) (s : String) : Bool :=
  let a := rootNear z2
  let b := a + 1 / 1000000000
  decide (0 ≤ a) && decide (0 ≤ b) && decide (a ^ 2 ≤ z2) && decide (z2 ≤ b ^ 2) &&
  decide (Prints (twoSided a) s) && decide (Prints (twoSided b) s)

theorem p_prints {z2 : Rat} {s : String} (h : pCheck z2 s = true) : PValuePrints z2 s := by
  simp only [pCheck, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨_, _, h.1.1.1.1.1, h.1.1.1.1.2, h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩

/-- `PValueBelow` with the candidate written in. -/
def belowCheck (z2 q : Rat) : Bool :=
  let a := rootNear z2
  decide (0 ≤ a) && decide (a ^ 2 ≤ z2) && decide (twoSided a < q)

theorem p_below {z2 q : Rat} (h : belowCheck z2 q = true) : PValueBelow z2 q := by
  simp only [belowCheck, Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨_, h.1.1, h.1.2, h.2⟩

/-! ## Base rates from the counts -/

/-- the base rate from the counts. -/
def Counts.base (c : Counts) (x : Trial) : Rat :=
  let s := unpack (digit x.code3 c.t3)
  if s.1 = 0 then (if c.n = 0 then 0 else (c.k : Rat) / c.n) else (s.2 : Rat) / s.1

/-- the counts give the paper's base rate. -/
theorem base_eq {c : Counts} {l : List Trial} (h : c.Of l) (hn : l.length < 65536) (hl : l.all Trial.coded = true)
    (x : Trial) (hx : x.coded = true) : c.base x = baseRate (l.map Trial.record) x.fields := by
  have u : unpack (pack (pairCount l (fun t => t.code3 == x.code3))) = pairCount l (fun t => t.code3 == x.code3) :=
    unpack_pack _ (Nat.lt_of_le_of_lt (pairCount_le l _).1 hn)
  have f := similar_count l hl x hx
  unfold Counts.base baseRate
  rw [h.t3, u, h.n, h.k]
  simp only [excludedShare, f.1, f.2]
  simp only [List.length_map, ← List.countP_eq_length_filter, List.countP_map]
  by_cases z : (pairCount l (fun t => t.code3 == x.code3)).1 = 0
  · rw [ite_eq_left z, ite_eq_left z]; rfl
  · rw [ite_eq_right z, ite_eq_right z, ite_eq_right z]

/-! ## Conformal sets -/

/-- how badly a prediction p fits the answer y. -/
def misfit (p : Rat) (y : Bool) : Rat := 1 - if y then p else 1 - p

/-- the k-th smallest misfit of the calibration trials, k = ⌈0.9 (n + 1)⌉. -/
def threshold (cal : Scored) : Rat :=
  let s := sorted (cal.map (fun x => (misfit x.1 x.2, true)))
  match s[(9 * (cal.length + 1) + 9) / 10 - 1]? with | some x => x.1 | none => 1

/-- the 90% set: every answer that fits no worse than the threshold. -/
def answers (q p : Rat) : List Bool := [true, false].filter (fun y => decide (misfit p y ≤ q))

/-- the sets that hold the true answer. -/
def covered (q : Rat) (l : Scored) : Nat := l.countP (fun x => (answers q x.1).contains x.2)
/-- the sets that hold both answers. -/
def bothAnswers (q : Rat) (l : Scored) : Nat := l.countP (fun x => (answers q x.1).length == 2)
/-- the sets that hold one answer, the true one. -/
def oneRight (q : Rat) (l : Scored) : Nat := l.countP (fun x => answers q x.1 == [x.2])

end Organum.Results

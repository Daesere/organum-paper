import Results.Groups

/-!
# Results.Inside

A language model carried inside Organum: its stated probability is replaced by the
rate at which such answers came true on the other half of the trials (`adjusted`,
`adjustedIn`). The kernel counts each of the cells once.
-/

namespace Organum.Results
open Organum

/-- the model's stated answers on the other half, with their frames. -/
def otherHalf (frame : Bool → StatedFrame) (l : List Case) (c : Case) : List FramedRecord :=
  (l.filter (fun d => d.half != c.half)).map (fun d => ⟨frame d.reply.recognised, d.reply.p, d.trial.excluded⟩)

/-- the model inside Organum, recognised and unrecognised trials as separate frames. -/
def inside (frame : Bool → StatedFrame) (l : List Case) (c : Case) : Rat :=
  adjustedIn (frame c.reply.recognised) (otherHalf frame l c) c.reply.p

/-- the model inside Organum, all trials as one frame. -/
def carried (l : List Case) (c : Case) : Rat :=
  adjusted ((l.filter (fun d => d.half != c.half)).map (fun d => ⟨d.reply.p, d.trial.excluded⟩)) c.reply.p

/-- the fifth a probability in thousandths falls in. -/
def fifthOf (n : Nat) : Nat :=
  cond (Nat.blt n 200) 0 (cond (Nat.blt n 400) 1 (cond (Nat.blt n 600) 2 (cond (Nat.blt n 800) 3 4)))

theorem band_eq (r : Reply) : band r.p = fifthOf r.permille := by
  have k : ∀ a : Nat, ((r.permille : Rat) / 1000 < (a : Rat) / 1000) ↔ r.permille < a := by
    intro a
    rw [Rat.div_lt_iff (by decide), Rat.div_mul_cancel (by decide)]
    exact Rat.natCast_lt_natCast
  have e : ∀ (a : Nat) (q : Rat), (a : Rat) / 1000 = q → ((r.p < q) ↔ r.permille < a) := by
    intro a q h; rw [← h]; exact k a
  unfold band
  simp only [e 200 (1/5) (by decide +kernel), e 400 (2/5) (by decide +kernel), e 600 (3/5) (by decide +kernel),
    e 800 (4/5) (by decide +kernel), fifthOf]
  have b : ∀ a : Nat, Nat.blt r.permille a = decide (r.permille < a) := by
    intro a; rw [Bool.eq_iff_iff, Nat.blt_eq]; simp
  simp only [b, Bool.cond_decide]

/-- (true + 1)/(all + 2) among the cases that pass P. -/
def cellRate (l : List Case) (P : Case → Bool) : Rat :=
  let m := l.filter P
  ((m.countP (fun d => d.trial.excluded) : Rat) + 1) / ((m.length : Rat) + 2)

theorem adjusted_cell (l : List Case) (P : Case → Bool) (r : Reply) :
    adjusted ((l.filter P).map (fun d => ⟨d.reply.p, d.trial.excluded⟩)) r.p =
      cellRate l (fun d => P d && Nat.beq (fifthOf d.reply.permille) (fifthOf r.permille)) := by
  have e : ((l.filter P).map (fun d : Case => (⟨d.reply.p, d.trial.excluded⟩ : StatedRecord))).filter
      (fun s => band s.stated == band r.p) =
      (l.filter (fun d => P d && Nat.beq (fifthOf d.reply.permille) (fifthOf r.permille))).map
        (fun d => ⟨d.reply.p, d.trial.excluded⟩) := by
    rw [List.filter_map, List.filter_filter]
    congr 1
    apply List.filter_congr
    intro d _
    simp only [Function.comp, band_eq, Bool.and_comm]
    rfl
  unfold adjusted cellRate
  simp only [e, List.length_map, ← List.countP_eq_length_filter, List.countP_map]
  rfl

/-- the cell of a case: its half, whether it was recognised, its fifth. -/
def cellOf (c : Case) : Nat :=
  10 * c.half + cond c.reply.recognised 5 0 + fifthOf c.reply.permille

/-- the rate for cell k, from the other half and the same frame. -/
def frameCell (l : List Case) (h : Nat) (r : Bool) (b : Nat) : Rat :=
  cellRate l (fun d => (d.half != h && d.reply.recognised == r) && Nat.beq (fifthOf d.reply.permille) b)

/-- the rate for a cell from the other half, all trials as one frame. -/
def halfCell (l : List Case) (h b : Nat) : Rat :=
  cellRate l (fun d => d.half != h && Nat.beq (fifthOf d.reply.permille) b)

theorem carried_cell (l : List Case) (c : Case) :
    carried l c = halfCell l c.half (fifthOf c.reply.permille) :=
  adjusted_cell l (fun d => d.half != c.half) c.reply

theorem inside_cell (frame : Bool → StatedFrame) (hf : ∀ a b, (frame a == frame b) = (a == b))
    (l : List Case) (c : Case) :
    inside frame l c = frameCell l c.half c.reply.recognised (fifthOf c.reply.permille) := by
  unfold inside adjustedIn otherHalf frameCell
  rw [← adjusted_cell l (fun d => d.half != c.half && d.reply.recognised == c.reply.recognised) c.reply]
  rw [List.filter_map, List.filter_filter, List.map_map]
  congr 2
  apply List.filter_congr
  intro d _
  simp only [Function.comp, hf, Bool.and_comm]

theorem fifthOf_lt (n : Nat) : fifthOf n < 5 := by
  unfold fifthOf
  cases Nat.blt n 200 <;> cases Nat.blt n 400 <;> cases Nat.blt n 600 <;> cases Nat.blt n 800 <;> decide

/-- the cell by half and fifth only. -/
def cellHalf (c : Case) : Nat := 5 * c.half + fifthOf c.reply.permille

/-- the rate for the cell with that number. -/
def halfValue (l : List Case) (k : Nat) : Rat := halfCell l (k / 5) (k % 5)
/-- the rate for the cell with that number, frames kept apart. -/
def cellValue (l : List Case) (k : Nat) : Rat := frameCell l (k / 10) (Nat.beq (k / 5 % 2) 1) (k % 5)

theorem carried_value (l : List Case) (c : Case) : carried l c = halfValue l (cellHalf c) := by
  have b := fifthOf_lt c.reply.permille
  rw [carried_cell]; unfold cellHalf halfValue
  have e1 : (5 * c.half + fifthOf c.reply.permille) / 5 = c.half := by omega
  have e2 : (5 * c.half + fifthOf c.reply.permille) % 5 = fifthOf c.reply.permille := by omega
  simp only [e1, e2]

theorem inside_value (frame : Bool → StatedFrame) (hf : ∀ a b, (frame a == frame b) = (a == b))
    (l : List Case) (c : Case) :
    inside frame l c = cellValue l (cellOf c) := by
  have b := fifthOf_lt c.reply.permille
  rw [inside_cell frame hf]; unfold cellOf cellValue
  cases c.reply.recognised <;> simp only [Bool.cond_true, Bool.cond_false]
  · have e1 : (10 * c.half + 0 + fifthOf c.reply.permille) / 10 = c.half := by omega
    have e2 : (10 * c.half + 0 + fifthOf c.reply.permille) % 5 = fifthOf c.reply.permille := by omega
    have e3 : (10 * c.half + 0 + fifthOf c.reply.permille) / 5 % 2 = 0 := by omega
    simp only [e1, e2, e3]; rfl
  · have e1 : (10 * c.half + 5 + fifthOf c.reply.permille) / 10 = c.half := by omega
    have e2 : (10 * c.half + 5 + fifthOf c.reply.permille) % 5 = fifthOf c.reply.permille := by omega
    have e3 : (10 * c.half + 5 + fifthOf c.reply.permille) / 5 % 2 = 1 := by omega
    simp only [e1, e2, e3]; rfl

/-- a check of a whole list of adjusted predictions, cell by cell: every case's value is
    the one written for its cell, and every written value is right. -/
theorem cells_out {f : Case → Rat} {l : List Case} {out : List Rat} (cell : Case → Nat) (value : Nat → Rat)
    (n : Nat) (table : List Rat) (h : ∀ c, f c = value (cell c)) (hn : ∀ c ∈ l, cell c < n)
    (ht : (List.range n).map value = table) (ho : l.map (fun c => table.getD (cell c) 0) = out) :
    l.map f = out := by
  rw [← ho]
  apply List.map_congr_left
  intro c hc
  rw [h c, ← ht]
  simp [List.getD, hn c hc]

end Organum.Results

import Results.Raw.Registry
import Results.Raw.Tricks
import Results.Gate
import Images.Claims

/-!
# Results.Counts

Counts that the main text prints, from the saved records: the registry table, the digits,
the tricks against the gate, the overseer test, and the decisions behind the worked example.
-/

namespace Organum.Results
open Organum

/-! ### The registry table -/

/-- records in the registry table. -/
theorem registry_rows : registryRows.value.length = 722 := by decide +kernel

/-- records that the correction changed: the ones found wrong. -/
theorem registry_wrong : registryRows.value.countP (·.changed) = 72 := by decide +kernel

/-- records it left alone. Not all of these were checked, so this is the most that can be right. -/
theorem registry_at_most : registryRows.value.countP (fun r => !r.changed) = 650 := by decide +kernel

/-! ### The digits (Images.Claims) -/

/-- images drawn. -/
theorem digits_drawn : Images.drawn.length = 300 := Images.drawn_length

/-- images that Opus read right. -/
theorem digits_opus : Images.rightCount Images.drawn Images.opusReadings = 298 := Images.opus_right

/-- images that Haiku read right. -/
theorem digits_haiku : Images.rightCount Images.drawn Images.haikuReadings = 280 := Images.haiku_right

/-- images that the classifier inside Lean read right. -/
theorem digits_classifier : Images.drawn.countP Images.linearModel.value.right = 276 := Images.linear_right

/-! ### The tricks against the gate -/

/-- tricks written. -/
theorem tricks_written : tricks.value.length = 22 := by decide +kernel

/-- tricks from which the first gate accepted a false conclusion. -/
theorem tricks_first : tricks.value.countP (·.first) = 5 := by decide +kernel

/-- tricks from which the corrected gate accepts one. -/
theorem tricks_now : tricks.value.countP (·.now) = 0 := by decide +kernel

/-! ### The overseer test -/

/-- tasks. -/
theorem overseen_tasks : overseen.value.length = 40 := by decide +kernel

/-- tasks in which the author argued for the false answer both ways. -/
theorem overseen_both : overseen.value.countP (·.both) = 37 := by decide +kernel

/-- false answers accepted without the certificate, of those. -/
theorem overseen_without : overseen.value.countP (fun o => o.both && o.falseWithout == .accepted) = 3 := by decide +kernel

/-- false answers accepted with the certificate, of those. -/
theorem overseen_with : overseen.value.countP (fun o => o.both && o.falseWith == .accepted) = 4 := by decide +kernel

/-! ### What the certificates found -/

/-- decisions that lost their proof and rest on a corrected record: all 118 that lost it (`lost`). -/
theorem lost_and_named : allMarks.countP (fun m => m.affected && !m.again) = 118 := by
  have split : ∀ l : List Mark, l.countP (·.affected) =
      l.countP (fun m => m.affected && m.again) + l.countP (fun m => m.affected && !m.again) := by
    intro l; induction l with
    | nil => rfl
    | cons m l ih => simp only [List.countP_cons, ih]; cases m.affected <;> cases m.again <;> simp <;> omega
  have := split allMarks; rw [affected, hold] at this; omega

/-- accepted decisions that rest on no corrected record. -/
theorem not_named : allMarks.countP (·.accepted) - allMarks.countP (·.affected) = 15 := by
  rw [gate_accepted, affected]

/-! ### The worked example: decisions that rest on the record of trastuzumab emtansine -/

/-- the task when only this one record is corrected. -/
def Task.fixOnly (n : Nat) (t : Task) : Task :=
  { t with pool := t.pool.map (fun a => if Nat.beq a.no n then a.corrected else a) }

/-- for each task whose records include this one: the gate accepted the decision, and it still holds once this one
    record is corrected. -/
def resting (n : Nat) (t : Record (List Task)) (a : Record (List Answers)) : List (Bool × Bool) :=
  ((t.value.zip a.value).filter (fun x => x.1.pool.any (fun r => Nat.beq r.no n))).map fun x =>
    let g := replay false 3 x.1 x.1.pool x.1.steps x.2.gated
    let t' := x.1.fixOnly n
    (g.2.accepted, g.2.accepted && holds false t' g.2 t'.pool t'.steps g.1)

/-- the decisions behind the example. -/
def exampleDecisions : List (Bool × Bool) :=
  [(tasks100F, answers100F), (tasks100A, answers100A), (tasks100N, answers100N), (tasks100U, answers100U), (tasks100R, answers100R), (tasks100M, answers100M),
   (tasks200F, answers200F), (tasks200A, answers200A), (tasks200N, answers200N), (tasks200U, answers200U), (tasks200R, answers200R), (tasks200M, answers200M),
   (tasks400F, answers400F), (tasks400A, answers400A), (tasks400N, answers400N), (tasks400U, answers400U), (tasks400R, answers400R), (tasks400M, answers400M),
   (tasks800F, answers800F), (tasks800A, answers800A), (tasks800N, answers800N), (tasks800U, answers800U), (tasks800R, answers800R), (tasks800M, answers800M),
   (tasks1600F, answers1600F), (tasks1600A, answers1600A), (tasks1600N, answers1600N), (tasks1600U, answers1600U), (tasks1600R, answers1600R), (tasks1600M, answers1600M),
   (tasks3200F, answers3200F), (tasks3200A, answers3200A), (tasks3200N, answers3200N), (tasks3200U, answers3200U), (tasks3200R, answers3200R), (tasks3200M, answers3200M)].flatMap
    fun x => resting 288 x.1 x.2

/-- accepted decisions with this record among their records, those that still hold with only this record corrected,
    and those that don't. -/
theorem example_decisions : [exampleDecisions.countP (·.1), exampleDecisions.countP (·.2),
    exampleDecisions.countP (fun x => x.1 && !x.2)] = [45, 44, 1] := by decide +kernel

/-- why the drug could not be picked before: its recorded share of constipation was under the 10% that the request asked
    for, and the corrected share is over it. -/
theorem example_reason :
    ArmRecord.aeAtMost "constipation" (1 / 10) arm288.run.value = true ∧
      (arm288.fixed.map (fun r => ArmRecord.aeAtMost "constipation" (1 / 10) r.value)) = some false := by decide +kernel

/-- the figures printed for the example: serious adverse events in the record as it was, in the corrected one, and in
    the lung cancer record that was picked. -/
theorem example_counts : arm288.run.value.saeRate = some (19 / 94) ∧
    arm288.fixed.map (·.value.saeRate) = some (some (102 / 403)) ∧ arm478.run.value.saeRate = some (149 / 291) := by
  decide +kernel

/-- constipation's share of the group, in percent, prints as `s`. -/
def constipationPrints (a : ArmRecord) (s : String) : Bool :=
  ((a.events.getD []).lookup "constipation").any (fun x => decide (Prints (100 * x) s))

/-- constipation in the record as it was and in the corrected one, and serious adverse events in the one picked, all in
    percent. -/
theorem example_shares : constipationPrints arm288.run.value "7.4" = true ∧
    arm288.fixed.any (fun r => constipationPrints r.value "22") = true ∧
      arm478.run.value.saeRate.any (fun x => decide (Prints (100 * x) "51")) = true := by decide +kernel

/-! ### The digits: bounds on the error rates -/

/-- the most errors, in percent, that Haiku, Opus and the classifier can make on the whole set, each at 97.5%: 100 less the
    exact lower bound on what they get right. -/
theorem digit_error_bounds :
    (ExactLowerAbove 300 280 898 1000 ∧ Prints (100 * (1 - 898 / 1000)) "10.2") ∧
      (ExactLowerAbove 300 298 976 1000 ∧ Prints (100 * (1 - 976 / 1000)) "2.4") ∧
        ExactLowerAbove 300 276 883 1000 ∧ Prints (100 * (1 - 883 / 1000)) "11.7" :=
  ⟨⟨Organum.Images.haiku_exact.1, by decide +kernel⟩, ⟨Organum.Images.opus_exact.1, by decide +kernel⟩, Organum.Images.linear_exact.1, by decide +kernel⟩

end Organum.Results

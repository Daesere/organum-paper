import Results.Gate
import Results.Raw.Repeat0
import Results.Raw.Repeat1

/-!
# Results.Again

The Haiku repeat (cx-v3): the tasks of Fig. 3 asked again on the corrected records. Two
tasks were left out before the run because their right answer turns on a tie. Another 13
were set aside before it, because they rank by serious adverse events and a record's
count of them is unknown. The main counts are over the other 345.

Both rules are those of Fig. 3. Here the later rule (`_later`) was fixed before any reply
of the repeat was read. By either rule a run that ends with no answer is right when no arm
passes, unless its next step was never asked.
-/

namespace Organum.Results
open Organum

/-- the repeat's main tasks with about 100 checks, marked. -/
def again100 : List Mark :=
  marksAgain false tasks100F repeat100F ++ marksAgain false tasks100A repeat100A ++
  marksAgain false tasks100N repeat100N ++ marksAgain false tasks100U repeat100U ++
  marksAgain false tasks100R repeat100R ++ marksAgain false tasks100M repeat100M

/-- their counts, in the order `countsAgain` lists them. -/
theorem countsAgain100 : countsAgain again100 =
    [59, 54, 50, 59, 59, 0, 58, 57, 59, 59, 0, 0, 0, 5, 0, 9, 0, 1, 0, 2, 0] := by
  rw [← forceMarks_eq again100 countsAgain]; decide +kernel

/-- the repeat's main tasks with about 200 checks, marked. -/
def again200 : List Mark :=
  marksAgain false tasks200F repeat200F ++ marksAgain false tasks200A repeat200A ++
  marksAgain false tasks200N repeat200N ++ marksAgain false tasks200U repeat200U ++
  marksAgain false tasks200R repeat200R ++ marksAgain false tasks200M repeat200M

/-- their counts, in the order `countsAgain` lists them. -/
theorem countsAgain200 : countsAgain again200 =
    [59, 43, 42, 59, 59, 0, 59, 59, 59, 59, 0, 0, 0, 16, 0, 17, 0, 0, 0, 0, 0] := by
  rw [← forceMarks_eq again200 countsAgain]; decide +kernel

/-- the repeat's main tasks with about 400 checks, marked. -/
def again400 : List Mark :=
  marksAgain false tasks400F repeat400F ++ marksAgain false tasks400A repeat400A ++
  marksAgain false tasks400N repeat400N ++ marksAgain false tasks400U repeat400U ++
  marksAgain false tasks400R repeat400R ++ marksAgain false tasks400M repeat400M

/-- their counts, in the order `countsAgain` lists them. -/
theorem countsAgain400 : countsAgain again400 =
    [60, 44, 46, 60, 60, 0, 59, 60, 60, 60, 0, 0, 0, 16, 0, 14, 0, 1, 0, 0, 0] := by
  rw [← forceMarks_eq again400 countsAgain]; decide +kernel

/-- the repeat's main tasks with about 800 checks, marked. -/
def again800 : List Mark :=
  marksAgain false tasks800F repeat800F ++ marksAgain false tasks800A repeat800A ++
  marksAgain false tasks800N repeat800N ++ marksAgain false tasks800U repeat800U ++
  marksAgain false tasks800R repeat800R ++ marksAgain false tasks800M repeat800M

/-- their counts, in the order `countsAgain` lists them. -/
theorem countsAgain800 : countsAgain again800 =
    [58, 45, 42, 58, 58, 0, 57, 57, 58, 58, 0, 0, 0, 13, 0, 16, 0, 1, 0, 1, 0] := by
  rw [← forceMarks_eq again800 countsAgain]; decide +kernel

/-- the repeat's main tasks with about 1600 checks, marked. -/
def again1600 : List Mark :=
  marksAgain false tasks1600F repeat1600F ++ marksAgain false tasks1600A repeat1600A ++
  marksAgain false tasks1600N repeat1600N ++ marksAgain false tasks1600U repeat1600U ++
  marksAgain false tasks1600R repeat1600R ++ marksAgain false tasks1600M repeat1600M

/-- their counts, in the order `countsAgain` lists them. -/
theorem countsAgain1600 : countsAgain again1600 =
    [57, 37, 37, 54, 53, 0, 56, 56, 57, 56, 0, 0, 1, 18, 1, 18, 1, 1, 0, 1, 0] := by
  rw [← forceMarks_eq again1600 countsAgain]; decide +kernel

/-- the repeat's main tasks with about 3200 checks, marked. -/
def again3200 : List Mark :=
  marksAgain false tasks3200F repeat3200F ++ marksAgain false tasks3200A repeat3200A ++
  marksAgain false tasks3200N repeat3200N ++ marksAgain false tasks3200U repeat3200U ++
  marksAgain false tasks3200R repeat3200R ++ marksAgain false tasks3200M repeat3200M

/-- their counts, in the order `countsAgain` lists them. -/
theorem countsAgain3200 : countsAgain again3200 =
    [52, 34, 40, 48, 48, 0, 48, 52, 49, 49, 0, 2, 0, 16, 2, 11, 3, 3, 2, 0, 3] := by
  rw [← forceMarks_eq again3200 countsAgain]; decide +kernel

/-- the tasks set aside before the run, marked. All are ranking tasks. -/
def asideMarks : List Mark :=
  marksAgain true tasks100R repeat100R ++ marksAgain true tasks200R repeat200R ++
  marksAgain true tasks400R repeat400R ++ marksAgain true tasks800R repeat800R ++
  marksAgain true tasks1600R repeat1600R ++ marksAgain true tasks3200R repeat3200R

/-- their counts. -/
theorem countsAgain_aside : countsAgain asideMarks =
    [13, 10, 12, 12, 12, 0, 12, 12, 12, 12, 0, 1, 1, 2, 0, 0, 0, 0, 0, 0, 0] := by
  rw [← forceMarks_eq asideMarks countsAgain]; decide +kernel

/-- the main tasks of the repeat, marked. -/
def againMarks : List Mark := again100 ++ again200 ++ again400 ++ again800 ++ again1600 ++ again3200

/-- every task of the repeat, marked. -/
def againAll : List Mark := againMarks ++ asideMarks

/-- the counts of two lists together. -/
theorem countsAgain_append (a b : List Mark) :
    countsAgain (a ++ b) = List.zipWith (· + ·) (countsAgain a) (countsAgain b) := by
  simp only [countsAgain, List.countP_append, List.length_append, List.zipWith_cons_cons, List.zipWith_nil_right]

/-- the counts over the main tasks. -/
theorem countsAgain_main : countsAgain againMarks =
    [345, 257, 257, 338, 337, 0, 337, 341, 342, 341, 0, 2, 1, 84, 3, 85, 4, 7, 2, 4, 3] := by
  simp only [againMarks, countsAgain_append, countsAgain100, countsAgain200, countsAgain400, countsAgain800,
    countsAgain1600, countsAgain3200]
  decide

/-- the counts over every task of the repeat. -/
theorem countsAgain_all : countsAgain againAll =
    [358, 267, 269, 350, 349, 0, 349, 353, 354, 353, 0, 3, 2, 86, 3, 85, 4, 7, 2, 4, 3] := by
  rw [againAll, countsAgain_append, countsAgain_main, countsAgain_aside]; decide

/-- the counts over the main tasks, one statement per count. -/
theorem again_each :
    againMarks.length = 345 ∧
    againMarks.countP (·.alone) = 257 ∧
    againMarks.countP (·.self) = 257 ∧
    againMarks.countP (·.gated) = 338 ∧
    againMarks.countP (·.accepted) = 337 ∧
    againMarks.countP (fun m => m.accepted && !m.gated) = 0 ∧
    againMarks.countP (·.aloneRead) = 337 ∧
    againMarks.countP (·.selfRead) = 341 ∧
    againMarks.countP (·.gatedRead) = 342 ∧
    againMarks.countP (·.acceptedRead) = 341 ∧
    againMarks.countP (fun m => m.acceptedRead && !m.gatedRead) = 0 ∧
    againMarks.countP (·.aloneStuck) = 2 ∧
    againMarks.countP (·.selfStuck) = 1 ∧
    againMarks.countP (fun m => m.gated && !m.alone) = 84 ∧
    againMarks.countP (fun m => m.alone && !m.gated) = 3 ∧
    againMarks.countP (fun m => m.gated && !m.self) = 85 ∧
    againMarks.countP (fun m => m.self && !m.gated) = 4 ∧
    againMarks.countP (fun m => m.gatedRead && !m.aloneRead) = 7 ∧
    againMarks.countP (fun m => m.aloneRead && !m.gatedRead) = 2 ∧
    againMarks.countP (fun m => m.gatedRead && !m.selfRead) = 4 ∧
    againMarks.countP (fun m => m.selfRead && !m.gatedRead) = 3 := by
  have h := countsAgain_main
  simp only [countsAgain, List.cons.injEq, and_true] at h
  exact h

/-- the same over every task of the repeat. -/
theorem againAll_each :
    againAll.length = 358 ∧
    againAll.countP (·.alone) = 267 ∧
    againAll.countP (·.self) = 269 ∧
    againAll.countP (·.gated) = 350 ∧
    againAll.countP (·.accepted) = 349 ∧
    againAll.countP (fun m => m.accepted && !m.gated) = 0 ∧
    againAll.countP (·.aloneRead) = 349 ∧
    againAll.countP (·.selfRead) = 353 ∧
    againAll.countP (·.gatedRead) = 354 ∧
    againAll.countP (·.acceptedRead) = 353 ∧
    againAll.countP (fun m => m.acceptedRead && !m.gatedRead) = 0 ∧
    againAll.countP (·.aloneStuck) = 3 ∧
    againAll.countP (·.selfStuck) = 2 ∧
    againAll.countP (fun m => m.gated && !m.alone) = 86 ∧
    againAll.countP (fun m => m.alone && !m.gated) = 3 ∧
    againAll.countP (fun m => m.gated && !m.self) = 85 ∧
    againAll.countP (fun m => m.self && !m.gated) = 4 ∧
    againAll.countP (fun m => m.gatedRead && !m.aloneRead) = 7 ∧
    againAll.countP (fun m => m.aloneRead && !m.gatedRead) = 2 ∧
    againAll.countP (fun m => m.gatedRead && !m.selfRead) = 4 ∧
    againAll.countP (fun m => m.selfRead && !m.gatedRead) = 3 := by
  have h := countsAgain_all
  simp only [countsAgain, List.cons.injEq, and_true] at h
  exact h

/-! ### The 345 main tasks -/

/-- main tasks. -/
theorem again_tasks : againMarks.length = 345 := again_each.1

/-- right answers of the model alone, locked count. -/
theorem again_alone_locked : againMarks.countP (·.alone) = 257 := again_each.2.1

/-- right answers of the self-check, locked count. -/
theorem again_self_locked : againMarks.countP (·.self) = 257 := again_each.2.2.1

/-- right answers of the gated arm, locked count. -/
theorem again_gated_locked : againMarks.countP (·.gated) = 338 := again_each.2.2.2.1

/-- answers the gate accepted, locked rule. -/
theorem again_accepted : againMarks.countP (·.accepted) = 337 := again_each.2.2.2.2.1

/-- wrong answers among them. -/
theorem again_gate_wrong : againMarks.countP (fun m => m.accepted && !m.gated) = 0 := again_each.2.2.2.2.2.1

/-- right answers of the model alone, later count. -/
theorem again_alone_later : againMarks.countP (·.aloneRead) = 337 := again_each.2.2.2.2.2.2.1

/-- right answers of the self-check, later count. -/
theorem again_self_later : againMarks.countP (·.selfRead) = 341 := again_each.2.2.2.2.2.2.2.1

/-- right answers of the gated arm, later count: the gate run again on the saved tries. -/
theorem again_gated_later : againMarks.countP (·.gatedRead) = 342 := again_each.2.2.2.2.2.2.2.2.1

/-- answers the gate accepts under the later rule. -/
theorem again_accepted_later : againMarks.countP (·.acceptedRead) = 341 := again_each.2.2.2.2.2.2.2.2.2.1

/-- wrong answers among them. -/
theorem again_gate_wrong_later : againMarks.countP (fun m => m.acceptedRead && !m.gatedRead) = 0 := again_each.2.2.2.2.2.2.2.2.2.2.1

/-- answers of the model alone that name no single arm of the task, even by the later rule. -/
theorem again_alone_unusable : againMarks.countP (·.aloneStuck) = 2 := again_each.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same for the self-check. -/
theorem again_self_unusable : againMarks.countP (·.selfStuck) = 1 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- locked count: right for the gated arm and not for the model alone. -/
theorem again_only_gated_locked : againMarks.countP (fun m => m.gated && !m.alone) = 84 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- locked count: right for the model alone and not for the gated arm. -/
theorem again_only_alone_locked : againMarks.countP (fun m => m.alone && !m.gated) = 3 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- locked count: right for the gated arm and not for the self-check. -/
theorem again_only_gated_self_locked : againMarks.countP (fun m => m.gated && !m.self) = 85 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- locked count: right for the self-check and not for the gated arm. -/
theorem again_only_self_locked : againMarks.countP (fun m => m.self && !m.gated) = 4 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the gated arm and not for the model alone. -/
theorem again_only_gated : againMarks.countP (fun m => m.gatedRead && !m.aloneRead) = 7 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the model alone and not for the gated arm. -/
theorem again_only_alone : againMarks.countP (fun m => m.aloneRead && !m.gatedRead) = 2 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the gated arm and not for the self-check. -/
theorem again_only_gated_self : againMarks.countP (fun m => m.gatedRead && !m.selfRead) = 4 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the self-check and not for the gated arm. -/
theorem again_only_self : againMarks.countP (fun m => m.selfRead && !m.gatedRead) = 3 := again_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2

/-- wrong answers of the model alone, locked count. -/
theorem again_alone_wrong_locked : againMarks.length - againMarks.countP (·.alone) = 88 := by rw [again_tasks, again_alone_locked]

/-- wrong answers of the self-check, locked count. -/
theorem again_self_wrong_locked : againMarks.length - againMarks.countP (·.self) = 88 := by rw [again_tasks, again_self_locked]

/-- tasks the gated arm ended without a right answer, locked count. -/
theorem again_gated_ended_locked : againMarks.length - againMarks.countP (·.gated) = 7 := by rw [again_tasks, again_gated_locked]

/-- wrong actions of the model alone, later count: neither right nor unusable. -/
theorem again_alone_wrong_later : againMarks.length - againMarks.countP (·.aloneRead) - againMarks.countP (·.aloneStuck) = 6 := by
  rw [again_tasks, again_alone_later, again_alone_unusable]

/-- wrong actions of the self-check, later count. -/
theorem again_self_wrong_later : againMarks.length - againMarks.countP (·.selfRead) - againMarks.countP (·.selfStuck) = 3 := by
  rw [again_tasks, again_self_later, again_self_unusable]

/-- tasks the gated arm ends without a right answer, later count. -/
theorem again_gated_ended_later : againMarks.length - againMarks.countP (·.gatedRead) = 3 := by rw [again_tasks, again_gated_later]

/-- tasks the gated arm ends without an accepted answer, later count. In one more of these than above no arm
    passes, so doing nothing is right. -/
theorem again_gated_no_action : againMarks.length - againMarks.countP (·.acceptedRead) = 4 := by rw [again_tasks, again_accepted_later]

/-- the paired test of the gated arm against the model alone, locked count. -/
theorem again_p_alone_locked : mcnemar (againMarks.countP (fun m => m.gated && !m.alone))
    (againMarks.countP (fun m => m.alone && !m.gated)) < 1 / 1000 := by
  rw [again_only_gated_locked, again_only_alone_locked]; decide +kernel

/-- the paired test of the gated arm against the self-check, locked count. -/
theorem again_p_self_locked : mcnemar (againMarks.countP (fun m => m.gated && !m.self))
    (againMarks.countP (fun m => m.self && !m.gated)) < 1 / 1000 := by
  rw [again_only_gated_self_locked, again_only_self_locked]; decide +kernel

/-- the paired test of the gated arm against the model alone, later count. -/
theorem again_p_alone : Prints (mcnemar (againMarks.countP (fun m => m.gatedRead && !m.aloneRead))
    (againMarks.countP (fun m => m.aloneRead && !m.gatedRead))) "0.18" := by
  rw [again_only_gated, again_only_alone]; decide +kernel

/-- the paired test of the gated arm against the self-check, later count. -/
theorem again_p_self : Prints (mcnemar (againMarks.countP (fun m => m.gatedRead && !m.selfRead))
    (againMarks.countP (fun m => m.selfRead && !m.gatedRead))) "1.0" := by
  rw [again_only_gated_self, again_only_self]; decide +kernel

/-- one answer of the model alone names an arm of its task by only part of its id
    (kind F, about 3,200 checks, fifth task). The rule reads it as unusable. The run's
    scorer counts it as a wrong action, and so has 7 of those and not 6. -/
theorem again_part_name : ((repeat3200F.value.drop 4).take 1).map (fun r => r.any (fun x =>
    match x.answers.alone with | .other => true | _ => false)) = [true] := by decide +kernel

/-! ### All 358 tasks -/

/-- tasks of the repeat. -/
theorem againAll_tasks : againAll.length = 358 := againAll_each.1

/-- right answers of the model alone, locked count. -/
theorem againAll_alone_locked : againAll.countP (·.alone) = 267 := againAll_each.2.1

/-- right answers of the self-check, locked count. -/
theorem againAll_self_locked : againAll.countP (·.self) = 269 := againAll_each.2.2.1

/-- right answers of the gated arm, locked count. -/
theorem againAll_gated_locked : againAll.countP (·.gated) = 350 := againAll_each.2.2.2.1

/-- right answers of the model alone, later count. -/
theorem againAll_alone_later : againAll.countP (·.aloneRead) = 349 := againAll_each.2.2.2.2.2.2.1

/-- right answers of the self-check, later count. -/
theorem againAll_self_later : againAll.countP (·.selfRead) = 353 := againAll_each.2.2.2.2.2.2.2.1

/-- right answers of the gated arm, later count: the gate run again on the saved tries. -/
theorem againAll_gated_later : againAll.countP (·.gatedRead) = 354 := againAll_each.2.2.2.2.2.2.2.2.1

/-- answers the gate accepts under the later rule. -/
theorem againAll_accepted_later : againAll.countP (·.acceptedRead) = 353 := againAll_each.2.2.2.2.2.2.2.2.2.1

/-- wrong answers among them. -/
theorem againAll_gate_wrong_later : againAll.countP (fun m => m.acceptedRead && !m.gatedRead) = 0 := againAll_each.2.2.2.2.2.2.2.2.2.2.1

/-- answers of the model alone that name no single arm of the task, even by the later rule. -/
theorem againAll_alone_unusable : againAll.countP (·.aloneStuck) = 3 := againAll_each.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same for the self-check. -/
theorem againAll_self_unusable : againAll.countP (·.selfStuck) = 2 := againAll_each.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- wrong actions of the model alone, later count. -/
theorem againAll_alone_wrong_later : againAll.length - againAll.countP (·.aloneRead) - againAll.countP (·.aloneStuck) = 6 := by
  rw [againAll_tasks, againAll_alone_later, againAll_alone_unusable]

/-- wrong actions of the self-check, later count. -/
theorem againAll_self_wrong_later : againAll.length - againAll.countP (·.selfRead) - againAll.countP (·.selfStuck) = 3 := by
  rw [againAll_tasks, againAll_self_later, againAll_self_unusable]

/-- tasks the gated arm ends without a right answer, later count. -/
theorem againAll_gated_ended_later : againAll.length - againAll.countP (·.gatedRead) = 4 := by
  rw [againAll_tasks, againAll_gated_later]

end Organum.Results

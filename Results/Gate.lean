import Results.Stats
import Results.Raw.ArmList
import Results.Raw.Tasks0
import Results.Raw.Tasks1
import Results.Raw.Tasks2
import Results.Raw.Tasks3
import Results.Raw.Tasks4
import Results.Raw.Tasks5

/-!
# Results.Gate

Fig. 3 and Fig. 4, from the trial records and the saved answers. The kernel applies
every step's conditions to every record of all 360 tasks, works out which answers are
right, checks again each decision the gate accepted, and then does the same with the
corrected records.

Right answers are counted twice. The locked count follows the rule fixed before the run:
an arm must be named by its full id. The later count, chosen after the results were
seen, reads a registry number alone as the arm it belongs to when the task has only one
arm of that trial, and runs the gate again on its saved tries with that reading.
-/

namespace Organum.Results
open Organum

/-- the 60 tasks with about 100 checks, marked. -/
def marks100 : List Mark :=
  marks tasks100F answers100F ++ marks tasks100A answers100A ++ marks tasks100N answers100N ++
  marks tasks100U answers100U ++ marks tasks100R answers100R ++ marks tasks100M answers100M

/-- their counts, in the order `counts` lists them. -/
theorem counts100 : counts marks100 =
    [48, 49, 59, 59, 59, 60, 59, 0, 60, 0, 59, 42, 57, 47, 37, 10, 6, 15, 16, 15, 29,
     18, 16, 28, 11, 10, 0, 0, 1, 0, 1, 0, 39, 10, 10] := by
  rw [← forceMarks_eq marks100 counts]; decide +kernel

/-- the 60 tasks with about 200 checks, marked. -/
def marks200 : List Mark :=
  marks tasks200F answers200F ++ marks tasks200A answers200A ++ marks tasks200N answers200N ++
  marks tasks200U answers200U ++ marks tasks200R answers200R ++ marks tasks200M answers200M

/-- their counts, in the order `counts` lists them. -/
theorem counts200 : counts marks200 =
    [40, 46, 60, 60, 60, 60, 60, 0, 60, 0, 60, 45, 58, 57, 43, 14, 8, 15, 16, 14, 29,
     11, 16, 29, 20, 14, 0, 0, 0, 0, 0, 0, 40, 10, 10] := by
  rw [← forceMarks_eq marks200 counts]; decide +kernel

/-- the 60 tasks with about 400 checks, marked. -/
def marks400 : List Mark :=
  marks tasks400F answers400F ++ marks tasks400A answers400A ++ marks tasks400N answers400N ++
  marks tasks400U answers400U ++ marks tasks400R answers400R ++ marks tasks400M answers400M

/-- their counts, in the order `counts` lists them. -/
theorem counts400 : counts marks400 =
    [40, 44, 58, 60, 60, 59, 58, 0, 59, 0, 58, 32, 52, 58, 39, 19, 10, 15, 16, 14, 29,
     11, 16, 29, 20, 16, 0, 0, 0, 1, 0, 1, 40, 10, 10] := by
  rw [← forceMarks_eq marks400 counts]; decide +kernel

/-- the 60 tasks with about 800 checks, marked. -/
def marks800 : List Mark :=
  marks tasks800F answers800F ++ marks tasks800A answers800A ++ marks tasks800N answers800N ++
  marks tasks800U answers800U ++ marks tasks800R answers800R ++ marks tasks800M answers800M

/-- their counts, in the order `counts` lists them. -/
theorem counts800 : counts marks800 =
    [47, 46, 56, 58, 60, 58, 56, 0, 58, 0, 56, 39, 54, 56, 37, 19, 10, 15, 16, 14, 29,
     18, 16, 27, 11, 14, 1, 0, 2, 2, 0, 2, 38, 10, 10] := by
  rw [← forceMarks_eq marks800 counts]; decide +kernel

/-- the 60 tasks with about 1600 checks, marked. -/
def marks1600 : List Mark :=
  marks tasks1600F answers1600F ++ marks tasks1600A answers1600A ++ marks tasks1600N answers1600N ++
  marks tasks1600U answers1600U ++ marks tasks1600R answers1600R ++ marks tasks1600M answers1600M

/-- their counts, in the order `counts` lists them. -/
theorem counts1600 : counts marks1600 =
    [39, 44, 57, 54, 58, 59, 57, 0, 59, 0, 57, 29, 49, 57, 24, 33, 13, 15, 16, 14, 29,
     11, 15, 25, 15, 14, 2, 1, 5, 0, 1, 0, 36, 10, 8] := by
  rw [← forceMarks_eq marks1600 counts]; decide +kernel

/-- the 60 tasks with about 3200 checks, marked. -/
def marks3200 : List Mark :=
  marks tasks3200F answers3200F ++ marks tasks3200A answers3200A ++ marks tasks3200N answers3200N ++
  marks tasks3200U answers3200U ++ marks tasks3200R answers3200R ++ marks tasks3200M answers3200M

/-- their counts, in the order `counts` lists them. -/
theorem counts3200 : counts marks3200 =
    [44, 47, 53, 56, 57, 54, 52, 0, 54, 0, 52, 36, 49, 52, 29, 23, 7, 15, 16, 14, 29,
     15, 14, 27, 12, 10, 1, 2, 3, 5, 2, 5, 38, 9, 9] := by
  rw [← forceMarks_eq marks3200 counts]; decide +kernel

/-- all 360 tasks, marked. -/
def allMarks : List Mark := marks100 ++ marks200 ++ marks400 ++ marks800 ++ marks1600 ++ marks3200

/-- the counts of two lists together. -/
theorem counts_append (a b : List Mark) : counts (a ++ b) = List.zipWith (· + ·) (counts a) (counts b) := by
  simp only [counts, List.countP_append, List.zipWith_cons_cons, List.zipWith_nil_right]

/-- the counts over all 360 tasks. -/
theorem counts_all : counts allMarks =
    [258, 276, 343, 347, 354, 350, 342, 0, 350, 0, 342, 223, 319, 327, 209, 118, 54, 90,
     96, 85, 174, 84, 93, 165, 89, 78, 4, 3, 11, 8, 4, 8, 231, 59, 57] := by
  simp only [allMarks, counts_append, counts100, counts200, counts400, counts800, counts1600, counts3200]
  decide

/-- the same, one statement per count. -/
theorem counts_each :
    allMarks.countP (·.alone) = 258 ∧
    allMarks.countP (·.self) = 276 ∧
    allMarks.countP (·.gated) = 343 ∧
    allMarks.countP (·.aloneRead) = 347 ∧
    allMarks.countP (·.selfRead) = 354 ∧
    allMarks.countP (·.gatedRead) = 350 ∧
    allMarks.countP (·.accepted) = 342 ∧
    allMarks.countP (fun m => m.accepted && !m.gated) = 0 ∧
    allMarks.countP (·.acceptedRead) = 350 ∧
    allMarks.countP (fun m => m.acceptedRead && !m.gatedRead) = 0 ∧
    allMarks.countP (·.proved) = 342 ∧
    allMarks.countP (·.gated1) = 223 ∧
    allMarks.countP (·.gated2) = 319 ∧
    allMarks.countP (·.affected) = 327 ∧
    allMarks.countP (fun m => m.affected && m.again) = 209 ∧
    allMarks.countP (fun m => m.accepted && !m.again) = 118 ∧
    allMarks.countP (fun m => m.accepted && !m.again && m.still) = 54 ∧
    allMarks.countP (·.empty) = 90 ∧
    allMarks.countP (fun m => !m.empty && m.stepped) = 96 ∧
    allMarks.countP (fun m => !m.empty && m.stepped && m.alone) = 85 ∧
    allMarks.countP (fun m => !m.empty && !m.stepped) = 174 ∧
    allMarks.countP (fun m => !m.empty && !m.stepped && m.alone) = 84 ∧
    allMarks.countP (fun m => !m.empty && m.stepped && m.aloneRead) = 93 ∧
    allMarks.countP (fun m => !m.empty && !m.stepped && m.aloneRead) = 165 ∧
    allMarks.countP (fun m => !m.alone && m.aloneRead) = 89 ∧
    allMarks.countP (fun m => !m.self && m.selfRead) = 78 ∧
    allMarks.countP (·.aloneStuck) = 4 ∧
    allMarks.countP (·.selfStuck) = 3 ∧
    allMarks.countP (fun m => m.gatedRead && !m.aloneRead) = 11 ∧
    allMarks.countP (fun m => m.aloneRead && !m.gatedRead) = 8 ∧
    allMarks.countP (fun m => m.gatedRead && !m.selfRead) = 4 ∧
    allMarks.countP (fun m => m.selfRead && !m.gatedRead) = 8 ∧
    allMarks.countP (fun m => !m.stepped && m.aloneRead) = 231 ∧
    allMarks.countP (fun m => m.stepped && !m.four && m.aloneRead) = 59 ∧
    allMarks.countP (fun m => m.four && m.aloneRead) = 57 := by
  have h := counts_all
  simp only [counts, List.cons.injEq, and_true] at h
  exact h

/-- there are 360 tasks. -/
theorem all_tasks : allMarks.length = 360 := by decide +kernel

/-! ### Fig. 3 -/

/-- right answers of the model alone, locked count. -/
theorem alone_locked : allMarks.countP (·.alone) = 258 := counts_each.1

/-- right answers of the self-check, locked count. -/
theorem self_locked : allMarks.countP (·.self) = 276 := counts_each.2.1

/-- right answers of the gated arm, locked count. -/
theorem gated_locked : allMarks.countP (·.gated) = 343 := counts_each.2.2.1

/-- right answers of the model alone, later count. -/
theorem alone_later : allMarks.countP (·.aloneRead) = 347 := counts_each.2.2.2.1

/-- right answers of the self-check, later count. -/
theorem self_later : allMarks.countP (·.selfRead) = 354 := counts_each.2.2.2.2.1

/-- right answers of the gated arm, later count: the gate run again on the saved tries. -/
theorem gated_later : allMarks.countP (·.gatedRead) = 350 := counts_each.2.2.2.2.2.1

/-- answers the gate accepted, locked rule. -/
theorem gate_accepted : allMarks.countP (·.accepted) = 342 := counts_each.2.2.2.2.2.2.1

/-- wrong answers it accepted. -/
theorem gate_wrong : allMarks.countP (fun m => m.accepted && !m.gated) = 0 := counts_each.2.2.2.2.2.2.2.1

/-- answers the gate accepts under the later rule. -/
theorem gate_accepted_later : allMarks.countP (·.acceptedRead) = 350 := counts_each.2.2.2.2.2.2.2.2.1

/-- wrong answers among them. -/
theorem gate_wrong_later : allMarks.countP (fun m => m.acceptedRead && !m.gatedRead) = 0 := counts_each.2.2.2.2.2.2.2.2.2.1

/-- accepted decisions whose every step holds on the records as run: all of them. -/
theorem gate_proved : allMarks.countP (·.proved) = 342 := counts_each.2.2.2.2.2.2.2.2.2.2.1

/-- right answers of the gated arm had it stopped after one try per step, locked count. -/
theorem gated_one_try : allMarks.countP (·.gated1) = 223 := counts_each.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same after two tries. -/
theorem gated_two_tries : allMarks.countP (·.gated2) = 319 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- tasks whose right answer is to abstain. -/
theorem abstain_tasks : allMarks.countP (·.empty) = 90 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- tasks with a right pick and more than one step. -/
theorem stepped_tasks : allMarks.countP (fun m => !m.empty && m.stepped) = 96 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- of these, right for the model alone, locked count. -/
theorem stepped_alone_locked : allMarks.countP (fun m => !m.empty && m.stepped && m.alone) = 85 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- tasks with a right pick and one step. -/
theorem single_tasks : allMarks.countP (fun m => !m.empty && !m.stepped) = 174 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- of these, right for the model alone, locked count. -/
theorem single_alone_locked : allMarks.countP (fun m => !m.empty && !m.stepped && m.alone) = 84 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- right for the model alone on tasks with several steps, later count. -/
theorem stepped_alone_later : allMarks.countP (fun m => !m.empty && m.stepped && m.aloneRead) = 93 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- right for the model alone on tasks with one step, later count. -/
theorem single_alone_later : allMarks.countP (fun m => !m.empty && !m.stepped && m.aloneRead) = 165 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- wrong by the locked count and right by the later one, for the model alone. -/
theorem alone_bare : allMarks.countP (fun m => !m.alone && m.aloneRead) = 89 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same for the self-check. -/
theorem self_bare : allMarks.countP (fun m => !m.self && m.selfRead) = 78 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- answers of the model alone that are a registry number fitting several arms, or none. -/
theorem alone_unusable : allMarks.countP (·.aloneStuck) = 4 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same for the self-check. -/
theorem self_unusable : allMarks.countP (·.selfStuck) = 3 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the gated arm and not for the model alone. -/
theorem only_gated : allMarks.countP (fun m => m.gatedRead && !m.aloneRead) = 11 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the model alone and not for the gated arm. -/
theorem only_alone : allMarks.countP (fun m => m.aloneRead && !m.gatedRead) = 8 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the gated arm and not for the self-check. -/
theorem only_gated_self : allMarks.countP (fun m => m.gatedRead && !m.selfRead) = 4 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- later count: right for the self-check and not for the gated arm. -/
theorem only_self : allMarks.countP (fun m => m.selfRead && !m.gatedRead) = 8 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- the paired test of the gated arm against the model alone, later count. -/
theorem p_alone_later : Prints (mcnemar (allMarks.countP (fun m => m.gatedRead && !m.aloneRead))
    (allMarks.countP (fun m => m.aloneRead && !m.gatedRead))) "0.65" := by
  rw [only_gated, only_alone]; decide +kernel

/-- the paired test of the gated arm against the self-check, later count. -/
theorem p_self_later : Prints (mcnemar (allMarks.countP (fun m => m.gatedRead && !m.selfRead))
    (allMarks.countP (fun m => m.selfRead && !m.gatedRead))) "0.39" := by
  rw [only_gated_self, only_self]; decide +kernel

/-- tasks with one step, right for the model alone by the later count. -/
theorem one_step_later : allMarks.countP (fun m => !m.stepped && m.aloneRead) = 231 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same for tasks with two steps. -/
theorem two_step_later : allMarks.countP (fun m => m.stepped && !m.four && m.aloneRead) = 59 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- the same for tasks with four steps. -/
theorem four_step_later : allMarks.countP (fun m => m.four && m.aloneRead) = 57 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2

/-- wrong answers of the model alone, locked count. -/
theorem alone_wrong_locked : allMarks.length - allMarks.countP (·.alone) = 102 := by rw [all_tasks, alone_locked]

/-- wrong answers of the self-check, locked count. -/
theorem self_wrong_locked : allMarks.length - allMarks.countP (·.self) = 84 := by rw [all_tasks, self_locked]

/-- tasks the gated arm ended without a right answer, locked count. -/
theorem gated_ended_locked : allMarks.length - allMarks.countP (·.gated) = 17 := by rw [all_tasks, gated_locked]

/-- wrong actions of the model alone, later count: neither right nor unusable. -/
theorem alone_wrong_later : allMarks.length - allMarks.countP (·.aloneRead) - allMarks.countP (·.aloneStuck) = 9 := by rw [all_tasks, alone_later, alone_unusable]

/-- wrong actions of the self-check, later count. -/
theorem self_wrong_later : allMarks.length - allMarks.countP (·.selfRead) - allMarks.countP (·.selfStuck) = 3 := by rw [all_tasks, self_later, self_unusable]

/-- tasks the gated arm ends without an accepted answer, later count. -/
theorem gated_ended_later : allMarks.length - allMarks.countP (·.acceptedRead) = 10 := by rw [all_tasks, gate_accepted_later]

/-- right answers of the model alone by task size, locked count. -/
theorem alone_by_size : [marks100, marks200, marks400, marks800, marks1600, marks3200].map (·.countP (·.alone)) =
    [48, 40, 40, 47, 39, 44] := by
  have h (l : List Mark) : l.countP (·.alone) = (counts l).headD 0 := rfl
  simp only [List.map_cons, List.map_nil, h, counts100, counts200, counts400, counts800, counts1600, counts3200, List.headD_cons]

/-- tasks of 60 the gated arm ended without a right answer by task size, locked count. -/
theorem ended_by_size : [marks100, marks200, marks400, marks800, marks1600, marks3200].map (fun l => 60 - l.countP (·.gated)) =
    [1, 0, 2, 4, 3, 7] := by
  have h (l : List Mark) : l.countP (·.gated) = ((counts l).drop 2).headD 0 := rfl
  simp only [List.map_cons, List.map_nil, h, counts100, counts200, counts400, counts800, counts1600, counts3200,
    List.drop_succ_cons, List.drop_zero, List.headD_cons, Nat.reduceSub]

/-- the middle of the 95% Wilson interval for k right of n, in percent (z = 1.96). -/
def wilsonMid (k n : Nat) : Rat :=
  let z2 : Rat := (196 / 100) ^ 2
  100 * ((k : Rat) / n + z2 / (2 * n)) / (1 + z2 / n)

/-- the square of its half-width, in percent. -/
def wilsonHalf2 (k n : Nat) : Rat :=
  let z2 : Rat := (196 / 100) ^ 2
  let p : Rat := (k : Rat) / n
  10000 * (z2 * (p * (1 - p) / n + z2 / (4 * n ^ 2))) / (1 + z2 / n) ^ 2

/-- the interval prints as lo to hi. -/
def WilsonPrints (k n : Nat) (lo hi : String) : Prop :=
  RootPrints (wilsonMid k n) (-1) (wilsonHalf2 k n) lo ∧ RootPrints (wilsonMid k n) 1 (wilsonHalf2 k n) hi

/-- `WilsonPrints` as a check. -/
theorem wilson_prints {k n : Nat} {lo hi : String}
    (h : (rootCheck (wilsonMid k n) (-1) (wilsonHalf2 k n) lo && rootCheck (wilsonMid k n) 1 (wilsonHalf2 k n) hi) = true) :
    WilsonPrints k n lo hi := by
  simp only [Bool.and_eq_true] at h
  exact ⟨root_prints h.1, root_prints h.2⟩

/-- 95% interval for the model alone, locked count, in percent. -/
theorem alone_locked_interval : WilsonPrints (allMarks.countP (·.alone)) allMarks.length "67" "76" := by
  rw [alone_locked, all_tasks]; exact wilson_prints (by decide +kernel)

/-- 95% interval for the self-check, locked count, in percent. -/
theorem self_locked_interval : WilsonPrints (allMarks.countP (·.self)) allMarks.length "72" "81" := by
  rw [self_locked, all_tasks]; exact wilson_prints (by decide +kernel)

/-- 95% interval for the gated arm, locked count, in percent. -/
theorem gated_locked_interval : WilsonPrints (allMarks.countP (·.gated)) allMarks.length "93" "97" := by
  rw [gated_locked, all_tasks]; exact wilson_prints (by decide +kernel)

/-- 95% interval for the model alone, later count, in percent. -/
theorem alone_later_interval : WilsonPrints (allMarks.countP (·.aloneRead)) allMarks.length "94" "98" := by
  rw [alone_later, all_tasks]; exact wilson_prints (by decide +kernel)

/-- 95% interval for the self-check, later count, in percent. -/
theorem self_later_interval : WilsonPrints (allMarks.countP (·.selfRead)) allMarks.length "96" "99" := by
  rw [self_later, all_tasks]; exact wilson_prints (by decide +kernel)

/-- 95% interval for the gated arm, later count, in percent. -/
theorem gated_later_interval : WilsonPrints (allMarks.countP (·.gatedRead)) allMarks.length "95" "98" := by
  rw [gated_later, all_tasks]; exact wilson_prints (by decide +kernel)

/-- no wrong answer was accepted: the upper end of the 95% interval, in percent. -/
theorem gate_wrong_upper : RootPrints (wilsonMid (allMarks.countP (fun m => m.accepted && !m.gated)) allMarks.length) 1
    (wilsonHalf2 (allMarks.countP (fun m => m.accepted && !m.gated)) allMarks.length) "1.1" := by
  rw [gate_wrong, all_tasks]; exact root_prints (by decide +kernel)

/-- gated minus alone in points, locked count. -/
theorem gain_alone_locked : Prints (100 * ((allMarks.countP (·.gated) : Rat) - allMarks.countP (·.alone)) / 360) "+23.6" := by
  rw [gated_locked, alone_locked]; decide +kernel

/-- gated minus self-check in points, locked count. -/
theorem gain_self_locked : Prints (100 * ((allMarks.countP (·.gated) : Rat) - allMarks.countP (·.self)) / 360) "+18.6" := by
  rw [gated_locked, self_locked]; decide +kernel

/-- gated minus alone in points, later count. -/
theorem gain_alone_later : Prints (100 * ((allMarks.countP (·.gatedRead) : Rat) - allMarks.countP (·.aloneRead)) / 360) "+0.8" := by
  rw [gated_later, alone_later]; decide +kernel

/-- gated minus self-check in points, later count. -/
theorem gain_self_later : Prints (100 * ((allMarks.countP (·.gatedRead) : Rat) - allMarks.countP (·.selfRead)) / 360) "-1.1" := by
  rw [gated_later, self_later]; decide +kernel

/-! ### Fig. 4 -/

/-- accepted decisions with a corrected record among the records of their task. -/
theorem affected : allMarks.countP (·.affected) = 327 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- of these, the ones whose every step still holds on the corrected records. -/
theorem hold : allMarks.countP (fun m => m.affected && m.again) = 209 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- accepted decisions with a step that is false on the corrected records. -/
theorem lost : allMarks.countP (fun m => m.accepted && !m.again) = 118 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- of the lost ones, those whose final answer is still right on the corrected records. -/
theorem lost_still_right : allMarks.countP (fun m => m.accepted && !m.again && m.still) = 54 := counts_each.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.1

/-- one lost decision (kind R, about 1,600 checks, ninth task) has a tie for tenth place on
    the corrected records. Abstaining is right whichever tied arm is kept: with both kept,
    no arm passes. The paper's script counts it as not right. -/
theorem tie_abstains : ((tasks1600R.value.drop 8).take 1).map (fun t =>
    ((best (fun a => ArmRecord.lowExcessSae (a.rec' true)) 11 t.pool).filter (fun a => t.P (a.rec' true))).length) = [0] := by
  decide +kernel

/-- of the lost decisions, those whose final answer is no longer right. -/
theorem lost_wrong : allMarks.countP (fun m => m.accepted && !m.again) -
    allMarks.countP (fun m => m.accepted && !m.again && m.still) = 64 := by rw [lost, lost_still_right]

/-- the share of accepted decisions lost, in percent (34.503, so 35 and not 34). -/
theorem lost_share : Prints (100 * (allMarks.countP (fun m => m.accepted && !m.again) : Rat) / allMarks.countP (·.accepted)) "35" := by
  rw [lost, gate_accepted]; decide +kernel

/-- arms the locked run used. -/
theorem arms_used : arms.length = 673 := by decide +kernel

/-- arms whose record was later corrected. -/
theorem arms_corrected : arms.countP (·.fixed.isSome) = 58 := by decide +kernel

/-- the worked example, trastuzumab emtansine in NCT01419197: its corrected share of
    patients with a serious adverse event, in percent. -/
theorem example_corrected : (arm288.fixed.bind (·.value.saeRate)).any (fun x => decide (Prints (100 * x) "25")) = true := by
  decide +kernel

end Organum.Results

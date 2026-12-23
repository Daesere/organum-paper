import Results.Words

/-!
# Results.Arms

Fig. 3 and Fig. 4: tasks over trial arms, the saved answers of Haiku, and what makes
an answer right. Conditions and scores are the paper's own `ArmRecord` words. Where
the paper's `setMeets`, `topKMeets` and `pickBestId` name an arm by its text id, an
arm goes by its number in the table here, which the kernel compares faster.
-/

namespace Organum.Results
open Organum

/-- a trial arm by its number in the table, with its trial's registry number: its record as the locked run used it, and
    its corrected record if that one was wrong. -/
structure Arm where
  no    : Nat
  trial : Nat
  run   : Record ArmRecord
  fixed : Option (Record ArmRecord)

/-- the record to judge by: as run, or corrected. -/
def Arm.rec' (corrected : Bool) (a : Arm) : ArmRecord :=
  match corrected, a.fixed with
  | true, some r => r.value
  | _, _ => a.run.value

/-- a step before the last: keep the arms that pass, or the k with the highest score. -/
inductive Step where
  | keep (P : ArmRecord → Bool)
  | top (k : Nat) (s : ArmRecord → Rat)

/-- a task: arms to choose from, the steps, and the last step, which picks the arm with
    the highest score among those that pass, or abstains if none does. -/
structure Task where
  pool  : List Arm
  steps : List Step
  P     : ArmRecord → Bool
  s     : ArmRecord → Rat

/-- how a run ended: with no usable or proved answer, by abstaining, with the pick of an
    arm by its full id, with a registry number alone, which names a trial and no arm, or
    with a name that is neither. `unasked` arises only when the gate is run again by the
    later rule: a step passes that failed in the run, so the next one was never asked. -/
inductive Final where
  | ended
  | abstain
  | pick (no : Nat)
  | bare (trial : Nat)
  | other
  | unasked

/-- one try of the gated arm at a step: nothing readable, a list (arms by full id,
    registry numbers alone, and how many names were neither), or a last answer. -/
inductive Try where
  | unreadable
  | keep (arms : List Nat) (bare : List Nat) (other : Nat)
  | last (f : Final)

/-- the saved answers to one task: the final answers of the model alone and of the
    self-check, and every try of the gated arm at every step it reached. -/
structure Answers where
  alone : Final
  self  : Final
  gated : List (List Try)

/-- put an arm before the first one with a lower score. -/
def place (s : Arm → Rat) (a : Arm) : List Arm → List Arm
  | [] => [a]
  | b :: l => if s b < s a then a :: b :: l else b :: place s a l

/-- the k arms with the highest score. -/
def best (s : Arm → Rat) (k : Nat) : List Arm → List Arm
  | [] => []
  | a :: l => (place s a (best s k l)).take k

/-- what a step leaves, done right. -/
def Step.apply (c : Bool) (l : List Arm) : Step → List Arm
  | keep P => l.filter (fun a => P (a.rec' c))
  | top k s => best (fun a => s (a.rec' c)) k l

/-- the arms that pass the last step's conditions, after every step done right. -/
def Task.passing (c : Bool) (t : Task) : List Arm :=
  (t.steps.foldl (Step.apply c) t.pool).filter (fun a => t.P (a.rec' c))

/-- arm i is among the given arms and none of them scores higher. -/
def isBest (c : Bool) (s : ArmRecord → Rat) (l : List Arm) (i : Nat) : Bool :=
  l.any (fun a => Nat.beq a.no i && l.all (fun b => decide (s (b.rec' c) ≤ s (a.rec' c))))

/-- the final answer is right under the locked rule: the best arm by its full id, or an
    abstention when none passes. A registry number alone is wrong, and a run that ended
    without an answer counts as an abstention. -/
def Final.right (c : Bool) (t : Task) : Final → Bool
  | pick i => isBest c t.s (t.passing c) i
  | bare _ => false
  | other => false
  | unasked => false
  | _ => (t.passing c).isEmpty

/-- the arms of the task's records that a registry number could mean. -/
def Task.named (t : Task) (n : Nat) : List Arm := t.pool.filter (fun a => Nat.beq a.trial n)

/-- right when a registry number that fits exactly one arm of the task is read as that
    arm. Chosen after the results were seen; not the locked rule. -/
def Final.rightRead (t : Task) : Final → Bool
  | bare n => match t.named n with
    | [a] => isBest false t.s (t.passing false) a.no
    | _ => false
  | f => f.right false t

/-- the gate accepted the answer. -/
def Final.accepted : Final → Bool
  | ended => false
  | unasked => false
  | _ => true

/-- a set of arm numbers as one number, with bit i for arm i: the kernel then tests
    membership in one step. -/
def bits : List Nat → Nat
  | [] => 0
  | i :: l => 2 ^ i ||| bits l

/-- bit i is set exactly when i is in the list. -/
theorem testBit_bits (l : List Nat) (i : Nat) : (bits l).testBit i = l.any (Nat.beq i) := by
  induction l with
  | nil => simp [bits]
  | cons a l ih =>
    simp only [bits, Nat.testBit_or, ih, List.any_cons, Nat.testBit_two_pow]
    congr 1
    by_cases h : a = i
    · subst h; simp
    · have h2 : ¬ i = a := fun e => h e.symm
      have h3 : Nat.beq i a = false := by
        cases e : Nat.beq i a
        · rfl
        · exact absurd (Nat.eq_of_beq_eq_true e) h2
      simp [h, h3]

/-- the arms of a list whose numbers are in a set. -/
def among (l : List Arm) (m : Nat) : List Arm := l.filter (fun a => m.testBit a.no)

/-- the list kept at a step meets it: exactly the arms that pass, or k different arms
    with none left out that scores higher. -/
def Step.met (c : Bool) (l : List Arm) (ans : List Nat) (st : Step) : Bool :=
  force (bits ans) fun m =>
  match st with
  | keep P => l.all (fun a => P (a.rec' c) == m.testBit a.no) &&
      force (bits (l.map (·.no))) fun n => ans.all (fun i => n.testBit i)
  | top k s =>
    Nat.beq ans.length (min k l.length) && Nat.beq (among l m).length ans.length &&
    l.all (fun b => m.testBit b.no || (among l m).all (fun a => decide (s (b.rec' c) ≤ s (a.rec' c))))

/-- every step of a decision meets its requirement, each judged on the list the step
    before it kept: what the gate proved. -/
def holds (c : Bool) (t : Task) (f : Final) : List Arm → List Step → List (List Nat) → Bool
  | l, st :: ss, a :: as => st.met c l a && (force (bits a) fun m => holds c t f (among l m) ss as)
  | l, [], [] =>
    let p := l.filter (fun a => t.P (a.rec' c))
    match f with
    | .pick i => isBest c t.s p i
    | .abstain => p.isEmpty
    | _ => false
  | _, _, _ => false

/-- the names in a listed try, if all can be used. Under the later rule (`read`) a
    registry number that fits one arm of the task is that arm. -/
def Try.names (read : Bool) (t : Task) : Try → Option (List Nat)
  | keep l b o =>
    if !(Nat.beq o 0) then none
    else if b.isEmpty then some l
    else if !read then none
    else
      let r := b.map t.named
      if r.all (fun x => Nat.beq x.length 1) then some (l ++ r.flatten.map (·.no)) else none
  | _ => none

/-- a last answer after reading a registry number by the later rule. -/
def Final.read (t : Task) : Final → Final
  | bare n => match t.named n with
    | [a] => pick a.no
    | _ => bare n
  | f => f

/-- still not an arm after that: a registry number that fits several arms of the task or
    none, or a name that is neither. -/
def Final.stuck (t : Task) (f : Final) : Bool :=
  match f.read t with
  | bare _ => true
  | other => true
  | _ => false

/-- a last answer meets the last step on the list kept so far. -/
def Final.met (t : Task) (l : List Arm) (f : Final) : Bool := holds false t f l [] []

/-- the gate run again on the saved tries, at most k per step: the first try that meets
    its step on the list kept so far is accepted, and the run ends when no try does or
    when the next step was never asked. Gives the lists kept and the final answer. -/
def replay (read : Bool) (k : Nat) (t : Task) : List Arm → List Step → List (List Try) → List (List Nat) × Final
  | l, st :: ss, ts :: rest =>
    match (ts.take k).findSome? (fun x => (x.names read t).bind (fun n => if st.met false l n then some n else none)) with
    | some n =>
      let r := force (bits n) fun m => replay read k t (among l m) ss rest
      (n :: r.1, r.2)
    | none => ([], .ended)
  | l, [], [ts] =>
    match (ts.take k).findSome? (fun x => match x with
        | .last f =>
          let f := if read then f.read t else f
          if f.met t l then some f else none
        | _ => none) with
    | some f => ([], f)
    | none => ([], .ended)
  | _, _, _ => ([], .unasked)

/-- what is found about one task. Locked rule: right or not for the three arms, whether
    the gate accepted, and the gated arm had it stopped after one or two tries. Later
    rule: right or not for the three arms, and whether the gate accepted. Then, for the
    accepted decision: whether it rests on a corrected record, holds on the records as
    run, holds on the corrected ones, and is still the right final answer on those.
    Last, whether the task has more than one step, whether to abstain is right, whether
    the model alone and the self-check ended on a registry number that fits several arms
    or none, and whether the task has four steps. -/
structure Mark where
  alone     : Bool
  self      : Bool
  gated     : Bool
  gated1    : Bool
  gated2    : Bool
  accepted  : Bool
  aloneRead : Bool
  selfRead  : Bool
  gatedRead : Bool
  acceptedRead : Bool
  affected  : Bool
  proved    : Bool
  again     : Bool
  still     : Bool
  stepped   : Bool
  empty     : Bool
  aloneStuck : Bool
  selfStuck : Bool
  four      : Bool

/-- work out the marks of one task. -/
def mark (x : Task × Answers) : Mark :=
  let t := x.1
  let a := x.2
  let g := replay false 3 t t.pool t.steps a.gated
  let r := replay true 3 t t.pool t.steps a.gated
  let ok := g.2.accepted
  { alone := a.alone.right false t, self := a.self.right false t, gated := g.2.right false t,
    gated1 := (replay false 1 t t.pool t.steps a.gated).2.right false t,
    gated2 := (replay false 2 t t.pool t.steps a.gated).2.right false t,
    accepted := ok,
    aloneRead := a.alone.rightRead t, selfRead := a.self.rightRead t,
    gatedRead := r.2.right false t, acceptedRead := r.2.accepted,
    affected := ok && t.pool.any (·.fixed.isSome),
    proved := ok && holds false t g.2 t.pool t.steps g.1,
    again := ok && holds true t g.2 t.pool t.steps g.1,
    still := ok && g.2.right true t,
    stepped := !t.steps.isEmpty, empty := (t.passing false).isEmpty,
    aloneStuck := a.alone.stuck t, selfStuck := a.self.stuck t,
    four := Nat.beq t.steps.length 3 }

/-- how many tasks have each mark. -/
def counts (l : List Mark) : List Nat :=
  [l.countP (·.alone),
   l.countP (·.self),
   l.countP (·.gated),
   l.countP (·.aloneRead),
   l.countP (·.selfRead),
   l.countP (·.gatedRead),
   l.countP (·.accepted),
   l.countP (fun m => m.accepted && !m.gated),
   l.countP (·.acceptedRead),
   l.countP (fun m => m.acceptedRead && !m.gatedRead),
   l.countP (·.proved),
   l.countP (·.gated1),
   l.countP (·.gated2),
   l.countP (·.affected),
   l.countP (fun m => m.affected && m.again),
   l.countP (fun m => m.accepted && !m.again),
   l.countP (fun m => m.accepted && !m.again && m.still),
   l.countP (·.empty),
   l.countP (fun m => !m.empty && m.stepped),
   l.countP (fun m => !m.empty && m.stepped && m.alone),
   l.countP (fun m => !m.empty && !m.stepped),
   l.countP (fun m => !m.empty && !m.stepped && m.alone),
   l.countP (fun m => !m.empty && m.stepped && m.aloneRead),
   l.countP (fun m => !m.empty && !m.stepped && m.aloneRead),
   l.countP (fun m => !m.alone && m.aloneRead),
   l.countP (fun m => !m.self && m.selfRead),
   l.countP (·.aloneStuck),
   l.countP (·.selfStuck),
   l.countP (fun m => m.gatedRead && !m.aloneRead),
   l.countP (fun m => m.aloneRead && !m.gatedRead),
   l.countP (fun m => m.gatedRead && !m.selfRead),
   l.countP (fun m => m.selfRead && !m.gatedRead),
   l.countP (fun m => !m.stepped && m.aloneRead),
   l.countP (fun m => m.stepped && !m.four && m.aloneRead),
   l.countP (fun m => m.four && m.aloneRead)]

/-- work out a truth value before it is used. -/
def forceBool {α : Type} (b : Bool) (k : Bool → α) : α :=
  match b with
  | true => k true
  | false => k false

/-- `forceBool` changes nothing but the order of work. -/
theorem forceBool_eq {α : Type} (b : Bool) (k : Bool → α) : forceBool b k = k b := by cases b <;> rfl

/-- work out every mark once, then use the list. -/
def forceMarks {α : Type} : List Mark → (List Mark → α) → α
  | [], k => k []
  | m :: l, k =>
    forceBool m.alone fun b0 => forceBool m.self fun b1 => forceBool m.gated fun b2 => forceBool m.gated1 fun b3 =>
    forceBool m.gated2 fun b4 => forceBool m.accepted fun b5 => forceBool m.aloneRead fun b6 => forceBool m.selfRead fun b7 =>
    forceBool m.gatedRead fun b8 => forceBool m.acceptedRead fun b9 => forceBool m.affected fun b10 => forceBool m.proved fun b11 =>
    forceBool m.again fun b12 => forceBool m.still fun b13 => forceBool m.stepped fun b14 => forceBool m.empty fun b15 =>
    forceBool m.aloneStuck fun b16 => forceBool m.selfStuck fun b17 => forceBool m.four fun b18 =>
    forceMarks l fun r => k (⟨b0, b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12, b13, b14, b15, b16, b17, b18⟩ :: r)

/-- `forceMarks` changes nothing but the order of work. -/
theorem forceMarks_eq {α : Type} (l : List Mark) (k : List Mark → α) : forceMarks l k = k l := by
  induction l generalizing k with
  | nil => rfl
  | cons m l ih => simp only [forceMarks, forceBool_eq, ih]

/-- n choose k, worked out from left to right. -/
def choices (n : Nat) : Nat → Nat
  | 0 => 1
  | k + 1 => choices n k * (n - k) / (k + 1)

/-- McNemar's exact two-sided p-value for paired answers: one arm alone is right on a tasks
    and the other alone on b. Twice the chance of a split at least this uneven, if each of
    the a + b tasks were a fair coin toss, and at most 1. -/
def mcnemar (a b : Nat) : Rat :=
  min 1 (2 * (((List.range (min a b + 1)).map (choices (a + b))).sum : Rat) / 2 ^ (a + b))

/-- the arm with its corrected record in place of a wrong one. -/
def Arm.corrected (a : Arm) : Arm := { a with run := a.fixed.getD a.run, fixed := none }

/-- the task on the corrected records. -/
def Task.corrected (t : Task) : Task := { t with pool := t.pool.map Arm.corrected }

/-- the saved answers of the repeat to one task, and whether the task was set aside before
    the run: it ranks by serious adverse events, and a record's count of them is unknown. -/
structure Repeated where
  aside   : Bool
  answers : Answers

/-- the marks of the repeat's tasks in a file, on the corrected records: the main ones, or
    those set aside. -/
def marksAgain (aside : Bool) (t : Record (List Task)) (a : Record (List (Option Repeated))) : List Mark :=
  (t.value.zip a.value).filterMap fun x => match x.2 with
    | some r => if r.aside == aside then some (mark (x.1.corrected, r.answers)) else none
    | none => none

/-- how many tasks of the repeat have each mark: all, right for the three arms by the
    locked rule, accepted by the gate and wrong among those, the same five by the later
    rule, unusable for the model alone and the self-check, and right for one arm and not
    another, gated against alone and gated against self-check, by each rule. -/
def countsAgain (l : List Mark) : List Nat :=
  [l.length,
   l.countP (·.alone),
   l.countP (·.self),
   l.countP (·.gated),
   l.countP (·.accepted),
   l.countP (fun m => m.accepted && !m.gated),
   l.countP (·.aloneRead),
   l.countP (·.selfRead),
   l.countP (·.gatedRead),
   l.countP (·.acceptedRead),
   l.countP (fun m => m.acceptedRead && !m.gatedRead),
   l.countP (·.aloneStuck),
   l.countP (·.selfStuck),
   l.countP (fun m => m.gated && !m.alone),
   l.countP (fun m => m.alone && !m.gated),
   l.countP (fun m => m.gated && !m.self),
   l.countP (fun m => m.self && !m.gated),
   l.countP (fun m => m.gatedRead && !m.aloneRead),
   l.countP (fun m => m.aloneRead && !m.gatedRead),
   l.countP (fun m => m.gatedRead && !m.selfRead),
   l.countP (fun m => m.selfRead && !m.gatedRead)]

/-- the marks of the tasks in a file, each with its saved answers. -/
def marks (t : Record (List Task)) (a : Record (List Answers)) : List Mark :=
  (t.value.zip a.value).map mark

end Organum.Results

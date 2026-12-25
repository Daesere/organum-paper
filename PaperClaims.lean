import Lewis2026

/-!
# The paper's claims, written as Lean challenges (draft, version 1, 2026-12-25)

Each claim is a definition over results that may not exist yet. No expected value is filled in.
A challenge is answered when the real records are in: by a proof of the claim, or of its negation.

* **Level**: reports a count. Any result satisfies it, so it cannot fail (`level_never_fails`).
* **Can fail**: made-up results show that it can hold and that it can fail.

Nothing is frozen. A statement may be edited until its test runs: add a line to its `versions` with the
reason, keep the old statement in the repository's history, and set `frozen` to the commit before the run.
-/

namespace Organum.PaperClaims
open Lewis2026

/-! ## How each claim is tracked -/

inductive Kind where
  | level | canFail | argument
  deriving Repr, DecidableEq

inductive Written where
  | beforeTest | afterResult
  deriving Repr, DecidableEq

structure Version where
  number : Nat
  date   : String
  reason : String
  deriving Repr

structure Status where
  claim    : String
  kind     : Kind
  written  : Written
  /-- the commit that fixed the statement before its test ran. -/
  frozen   : Option String := none
  versions : List Version := [⟨1, "2026-12-25", "first draft by Claude, for Thomas to correct"⟩]
  deriving Repr

/-- a claim that only reports a count holds whatever the results are. -/
theorem level_never_fails {α : Type} (results : List α) (counted : α → Bool) :
    ∃ k, results.countP counted = k := ⟨_, rfl⟩

/-- of `wins + losses` pairs that came out differently, more are wins than a fair coin would give:
    chance at most 2.5% on this side (the exact rule of Lewis2026). -/
def MoreThanChance (wins losses : Nat) : Prop := ExactLowerAbove (wins + losses) wins 1 2

instance (w l : Nat) : Decidable (MoreThanChance w l) := by unfold MoreThanChance; infer_instance

/-- 8 of 9 is enough, 7 of 8 is not, and no difference at all is not. -/
theorem chance_examples : MoreThanChance 8 1 ∧ ¬ MoreThanChance 7 1 ∧ ¬ MoreThanChance 0 0 := by
  decide +kernel

/-! ## Test 1. Record input -/

/-- one record compared with its source, field by field (true = the field matches). -/
structure Checked where
  record : String
  fields : List (String × Bool)
  deriving Repr, DecidableEq

/-- a record is wrong when any field differs from the source. -/
def Checked.wrong (c : Checked) : Bool := c.fields.any (fun f => !f.2)

/-- 1a, sample: 100 draws from the table's records, every named field checked. The draws are made with
    replacement, because that is what `exact_confidence` is about. -/
def Fits1a (table fieldNames : List String) (d : List Checked) : Prop :=
  d.length = 100 ∧ ∀ c ∈ d, c.record ∈ table ∧ c.fields.map (·.1) = fieldNames

/-- 1a, LEVEL: k of the checked records are wrong. -/
def Level1a (d : List Checked) (k : Nat) : Prop := d.countP (·.wrong) = k

/-- what the sample says of the whole table: at most num/den of its records are wrong (95% interval). -/
def ErrorAtMost (n wrong num den : Nat) : Prop := ExactLowerAbove n (n - wrong) (den - num) den

instance (n w a b : Nat) : Decidable (ErrorAtMost n w a b) := by unfold ErrorAtMost; infer_instance

/-- with 0 wrong of 100 the table's error rate is at most 3.63%; 3.62% would be too low. -/
theorem none_wrong_of_100 : ErrorAtMost 100 0 363 10000 ∧ ¬ ErrorAtMost 100 0 362 10000 := by
  decide +kernel

/-- 1b, one frozen claim of Fig. 1 and the two judges' verdicts. It is about verdicts, not about truth. -/
structure Verdict where
  claim    : String
  gate     : Bool
  headline : Bool
  deriving Repr, DecidableEq

/-- 1b, LEVEL, written after the result: k claims passed both judges. -/
def Level1b (d : List Verdict) (k : Nat) : Prop := d.countP (fun v => v.gate && v.headline) = k

/-- 1c to 1e, one item with a known answer, and what was entered. -/
structure Item where
  id      : String
  truth   : String
  entered : String
  deriving Repr, DecidableEq

/-- 1c (images, written after the result), 1d (sound, 50 items), 1e (a person, 100 items), LEVEL:
    k items were entered wrongly. -/
def LevelItems (d : List Item) (k : Nat) : Prop := d.countP (fun i => i.entered != i.truth) = k

/-- one accepted answer and the records its proof rests on, as its certificate lists them. -/
structure Decision where
  id      : String
  records : List Checked
  deriving Repr, DecidableEq

/-- 1f, LEVEL (new): k accepted answers rest on at least one wrong record. -/
def Level1f (d : List Decision) (k : Nat) : Prop := d.countP (fun x => x.records.any (·.wrong)) = k

/-- 1f, CAN FAIL (new): some accepted answer rests on records, all of them right. -/
def SomeAnswerOnRightRecords (d : List Decision) : Prop :=
  ∃ x ∈ d, x.records ≠ [] ∧ x.records.any (·.wrong) = false

instance (d : List Decision) : Decidable (SomeAnswerOnRightRecords d) := by
  unfold SomeAnswerOnRightRecords; infer_instance

theorem right_records_can_hold :
    SomeAnswerOnRightRecords [⟨"a", [⟨"r1", [("harm", true)]⟩]⟩] := by decide +kernel
theorem right_records_can_fail :
    ¬ SomeAnswerOnRightRecords [⟨"a", [⟨"r1", [("harm", false)]⟩]⟩] := by decide +kernel

/-- WHY 1f IS NEEDED. 1a cannot stand in for it: here 1 record in 100 is wrong, and every one of the
    30 answers rests on that record. -/
theorem table_rate_says_little_about_answers :
    let bad : Checked := ⟨"r0", [("harm", false)]⟩
    let table : List Checked := bad :: (List.range 99).map (fun i => ⟨s!"r{i + 1}", [("harm", true)]⟩)
    let answers : List Decision := (List.range 30).map (fun i => ⟨s!"a{i}", [bad]⟩)
    Level1a table 1 ∧ table.length = 100 ∧ Level1f answers 30 ∧ answers.length = 30 := by
  simp only [Level1a, Level1f]; decide +kernel

/-! ## Test 2. Specification -/

inductive Origin where
  | adversary | good
  deriving Repr, DecidableEq

/-- an answer: whether the Lean requirement accepts it, and whether a person who saw only the English
    request, and not the answer's origin, says it meets the request. -/
structure Judged where
  answer  : String
  origin  : Origin
  accepts : Bool
  meets   : Bool
  deriving Repr, DecidableEq

structure Request where
  id      : String
  author  : String
  /-- who judged the answers. -/
  judge   : String
  /-- a requirement of ours with a known loophole, there only to check the adversary. -/
  planted : Bool
  /-- it could be stated in Lean and a person certified it. -/
  stated  : Bool
  minutes : Nat
  answers : List Judged
  deriving Repr, DecidableEq

/-- the adversary broke the question without breaking the challenge. -/
def Request.broken (r : Request) : Bool :=
  r.answers.any (fun a => a.origin == .adversary && a.accepts && !a.meets)

/-- a good answer was refused. -/
def Request.refuses (r : Request) : Bool :=
  r.answers.any (fun a => a.origin == .good && a.meets && !a.accepts)

/-- the requirement accepts at least one good answer, so it is not empty. -/
def Request.open_ (r : Request) : Bool :=
  r.answers.any (fun a => a.origin == .good && a.meets && a.accepts)

/-- 2, sample: 15 requests by outsiders, each judged by its own author. -/
def Fits2 (organisers : List String) (d : List Request) : Prop :=
  (d.filter (fun r => !r.planted)).length = 15 ∧
  ∀ r ∈ d, r.planted = false → r.author ∉ organisers ∧ r.judge = r.author

/-- 2, LEVELS: requests not stated, broken, refusing a good answer; and planted loopholes found. -/
def Levels2 (d : List Request) (unstated broke refused found : Nat) : Prop :=
  d.countP (fun r => !r.planted && !r.stated) = unstated ∧
  d.countP (fun r => !r.planted && r.stated && r.broken) = broke ∧
  d.countP (fun r => !r.planted && r.stated && r.refuses) = refused ∧
  d.countP (fun r => r.planted && r.broken) = found

/-- 2, CAN FAIL: some outside request has a certified requirement that accepts a good answer, refuses
    none, and was not broken, by an adversary that did find a planted loophole. -/
def SomeRequirementHolds (d : List Request) : Prop :=
  (∃ r ∈ d, r.planted = true ∧ r.broken = true) ∧
  ∃ r ∈ d, r.planted = false ∧ r.stated = true ∧ r.open_ = true ∧ r.refuses = false ∧ r.broken = false

instance (d : List Request) : Decidable (SomeRequirementHolds d) := by
  unfold SomeRequirementHolds; infer_instance

private def goodAnswer : Judged := ⟨"x", .good, true, true⟩
private def loophole : Judged := ⟨"y", .adversary, true, false⟩

theorem requirement_can_hold : SomeRequirementHolds
    [⟨"p", "us", "us", true, true, 5, [loophole]⟩, ⟨"q", "ann", "ann", false, true, 5, [goodAnswer]⟩] := by
  decide +kernel
/-- it fails when the request is broken, and also when the adversary missed the planted loophole. -/
theorem requirement_can_fail :
    ¬ SomeRequirementHolds [⟨"p", "us", "us", true, true, 5, [loophole]⟩,
      ⟨"q", "ann", "ann", false, true, 5, [goodAnswer, loophole]⟩] ∧
    ¬ SomeRequirementHolds [⟨"p", "us", "us", true, true, 5, []⟩,
      ⟨"q", "ann", "ann", false, true, 5, [goodAnswer]⟩] := by
  decide +kernel

/-! ## Test 3. Reasoning -/

/-- one attempt at a challenge. `accepted`: the kernel accepted a proof written by the model. -/
structure Attempt where
  accepted : Bool
  /-- earlier entries the accepted proof uses, as its certificate lists them. -/
  used     : List String
  tries    : Nat
  cents    : Nat
  deriving Repr, DecidableEq

/-- one challenge, tried with the earlier entries and without them. -/
structure Pair where
  id      : String
  withE   : Attempt
  without : Attempt
  deriving Repr, DecidableEq

/-- 3, sample: 30 different challenges, at most 3 tries and $2.50 an attempt, and earlier entries
    written by someone other than the solver. -/
def Fits3 (solver : String) (entries : List (String × String)) (d : List Pair) : Prop :=
  d.length = 30 ∧ (d.map (·.id)).Nodup ∧ (∀ e ∈ entries, e.2 ≠ solver) ∧
  ∀ p ∈ d, p.without.used = [] ∧ (∀ u ∈ p.withE.used, u ∈ entries.map (·.1)) ∧
    p.withE.tries ≤ 3 ∧ p.without.tries ≤ 3 ∧ p.withE.cents ≤ 250 ∧ p.without.cents ≤ 250

/-- 3, LEVELS: challenges solved with entries, and without. -/
def Levels3 (d : List Pair) (withK withoutK : Nat) : Prop :=
  d.countP (·.withE.accepted) = withK ∧ d.countP (·.without.accepted) = withoutK

/-- 3, CAN FAIL: the AI found and proved at least one answer by itself, without earlier entries. -/
def AISolves (d : List Pair) : Prop := ∃ p ∈ d, p.without.accepted = true

instance (d : List Pair) : Decidable (AISolves d) := by unfold AISolves; infer_instance

/-- solved only with entries, and the proof really uses one. -/
def Pair.gained (p : Pair) : Bool := p.withE.accepted && !p.withE.used.isEmpty && !p.without.accepted
def Pair.lost (p : Pair) : Bool := p.without.accepted && !p.withE.accepted

/-- 3, CAN FAIL, main comparison: earlier entries help the AI solve more challenges. -/
def EntriesHelp (d : List Pair) : Prop := MoreThanChance (d.countP (·.gained)) (d.countP (·.lost))

instance (d : List Pair) : Decidable (EntriesHelp d) := by unfold EntriesHelp; infer_instance

/-- 3, CAN FAIL, second comparison: of the challenges solved both ways, entries make them cheaper. -/
def EntriesCheaper (d : List Pair) : Prop :=
  let both := d.filter (fun p => p.withE.accepted && p.without.accepted)
  MoreThanChance (both.countP (fun p => decide (p.withE.cents < p.without.cents)))
    (both.countP (fun p => decide (p.without.cents < p.withE.cents)))

instance (d : List Pair) : Decidable (EntriesCheaper d) := by unfold EntriesCheaper; infer_instance

private def yes (used : List String) (c : Nat) : Attempt := ⟨true, used, 1, c⟩
private def no : Attempt := ⟨false, [], 3, 250⟩
private def pairs (n : Nat) (a b : Attempt) : List Pair := (List.range n).map (fun i => ⟨s!"c{i}", a, b⟩)

theorem solves_can_hold : AISolves (pairs 1 no (yes [] 90)) := by decide +kernel
theorem solves_can_fail : ¬ AISolves (pairs 30 no no) := by decide +kernel
theorem help_can_hold : EntriesHelp (pairs 8 (yes ["e1"] 90) no) := by decide +kernel
/-- extra answers that never use an entry do not count as help. -/
theorem help_can_fail : ¬ EntriesHelp (pairs 8 (yes [] 90) no) := by decide +kernel
/-- IF THE CHALLENGES ARE TOO EASY the main comparison cannot succeed: all 30 solved both ways, and the
    entries make every one cheaper, yet `EntriesHelp` fails. Only the cost comparison sees it. -/
theorem easy_challenges_hide_help :
    let d := pairs 30 (yes ["e1"] 50) (yes [] 100)
    ¬ EntriesHelp d ∧ EntriesCheaper d := by decide +kernel
theorem cheaper_can_fail : ¬ EntriesCheaper (pairs 30 (yes ["e1"] 100) (yes [] 100)) := by decide +kernel

/-- OPTIONAL, NOT IN THE PLAN: the same challenges under the same approach, by two models. -/
structure Models where
  id       : String
  weaker   : Attempt
  stronger : Attempt
  deriving Repr, DecidableEq

/-- optional, CAN FAIL: the stronger model solves more. -/
def StrongerSolvesMore (d : List Models) : Prop :=
  MoreThanChance (d.countP (fun m => m.stronger.accepted && !m.weaker.accepted))
    (d.countP (fun m => m.weaker.accepted && !m.stronger.accepted))

instance (d : List Models) : Decidable (StrongerSolvesMore d) := by
  unfold StrongerSolvesMore; infer_instance

theorem stronger_can_hold :
    StrongerSolvesMore ((List.range 8).map (fun i => ⟨s!"c{i}", no, yes [] 90⟩)) := by decide +kernel
theorem stronger_can_fail :
    ¬ StrongerSolvesMore ((List.range 8).map (fun i => ⟨s!"c{i}", yes [] 90, yes [] 90⟩)) := by
  decide +kernel

/-! ## Test 4. Integration -/

/-- one run of the loop. `α` is the type of a record. -/
structure Run (α : Type) where
  requester  : String
  certifiedAt : Nat
  startedAt  : Nat
  /-- the certified requirement: which answer these records support. -/
  req        : List α → String → Bool
  /-- the new data the challenge accepts. -/
  rule       : α → Bool
  options    : List String
  atStart    : List α
  /-- everything the source had posted by the challenge's closing date. -/
  posted     : List α
  fetched    : List α
  answer     : String
  entriesBefore : List String
  used       : List String
  released   : Option String
  /-- the result held back until the answer was released. -/
  later      : List α
  /-- what the system says of the answer once the later result is recorded. -/
  saidAfter  : Bool
  /-- every repair made by hand. -/
  handHelp   : List String

section
variable {α : Type} [DecidableEq α] (organisers : List String) (r : Run α)

/-- the eight handoffs, by name. -/
def handoffs : List (String × Bool) :=
  [ ("request from outside",        !organisers.contains r.requester),
    ("certified before reasoning",  decide (r.certifiedAt < r.startedAt)),
    ("first records not enough",    r.options.all (fun a => !r.req r.atStart a)),
    ("fetched all the rule allows", decide (r.fetched = r.posted.filter r.rule)),
    ("answer proved",               r.options.contains r.answer && r.req r.fetched r.answer),
    ("earlier entry reused",        r.used.any (fun u => r.entriesBefore.contains u)),
    ("released",                    decide (r.released = some r.answer)),
    ("later result taken in",       !r.later.isEmpty && r.later.all (fun x => !r.fetched.contains x) &&
                                    r.saidAfter == r.req (r.fetched ++ r.later) r.answer) ]

/-- 4, CAN FAIL: one run went through all eight handoffs with no repair by hand. -/
def LoopCompletes : Prop := (handoffs organisers r).all (·.2) = true ∧ r.handHelp = []

instance : Decidable (LoopCompletes organisers r) := by unfold LoopCompletes; infer_instance

/-- the later result really overturned the answer, so a correction was needed. Reported beside
    `LoopCompletes`: if the later result agrees, the run shows no correction. -/
def CorrectionExercised : Prop := r.req (r.fetched ++ r.later) r.answer = false

instance : Decidable (CorrectionExercised r) := by unfold CorrectionExercised; infer_instance
end

/-- made-up run shaped like the orforglipron example. A record is the extra serious harm, in tenths of a
    point; the requirement asks for two trials, none above 2 points. -/
private def exampleRun (later : List Nat) (after : Bool) (help : List String) : Run Nat :=
  { requester := "ann", certifiedAt := 1, startedAt := 2,
    req := fun l _ => decide (2 ≤ l.length) && l.all (fun x => decide (x ≤ 20)), rule := fun _ => true,
    options := ["12 mg"], atStart := [15], posted := [15, 5], fetched := [15, 5], answer := "12 mg",
    entriesBefore := ["trial 1 passes"], used := ["trial 1 passes"], released := some "12 mg",
    later := later, saidAfter := after, handHelp := help }

theorem loop_can_hold : LoopCompletes ["us"] (exampleRun [25] false []) ∧
    CorrectionExercised (exampleRun [25] false []) := by decide +kernel
/-- it fails if the system keeps its answer against the later result, or if someone helped by hand. -/
theorem loop_can_fail : ¬ LoopCompletes ["us"] (exampleRun [25] true []) ∧
    ¬ LoopCompletes ["us"] (exampleRun [25] false ["fixed an id"]) := by decide +kernel
/-- A RUN CAN PASS WITHOUT ANY CORRECTION, when the later result agrees with the answer. -/
theorem loop_without_correction : LoopCompletes ["us"] (exampleRun [10] true []) ∧
    ¬ CorrectionExercised (exampleRun [10] true []) := by decide +kernel

/-- correction (T-DM1 example, done), LEVEL, written after the result: of the answers that rested on the
    retracted record, how many hold again and how many are refuted. -/
def LevelCorrection (holdsAgain : List Bool) (again refuted : Nat) : Prop :=
  holdsAgain.countP (fun b => b) = again ∧ holdsAgain.countP (fun b => !b) = refuted

/-- the two counts always add up, by logic, so nothing here needs a test. -/
theorem correction_settles (l : List Bool) :
    l.countP (fun b => b) + l.countP (fun b => !b) = l.length := by
  induction l with
  | nil => rfl
  | cons b l ih => cases b <;> simp at * <;> omega

/-! ## How the claims join: trust -/

/-- a task from the wish behind it to what was done. -/
structure Loop (Task Action : Type) where
  /-- the requirement holds on the records. -/
  onRecords : Task → Action → Prop
  /-- it holds on what the sources say. -/
  onSources : Task → Action → Prop
  /-- it holds in the world. -/
  inWorld   : Task → Action → Prop
  /-- the request, as its author means it, is met. -/
  asRequested : Task → Action → Prop
  /-- what people really want is met. -/
  wanted    : Task → Action → Prop
  proposed  : Task → Action
  proof     : (t : Task) → Option (PLift (onRecords t (proposed t)))
  done      : Task → Option Action

namespace Loop
variable {Task Action : Type} (L : Loop Task Action)

/-- what the gate releases. -/
def approved (t : Task) : Option Action :=
  (dispatch (L.onRecords t) (L.proposed t) (L.proof t)).map (·.action)

/-- ASSUMPTION "acts on": only the approved action is done. -/
def ActsOn (t : Task) : Prop := ∀ a, L.done t = some a → L.approved t = some a
/-- link of test 1: the records say what their sources say. -/
def RecordsMatch (t : Task) : Prop := ∀ a, L.onRecords t a → L.onSources t a
/-- ASSUMPTION "the world": the sources are right about the case at hand. -/
def SourcesRight (t : Task) : Prop := ∀ a, L.onSources t a → L.inWorld t a
/-- link of test 2: the certified requirement captures the request. -/
def SpecMatches (t : Task) : Prop := ∀ a, L.inWorld t a → L.asRequested t a
/-- ASSUMPTION "the question": the request asks for what people really want. -/
def QuestionRight (t : Task) : Prop := ∀ a, L.asRequested t a → L.wanted t a

/-- BY LOGIC, no test needed: whatever the gate approves meets the requirement on the records. -/
theorem approved_sound (t : Task) (a : Action) (h : L.approved t = some a) : L.onRecords t a := by
  unfold approved at h
  cases hd : dispatch (L.onRecords t) (L.proposed t) (L.proof t) with
  | none => simp [hd] at h
  | some ca =>
    simp only [hd, Option.map_some, Option.some.injEq] at h
    have h1 := (dispatch_faithful _ _ _ ca hd).1
    have h2 := dispatch_sound _ _ _ ca hd
    rw [← h, h1]; exact h2

/-- BY LOGIC: if the five links hold for a task, what was done is what people want. -/
theorem trust (t : Task) (h1 : L.ActsOn t) (h2 : L.RecordsMatch t) (h3 : L.SourcesRight t)
    (h4 : L.SpecMatches t) (h5 : L.QuestionRight t) (a : Action) (h : L.done t = some a) :
    L.wanted t a :=
  h5 a (h4 a (h3 a (h2 a (L.approved_sound t a (h1 a h)))))

/-- something was done that people do not want. -/
def Bad (t : Task) : Prop := ∃ a, L.done t = some a ∧ ¬ L.wanted t a

/-- BY LOGIC: anything bad breaks a named link. Reasoning is not among them: a wrong proof is refused. -/
theorem bad_breaks_a_link (t : Task) (h : L.Bad t) :
    ¬ L.ActsOn t ∨ ¬ L.RecordsMatch t ∨ ¬ L.SourcesRight t ∨ ¬ L.SpecMatches t ∨ ¬ L.QuestionRight t := by
  obtain ⟨a, hd, hw⟩ := h
  apply Classical.byContradiction
  intro hn
  simp only [not_or, Classical.not_not] at hn
  exact hw (L.trust t hn.1 hn.2.1 hn.2.2.1 hn.2.2.2.1 hn.2.2.2.2 a hd)

theorem count_or (l : List Task) (P Q : Task → Prop) :
    count l (fun t => P t ∨ Q t) ≤ count l P + count l Q := by
  classical
  unfold count
  induction l with
  | nil => simp
  | cons x l ih =>
    simp only [List.countP_cons, decide_eq_true_eq] at *
    by_cases hp : P x <;> by_cases hq : Q x <;>
      simp only [hp, hq, or_self, or_true, or_false, ite_true, ite_false] <;> omega

/-- BY LOGIC: failures are at most the sum of the broken links, counted ON THE SAME TASKS `l`.
    Rates from different tasks cannot be put into this sum. -/
theorem bad_count_le (l : List Task) :
    count l L.Bad ≤ count l (fun t => ¬ L.ActsOn t) + (count l (fun t => ¬ L.RecordsMatch t) +
      (count l (fun t => ¬ L.SourcesRight t) + (count l (fun t => ¬ L.SpecMatches t) +
        count l (fun t => ¬ L.QuestionRight t)))) := by
  refine Nat.le_trans (count_mono l _ _ L.bad_breaks_a_link) ?_
  refine Nat.le_trans (count_or l _ _) (Nat.add_le_add_left ?_ _)
  refine Nat.le_trans (count_or l _ _) (Nat.add_le_add_left ?_ _)
  refine Nat.le_trans (count_or l _ _) (Nat.add_le_add_left ?_ _)
  exact count_or l _ _
end Loop

/-! ## The main claim -/

/-- all the results the main claim is about. -/
structure Evidence (α : Type) where
  organisers : List String
  decisions  : List Decision
  requests   : List Request
  pairs      : List Pair
  run        : Run α

/-- the tests speak about the same tasks: the answers checked in 1f are the ones accepted in test 3, and
    every outside request certified in test 2 is one of test 3's challenges. Without this, the counts
    cannot be put together by `Loop.bad_count_le`. -/
def SameTasks {α : Type} (E : Evidence α) : Prop :=
  E.decisions.map (·.id) = (E.pairs.filter (·.withE.accepted)).map (·.id) ∧
  ∀ r ∈ E.requests, r.planted = false → r.stated = true → r.id ∈ E.pairs.map (·.id)

/-- MAIN CLAIM, the part Lean can state (a proposal: the paper's sentence is Thomas's to write).
    With one simple approach at each step: answers can rest on right records, a certified requirement can
    stand against an adversary, an AI can solve challenges alone, earlier entries help it, and one
    request went round the whole loop. It fails if any one of these fails. -/
def MainClaim {α : Type} [DecidableEq α] (E : Evidence α) : Prop :=
  SomeAnswerOnRightRecords E.decisions ∧ SomeRequirementHolds E.requests ∧ AISolves E.pairs ∧
  EntriesHelp E.pairs ∧ LoopCompletes E.organisers E.run

instance {α : Type} [DecidableEq α] (E : Evidence α) : Decidable (MainClaim E) := by
  unfold MainClaim; infer_instance

/-- how the challenges join: together they are the main claim, and nothing else is hidden in it. -/
theorem main_from_challenges {α : Type} [DecidableEq α] (E : Evidence α)
    (c1 : SomeAnswerOnRightRecords E.decisions) (c2 : SomeRequirementHolds E.requests)
    (c3 : AISolves E.pairs) (c3' : EntriesHelp E.pairs) (c4 : LoopCompletes E.organisers E.run) :
    MainClaim E := ⟨c1, c2, c3, c3', c4⟩

private def goodEvidence (n : Nat) : Evidence Nat :=
  { organisers := ["us"], decisions := [⟨"a", [⟨"r1", [("harm", true)]⟩]⟩],
    requests := [⟨"p", "us", "us", true, true, 5, [loophole]⟩, ⟨"q", "ann", "ann", false, true, 5, [goodAnswer]⟩],
    pairs := pairs n (yes ["e1"] 90) no ++ [⟨"d", yes [] 90, yes [] 90⟩], run := exampleRun [25] false [] }

theorem main_can_hold : MainClaim (goodEvidence 8) := by decide +kernel
/-- everything works, but entries help on only 5 challenges: not more than chance, so the claim fails. -/
theorem main_can_fail : ¬ MainClaim (goodEvidence 5) := by decide +kernel

/-! ## What Lean does not state -/

/-- arguments the paper makes in words. -/
def argued : List String :=
  [ "People should be hopeful that better techniques would raise these levels without much difficulty.",
    "A level is already reasonable for such a simple approach.",
    "All the parts are needed together. The planned tests remove only one part, the shared library.",
    "What works for clinical trials would work in other fields.",
    "Many people and AIs would build on each other. The tests have a few authors." ]

/-- facts about how a test was run that a record can only report. -/
def reportedNotProved : List String :=
  [ "the sample was drawn at random", "the judge was blind", "the approach was fixed before the test",
    "the later result was held back, and the model did not already know it" ]

def statuses : List Status :=
  [ ⟨"1a table records", .level, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"1b text, Fig. 1(a)", .level, .afterResult, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"1b text, Fig. 1(b)", .level, .afterResult, none,
      [⟨1, "2026-12-25", "first draft; the run is done and its results are sealed, not read for this draft"⟩]⟩,
    ⟨"1c images", .level, .afterResult, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"1d sound", .level, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"1e person", .level, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"1f records behind accepted answers", .canFail, .beforeTest, none,
      [⟨1, "2026-12-25", "added because 1a does not support a claim about answers"⟩]⟩,
    ⟨"2 specification", .canFail, .beforeTest, none, [⟨1, "2026-12-25", "first draft; authors judge"⟩]⟩,
    ⟨"3 AI solves alone", .canFail, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"3 entries help", .canFail, .beforeTest, none, [⟨1, "2026-12-25", "first draft; entries by others"⟩]⟩,
    ⟨"3 entries make it cheaper", .canFail, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"4 the loop completes", .canFail, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"correction, T-DM1", .level, .afterResult, none, [⟨1, "2026-12-25", "first draft"⟩]⟩,
    ⟨"main claim", .canFail, .beforeTest, none, [⟨1, "2026-12-25", "first draft"⟩]⟩ ]

end Organum.PaperClaims

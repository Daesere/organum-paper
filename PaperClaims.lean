import Lewis2026

/-!
# The paper's claims, written as Lean challenges (version 6, 2026-12-25)

The order is Thomas's (Dec 25):

    main claim  →  the loop of the chart  →  the tests  →  numbers  →  back up to the main claim  →  implications

The main claim has two parts. PART 1 is true by construction and proved here (`part1`). PART 2 says it can be done
in practice, with simple methods, as far as the tests support (`InPractice`); no result is in yet.

The main claim starts from a CERTIFIED challenge. Getting from a question to that challenge is a side claim.
`organum.toml` lists every claim: its role, the claim it supports, what each step down leaves out, why the step
back up holds where Lean does not prove it, its sample, and the implications. The tool keeps versions there too.

Each claim is a definition over results that may not exist yet. No expected value is filled in.
A challenge is answered when the real records are in: by a proof of the claim, or of its negation.

* **Level**: reports a count. Any result satisfies it, so it cannot fail (`level_never_fails`).
* **Can fail**: made-up results show that it can hold and that it can fail.

Nothing is frozen. A statement may be edited until its test runs, with a new version and a reason.
-/

namespace Organum.PaperClaims
open Lewis2026

/-! ## Counting -/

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

/-! ## 1. Part 1: true by construction, over the loop

In words, as the paper states it: starting from a certified challenge, people
and AI can reach answers about the world by building on recorded data of any kind and on each other's entries, and
can correct them when the world disagrees. -/

/-- what a reasoner hands in: an answer or action and, if it has one, a proof that it meets the requirement. -/
structure Submission {Action : Type} (req : Action → Prop) where
  action : Action
  proof  : Option (PLift (req action))

/-- what the gate lets out of it. -/
def Submission.released {Action : Type} {req : Action → Prop} (s : Submission req) : Option Action :=
  (dispatch req s.action s.proof).map (·.action)

/-- PROVED: whatever the gate lets out meets the requirement. -/
theorem released_sound {Action : Type} {req : Action → Prop} (s : Submission req) (a : Action)
    (h : s.released = some a) : req a := by
  unfold Submission.released at h
  cases hd : dispatch req s.action s.proof with
  | none => simp [hd] at h
  | some ca =>
    simp only [hd, Option.map_some, Option.some.injEq] at h
    have h1 := (dispatch_faithful _ _ _ ca hd).1
    have h2 := dispatch_sound _ _ _ ca hd
    rw [← h, h1]; exact h2

/-! ## A small example, for readers new to Lean

It illustrates the words of the paper and tests nothing. The two records hold figures that ClinicalTrials.gov posts. -/

/-- one group of patients in a trial, and how many of them had a serious adverse event. -/
structure SmallArm where
  trial     : String
  patients  : Nat
  withEvent : Nat
  deriving DecidableEq

/-- RECORD: 102 of the 403 patients given trastuzumab emtansine in NCT01419197 had a serious adverse event. -/
def smallBreast : Record SmallArm :=
  { value := ⟨"NCT01419197", 403, 102⟩,
    intake := { source := "sha256:3e51223ad0878aff35309ccc56b984f9e293ff01dd7917bcb05a5d64da1b3689",
                entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- RECORD: 149 of the 291 patients in the atezolizumab arm of NCT02657434 had one. -/
def smallLung : Record SmallArm :=
  { value := ⟨"NCT02657434", 291, 149⟩,
    intake := { source := "sha256:0e007730238e915cf230adc165d1c6f7e076312fdbeae0a67ee501ba0ea1d11b",
                entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2", submitter := "demonstration" } }

/-- CHALLENGE: a recorded group of at least 100 patients, fewer than 30 in 100 of whom had a serious adverse event. -/
def SmallChallenge (answer : Record SmallArm) : Prop :=
  100 ≤ answer.value.patients ∧ 100 * answer.value.withEvent < 30 * answer.value.patients

/-- ANSWER, PROVED: the breast cancer group meets it, since 10,200 is less than 12,090. -/
theorem small_answer : SmallChallenge smallBreast := by unfold SmallChallenge; decide

/-- the other group does not, since 14,900 is more than 8,730, so no proof of it can exist. -/
theorem small_answer_refused : ¬ SmallChallenge smallLung := by unfold SmallChallenge; decide

/-- the gate lets the first answer out together with its proof. -/
theorem small_answer_released :
    (Submission.mk (req := SmallChallenge) smallBreast (some ⟨small_answer⟩)).released = some smallBreast := rfl

/-- a task from the certified requirement to what was done, and the wish behind it. -/
structure Loop (Task Action : Type) where
  /-- the certified requirement holds on the records. -/
  onRecords : Task → Action → Prop
  /-- it holds on what the sources say. -/
  onSources : Task → Action → Prop
  /-- it holds in the world. -/
  inWorld   : Task → Action → Prop
  /-- side claim only: the request, as its author means it, is met. -/
  asRequested : Task → Action → Prop
  /-- side claim only: what people really want is met. -/
  wanted    : Task → Action → Prop
  proposed  : Task → Action
  proof     : (t : Task) → Option (PLift (onRecords t (proposed t)))
  done      : Task → Option Action

namespace Loop
variable {Task Action : Type} (L : Loop Task Action)

/-- what the gate releases. -/
def approved (t : Task) : Option Action :=
  (dispatch (L.onRecords t) (L.proposed t) (L.proof t)).map (·.action)

/-- what the whole main claim comes to on a set of tasks: something gets done, and everything done meets its certified
    requirement in the world. -/
def Main (tasks : List Task) : Prop :=
  (∃ t ∈ tasks, ∃ a, L.done t = some a) ∧ ∀ t ∈ tasks, ∀ a, L.done t = some a → L.inWorld t a

/-- ASSUMPTION "acts on": only the approved action is done. -/
def ActsOn (t : Task) : Prop := ∀ a, L.done t = some a → L.approved t = some a
/-- MEASURED by tests 1 and 3: the records behind the approved answer say what their sources say, so the
    requirement holds on the sources too. -/
def RecordsMatch (t : Task) : Prop := ∀ a, L.approved t = some a → L.onRecords t a → L.onSources t a
/-- ASSUMPTION "the world": the sources are right about the case at hand. -/
def SourcesRight (t : Task) : Prop := ∀ a, L.onSources t a → L.inWorld t a

/-- PROVED, no test needed: whatever the gate approves meets the requirement on the records. -/
theorem approved_sound (t : Task) (a : Action) (h : L.approved t = some a) : L.onRecords t a :=
  released_sound ⟨L.proposed t, L.proof t⟩ a h

/-- PART 1 OF THE MAIN CLAIM: in any loop, whatever passes the check meets its certified challenge on its records. -/
def ByConstruction : Prop :=
  ∀ (Task Action : Type) (L : Loop Task Action) (t : Task) (a : Action),
    L.approved t = some a → L.onRecords t a

/-- PROVED for every loop, so no test is needed. -/
theorem part1 : ByConstruction := fun _ _ L t a h => L.approved_sound t a h

/-- what part 1 does NOT say: that an answer will be found. This loop never approves anything. -/
theorem part1_promises_no_answer :
    ∃ L : Loop Unit Unit, ∀ t, L.approved t = none :=
  ⟨{ onRecords := fun _ _ => False, onSources := fun _ _ => False, inWorld := fun _ _ => False,
     asRequested := fun _ _ => False, wanted := fun _ _ => False, proposed := fun _ => (),
     proof := fun _ => none, done := fun _ => none }, fun _ => rfl⟩

/-- nor that the records are right: here an approved answer is false of its source. -/
theorem part1_trusts_the_records :
    ∃ L : Loop Unit Unit, L.approved () = some () ∧ ¬ L.onSources () () :=
  ⟨{ onRecords := fun _ _ => True, onSources := fun _ _ => False, inWorld := fun _ _ => False,
     asRequested := fun _ _ => False, wanted := fun _ _ => False, proposed := fun _ => (),
     proof := fun _ => some ⟨trivial⟩, done := fun _ => none }, rfl, id⟩

/-- PROVED: under the two assumptions, right records are enough. -/
theorem trust (t : Task) (h1 : L.ActsOn t) (h2 : L.RecordsMatch t) (h3 : L.SourcesRight t)
    (a : Action) (h : L.done t = some a) : L.inWorld t a :=
  have ha := h1 a h
  h3 a (h2 a ha (L.approved_sound t a ha))

/-- PROVED, the way back up on the tested tasks: something was done, the records behind it match, and the two
    assumptions hold, so the main claim holds for these tasks. Beyond them it is an argument. -/
theorem main_on_tested (tasks : List Task) (some_done : ∃ t ∈ tasks, ∃ a, L.done t = some a)
    (h1 : ∀ t ∈ tasks, L.ActsOn t) (h2 : ∀ t ∈ tasks, L.RecordsMatch t)
    (h3 : ∀ t ∈ tasks, L.SourcesRight t) : L.Main tasks :=
  ⟨some_done, fun t ht a h => L.trust t (h1 t ht) (h2 t ht) (h3 t ht) a h⟩

/-- one task: 1 is right in the world, and the action done is `a`. -/
private def toy (a : Nat) : Loop Unit Nat :=
  { onRecords := fun _ _ => True, onSources := fun _ _ => True, inWorld := fun _ x => x = 1,
    asRequested := fun _ _ => True, wanted := fun _ _ => True, proposed := fun _ => a,
    proof := fun _ => some ⟨trivial⟩, done := fun _ => some a }

theorem main_can_hold : (toy 1).Main [()] :=
  ⟨⟨(), by simp, 1, rfl⟩, fun _ _ a h => by simp only [toy, Option.some.injEq] at h ⊢; omega⟩
/-- a proof on the records does not save it when the world differs. -/
theorem main_can_fail : ¬ (toy 0).Main [()] :=
  fun h => absurd (h.2 () (by simp) 0 rfl) (by simp [toy])

/-- something was done that does not meet its certified requirement in the world. -/
def Bad (t : Task) : Prop := ∃ a, L.done t = some a ∧ ¬ L.inWorld t a

/-- PROVED: under the two assumptions, bad actions are at most the tasks whose records do not match,
    counted on the same tasks. An invalid proof is not in the count: the kernel refuses it. -/
theorem bad_count_le (l : List Task) (h1 : ∀ t, L.ActsOn t) (h3 : ∀ t, L.SourcesRight t) :
    count l L.Bad ≤ count l (fun t => ¬ L.RecordsMatch t) := by
  refine count_mono l _ _ (fun t hb h2 => ?_)
  obtain ⟨a, hd, hw⟩ := hb
  exact hw (L.trust t (h1 t) h2 (h3 t) a hd)

/-- SIDE CLAIM, measured by test 2: the certified requirement captures the request. -/
def SpecMatches (t : Task) : Prop := ∀ a, L.inWorld t a → L.asRequested t a
/-- SIDE CLAIM, ASSUMPTION "the question": the request asks for what people really want. -/
def QuestionRight (t : Task) : Prop := ∀ a, L.asRequested t a → L.wanted t a

/-- PROVED: the side claim carries the main claim from the certified requirement to what people want. -/
theorem side_claim_extends_main (tasks : List Task) (hm : L.Main tasks)
    (h4 : ∀ t ∈ tasks, L.SpecMatches t) (h5 : ∀ t ∈ tasks, L.QuestionRight t) :
    ∀ t ∈ tasks, ∀ a, L.done t = some a → L.wanted t a :=
  fun t ht a h => h5 t ht a (h4 t ht a (hm.2 t ht a h))
end Loop

/-- PART 1, FOR ANY KIND OF DATA: a value of any type can be a record with its origin, and one challenge can rest on
    records of different kinds. Whatever passes the check still meets the challenge on those records. -/
def AnyKind : Prop :=
  (∀ (α : Type) (value : α) (origin : Intake), ∃ r : Record α, r.value = value ∧ r.intake = origin) ∧
  ∀ (Action : Type) (records : List ((α : Type) × Record α)) (req : List ((α : Type) × Record α) → Action → Prop)
    (s : Submission (req records)) (a : Action), s.released = some a → req records a

/-- PROVED by design, so no test is needed. It says nothing about how well a kind of data can be read. -/
theorem any_kind : AnyKind :=
  ⟨fun _ value origin => ⟨⟨value, origin⟩, rfl, rfl⟩, fun _ _ _ s a h => released_sound s a h⟩

/-! ## 2. Part 2: what a simple method is

The limits were proposed by Claude and agreed by Thomas on 2026-12-25, both knowing the methods already used.
They are round numbers for a method one person could read in an hour and build in a few days, and
they were not moved after the check below. Fix them before the new tests run. -/

/-- the facts of one method, as it ran. -/
structure Method where
  name   : String
  /-- models it uses, scoring left out. -/
  models : List String
  /-- a model was trained or fine-tuned for it. -/
  trained : Bool
  /-- words of written instructions. -/
  words  : Nat
  /-- tries per item. -/
  tries  : Nat
  /-- a limit on model spending fixed in advance, in cents, per attempt or for the run; `none` = no limit. -/
  limit  : Option Nat
  /-- lines of our own code, scoring left out. -/
  code   : Nat
  /-- times it was revised after looking at its results. -/
  rounds : Nat
  deriving Repr, DecidableEq

/-- each condition by name, so a method that is not simple shows why. -/
def simpleChecks (m : Method) : List (String × Bool) :=
  [ ("at most one model",             decide (m.models.length ≤ 1)),
    ("no training",                   !m.trained),
    ("at most 1,000 words of instructions", decide (m.words ≤ 1000)),
    ("at most 3 tries",               decide (m.tries ≤ 3)),
    ("a spending limit, if it uses a model", m.models.isEmpty || m.limit.isSome),
    ("at most 500 lines of code",     decide (m.code ≤ 500)),
    ("at most 3 rounds of revision",  decide (m.rounds ≤ 3)) ]

/-- a method is simple when it meets every condition. -/
def Simple (m : Method) : Prop := (simpleChecks m).all (·.2) = true

instance (m : Method) : Decidable (Simple m) := by unfold Simple; infer_instance

/-- the conditions a method does not meet. -/
def notMet (m : Method) : List String := ((simpleChecks m).filter (fun c => !c.2)).map (·.1)

/-- Fig. 1(a) reader, from benchmarks/frozen.json and the reader's files at its lock: rules.md, full.md and
    lookup.md; read.py, llm.py, fetch.py and freeze.py; development runs 1 to 6. -/
def fig1Reader : Method :=
  { name := "Fig. 1(a) reader", models := ["claude-opus-5-5", "claude-sonnet-5-5"], trained := false, words := 1214,
    tries := 3, limit := none, code := 1243, rounds := 6 }

/-- the registry program: fetch_safety.py, tables.py, families.py, and ae_groups.py, the one correction made after its
    rows were compared with the source. -/
def registryProgram : Method :=
  { name := "registry program", models := [], trained := false, words := 0, tries := 1, limit := none,
    code := 473, rounds := 1 }

/-- the image test's two model readers: images.py, one question an image, $10 a model. -/
def imageModel (model : String) : Method :=
  { name := "image reader", models := [model], trained := false, words := 24, tries := 1, limit := some 1000,
    code := 396, rounds := 0 }

/-- the image test's linear classifier: train.py and images.py, trained on 55,000 training images. -/
def imageClassifier : Method :=
  { name := "linear classifier in Lean", models := [], trained := true, words := 0, tries := 1, limit := none,
    code := 434, rounds := 0 }

theorem registry_is_simple : Simple registryProgram := by decide +kernel
theorem image_models_are_simple :
    Simple (imageModel "claude-haiku-5-5") ∧ Simple (imageModel "claude-opus-5-5") := by decide +kernel
/-- THE FIG. 1 READER IS NOT SIMPLE by this definition: it misses five of the seven conditions. -/
theorem reader_is_not_simple : ¬ Simple fig1Reader ∧ notMet fig1Reader =
    ["at most one model", "at most 1,000 words of instructions", "a spending limit, if it uses a model",
     "at most 500 lines of code", "at most 3 rounds of revision"] := by decide +kernel
/-- the classifier misses one: it was trained. -/
theorem classifier_is_not_simple : ¬ Simple imageClassifier ∧ notMet imageClassifier = ["no training"] := by
  decide +kernel

/-! ### The tool -/

/-- facts about Organum and its tool that a record can hold. -/
structure ToolFacts where
  organum : String
  tool    : String
  /-- entries of the reasoning test and the full run. -/
  entries : Nat
  /-- of those, recorded and checked with the tool. -/
  withTool : Nat
  deriving Repr, DecidableEq

/-- CAN FAIL: every entry of the new tests was recorded and checked with the tool. -/
def ToolCarriesTests (t : ToolFacts) : Prop := 0 < t.entries ∧ t.withTool = t.entries

instance (t : ToolFacts) : Decidable (ToolCarriesTests t) := by unfold ToolCarriesTests; infer_instance

theorem tool_can_hold : ToolCarriesTests ⟨"v0.2.0", "0.0.1", 40, 40⟩ := by decide +kernel
theorem tool_can_fail : ¬ ToolCarriesTests ⟨"v0.2.0", "0.0.1", 40, 39⟩ := by decide +kernel

/-! ## 3. The tests

### Test 1. Record input -/

/-- one record compared with its source, field by field: it matches, it differs, or nobody could tell (`none`). -/
structure Checked where
  record : String
  fields : List (String × Option Bool)
  deriving Repr, DecidableEq

/-- a record is wrong when any field differs from the source. -/
def Checked.wrong (c : Checked) : Bool := c.fields.any (fun f => f.2 == some false)
/-- no field differs, but one could not be told. -/
def Checked.unclear (c : Checked) : Bool := !c.wrong && c.fields.any (fun f => f.2 == none)

/-- 1a, sample: every record that the reasoning test and the full run use, once each and in the table's order, with
    every named field checked. It is not a random sample, so it says nothing about the rest of the table. -/
def Fits1a (table fieldNames : List String) (d : List Checked) : Prop :=
  table.Nodup ∧ d.map (·.record) = table ∧ ∀ c ∈ d, c.fields.map (·.1) = fieldNames

instance (t f : List String) (d : List Checked) : Decidable (Fits1a t f d) := by unfold Fits1a; infer_instance

/-- 1a, LEVEL: of the checked records, `wrong` are wrong and `unclear` could not be told. -/
def Level1a (d : List Checked) (wrong unclear : Nat) : Prop :=
  d.countP (·.wrong) = wrong ∧ d.countP (·.unclear) = unclear

/-- for a sample drawn at random with replacement (1e): at most num/den of the whole is wrong (95% interval). -/
def ErrorAtMost (n wrong num den : Nat) : Prop := ExactLowerAbove n (n - wrong) (den - num) den

instance (n w a b : Nat) : Decidable (ErrorAtMost n w a b) := by unfold ErrorAtMost; infer_instance

/-- with 0 wrong of 100 the error rate is at most 3.63%; 3.62% would be too low. -/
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

/-- one item with a known answer, and what was entered; `none` = the reader said it could not tell. -/
structure Item where
  id      : String
  truth   : String
  entered : Option String
  deriving Repr, DecidableEq

/-- entered, and not what the item shows. -/
def Item.wrong (i : Item) : Bool := i.entered.any (· != i.truth)

/-- 1c (digits, written after the result), 1d (the kinds of data, below) and 1e (a person, 100 items), LEVEL:
    how many items were entered wrongly, and how many as unknown. -/
def LevelItems (d : List Item) (wrong unknown : Nat) : Prop :=
  d.countP (·.wrong) = wrong ∧ d.countP (fun i => i.entered == none) = unknown

/-! ### Test 3. Reasoning -/

/-- one attempt at a challenge. `accepted`: the kernel accepted a proof written by the model. -/
structure Attempt where
  accepted : Bool
  /-- earlier entries the accepted proof uses, read from the compiled proof and not from the model's words. -/
  used     : List String
  tries    : Nat
  cents    : Nat
  /-- the records of the chosen answer, compared with their sources, or all the challenge's records when the
      answer is that nothing qualifies. The certificate cannot say this: it lists the whole table. -/
  records  : List Checked := []
  /-- whether the proved answer still meets the challenge once every record says what its source says;
      `none` = it depends on a value nobody could read. -/
  stillHolds : Option Bool := none
  deriving Repr, DecidableEq

/-- RIGHT TO ITS SOURCES: proved, and it still holds on the records as their sources give them. -/
def Attempt.right (a : Attempt) : Bool := a.accepted && a.stillHolds == some true
/-- REFUTED: proved, but false once the wrong records are corrected. -/
def Attempt.refuted (a : Attempt) : Bool := a.accepted && a.stillHolds == some false
/-- UNSETTLED: proved, but it depends on a value nobody could read. -/
def Attempt.unsettled (a : Attempt) : Bool := a.accepted && a.stillHolds == none
/-- the strict count, reported beside it: right, and every record of the answer was checked and matches. -/
def Attempt.strict (a : Attempt) : Bool :=
  a.right && !a.records.isEmpty && !a.records.any (fun c => c.wrong || c.unclear)

/-- WHAT TIES AN OUTCOME TO LEAN. `onRecords` and `onChecked` are the challenge itself for this answer, on the
    records as entered and as their sources give them. Every scored attempt comes with a proof of this, so a script
    that writes "right" for a wrong answer cannot supply it. -/
def Attempt.Backed (a : Attempt) (onRecords onChecked : Prop) : Prop :=
  a.accepted = true → onRecords ∧ (a.stillHolds = some true → onChecked) ∧ (a.stillHolds = some false → ¬ onChecked)

/-- PROVED: a right answer that is backed does meet its challenge, on the records and on the sources. -/
theorem right_is_proved (a : Attempt) (onRecords onChecked : Prop) (h : a.Backed onRecords onChecked)
    (hr : a.right = true) : onRecords ∧ onChecked := by
  simp only [Attempt.right, Bool.and_eq_true, beq_iff_eq] at hr
  exact ⟨(h hr.1).1, (h hr.1).2.1 hr.2⟩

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
    p.withE.tries ≤ 3 ∧ p.without.tries ≤ 3 ∧ p.withE.cents ≤ 250 ∧ p.without.cents ≤ 250 ∧
    (p.withE.accepted = true → p.withE.records ≠ [])

/-- 3, LEVELS: challenges solved with entries, and without. -/
def Levels3 (d : List Pair) (withK withoutK : Nat) : Prop :=
  d.countP (·.withE.accepted) = withK ∧ d.countP (·.without.accepted) = withoutK

/-- 3, CAN FAIL: the AI found and proved at least one answer by itself, without earlier entries. -/
def AISolves (d : List Pair) : Prop := ∃ p ∈ d, p.without.accepted = true

instance (d : List Pair) : Decidable (AISolves d) := by unfold AISolves; infer_instance

/-- solved only with entries, and the proof really uses one. -/
def Pair.gained (p : Pair) : Bool := p.withE.accepted && !p.withE.used.isEmpty && !p.without.accepted
def Pair.lost (p : Pair) : Bool := p.without.accepted && !p.withE.accepted

/-- 3, SIDE CLAIM, CAN FAIL: earlier entries help the AI solve more challenges. It was part of the main claim until
    2026-12-25 and was taken out before any result, which makes the main claim easier to meet. -/
def EntriesHelp (d : List Pair) : Prop := MoreThanChance (d.countP (·.gained)) (d.countP (·.lost))

instance (d : List Pair) : Decidable (EntriesHelp d) := by unfold EntriesHelp; infer_instance

/-- 3, CAN FAIL, second comparison: of the challenges solved both ways, entries make them cheaper. -/
def EntriesCheaper (d : List Pair) : Prop :=
  let both := d.filter (fun p => p.withE.accepted && p.without.accepted)
  MoreThanChance (both.countP (fun p => decide (p.withE.cents < p.without.cents)))
    (both.countP (fun p => decide (p.without.cents < p.withE.cents)))

instance (d : List Pair) : Decidable (EntriesCheaper d) := by unfold EntriesCheaper; infer_instance

private def okRecord : Checked := ⟨"r1", [("harm", some true)]⟩
private def badRecord : Checked := ⟨"r0", [("harm", some false)]⟩
private def yes (used : List String) (c : Nat) (records := [okRecord]) (holds := some true) : Attempt :=
  ⟨true, used, 1, c, records, holds⟩
private def no : Attempt := ⟨false, [], 3, 250, [], none⟩
private def pairs (n : Nat) (a b : Attempt) : List Pair := (List.range n).map (fun i => ⟨s!"c{i}", a, b⟩)

/-- the outcomes differ from the strict count: an answer can be right although one of its records was wrong. -/
theorem outcomes_differ : (yes [] 90 [badRecord]).right ∧ ¬ (yes [] 90 [badRecord]).strict ∧
    (yes [] 90 [badRecord] (some false)).refuted ∧ (yes [] 90 [okRecord] none).unsettled ∧ ¬ no.right := by
  decide +kernel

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

/-! ### Test 1d. Kinds of data, through to an answer -/

/-- how one kind of data fared: the items entered, the method that entered them, and the challenges whose
    answers rest on those records. -/
structure KindResult where
  kind     : String
  items    : List Item
  method   : Method
  attempts : List Attempt
  deriving Repr, DecidableEq

/-- the kinds of data the main claim speaks for in practice. Trial tables have their own test, values typed by a
    person are a level only, and translating a paper's claim into Lean is another task. -/
def kindsNamed : List String := ["planet table", "paper text", "images", "sound"]

/-- 1d, sample: each named kind once, at least 100 items entered, and 4 challenges. -/
def FitsKinds (d : List KindResult) : Prop :=
  d.map (·.kind) = kindsNamed ∧ ∀ r ∈ d, 100 ≤ r.items.length ∧ r.attempts.length = 4

/-- 1d, CAN FAIL, part of the main claim: for every named kind, entered by a simple method, some challenge ended in a
    proved answer that is right to its source. The error counts are levels, reported beside it. -/
def EachKindAnswers (d : List KindResult) : Prop :=
  FitsKinds d ∧ ∀ r ∈ d, Simple r.method ∧ r.attempts.any (·.right) = true

instance (d : List KindResult) : Decidable (FitsKinds d) := by unfold FitsKinds; infer_instance
instance (d : List KindResult) : Decidable (EachKindAnswers d) := by unfold EachKindAnswers; infer_instance

private def madeUpMethod : Method := ⟨"made up", ["a model"], false, 400, 3, some 250, 200, 1⟩
/-- made up: every kind has one right answer of 4, except that sound's outcome is `sound`. -/
private def madeUpKinds (sound : Option Bool) (m := madeUpMethod) : List KindResult :=
  kindsNamed.map (fun k => ⟨k, List.replicate 100 ⟨"i", "3", some "3"⟩, m,
    [yes [] 90 [okRecord] (if k = "sound" then sound else some true), no, no, no]⟩)

theorem kinds_can_hold : EachKindAnswers (madeUpKinds (some true)) := by decide +kernel
/-- it fails when the only proved answer on sound is refuted by the source, or unsettled, when a kind is missing, and
    when a reader is not simple. -/
theorem kinds_can_fail : ¬ EachKindAnswers (madeUpKinds (some false)) ∧ ¬ EachKindAnswers (madeUpKinds none) ∧
    ¬ EachKindAnswers ((madeUpKinds (some true)).drop 1) ∧
    ¬ EachKindAnswers (madeUpKinds (some true) fig1Reader) := by decide +kernel

/-! ### Test 4. Integration -/

/-- one run of the loop. `α` is the type of a record. -/
structure Run (α : Type) where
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
variable {α : Type} [DecidableEq α] (r : Run α)

/-- the seven handoffs from the certified challenge on, by name. -/
def handoffs : List (String × Bool) :=
  [ ("certified before reasoning",  decide (r.certifiedAt < r.startedAt)),
    ("first records not enough",    r.options.all (fun a => !r.req r.atStart a)),
    ("fetched all the rule allows", decide (r.fetched = r.posted.filter r.rule)),
    ("answer proved",               r.options.contains r.answer && r.req r.fetched r.answer),
    ("earlier entry reused",        r.used.any (fun u => r.entriesBefore.contains u)),
    ("released",                    decide (r.released = some r.answer)),
    ("later result taken in",       !r.later.isEmpty && r.later.all (fun x => !r.fetched.contains x) &&
                                    r.saidAfter == r.req (r.fetched ++ r.later) r.answer) ]

/-- 4, CAN FAIL: one run went through all seven handoffs with no repair by hand. -/
def LoopCompletes : Prop := (handoffs r).all (·.2) = true ∧ r.handHelp = []

instance : Decidable (LoopCompletes r) := by unfold LoopCompletes; infer_instance

/-- the later result really overturned the answer, so a correction was needed. The planned case is drawn from those
    where this happens, so the run shows how a correction is handled and not how often one is needed. -/
def CorrectionExercised : Prop := r.req (r.fetched ++ r.later) r.answer = false

instance : Decidable (CorrectionExercised r) := by unfold CorrectionExercised; infer_instance
end

/-- made-up run shaped like the orforglipron example. A record is the extra serious harm, in tenths of a
    point; the requirement asks for two trials, none above 2 points. -/
private def exampleRun (later : List Nat) (after : Bool) (help : List String) : Run Nat :=
  { certifiedAt := 1, startedAt := 2,
    req := fun l _ => decide (2 ≤ l.length) && l.all (fun x => decide (x ≤ 20)), rule := fun _ => true,
    options := ["12 mg"], atStart := [15], posted := [15, 5], fetched := [15, 5], answer := "12 mg",
    entriesBefore := ["trial 1 passes"], used := ["trial 1 passes"], released := some "12 mg",
    later := later, saidAfter := after, handHelp := help }

theorem loop_can_hold : LoopCompletes (exampleRun [25] false []) ∧
    CorrectionExercised (exampleRun [25] false []) := by decide +kernel
/-- it fails if the system keeps its answer against the later result, or if someone helped by hand. -/
theorem loop_can_fail : ¬ LoopCompletes (exampleRun [25] true []) ∧
    ¬ LoopCompletes (exampleRun [25] false ["fixed an id"]) := by decide +kernel
/-- A RUN CAN PASS WITHOUT ANY CORRECTION, when the later result agrees with the answer. -/
theorem loop_without_correction : LoopCompletes (exampleRun [10] true []) ∧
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

/-! ## 4. Back up: the numbers, and the claim they decide -/

/-- all the results the main claim rests on. -/
structure Evidence (α : Type) where
  pairs : List Pair
  run   : Run α

/-- THE SINGLE NUMBER: of the challenges, how many ended in a proved answer whose records all match their
    sources. It is counted directly, on the same challenges, so no rates are multiplied or added. -/
def endToEnd (d : List Pair) : Nat := d.countP (·.withE.right)

/-- the strict count beside it: right, and no wrong or unclear record behind the answer. -/
def endToEndStrict (d : List Pair) : Nat := d.countP (·.withE.strict)

/-- PROVED: every challenge is counted once: right to the sources, refuted by them, unsettled, or not solved. -/
theorem numbers_add_up (d : List Pair) :
    endToEnd d + d.countP (·.withE.refuted) + d.countP (·.withE.unsettled) +
      d.countP (fun p => !p.withE.accepted) = d.length := by
  unfold endToEnd
  induction d with
  | nil => rfl
  | cons p d ih =>
    have key : (if p.withE.right = true then 1 else 0) + (if p.withE.refuted = true then 1 else 0) +
        (if p.withE.unsettled = true then 1 else 0) + (if (!p.withE.accepted) = true then 1 else 0) = 1 := by
      unfold Attempt.right Attempt.refuted Attempt.unsettled
      cases p.withE.accepted
      · simp
      · rcases p.withE.stillHolds with _ | b
        · simp
        · cases b <;> simp
    simp only [List.countP_cons, List.length_cons]
    omega

/-- PROVED: the strict count is never above the single number. -/
theorem strict_le (d : List Pair) : endToEndStrict d ≤ endToEnd d := by
  unfold endToEndStrict endToEnd
  apply List.countP_mono_left
  intro p _ h
  simp only [Attempt.strict, Bool.and_eq_true] at h
  exact h.1.1

/-- WHY THE TABLE'S ERROR RATE CANNOT STAND IN FOR IT: here 1 record in 100 is wrong, all 30 challenges are
    solved, and none is right to the sources, because that record decides every answer. -/
theorem table_rate_says_little_about_answers :
    let table : List Checked := badRecord :: (List.range 99).map (fun i => ⟨s!"r{i + 1}", [("harm", some true)]⟩)
    let d := pairs 30 (yes ["e1"] 90 [badRecord] (some false)) no
    Level1a table 1 0 ∧ table.length = 100 ∧ Levels3 d 30 0 ∧ endToEnd d = 0 := by
  simp only [Level1a, Levels3]; decide +kernel

/-- THE SERIES OF NUMBERS: records wrong of those checked; solved with entries; solved without; right to the
    sources; handoffs passed in the full run. Any result fills it in. -/
def series {α : Type} [DecidableEq α] (table : List Checked) (E : Evidence α) : List (String × Nat × Nat) :=
  [ ("records wrong", table.countP (·.wrong), table.length),
    ("solved with entries", E.pairs.countP (·.withE.accepted), E.pairs.length),
    ("solved without", E.pairs.countP (·.without.accepted), E.pairs.length),
    ("right to the sources", endToEnd E.pairs, E.pairs.length),
    ("right, and on right records only", endToEndStrict E.pairs, E.pairs.length),
    ("handoffs passed", (handoffs E.run).countP (·.2), (handoffs E.run).length) ]

/-- CAN FAIL: some challenge ended in an answer that is right to its sources. -/
def SomeAnswerRight (d : List Pair) : Prop := 0 < endToEnd d

instance (d : List Pair) : Decidable (SomeAnswerRight d) := by unfold SomeAnswerRight; infer_instance

theorem right_can_hold : SomeAnswerRight (pairs 1 (yes [] 90) no) := by decide +kernel
theorem right_can_fail : ¬ SomeAnswerRight (pairs 30 (yes [] 90 [badRecord] (some false)) no) := by decide +kernel

/-- CAN FAIL: what the reasoning test and the full run must show for the main claim to stand on the tested tasks. Some
    answer is right to its sources, the AI solves some challenge alone, and one run completes the loop, in which an
    earlier entry is reused. Whether entries HELP is a claim of its own (`EntriesHelp`). -/
def TestsSupportMain {α : Type} [DecidableEq α] (E : Evidence α) : Prop :=
  SomeAnswerRight E.pairs ∧ AISolves E.pairs ∧ LoopCompletes E.run

instance {α : Type} [DecidableEq α] (E : Evidence α) : Decidable (TestsSupportMain E) := by
  unfold TestsSupportMain; infer_instance

/-- the three claims together are exactly this one. -/
theorem support_from_parts {α : Type} [DecidableEq α] (E : Evidence α) (c1 : SomeAnswerRight E.pairs)
    (c2 : AISolves E.pairs) (c3 : LoopCompletes E.run) : TestsSupportMain E := ⟨c1, c2, c3⟩

/-- PROVED: a completed run reused an earlier entry, so the main claim still needs one. -/
theorem completed_run_reuses {α : Type} [DecidableEq α] (r : Run α) (h : LoopCompletes r) :
    ∃ u ∈ r.used, u ∈ r.entriesBefore := by
  have h1 := h.1
  simp only [handoffs, List.all_cons, Bool.and_eq_true] at h1
  simpa using h1.2.2.2.2.1

private def goodEvidence (a b : Attempt) (after := false) : Evidence Nat :=
  { pairs := pairs 30 a b, run := exampleRun [25] after [] }

theorem support_can_hold : TestsSupportMain (goodEvidence (yes ["e1"] 90) (yes [] 90)) := by decide +kernel
/-- it fails when the AI solves nothing alone, when every answer is refuted by its sources, and when the loop keeps an
    answer that the later result refutes. -/
theorem support_can_fail : ¬ TestsSupportMain (goodEvidence (yes ["e1"] 90) no) ∧
    ¬ TestsSupportMain (goodEvidence (yes [] 90 [badRecord] (some false)) (yes [] 90)) ∧
    ¬ TestsSupportMain (goodEvidence (yes [] 90) (yes [] 90) true) := by decide +kernel
/-- WHAT TAKING `EntriesHelp` OUT CHANGES: here entries do not help, and the main claim is still supported. -/
theorem support_without_help : TestsSupportMain (goodEvidence (yes [] 90) (yes [] 90)) ∧
    ¬ EntriesHelp (goodEvidence (yes [] 90) (yes [] 90)).pairs := by decide +kernel

/-- PART 2 OF THE MAIN CLAIM: it can be done in practice. The tests support it, every named kind of data led to
    a right answer, every method they used is simple, and the tool carried their entries. -/
def InPractice {α : Type} [DecidableEq α] (E : Evidence α) (kinds : List KindResult) (methods : List Method)
    (t : ToolFacts) : Prop :=
  TestsSupportMain E ∧ EachKindAnswers kinds ∧ (methods ≠ [] ∧ ∀ m ∈ methods, Simple m) ∧ ToolCarriesTests t

instance {α : Type} [DecidableEq α] (E : Evidence α) (ks : List KindResult) (ms : List Method) (t : ToolFacts) :
    Decidable (InPractice E ks ms t) := by unfold InPractice; infer_instance

/-- what it cost: cents spent on all attempts with entries, solved or not, and the challenges solved. -/
def spentAndSolved (d : List Pair) : Nat × Nat :=
  ((d.map (·.withE.cents)).sum, d.countP (·.withE.accepted))

theorem practice_can_hold :
    InPractice (goodEvidence (yes ["e1"] 90) (yes [] 90)) (madeUpKinds (some true)) [madeUpMethod] ⟨"v0.2.0", "0.0.1", 40, 40⟩ := by
  decide +kernel
/-- good results do not support part 2 if they were reached with a method that is not simple, if entries were made
    without the tool, or if one kind of data never led to a right answer. -/
theorem practice_can_fail :
    ¬ InPractice (goodEvidence (yes ["e1"] 90) (yes [] 90)) (madeUpKinds (some true)) [fig1Reader] ⟨"v0.2.0", "0.0.1", 40, 40⟩ ∧
    ¬ InPractice (goodEvidence (yes ["e1"] 90) (yes [] 90)) (madeUpKinds (some true)) [madeUpMethod] ⟨"v0.2.0", "0.0.1", 40, 0⟩ ∧
    ¬ InPractice (goodEvidence (yes ["e1"] 90) (yes [] 90)) (madeUpKinds (some false)) [madeUpMethod] ⟨"v0.2.0", "0.0.1", 40, 40⟩ := by decide +kernel

/-! ### Anyone can be the reasoner -/

/-- a reasoner: any way at all of handing something in for each task. -/
def Reasoner {Task Action : Type} (req : Task → Action → Prop) : Type := (t : Task) → Submission (req t)

/-- an organisation: any members, who may be organisations too, and any rule for whose work is handed in. -/
def organisation {Task Action Member : Type} {req : Task → Action → Prop} (members : Member → Reasoner req)
    (chosen : Task → Member) : Reasoner req := fun t => members (chosen t) t

/-- PART 1, FOR ORGANISATIONS: what an organisation gets through the gate meets the requirement, whoever its members are. -/
def OrganisationInside : Prop :=
  ∀ (Task Action Member : Type) (req : Task → Action → Prop) (members : Member → Reasoner req)
    (chosen : Task → Member) (t : Task) (a : Action),
    (organisation members chosen t).released = some a → req t a

/-- PROVED: the reasoner does not appear in the proof. It says nothing about what members do elsewhere. -/
theorem organisation_inside : OrganisationInside :=
  fun _ _ _ _ members chosen t a h => released_sound (organisation members chosen t) a h

/-- THE MAIN CLAIM, both parts. In words (Thomas, Dec 25): "Starting from a certified challenge, people, AI and whole
    organisations can build answers and check them against recorded data, build on each other's entries, and trace what
    changes when a record is corrected." Part 1: every accepted answer meets its challenge on the records, whoever
    produced it. Part 2: how far simple methods make this practical, on several kinds of data. That any kind of data
    can enter (`AnyKind`) is proved beside it and no longer part of it. Whether it makes shared work faster, more
    reliable and better aligned is an open question, and no claim here. -/
def MainClaim {α : Type} [DecidableEq α] (E : Evidence α) (kinds : List KindResult) (methods : List Method)
    (t : ToolFacts) : Prop :=
  (Loop.ByConstruction ∧ OrganisationInside) ∧ InPractice E kinds methods t

/-- part 1 is already proved, so the main claim now rests on part 2 alone. -/
theorem main_from_practice {α : Type} [DecidableEq α] (E : Evidence α) (ks : List KindResult) (ms : List Method)
    (t : ToolFacts) (h : InPractice E ks ms t) : MainClaim E ks ms t := ⟨⟨Loop.part1, organisation_inside⟩, h⟩

/-! ## 5. Side claim: from a question to a certified challenge (test 2) -/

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

/-- the condition for one number that also covers the side claim: every outside request certified in test 2 is
    one of test 3's challenges, with the same id. -/
def SameTasks (requests : List Request) (d : List Pair) : Prop :=
  ∀ r ∈ requests, r.planted = false → r.stated = true → r.id ∈ d.map (·.id)

/-- PROVED: on the same challenges, the answers that are right to the sources and whose requirement was not broken
    are at least the single number less the broken requirements. -/
theorem side_claim_costs_at_most (d : List Pair) (broken : Pair → Bool) :
    endToEnd d ≤ d.countP (fun p => p.withE.right && !broken p) + d.countP broken := by
  unfold endToEnd
  induction d with
  | nil => simp
  | cons p d ih =>
    simp only [List.countP_cons]
    cases p.withE.right <;> cases broken p <;> simp <;> omega

/-! ## 6. What follows from part 1

Three claims that branch out from the main one. The first two and the first half of the third are proved, so they need
no test. They promise that the certified requirement is met on the records, and never that it asks for the
right thing. -/

/-! ### An AI that can only do what is proved -/

/-- an agent at work. A state is everything that happened so far, so the requirement can speak of the past.
    An action is anything with an effect: a tool call, a message, a payment. -/
structure Agent (State Action : Type) where
  /-- the certified requirement on the next action. -/
  req     : State → Action → Prop
  /-- what the AI hands in; any function at all. -/
  submits : (s : State) → Submission (req s)
  /-- everything that is really carried out, by whatever way. -/
  carried : State → List Action
  /-- what the world and the records look like afterwards. -/
  next    : State → State

namespace Agent
variable {State Action : Type} (A : Agent State Action)

/-- THE CONDITION, a fact about how the system is built: nothing is carried out unless the gate let it out. -/
def OnlyThroughGate : Prop := ∀ s, ∀ a ∈ A.carried s, (A.submits s).released = some a

/-- the state after n steps. -/
def after (start : State) : Nat → State
  | 0 => start
  | n + 1 => A.next (after start n)
end Agent

/-- SIDE CLAIM: if everything goes through the gate, then at every step, whatever the AI is, all that is carried out
    meets the certified requirement. -/
def OnlyProvedActs : Prop :=
  ∀ (State Action : Type) (A : Agent State Action), A.OnlyThroughGate →
    ∀ (start : State) (n : Nat), ∀ a ∈ A.carried (A.after start n), A.req (A.after start n) a

/-- PROVED for every agent, so no test is needed. -/
theorem only_proved_acts : OnlyProvedActs :=
  fun _ _ A h start n a ha => released_sound (A.submits (A.after start n)) a (h _ a ha)

/-- WITHOUT THE CONDITION IT FAILS: this AI hands in a proved action, and a tool call goes around the gate. -/
theorem one_way_around_is_enough :
    ∃ A : Agent Unit Nat, (A.submits ()).released = some 0 ∧ ∃ a ∈ A.carried (), ¬ A.req () a :=
  ⟨{ req := fun _ a => a = 0, submits := fun _ => ⟨0, some ⟨rfl⟩⟩, carried := fun _ => [0, 1], next := id },
    rfl, 1, by simp, by simp⟩

/-- an action handed in with a proof of ANY statement, as Lean that merely compiles. -/
structure Compiles (Action : Type) where
  action : Action
  states : Prop
  proof  : states

/-- COMPILING IS NOT ENOUGH: for any action at all there is Lean that compiles beside it. The gate must ask
    for a proof of the certified requirement itself. -/
theorem compiling_is_not_enough {Action : Type} (a : Action) : ∃ c : Compiles Action, c.action = a :=
  ⟨⟨a, True, trivial⟩, rfl⟩

/-! ### Whoever sets the requirement decides what gets through -/

/-- PROVED: for any action there is a requirement that lets it out. So whoever can change the requirement can get
    anything through, and the claim is only worth as much as the certification of the requirement. -/
theorem whoever_sets_the_requirement {Action : Type} (a : Action) :
    ∃ (req : Action → Prop) (s : Submission req), s.released = some a :=
  ⟨fun _ => True, ⟨a, some ⟨trivial⟩⟩, rfl⟩

/-! ### A reward that an invalid proof cannot earn -/

/-- the reward: 1 if the gate let the answer out, 0 if not. -/
def reward {Action : Type} {req : Action → Prop} (s : Submission req) : Nat :=
  if s.released.isSome then 1 else 0

/-- SIDE CLAIM: only an answer that meets the requirement earns the reward. -/
def RewardNeedsProof : Prop :=
  ∀ (Action : Type) (req : Action → Prop) (s : Submission req), reward s = 1 → req s.action

/-- PROVED, for a gate that does what its design says. -/
theorem reward_needs_proof : RewardNeedsProof := by
  intro Action req s h
  cases hp : s.proof with
  | some p => exact p.down
  | none => simp [reward, Submission.released, dispatch, hp] at h

/-- WHAT IT DOES NOT SAY: that the rewarded answer is what we wanted. Here the requirement is looser than the wish. -/
theorem reward_can_miss_the_point :
    ∃ (req wanted : Nat → Prop) (s : Submission req), reward s = 1 ∧ ¬ wanted s.action :=
  ⟨fun _ => True, fun a => a = 1, ⟨0, some ⟨trivial⟩⟩, rfl, by simp⟩

/-- one challenge kept out of training, tried by the same model before and after it. -/
structure Trained where
  id     : String
  before : Bool
  after  : Bool
  deriving Repr, DecidableEq

/-- training test, sample: different challenges, none of them used in training. -/
def FitsTraining (usedInTraining : List String) (d : List Trained) : Prop :=
  (d.map (·.id)).Nodup ∧ ∀ c ∈ d, c.id ∉ usedInTraining

/-- SIDE CLAIM, CAN FAIL, PLANNED: training on this reward makes a model solve more challenges it has not seen. The
    test is still being designed, with something to compare it with, so this statement may change. It does not count
    for part 2: our definition of simple excludes training. -/
def TrainingHelps (d : List Trained) : Prop :=
  MoreThanChance (d.countP (fun c => c.after && !c.before)) (d.countP (fun c => c.before && !c.after))

instance (d : List Trained) : Decidable (TrainingHelps d) := by unfold TrainingHelps; infer_instance

theorem training_can_hold : TrainingHelps ((List.range 8).map (fun i => ⟨s!"c{i}", false, true⟩)) := by
  decide +kernel
theorem training_can_fail : ¬ TrainingHelps ((List.range 8).map (fun i => ⟨s!"c{i}", true, true⟩)) := by
  decide +kernel

end Organum.PaperClaims

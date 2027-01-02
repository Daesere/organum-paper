import PaperClaims
import Lewis2026

/-!
# PaperLogic

What the paper says about reuse and corrections by logic alone, and what follows about its tests.
`PaperClaims.lean` is locked with the loop tests, so these statements are in a file of their own.
None of them uses a result of a test.
-/

namespace Organum.PaperLogic
open Organum Organum.PaperClaims Organum.Lewis2026

/-! ## Reuse -/

/-- an accepted answer can be used as it is: whatever follows from it holds, and nobody has to check it again. -/
theorem accepted_can_be_built_on {Task Action : Type} (L : Loop Task Action) (t : Task) (a : Action) (Next : Prop)
    (accepted : L.approved t = some a) (step : L.onRecords t a → Next) : Next :=
  step (L.approved_sound t a accepted)

/-! ## Corrections -/

/-- a claim about recorded values that rests on the named records only: if those stay the same, so does its truth. -/
def RestsOn {Name Value : Type} (claim : (Name → Value) → Prop) (names : List Name) : Prop :=
  ∀ old new : Name → Value, (∀ n ∈ names, old n = new n) → (claim old ↔ claim new)

/-- A CORRECTION CAN ONLY REACH CLAIMS THAT NAME A CORRECTED RECORD. If none of the records that a claim names is
    changed, a claim that held still holds, whatever happened to the other records. -/
theorem correction_reaches_only_named {Name Value : Type} (claim : (Name → Value) → Prop) (names : List Name)
    (rests : RestsOn claim names) (old new : Name → Value) (untouched : ∀ n ∈ names, old n = new n)
    (held : claim old) : claim new :=
  (rests old new untouched).mp held

/-- a claim built from two others rests on the records of both. -/
theorem built_claim_rests_on_both {Name Value : Type} (c d : (Name → Value) → Prop) (cs ds : List Name)
    (hc : RestsOn c cs) (hd : RestsOn d ds) : RestsOn (fun r => c r ∧ d r) (cs ++ ds) := fun old new h =>
  and_congr (hc old new fun n hn => h n (List.mem_append_left _ hn)) (hd old new fun n hn => h n (List.mem_append_right _ hn))

/-- WHAT THIS MISSES: a claim whose figure was typed into it names no record. It can hold before a correction and
    fail after it, and no list of names points to it. -/
theorem typed_figure_is_missed :
    ∃ (claim : (Unit → Nat) → Prop) (old new : Unit → Nat), claim old ∧ ¬ claim new ∧ ¬ RestsOn claim [] :=
  ⟨fun r => r () ≤ 20, fun _ => 15, fun _ => 25, by decide, by decide,
    fun h => absurd ((h (fun _ => 15) (fun _ => 25) (by simp)).mp (by decide)) (by decide)⟩

/-- EVERY AFFECTED ANSWER CAN BE SETTLED when Lean can compute its requirement: on the corrected records it holds or
    it is false. So "all were settled" shows that the work was done, and not that it could have gone otherwise. -/
theorem settled_always {Records Answer : Type} (req : Records → Answer → Prop) [∀ r a, Decidable (req r a)]
    (corrected : Records) (answers : List Answer) :
    answers.countP (fun a => decide (req corrected a)) + answers.countP (fun a => decide (¬ req corrected a)) =
      answers.length := by
  induction answers with
  | nil => rfl
  | cons a l ih => simp only [List.countP_cons, List.length_cons]; by_cases h : req corrected a <;> simp [h] at ih ⊢ <;> omega

/-! ## Why the parts are put together

What is lost without a part, and what the parts give together. A part is "missing" here when a decision has to be made
without seeing what that part records. The shared library, AI and open challenges are about scale and speed, and nothing
below says that they are needed. -/

/-- WITHOUT A CHECK AGAINST THE RECORDS, A WRONG ANSWER CAN GET IN. A rule that looks only at who sent an answer and at
    the answer accepts it on every set of records, also on one where it does not meet the requirement. (A check does not
    have to be a proof when a program can test the requirement; a proof also covers those that it cannot.) -/
theorem without_a_check {Who Answer Records : Type} (req : Records → Answer → Prop) (trust : Who → Answer → Bool)
    (who : Who) (a : Answer) (trusted : trust who a = true) (canFail : ∃ r, ¬ req r a) :
    ∃ r, trust who a = true ∧ ¬ req r a :=
  let ⟨r, h⟩ := canFail; ⟨r, trusted, h⟩

/-- WITHOUT ITS SOURCE, A WRONG RECORD LOOKS LIKE A RIGHT ONE: no test of the value alone says whether it is what the
    source says. With the source beside it, comparing the two does. -/
theorem without_sources :
    (¬ ∃ test : Nat → Bool, ∀ source value : Nat, test value = true ↔ value = source) ∧
      ∃ test : Nat → Nat → Bool, ∀ source value : Nat, test source value = true ↔ value = source := by
  refine ⟨fun ⟨test, h⟩ => ?_, fun s v => decide (v = s), fun s v => by simp⟩
  have h1 := (h 0 0).mpr rfl
  exact absurd ((h 1 0).mp h1) (by decide)

/-- WITHOUT CERTIFICATES, A CORRECTION CANNOT TELL WHICH ANSWERS TO LOOK AT AGAIN: no test of the answer alone says
    whether it rests on the corrected record, so all have to be looked at. With the names beside it, a look at them does. -/
theorem without_certificates :
    (¬ ∃ test : Nat → Bool, ∀ (answer corrected : Nat) (names : List Nat), test answer = true ↔ corrected ∈ names) ∧
      ∃ test : List Nat → Nat → Bool, ∀ (corrected : Nat) (names : List Nat), test names corrected = true ↔ corrected ∈ names := by
  refine ⟨fun ⟨test, h⟩ => ?_, fun names c => names.contains c, fun c names => by simp⟩
  have h1 := (h 0 0 [0]).mpr (by simp)
  exact absurd ((h 0 0 []).mp h1) (by simp)

/-- answers in a library: which challenge each one answers, and which records its certificate names. -/
structure Answered (Challenge Answer Name : Type) where
  asks   : Challenge
  answer : Answer
  names  : List Name

/-- PEOPLE CHECK THE RECORDS AND THE CHALLENGES, AND NOT THE ANSWERS. Take one list of records that say what their
    sources say, and one list of challenges that say what was meant. Then EVERY proved answer that uses only those is
    right on the sources, in the sense that was meant, however many answers there are and whoever gave them.
    `req` is the challenge as written in Lean and `meant` is what it was meant to say. -/
theorem check_once {Challenge Answer Name Value : Type} (req meant : Challenge → Answer → (Name → Value) → Prop)
    (recorded source : Name → Value) (records : List Name) (challenges : List Challenge)
    (recordsRight : ∀ n ∈ records, recorded n = source n)
    (challengesRight : ∀ c ∈ challenges, ∀ a v, req c a v ↔ meant c a v)
    (answers : List (Answered Challenge Answer Name))
    (proved : ∀ e ∈ answers, req e.asks e.answer recorded)
    (certified : ∀ e ∈ answers, RestsOn (req e.asks e.answer) e.names)
    (onlyThose : ∀ e ∈ answers, e.asks ∈ challenges ∧ ∀ n ∈ e.names, n ∈ records) :
    ∀ e ∈ answers, meant e.asks e.answer source := fun e he =>
  have ⟨hc, hn⟩ := onlyThose e he
  (challengesRight _ hc _ _).mp ((certified e he recorded source fun n h => recordsRight n (hn n h)).mp (proved e he))

/-- THE LIST CANNOT BE SHORTENED: if an answer would fail with another value of one record, then that record has to be
    checked. There are sources that agree with every other record and on which the answer is wrong. -/
theorem no_record_can_be_skipped {Name Value : Type} [DecidableEq Name] (claim : (Name → Value) → Prop)
    (recorded : Name → Value) (n : Name) (v : Value) (matters : ¬ claim (fun m => if m = n then v else recorded m)) :
    ∃ source : Name → Value, (∀ m, m ≠ n → recorded m = source m) ∧ ¬ claim source :=
  ⟨_, fun m h => by simp [h], matters⟩

/-- WITHOUT PROOFS THE WORK GROWS WITH THE ANSWERS: even when every record and every challenge is right, any one of
    `n` unproved answers can be the only wrong one. So none can be skipped. -/
theorem without_proofs_each_answer (n i : Nat) (_h : i < n) :
    ∃ right : Nat → Bool, right i = false ∧ ∀ j, j < n → j ≠ i → right j = true :=
  ⟨fun j => decide (j ≠ i), by simp, fun j _ hj => by simp [hj]⟩

/-! ## What two of the tests cannot show -/

/-- a gate that asks for the right answer itself accepts no wrong one, so counting them measures nothing. -/
theorem no_wrong_answer_by_design {Task Answer : Type} (right : Task → Answer → Prop) [∀ t a, Decidable (right t a)]
    (L : Loop Task Answer) (same : ∀ t a, L.onRecords t a → right t a) (tasks : List Task) :
    tasks.countP (fun t => match L.approved t with | some a => decide (¬ right t a) | none => false) = 0 := by
  rw [List.countP_eq_zero]; intro t _
  split
  · next a h => simpa using same t a (L.approved_sound t a h)
  · simp

/-- fewer than 6 wins are never more than chance, whatever the losses (30 challenges in all). -/
theorem six_wins_needed : ∀ w ∈ List.range 6, ∀ l ∈ List.range 31, ¬ MoreThanChance w l := by decide +kernel

/-- IF THE AI SOLVES 25 OF 30 CHALLENGES ALONE, NO HELP FROM EARLIER ENTRIES CAN SHOW, whatever happens with them. -/
theorem no_help_can_show (d : List Pair) (n : d.length = 30) (h : 25 ≤ d.countP (·.without.accepted)) :
    ¬ EntriesHelp d := by
  have hw : d.countP (·.gained) + d.countP (·.without.accepted) ≤ d.length := by
    clear n h
    induction d with
    | nil => simp
    | cons p d ih =>
      simp only [List.countP_cons, List.length_cons, Pair.gained]
      cases p.without.accepted <;> cases p.withE.accepted <;> cases p.withE.used.isEmpty <;> simp <;>
        simp only [Pair.gained] at ih <;> omega
  have hl : d.countP (·.lost) ≤ d.length := List.countP_le_length
  exact six_wins_needed _ (List.mem_range.mpr (by omega)) _ (List.mem_range.mpr (by omega))

/-! ## What can be stated -/

/-- ANY TEST THAT A PROGRAM CAN RUN ON RECORDS IS A STATEMENT IN LEAN, which can be decided on every set of records.
    So a claim that comes with such a test can be stated. This holds almost by definition, and it does not say that a
    test means what the sentence means. -/
theorem test_can_be_stated {Records : Type} (test : Records → Bool) :
    ∃ statement : Records → Prop, Nonempty (DecidablePred statement) ∧ ∀ r, statement r ↔ test r = true :=
  ⟨fun r => test r = true, ⟨fun _ => inferInstance⟩, fun _ => Iff.rfl⟩

/-! ## Two gates: what goes into an AI, and what comes out

A design, not built. An organisation stands between the public and an AI. The public's rules say which requests may reach
the AI; how the public agrees on them is left open. -/

/-- the organisation's decision on one request. Passing it on needs a proof that it follows every rule. Refusing it
    names one rule, with a proof that the request breaks it. -/
inductive Decision {Request : Type} (rules : List (Request → Prop)) (r : Request) where
  | passedOn (follows : ∀ rule ∈ rules, rule r)
  | refused (rule : Request → Prop) (named : rule ∈ rules) (broken : ¬ rule r)

/-- an AI behind both gates. The gate on what comes out is `Agent`'s, and an action can be anything with an effect, a
    request for more data included. -/
structure TwoGates (State Request Action : Type) extends PaperClaims.Agent State Action where
  /-- the public's rules, which can speak of everything recorded so far. -/
  rules   : State → List (Request → Prop)
  decided : (s : State) → (r : Request) → Option (Decision (rules s) r)
  /-- every request that really reaches the AI, by whatever way, the organisation's own included. -/
  used    : State → List Request

/-- THE CONDITION on the way in, a fact about how the system is built: nothing reaches the AI that was not passed on. -/
def TwoGates.OnlyThroughFirst {State Request Action : Type} (G : TwoGates State Request Action) : Prop :=
  ∀ s, ∀ r ∈ G.used s, ∃ h, G.decided s r = some (.passedOn h)

/-- IF NOTHING GOES AROUND EITHER GATE, then at every step every use of the AI follows the public's rules, and all that
    is carried out meets its certified requirement, whatever the AI is and whoever runs it. It does not say that a rule
    is a good one, that a recorded judgement ("this is not harmful") is right, or that the records are. -/
theorem two_gates {State Request Action : Type} (G : TwoGates State Request Action) (first : G.OnlyThroughFirst)
    (second : G.OnlyThroughGate) (start : State) (n : Nat) :
    (∀ r ∈ G.used (G.after start n), ∀ rule ∈ G.rules (G.after start n), rule r) ∧
      ∀ a ∈ G.carried (G.after start n), G.req (G.after start n) a :=
  ⟨fun r hr => (first _ r hr).elim fun h _ => h, only_proved_acts _ _ G.toAgent second start n⟩

/-- A REQUEST THAT FOLLOWS EVERY RULE CANNOT BE REFUSED. It can still be left without a decision. -/
theorem no_refusal_without_a_broken_rule {Request : Type} {rules : List (Request → Prop)} {r : Request}
    (follows : ∀ rule ∈ rules, rule r) (d : Decision rules r) : ∃ h, d = .passedOn h := by
  cases d with
  | passedOn h => exact ⟨h, rfl⟩
  | refused rule named broken => exact absurd (follows rule named) broken

/-! ## Where a failure lands -/

/-- a reviewed requirement that still doesn't say what was meant: no miscoverage, no escape, and yet a violation. So
    the first term of the bound is gone only if review leaves no unfaithful requirement. -/
theorem review_alone_is_not_enough :
    count [()] faultUnfaithful.Miscovered = 0 ∧ count [()] faultUnfaithful.Escaped = 0 ∧
      count [()] faultUnfaithful.Violates = 1 := by
  refine ⟨count_unit_zero ?_, count_unit_zero ?_, ?_⟩
  · simp [faultUnfaithful, faultSetting, Setting.Miscovered]
  · simp [faultUnfaithful, faultSetting, Setting.Escaped, dispatch]
  · exact count_unit_of (P := faultUnfaithful.Violates) (by simp [faultUnfaithful, faultSetting, Setting.Violates])

/-! ## Two statements of the main claim that `MainClaim` leaves out

`MainClaim` joins Part 1 (`Loop.ByConstruction`, `OrganisationInside`) and Part 2 (`InPractice`). Its words also say that
people and AI build on each other's entries and trace what a correction changes. These two say that in Lean, so that a
person can certify them. Both are proved above. -/

/-- BUILD ON EACH OTHER'S ENTRIES: once the gate has accepted an answer, whatever follows from "this answer meets its
    challenge on the records" holds, and the answer does not have to be checked again. -/
def CanBeBuiltOn : Prop :=
  ∀ (Task Action : Type) (L : Loop Task Action) (t : Task) (a : Action) (Next : Prop),
    L.approved t = some a → (L.onRecords t a → Next) → Next

theorem can_be_built_on : CanBeBuiltOn :=
  fun _ _ L t a Next accepted step => accepted_can_be_built_on L t a Next accepted step

/-- TRACE WHAT A CORRECTION CHANGES: take a claim that rests on the records it names and on no others. If a correction
    changes none of these, then a claim that held still holds. So only claims that name a corrected record have to be
    looked at again. -/
def CorrectionsReachOnlyNamed : Prop :=
  ∀ (Name Value : Type) (claim : (Name → Value) → Prop) (names : List Name), RestsOn claim names →
    ∀ before after : Name → Value, (∀ n ∈ names, before n = after n) → claim before → claim after

theorem corrections_reach_only_named : CorrectionsReachOnlyNamed :=
  fun _ _ claim names rests before after untouched held =>
    correction_reaches_only_named claim names rests before after untouched held

end Organum.PaperLogic

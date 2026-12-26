import Results.Judged

/-!
# Results.Labels

The words in which the claims of Fig. 1 were sorted after the run: what went wrong in each
answer that failed, and whether the paper gives a test for the claim. The rules are in
benchmarks/fig1-failures/rules.md; the labels are in Results/Raw/Causes.lean; what follows
from them is in Results/Causes.lean.
-/

namespace Organum.Results
open Organum

/-- whether the claim's paper says what observations would make the claim true or false:
    for the whole claim, for its main statement but not for every word that matters, or
    not at all. -/
inductive Test where
  | whole | part | none
  deriving DecidableEq

/-- what an objection is about. -/
inductive Kind where
  /-- a record is wrong, or data of the paper is in no record. -/
  | record
  /-- the theorem leaves out part of the claim. -/
  | weaker
  /-- the theorem leaves out a part that the reader marked "not stated". -/
  | weakerByMark
  /-- the theorem says something else than the claim. -/
  | different
  /-- the theorem says more than the claim. -/
  | stronger
  /-- the reader answered "not stated", but the paper gives a test. -/
  | wronglyNotStated
  /-- a word is marked "not stated", but the paper gives a test for it. -/
  | wrongMark
  /-- the paper's file did not compile. -/
  | notCompiled
  deriving DecidableEq

/-- where the faulty record of a claim stands. -/
inductive Place where
  /-- the theorem uses it, or this was not singled out. -/
  | used
  /-- only in records that the theorem does not use. -/
  | unused
  /-- only in a comment. -/
  | comment
  deriving DecidableEq

/-- how sure the sorter said it was. -/
inductive Sureness where
  | sure | likely | guess
  deriving DecidableEq

/-- why one answer failed: the main cause, the other causes that stand or may stand, where
    a faulty record is, whether a better reader could have passed (false: unclear), and how
    sure the sorter was of the main cause. -/
structure Failure where
  main     : Kind
  also     : List Kind
  place    : Place
  fixable  : Bool
  sureness : Sureness

/-- the sorter's labels of one claim; no failure if the answer passed both judges. -/
structure Label where
  test    : Test
  failure : Option Failure

/-- what the reader answered for a claim. -/
inductive Answered where
  | proved | negationProved | notStated
  /-- no file compiled. -/
  | nothing
  deriving DecidableEq

/-- what the run gave for one claim: the answer, whether both judges passed it, and whether
    both accepted its statement (an answer can still fail then, by its records). -/
structure Outcome where
  answer     : Answered
  passed     : Bool
  statement  : Bool

/-- was Lean what kept a claim from being stated? By benchmarks/fig1-failures/limit-rules.md. -/
inductive Limit where
  /-- the claim says something that observations would settle, and no statement about records can say it. -/
  | lean
  /-- it needs mathematics that Organum v0.2.0 does not have, or it is arguable whether a statement
      about records says it: a cause, a possibility, what someone meant. -/
  | borderline
  /-- neither the sentence nor the paper says what would settle the claim, or its missing part. -/
  | noTest
  /-- a statement about records can say all of it. -/
  | notLean
  deriving DecidableEq

/-- how the papers were drawn, in the drawn order: those whose full text could not be
    fetched, those fetched, and of the fetched those in which no claim was found, those
    read, and those lost at the read. -/
structure Draw where
  unfetchable : Nat
  fetched     : Nat
  noClaim     : Nat
  read        : Nat
  lostAtRead  : Nat

/-- the mean over papers of the share of a paper's claims for which `ok` holds. -/
def meanShare {Claim : Type} (ok : Claim → Bool) (l : List (List Claim)) : Rat :=
  (l.map (fun p => (p.countP ok : Rat) / p.length)).sum / l.length

/-- this is how Fig. 1's primary result is worked out too. -/
theorem meanScore_is_meanShare (ok : JudgedClaim → Bool) (l : List JudgedPaper) :
    meanScore ok l = meanShare ok (l.map (·.claims)) := by
  simp only [meanScore, meanShare, List.map_map, List.length_map]; rfl

/-- WHAT HAVING A TEST GIVES: any test that a program can run on records is a statement in
    Lean that can be decided on every set of records. So a claim whose paper gives such a
    test can be stated. This holds almost by definition, and it does not say that a given
    test means what the sentence means. -/
theorem test_is_statement {Records : Type} (test : Records → Bool) :
    ∃ statement : Records → Prop, Nonempty (DecidablePred statement) ∧ ∀ r, statement r ↔ test r = true :=
  ⟨fun r => test r = true, ⟨fun _ => inferInstance⟩, fun _ => Iff.rfl⟩

end Organum.Results

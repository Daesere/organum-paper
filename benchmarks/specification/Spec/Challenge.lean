import Organum.Core
import Spec.Fixed

/-!
# One challenge: Lean that means what the request means

The solver gives a method. Its score is counted here, after the method is used once on requests that it has never seen.
-/

namespace Organum.Spec

/-- one new request, the answers it was judged on, and the Lean that the method wrote for it. -/
structure Tried where
  /-- the request, in plain words -/
  request : String
  /-- what an answer to it looks like -/
  Answer : Type
  /-- answers that both judges say the person would want -/
  wanted : List Answer
  /-- answers that both judges say the person wouldn't want -/
  unwanted : List Answer
  /-- the Lean that the method wrote: which answers it accepts. `none` if it wrote nothing that works -/
  lean : Option (Answer → Bool)

/-- unwanted answers that the Lean accepts. -/
def Tried.letThrough (t : Tried) (accepts : t.Answer → Bool) : Nat := t.unwanted.countP accepts
/-- wanted answers that the Lean refuses. -/
def Tried.refused (t : Tried) (accepts : t.Answer → Bool) : Nat := t.wanted.countP fun a => !accepts a

/-- the mistakes on one request: the worse of the two kinds, from 0 to 10. Without working Lean it is 10. -/
def Tried.mistakes (t : Tried) : Nat :=
  match t.lean with
  | none => 10
  | some accepts => max (t.letThrough accepts) (t.refused accepts)

/-- the score: the mistakes on all requests together. -/
def score (tried : List Tried) : Nat := (tried.map Tried.mistakes).sum

/-- everything one attempt leaves behind. -/
structure Attempt where
  /-- fingerprint of the hidden requests it was tried on -/
  requests : String
  /-- fingerprint of the test that was used -/
  test : String
  /-- what it did on each request -/
  tried : List Tried

/-- **The challenge.** Give a method that turns a request in plain words into Lean, in one pass. On requests it has never
    seen, the Lean must accept the answers that the person would want and refuse the ones that they wouldn't.

    **The score.** A method is tried on 50 hidden requests. Each has 10 wanted and 10 unwanted answers. For each request, the
    worse of the two kinds of mistake counts: unwanted answers accepted, or wanted answers refused. So the score goes from 0
    to 500, and lower is better.

    **The test is part of the challenge.** It was fixed before anyone looked for a method:
    1. The requests come from the abstracts of new papers, in a random order. An AI writes what a person could have asked
       before the paper existed, and what facts an answer carries. The method gets the request and that list of facts.
    2. Two AIs from other companies write answers and judge them in plain words. They never see the method or its Lean. They
       take every answer as true, and how its result came out doesn't count for or against it. Only answers on which both
       agree count. A request with fewer than 10 of either kind is replaced by the next.
    3. Nobody sees the 50 requests before all attempts are finished. Their fingerprint is part of this challenge, and so is
       the fingerprint of the test. If either changes, this certificate no longer fits.
    4. A method may ask its own AI up to ten questions about a request. Then that AI writes the Lean once. Nothing repairs it.
       Added on December 26, 2026, when two attempts were final and no score had been seen: if that AI's safety filter hands a
       question to another model, that model's reply counts, for every attempt. If no model answers, the request counts as
       10 mistakes for every attempt.
       Added on December 27, 2026, when both attempts were final and no score had been shown: a fact or option whose name is a
       word that Lean or the test keeps for itself is written so that Lean can read it, and its name isn't held against a
       method, for every attempt. If Lean still can't read a request's facts, the request counts as 10 mistakes for every attempt.
    5. Each attempt gets one score, and all attempts are opened together. After that, a new attempt needs new requests.

    Lean checks the counting. It can't check that the judges are right, or that a person kept to the rules. A method can only
    be as good as these two judges can tell.

    This is a convenience. It never replaces the person's own check that the Lean says what they need. -/
def Understands (most : Nat) (attempt : Attempt) : Prop :=
  attempt.requests = hiddenRequests ∧ attempt.test = theTest ∧ attempt.tried.length = 50 ∧
    (∀ t ∈ attempt.tried, t.wanted.length = 10 ∧ t.unwanted.length = 10) ∧ score attempt.tried ≤ most

instance (most : Nat) (attempt : Attempt) : Decidable (Understands most attempt) := by
  unfold Understands; infer_instance

end Organum.Spec

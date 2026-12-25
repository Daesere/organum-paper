import PlanTests.Data.Arthritis
/-! The words of the treatment plan questions. A planning problem on real records, not medical advice. -/
namespace Organum.PlanTests

/-- the listed side effects. -/
def Group.sideEffects (g : Group) : List String :=
  [("headache", g.headache), ("nausea", g.nausea), ("diarrhoea", g.diarrhoea), ("rash", g.rash), ("constipation", g.constipation),
   ("dizziness", g.dizziness), ("fatigue", g.fatigue), ("vomiting", g.vomiting)].filterMap fun (e, seen) => if seen then some e else none
/-- the share of patients with a serious event. -/
def Group.serious (g : Group) : Rat := (g.events : Rat) / g.patients

/-- a plan: stop, or give a treatment. If it does not work, go on with `next`, or with the plan listed for a side effect. -/
inductive Plan where
  | stop
  | give (id : String) (next : Plan) (after : List (String × Plan))

/-- the medicines tried, the side effects seen, and the serious risk and the weeks that are left. -/
structure Now where
  tried : List String := []
  seen : List String := []
  risk : Rat
  weeks : Nat

/-- the four rules: no medicine twice, nothing that causes a side effect already seen, and both limits kept. -/
def Group.allowed (g : Group) (s : Now) : Bool :=
  !s.tried.contains g.medicine && g.sideEffects.all (!s.seen.contains ·) && decide (g.serious ≤ s.risk) && decide (g.weeks ≤ s.weeks)

/-- the share of patients for whom nothing has worked at the end, if each time the worst listed case happens.
    `none`: the plan breaks a rule, or says nothing for a listed side effect. The first number only bounds its length. -/
def unhelped (ids : List String) : Nat → Now → Plan → Option Rat
  | 0, _, _ => none
  | _, _, .stop => some 1
  | n + 1, s, .give id next after => do
    guard (ids.contains id)
    let g ← arthritis.value.find? (·.id == id)
    guard (g.allowed s)
    let later : Now := { tried := g.medicine :: s.tried, seen := s.seen, risk := s.risk - g.serious, weeks := s.weeks - g.weeks }
    let first ← unhelped ids n later next
    let worst ← g.sideEffects.foldlM (init := first) fun w e => do
      let p ← after.lookup e
      let x ← unhelped ids n { later with seen := e :: s.seen } p
      pure (max w x)
    pure ((1 - g.works) * worst)

/-- the plan uses only these treatments, keeps the limits, and leaves less than `target` without improvement. -/
def Meets (ids : List String) (risk : Rat) (weeks : Nat) (target : Rat) (p : Plan) : Prop :=
  (unhelped ids 20 { risk, weeks } p).any (· < target) = true
instance (ids : List String) (r : Rat) (w : Nat) (t : Rat) (p : Plan) : Decidable (Meets ids r w t p) := by unfold Meets; infer_instance

/-- THE LEVEL, from a plan: the most steps in a row, and every situation in which it must decide. -/
def steps : Nat → Plan → Nat
  | 0, _ | _, .stop => 0
  | n + 1, .give _ next after => 1 + (after.map (steps n ·.2)).foldl max (steps n next)
def situations : Nat → Plan → Nat
  | 0, _ | _, .stop => 0
  | n + 1, .give _ next after => 1 + situations n next + (after.map (situations n ·.2)).sum

end Organum.PlanTests

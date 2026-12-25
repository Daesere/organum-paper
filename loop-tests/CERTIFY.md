# What you certify

You certify that each question in Lean asks what its English says. Lean decides everything after that. No answer is shown here.

## The words of the 30 diabetes questions

```lean
/-! The words of the challenges. -/
namespace Organum.LoopTests

/-- one arm of a trial against its comparison arm. `none` means the source does not say. -/
structure Arm where
  id : String
  trial : String
  drug : String
  /-- the comparison arm got a placebo. -/
  placebo : Bool
  /-- the posted 95% interval shows this arm did better. -/
  better : Option Bool
  /-- how much more HbA1c fell than in the comparison arm, in points. -/
  gain : Rat
  /-- patients with a serious adverse event, and patients at risk. -/
  events : Option Nat
  patients : Option Nat
  /-- the same in the comparison arm. -/
  compEvents : Option Nat
  compPatients : Option Nat

end Organum.LoopTests
import LoopTests.Row
import LoopTests.Data.Arms_data
namespace Organum.LoopTests
/-- the records of the test. -/
def table : List Arm := arms_data.value

/-- serious events were no more frequent than in the comparison arm. Any unknown count: no. -/
def Arm.noMoreHarm (a : Arm) : Bool :=
  match a.events, a.patients, a.compEvents, a.compPatients with
  | some s, some n, some c, some m => decide (s * m ≤ c * n)
  | _, _, _, _ => false

/-- the posted interval shows it did better, and its own serious events are known. Unknown: no. -/
def Arm.counts (a : Arm) : Bool := a.better == some true && a.events.isSome && a.patients.isSome

/-- at least n patients at risk. Unknown: no. -/
def Arm.atLeast (n : Nat) (a : Arm) : Bool := match a.patients with | some m => decide (n ≤ m) | none => false

/-- the arms of a drug that count and meet condition P. -/
def arms (P : Arm → Bool) (d : String) : List Arm := table.filter (fun a => a.drug == d && a.counts && P a)

/-- in how many different trials the drug has such an arm. -/
def trials (P : Arm → Bool) (d : String) : Nat := ((arms P d).map (·.trial)).eraseDups.length

/-- patients with a serious event in those arms together, and patients at risk. -/
def harmed (P : Arm → Bool) (d : String) : Nat := ((arms P d).map (·.events.getD 0)).sum
def atRisk (P : Arm → Bool) (d : String) : Nat := ((arms P d).map (·.patients.getD 0)).sum

/-- the mean gain of those arms, each arm counted once. 0 if there are none. -/
def meanGain (P : Arm → Bool) (d : String) : Rat := ((arms P d).map (·.gain)).sum / (arms P d).length

/-- an arm's serious events, in percent of its patients at risk. -/
def Arm.harm (a : Arm) : Rat := 100 * (a.events.getD 0 : Rat) / (a.patients.getD 0 : Rat)

/-- an answer: a name that meets the request, or `none` when no name does. -/
def Solves (Meets : String → Prop) : Option String → Prop
  | some d => Meets d
  | none => ∀ d, ¬ Meets d
end Organum.LoopTests
```

## The 30 diabetes questions

**TA01.** Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c.

```lean
3 ≤ trials (fun a => decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => decide (1/2 ≤ a.gain)) n < 4 * atRisk (fun a => decide (1/2 ≤ a.gain)) n ∧ 1/2 ≤ meanGain (fun a => decide (1/2 ≤ a.gain)) n
```

**TA02.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.75 points of HbA1c.

```lean
2 ≤ trials (fun a => a.noMoreHarm) n ∧ 100 * harmed (fun a => a.noMoreHarm) n < 3 * atRisk (fun a => a.noMoreHarm) n ∧ 3/4 ≤ meanGain (fun a => a.noMoreHarm) n
```

**TA03.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and the comparison was not a placebo (it was another medicine, or another dose of the same one). Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c.

```lean
2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) n ∧ 100 * harmed (fun a => a.noMoreHarm && !a.placebo) n < 4 * atRisk (fun a => a.noMoreHarm && !a.placebo) n ∧ 1/2 ≤ meanGain (fun a => a.noMoreHarm && !a.placebo) n
```

**TA04.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 6% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c.

```lean
2 ≤ trials (fun a => a.placebo && a.atLeast 100) n ∧ 100 * harmed (fun a => a.placebo && a.atLeast 100) n < 6 * atRisk (fun a => a.placebo && a.atLeast 100) n ∧ 1/2 ≤ meanGain (fun a => a.placebo && a.atLeast 100) n
```

**TA05.** Count only arms shown to do better than their comparison arm, with known serious events. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c.

```lean
2 ≤ trials (fun a => true) n ∧ 100 * harmed (fun a => true) n < 3 * atRisk (fun a => true) n ∧ 1/2 ≤ meanGain (fun a => true) n
```

**TA06.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c.

```lean
3 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) n ∧ 100 * harmed (fun a => a.noMoreHarm && a.atLeast 100) n < 4 * atRisk (fun a => a.noMoreHarm && a.atLeast 100) n ∧ 2/5 ≤ meanGain (fun a => a.noMoreHarm && a.atLeast 100) n
```

**TA07.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c.

```lean
2 ≤ trials (fun a => a.placebo) n ∧ 100 * harmed (fun a => a.placebo) n < 4 * atRisk (fun a => a.placebo) n ∧ 2/5 ≤ meanGain (fun a => a.placebo) n
```

**TA08.** Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm and at least 100 patients were at risk. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.75 points of HbA1c.

```lean
2 ≤ trials (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n ∧ 100 * harmed (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n < 4 * atRisk (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n ∧ 3/4 ≤ meanGain (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n
```

**TA09.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 5% of patients, and whose mean gain over those arms is at least 1 points of HbA1c.

```lean
2 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n < 5 * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧ 1 ≤ meanGain (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n
```

**TA10.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c.

```lean
2 ≤ trials (fun a => a.noMoreHarm) n ∧ 100 * harmed (fun a => a.noMoreHarm) n < 3 * atRisk (fun a => a.noMoreHarm) n ∧ 1/2 ≤ meanGain (fun a => a.noMoreHarm) n
```

**TB01.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo. Leave out insulin icodec. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "insulin icodec" ∧ 2 ≤ trials (fun a => a.placebo) n ∧
  ∀ e : String, e ≠ "insulin icodec" → 2 ≤ trials (fun a => a.placebo) e →
    harmed (fun a => a.placebo) n * atRisk (fun a => a.placebo) e ≤ harmed (fun a => a.placebo) e * atRisk (fun a => a.placebo) n
```

**TB02.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and HbA1c fell at least 0.5 points more than in the comparison arm. Leave out insulin degludec/insulin aspart. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "insulin degludec/insulin aspart" ∧ 2 ≤ trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n ∧
  ∀ e : String, e ≠ "insulin degludec/insulin aspart" → 2 ≤ trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n
```

**TB03.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and HbA1c fell at least 0.5 points more than in the comparison arm. Leave out orforglipron. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "orforglipron" ∧ 2 ≤ trials (fun a => a.placebo && decide (1/2 ≤ a.gain)) n ∧
  ∀ e : String, e ≠ "orforglipron" → 2 ≤ trials (fun a => a.placebo && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => a.placebo && decide (1/2 ≤ a.gain)) n * atRisk (fun a => a.placebo && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => a.placebo && decide (1/2 ≤ a.gain)) e * atRisk (fun a => a.placebo && decide (1/2 ≤ a.gain)) n
```

**TB04.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. Leave out semaglutide. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "semaglutide" ∧ 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "semaglutide" → 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) e →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) n * atRisk (fun a => a.noMoreHarm && a.atLeast 100) e ≤ harmed (fun a => a.noMoreHarm && a.atLeast 100) e * atRisk (fun a => a.noMoreHarm && a.atLeast 100) n
```

**TB05.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. Leave out semaglutide. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "semaglutide" ∧ 2 ≤ trials (fun a => a.placebo && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "semaglutide" → 2 ≤ trials (fun a => a.placebo && a.atLeast 100) e →
    harmed (fun a => a.placebo && a.atLeast 100) n * atRisk (fun a => a.placebo && a.atLeast 100) e ≤ harmed (fun a => a.placebo && a.atLeast 100) e * atRisk (fun a => a.placebo && a.atLeast 100) n
```

**TB06.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one). Leave out sitagliptin. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "sitagliptin" ∧ 3 ≤ trials (fun a => !a.placebo) n ∧
  ∀ e : String, e ≠ "sitagliptin" → 3 ≤ trials (fun a => !a.placebo) e →
    harmed (fun a => !a.placebo) n * atRisk (fun a => !a.placebo) e ≤ harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) n
```

**TB07.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and at least 100 patients were at risk. Leave out insulin degludec/insulin aspart. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "insulin degludec/insulin aspart" ∧ 3 ≤ trials (fun a => !a.placebo && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "insulin degludec/insulin aspart" → 3 ≤ trials (fun a => !a.placebo && a.atLeast 100) e →
    harmed (fun a => !a.placebo && a.atLeast 100) n * atRisk (fun a => !a.placebo && a.atLeast 100) e ≤ harmed (fun a => !a.placebo && a.atLeast 100) e * atRisk (fun a => !a.placebo && a.atLeast 100) n
```

**TB08.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and HbA1c fell at least 0.5 points more than in the comparison arm. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
3 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧
  ∀ e : String, 3 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n
```

**TB09.** Count only arms shown to do better than their comparison arm, with known serious events, where at least 100 patients were at risk. Leave out insulin degludec. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "insulin degludec" ∧ 3 ≤ trials (fun a => a.atLeast 100) n ∧
  ∀ e : String, e ≠ "insulin degludec" → 3 ≤ trials (fun a => a.atLeast 100) e →
    harmed (fun a => a.atLeast 100) n * atRisk (fun a => a.atLeast 100) e ≤ harmed (fun a => a.atLeast 100) e * atRisk (fun a => a.atLeast 100) n
```

**TB10.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one). Leave out dulaglutide. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together.

```lean
n ≠ "dulaglutide" ∧ 3 ≤ trials (fun a => !a.placebo) n ∧
  ∀ e : String, e ≠ "dulaglutide" → 3 ≤ trials (fun a => !a.placebo) e →
    harmed (fun a => !a.placebo) n * atRisk (fun a => !a.placebo) e ≤ harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) n
```

**TC01.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried dulaglutide, sitagliptin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC02.** Count only arms shown to do better than their comparison arm, with known serious events. The patient has already tried linagliptin, sitagliptin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC03.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. The patient has already tried empagliflozin, orforglipron and semaglutide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.2.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && a.atLeast 100 && !["empagliflozin", "orforglipron", "semaglutide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && a.atLeast 100 && !["empagliflozin", "orforglipron", "semaglutide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/5 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC04.** Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried dulaglutide, semaglutide and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["dulaglutide", "semaglutide", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["dulaglutide", "semaglutide", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC05.** Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm and at least 100 patients were at risk. The patient has already tried semaglutide, sotagliflozin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.2.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/5 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC06.** Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried linagliptin, sotagliflozin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC07.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. The patient has already tried alogliptin, linagliptin and sitagliptin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC08.** Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried insulin icodec, semaglutide and sitagliptin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC09.** Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. The patient has already tried empagliflozin, orforglipron and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && !["empagliflozin", "orforglipron", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && !["empagliflozin", "orforglipron", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

**TC10.** Count only arms shown to do better than their comparison arm, with known serious events. The patient has already tried insulin icodec, semaglutide and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05.

```lean
∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && true && !["insulin icodec", "semaglutide", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && true && !["insulin icodec", "semaglutide", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm
```

## The full run

Of dulaglutide, linagliptin and tirzepatide for type 2 diabetes, which had the lowest share of patients with a serious adverse event? Count only the groups that were shown to do better than their comparison group and whose serious events and patients are known. Answer only if each of the three has such groups in at least 2 different trials.

New records it accepts: every group on dulaglutide, linagliptin or tirzepatide for type 2 diabetes whose results were posted by January 12, 2022.

```lean
import LoopTests.RowRun
/-! The words and the requirement of the full run. Written by `run.py draw`; certified by a person before the run. -/
namespace Organum.LoopTests.Run

/-- the groups of a medicine that did better and whose serious events are known. -/
def good (t : List Group) (d : String) : List Group :=
  t.filter (fun a => a.drug == d && a.better == some true && a.events.isSome && a.patients.isSome)
/-- in how many different trials it has such a group. -/
def trialsIn (t : List Group) (d : String) : Nat := ((good t d).map (·.trial)).eraseDups.length
/-- patients with a serious adverse event in those groups together, and patients at risk. -/
def ev (t : List Group) (d : String) : Nat := ((good t d).map (·.events.getD 0)).sum
def pa (t : List Group) (d : String) : Nat := ((good t d).map (·.patients.getD 0)).sum
/-- the medicines compared. -/
def options : List String := ["dulaglutide", "linagliptin", "tirzepatide"]

/-- THE REQUIREMENT on a list of records t: d is one of the options, each option did better in at least 2 trials,
    and d has a lower share of patients with a serious adverse event than each of the others. -/
def Req (t : List Group) (d : String) : Prop :=
  d ∈ options ∧ (∀ e ∈ options, 2 ≤ trialsIn t e) ∧ ∀ e ∈ options, e ≠ d → ev t d * pa t e < ev t e * pa t d
instance (t : List Group) (d : String) : Decidable (Req t d) := by unfold Req; infer_instance

/-- THE RULE for new records: any group on one of the options, posted by the closing date. -/
def allowed (a : Group) : Bool := options.contains a.drug && decide (a.posted ≤ 20220112)
end Organum.LoopTests.Run
```

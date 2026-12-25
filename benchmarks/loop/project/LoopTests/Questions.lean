import LoopTests.Words
/-! Every challenge drawn so far, written by `reason.py draw`. -/
namespace Organum.LoopTests

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 5% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def RA01.Q (n : String) : Prop :=
  3 ≤ trials (fun a => decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => decide (1/2 ≤ a.gain)) n < 5 * atRisk (fun a => decide (1/2 ≤ a.gain)) n ∧ 1/2 ≤ meanGain (fun a => decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and the comparison was another treatment, not a placebo. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 6% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c. -/
def RA02.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) n ∧ 100 * harmed (fun a => a.noMoreHarm && !a.placebo) n < 6 * atRisk (fun a => a.noMoreHarm && !a.placebo) n ∧ 2/5 ≤ meanGain (fun a => a.noMoreHarm && !a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. Leave out dulaglutide. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def RB01.Q (n : String) : Prop :=
  n ≠ "dulaglutide" ∧ 3 ≤ trials (fun a => a.placebo && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "dulaglutide" → 3 ≤ trials (fun a => a.placebo && a.atLeast 100) e →
    harmed (fun a => a.placebo && a.atLeast 100) n * atRisk (fun a => a.placebo && a.atLeast 100) e ≤ harmed (fun a => a.placebo && a.atLeast 100) e * atRisk (fun a => a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. Leave out tirzepatide. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def RB02.Q (n : String) : Prop :=
  n ≠ "tirzepatide" ∧ 3 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "tirzepatide" → 3 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) e →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) n * atRisk (fun a => a.noMoreHarm && a.atLeast 100) e ≤ harmed (fun a => a.noMoreHarm && a.atLeast 100) e * atRisk (fun a => a.noMoreHarm && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events. The patient has already tried alogliptin, empagliflozin and semaglutide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1. -/
def RC01.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && true && !["alogliptin", "empagliflozin", "semaglutide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and the comparison was a placebo. The patient has already tried alogliptin, dulaglutide and empagliflozin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1. -/
def RC02.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "dulaglutide", "empagliflozin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "dulaglutide", "empagliflozin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was another treatment, not a placebo and at least 100 patients were at risk. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 5% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def SA01.Q (n : String) : Prop :=
  2 ≤ trials (fun a => !a.placebo && a.atLeast 100) n ∧ 100 * harmed (fun a => !a.placebo && a.atLeast 100) n < 5 * atRisk (fun a => !a.placebo && a.atLeast 100) n ∧ 1/2 ≤ meanGain (fun a => !a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def SA02.Q (n : String) : Prop :=
  2 ≤ trials (fun a => decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => decide (1/2 ≤ a.gain)) n < 3 * atRisk (fun a => decide (1/2 ≤ a.gain)) n ∧ 1/2 ≤ meanGain (fun a => decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. Leave out alogliptin. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def SB01.Q (n : String) : Prop :=
  n ≠ "alogliptin" ∧ 2 ≤ trials (fun a => a.placebo && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "alogliptin" → 2 ≤ trials (fun a => a.placebo && a.atLeast 100) e →
    harmed (fun a => a.placebo && a.atLeast 100) n * atRisk (fun a => a.placebo && a.atLeast 100) e ≤ harmed (fun a => a.placebo && a.atLeast 100) e * atRisk (fun a => a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Leave out alogliptin. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def SB02.Q (n : String) : Prop :=
  n ≠ "alogliptin" ∧ 2 ≤ trials (fun a => a.noMoreHarm) n ∧
  ∀ e : String, e ≠ "alogliptin" → 2 ≤ trials (fun a => a.noMoreHarm) e →
    harmed (fun a => a.noMoreHarm) n * atRisk (fun a => a.noMoreHarm) e ≤ harmed (fun a => a.noMoreHarm) e * atRisk (fun a => a.noMoreHarm) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried canagliflozin, dulaglutide and empagliflozin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.2. -/
def SC01.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["canagliflozin", "dulaglutide", "empagliflozin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["canagliflozin", "dulaglutide", "empagliflozin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/5 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was another treatment, not a placebo and HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried linagliptin, semaglutide and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def SC02.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "semaglutide", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

end Organum.LoopTests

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

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def TA01.Q (n : String) : Prop :=
  3 ≤ trials (fun a => decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => decide (1/2 ≤ a.gain)) n < 4 * atRisk (fun a => decide (1/2 ≤ a.gain)) n ∧ 1/2 ≤ meanGain (fun a => decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.75 points of HbA1c. -/
def TA02.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm) n ∧ 100 * harmed (fun a => a.noMoreHarm) n < 3 * atRisk (fun a => a.noMoreHarm) n ∧ 3/4 ≤ meanGain (fun a => a.noMoreHarm) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and the comparison was not a placebo (it was another medicine, or another dose of the same one). Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def TA03.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) n ∧ 100 * harmed (fun a => a.noMoreHarm && !a.placebo) n < 4 * atRisk (fun a => a.noMoreHarm && !a.placebo) n ∧ 1/2 ≤ meanGain (fun a => a.noMoreHarm && !a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 6% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def TA04.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.placebo && a.atLeast 100) n ∧ 100 * harmed (fun a => a.placebo && a.atLeast 100) n < 6 * atRisk (fun a => a.placebo && a.atLeast 100) n ∧ 1/2 ≤ meanGain (fun a => a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def TA05.Q (n : String) : Prop :=
  2 ≤ trials (fun a => true) n ∧ 100 * harmed (fun a => true) n < 3 * atRisk (fun a => true) n ∧ 1/2 ≤ meanGain (fun a => true) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c. -/
def TA06.Q (n : String) : Prop :=
  3 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) n ∧ 100 * harmed (fun a => a.noMoreHarm && a.atLeast 100) n < 4 * atRisk (fun a => a.noMoreHarm && a.atLeast 100) n ∧ 2/5 ≤ meanGain (fun a => a.noMoreHarm && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c. -/
def TA07.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.placebo) n ∧ 100 * harmed (fun a => a.placebo) n < 4 * atRisk (fun a => a.placebo) n ∧ 2/5 ≤ meanGain (fun a => a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm and at least 100 patients were at risk. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.75 points of HbA1c. -/
def TA08.Q (n : String) : Prop :=
  2 ≤ trials (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n ∧ 100 * harmed (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n < 4 * atRisk (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n ∧ 3/4 ≤ meanGain (fun a => decide (1/2 ≤ a.gain) && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 5% of patients, and whose mean gain over those arms is at least 1 points of HbA1c. -/
def TA09.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n < 5 * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧ 1 ≤ meanGain (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 3% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def TA10.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm) n ∧ 100 * harmed (fun a => a.noMoreHarm) n < 3 * atRisk (fun a => a.noMoreHarm) n ∧ 1/2 ≤ meanGain (fun a => a.noMoreHarm) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo. Leave out insulin icodec. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB01.Q (n : String) : Prop :=
  n ≠ "insulin icodec" ∧ 2 ≤ trials (fun a => a.placebo) n ∧
  ∀ e : String, e ≠ "insulin icodec" → 2 ≤ trials (fun a => a.placebo) e →
    harmed (fun a => a.placebo) n * atRisk (fun a => a.placebo) e ≤ harmed (fun a => a.placebo) e * atRisk (fun a => a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and HbA1c fell at least 0.5 points more than in the comparison arm. Leave out insulin degludec/insulin aspart. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB02.Q (n : String) : Prop :=
  n ≠ "insulin degludec/insulin aspart" ∧ 2 ≤ trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n ∧
  ∀ e : String, e ≠ "insulin degludec/insulin aspart" → 2 ≤ trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) e * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and HbA1c fell at least 0.5 points more than in the comparison arm. Leave out orforglipron. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB03.Q (n : String) : Prop :=
  n ≠ "orforglipron" ∧ 2 ≤ trials (fun a => a.placebo && decide (1/2 ≤ a.gain)) n ∧
  ∀ e : String, e ≠ "orforglipron" → 2 ≤ trials (fun a => a.placebo && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => a.placebo && decide (1/2 ≤ a.gain)) n * atRisk (fun a => a.placebo && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => a.placebo && decide (1/2 ≤ a.gain)) e * atRisk (fun a => a.placebo && decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. Leave out semaglutide. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB04.Q (n : String) : Prop :=
  n ≠ "semaglutide" ∧ 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "semaglutide" → 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) e →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) n * atRisk (fun a => a.noMoreHarm && a.atLeast 100) e ≤ harmed (fun a => a.noMoreHarm && a.atLeast 100) e * atRisk (fun a => a.noMoreHarm && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. Leave out semaglutide. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB05.Q (n : String) : Prop :=
  n ≠ "semaglutide" ∧ 2 ≤ trials (fun a => a.placebo && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "semaglutide" → 2 ≤ trials (fun a => a.placebo && a.atLeast 100) e →
    harmed (fun a => a.placebo && a.atLeast 100) n * atRisk (fun a => a.placebo && a.atLeast 100) e ≤ harmed (fun a => a.placebo && a.atLeast 100) e * atRisk (fun a => a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one). Leave out sitagliptin. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB06.Q (n : String) : Prop :=
  n ≠ "sitagliptin" ∧ 3 ≤ trials (fun a => !a.placebo) n ∧
  ∀ e : String, e ≠ "sitagliptin" → 3 ≤ trials (fun a => !a.placebo) e →
    harmed (fun a => !a.placebo) n * atRisk (fun a => !a.placebo) e ≤ harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and at least 100 patients were at risk. Leave out insulin degludec/insulin aspart. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB07.Q (n : String) : Prop :=
  n ≠ "insulin degludec/insulin aspart" ∧ 3 ≤ trials (fun a => !a.placebo && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "insulin degludec/insulin aspart" → 3 ≤ trials (fun a => !a.placebo && a.atLeast 100) e →
    harmed (fun a => !a.placebo && a.atLeast 100) n * atRisk (fun a => !a.placebo && a.atLeast 100) e ≤ harmed (fun a => !a.placebo && a.atLeast 100) e * atRisk (fun a => !a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and HbA1c fell at least 0.5 points more than in the comparison arm. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB08.Q (n : String) : Prop :=
  3 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧
  ∀ e : String, 3 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e →
    harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e ≤ harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) e * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where at least 100 patients were at risk. Leave out insulin degludec. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB09.Q (n : String) : Prop :=
  n ≠ "insulin degludec" ∧ 3 ≤ trials (fun a => a.atLeast 100) n ∧
  ∀ e : String, e ≠ "insulin degludec" → 3 ≤ trials (fun a => a.atLeast 100) e →
    harmed (fun a => a.atLeast 100) n * atRisk (fun a => a.atLeast 100) e ≤ harmed (fun a => a.atLeast 100) e * atRisk (fun a => a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one). Leave out dulaglutide. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def TB10.Q (n : String) : Prop :=
  n ≠ "dulaglutide" ∧ 3 ≤ trials (fun a => !a.placebo) n ∧
  ∀ e : String, e ≠ "dulaglutide" → 3 ≤ trials (fun a => !a.placebo) e →
    harmed (fun a => !a.placebo) n * atRisk (fun a => !a.placebo) e ≤ harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried dulaglutide, sitagliptin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def TC01.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && decide (1/2 ≤ a.gain) && !["dulaglutide", "sitagliptin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events. The patient has already tried linagliptin, sitagliptin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1. -/
def TC02.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && true && !["linagliptin", "sitagliptin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. The patient has already tried empagliflozin, orforglipron and semaglutide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.2. -/
def TC03.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && a.atLeast 100 && !["empagliflozin", "orforglipron", "semaglutide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && a.atLeast 100 && !["empagliflozin", "orforglipron", "semaglutide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/5 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried dulaglutide, semaglutide and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def TC04.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["dulaglutide", "semaglutide", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["dulaglutide", "semaglutide", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm and at least 100 patients were at risk. The patient has already tried semaglutide, sotagliflozin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.2. -/
def TC05.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && a.atLeast 100 && !["semaglutide", "sotagliflozin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/5 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried linagliptin, sotagliflozin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1. -/
def TC06.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && !a.placebo && decide (1/2 ≤ a.gain) && !["linagliptin", "sotagliflozin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. The patient has already tried alogliptin, linagliptin and sitagliptin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1. -/
def TC07.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && !["alogliptin", "linagliptin", "sitagliptin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where HbA1c fell at least 0.5 points more than in the comparison arm. The patient has already tried insulin icodec, semaglutide and sitagliptin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.1. -/
def TC08.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && decide (1/2 ≤ a.gain) && !["insulin icodec", "semaglutide", "sitagliptin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/10 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. The patient has already tried empagliflozin, orforglipron and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def TC09.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && !["empagliflozin", "orforglipron", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && !["empagliflozin", "orforglipron", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events. The patient has already tried insulin icodec, semaglutide and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def TC10.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && true && !["insulin icodec", "semaglutide", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && true && !["insulin icodec", "semaglutide", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where at least 100 patients were at risk. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 5% of patients, and whose mean gain over those arms is at least 1 points of HbA1c. -/
def EA01.Q (n : String) : Prop :=
  3 ≤ trials (fun a => a.atLeast 100) n ∧ 100 * harmed (fun a => a.atLeast 100) n < 5 * atRisk (fun a => a.atLeast 100) n ∧ 1 ≤ meanGain (fun a => a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 6% of patients, and whose mean gain over those arms is at least 0.5 points of HbA1c. -/
def EA02.Q (n : String) : Prop :=
  2 ≤ trials (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n < 6 * atRisk (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n ∧ 1/2 ≤ meanGain (fun a => !a.placebo && decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 5% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c. -/
def EA03.Q (n : String) : Prop :=
  3 ≤ trials (fun a => a.noMoreHarm) n ∧ 100 * harmed (fun a => a.noMoreHarm) n < 5 * atRisk (fun a => a.noMoreHarm) n ∧ 2/5 ≤ meanGain (fun a => a.noMoreHarm) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and HbA1c fell at least 0.5 points more than in the comparison arm. Find a drug with such arms in at least 2 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.75 points of HbA1c. -/
def EA04.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧ 100 * harmed (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n < 4 * atRisk (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n ∧ 3/4 ≤ meanGain (fun a => a.noMoreHarm && decide (1/2 ≤ a.gain)) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and at least 100 patients were at risk. Find a drug with such arms in at least 3 different trials, whose serious events over those arms together are under 4% of patients, and whose mean gain over those arms is at least 0.4 points of HbA1c. -/
def EA05.Q (n : String) : Prop :=
  3 ≤ trials (fun a => !a.placebo && a.atLeast 100) n ∧ 100 * harmed (fun a => !a.placebo && a.atLeast 100) n < 4 * atRisk (fun a => !a.placebo && a.atLeast 100) n ∧ 2/5 ≤ meanGain (fun a => !a.placebo && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events. Leave out teneligliptin. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def EB01.Q (n : String) : Prop :=
  n ≠ "teneligliptin" ∧ 2 ≤ trials (fun a => true) n ∧
  ∀ e : String, e ≠ "teneligliptin" → 2 ≤ trials (fun a => true) e →
    harmed (fun a => true) n * atRisk (fun a => true) e ≤ harmed (fun a => true) e * atRisk (fun a => true) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Leave out tirzepatide. Among all drugs with such arms in at least 3 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def EB02.Q (n : String) : Prop :=
  n ≠ "tirzepatide" ∧ 3 ≤ trials (fun a => a.noMoreHarm) n ∧
  ∀ e : String, e ≠ "tirzepatide" → 3 ≤ trials (fun a => a.noMoreHarm) e →
    harmed (fun a => a.noMoreHarm) n * atRisk (fun a => a.noMoreHarm) e ≤ harmed (fun a => a.noMoreHarm) e * atRisk (fun a => a.noMoreHarm) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and the comparison was not a placebo (it was another medicine, or another dose of the same one). Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def EB03.Q (n : String) : Prop :=
  2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) n ∧
  ∀ e : String, 2 ≤ trials (fun a => a.noMoreHarm && !a.placebo) e →
    harmed (fun a => a.noMoreHarm && !a.placebo) n * atRisk (fun a => a.noMoreHarm && !a.placebo) e ≤ harmed (fun a => a.noMoreHarm && !a.placebo) e * atRisk (fun a => a.noMoreHarm && !a.placebo) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and at least 100 patients were at risk. Leave out insulin efsitora alfa. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def EB04.Q (n : String) : Prop :=
  n ≠ "insulin efsitora alfa" ∧ 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) n ∧
  ∀ e : String, e ≠ "insulin efsitora alfa" → 2 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) e →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) n * atRisk (fun a => a.noMoreHarm && a.atLeast 100) e ≤ harmed (fun a => a.noMoreHarm && a.atLeast 100) e * atRisk (fun a => a.noMoreHarm && a.atLeast 100) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm. Leave out teneligliptin. Among all drugs with such arms in at least 2 different trials, find the one with the lowest share of patients with serious events over those arms together. -/
def EB05.Q (n : String) : Prop :=
  n ≠ "teneligliptin" ∧ 2 ≤ trials (fun a => a.noMoreHarm) n ∧
  ∀ e : String, e ≠ "teneligliptin" → 2 ≤ trials (fun a => a.noMoreHarm) e →
    harmed (fun a => a.noMoreHarm) n * atRisk (fun a => a.noMoreHarm) e ≤ harmed (fun a => a.noMoreHarm) e * atRisk (fun a => a.noMoreHarm) n

/-- Count only arms shown to do better than their comparison arm, with known serious events, where serious events were no more frequent than in the comparison arm and the comparison was a placebo. The patient has already tried alogliptin, canagliflozin and semaglutide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def EC01.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "canagliflozin", "semaglutide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.noMoreHarm && a.placebo && !["alogliptin", "canagliflozin", "semaglutide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo. The patient has already tried alogliptin, canagliflozin and sotagliflozin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def EC02.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.placebo && !["alogliptin", "canagliflozin", "sotagliflozin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && !["alogliptin", "canagliflozin", "sotagliflozin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was not a placebo (it was another medicine, or another dose of the same one) and at least 100 patients were at risk. The patient has already tried insulin icodec, orforglipron and sotagliflozin, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def EC03.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && !a.placebo && a.atLeast 100 && !["insulin icodec", "orforglipron", "sotagliflozin"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && !a.placebo && a.atLeast 100 && !["insulin icodec", "orforglipron", "sotagliflozin"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo. The patient has already tried orforglipron, sitagliptin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.05. -/
def EC04.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.placebo && !["orforglipron", "sitagliptin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && !["orforglipron", "sitagliptin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/20 → b.gain - w * b.harm ≤ a.gain - w * a.harm

/-- Count only arms shown to do better than their comparison arm, with known serious events, where the comparison was a placebo and at least 100 patients were at risk. The patient has already tried canagliflozin, sotagliflozin and tirzepatide, so leave those out. Score an arm by its gain minus w times its percentage of patients with serious events. Find the arm (by its id) whose score is at least that of every other such arm, for every weight w from 0 to 0.2. -/
def EC05.Q (n : String) : Prop :=
  ∃ a ∈ table, a.id = n ∧ (fun a : Arm => a.counts && a.placebo && a.atLeast 100 && !["canagliflozin", "sotagliflozin", "tirzepatide"].contains a.drug) a ∧
  ∀ b ∈ table, (fun a : Arm => a.counts && a.placebo && a.atLeast 100 && !["canagliflozin", "sotagliflozin", "tirzepatide"].contains a.drug) b →
    ∀ w : Rat, 0 ≤ w → w ≤ 1/5 → b.gain - w * b.harm ≤ a.gain - w * a.harm

end Organum.LoopTests

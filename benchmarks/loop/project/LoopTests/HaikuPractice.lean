import LoopTests.All
/-! The practice questions of the Haiku comparison. -/
namespace Organum.LoopTests
open All

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HX01.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.large && r.placebo) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.large && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.large && r.placebo), 2 ≤ trials (everyRow.take 100) (fun r => r.large && r.placebo) e →
    atRisk (everyRow.take 100) (fun r => r.large && r.placebo) e ≤ atRisk (everyRow.take 100) (fun r => r.large && r.placebo) n
instance (n : String) : Decidable (HX01.Q n) := by unfold HX01.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HX02.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.noMoreHarm), 2 ≤ trials (everyRow.take 100) (fun r => r.noMoreHarm) e →
    harmed (everyRow.take 100) (fun r => r.noMoreHarm) e * atRisk (everyRow.take 100) (fun r => r.noMoreHarm) n ≤ harmed (everyRow.take 100) (fun r => r.noMoreHarm) n * atRisk (everyRow.take 100) (fun r => r.noMoreHarm) e
instance (n : String) : Decidable (HX02.Q n) := by unfold HX02.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HX03.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.didBetter) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.didBetter), 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter) e →
    harmed (everyRow.take 100) (fun r => r.didBetter) e * atRisk (everyRow.take 100) (fun r => r.didBetter) n ≤ harmed (everyRow.take 100) (fun r => r.didBetter) n * atRisk (everyRow.take 100) (fun r => r.didBetter) e
instance (n : String) : Decidable (HX03.Q n) := by unfold HX03.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HX04.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.didBetter && r.placebo) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.didBetter && r.placebo), 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter && r.placebo) e →
    harmed (everyRow.take 100) (fun r => r.didBetter && r.placebo) e * atRisk (everyRow.take 100) (fun r => r.didBetter && r.placebo) n ≤ harmed (everyRow.take 100) (fun r => r.didBetter && r.placebo) n * atRisk (everyRow.take 100) (fun r => r.didBetter && r.placebo) e
instance (n : String) : Decidable (HX04.Q n) := by unfold HX04.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HX05.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.large) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.large) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.large), 2 ≤ trials (everyRow.take 100) (fun r => r.large) e →
    harmed (everyRow.take 100) (fun r => r.large) n * atRisk (everyRow.take 100) (fun r => r.large) e ≤ harmed (everyRow.take 100) (fun r => r.large) e * atRisk (everyRow.take 100) (fun r => r.large) n
instance (n : String) : Decidable (HX05.Q n) := by unfold HX05.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HX06.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.didBetter && r.placebo) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.didBetter && r.placebo), 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter && r.placebo) e →
    harmed (everyRow.take 100) (fun r => r.didBetter && r.placebo) n * atRisk (everyRow.take 100) (fun r => r.didBetter && r.placebo) e ≤ harmed (everyRow.take 100) (fun r => r.didBetter && r.placebo) e * atRisk (everyRow.take 100) (fun r => r.didBetter && r.placebo) n
instance (n : String) : Decidable (HX06.Q n) := by unfold HX06.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HX07.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.didBetter) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.didBetter), 2 ≤ trials (everyRow.take 100) (fun r => r.didBetter) e →
    atRisk (everyRow.take 100) (fun r => r.didBetter) e ≤ atRisk (everyRow.take 100) (fun r => r.didBetter) n
instance (n : String) : Decidable (HX07.Q n) := by unfold HX07.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HX08.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.noMoreHarm), 2 ≤ trials (everyRow.take 100) (fun r => r.noMoreHarm) e →
    atRisk (everyRow.take 100) (fun r => r.noMoreHarm) e ≤ atRisk (everyRow.take 100) (fun r => r.noMoreHarm) n
instance (n : String) : Decidable (HX08.Q n) := by unfold HX08.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HX09.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.placebo) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.placebo), 2 ≤ trials (everyRow.take 100) (fun r => r.placebo) e →
    harmed (everyRow.take 100) (fun r => r.placebo) e * atRisk (everyRow.take 100) (fun r => r.placebo) n ≤ harmed (everyRow.take 100) (fun r => r.placebo) n * atRisk (everyRow.take 100) (fun r => r.placebo) e
instance (n : String) : Decidable (HX09.Q n) := by unfold HX09.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HX10.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 100) (fun r => r.placebo) ∧ 2 ≤ trials (everyRow.take 100) (fun r => r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 100) (fun r => r.placebo), 2 ≤ trials (everyRow.take 100) (fun r => r.placebo) e →
    atRisk (everyRow.take 100) (fun r => r.placebo) e ≤ atRisk (everyRow.take 100) (fun r => r.placebo) n
instance (n : String) : Decidable (HX10.Q n) := by unfold HX10.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HY01.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.large && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.large && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.large && r.noMoreHarm), 2 ≤ trials (everyRow.take 300) (fun r => r.large && r.noMoreHarm) e →
    harmed (everyRow.take 300) (fun r => r.large && r.noMoreHarm) n * atRisk (everyRow.take 300) (fun r => r.large && r.noMoreHarm) e ≤ harmed (everyRow.take 300) (fun r => r.large && r.noMoreHarm) e * atRisk (everyRow.take 300) (fun r => r.large && r.noMoreHarm) n
instance (n : String) : Decidable (HY01.Q n) := by unfold HY01.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the comparison was a placebo and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HY02.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm), 2 ≤ trials (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) e →
    harmed (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) n * atRisk (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) e ≤ harmed (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) e * atRisk (everyRow.take 300) (fun r => r.placebo && r.noMoreHarm) n
instance (n : String) : Decidable (HY02.Q n) := by unfold HY02.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and at least 100 patients were at risk and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HY03.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.didBetter && r.large && r.placebo) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter && r.large && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.didBetter && r.large && r.placebo), 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter && r.large && r.placebo) e →
    atRisk (everyRow.take 300) (fun r => r.didBetter && r.large && r.placebo) e ≤ atRisk (everyRow.take 300) (fun r => r.didBetter && r.large && r.placebo) n
instance (n : String) : Decidable (HY03.Q n) := by unfold HY03.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HY04.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.didBetter && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.didBetter && r.noMoreHarm), 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter && r.noMoreHarm) e →
    atRisk (everyRow.take 300) (fun r => r.didBetter && r.noMoreHarm) e ≤ atRisk (everyRow.take 300) (fun r => r.didBetter && r.noMoreHarm) n
instance (n : String) : Decidable (HY04.Q n) := by unfold HY04.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HY05.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.large && r.placebo) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.large && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.large && r.placebo), 2 ≤ trials (everyRow.take 300) (fun r => r.large && r.placebo) e →
    atRisk (everyRow.take 300) (fun r => r.large && r.placebo) e ≤ atRisk (everyRow.take 300) (fun r => r.large && r.placebo) n
instance (n : String) : Decidable (HY05.Q n) := by unfold HY05.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and the comparison was a placebo and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HY06.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm), 2 ≤ trials (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) e →
    harmed (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) e * atRisk (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) n ≤ harmed (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) n * atRisk (everyRow.take 300) (fun r => r.large && r.placebo && r.noMoreHarm) e
instance (n : String) : Decidable (HY06.Q n) := by unfold HY06.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HY07.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.noMoreHarm), 2 ≤ trials (everyRow.take 300) (fun r => r.noMoreHarm) e →
    harmed (everyRow.take 300) (fun r => r.noMoreHarm) e * atRisk (everyRow.take 300) (fun r => r.noMoreHarm) n ≤ harmed (everyRow.take 300) (fun r => r.noMoreHarm) n * atRisk (everyRow.take 300) (fun r => r.noMoreHarm) e
instance (n : String) : Decidable (HY07.Q n) := by unfold HY07.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HY08.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.didBetter) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.didBetter), 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter) e →
    harmed (everyRow.take 300) (fun r => r.didBetter) e * atRisk (everyRow.take 300) (fun r => r.didBetter) n ≤ harmed (everyRow.take 300) (fun r => r.didBetter) n * atRisk (everyRow.take 300) (fun r => r.didBetter) e
instance (n : String) : Decidable (HY08.Q n) := by unfold HY08.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HY09.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.didBetter && r.placebo) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.didBetter && r.placebo), 2 ≤ trials (everyRow.take 300) (fun r => r.didBetter && r.placebo) e →
    harmed (everyRow.take 300) (fun r => r.didBetter && r.placebo) e * atRisk (everyRow.take 300) (fun r => r.didBetter && r.placebo) n ≤ harmed (everyRow.take 300) (fun r => r.didBetter && r.placebo) n * atRisk (everyRow.take 300) (fun r => r.didBetter && r.placebo) e
instance (n : String) : Decidable (HY09.Q n) := by unfold HY09.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HY10.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 300) (fun r => r.large) ∧ 2 ≤ trials (everyRow.take 300) (fun r => r.large) n ∧
  ∀ e ∈ names (everyRow.take 300) (fun r => r.large), 2 ≤ trials (everyRow.take 300) (fun r => r.large) e →
    harmed (everyRow.take 300) (fun r => r.large) n * atRisk (everyRow.take 300) (fun r => r.large) e ≤ harmed (everyRow.take 300) (fun r => r.large) e * atRisk (everyRow.take 300) (fun r => r.large) n
instance (n : String) : Decidable (HY10.Q n) := by unfold HY10.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HZ01.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.large && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.large && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.large && r.noMoreHarm), 2 ≤ trials (everyRow.take 719) (fun r => r.large && r.noMoreHarm) e →
    harmed (everyRow.take 719) (fun r => r.large && r.noMoreHarm) n * atRisk (everyRow.take 719) (fun r => r.large && r.noMoreHarm) e ≤ harmed (everyRow.take 719) (fun r => r.large && r.noMoreHarm) e * atRisk (everyRow.take 719) (fun r => r.large && r.noMoreHarm) n
instance (n : String) : Decidable (HZ01.Q n) := by unfold HZ01.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and at least 100 patients were at risk and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HZ02.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.didBetter && r.large && r.placebo) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.large && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.didBetter && r.large && r.placebo), 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.large && r.placebo) e →
    atRisk (everyRow.take 719) (fun r => r.didBetter && r.large && r.placebo) e ≤ atRisk (everyRow.take 719) (fun r => r.didBetter && r.large && r.placebo) n
instance (n : String) : Decidable (HZ02.Q n) := by unfold HZ02.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HZ03.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.didBetter && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.didBetter && r.noMoreHarm), 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.noMoreHarm) e →
    atRisk (everyRow.take 719) (fun r => r.didBetter && r.noMoreHarm) e ≤ atRisk (everyRow.take 719) (fun r => r.didBetter && r.noMoreHarm) n
instance (n : String) : Decidable (HZ03.Q n) := by unfold HZ03.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the most patients at risk, over those groups together? -/
def HZ04.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.large && r.placebo) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.large && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.large && r.placebo), 2 ≤ trials (everyRow.take 719) (fun r => r.large && r.placebo) e →
    atRisk (everyRow.take 719) (fun r => r.large && r.placebo) e ≤ atRisk (everyRow.take 719) (fun r => r.large && r.placebo) n
instance (n : String) : Decidable (HZ04.Q n) := by unfold HZ04.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk and the comparison was a placebo and serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HZ05.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm), 2 ≤ trials (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) e →
    harmed (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) e * atRisk (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) n ≤ harmed (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) n * atRisk (everyRow.take 719) (fun r => r.large && r.placebo && r.noMoreHarm) e
instance (n : String) : Decidable (HZ05.Q n) := by unfold HZ05.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where serious events were no more frequent than in the comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HZ06.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.noMoreHarm) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.noMoreHarm) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.noMoreHarm), 2 ≤ trials (everyRow.take 719) (fun r => r.noMoreHarm) e →
    harmed (everyRow.take 719) (fun r => r.noMoreHarm) e * atRisk (everyRow.take 719) (fun r => r.noMoreHarm) n ≤ harmed (everyRow.take 719) (fun r => r.noMoreHarm) n * atRisk (everyRow.take 719) (fun r => r.noMoreHarm) e
instance (n : String) : Decidable (HZ06.Q n) := by unfold HZ06.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HZ07.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.didBetter) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.didBetter), 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter) e →
    harmed (everyRow.take 719) (fun r => r.didBetter) e * atRisk (everyRow.take 719) (fun r => r.didBetter) n ≤ harmed (everyRow.take 719) (fun r => r.didBetter) n * atRisk (everyRow.take 719) (fun r => r.didBetter) e
instance (n : String) : Decidable (HZ07.Q n) := by unfold HZ07.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the highest share of patients with a serious event, over those groups together? -/
def HZ08.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.didBetter && r.placebo) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.didBetter && r.placebo), 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.placebo) e →
    harmed (everyRow.take 719) (fun r => r.didBetter && r.placebo) e * atRisk (everyRow.take 719) (fun r => r.didBetter && r.placebo) n ≤ harmed (everyRow.take 719) (fun r => r.didBetter && r.placebo) n * atRisk (everyRow.take 719) (fun r => r.didBetter && r.placebo) e
instance (n : String) : Decidable (HZ08.Q n) := by unfold HZ08.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where at least 100 patients were at risk. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HZ09.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.large) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.large) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.large), 2 ≤ trials (everyRow.take 719) (fun r => r.large) e →
    harmed (everyRow.take 719) (fun r => r.large) n * atRisk (everyRow.take 719) (fun r => r.large) e ≤ harmed (everyRow.take 719) (fun r => r.large) e * atRisk (everyRow.take 719) (fun r => r.large) n
instance (n : String) : Decidable (HZ09.Q n) := by unfold HZ09.Q; infer_instance

/-- Count only the groups whose serious events and patients are known, where the group did better than its comparison group and the comparison was a placebo. Among the medicines with such groups in at least 2 different trials, which one has the lowest share of patients with a serious event, over those groups together? -/
def HZ10.Q (n : String) : Prop :=
  n ∈ names (everyRow.take 719) (fun r => r.didBetter && r.placebo) ∧ 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.placebo) n ∧
  ∀ e ∈ names (everyRow.take 719) (fun r => r.didBetter && r.placebo), 2 ≤ trials (everyRow.take 719) (fun r => r.didBetter && r.placebo) e →
    harmed (everyRow.take 719) (fun r => r.didBetter && r.placebo) n * atRisk (everyRow.take 719) (fun r => r.didBetter && r.placebo) e ≤ harmed (everyRow.take 719) (fun r => r.didBetter && r.placebo) e * atRisk (everyRow.take 719) (fun r => r.didBetter && r.placebo) n
instance (n : String) : Decidable (HZ10.Q n) := by unfold HZ10.Q; infer_instance

end Organum.LoopTests

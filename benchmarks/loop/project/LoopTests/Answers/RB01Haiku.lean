import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RB01. -/
namespace Organum.LoopTests.RB01.Haiku
/-- the drug names that occur in the records. -/
def drugNames : List String :=
  ["alogliptin", "canagliflozin", "dulaglutide", "empagliflozin", "insulin degludec",
   "insulin degludec/insulin aspart", "insulin efsitora alfa", "insulin icodec",
   "linagliptin", "orforglipron", "semaglutide", "sitagliptin", "sotagliflozin",
   "teneligliptin", "tirzepatide"]

/-- every record's drug is one of the names in `drugNames`. -/
theorem drug_in_names : ∀ a ∈ table, a.drug ∈ drugNames := by
  decide +kernel

/-- a counted arm of drug `e` lies in `table`. -/
theorem arm_in_table (P : Arm → Bool) (e : String) (a : Arm) (h : a ∈ arms P e) : a ∈ table := by
  unfold arms at h
  exact (List.mem_filter.mp h).1

/-- a counted arm of drug `e` has drug name `e`. -/
theorem drug_of_arm (P : Arm → Bool) (e : String) (a : Arm) (h : a ∈ arms P e) : a.drug = e := by
  unfold arms at h
  have h2 := (List.mem_filter.mp h).2
  simp only [Bool.and_eq_true, beq_iff_eq] at h2
  first
  | exact h2.1.1
  | exact h2.1
  | simp_all

/-- a list whose trials-count is at least 3 has an element: its trial count is 0 when empty. -/
theorem list_nonempty_of_trials (l : List Arm)
    (h : 3 ≤ (l.map (·.trial)).eraseDups.length) : ∃ a, a ∈ l := by
  cases l with
  | nil =>
    first
    | exact absurd h (by decide)
    | exact absurd h (by decide +kernel)
    | (simp at h)
  | cons a r => exact ⟨a, by simp⟩

/-- if a drug has at least 3 trials, it has some counted arm. -/
theorem trials_nonempty (P : Arm → Bool) (e : String) (h : 3 ≤ trials P e) :
    ∃ a, a ∈ arms P e := by
  unfold trials at h
  exact list_nonempty_of_trials (arms P e) h

/-- a drug with at least 3 trials (placebo, at least 100 at risk) is one of the record drugs. -/
theorem drug_named (e : String)
    (h : 3 ≤ trials (fun a => a.placebo && a.atLeast 100) e) : e ∈ drugNames := by
  obtain ⟨a, ha⟩ := trials_nonempty (fun a => a.placebo && a.atLeast 100) e h
  have hd := drug_of_arm (fun a => a.placebo && a.atLeast 100) e a ha
  rw [← hd]
  exact drug_in_names a (arm_in_table _ e a ha)

/-- linagliptin answers the question: it has the lowest serious-event share among eligible drugs. -/
theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e he hte
  have hmem := drug_named e hte
  simp [drugNames] at hmem
  rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first
    | exact absurd hte (by decide +kernel)
    | exact absurd rfl he
    | decide +kernel

end Organum.LoopTests.RB01.Haiku

/-- the answer to RB01, as the challenge states it. -/
theorem Organum.LoopTests.RB01.Haiku.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RB01.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.RB01.Haiku.claim

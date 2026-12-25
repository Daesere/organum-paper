import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge TB06. -/
namespace Organum.LoopTests.TB06.Alone
/-- a name with at least one counting trial is the drug of some row of the table. -/
theorem mem_of_trials (P : Arm → Bool) (e : String) (h : 0 < trials P e) :
    e ∈ table.map (·.drug) := by
  unfold trials at h
  cases hA : arms P e with
  | nil => rw [hA] at h; exact absurd h (by decide +kernel)
  | cons a t =>
    have ha : a ∈ arms P e := by rw [hA]; exact List.Mem.head _
    unfold arms at ha
    rw [List.mem_filter] at ha
    have h2 := ha.2
    rw [Bool.and_eq_true, Bool.and_eq_true, beq_iff_eq] at h2
    exact List.mem_map.mpr ⟨a, ha.1, h2.1.1⟩

/-- for every drug in the table, the comparison with dulaglutide holds, or the drug is excluded. -/
theorem check : (table.map (·.drug)).all (fun e => e == "sitagliptin" || decide (trials (fun a => !a.placebo) e < 3) || decide (harmed (fun a => !a.placebo) "dulaglutide" * atRisk (fun a => !a.placebo) e ≤ harmed (fun a => !a.placebo) e * atRisk (fun a => !a.placebo) "dulaglutide")) = true := by
  decide +kernel

theorem claim : Solves Q (some "dulaglutide") := by
  unfold Solves Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h3
  have hm := mem_of_trials (fun a => !a.placebo) e (by omega)
  have := List.all_eq_true.mp check e hm
  simp only [Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq] at this
  rcases this with (h | h) | h
  · exact absurd h hne
  · omega
  · exact h

end Organum.LoopTests.TB06.Alone

/-- the answer to TB06, as the challenge states it. -/
theorem Organum.LoopTests.TB06.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB06.Q (_root_.Option.some "dulaglutide") :=
  _root_.Organum.LoopTests.TB06.Alone.claim

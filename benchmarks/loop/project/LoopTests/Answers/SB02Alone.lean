import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SB02. -/
namespace Organum.LoopTests.SB02.Alone
/-- a drug with at least one trial of arms meeting P appears among the drugs of the table. -/
theorem mem_of_trials (P : Arm → Bool) (e : String) (h : trials P e ≠ 0) :
    e ∈ table.map (·.drug) := by
  revert h
  unfold trials
  cases hl : arms P e with
  | nil => intro h; exact (h rfl).elim
  | cons a l =>
    intro _
    have ha : a ∈ arms P e := by rw [hl]; exact List.mem_cons_self ..
    unfold arms at ha
    rw [List.mem_filter] at ha
    have h3 := ha.2
    have hd : a.drug = e := by
      cases hb : (a.drug == e) with
      | true => exact beq_iff_eq.mp hb
      | false => simp [hb] at h3
    exact List.mem_map.mpr ⟨a, ha.1, hd⟩

theorem claim : Solves Q (some "orforglipron") := by
  unfold Solves Q
  refine ⟨by decide, by decide +kernel, ?_⟩
  intro e he h2
  have hm := mem_of_trials (fun a => a.noMoreHarm) e (by omega)
  have key : ∀ x ∈ table.map (·.drug), x ≠ "alogliptin" →
      2 ≤ trials (fun a => a.noMoreHarm) x →
      harmed (fun a => a.noMoreHarm) "orforglipron" * atRisk (fun a => a.noMoreHarm) x ≤
        harmed (fun a => a.noMoreHarm) x * atRisk (fun a => a.noMoreHarm) "orforglipron" := by
    decide +kernel
  exact key e hm he h2

end Organum.LoopTests.SB02.Alone

/-- the answer to SB02, as the challenge states it. -/
theorem Organum.LoopTests.SB02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SB02.Q (some "orforglipron") :=
  Organum.LoopTests.SB02.Alone.claim

import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge RB02. -/
namespace Organum.LoopTests.RB02.Alone
/-- Every drug in the records with qualifying arms in at least 3 trials, other than tirzepatide, has a serious-event share no lower than linagliptin's. -/
theorem key_check : ∀ a ∈ table, a.drug ≠ "tirzepatide" →
    3 ≤ trials (fun a => a.noMoreHarm && a.atLeast 100) a.drug →
    harmed (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" * atRisk (fun a => a.noMoreHarm && a.atLeast 100) a.drug ≤
      harmed (fun a => a.noMoreHarm && a.atLeast 100) a.drug * atRisk (fun a => a.noMoreHarm && a.atLeast 100) "linagliptin" := by
  decide +kernel

theorem claim : Solves Q (some "linagliptin") := by
  show Q "linagliptin"
  unfold Q
  refine ⟨by decide +kernel, by decide +kernel, ?_⟩
  intro e hne h3
  cases hl : arms (fun a => a.noMoreHarm && a.atLeast 100) e with
  | nil =>
    rw [trials, hl] at h3
    exact absurd h3 (by decide)
  | cons a t =>
    have hmem : a ∈ arms (fun a => a.noMoreHarm && a.atLeast 100) e := by
      rw [hl]; simp
    unfold arms at hmem
    rw [List.mem_filter] at hmem
    obtain ⟨hin, hp⟩ := hmem
    have hd : a.drug = e := by
      simp only [Bool.and_eq_true, beq_iff_eq] at hp
      exact hp.1.1
    subst hd
    exact key_check a hin hne h3

end Organum.LoopTests.RB02.Alone

/-- the answer to RB02, as the challenge states it. -/
theorem Organum.LoopTests.RB02.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.RB02.Q (some "linagliptin") :=
  Organum.LoopTests.RB02.Alone.claim

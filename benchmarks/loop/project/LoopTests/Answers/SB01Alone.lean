import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge SB01. -/
namespace Organum.LoopTests.SB01.Alone
/-- every drug with counted placebo arms (≥100 at risk) in at least two trials appears among the drugs of the counted placebo arms of the table. -/
theorem mem_drug (e : String)
    (h : 2 ≤ trials (fun a => a.placebo && a.atLeast 100) e) :
    e ∈ (table.filter (fun a => a.counts && (a.placebo && a.atLeast 100))).map (·.drug) := by
  unfold trials at h
  match hA : arms (fun a => a.placebo && a.atLeast 100) e, h with
  | [], h => exact absurd h (by decide)
  | a :: t, _ =>
    have ha : a ∈ arms (fun a => a.placebo && a.atLeast 100) e := by
      rw [hA]; exact List.Mem.head _
    unfold arms at ha
    simp only [List.mem_filter, Bool.and_eq_true, beq_iff_eq] at ha
    obtain ⟨hmem, ⟨hd, hc⟩, hp⟩ := ha
    rw [List.mem_map]
    exact ⟨a, List.mem_filter.mpr ⟨hmem, by simp [hc, hp]⟩, hd⟩

theorem claim : Solves Q (some "tirzepatide") := by
  show Q "tirzepatide"
  refine ⟨by decide, by decide +kernel, ?_⟩
  intro e he h2
  have key : ∀ x ∈ (table.filter (fun a => a.counts && (a.placebo && a.atLeast 100))).map (·.drug),
      x ≠ "alogliptin" → 2 ≤ trials (fun a => a.placebo && a.atLeast 100) x →
      harmed (fun a => a.placebo && a.atLeast 100) "tirzepatide" * atRisk (fun a => a.placebo && a.atLeast 100) x
        ≤ harmed (fun a => a.placebo && a.atLeast 100) x * atRisk (fun a => a.placebo && a.atLeast 100) "tirzepatide" := by
    decide +kernel
  exact key e (mem_drug e h2) he h2

end Organum.LoopTests.SB01.Alone

/-- the answer to SB01, as the challenge states it. -/
theorem Organum.LoopTests.SB01.Alone.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.SB01.Q (some "tirzepatide") :=
  Organum.LoopTests.SB01.Alone.claim

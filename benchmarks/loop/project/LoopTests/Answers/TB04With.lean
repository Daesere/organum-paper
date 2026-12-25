import LoopTests.Words
import LoopTests.Questions
import LoopTests.Answers.EA02Earlier
import LoopTests.Answers.EA03Earlier
import LoopTests.Answers.EA04Earlier
import LoopTests.Answers.EA05Earlier
import LoopTests.Answers.EB01Earlier
import LoopTests.Answers.EB02Earlier
import LoopTests.Answers.EB03Earlier
import LoopTests.Answers.EB04Earlier
import LoopTests.Answers.EB05Earlier
import LoopTests.Answers.EC01Earlier
/-! An answer to challenge TB04. -/
namespace Organum.LoopTests.TB04.With
/-- insulin efsitora alfa has no counting arms under this condition (all its arms are not shown better). -/
theorem efsitora_zero : trials (fun a => a.noMoreHarm && a.atLeast 100) "insulin efsitora alfa" = 0 := by
  decide +kernel

theorem claim : Solves Q (some "linagliptin") := by
  have h : EB04.Q "linagliptin" := EB04.Earlier.claim
  unfold EB04.Q at h
  obtain ⟨_, h1, h2⟩ := h
  show Q "linagliptin"
  unfold Q
  refine ⟨by decide, h1, ?_⟩
  intro e he ht
  by_cases hx : e = "insulin efsitora alfa"
  · subst hx
    exfalso
    have hz := efsitora_zero
    omega
  · exact h2 e hx ht

end Organum.LoopTests.TB04.With

/-- the answer to TB04, as the challenge states it. -/
theorem Organum.LoopTests.TB04.With.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.TB04.Q (_root_.Option.some "linagliptin") :=
  _root_.Organum.LoopTests.TB04.With.claim

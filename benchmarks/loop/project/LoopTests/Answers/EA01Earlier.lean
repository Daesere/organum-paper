import LoopTests.Words
import LoopTests.Questions
/-! An answer to challenge EA01. -/
namespace Organum.LoopTests.EA01.Earlier
/-- orforglipron has qualifying arms in at least 3 different trials (it has 4). -/
theorem orfor_trials : 3 ≤ trials (fun a => a.atLeast 100) "orforglipron" := by
  decide +kernel

/-- orforglipron's serious events over the qualifying arms are under 5% of patients at risk (98 of 1971). -/
theorem orfor_harm :
    100 * harmed (fun a => a.atLeast 100) "orforglipron" < 5 * atRisk (fun a => a.atLeast 100) "orforglipron" := by
  decide +kernel

/-- orforglipron's mean gain over the qualifying arms is at least 1 (10.34 / 10). -/
theorem orfor_gain : 1 ≤ meanGain (fun a => a.atLeast 100) "orforglipron" := by
  decide +kernel

theorem claim : Solves Q (some "orforglipron") := by
  show Q "orforglipron"
  exact ⟨orfor_trials, orfor_harm, orfor_gain⟩

end Organum.LoopTests.EA01.Earlier

/-- the answer to EA01, as the challenge states it. -/
theorem Organum.LoopTests.EA01.Earlier.certified : _root_.Organum.LoopTests.Solves _root_.Organum.LoopTests.EA01.Q (_root_.Option.some "orforglipron") :=
  _root_.Organum.LoopTests.EA01.Earlier.claim

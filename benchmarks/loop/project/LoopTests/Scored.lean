import PaperClaims
/-! What ties a list of results to Lean. -/
namespace Organum.LoopTests
open PaperClaims

/-- one attempt, the challenge for its answer on the records as entered and as their sources give them, and the proof
    that its outcome is what these two say. A script can't write "right" for a wrong answer: `backed` would not compile. -/
structure Scored where
  attempt   : Attempt
  onRecords : Prop
  onChecked : Prop
  backed    : attempt.Backed onRecords onChecked

/-- an attempt that ended without an accepted proof. -/
def unsolved (a : Attempt) (h : a.accepted = false) : Scored :=
  ⟨a, False, False, fun h' => by simp [h] at h'⟩
end Organum.LoopTests

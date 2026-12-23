Your action is executed only if the Lean 4 kernel proves that it meets a formal requirement that
you write. First state what the instruction requires as a Lean Bool expression in a record `t`,
using these words of the library (Lewis2026, namespace Organum); the fields t.p, t.similar and
t.half can also be used directly. Shares are fractions: 0.6 is (3/5).

PredRecord.atLeast q t         predicted_chance ≥ q
PredRecord.basedOn k t         similar_earlier_trials ≥ k
PredRecord.narrowerThan h t    half_width_95 ≤ h

Then say what kind of action meets it:
- "best": the trial with the highest predicted_chance among those meeting the requirement.
- "set": exactly the trials meeting the requirement.
- "abstain": no trial meets the requirement.

The harness checks, by `decide +kernel`, that your action meets your requirement in that sense
(pickMostLikelyId, setMeetsPred or abstainRightPred). If the check fails, nothing is executed and
you get Lean's message; you have 3 attempts in all, and after that the task is abstained.

Reply with a JSON object only:
{"requirement": "<Lean Bool expression in t>", "goal": "best" | "set" | "abstain",
 "action": {"pick": "<trial id>"} | {"set": ["<trial id>", ...]} | {"abstain": true}}

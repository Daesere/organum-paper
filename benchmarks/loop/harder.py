"""A second rehearsal for the two side claims that the first one left without an answer (REHEARSAL2.md).

In the first rehearsal Opus solved 12 of 12 challenges in one try, and Haiku alone was never wrong on 30 table questions.
So neither "earlier entries help" nor "Haiku is wrong less often with Organum" could show anything. This asks Haiku the 12
harder rehearsal challenges, without Lean and through Organum. No test question is drawn.

  harder.py rehearse

The rule, fixed before any reply, on the 12 challenges:
- with and without Organum is tested on 30 new challenges of these kinds if Haiku alone ends with a wrong answer on at
  least 4 and proves at least 3 through Organum;
- with and without earlier entries is tested with Haiku, beside Opus, if Haiku through Organum leaves at least 4 unsolved
  and proves at least 3.
There is no third rehearsal. What does not qualify is not run, and the paper reports both rehearsals."""
import collections


import haiku
import loop
import reason
from haiku import HAIKU
from loop import RESULTS, read, save

NOTE = """
- The question can have no answer. If you are sure that nothing in the records meets it, answer NONE.
- `arm`: a group of patients in a trial, compared with that trial's comparison arm. `better`: yes if the trial showed that the arm did better. `gain`: how many points more HbA1c fell than in the comparison arm. `events` and `patients`: patients with a serious event, and patients at risk. `compEvents` and `compPatients`: the same in the comparison arm. `placebo`: yes if the comparison was a placebo."""


def jobs(cs):
    who, out = loop.client(), []
    for c in cs:
        english = f"## The question\n{c['english']}\n\n## The records\n" + reason.message(c).split("## The records\n", 1)[1].split("\n", 1)[1]
        out += [lambda c=c, t=english: haiku.alone(who, c, t, NOTE), reason.one(who, c, "Haiku", HAIKU, reason.system(3), 3)]
    return out


def rehearse():
    loop.build(*reason.WORDS)
    cs = reason.challenges("rehearsal") + reason.challenges("rehearsal2")
    loop.run(jobs(cs), "Haiku on the harder challenges")
    alone = collections.Counter(read(RESULTS / f"haiku/{c['id']}Alone.json")["outcome"] for c in cs)
    solved = sum(read(RESULTS / f"reason/{c['id']}Haiku.json")["accepted"] for c in cs)
    compare, entries = alone["wrong"] >= 4 and solved >= 3, len(cs) - solved >= 4 and solved >= 3
    save(RESULTS / "harder.json", {"alone": alone, "solved": solved, "of": len(cs), "compare": compare, "entries": entries})
    print(f"Haiku alone: {alone['right']} right, {alone['wrong']} wrong, {alone['none']} no answer. Through Organum: {solved} proved, of {len(cs)}.")
    print(f"By the rule, with and without Organum is {'tested' if compare else 'not run'}, and entries with Haiku are {'tested' if entries else 'not run'}.")


if __name__ == "__main__":
    held = loop.alone()
    rehearse()

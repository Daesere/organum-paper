# Treatment plans: the third search for questions that Haiku gets wrong alone

A side test about one model, Claude Haiku 5.5. It asks whether checking answers in Lean leaves fewer wrong answers and more right ones. Two rehearsals in `../loop` found no question that Haiku got wrong (42 questions in all), so nothing could be compared. Thomas asked for one more search, with questions whose difficulty is calculated from the steps and branches of the reasoning.

This folder has its own questions, records, lock and results. It changes nothing in `../loop`, and only imports `loop.py` from it.

**The question.** 20 treatments from rheumatoid arthritis trials. Give a plan: what first, and what next in every case. No medicine twice, nothing that causes a side effect already seen, and limits on serious risk and weeks. The share of patients left without improvement must stay under a target. It is a planning problem on real records, not medical advice.

**The level** is calculated from the easiest plan that meets the target: the fewest steps in a row that any plan needs, and with that many steps, the fewest situations in which it must decide. `solve.py` finds that plan, and Lean confirms the two numbers for it. That no plan needs less is the program's finding, not Lean's.

| Level | Steps in a row | Situations |
|---|---|---|
| 1 | 3 | 3 or 4 |
| 2 | 4 | 5 to 7 |
| 3 | 5 | 8 to 12 |
| 4 | 6 or more | 13 or more |

A question is kept only if ten simple rules all miss its target. This uses no reply from any model.

**The rule, fixed before any reply.** The lowest level where Haiku alone ends with a wrong plan on at least 4 of 10 practice questions and at least 3 of 10 are proved through Organum. Then 30 new questions of that level are the test. If no level qualifies, there is no test and the search ends. The paper reports all three searches.

A reply that can't be read, or says UNKNOWN, counts as no answer, not as a wrong one. The report also counts why plans were wrong, so that a slip in form can be told from a mistake in planning.

## Steps

`./start.sh practice`, then only if a level qualifies: `draw`, `certify` (after a person has read `PLANS.md`), `test`, `score`. Each step can be stopped and started again with the same command. It uses the pinned `claude` 2.1.353 on the subscription and stops by itself at $30.

`python3 test_plans.py` checks the program, and `LOOP_FAKE=test_plans PYTHONPATH=. ./start.sh practice` runs a step with made-up replies. Do that in a copy, because it draws questions.

## Limits

- The trials don't say how well a treatment works after another has failed. The question assumes that the shares stay the same.
- A side effect counts only if the trial posted it for at least 5 in 100 patients, and only eight common ones are used.
- Serious events are those the trial posted, which can cover a longer time than the weeks shown.
- The 63 records were made by a program and have not been checked against their sources by a person.
- Haiku has no code. With code, a small program finds the plan.
- Questions where simple rules work were removed on purpose, so these are harder than usual ones.

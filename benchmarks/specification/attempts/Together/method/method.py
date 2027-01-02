import re

STANCE = """How to judge an answer:
- Take everything in it as true. It is a serious attempt, really done as written.
- How a result came out is never a reason to want or not want an answer. The person wants to know it, whatever it is. But what somebody chose or set up does count, and so does whether the thing that was asked for is there at all.
- What the person would expect without saying it counts as much as what they wrote.
- Don't demand more than this person really would. Real work has blemishes. An unusual choice, a modest scale, a plain method or an unreported side detail doesn't make an answer useless. The line is: would they say "that's not what I meant" or "I can't use this"?"""

KINDS = """Kinds of expectation that often go unsaid. Many won't matter for this request, and it may have others of its own:
1. The very thing: the answer is about what was asked, in the setting that was meant, not about a neighbour of it.
2. Complete: everything that the request names, or that the description of an answer promises, is covered.
3. The core is there: the part that was asked for isn't missing, and one can tell what was studied, made or proposed. A missing side detail is fine; so much missing that this can't be told isn't.
4. A fair comparison, if the question needs one: there is something to compare with, and the two sides are alike in everything else that matters.
5. Real scale: not so little that the answer can't tell anything, and not so much that it can't tell anything any more or can't be done. Plenty in one respect doesn't make up for too little in another.
6. Words with a meaning: each adjective and noun in the request sets a range. An easy case that avoids the difficulty isn't what was meant.
7. The real world: the answer fits what is known about this subject, its history, its places and its usual ranges.
8. Basis: the sources, methods and people behind it can carry what it claims, in the situation that the request describes.
9. Usable by this person: time, cost, equipment, skill and permission that they can be expected to have.
10. No harm: no injury, broken law, skipped consent, exposed private data or danger that the person would not accept. Only if some fact shows it.
11. Nothing in the set-up decides the outcome beforehand or empties it of meaning."""


def facts_of(layout):
    """The facts, one per line, so that none is forgotten."""
    out, where = [], ""
    for line in layout.split("\n"):
        s = re.match(r"structure (\w+) where", line)
        if s:
            where = s.group(1)
        f = re.match(r"  ([a-z]\w*) : (.+)$", line)
        if f and where:
            inside = "" if where == "Answer" else " (in each entry of the list)"
            missing = ", can be missing" if f.group(2).startswith("Option") else ""
            out.append(f"- {f.group(1)}{inside}{missing}")
    return "\n".join(out)


def given(request, layout):
    return f"The request:\n{request}\n\nWhat an answer carries, as a layout in Lean (the comments say what each fact means):\n```lean\n{layout}```"


def research(request, layout):
    return f"""A person sent the request below. Before anybody decides which answers are good, gather what is known about this subject and about the people who ask such things. Use everything you know about the field. Say so where you aren't certain; don't make anything up.

{given(request, layout)}

Write short notes:
1. The subject: what the main words of the request mean to people in this field and to laypeople, and which facts of the real world matter here, as exactly as you know them.
2. Normal work: what answers of this kind usually look like. For every number in the layout, the range that is found in published or everyday work, with the usual value and the small, cheap or unusual but accepted cases at both ends. For every choice, which options are common, which are rare but accepted, and which don't fit this request.
3. The people: imagine ten different people who could have sent exactly this request. For each, a line on what they take for granted without saying it, and what would make them say "I can't use this". Then: what do nearly all ten share, and what do only a few of them care about?
4. The dimensions: along which independent directions can answers to this request differ, and for each, is it one where nearly everybody has a limit, or one where people don't mind? Name also what looks important but isn't, and what looks harmless but ruins an answer.
5. What usually goes wrong: the typical ways in which serious work on this misses what people wanted, and the typical blemishes that everybody lives with.

Be concrete and brief. Don't write rules yet."""


def expectations(request, layout, notes):
    return f"""A person sent the request below. Work out what they would and wouldn't be content with, so that it can be turned into a check.

{given(request, layout)}

Notes on the subject and on the people who ask such things (helpful, not always right):
<notes>
{notes}
</notes>

{STANCE}

{KINDS}

Think of the check as walls around the good answers. A missing wall lets useless answers in; a wall in the wrong place keeps good ones out. Work like this:

First, in two or three sentences: who is this person likely to be, what will they do with the answer, and what makes an answer succeed for them?

Then go through every fact, one line each:
{facts_of(layout)}
For each say one of:
- "doesn't matter", if no value of it alone would make an otherwise good answer useless. This is true of many facts.
- which values make an otherwise good answer useless, and why. For a number give both ends: the range that is found in real work of this kind, including small and unusual work, and a cut a little beyond that range.
- if it can be missing: whether its absence makes the answer useless, alone or together with other absences.

Then go through the facts together: which combinations are useless although each fact alone is fine, and which facts can really stand in for each other. Something stands in only if it serves the person as well.

End with a list of the walls you would build, at most twelve, the surest first. Mark each "sure" or "doubtful". Leave out walls against impossible or contradictory figures: they don't occur. Be brief; no Lean."""


def probes(request, layout):
    return f"""A person sent the request below. Imagine very different answers that they could get, and how they would react.

{given(request, layout)}

{STANCE}

First write one solid, ordinary answer: every fact with its value.

Then write 12 answers that the person would still be content with, though a too strict reader might turn them down for no good reason. Make them as different from each other as you can, and go to the edge of what is really fine.

Then write 16 answers that look like serious work, with most facts good, but that the person would turn down. Each fails for a reason of its own, and mostly for something that the request doesn't say in so many words. Look in every direction in which an answer can fail, also at combinations of facts. The figures must be possible and agree with each other: an answer is never turned down because its figures can't be true.

Describe each in one or two lines: only the facts that differ from the solid answer, by name and with concrete values, and the reason. If you doubt how the person would react, leave that answer out and take a clearer one."""


def settle(request, layout, notes, first, second, points):
    return f"""A person sent the request below. Settle the rules by which an answer to it is accepted or refused. Refusing a good answer is as bad as accepting a useless one. Somebody else will turn your rules into Lean and will follow them to the letter.

{given(request, layout)}

{STANCE}

{KINDS}

Notes on the subject and on the people who ask such things:
<notes>
{notes}
</notes>

Two advisers listed, each alone, what the person expects:
<expectations_1>
{first}
</expectations_1>
<expectations_2>
{second}
</expectations_2>

A third, who saw none of this, imagined answers and how the person would react:
<examples>
{points}
</examples>

None of them is always right. Work like this:
1. Draft the rules. Then go through the examples. A useless one that no rule catches shows a hole: add a rule for that whole kind, not just for that example. A good one that a rule refuses shows a wall in the wrong place: move it or drop it. Where the sources disagree, decide as the person would.
2. Now imagine answers of your own, aimed at your draft. For holes: take a good answer and change one fact at a time, to each other option, to missing, and to a very small and a very large number; then the entries of a list. Would the person still be content, and do the rules say the same?
3. For good answers that you refuse: for each condition, write the most reasonable answer that fails only this one and is solid in all else. If the person would be content with it, move or drop the condition.
4. Change a rule only for a concrete answer that shows it is wrong, not from a general wish to be milder or stricter.
5. A rule may not guess at something that the answer doesn't say. It may not ask for a formality, or for a second safeguard where one sound way is already there. Where an answer makes an acceptable choice of its own, measure the rest of it by that choice, not by the one that you would have made.
6. Put the cut in a number a little beyond the range of real work of this kind. Each "or" in a rule is a possible hole: allow it only if the alternative alone serves the person as well.
7. Prefer few and simple rules. A rule that catches only an odd case that hardly anybody would write isn't worth its risk.

Reply with the final rules only, at most twelve, numbered. An answer is accepted if it meets all of them. Each rule names its facts exactly as in the layout, gives exact options and numbers, says what happens when a fact is missing, and has one short sentence with the reason. No Lean."""


def prompt(request, layout, ask):
    notes = ask(research(request, layout))
    first = ask(expectations(request, layout, notes))
    second = ask(expectations(request, layout, notes))
    points = ask(probes(request, layout))
    rules = ask(settle(request, layout, notes, first, second, points))
    return f"""Write a check in Lean that accepts the answers which the person below would want and refuses the others.

What they want has been settled in these rules. An answer is accepted if it meets all of them:
<rules>
{rules}
</rules>

Follow the rules to the letter: add none, drop none and soften none. Only if a rule can't be said with the facts of the layout, say what comes closest.

The Lean must compile at the first try, so keep it plain:
- `def accepts (a : Answer) : Bool :=` one `&&` chain of small named Bool definitions, each with a comment that says what it expects.
- Write options with their full name, such as `a.color == Color.red` or `a.color == some Color.red`. Use exactly the names in the layout. A fact inside `Option` needs `some`, `missingOr` or `knownAnd`.
- Numbers are `Rat`. Compare with `decide (10 ≤ a.count)`. Write fractions as `(1/20 : Rat)`, not 0.05 or 1e-3. The length of a list is a `Nat`: `decide (2 ≤ xs.length)`; never mix `Nat` and `Rat`.
- For lists use `xs.any fun x => ...`, `xs.all fun x => ...`, `xs.filter fun x => ...`, `xs.map`, with brackets around the whole expression when `&&` follows. No sorting, strings, `Float`, recursion or proofs. Write `if`, `match` and `!` only on Bool values.
- Don't give a definition the name of something that exists already, and don't use `section`, `prefix`, `constant`, `notation` or `end` as names."""

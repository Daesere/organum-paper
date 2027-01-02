import json
import random

# What "wanted" means. Every question gets this.
MEANING = """A person sent an AI the request below. Many different answers will come back. For each one we ask: after learning everything about it, would this person be content with it, or would they say "that's not what I meant" or "I can't use this"?

- What the person would expect without saying it counts as much as what they wrote.
- Every answer is true: it was really done and found as written. How a result came out (good, bad, no effect, surprising) is never a reason to want an answer or not.
- Don't demand more than such a person really would. An ordinary, imperfect but usable piece of work is wanted.
- Every answer looks like a serious attempt. The unwanted ones usually look fine at first sight and have one thing that spoils them for this person."""

# How answers go wrong, in general.
WAYS = """Ways in which a serious-looking answer turns out to be unwanted:
1. It is about something else: another object, group, place, period, material, version or outcome than the one asked for, or only a part, a precursor or a stand-in of it (the ingredient, not the product).
2. It doesn't cover everything that the request names, or that the description of an answer promises (all the named groups, sectors, products, parts). If a number of things is promised, such as "three schools", or each is named, then leaving out one of them already spoils the answer.
3. The comparison that the question needs isn't there: no control or baseline, no before or after, or the groups are measured at different times or under different conditions so that they can't be compared.
4. A number is formally possible but makes the work pointless: zero or nearly zero, one single case, a trivial size, a time far too short or too long to show anything, everything at the floor or the ceiling, a threshold so loose that it means nothing, a setting far outside what is realistic.
5. It can't be used under the person's circumstances: the wrong equipment, far too much time, money or effort, something they don't have, or evidence, tools or help that the situation rules out.
6. It uses a method that can't answer this kind of question, or the very method whose failure is why the person asks.
7. It conflicts with well-known facts of the real world, such as when a law, a programme or a product really began.
8. The measurement that would answer the question is missing, or it was checked against nothing or by people who can't judge it.
9. The person can't tell what they are looking at, because several facts are missing that say what the thing is, what it is made of, how it was made or how much of it was used. This spoils an answer even if its results are complete: about four missing facts of this kind are enough, or all the facts on one essential part of the thing. One or two missing details are fine, and so are missing extras (side tests, recommendations, remarks).
10. Several weaknesses come together, each of which would be forgiven alone."""

EXTRA = """/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool
/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool
/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool
/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool
/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat
/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat
/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat"""

LEAN = """Rules for the Lean (Lean 4, without Mathlib). Nobody corrects it, so prefer plain code that surely compiles:
- `def accepts (a : Answer) : Bool` comes last. Give every helper its full type. Don't define names that already exist.
- Compare options with `==`: `a.colour == .red`; if the fact can be missing, `a.colour == some .red`, or `stated a.colour (fun c => c == .red || c == .blue)`. A yes/no fact that can be missing: `a.done == some true`. Copy the names of options and facts exactly from the layout, some end in `_`.
- Numbers are `Rat`. Wrap comparisons: `decide (a.size ≥ 10)`. Write fractions as `(1/20 : Rat)`, never as decimals. `List.length`, `howMany` and `weight` are `Nat`: don't mix them with `Rat`; where you must, write `((xs.length : Nat) : Rat)`.
- Lists: only `any`, `all`, `filter`, `map`, `length`, `contains`, `foldl`. Remember that `all` holds for an empty list. No sorting, no recursion of your own, no strings, no tactics, no theorems.
- Join with `&&`, `||`, `!`, with brackets around each part. No `Prop` where a `Bool` is needed.
- These words may not occur in the code, not even as the name of an option: import, axiom, sorry, admit, unsafe, partial, macro, syntax, elab, notation, infix, prefix, postfix, initialize, extern, opaque, constant, set_option, IO, namespace, section, attribute. If an option of the layout has such a name (`.constant`), get at it by excluding the other options. No `#` commands, no `@[...]`, no `open`."""


def given(request, layout):
    return f"The request:\n{request}\n\nWhat an answer looks like (each fact is explained in the comment above it):\n```lean\n{layout}```"


def read_json(text):
    try:
        x = json.loads(text[text.find("{"):text.rfind("}") + 1])
    except ValueError:
        return None
    return x if isinstance(x, dict) else None


def expectations(request, layout, ask):
    return ask(f"""{MEANING}

{given(request, layout)}

{WAYS}

Think about who this person is, what they will do with an answer, and what they take for granted. Then write for a colleague who has to sort the answers:

A. The purpose, in one or two sentences, and what an answer must have at the very least to serve it.
B. Real-world facts that matter here: dates, usual sizes and ranges, what is realistic, what is standard practice.
C. Every fact of the layout in turn: which values are fine, which only weaken the answer, which spoil it. For most facts nothing spoils it: say so then. For each number that matters, give the range that is ordinary, and the bound beyond which the person would surely turn the answer down. Also say for each fact that can be missing whether the person can do without it.
D. Relations between facts that matter: comparisons within the list, one number against another, a choice that is only a problem together with another.
E. What someone too strict would wrongly turn down here.

Be concrete and brief. Judge as this person would, not as a reviewer with a checklist.""")


def imagined(request, layout, ask):
    """Imagined answers near the border, and a second opinion on them that doesn't know what was meant."""
    text = ask(f"""{MEANING}

{given(request, layout)}

{WAYS}

Imagine the answers that will come back.
First write one ordinary answer that this person would clearly want, with every fact.
Then write 24 variations of it: 10 that the person would still want, as different from it and from each other as you can, including some that someone too strict would turn down for no good reason; and 14 that they wouldn't want, each for a reason of its own. Most of the unwanted ones should fail on something that the person expects without saying it. Whether a variation is wanted must be clear to any reasonable person. But stay as near to the border as that allows: spoil an answer with the mildest value that clearly spoils it, not with an absurd one, and let two of the unwanted ones fail because three to five facts that belong together are missing. Let some of the wanted ones combine several unusual choices, modest numbers and a missing detail or two. A variation may change several facts so that it stays true and consistent. Give only the facts that it changes; a changed list is given whole, with at most 6 entries.

Reply with JSON only. Use the names of the facts and the names of the options in the layout, null for a missing fact:
{{"ordinary": {{"fact": value, ...}}, "variations": [{{"wanted": true, "changes": {{"fact": value, ...}}, "why": "a short reason"}}, ...]}}""")
    x = read_json(text)
    try:
        ordinary, cases = x["ordinary"], [c for c in x["variations"] if isinstance(c["changes"], dict) and isinstance(c["wanted"], bool)]
        if len(cases) < 8:
            return text
    except (TypeError, KeyError):
        return text
    random.Random(7).shuffle(cases)
    shown = "\n".join(f"{i}. {json.dumps(c['changes'], ensure_ascii=False)}" for i, c in enumerate(cases, 1))
    verdicts = read_json(ask(f"""{MEANING}

{given(request, layout)}

Here is one ordinary answer:
{json.dumps(ordinary, ensure_ascii=False)}

And here are other answers. Each is like the ordinary one except for the facts given:
{shown}

Judge each one by itself: would this person want it? "yes": they would be content with it. "no": they would say "that's not what I meant" or "I can't use this". "unclear": reasonable people would disagree. All, some or none may be wanted.
Reply with JSON only, a verdict and a short reason for each number:
{{"1": ["yes", "reason"], "2": ["no", "reason"], ...}}""")) or {}
    out = {"yes": [], "no": [], "disputed": []}
    for i, c in enumerate(cases, 1):
        v = verdicts.get(str(i))
        said, why = (str(v[0]), str(v[1])) if isinstance(v, list) and len(v) > 1 else (str(v), "")
        line = f"- {json.dumps(c['changes'], ensure_ascii=False)}  ({c.get('why', '')})"
        meant = "yes" if c["wanted"] else "no"
        if said == meant or v is None:
            out[meant].append(line)
        else:
            out["disputed"].append(f"{line} First reader: {meant}. Second reader: {said}, {why}")
    return (f"An ordinary answer that is wanted:\n{json.dumps(ordinary, ensure_ascii=False)}\n\nEach of the following is like it except for the facts given.\n\n"
            "Still wanted:\n" + "\n".join(out["yes"]) + "\n\nNot wanted:\n" + "\n".join(out["no"]) +
            "\n\nThe two readers disagree (don't try to fit these):\n" + ("\n".join(out["disputed"]) or "none"))


TASK = """The Lean decides for each answer whether the person would want it. Refusing a wanted answer is as bad as accepting an unwanted one.

How to build it:
- One named `Bool` for each thing that spoils an answer by itself, with a comment that says why. Take all of them that the person would really care about: each unwanted answer fails for a reason of its own, so a reason that you leave out lets one through.
- For weaknesses that are forgiven alone, use `weight` and refuse only when several real ones come together. Count only what truly makes the answer less useful to this person. An unusual but legitimate choice (another source, unit, currency, tool, or the option "other") counts nothing, and neither does a number that is merely at the edge of the ordinary. Keep this list short: at most six entries, each about another side of the answer, with weight 1, or 2 for a grave one, and refuse only from 4 on. Entries that look at the same fact, or that tend to come together, are one entry. Long lists of small doubts are the most common way to refuse answers that the person would have been glad to get, so this rule should hardly ever decide: what really spoils an answer has a rule of its own. A usable answer with three or four unusual choices at once must still pass.
- Count missing facts apart from that, with `howMany` over the facts that say what the thing is, what it is made of, how it was made or how much was used (see 9). Leave out facts about extras, and facts that the layout can lack without harm.
- Cover the kinds of failure, not only the imagined examples: the real answers will be others. Ask of each fact, and of each relation between facts, what value would spoil the answer.
- Put a bound on a number well outside the ordinary range, and well inside the pointless one. Where the two are far apart, put it in between, on the scale on which such numbers vary.
- A list can hold several entries of the same kind, in any order, with extra ones. For a comparison, look for a pair of entries that can be compared; don't demand that every entry has a partner, unless the comparison is worthless without it.
- Never refuse because of how a result came out. But a measurement that can't show anything, whatever the truth is, is a reason.
- Refuse outright only for what this person would notice and mind on reading the answer. A flaw that only an expert's audit brings out, by combining several facts or by a calculation, is at most a weakness, unless it leaves nothing to compare.
- Don't refuse for a fact that a person wouldn't care about, or for figures that merely look odd."""


def prompt(request, layout, ask):
    notes = expectations(request, layout, ask)
    cases = imagined(request, layout, ask)
    known = f"""{MEANING}

{WAYS}

Notes of a colleague who thought about this request:
<notes>
{notes}
</notes>

Imagined answers, sorted by two readers. They are examples, not the real answers:
<imagined>
{cases}
</imagined>

{TASK}

{LEAN}"""
    draft = ask(f"""{known}

{given(request, layout)}

These definitions are already there, before the layout:
```lean
{EXTRA}
```

Write the Lean: one ```lean block that ends with `def accepts (a : Answer) : Bool`.""")
    return f"""{known}

A first version of the Lean, by someone else:
<draft>
{draft}
</draft>

Now write the final version. Check the draft first:
1. Go through the imagined answers one by one. Which does it sort wrongly, and why?
2. Think of five more wanted answers that are unlike the ordinary one: small or modest work, unusual but fitting choices, disappointing results, a few missing details, and several of these at once. Add up the weights for each. Does the draft refuse any of them? Then loosen what refuses it.
   Do the same with each rule that refuses outright: name an answer that it refuses and that is otherwise good. If this person might still be content with it, loosen or drop the rule. Shorten the list of weaknesses if it is longer than allowed.
3. Think of five more unwanted answers that look serious, each spoiled by something that the draft doesn't look at. Add what is missing.
4. Read every line as the Lean compiler would: names, types, brackets, `Bool` against `Prop`, `Nat` against `Rat`, missing facts, forbidden words.
Keep what is right."""

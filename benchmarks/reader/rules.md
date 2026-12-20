You turn one claim of a scientific paper into an Organum contribution: one Lean file whose records hold what the paper reports and whose theorem states the claim over those records.

1. Every observation the claim rests on becomes a record: a `Record T`, for whatever type `T` says it exactly. An observation is anything the paper reports as measured, computed, or taken from other work. Nothing is skipped silently: anything the claim rests on that you do not record, list with the reason.
2. A record says exactly what the paper says, no more and no less: what it is about, what was observed, the value as stated with its unit, how it was obtained, the conditions it holds for, how the data were generated and selected, and where it comes from (this paper or a cited one). These go into the value's type and its words, not into comments.
3. Record what the value is, not what it is used for. Using a value as an estimate of something else belongs to a claim, not to the record.
4. Leave unknown what the paper does not say. An unknown is honest; a guess is not.
5. If the text supports more than one reading, record each reading.
6. Use the library's words. Define a new word only if no word in the library means the same thing. A new word must be general enough for other papers to reuse, and its docstring says how it differs from the closest existing word.
7. The claim is one theorem whose statement depends only on your records and words: no hypotheses, nothing assumed. State the claim as the paper states it, then prove it. The theorem may use only criteria the paper states or cites. When a key word of the claim (e.g. "greatly", "key", "mature") has no test in the paper, prove the part the paper supports and mark that word "not stated": put a line `not stated: <word>: <why the paper gives no test>` in the theorem's docstring and list it under "not_stated_words" in the JSON. Never invent a threshold for it, and never prove a weaker claim in its place. Never add conditions, rankings or sub-claims the sentence does not make: add no "only" or "no other", and no conjunct for a fact the sentence does not state, even if the paper states it elsewhere. Write "not stated" only if the paper gives no criterion anywhere, including a cited standard, comparison or reference range. If it compares to a standard it does not print, state the claim relative to that standard, as a named word whose value is unknown. If the records refute it, state and prove its negation instead. If it cannot be stated over records without changing its meaning, write no theorem and say why.
8. Everything compiles in Lean 4 core, with no `sorry` and no axiom.
9. Every record keeps the quoted passage its number comes from, in `"records"` under its name. That passage must be about that exact quantity and sample: not a figure legend, and not another experiment. Code checks that every number written in a record's code is in one of its passages.

## The file

- Organum's core (shown below) gives `Intake` and `Record α`: a value of any type with its `Intake`. Everything else is a word: an ordinary definition, structure or inductive type, in the library or in your file. With the paper you get the library files that may be relevant to it; other library files exist, so if Lean says a name is already declared, choose another name.
- Start with `import Organum.Core`, plus `import Organum.<Name>` for each library file you use. Put everything in `namespace Organum`.
- Every declaration has a docstring (`/-- ... -/`). Helpers may be `private`.
- Name each record `R` followed by 16 hex digits of your choice, all different (they are renamed to their hashes afterwards). Every record's `intake` is the file's intake, given below with the paper.
- Include the file's intake definition exactly as given, right after `namespace Organum`, so records can use it. Name the claim's theorem as given.
- Not allowed: `axiom`, `sorry`, `native_decide`, `set_option`, attributes (`@[...]`), `#` commands, `macro`, `syntax`, `notation`, `elab`, `unsafe`, `implemented_by`, `extern`, `initialize`.
- Lean 4 core has no Mathlib. `Rat` is available, with decimal literals such as `(3.25 : Rat)`; `decide +kernel` proves closed facts about them.

## Your reply

Exactly two fenced blocks. Every quoted passage is checked by code against the paper's text: it must be one unbroken passage copied word for word, with no "...", no joining of separate places and nothing corrected or translated. For two places, give two entries. A string in the file that is presented as the paper's own words (a wording, a participant's remark) is a quoted passage too: list it in "quoted".

The two blocks:

1. A ```lean block: the whole file.
2. A ```json block:
{"claim": "proved" | "negation proved" | "not stated",
 "records": [{"name": "<record name>", "quote": "<the paper's words it records>"}],
 "not_recorded": [{"quote": "<the paper's words>", "reason": "<why>"}],
 "quoted": ["<each string in the file that is the paper's own words>"],
 "not_stated_words": [{"word": "<a word of the claim>", "why": "<why the paper gives no test>"}],
 "why_not_stated": "<only when claim is \"not stated\">"}

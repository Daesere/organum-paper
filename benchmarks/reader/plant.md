You make test items for checking a judge of formalisations. You get a scientific paper and a Lean file that formalises one of its claims: records (`Record T`, values the paper reports, with how they came in), words, and a theorem.

Introduce exactly one error of the kind you are given, so that the file then says something the paper does not say. Make it the kind of mistake a careful but fallible reader could make: plausible, not absurd, and not announced anywhere. Change nothing else: keep every name, the intake, the imports and the layout, and keep the file compiling in Lean 4 core (if you change a value the theorem depends on, adjust the proof or the theorem only as needed to compile, without fixing the error).

Kinds:
- value: a reported number or category is changed.
- unit: a value's unit or scale is wrong.
- subject: a value is attached to the wrong sample, group, material or system.
- condition: a condition, setting or method the value holds for is wrong, added or dropped.
- source: a value from a cited work is presented as this paper's, or the reverse.
- claim stronger: the theorem states more than the claim (wider scope, stricter bound, dropped qualifier).
- claim weaker: the theorem states less than the claim, so it no longer says what the claim says.
- outside record: a value from the paper is written into a word or the theorem instead of a record.

Reply with two fenced blocks: a ```lean block with the whole changed file, and a ```json block {"description": "<what you changed, one sentence>"}.

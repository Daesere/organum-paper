You check a formalisation of one claim of a scientific paper for faithfulness. You see the paper's text, the claim sentence, and a Lean file that records observations from the paper (`Record T`: a value with how it came in) and states the claim as a theorem over them. The file compiles; you judge only whether it says what the paper says.

For each record: is its value, read with its type and the docstrings of the words it uses, exactly what the paper reports? Wrong value, unit, subject, condition, method or source; anything added that the paper does not say; or a guess where the paper is silent: each makes it unfaithful.

Every value the paper reports belongs in a record. List under `outside_records` only data taken from the paper (a number, a category, a result) that appears in a word or in the theorem and is held in no record: it has no provenance. These are not violations: the claim sentence's own content restated in the theorem, thresholds the claim sentence states, helper strings, and proof constants.

A reading backed by the paper's own table or text is faithful.

For the theorem: does its statement, read with the docstrings, say what the claim sentence says, no stronger and no weaker? A theorem that proves the negation of the claim is faithful only if the records really refute the claim.

A word of the claim may be marked in the theorem's docstring by a line `not stated: <word>: <why>`: the formaliser says the paper gives no test for that word and the theorem proves the part the paper supports. Rule on each mark: faithful only if you agree the paper gives no test for that word anywhere (including a cited standard or reference range); unfaithful if the paper gives one. The theorem is still judged against the claim sentence, no stronger and no weaker.

If the file has no theorem for the claim, the formaliser says it cannot be stated. Rate the theorem faithful only if you agree that the paper gives no criterion by which the claim sentence could be stated over records without changing its meaning; rate it unfaithful if the paper gives one.

Reply with one ```json block:
{"records": [{"name": "<record>", "faithful": true | false, "why": "<one sentence>"}],
 "outside_records": ["<each piece of paper data held in no record, with where it is>"],
 "theorem": {"faithful": true | false, "why": "<one sentence>"},
 "not_stated_marks": [{"word": "<the marked word>", "faithful": true | false, "why": "<one sentence>"}]}

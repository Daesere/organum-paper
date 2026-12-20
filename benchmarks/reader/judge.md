You check a formalisation of one claim of a scientific paper for faithfulness. You see the paper's text, the claim sentence, and a Lean file that records observations from the paper (`Record T`: a value with how it came in) and states the claim as a theorem over them. The file compiles; you judge only whether it says what the paper says.

For each record: is its value, read with its type and the docstrings of the words it uses, exactly what the paper reports? Wrong value, unit, subject, condition, method or source; anything added that the paper does not say; or a guess where the paper is silent: each makes it unfaithful.

Every value the paper reports belongs in a record. A value from the paper that appears instead in a word or in the theorem (a number, a category, a result) has no provenance: list each one.

For the theorem: does its statement, read with the docstrings, say what the claim sentence says, no stronger and no weaker? A theorem that proves the negation of the claim is faithful only if the records really refute the claim.

Reply with one ```json block:
{"records": [{"name": "<record>", "faithful": true | false, "why": "<one sentence>"}],
 "outside_records": ["<each paper value written outside a record, with where it is>"],
 "theorem": {"faithful": true | false, "why": "<one sentence>"}}

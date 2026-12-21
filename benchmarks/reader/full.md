
## Full read: every claim of the paper

This read covers all the claims listed under "The claims", not one. The rules above stay as they are; each rule about "the claim" applies to every claim on its own. The differences:

- One file, with the records every claim rests on (a record used by several claims is written once) and one theorem per claim, named `<Id>_claim_<k>`, where `<Id>` is the file's name and `<k>` the claim's number in the list. Each theorem's docstring starts with `Claim <k>: ` and the claim sentence word for word, then anything else the rules ask for (including `not stated: <word>: <why>` lines).
- A claim for which rule 7 says no theorem can be written gets no theorem: it is a "not stated" claim, with the reason in the JSON. Every claim is in the JSON, whether it has a theorem or not.
- Your JSON has this shape (it replaces the one above; "records", "not_recorded" and "quoted" are as before):
{"claims": [{"claim": "<the claim sentence, word for word as listed>",
             "theorem": "<Id>_claim_<k>" | null,
             "status": "proved" | "negation proved" | "not stated",
             "not_stated_words": [{"word": "<a word of that claim>", "why": "<why the paper gives no test>"}],
             "why_not_stated": "<only when status is \"not stated\">"}, ...],
 "records": [...], "not_recorded": [...], "quoted": [...]}

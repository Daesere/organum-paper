# The second change after the lock: a shorter record check

Written on December 28, 2026, before the AI below has read anything, and before any result, value or answer was opened. Thomas chose this change that day, after filling about 20% of the boxes: "AI reads, you settle differences".

## Why

The locked rule asks a person to fill all 1,007 boxes of the record check, about three hours of work. Thomas asked for fewer. No result was known, and the change was not made because of one.

## The rule

1. **The reader.** An AI from another company than the test's solver, `openai/gpt-6.3-astra` through OpenRouter, fills the boxes of all 83 trials. Reasoning effort is medium, the seed is 20261228, and a reply has at most 8,000 tokens. The company doesn't promise the same reply twice, so every reply is kept.
2. **What it sees.** One message per trial, from `prompts/record-reader.md`: the same page of posted tables and the same questions that Thomas sees. It never sees our records, Thomas's answers, or any result.
3. **Tries.** A reply that isn't a complete form in the asked format is asked for again, up to 3 tries in all. Nothing is asked again because of what it says. After 3, all its answers for that trial count as "can't tell". The reading stops at $10.
4. **What Thomas still reads.** Every box they had filled keeps their answer. They also fill 10 trials drawn from those in which they had filled no box. The trials are put in the order of SHA-256("20261228|" + trial number), and the first 10 that qualify are taken. They see neither the AI's answers nor our records until they fix their own.
5. **One reading.** In each box Thomas's answer counts if there is one, and otherwise the AI's.
6. **What Thomas settles.** A field goes to Thomas when our record, this reading and the AI's own answer are not all the same, or when the AI couldn't tell and Thomas hadn't read it. They see the different values in alphabetical order, without being told whose each one is, and the source. They choose one, give another, or say "can't tell".
7. **How a field counts.** Settled: what Thomas said. Thomas filled every box for it and couldn't tell: not told, as before. Otherwise all readings agree and the record counts as matching its source, also when only the AI read it.
8. **When the AI isn't trusted.** Look only at fields that Thomas read in full. A miss is a field where the AI agreed with our record and Thomas's final answer says that our record is wrong. With more than one miss, every field that Thomas neither read in full nor settled counts as "could not be told".
9. Part 2, the pictures, sounds and texts, doesn't change.

## What the paper may say

- It may not say that a person checked every record. It says how many records a person read in full, and that for the others an AI read the source and a person settled every disagreement.
- It gives the AI's errors and misses on the fields that Thomas read, separately for the trials they had done before and for the 10 drawn at random. Only the 10 are a random sample, and only of the trials that Thomas had not started.
- An error that our program and the AI share, in a trial that no person read, stays unseen. The paper says so.
- It says that this rule replaced the locked one after the models had run and before any result was opened, and why.

## The lock

`lock-2.json` is the lock before this change. `lock.json` differs in `records.py` (the reading, the comparison and the score), `results.py` (it said that a person had found every value, and it now counts the records that a person read), and the new prompt.


## Reading the table (what it does and does not show)

**Prediction against result.** (1) S leaves no item without a status: held (0 of 40 ledgers failed to close; A1 also shows 0, see below). (2) S covers more and agrees more than A0 and A1: **not supported**. Coverage of the reference is 9.5% for S against 11.3% for A1; choice agreement is 0.36 for S, 0.31 for A1 and 0.80 for A0. (3) S catches more planted value errors than A0: held (50/50 against 16/50), but see the caveat. (4) S costs more per paper: held ($0.256 against $0.212 for A1 and $0.019 for A0).

**Caveats the numbers need.**
- Planted records: S's 50/50 is mostly by construction. S copies each value's digits from its sentence, so a x1.1 change fails the digit check every time. A0's check asks only whether the new digits appear anywhere in the paper; 16/50 were caught.
- Planted claims: 29 planted, not 30 (the pool of S r1 claims with a statement was 116; one had no comparison or constant to change). A0's check sees only numeric constants, so a flipped comparison cannot be caught by it.
- A1 shows no item without a status, but A1 has no ledger: the model gave statuses itself, and 3 A1 papers (r1: 2107.07028, 2105.11319; r2: 1311.5943) hold a status outside the list ("unverified", "partially repaired ..."), where the ledger refuses. Those papers are in the table with their items as they stand. An A1 item the model dropped silently would show as no status; none did.
- The reference is made from S and A1 stage-1 items only, so A0 is measured against items it never listed. A0's coverage maps each A0 record to the sentence holding its value (best word overlap), which undercounts it.
- Coverage is low for all arms because most stage-1 items are citations or background that stage 2 sends to "out of scope" (about a third of all items).
- S "failed check" (338) comes mostly from the Haiku back-translation judge: it called 521 of 1,664 records "different", the digit check failed 50, and 1 was vacuous. 107 more are data items whose number or unit code could not turn into a record. The judge sees one sentence (or a table's caption, header and row) and is strict about conditions and method the sentence leaves to the paper.
- The frozen library already holds each of these 20 papers' own words from 1d, so few words were missing for any arm (S defined 13-25 per paper when it did). Absolute numbers are on an easier library than a new paper would meet.
- A0 ran with the 1d instruction that lets a paper add words (INSTRUCTION_1D), in the paper's own file; 1d's own paper readings used the frozen-library instruction (INSTRUCTION_1C) that forbids new words.
- The library has 103 words in the 12 sources at 7f3e2c8 (the 1c commit message says 108; the difference is the 1c merge, not checked further).

## Decisions made in code (not named in the brief)

- Reference item = (sentence or table row, data|claim); an item is covered when a record (data) or a decided claim (claim) quotes that unit. Several values in one sentence count once.
- "Properties" of a new word (stage 3) read as its fields or constructors and its slot instance; no theorems.
- Stage 5 outcome: proved = `theorem proof : stmt` compiles; disproved = `theorem disproof : ¬ stmt` compiles; open = `def stmt : Prop` compiles with neither.
- Stage 4: the model gives the slot types and expressions and the number as written; code writes the Lean record, takes the integer from the digits as written and chooses the unit's power of ten from the decimals. Table cells are copied by code from the cell number.
- Item with no stage-2 or stage-4 answer after one re-ask: "failed check" with a note (S only). None was omitted in the reported runs; 74 S items are "failed check" with no note because the model returned that status itself (stage 4 tells it to for a number written with a power of ten).
- Stage 2 search by code: a "new" word whose name and description overlap an index word (>= 0.55) is replaced by it; it hit 0 times, so words the model named "new" were all defined.
- The first parallel launch of A1/A0 hit the API's concurrent-request limit (429); those results and two S r2 papers were deleted and rerun; no failed call is in the tables. The runner now retries up to 8 times and records no result on an API failure.

## Design questions for Thoma

1. Should the judge compare a record with the sentence alone, or with the paper's context (conditions, method stated elsewhere)? It decides 431 of S's 338+ failed-check items.
2. Should "out of scope" items (a third of stage 1) be cut at stage 1, so the ledger counts only items that could be records or claims?
3. Reference items by sentence hide how many values a sentence holds. Should they be by value?
4. Leave-one-out library (each paper's own 1d words removed) to test the easier-library effect; and words written twice by different papers in their own namespaces.
5. A0 under the no-new-words instruction would reproduce 1d exactly; which comparison is wanted?
6. Session's own token use for the round (CLAUDE.md rule 3) is not visible to the session; only the paper models' tokens are reported. Imputed cost of the model calls: $19.47 in the tables, plus about $3 for debugging and the stop check runs that are not in them (total near $22.5, under the $25 ceiling).

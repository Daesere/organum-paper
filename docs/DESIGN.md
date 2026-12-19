# Organum (formerly strictverif): what the setup does, what works, what does not, and why

Dec 9, 2026 · @Thoma Lewis

## Summary

The design is now a way of using Lean: observations and a fair draw of the hidden case are the only things assumed, explanations are definitions, and a model's claims count only as far as the kernel proves them. The mechanism works end to end on a materials database. What would make it matter for science and for alignment is not yet shown.

This version replaces the atom design described here on 4 December. Statements 2 to 4 of the bare form were rewritten on 9 December to match what the clean repository (Organum, rounds CLEAN-0 to CLEAN-1c) builds. Figures come from the round reports in `rtm/docs/` on the session branches. None has had a human check.

| Claim | Status | Evidence |
| --- | --- | --- |
| A model can state explanations and claims in Lean that the kernel accepts | Shown | Every Lean file in EXPLAIN-1 and the three MAT-LOOP rounds passed, nearly all at the first check |
| A proven calculation keeps its promise when the hidden case is drawn fairly | Shown | 90.8% against a promised 90% (EXCH-1) |
| A model that states its own likelihood overclaims | Shown, three rounds | 83%, 83% and 73% against a stated 90% |
| In a field with stated relationships, the model's explanations match a strong standard fit | Shown at parity | Beats a boosted fit on 16 of 30 tasks, the median on 21 of 30 |
| The model's requested experiments find where its explanation fails | Shown, three rounds | 16%, 25% and 32% of requested results fall outside the range, against 3% to 8% for random requests |
| A library of scored relationships helps a model | Not tested | The one test had no usable entries |
| The system finds something not already known | Not tested | Every explanation so far draws on the model's prior knowledge |
| The guarantee holds for cases unlike those seen | Shown to weaken | 85.8% against 92.1% when the newest papers are hidden |
| A sentence is converted to a Lean statement that means the same | Not checked | Nothing can check it mechanically |

## The design in its bare form

The design is five statements. Everything else is ordinary Lean or has been removed. Thomas ruled this reduction on 8 December: nothing is forced except the question.

1. A question is a Lean challenge file: observations as data, and a statement with a blank.
2. An answer is Lean that sees only each group's fitting part and supplies a predictor and, optionally, a width. It compiles with no unproved steps and states no draw hypothesis or likelihood of its own.
3. The likelihood is a theorem the answer does not write. The harness builds the band from the predictor, the width and each group's withheld cases through the coverage theorem, and accepts it only with a proof of `Organum.Valid` at the challenge's level. The one assumption besides the observations is the environment's draw hypothesis: in each group, the hidden case is equally likely to be any one of the withheld cases.
4. The score is the band's interval score on results the answerer never saw, taken over the bounded bands and always reported with the number of bands that are the whole line. Nothing else is optimised or forced.
5. Everything is written against one shared library. A name that is not in the library does not compile, and adding one goes through a merge step.

Notes on statements 2 to 4 (9 December):

- The likelihood is a counted fraction: the share of equally likely hold-out positions the band covers. The coverage theorem proves that count for any level and any predictor fixed before the withheld cases are seen. No probability library is used.
- Lean does not check that the environment drew fairly. That is taken on trust and declared in the challenge file by the environment, never by the answer.
- The conformal band is the first proved route to `Organum.Valid`. Acceptance is written against that statement, so a second route (for example one that lets the predictor use every revealed case) can be added later without changing the rules.
- When comparing two arms, state the unbounded counts beside the means: an arm with more unbounded bands can show a better mean.

### What is ours

| Piece | Why it cannot be removed |
| --- | --- |
| Observations are the only assumptions about the world, each attributed to a source | Without it this is mathematics, not science |
| A likelihood must be proved, and its premise is the environment's declared draw: the hidden case is equally likely to be any withheld case of a group fixed in advance. This is the second and last assumption | Without it a model sets its own number, and it overclaimed in every round where that was allowed |

### What is ordinary Lean

| Earlier name | What it is in any Lean library |
| --- | --- |
| Five kinds of thing | Data, definitions and theorems |
| Assumptions named on the answer | Hypotheses in the theorem's statement |
| Units in the type | A type |
| Non-vacuity witnesses | Automatic, when observations are data that exist |
| What an answer depends on | What Lean already reports a theorem uses |
| Provenance | Fields on the observation record: source, kind, derived from |
| Statement fixed, answerer fills the proof | How every Lean challenge works |
| Active tier and archive | An entry is in the library when it compiles and, for a relationship, when a theorem states its record |
| Reuse | Writing against the library, searching before adding, and merging duplicates, as other Lean libraries do |

### The library

- A normal Lean package built on Mathlib, following its naming and documentation habits.
- One small core: the observation record, unit types and the proved methods.
- One folder per field, holding definitions and theorems.
- Someone who knows Lean should find nothing unfamiliar except the observation record.

### Words

A word is a library definition with a readable name and a plain-language description. Statements are written in these words, not in raw formulas. This is ordinary Lean practice, and it serves readability, consistent translation of sentences, and cost.

- Each word comes with a few proved properties showing that it behaves as the word should, since Lean checks a definition's body and not whether its name is honest.
- A vague word takes its open part as a parameter.
- A field's sense of a word lives in that field's namespace and is defined through the general one.
- The words a requirement is stated in are what a person must read. They are the small, inspectable surface on which later alignment requirements will rest.

### How we write

The same loop the mathematics systems use, with one difference: the items are observations and claims.

1. Read in dependency order, within a source and across sources: the field's own vocabulary and defining sources first, then what uses them. This is the curriculum. A condition stated at a wider scope applies to everything inside that scope.
2. For each item, search the library, then write it in Lean against the library: an observation as a data record with its source pointer and unit, a claim as a statement.
3. Compile, fix from the compiler's errors, and repeat. The compiler checks names, types and units. One further check confirms that each observation's source text exists, and that every item found in step 1 was either written or noted as not fitting.
4. After a batch, merge new definitions into the library, combining duplicates, and note what did not fit.

Support for this loop: model-written Lean passed at the first check in nearly every round; readers converged only when choosing from what already existed; a library with no merging reached 13,858 atoms from 74 papers; the published mathematics systems all use it. Not yet tested: Haiku writing observation records directly in Lean.

## What worked

### The Lean mechanism

| What | Round | Result |
| --- | --- | --- |
| Paper claims as Lean statements over stored observations | LEAN-SLICE-1 | 25 of 25 compile; 24 proved, 1 disproved; 71 cents a paper |
| A general coverage theorem proved once | LEAN-LOOP-2 | Proved by Opus in core Lean in one 115-second session, for 45 cents |
| The theorem's promise, with groups fixed before the draw | EXCH-1 | 90.8% covered against a promised 90% |
| A required proof keeps a model honest | LEAN-LOOP-1, 2 | With no proof required the model promised 90% and covered 83% |
| A model's predictor narrows a valid range | LEAN-LOOP-2B | Median width 12.6 with the model's predictor, 21.5 with a plain median |
| Acceptance read from the compiled environment | LEAN-LOOP-2 | Closed two holes in the first check; nothing had used them |
| Units in the type | LEAN-UP-1 | A percentage and a fraction no longer compare without a conversion |
| Moving to Lean 4.35 | LEAN-UP-1 | The theorem, its proof and the data built with no changed lines |
| Proofs split into blocks of 20 rows | LEAN-FAST-1 | All 20 proofs that had hit the 3 GB cap pass, at half the memory, with identical statements and axioms |

### The loop on a materials database

| What | Round | Result |
| --- | --- | --- |
| Explanations against a boosted fit | MAT-LOOP-2 | The model's leader wins 16 of 30 tasks, with 4 ties |
| Explanations against the group median | MAT-LOOP-2 | Wins 21 of 30 |
| Requests that break the leader | MAT-LOOP-1, 2, 3 | 16%, 24.7% and 31.7% of requested results fall outside the range; random requests give 3.3%, 8.0% and 7.6% |
| Coverage on results never revealed | MAT-LOOP-1, 2 | 96.6% and 89.9% against a promised 90% |
| Memory as the explanation | MAT-LOOP-2 | Recalling values from the formula alone is worse on 17 tasks and better on 10 |
| What the model wrote | MAT-LOOP-1 | Known physics rules mixed with fitted terms, all in Lean |

### The library

| What | Round | Result |
| --- | --- | --- |
| Harvesting explanations into named entries | LIBRARY-1 | 200 definitions merged into 127 entries: 54 relationships and 73 fits kept apart |
| Entries that hold up widely | LIBRARY-1 | 14 of 127 beat the median on ten or more groups they were not written for |
| The broadest stated relationship | LIBRARY-1 | A volume threshold for magnetic moments: beats the median on 36 of 56 other groups |
| Facts proved by the kernel | LIBRARY-1 | 2,932, including every fact that affects a reading |

### Observations from papers, in object detection

These results predate the Lean design and still stand.

| What | Result |
| --- | --- |
| Stored values against the papers' text | 99.7% match |
| Two readers on a measurement's conditions | Agree on 132 of 136 |
| Cleanly altered claims passed as true | 0 of 84 |
| Outlier lists | Found a paper printing a metric as a fraction, and sentences that contradict their own tables |
| Reading cost with Haiku | About 27 cents a paper |

## What failed

### Failures that changed the design

| Tried | Result | Cause |
| --- | --- | --- |
| Converting every sentence of a paper into atoms | About 13% of sentences reached a stored value; one build made 13,858 atoms from 74 papers | Most prose is about things nothing in the store measures |
| Defining evaluative words so that sentences become checkable | All 197 terms could be defined; 14 of 170 blocked sentences then reached a value | A definition moves the block down one level when no measurement exists |
| A model stating its own likelihood | 83%, 83% and 73% covered against a stated 90% | Models overclaim when nothing constrains the number |
| Growing links between papers by reading more | The first 100 papers gained no partners from 46 peer papers; flat on 142 cited works | In detection each paper introduces its own system, so subjects rarely recur |
| Asking a model to explain detection results | Error 0.421 against 0.350 for a simple additive fit | The field has no laws, so there is nothing to reason with |
| A background repair loop | 2 real repairs in 9; restored altered claims to true | A repairer told that something failed removes the failure |

### Failures of a test or a construction

| Tried | Result | Cause |
| --- | --- | --- |
| A proof that the range covers its own pool | Accepted, and guaranteed almost nothing | The filter was chosen after seeing the values, and a smallest-to-largest span covers 90% of any 20 members |
| Building the comparison group around the hidden case | 84.7% covered against 90% | The theorem needs the hidden case to be a random member of a group fixed beforehand |
| Choosing the best explanation by fit to visible data | Picked one scoring 1.31 when one scoring 0.005 was available | That rule rewards memorising the visible results |
| A library of relationships taken from method papers and reviews | 602 type-check; 1 can predict a database field; 0 of 30 sessions used any | The sources describe how a calculation works, not how a property follows from a compound |
| A database as a check on values read from papers | 0 comparisons, then 3 | Papers in that family report quantities the databases do not hold |
| First reading of materials papers | Two readers agree on a quantity's name 34% of the time, 42% after seeding | An almost empty library, parallel readers that could not see each other's atoms, and no merging between batches |
| Three papers from other fields, read cold | 4.7% of sentences reached a value; 0 of 1,023 decided | No curriculum, no field library, an empty store. Not a fair test of the design |
| Reasoning to an unseen explanation on anonymised data | Beat the nearest-case baseline on 8 of 15 tasks; no session chose Lean | Weak evidence, and the definition check allowed hand-set constants |

### Limits found

| Limit | Result |
| --- | --- |
| Predicting newer papers from older ones | Coverage falls to 85.8% from 92.1%, and to 78% in the largest groups |
| An existing Lean statistics library | Of 34 named results, 0 link exactly to a calculation on stored values |
| Proof speed | Nothing tried made the proofs faster. The cost is the kernel evaluating each explanation row by row |
| Statements written by a model | The writer invented thresholds, such as "significant" meaning more than 1 point, and left 20 claims unstated |
| Haiku on prompts written for larger models | 87.6% agreement with Sonnet, against 97.5% between two Sonnet readers |

## What the design replaced

Each change below was made between 4 and 7 December, and each followed from a result.

| Before | Now | What prompted it |
| --- | --- | --- |
| Atoms written in the project's own language | Lean definitions | Models have seen far more Lean; a model wrote 238 Lean items that all checked on the first file |
| Every sentence converted | Observations, plus the claims worth proving | The low share of prose that reached a value, and the atom count it produced |
| Stored holes and likely values filled in the background | Absence derived when a question is asked; likelihood only from a proved method | Hidden machinery was hard to interpret, and model-set likelihoods overclaimed |
| A built-in model for the effect of conditions | Explanations written as definitions and scored on unseen results | The same logic, made explicit and open to better methods than ours |
| Words treated as observations | Words as definitions; which word a source used is the observation | A definition cannot introduce a falsehood, and an assertion can |
| Units as plain labels | Units in the type | A fraction and a percentage were compared as bare numbers |
| Object detection as the testbed for reasoning | A materials database | Detection has no relationships to reason from; materials gave a positive result the first time |
| A database used to check values read from papers | Dropped | Papers and databases mostly report different quantities |
| Proving every fact | Proof follows use | A proof costs about what the calculation costs |

What carried over unchanged: observations with pointers to their source, sameness as a judgment made from a visible list and never chained, the separation between reading and proving, and the rule that the record may understate and never overstates.

## What is left to prove for the final vision

The vision: a formal, connected, high-confidence record of science in which models reason, in Lean, about the most likely explanations and the most valuable next experiments; a signal for training such models; and requirements that keep their influence checkable. The items below are ordered by how much depends on them.

### Needed before the base can be trusted

| What must be shown | Where it stands | What would show it |
| --- | --- | --- |
| A library of scored relationships changes what a model can do | Built, never tested in use | One round with the high-record entries offered in one arm and withheld in the other |
| An explanation gives an advantage over a standard fit | Parity so far | A win on cases unlike those seen, where a rule should carry over and a fit should not |
| Something not already known can be found | Untested; every explanation drew on prior knowledge | Compounds computed but never made, or results from after the model's training cutoff |
| A sentence becomes a Lean statement that means the same | No check exists; 25 statements sit beside their source sentences, unread | A person reads them; statements written by code in fixed forms wherever possible |
| Papers can be read well in a field other than detection | One cheap attempt, weak | A reading that follows the curriculum: seeded library, defining sources in sequence, merging between batches |

### Needed for the record to be connected and high-confidence

| What must be shown | Where it stands | What would show it |
| --- | --- | --- |
| Provenance works as designed | Agreed, not built | Source, kind and derivation on every observation; a summary replaced by its data without double counting |
| The chance that an observation is wrong can be calculated | Agreed in principle | Agreement among independent reports of the same thing, with copies excluded |
| Derivations carry support | Not built | A law scored on data, a consequence derived in Lean, and the consequence's likelihood following with its extra assumptions named |
| Qualitative claims resolve to quantities | 13% of sentences in detection, under the old design | The same count under the Lean design, in a field with relationships |
| Proofs stay affordable as the store grows | Blocks solve memory; time is unsolved | Proof following use, measured on a store ten times larger |

### Needed for alignment and training

| What must be shown | Where it stands | What would show it |
| --- | --- | --- |
| The guarantee, or something like it, reaches cases unlike those seen | Weakens by about six points for newer papers | An explanation with a record that holds where the plain method fails |
| Requirements on actions can be posed as questions | Untested | A task where an action is accepted or refused by proof against stated requirements |
| A model improves when trained on this signal | Nothing has been trained | A small training run, after the checking code is hardened against a model searching for gaps |
| The approach works in a second field | One unfair test | A proper build of one field to the rules below |
| Value concepts can be made observable | Not started | Later, in fields where the observations are far weaker than in materials |

What no result can supply: which outcomes are acceptable. Observation and proof can establish what an action will probably cause. Whether that is acceptable is a requirement people state, and the system checks compliance with it.

## Rules

1. Only Lean counts. Text and scratch calculations are not read.
2. The statement belongs to the question. The answerer fills the blank.
3. Accepted means it compiles with no `sorry`, no `native_decide`, and only Lean's standard axioms.
4. A likelihood is a theorem. Its premise is reported by the environment, which fixes groups before it draws.
5. The score is taken on results never revealed.
6. Everything is written against the library: search before adding, merge after each batch.

Two orderings hold everywhere. Observations are written before, and without knowledge of, any question they will be used to answer. Sources are read in dependency order.

### Removed, and why

| Removed | Why it can go |
| --- | --- |
| The answerer must account for every condition | If it ignores one that matters, its score drops |
| A rival must be within 1.25 times the leader | A patch for one round's behaviour |
| Explanations may not see a case's identity | Memorising cannot help on results that are never revealed |
| Size reported and capped | The same reason |
| Requests must be proved the most informative | A poor choice of what to look at scores worse |
| Tiers, tags and caps as separate machinery | Replaced by the ordinary rule for entering a library |
| Separate reader stages and routine double reads | Replaced by one write-and-compile loop; a second read is an occasional measurement |

### Kept because it is simple and holds in every field

| Practice | Where it lives now |
| --- | --- |
| The curriculum: vocabulary and defining sources first | Step 1 of "How we write" |
| Choosing from what already exists | Writing against the library, and searching before adding |
| Merging duplicates between batches | Step 4 of "How we write" |
| A wider-scope condition applies to what is inside it | Step 1 of "How we write" |
| Nothing skipped silently | The check in step 3 |
| The reader does not know the claim its observations will test | The first ordering under "Rules" |
| Groups fixed before a hidden result is drawn | Rule 4 |
| Scoring on results never revealed | Rule 5 |
| Recording whether a value was measured or derived | Step 1 of the topic sequence |
| Units in the type | The library core |

### Left out because it worked only under specific conditions

| Practice | The condition it depended on |
| --- | --- |
| Linking rows that share five or more numbers | Results printed in tables that papers copy from each other |
| Row kinds such as cited, variant and oracle | Benchmark tables |
| A name resolver that sees text with numerals masked | Claims that point at table rows. Its general form is the ordering above |
| Readings for words such as "the best" and "respectively" | English claim sentences about comparison tables |
| An error record per group for the simulator | One simulator and one property |
| Recall screens and minimum spread | Test design, not the system |

### Operations, outside the design

These are habits for running rounds cheaply and reading results correctly. They are not part of the system.

- One fresh session per round; the economy rules in the standing instructions apply.
- Before any model session, code checks that the material can bear on the task.
- A test compares like with like, uses tasks with variation, and checks that memory alone does not answer them.
- Large proofs are split into blocks, and the kernel is spent where a result is used.

## Formalising a new topic

The first aim is breadth: show on a few topics of different kinds that science can be formalised this way. Each topic is built by the same sequence and judged on the same scorecard. Thomas ruled this on 7 December.

### Scorecard

A topic is formalised when all six hold.

| # | Criterion | Object detection | Materials |
| --- | --- | --- | --- |
| 1 | Observations are in the store, attributed, with units in their types | From papers; units not yet typed | Yes, from a database and a simulator |
| 2 | Standard quantities and kinds are seeded from the field's own vocabulary | Built up over weeks | Partly |
| 3 | Stated relationships are written in Lean and scored on unseen data | None; the field has no laws | 54, all from the model's memory |
| 4 | The loop runs and the proven range keeps its promise | Yes, on stored results | Yes |
| 5 | A sample of published claims is stated, read back and proved, disproved or left open | 25 claims from 10 papers | No |
| 6 | Papers can be read into observations reliably | Yes: readers agree on 132 of 136 conditions | No: one weak attempt |

### Topics

Topics are chosen to differ in kind, not only in subject.

| Topic | What it adds | Status |
| --- | --- | --- |
| Object detection | Observations read from papers; no theory | Done for criteria 4 to 6 |
| Materials | Computed data, a simulator, relationships | Done for criteria 1, 3 and 4 |
| Exoplanets | Real measurements with stated uncertainties; a physical law with a derivation | Next |
| Clinical trials | Experiments on people; statistics as the native language; published claims against registered results | After exoplanets |

### Sequence

1. **Load observations,** machine-made sources first, written against the library. Record for each value whether it was measured or derived from another.
2. **State the field's relationships** as definitions, and prove each one's record on unseen data. A relationship is never scored on values derived from it.
3. **Pose questions.** They come from failures and disagreements in the store, from reviews, and from the model. Thomas picks.
4. **Answer them,** scored on results never revealed.
5. **Read papers as a question needs them,** by the loop in "How we write", and fill in the scorecard.

## Decisions

The design decisions are Thomas's. The advisor's proposals bind nothing until he rules on them.

On 8 December Thomas ruled that the design be reduced to its bare form: nothing is forced except the question; the library should look like other Lean libraries, with a twist only where necessary; prompts should follow what others use, with the same restraint; and reuse of library definitions is kept, for consistency and cost. The rulings below stand where they agree with this.

### Thomas's rulings in force

- The system is a way of using Lean, with Lean's strictness, not a modified Lean.
- Observations are hypotheses that may be taken as true in the challenge file. Nothing else may be assumed.
- A number is taken as correctly reported. Uncertainty sits in how it came about: uncontrolled variables are treated as noise.
- Every action needs support. A probability may be claimed only from a method proved to return what it says.
- The model has no say in a likelihood. It writes the proof behind it. (As built on 9 December: it supplies the predictor and optional width; the proof comes from the library's proved route.)
- Only what the Lean proof says is read. The model speaks to us through Lean.
- Words are definitions, not observations. They exist to make conversion easier and the result readable.
- Units are ordinary definitions, native to Lean.
- Not everything in a paper is converted: the observations, then the claims worth proving.
- No stored holes. Nothing forces the reasoner to account for missing information: ignoring a condition that matters lowers its score.
- Likelihoods are built from the same structure as everything else, with no hidden machinery.
- A law is scored on a representative, unskewed set of data, to a level decided in advance. Support for a law carries to its derivations.
- A relationship reported without its data is an observation. Its origin is recorded so the data can replace it later.
- Observations should be as simple as possible, and errors in them should be detectable from disagreement.
- Different confidence levels of the store are available. The aim is a clean, connected, very high confidence record.
- The goal for a model: find or invent a logic that explains the results, prove it is likely accurate without ignoring results that do not help, and seek the results most likely to break it.
- Haiku does extraction. Sonnet or Opus writes proofs. No other models.
- Prior knowledge is acceptable in these early rounds. Seeing explanations from papers, in plain language and in Lean, is acceptable while the base is built.
- If a round fails for lack of data, the model may request that papers be converted.
- Alignment requirements come later, in fields where they matter. The philosophy behind the record is empiricism.
- Materials science is the field for the base, with real effort put into formalising it.

### Open decisions for Thomas

- The threshold for the active tier. LIBRARY-1 suggests entries that hold up on ten or more other groups, which gives 14.
- Whether to penalise an explanation's size or only report it.
- Whether the formula is given openly to the model, with tasks screened for recall.
- Whether the three provenance fields are adopted as stated.

### Advisor proposals not yet ruled on

- Describe the aim as making a model's influence checkable, not as proving alignment.
- Value premises enter only as requirements people state; the system checks compliance and never derives them.
- Add formula search as a code-only arm, as a stronger opponent and a source of library entries.
- Test discovery on results from after the model's training cutoff.
- A cap on how many entries the menu shows per property.

### Closed lines

- The atom language and full-sentence conversion.
- Claim checking over detection tables, and the effect model as a built-in.
- Growing links by reading more detection papers.
- The database comparison as a check on extraction.
- The MAT-LOOP series as a test. Its results stand.

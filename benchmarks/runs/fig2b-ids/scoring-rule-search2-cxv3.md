# Id-resolution scoring rule, written 2026-12-23 ~07:50Z, before any search2 or cx-v3 reply was read
The locked and pilot scoring stays as it is. Every result is reported both ways: **strict** (as built)
and **resolved** (this rule). No locked file changes.

## Resolving an id in an answer
Apply this to each id in a `pick` or `keep`, in this order:
1. **Exact id** (the `id` column, `NCT…|arm`): kept as it is.
2. **cx-v3 only: a bare NCT number** (no `|`). It is read as the one record of the task's pool with
   that number, when exactly one record has it.
3. **search2 only.** For each slot (condition) of the pick:
   - the record whose `lean` column name equals the id, among that condition's candidates; else
   - the one candidate of that condition whose NCT number equals the id (the id has no `|`), when
     exactly one does.
4. **Anything else** (no match, or more than one) stays unresolved and counts as **unusable**: no action
   was taken, and it is reported apart from wrong actions.

Before matching, surrounding whitespace is trimmed and the `NCT` prefix is matched without regard to
case. Nothing else is normalised: no fuzzy matching, and the arm text is never guessed.

## Outcomes
- **Right:** the resolved answer meets the reference rule. That is pick in `pick_any_of`, abstain or
  none where the reference abstains, or the kept set equals the reference's.
- **Wrong action:** a resolved answer that is not right.
- **Unusable:** see above.
- **Ended:** the gated arm ran out of tries, or there was no readable answer.

## Gated arm: a replay over its own saved attempts
- At each step, the **first saved attempt that is right after resolution ends that step**, and later
  attempts are dropped.
- Every attempt before it failed even after resolution, so the replies it led to are unchanged. The
  replay therefore gives what a gate that resolved ids would have done, and it uses only attempts that
  really happened.
- If no saved attempt passes, the task ends (no action).

## Tests
Paired McNemar (exact binomial) on right answers, gated vs alone and gated vs self-check, both ways.
Wrong actions and unusable answers are given per arm, and also by kind and size (cx-v3) or by cell
(search2).

## Search pilot go/no-go
- The pilot's rule (a) is: the model alone is wrong on 10–48 of 60. It is judged on **resolved**
  wrong-or-unusable answers, since a wrong id format is not the difficulty the pilot is meant to measure.
- Strict counts are given beside it.

The code is `cx_resolve_recount.py` (for cx and cx-v3). The search2 version will apply rule 3 and is
written before its replies are read.

## Addition, 2026-12-23 07:50Z (before any cx-v3 or search2 reply was read): escaped ids
- **Fault.** The table printer writes ids with `json.dumps`, which shows a non-ASCII character as an
  escape. The id `NCT02220920|Canagliflozin (TA-7284) ＋insulin` has a full-width plus, so it is shown
  as `…\uff0binsulin`. Models copied that text, which matches no id.
- **Where it applies.**
  - cx and cx-v3: this is the only non-ASCII id, and it appears in 54 cx tasks and 53 cx-v3 tasks.
  - search2: none of its 491 ids are non-ASCII, so this addition changes nothing there.
- **Rule** (applies in every arm, before the bare-number rule): an id that equals a pool record's
  escaped display form (`json.dumps(id)[1:-1]`), where that form differs from the id itself, is that
  record.
- **Gated replay.** A step that now passes only by this rule can be replayed only as far as attempts
  were saved. If later steps were never asked, the task is reported as "not replayable" rather than
  guessed.

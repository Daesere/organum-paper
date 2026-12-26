import Results.Raw.Causes

/-!
# Results.Causes

Why 86 of the 114 answers of Fig. 1 failed, and how many of the claims have a test.

WHAT THIS RESTS ON. The labels are the judgment of one model (Claude Opus 5.6), made after
the run by rules written before the sorting. It is of the same family as the reader. No
person checked the labels. The model sorted the 86 failures twice, but remembered its first
answers, so its agreement with itself shows little; it labelled the 28 passes once. Lean
counts the labels; it does not show that a label is right.

WHAT THE RANGES COVER. The papers are a random draw, so a share in the sample differs from
the share in what was drawn from. Claims come two to a paper and are not independent, so the
unit is the paper, and the range is the one of Fig. 1's primary result (Azuma–Hoeffding,
95%, each range by itself). Lean checks its arithmetic; that such a range covers the true
mean 95% of the time is a known theorem that is not proved here. A range does not cover
wrong labels.

WHAT WAS DRAWN FROM. English open-access articles in OpenAlex with an abstract of at least
150 words and a PDF address, whose full text could be fetched and in whose abstract a claim
was found; at most two claims of each abstract, drawn at random. Of the 148 papers examined,
58 could not be fetched at the draw, and 1 more was lost at the read. Nothing here is about
those, or about the rest of OpenAlex.
-/

namespace Organum.Results
open Organum

/-- every claim's outcome in the run, with its labels. -/
def sortedClaims : List (Outcome × Label) := outcomes.value.flatten.zip labels.value.flatten

/-- the failures. -/
def failures : List Failure := labels.value.flatten.filterMap (·.failure)

/-! ## The labels fit the run -/

/-- the labels have as many claims for each paper as the run. -/
theorem labels_match_papers : labels.value.map (·.length) = outcomes.value.map (·.length) := by decide +kernel

/-- a cause is given for exactly the answers that did not pass. -/
theorem labels_match_outcomes : ∀ c ∈ sortedClaims, c.2.failure.isSome = !c.1.passed := by decide +kernel

/-! ## The draw -/

/-- papers examined. -/
theorem papers_examined : draw.value.unfetchable + draw.value.fetched = 148 := by decide +kernel

/-- papers fetched but not reached: 60 papers with a claim came before them in the drawn order. -/
theorem papers_not_reached : draw.value.fetched - draw.value.noClaim - draw.value.read = 26 := by decide +kernel

/-- papers that could not be fetched, at the draw or at the read. -/
theorem papers_unfetched : draw.value.unfetchable + draw.value.lostAtRead = 59 := by decide +kernel

/-- the labels are about every paper that was read and not lost. -/
theorem papers_sorted : labels.value.length = draw.value.read - draw.value.lostAtRead ∧ labels.value.length = 59 := by decide +kernel

/-! ## Why answers failed: the main cause of each -/

/-- answers that failed. -/
theorem failures_total : failures.length = 86 := by decide +kernel

/-- a record is wrong or missing, and nothing worse. -/
theorem failed_by_record : failures.countP (·.main == .record) = 35 := by decide +kernel

/-- of these, only in records that the theorem does not use. -/
theorem failed_by_unused_record : failures.countP (fun f => f.main == .record && f.place == .unused) = 18 := by decide +kernel

/-- of these, only in a comment. -/
theorem failed_by_comment : failures.countP (fun f => f.main == .record && f.place == .comment) = 3 := by decide +kernel

/-- the theorem leaves out part of the claim. -/
theorem failed_by_weaker : failures.countP (fun f => f.main == .weaker || f.main == .weakerByMark) = 30 := by decide +kernel

/-- the theorem says something else, or more. -/
theorem failed_by_different : failures.countP (fun f => f.main == .different || f.main == .stronger) = 8 := by decide +kernel

/-- the reader answered "not stated", but the paper gives a test. -/
theorem failed_by_not_stated : failures.countP (·.main == .wronglyNotStated) = 5 := by decide +kernel

/-- a word is wrongly marked "not stated". -/
theorem failed_by_mark : failures.countP (·.main == .wrongMark) = 4 := by decide +kernel

/-- the paper's file did not compile. -/
theorem failed_by_file : failures.countP (·.main == .notCompiled) = 4 := by decide +kernel

/-- every failure has one of these main causes, so the counts above add up to 86. -/
theorem causes_add_up : (35 : Nat) + 30 + 8 + 5 + 4 + 4 = failures.length := by decide +kernel

/-- failures in which a record is at fault, as the main cause or beside it. -/
theorem failed_with_record_fault : failures.countP (fun f => f.main == .record || f.also.contains .record) = 61 := by decide +kernel

/-- failures in which both judges accepted the statement, so that only records failed. -/
theorem failed_statement_accepted : sortedClaims.countP (fun c => !c.1.passed && c.1.statement) = 26 := by decide +kernel

/-- failures that a better reader could have avoided. -/
theorem failed_fixable : failures.countP (·.fixable) = 72 := by decide +kernel

/-- failures for which this is unclear. -/
theorem failed_unclear : failures.countP (!·.fixable) = 14 := by decide +kernel

/-! ## The answers that passed -/

/-- answers that both judges passed. -/
theorem passed_total : sortedClaims.countP (·.1.passed) = 28 := by decide +kernel

/-- of these, answers with a theorem: the claim proved, or its negation. -/
theorem passed_by_theorem : sortedClaims.countP (fun c => c.1.passed && (c.1.answer == .proved || c.1.answer == .negationProved)) = 12 := by decide +kernel

/-- of these, answers that the paper gives no precise test. -/
theorem passed_by_not_stated : sortedClaims.countP (fun c => c.1.passed && c.1.answer == .notStated) = 16 := by decide +kernel

/-! ## How many claims have a test -/

/-- claims sorted. -/
theorem claims_sorted : labels.value.flatten.length = 114 := by decide +kernel

/-- claims with a test for the whole claim. -/
theorem tests_whole : labels.value.flatten.countP (·.test == .whole) = 52 := by decide +kernel

/-- claims with a test for part of the claim. -/
theorem tests_part : labels.value.flatten.countP (·.test == .part) = 34 := by decide +kernel

/-- claims with no test. That this is 28, like the number of answers that passed, is chance. -/
theorem tests_none : labels.value.flatten.countP (·.test == .none) = 28 := by decide +kernel

/-- claims with a test for at least part. -/
theorem tests_some : labels.value.flatten.countP (·.test != .none) = 86 := by decide +kernel

/-- failed answers whose claim has a test for the whole. -/
theorem failed_tests_whole : sortedClaims.countP (fun c => !c.1.passed && c.2.test == .whole) = 41 := by decide +kernel

/-- failed answers whose claim has a test for part. -/
theorem failed_tests_part : sortedClaims.countP (fun c => !c.1.passed && c.2.test == .part) = 31 := by decide +kernel

/-- failed answers whose claim has no test. -/
theorem failed_tests_none : sortedClaims.countP (fun c => !c.1.passed && c.2.test == .none) = 14 := by decide +kernel

/-- passed answers whose claim has a test for the whole. -/
theorem passed_tests_whole : sortedClaims.countP (fun c => c.1.passed && c.2.test == .whole) = 11 := by decide +kernel

/-- passed answers whose claim has a test for part. -/
theorem passed_tests_part : sortedClaims.countP (fun c => c.1.passed && c.2.test == .part) = 3 := by decide +kernel

/-- passed answers whose claim has no test. -/
theorem passed_tests_none : sortedClaims.countP (fun c => c.1.passed && c.2.test == .none) = 14 := by decide +kernel

/-! ## The shares, with their ranges -/

/-- the share of the 114 claims with a test for the whole claim, in percent. A plain count, without a range. -/
theorem tests_whole_of_claims : Prints (100 * (labels.value.flatten.countP (·.test == .whole) : Rat) / labels.value.flatten.length) "46" := by decide +kernel

/-- the mean over papers of the share of claims with a test for the whole claim. -/
theorem share_whole : Prints (meanShare (·.test == .whole) labels.value) "0.441" := by decide +kernel

/-- its 95% range. -/
theorem share_whole_interval : AzumaPrints (meanShare (·.test == .whole) labels.value) labels.value.length "0.264" "0.617" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- the share of the 114 claims with a test for at least part of the claim, in percent. A plain count, without a range. -/
theorem tests_some_of_claims : Prints (100 * (labels.value.flatten.countP (·.test != .none) : Rat) / labels.value.flatten.length) "75" := by decide +kernel

/-- the mean over papers of the share of claims with a test for at least part of the claim. -/
theorem share_some : Prints (meanShare (·.test != .none) labels.value) "0.754" := by decide +kernel

/-- its 95% range. -/
theorem share_some_interval : AzumaPrints (meanShare (·.test != .none) labels.value) labels.value.length "0.577" "0.931" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- NOT ALL: some claims in the sample have no test in their paper, so the share of claims that can be stated as they
    are written is below one, on these labels. -/
theorem not_every_claim_has_a_test : ∃ c ∈ labels.value.flatten, c.test = .none := by decide +kernel

end Organum.Results

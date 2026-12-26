import Results.Labels

/-!
# Results.Raw.Limits

Whether Lean was the limit, for each claim of Fig. 1.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- whether Lean was the limit, for the same claims in the same order. -/
def limits : Record (List (List Limit)) :=
  { value := [
  [.notLean, .notLean],
  [.notLean, .noTest],
  [.borderline, .noTest],
  [.notLean, .notLean],
  [.notLean, .notLean],
  [.notLean, .notLean],
  [.notLean, .borderline],
  [.noTest, .noTest],
  [.notLean, .borderline],
  [.notLean, .noTest],
  [.borderline, .borderline],
  [.noTest],
  [.borderline, .borderline],
  [.notLean, .noTest],
  [.notLean, .notLean],
  [.noTest, .borderline],
  [.notLean, .notLean],
  [.notLean, .borderline],
  [.notLean, .noTest],
  [.noTest],
  [.noTest, .borderline],
  [.notLean, .noTest],
  [.noTest, .borderline],
  [.notLean, .notLean],
  [.borderline, .notLean],
  [.notLean, .notLean],
  [.noTest, .borderline],
  [.noTest, .noTest],
  [.notLean, .noTest],
  [.borderline, .borderline],
  [.noTest],
  [.notLean, .borderline],
  [.noTest, .notLean],
  [.borderline, .borderline],
  [.noTest, .borderline],
  [.noTest, .noTest],
  [.notLean, .noTest],
  [.notLean, .notLean],
  [.notLean, .notLean],
  [.noTest, .noTest],
  [.noTest, .noTest],
  [.notLean, .borderline],
  [.noTest, .borderline],
  [.noTest, .noTest],
  [.noTest, .borderline],
  [.borderline, .borderline],
  [.notLean, .notLean],
  [.notLean, .notLean],
  [.noTest, .noTest],
  [.notLean, .noTest],
  [.notLean, .noTest],
  [.notLean, .notLean],
  [.noTest, .notLean],
  [.noTest, .noTest],
  [.borderline, .notLean],
  [.borderline, .noTest],
  [.notLean, .notLean],
  [.notLean, .noTest],
  [.borderline]],
    intake := { source := "sha256:c3bd0adc9887629bad3e757678f657e6491faed7f115145f1cd248ebac476895; rules sha256:f4a9812957a95c25e9525557cd4ba6d1ba2aea5f3edcf2cf0b2d5d6596d1b824", entered := "2026-12-26", route := "judgment: one model, claude-opus-5-6, asked after the results by rules written before looking; it had made the other labels; no person checked it", submitter := "Daesere" } }

end Organum.Results

import Results.Arms

/-!
# Results.Raw.ArmIntake

How the trial arms' records arose.
Written by scripts/records.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- how the arms' records arose: the table the locked run used. -/
def armIntake : Intake := { source := "sha256:15321c7c26b4bb3c6a79938ed269482c01179b410d3755e5ec73d317da44b17e", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2, read by benchmarks/fig2b/tables.py", submitter := "Daesere" }

/-- how the corrected records arose: adverse events read again from the randomised arm's group. -/
def fixedIntake : Intake := { source := "sha256:ef0cd288d6205c84b4c24c9775fcc96da6f16a92704e4e9d83289e26168ffe5b", entered := "2026-12-23", route := "fetch:clinicaltrials.gov/api/v2, read by benchmarks/fig2b/ae_groups.py", submitter := "Daesere" }

end Organum.Results

import Organum.Core
import LoopTests.RowRun

/-!
# One group of a trial, fetched by the certified rule

Written by `organum record` from `data/run_fetched.csv`; edit that file, not this one.
-/

namespace Organum.LoopTests

/-- one row of `run_fetched`, each column put in the field of its name. -/
def rowOfRun_fetched (id : String) (trial : String) (drug : String) (better : Bool) (events : Nat) (patients : Nat) (posted : Nat) : Group :=
  { id := id, trial := trial, drug := drug, better := better, events := events, patients := patients, posted := posted }

/-- One group of a trial, fetched by the certified rule (2 rows). Came from a program: benchmarks/fig2b/tables.py and ae_groups.py. -/
def run_fetched : Record (List Group) :=
  { value :=
   [rowOfRun_fetched "P163" "NCT04039503" "tirzepatide" true 13 119 20220112,
    rowOfRun_fetched "P164" "NCT04039503" "tirzepatide" true 9 120 20220112],
    intake := { source := "sha256:7195528b998456e4a7f5ac70cbea1a8139daa911b0df8502c4c1c07d78186320", entered := "2026-12-25",
                route := "program: benchmarks/fig2b/tables.py and ae_groups.py", submitter := "Daesere" } }

end Organum.LoopTests

import Organum.Core
import LoopTests.RowRun

/-!
# One group of a trial, posted after the answer was released

Written by `organum record` from `data/run_later.csv`; edit that file, not this one.
-/

namespace Organum.LoopTests

/-- one row of `run_later`, each column put in the field of its name. -/
def rowOfRun_later (id : String) (trial : String) (drug : String) (better : Bool) (events : Nat) (patients : Nat) (posted : Nat) : Group :=
  { id := id, trial := trial, drug := drug, better := better, events := events, patients := patients, posted := posted }

/-- One group of a trial, posted after the answer was released (2 rows). Came from a program: benchmarks/fig2b/tables.py and ae_groups.py. -/
def run_later : Record (List Group) :=
  { value :=
   [rowOfRun_later "P165" "NCT03882970" "tirzepatide" true 20 360 20220119,
    rowOfRun_later "P166" "NCT03882970" "tirzepatide" true 26 359 20220119],
    intake := { source := "sha256:5e846d50613716857996fa0b56b17d628aa23520ecca841a315ead54c8419705", entered := "2026-12-25",
                route := "program: benchmarks/fig2b/tables.py and ae_groups.py", submitter := "Daesere" } }

end Organum.LoopTests

import Organum.Core
import LoopTests.RowRun

/-!
# One group of a trial, known when the request came

Written by `organum record` from `data/run_start.csv`; edit that file, not this one.
-/

namespace Organum.LoopTests

/-- one row of `run_start`, each column put in the field of its name. -/
def rowOfRun_start (id : String) (trial : String) (drug : String) (better : Option Bool) (events : Option Nat) (patients : Option Nat) (posted : Nat) : Group :=
  { id := id, trial := trial, drug := drug, better := better, events := events, patients := patients, posted := posted }

/-- One group of a trial, known when the request came (36 rows). Came from a program: benchmarks/fig2b/tables.py and ae_groups.py. -/
def run_start : Record (List Group) :=
  { value :=
   [rowOfRun_start "P010" "NCT00328172" "linagliptin" (some false) (some 1) (some 58) 20110607,
    rowOfRun_start "P011" "NCT00328172" "linagliptin" (some true) (some 2) (some 57) 20110607,
    rowOfRun_start "P012" "NCT00328172" "linagliptin" (some true) (some 0) (some 55) 20110607,
    rowOfRun_start "P013" "NCT00601250" "linagliptin" (some true) (some 18) (some 523) 20110607,
    rowOfRun_start "P014" "NCT00621140" "linagliptin" (some true) (some 10) (some 336) 20110607,
    rowOfRun_start "P015" "NCT00602472" "linagliptin" (some true) (some 25) (some 792) 20110615,
    rowOfRun_start "P032" "NCT00740051" "linagliptin" (some true) (some 1) (some 151) 20111026,
    rowOfRun_start "P033" "NCT00800683" "linagliptin" (some true) (some 25) (some 68) 20120201,
    rowOfRun_start "P034" "NCT01084005" "linagliptin" (some true) (some 14) (some 162) 20120718,
    rowOfRun_start "P038" "NCT00954447" "linagliptin" (some true) (some 87) (some 631) 20120927,
    rowOfRun_start "P040" "NCT00996658" "linagliptin" (some true) (some 4) (some 183) 20130326,
    rowOfRun_start "P053" "NCT01215097" "linagliptin" (some true) (some 4) (some 205) 20130603,
    rowOfRun_start "P056" "NCT01087502" "linagliptin" (some true) (some 28) (some 113) 20131017,
    rowOfRun_start "P075" "NCT01558271" "dulaglutide" (some true) (some 9) (some 280) 20141030,
    rowOfRun_start "P076" "NCT00630825" "dulaglutide" none (some 3) (some 66) 20141210,
    rowOfRun_start "P077" "NCT00630825" "dulaglutide" none (some 2) (some 65) 20141210,
    rowOfRun_start "P078" "NCT00630825" "dulaglutide" none (some 1) (some 65) 20141210,
    rowOfRun_start "P079" "NCT01126580" "dulaglutide" (some true) (some 20) (some 270) 20150116,
    rowOfRun_start "P080" "NCT01126580" "dulaglutide" (some true) (some 15) (some 269) 20150116,
    rowOfRun_start "P081" "NCT01001104" "dulaglutide" none (some 1) (some 36) 20150928,
    rowOfRun_start "P082" "NCT01001104" "dulaglutide" none (some 0) (some 37) 20150928,
    rowOfRun_start "P083" "NCT01001104" "dulaglutide" none (some 1) (some 35) 20150928,
    rowOfRun_start "P095" "NCT01644500" "dulaglutide" (some true) (some 4) (some 248) 20151217,
    rowOfRun_start "P096" "NCT01644500" "dulaglutide" (some true) (some 6) (some 244) 20151217,
    rowOfRun_start "P124" "NCT02973100" "dulaglutide" (some true) (some 7) (some 79) 20180824,
    rowOfRun_start "P125" "NCT02973100" "dulaglutide" (some true) (some 3) (some 76) 20180824,
    rowOfRun_start "P133" "NCT03131687" "tirzepatide" none (some 2) (some 52) 20190820,
    rowOfRun_start "P134" "NCT03131687" "tirzepatide" none (some 3) (some 51) 20190820,
    rowOfRun_start "P135" "NCT03131687" "tirzepatide" none none none 20190820,
    rowOfRun_start "P136" "NCT03131687" "tirzepatide" none (some 1) (some 55) 20190820,
    rowOfRun_start "P138" "NCT02750410" "dulaglutide" none (some 3) (some 120) 20190916,
    rowOfRun_start "P150" "NCT03495102" "dulaglutide" (some true) (some 45) (some 616) 20200612,
    rowOfRun_start "P151" "NCT03495102" "dulaglutide" (some true) (some 38) (some 614) 20200612,
    rowOfRun_start "P160" "NCT03954834" "tirzepatide" (some true) (some 2) (some 121) 20211020,
    rowOfRun_start "P161" "NCT03954834" "tirzepatide" (some true) (some 1) (some 121) 20211020,
    rowOfRun_start "P162" "NCT03954834" "tirzepatide" (some true) (some 5) (some 121) 20211020],
    intake := { source := "sha256:4c00356f612a1655c2ef413c91f04cb30d706c57dc38cfe08c0b93f9261bc90e", entered := "2026-12-25",
                route := "program: benchmarks/fig2b/tables.py and ae_groups.py", submitter := "Daesere" } }

end Organum.LoopTests

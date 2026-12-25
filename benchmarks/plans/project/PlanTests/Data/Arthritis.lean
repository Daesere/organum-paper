import Organum.Core
import PlanTests.Row

/-!
# One group of a rheumatoid arthritis trial

Written by `organum record` from `data/arthritis.csv`; edit that file, not this one.
-/

namespace Organum.PlanTests

/-- one row of `arthritis`, each column put in the field of its name. -/
def rowOfArthritis (id : String) (trial : String) (medicine : String) (works : Rat) (events : Nat) (patients : Nat) (weeks : Nat) (headache : Bool) (nausea : Bool) (diarrhoea : Bool) (rash : Bool) (constipation : Bool) (dizziness : Bool) (fatigue : Bool) (vomiting : Bool) : Group :=
  { id := id, trial := trial, medicine := medicine, works := works, events := events, patients := patients, weeks := weeks, headache := headache, nausea := nausea, diarrhoea := diarrhoea, rash := rash, constipation := constipation, dizziness := dizziness, fatigue := fatigue, vomiting := vomiting }

/-- One group of a rheumatoid arthritis trial (63 rows). Came from a program: benchmarks/plans/groups.py, from benchmarks/fig2b/arms-v2.jsonl. -/
def arthritis : Record (List Group) :=
  { value :=
   [rowOfArthritis "R01" "NCT00071812" "belimumab" 0.347 5 72 24 true false true false false false true false,
    rowOfArthritis "R02" "NCT00071812" "belimumab" 0.282 6 71 24 true false true false false true true false,
    rowOfArthritis "R03" "NCT00071812" "belimumab" 0.254 5 71 24 true true false false false false true false,
    rowOfArthritis "R04" "NCT00413660" "tofacitinib" 0.4714 1 49 12 false false true false false false false false,
    rowOfArthritis "R05" "NCT00413660" "tofacitinib" 0.5811 1 74 12 false true false true false false false false,
    rowOfArthritis "R06" "NCT00413660" "tofacitinib" 0.56 6 75 12 true true false false false false false false,
    rowOfArthritis "R07" "NCT00413660" "tofacitinib" 0.5588 4 55 12 false true false false false false false false,
    rowOfArthritis "R08" "NCT00413660" "tofacitinib" 0.5634 4 71 12 false false true false false false false false,
    rowOfArthritis "R09" "NCT00413660" "tofacitinib" 0.5625 4 67 12 true false false false false false false true,
    rowOfArthritis "R10" "NCT00430495" "atacicept" 0.391 5 64 26 false false true false false false false false,
    rowOfArthritis "R11" "NCT00430495" "atacicept" 0.303 9 66 26 true true true false true false false false,
    rowOfArthritis "R12" "NCT00430495" "atacicept" 0.274 8 62 26 true true true false false false false false,
    rowOfArthritis "R13" "NCT00595413" "atacicept" 0.449 4 78 26 true false false false false false false false,
    rowOfArthritis "R14" "NCT00595413" "atacicept" 0.577 7 78 26 true false false false false false false false,
    rowOfArthritis "R15" "NCT00717236" "certolizumab" 0.511 52 846 12 true false false false false false false false,
    rowOfArthritis "R16" "NCT00791921" "certolizumab" 0.672 13 116 12 false false false true false false false false,
    rowOfArthritis "R17" "NCT00791999" "certolizumab" 0.625 3 72 12 false false false false false false false false,
    rowOfArthritis "R18" "NCT00791999" "certolizumab" 0.768 4 82 12 false false false false false false false false,
    rowOfArthritis "R19" "NCT00791999" "certolizumab" 0.776 5 85 12 false false false false false false false false,
    rowOfArthritis "R20" "NCT00853385" "tofacitinib" 0.5255 10 253 26 false false false false false false false false,
    rowOfArthritis "R21" "NCT01359943" "secukinumab" 0.534 2 88 12 false false false false false false false false,
    rowOfArthritis "R22" "NCT01359943" "secukinumab" 0.449 3 89 12 false false false false false false false false,
    rowOfArthritis "R23" "NCT01426789" "secukinumab" 0.452 4 68 12 false false false false false false false false,
    rowOfArthritis "R24" "NCT01469013" "baricitinib" 0.77 1 24 12 false false false false false false false false,
    rowOfArthritis "R25" "NCT01706926" "mavrilimumab" 0.612 5 85 24 false false false false false false false false,
    rowOfArthritis "R26" "NCT01706926" "mavrilimumab" 0.734 2 79 24 true false false false false false false false,
    rowOfArthritis "R27" "NCT01706926" "mavrilimumab" 0.506 4 81 24 true false false false false false false false,
    rowOfArthritis "R28" "NCT01710358" "baricitinib" 0.696 26 487 12 false false false false false false false false,
    rowOfArthritis "R29" "NCT01721044" "baricitinib" 0.554 19 177 12 true true false false false false false false,
    rowOfArthritis "R30" "NCT01721057" "baricitinib" 0.659 6 229 12 true false false false false false false false,
    rowOfArthritis "R31" "NCT01721057" "baricitinib" 0.617 12 227 12 false false false false false false false false,
    rowOfArthritis "R32" "NCT01895309" "sb4" 0.781 18 299 24 false false false false false false false false,
    rowOfArthritis "R33" "NCT01936181" "sb2" 0.641 36 290 30 true false false false false false false false,
    rowOfArthritis "R34" "NCT02066389" "upadacitinib" 0.816 1 50 12 true false true false false false false false,
    rowOfArthritis "R35" "NCT02066389" "upadacitinib" 0.766 3 50 12 false false false false false false false false,
    rowOfArthritis "R36" "NCT02066389" "upadacitinib" 0.816 2 49 12 false false false false false false false false,
    rowOfArthritis "R37" "NCT02066389" "upadacitinib" 0.646 0 50 12 false false false false false false false false,
    rowOfArthritis "R38" "NCT02066389" "upadacitinib" 0.735 2 50 12 false false false false false false false false,
    rowOfArthritis "R39" "NCT02141997" "abt-122" 0.768 0 56 12 false false false false false false false false,
    rowOfArthritis "R40" "NCT02141997" "abt-122" 0.818 2 55 12 false false false false false false false false,
    rowOfArthritis "R41" "NCT02141997" "abt-122" 0.655 2 55 12 true false true false false false false false,
    rowOfArthritis "R42" "NCT02167139" "sb5" 0.724 9 268 24 false false false false false false false false,
    rowOfArthritis "R43" "NCT02265705" "baricitinib" 0.586 4 145 12 false false false false false false false false,
    rowOfArthritis "R44" "NCT02305849" "peficitinib" 0.586 5 174 12 false false false false false false false false,
    rowOfArthritis "R45" "NCT02305849" "peficitinib" 0.644 3 174 12 false false false false false false false false,
    rowOfArthritis "R46" "NCT02308163" "peficitinib" 0.577 3 104 12 false false false false false false false false,
    rowOfArthritis "R47" "NCT02308163" "peficitinib" 0.745 2 102 12 false false false false false false false false,
    rowOfArthritis "R48" "NCT02706873" "upadacitinib" 0.757 16 317 12 false true false false false false false false,
    rowOfArthritis "R49" "NCT02706873" "upadacitinib" 0.771 20 314 12 false false false false false false false false,
    rowOfArthritis "R50" "NCT02873936" "filgotinib" 0.575 8 153 12 true true false false false false false false,
    rowOfArthritis "R51" "NCT02873936" "filgotinib" 0.66 6 147 12 true false false false false false false false,
    rowOfArthritis "R52" "NCT02886728" "filgotinib" 0.802 13 207 24 false true true false false false false false,
    rowOfArthritis "R53" "NCT02886728" "filgotinib" 0.81 26 416 24 true true false false false false false false,
    rowOfArthritis "R54" "NCT02886728" "filgotinib" 0.781 17 210 24 false true false false false false false false,
    rowOfArthritis "R55" "NCT02889796" "filgotinib" 0.698 40 480 12 false false false false false false false false,
    rowOfArthritis "R56" "NCT02889796" "filgotinib" 0.766 35 475 12 false true false false false false false false,
    rowOfArthritis "R57" "NCT02960438" "e6011" 0.481 2 54 12 false false false false false false false false,
    rowOfArthritis "R58" "NCT03233230" "evobrutinib" 0.592 2 98 12 true false false false false false false false,
    rowOfArthritis "R59" "NCT03233230" "evobrutinib" 0.596 1 99 12 true false false false false false false false,
    rowOfArthritis "R60" "NCT03233230" "evobrutinib" 0.51 2 96 12 true false false false false false false false,
    rowOfArthritis "R61" "NCT05460832" "mbs2320" 0.424 0 63 12 false false false false false false false false,
    rowOfArthritis "R62" "NCT05460832" "mbs2320" 0.577 2 61 12 false true false false false false false false,
    rowOfArthritis "R63" "NCT05460832" "mbs2320" 0.492 0 62 12 false false false false false false false false],
    intake := { source := "sha256:d50a7211b2e9276f85d3834b90afe2d5a6886b2f6946f584c334f8fbef479012", entered := "2026-12-25",
                route := "program: benchmarks/plans/groups.py, from benchmarks/fig2b/arms-v2.jsonl", submitter := "Daesere" } }

end Organum.PlanTests

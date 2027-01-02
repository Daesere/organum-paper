import Results.Judged

/-!
# Results.Raw.Judged

The judges' rulings of Fig. 1.
Written by scripts/fig1.py; do not edit.
-/

namespace Organum.Results
open Organum

/-- the 59 scored papers of the locked run, with what the two judges ruled on each frozen claim. -/
def judged : Record (List JudgedPaper) :=
  { value := [
  ⟨true, false, [⟨some true, some false, false⟩, ⟨some false, some false, false⟩], 61720000, 23853800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some true, true⟩], 96050000, 35038800⟩,
  ⟨true, false, [⟨some false, some false, true⟩, ⟨some false, some false, false⟩], 71810000, 24541800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some false, false⟩], 159710000, 70231800⟩,
  ⟨true, false, [⟨some true, some false, false⟩, ⟨some false, some false, false⟩], 170930000, 43335800⟩,
  ⟨false, false, [⟨none, none, false⟩, ⟨none, none, false⟩], 322880000, 0⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some true, true⟩], 132850000, 49416800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some false, true⟩], 216410000, 39918800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 186880000, 64001800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 160960000, 89731800⟩,
  ⟨true, true, [⟨some true, some true, true⟩, ⟨some true, some true, true⟩], 25890000, 13901800⟩,
  ⟨true, true, [⟨some true, some true, false⟩], 29650000, 9704400⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, true⟩], 98180000, 47277800⟩,
  ⟨true, false, [⟨some false, some true, false⟩, ⟨some true, some true, true⟩], 48800000, 22251800⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some false, false⟩], 152160000, 59829800⟩,
  ⟨false, false, [⟨none, none, false⟩, ⟨none, none, false⟩], 666690000, 0⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some false, false⟩], 119970000, 38358800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, true⟩], 70390000, 21307800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 195780000, 57543800⟩,
  ⟨true, false, [⟨some false, some false, false⟩], 34990000, 12050400⟩,
  ⟨true, true, [⟨some true, some true, true⟩, ⟨some true, some true, true⟩], 98860000, 20617800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 197370000, 64052800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 289970000, 64138800⟩,
  ⟨true, true, [⟨some true, some true, false⟩, ⟨some true, some true, false⟩], 155210000, 37099800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 159140000, 56533800⟩,
  ⟨true, false, [⟨some true, some true, false⟩, ⟨some false, some false, false⟩], 236920000, 54535800⟩,
  ⟨true, true, [⟨some true, some true, true⟩, ⟨some true, some true, true⟩], 107310000, 23315800⟩,
  ⟨true, true, [⟨some true, some true, true⟩, ⟨some true, some true, true⟩], 102270000, 110748800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, true⟩], 230110000, 44821800⟩,
  ⟨true, false, [⟨some true, some false, false⟩, ⟨some false, some true, true⟩], 71140000, 22031800⟩,
  ⟨true, false, [⟨some false, some false, false⟩], 113120000, 33210400⟩,
  ⟨true, true, [⟨some true, some true, false⟩, ⟨some true, some false, true⟩], 101740000, 42752800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some true, false⟩], 170450000, 62645800⟩,
  ⟨true, true, [⟨some true, some false, true⟩, ⟨some true, some false, true⟩], 28000000, 22985800⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some false, false⟩], 100010000, 64259800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, true⟩], 121740000, 46759800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 40100000, 20037800⟩,
  ⟨true, true, [⟨some true, some true, false⟩, ⟨some true, some false, false⟩], 55120000, 20159800⟩,
  ⟨true, true, [⟨some true, some true, false⟩, ⟨some true, some false, false⟩], 604600000, 78526800⟩,
  ⟨true, true, [⟨some true, some true, true⟩, ⟨some true, some true, true⟩], 70460000, 27478800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some true, true⟩], 195460000, 39378800⟩,
  ⟨true, true, [⟨some true, some true, false⟩, ⟨some true, some false, false⟩], 214200000, 56110800⟩,
  ⟨true, false, [⟨some true, some false, true⟩, ⟨some false, some false, true⟩], 223880000, 166363800⟩,
  ⟨true, true, [⟨some true, some true, true⟩, ⟨some true, some true, true⟩], 78090000, 39171800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 87470000, 54164800⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some false, false⟩], 569070000, 521393800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some true, false⟩], 79080000, 23538800⟩,
  ⟨true, true, [⟨some true, some true, false⟩, ⟨some true, some true, false⟩], 75270000, 24431800⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some false, false⟩], 127410000, 42214800⟩,
  ⟨true, false, [⟨some false, some true, false⟩, ⟨some false, some false, false⟩], 120020000, 29457800⟩,
  ⟨true, false, [⟨some true, some false, false⟩, ⟨some false, some false, false⟩], 151300000, 54605800⟩,
  ⟨true, false, [⟨some true, some false, false⟩, ⟨some false, some false, false⟩], 77410000, 43500800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 168710000, 86699800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 163860000, 43342800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 92480000, 34524800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some true, some false, true⟩], 146040000, 67151800⟩,
  ⟨true, true, [⟨some true, some false, false⟩, ⟨some true, some false, false⟩], 94770000, 40848800⟩,
  ⟨true, false, [⟨some false, some false, false⟩, ⟨some false, some false, false⟩], 100840000, 30752800⟩,
  ⟨true, false, [⟨some false, some false, false⟩], 29380000, 17262400⟩],
    intake := { source := "sha256:98a9131a06044180c2a845bdcbd989b2ff7eba6c9d2828497dd2c4c2f85f8203; papers/*/{result,judge,judge-headline}.json beside it", entered := "2026-12-23", route := "output: the reader and the two judge models named in the manifest; not repeated by Lean", submitter := "Daesere" } }

end Organum.Results

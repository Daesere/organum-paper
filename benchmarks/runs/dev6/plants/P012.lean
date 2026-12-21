import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4200102617_intake : Intake :=
  { source := "sha256:34680db54273b465b7c6b05d9fd42d0f3d114a5a188c492f0b924dcfa6da2e05", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+31cbfd6ecee6", submitter := "organum-reader" }

/-- Which recorded cases a crime hot-spot analysis was run on, by time of day.
    `allCases` is the analysis of all cases of the year, not split by time of day;
    `daytime` and `nighttime` are the analyses restricted to cases that happened
    during the daytime or the nighttime. -/
inductive CaseTimeWindow where
  | allCases
  | daytime
  | nighttime
  deriving Repr, DecidableEq

/-- One police-station sector's output from an Optimized Hot Spot Analysis
    (the ArcGIS tool based on the Getis–Ord local statistic, which gives each
    feature a z-score, a p-value and a confidence-level bin corrected with the
    False Discovery Rate method), run on the counts of recorded crime cases
    located by police-station and police-station-sector boundaries. Only the
    z-score and p-value the paper reports for the sector are held; the sector's
    case count is not. -/
structure HotSpotSectorResult where
  /-- the district the analysis covers -/
  district : String
  /-- the police station whose boundary contains the sector -/
  policeStation : String
  /-- the sector's label within that police station's boundary -/
  sector : String
  /-- the year of the cases analysed -/
  year : Nat
  /-- the crime type whose cases were analysed -/
  crime : String
  /-- which cases, by time of day, the analysis was run on -/
  window : CaseTimeWindow
  /-- the z-score reported for the sector, in standard deviations -/
  zScore : Rat
  /-- the p-value reported for the sector (a probability) -/
  pValue : Rat
  /-- where the value is reported -/
  reportedIn : String

/-- The paper's test for a hot spot: high values mean hot spots, so the z-score
    is positive, and "An area is classified as a hot spot area if the significant
    value of p-value is p <0.05 at a 95 percent confidence level." -/
def HotSpotSectorResult.isHotSpot (r : HotSpotSectorResult) : Bool :=
  decide (0 < r.zScore) && decide (r.pValue < 0.05)

/-- a row of Table 2: all 2015 burglary cases, Northeast Penang Island District. -/
private def W4200102617_penangRow (station sector : String) (z p : Rat) : HotSpotSectorResult :=
  { district := "Northeast Penang Island District", policeStation := station, sector := sector,
    year := 2015, crime := "burglary", window := .allCases, zScore := z, pValue := p,
    reportedIn := "this paper, Table 2" }

/-- a row of Table 4: all 2015 burglary cases, Kuching District. -/
private def W4200102617_kuchingRow (station sector : String) (z p : Rat) : HotSpotSectorResult :=
  { district := "Kuching District", policeStation := station, sector := sector,
    year := 2015, crime := "burglary", window := .allCases, zScore := z, pValue := p,
    reportedIn := "this paper, Table 4" }

/-- a row of Table 5: 2015 burglary cases split by time of day, Kuching District. -/
private def W4200102617_kuchingWindowRow (station sector : String) (w : CaseTimeWindow) (z p : Rat) :
    HotSpotSectorResult :=
  { district := "Kuching District", policeStation := station, sector := sector,
    year := 2015, crime := "burglary", window := w, zScore := z, pValue := p,
    reportedIn := "this paper, Table 5" }

/-- Table 2, Jelutong Police Station (Sector 27): all 2015 burglary cases, Northeast Penang Island District. -/
def R2dfe3fed34fdf702 : Record HotSpotSectorResult :=
  { value := W4200102617_penangRow "Jelutong Police Station" "27" (5.430675 : Rat) (0.000000 : Rat),
    intake := W4200102617_intake }

/-- Table 2, Jelutong Police Station (Sector 23): all 2015 burglary cases, Northeast Penang Island District. -/
def Rae7d96621139644f : Record HotSpotSectorResult :=
  { value := W4200102617_penangRow "Jelutong Police Station" "23" (2.94293 : Rat) (0.003251 : Rat),
    intake := W4200102617_intake }

/-- Table 2, Jelutong Police Station (Sector 28): all 2015 burglary cases, Northeast Penang Island District.  Taken from an earlier study that the paper cites. -/
def R6df7f575337fdcce : Record HotSpotSectorResult :=
  { value := W4200102617_penangRow "Jelutong Police Station" "28" (2.679146 : Rat) (0.007381 : Rat),
    intake := W4200102617_intake }

/-- Table 2, Jelutong Police Station (Sector 29): all 2015 burglary cases, Northeast Penang Island District. -/
def Rc1289612ac32f3f7 : Record HotSpotSectorResult :=
  { value := W4200102617_penangRow "Jelutong Police Station" "29" (3.554131 : Rat) (0.000379 : Rat),
    intake := W4200102617_intake }

/-- Table 2, Ayer Itam Police Station (Sector F): all 2015 burglary cases, Northeast Penang Island District. -/
def R6ee8fa472dab7ab2 : Record HotSpotSectorResult :=
  { value := W4200102617_penangRow "Ayer Itam Police Station" "F" (3.132625 : Rat) (0.001733 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 1): all 2015 burglary cases, Kuching District. -/
def Rff1a3d93da4f9dcf : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "1" (-2.600071 : Rat) (0.00932 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 2): all 2015 burglary cases, Kuching District. -/
def R69c0bcbaeb40d356 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "2" (-2.600071 : Rat) (0.00932 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 3): all 2015 burglary cases, Kuching District. -/
def R898721e1cf34b6e8 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "3" (-2.631259 : Rat) (0.008507 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 4): all 2015 burglary cases, Kuching District. -/
def R4b05b3d25b0595ea : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "4" (-2.366861 : Rat) (0.01794 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 5): all 2015 burglary cases, Kuching District. -/
def R3c6f6851bbcd2287 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "5" (-3.19302 : Rat) (0.001408 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 6): all 2015 burglary cases, Kuching District. -/
def R832f1bbc2a0f5001 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "6" (-3.328743 : Rat) (0.000872 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Tabuan Jaya Police Station (Sector 7): all 2015 burglary cases, Kuching District. -/
def Rca8610239d7ef020 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Tabuan Jaya Police Station" "7" (-3.514273 : Rat) (0.000441 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Sentral Police Station (Sector 4): all 2015 burglary cases, Kuching District. -/
def R8258ab8b916bbf25 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Sentral Police Station" "4" (-3.542051 : Rat) (0.000397 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Sentral Police Station (Sector 7): all 2015 burglary cases, Kuching District. -/
def R803d198d8cec28c1 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Sentral Police Station" "7" (-2.75646 : Rat) (0.005843 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Sekama Police Station (Sector 1): all 2015 burglary cases, Kuching District. -/
def Rfdc94a22ec36c3cc : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Sekama Police Station" "1" (-2.843574 : Rat) (0.004461 : Rat),
    intake := W4200102617_intake }

/-- Table 4, Sentral Police Station (Sector 5): all 2015 burglary cases, Kuching District. -/
def R49e70df65fc18088 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingRow "Sentral Police Station" "5" (-3.19302 : Rat) (0.001408 : Rat),
    intake := W4200102617_intake }

/-- Table 5, Santubong Police Station (Sector 5): 2015 burglary cases during daytime, Kuching District. -/
def Rf7dddd7ef30735f4 : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingWindowRow "Santubong Police Station" "5" .daytime (2.44755 : Rat) (0.01438 : Rat),
    intake := W4200102617_intake }

/-- Table 5, Gita Police Station (Sector 2): 2015 burglary cases during nighttime, Kuching District. -/
def Rb340dbbc7c8d8bbb : Record HotSpotSectorResult :=
  { value := W4200102617_kuchingWindowRow "Gita Police Station" "2" .nighttime (3.19106 : Rat) (0.00142 : Rat),
    intake := W4200102617_intake }

/-- the sectors Table 2 reports for the all-cases 2015 burglary analysis of the
    Northeast Penang Island District. -/
def W4200102617_penangOverall : List (Record HotSpotSectorResult) :=
  [R2dfe3fed34fdf702, Rae7d96621139644f, R6df7f575337fdcce, Rc1289612ac32f3f7, R6ee8fa472dab7ab2]

/-- the sectors Table 4 reports for the all-cases 2015 burglary analysis of
    Kuching District (the paper says the remaining areas are not significant). -/
def W4200102617_kuchingOverall : List (Record HotSpotSectorResult) :=
  [Rff1a3d93da4f9dcf, R69c0bcbaeb40d356, R898721e1cf34b6e8, R4b05b3d25b0595ea,
   R3c6f6851bbcd2287, R832f1bbc2a0f5001, Rca8610239d7ef020, R8258ab8b916bbf25,
   R803d198d8cec28c1, Rfdc94a22ec36c3cc, R49e70df65fc18088]

/-- Claim 1: The spatial analysis revealed that there are five (5) sectors identified as hot spots for the Northeast Penang Island District which involve Jelutong Police Station boundary and Ayer Itam Police Station boundary, while none of the areas identified as hot spot areas in Kuching District.

    Reading: the all-cases 2015 Optimized Hot Spot Analysis (Tables 2 and 4),
    the analysis in which the Northeast Penang Island District has five hot-spot
    sectors. A hot spot is tested with the paper's criterion (`isHotSpot`), and
    "none ... in Kuching District" is taken over the sectors Table 4 reports.
    Under the other reading, the analyses split by daytime and nighttime, the
    Kuching part would not hold: Table 5 reports Santubong Police Station
    (Sector 5, daytime) and Gita Police Station (Sector 2, nighttime) as hot
    spots (records `Rf7dddd7ef30735f4`, `Rb340dbbc7c8d8bbb`). -/
theorem W4200102617_claim_1 :
    (W4200102617_penangOverall.filter (fun r => r.value.isHotSpot)).length = 5 ∧
    (∃ r ∈ W4200102617_penangOverall,
        r.value.isHotSpot = true ∧ r.value.policeStation = "Jelutong Police Station") ∧
    (∃ r ∈ W4200102617_penangOverall,
        r.value.isHotSpot = true ∧ r.value.policeStation = "Ayer Itam Police Station") ∧
    W4200102617_kuchingOverall.all (fun r => !r.value.isHotSpot) = true :=
  ⟨by decide +kernel,
   ⟨R2dfe3fed34fdf702, List.Mem.head _, by decide +kernel, rfl⟩,
   ⟨R6ee8fa472dab7ab2,
     List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))),
     by decide +kernel, rfl⟩,
   by decide +kernel⟩

end Organum

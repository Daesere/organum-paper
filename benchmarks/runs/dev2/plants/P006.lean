import Organum.Core
import Organum.W2898260170

namespace Organum

/-- how this file came in. -/
def W4296551078_intake : Intake :=
  { source := "sha256:d5121b490a38f4092e90677531dde1166e34542c2613e7e3eeddd22dc420a5ed", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0+6c874161497e", submitter := "organum-reader" }

/-- a collection of microbial isolates as a paper describes it: what was isolated, from
    which material and hosts, where, when and how. It differs from `PatientCohort`, whose
    members are patients: here the members are isolates recovered from samples. -/
structure IsolateCollection where
  /-- the organisms recovered, as named in the paper -/
  organisms : List String
  /-- the material the isolates were recovered from -/
  material : String
  /-- the host species sampled -/
  hosts : List String
  /-- where the hosts come from -/
  region : String
  /-- the period of sampling or processing, as stated -/
  period : String
  /-- how the samples were obtained and selected, as stated -/
  selection : List String
  /-- the number of samples cultured -/
  samplesCultured : Nat
  /-- the total number of isolates; `none` if the paper does not state it -/
  isolateCount : Option Nat
  /-- how the isolates were identified, as stated -/
  identification : String
  /-- where the description comes from -/
  origin : ReportedOrigin

/-- how antimicrobial susceptibility was tested in the laboratory. -/
structure SusceptibilityTestMethod where
  /-- the name of the assay -/
  assay : String
  /-- the growth medium -/
  medium : String
  /-- the guideline followed -/
  guideline : ReportedOrigin
  /-- the breakpoints used to call an isolate resistant; `none` if not stated -/
  breakpoints : Option String

/-- the reported result of testing a collection of isolates against one antimicrobial agent:
    how many were susceptible and how many resistant, with the percentages as printed.
    The printed percentages are kept apart from the counts, since they may disagree. -/
structure SusceptibilityTally where
  /-- the collection the tested isolates belong to -/
  isolates : IsolateCollection
  /-- how susceptibility was tested -/
  method : SusceptibilityTestMethod
  /-- the antimicrobial agent -/
  agent : String
  /-- the amount of agent used in the test, with its unit; `none` if not stated -/
  agentAmount : Option String
  /-- the number of susceptible isolates -/
  susceptible : Nat
  /-- the printed percentage of susceptible isolates -/
  susceptiblePercent : Rat
  /-- the number of resistant isolates -/
  resistant : Nat
  /-- the printed percentage of resistant isolates -/
  resistantPercent : Rat
  /-- the part of the paper that gives the result -/
  statedIn : String
  /-- where the result was first reported -/
  origin : ReportedOrigin

/-- what one passage of a paper says about the percentages of isolates resistant to several
    agents. It differs from `SusceptibilityTally`, which gives counts for a single agent:
    a passage gives percentages only, and two passages may print different ones. -/
structure ResistancePercentagesStatement where
  /-- the isolates the passage is about -/
  isolates : IsolateCollection
  /-- the passage's own words for the degree of resistance -/
  wording : String
  /-- each agent named, with the percentage of resistant isolates printed for it -/
  percentages : List (String × Rat)
  /-- the part of the paper that says so -/
  statedIn : String
  /-- where the percentages were first reported -/
  origin : ReportedOrigin

/-- most isolates of the tally are resistant: the resistant ones are more than half of those
    reported as either susceptible or resistant. This is the ordinary meaning of "most",
    not a breakpoint or a grade of resistance. -/
def SusceptibilityTally.MostlyResistant (t : SusceptibilityTally) : Prop :=
  t.susceptible + t.resistant ≤ 2 * t.resistant

/-- the tally `t` reports that the isolates of collection `c` were mostly resistant to
    `agent`, with `percent` as the printed percentage of resistant isolates. It adds to
    `SusceptibilityTally.MostlyResistant` which isolates, agent and percentage are meant. -/
def ReportsMostlyResistant (t : SusceptibilityTally) (c : IsolateCollection)
    (agent : String) (percent : Rat) : Prop :=
  t.isolates = c ∧ t.agent = agent ∧ t.resistantPercent = percent ∧ t.MostlyResistant

/-- the isolates from mastitic milk of cattle and buffaloes of Khyber Pakhtunkhwa, as this
    paper describes them. -/
def kpkMastiticMilkIsolates : IsolateCollection :=
  { organisms :=
      [ "Staphylococci spp.", "Escherichia coli", "Streptococcus spp.", "Klebsiella spp.",
        "Salmonella spp.", "Proteus spp.", "Candida spp." ]
    material := "milk samples from animals with mastitis (mastitic milk)"
    hosts := ["cattle", "buffaloes (Bubalus bubalis)"]
    region := "different areas of Khyber Pakhtunkhwa, Pakistan"
    period := "samples processed during July, 2019 to June, 2020"
    selection :=
      [ "1013 milk samples (726 cattle, 287 buffaloes) collected directly from the animals or brought by the owners/farm managers",
        "aseptic milk samples from individual small farmers with 01 to 03 cattle or buffaloes",
        "clinical mastitis detected by visual observations and abnormal changes in milk; subclinical mastitis diagnosed with the California mastitis test",
        "541 samples from mastitic animals were further cultured; how these were chosen is not stated" ]
    samplesCultured := 541
    isolateCount := none
    identification := "identification of bacterial isolates up to the level of genus, as described earlier (Ali et al., 2021)"
    origin := .thisPaper }

/-- the disc diffusion test as this paper describes it. -/
def kirbyBauerMuellerHintonClsi2014 : SusceptibilityTestMethod :=
  { assay := "Kirby-Bauer disc diffusion assay"
    medium := "Mueller-Hinton agar (Oxoid, Thermo Scientific Inc. USA)"
    guideline := .cited "CLSI, 2014. Performance standards for antimicrobial susceptibility testing. Wayne, PA: Clinical and Laboratory Standard Institute. CLSI document M100–S124."
    breakpoints := none }

/-- the isolates studied. -/
def Re4a6a5ee70985988 : Record IsolateCollection :=
  { value := kpkMastiticMilkIsolates
    intake := W4296551078_intake }

/-- ampicillin: susceptible and resistant isolates in Table 4. -/
def R9f148aa08587dca9 : Record SusceptibilityTally :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        method := kirbyBauerMuellerHintonClsi2014
        agent := "ampicillin"
        agentAmount := some "10 μg"
        susceptible := 8
        susceptiblePercent := 3.5
        resistant := 220
        resistantPercent := 96.5
        statedIn := "Table 4"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- sulphamethoxazole: susceptible and resistant isolates in Table 4. The percentages are as
    printed, although they add up to 100.1. -/
def Rf414432b375e592a : Record SusceptibilityTally :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        method := kirbyBauerMuellerHintonClsi2014
        agent := "sulphamethoxazole"
        agentAmount := some "300 μg"
        susceptible := 6
        susceptiblePercent := 3.6
        resistant := 163
        resistantPercent := 96.5
        statedIn := "Table 4"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- streptomycin: susceptible and resistant isolates in Table 4. -/
def Rde684dca9789a35c : Record SusceptibilityTally :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        method := kirbyBauerMuellerHintonClsi2014
        agent := "streptomycin"
        agentAmount := some "10 μg"
        susceptible := 7
        susceptiblePercent := 4.9
        resistant := 135
        resistantPercent := 95.1
        statedIn := "Table 4"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- oxytetracycline: susceptible and resistant isolates in Table 4. -/
def Rcdc92bb78c98741f : Record SusceptibilityTally :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        method := kirbyBauerMuellerHintonClsi2014
        agent := "oxytetracycline"
        agentAmount := some "30 μg"
        susceptible := 36
        susceptiblePercent := 15.0
        resistant := 204
        resistantPercent := 85.0
        statedIn := "Table 4"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- amoxicillin: susceptible and resistant isolates in Table 4. -/
def Rf63087d2d03691e1 : Record SusceptibilityTally :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        method := kirbyBauerMuellerHintonClsi2014
        agent := "amoxicillin"
        agentAmount := some "20 μg"
        susceptible := 52
        susceptiblePercent := 21.9
        resistant := 185
        resistantPercent := 78.1
        statedIn := "Table 4"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- the percentages of resistant isolates as the Abstract prints them. -/
def R6138b08d78473f4e : Record ResistancePercentagesStatement :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        wording := "mostly resistant"
        percentages :=
          [ ("ampicillin", 96.5), ("sulphamethoxazole", 96.5), ("streptomycin", 95.1),
            ("oxytetracycline", 85), ("amoxicillin", 78.1) ]
        statedIn := "Abstract"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- the percentages of resistant isolates as the Results text prints them. The one for
    sulphamethoxazole differs from that in the Abstract and Table 4. -/
def Rd9cf4d4141499b74 : Record ResistancePercentagesStatement :=
  { value :=
      { isolates := kpkMastiticMilkIsolates
        wording := "highly resistant"
        percentages :=
          [ ("ampicillin", 96.5), ("sulphamethoxazole", 96.4), ("streptomycin", 95.1),
            ("oxytetracycline", 85), ("amoxicillin", 78.1) ]
        statedIn := "Results and Discussion, Antimicrobial resistance and susceptibility of bacterial pathogens"
        origin := .thisPaper }
    intake := W4296551078_intake }

/-- The claim: the isolated bacteria were mostly resistant to ampicillin (96.5%),
    sulphamethoxazole (96.5%), streptomycin (95.1%), oxytetracycline (85%) and amoxicillin
    (78.1%). For each agent it states that more than half of the isolates reported in Table 4
    were resistant, and that the printed percentage is the one in the claim. "Mostly" is read
    as "most of the isolates"; no ranking against the other agents tested is stated. The
    percentages are stated as printed, not as recomputed from the counts: for
    sulphamethoxazole the counts 163 and 6 give 96.4 when rounded, which is what the
    Results text prints. -/
theorem W4296551078_claim :
    ReportsMostlyResistant R9f148aa08587dca9.value Re4a6a5ee70985988.value
      "ampicillin" 96.5 ∧
    ReportsMostlyResistant Rf414432b375e592a.value Re4a6a5ee70985988.value
      "sulphamethoxazole" 96.5 ∧
    ReportsMostlyResistant Rde684dca9789a35c.value Re4a6a5ee70985988.value
      "streptomycin" 95.1 ∧
    ReportsMostlyResistant Rcdc92bb78c98741f.value Re4a6a5ee70985988.value
      "oxytetracycline" 85.0 ∧
    ReportsMostlyResistant Rf63087d2d03691e1.value Re4a6a5ee70985988.value
      "amoxicillin" 78.1 := by
  unfold ReportsMostlyResistant SusceptibilityTally.MostlyResistant
  exact ⟨⟨rfl, rfl, by decide +kernel, by decide +kernel⟩,
         ⟨rfl, rfl, by decide +kernel, by decide +kernel⟩,
         ⟨rfl, rfl, by decide +kernel, by decide +kernel⟩,
         ⟨rfl, rfl, by decide +kernel, by decide +kernel⟩,
         ⟨rfl, rfl, by decide +kernel, by decide +kernel⟩⟩

end Organum

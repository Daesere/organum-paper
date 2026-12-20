import Organum.Core
import Organum.W2898260170

namespace Organum

/-- how this file came in. -/
def W2298418696_intake : Intake :=
  { source := "sha256:c626c058f8002cce3ecfb4cd8d8e82479f3303db0bbc7fd3de539ee375768f67", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0+145081047307", submitter := "organum-reader" }

/-- a piece of ethnographic fieldwork as a paper describes it. It differs from `PatientCohort`,
    which describes a group of people selected by criteria: here the thing described is the
    researchers' presence in a setting and what they took part in. -/
structure EthnographicFieldwork where
  /-- the approach, as stated -/
  approach : String
  /-- where the fieldwork took place, as far as stated -/
  setting : String
  /-- the period, as stated -/
  period : String
  /-- what the researchers took part in or carried out, each with its stated number -/
  activities : List (String × Nat)
  /-- which material the paper's analysis is based on, as stated -/
  basis : String
  /-- how access came about, as stated -/
  access : String
  /-- where the description comes from -/
  origin : ReportedOrigin

/-- a practice carried on in one particular institution, with the arena where it is observed and
    the matters it handles. It differs from `EthnographicFieldwork`, which is the study of a
    setting: this is what is studied. -/
structure LocalPractice where
  /-- what the practice is called -/
  name : String
  /-- the institution it belongs to -/
  setting : String
  /-- the arena in which it is observed -/
  arena : String
  /-- the matters handled there, as stated -/
  matters : List String

/-- words a paper quotes from a participant, with the participant's role. -/
structure QuotedRemark where
  /-- the role of the speaker, as stated -/
  speaker : String
  /-- the words, in the original language -/
  words : String

/-- one case that researchers observed being deliberated and decided by a group. It differs from
    `QuotedRemark`, which is a single utterance: this is the whole case, from request to
    outcome. -/
structure ObservedDeliberation where
  /-- the label the paper gives the case -/
  label : String
  /-- the fieldwork in which it was observed -/
  fieldwork : EthnographicFieldwork
  /-- the practice it is a case of -/
  practice : LocalPractice
  /-- how the case was selected for the paper, as far as stated -/
  selection : String
  /-- what is asked for -/
  request : String
  /-- what was presented about the applicant, as stated -/
  presented : List String
  /-- the remarks quoted from the deliberation -/
  remarks : List QuotedRemark
  /-- the outcome, as stated -/
  outcome : String

/-- a category of meaning that an interpretive study uses in its analysis. -/
structure MeaningCategory where
  /-- the category in English -/
  name : String
  /-- the term in the paper's own language -/
  originalTerm : String
  deriving DecidableEq

/-- a way in which a category of meaning enters a practice of assessing and deciding. -/
inductive CategoryRole where
  /-- it counts in favour of the person or request assessed -/
  | weighsFor
  /-- it, or the lack of it, counts against the person or request assessed -/
  | weighsAgainst
  /-- it is demanded before something else can be granted or regained -/
  | precondition
  /-- the practice itself gives it its form for the person assessed -/
  | formedByPractice
  /-- attention goes to something else in its place -/
  | displaced
  deriving DecidableEq

/-- what the authors of an interpretive study report, as their reading of their material, about
    how a category of meaning enters a practice. It differs from `ObservedDeliberation`, which
    holds what was said and decided: this holds the authors' analysis of it. -/
structure CategoryReading where
  /-- the category read in the material -/
  category : MeaningCategory
  /-- the practice it enters -/
  practice : LocalPractice
  /-- the way it enters, classified from the wording in `wording` -/
  role : CategoryRole
  /-- the authors' words, in the original language -/
  wording : String
  /-- the observed cases the reading is about; empty if it is about the practice in general -/
  cases : List ObservedDeliberation
  /-- the part of the paper that gives the reading -/
  statedIn : String

/-- the category `c` is woven into the practice `p` according to the readings `rs`: at least one of
    them reports a way in which `c` enters `p`. -/
def WovenInto (c : MeaningCategory) (p : LocalPractice) (rs : List CategoryReading) : Prop :=
  ∃ r, r ∈ rs ∧ r.category = c ∧ r.practice = p

/-- the categories `cs` enter the practice `p` in various ways according to the readings `rs`:
    the ways reported are not all the same. It differs from `WovenInto`, which says that one
    category enters, not that the ways differ. -/
def InVariousWays (cs : List MeaningCategory) (p : LocalPractice)
    (rs : List CategoryReading) : Prop :=
  ∃ r, r ∈ rs ∧ ∃ s, s ∈ rs ∧ r.category ∈ cs ∧ s.category ∈ cs ∧
    r.practice = p ∧ s.practice = p ∧ r.role ≠ s.role

/-- trust, including its lack. -/
def trustCategory : MeaningCategory :=
  { name := "trust", originalTerm := "tillit" }

/-- time, including past and future. -/
def timeCategory : MeaningCategory :=
  { name := "time", originalTerm := "tid" }

/-- the process of becoming. -/
def becomingCategory : MeaningCategory :=
  { name := "becoming", originalTerm := "tilblivelse" }

/-- the fieldwork this paper is based on. -/
def prisonCouncilFieldwork : EthnographicFieldwork :=
  { approach := "critical ethnography; participant observation read with concepts from Deleuze (event, berøring, tempo, toner)"
    setting := "a high-security prison for convicted men in Norway; the prison is not named"
    period := "1 1/2 years, from winter 2013 to autumn 2014"
    activities :=
      [ ("council meetings (rådsmøter) attended", 6),
        ("reference group meetings attended", 5),
        ("staff talked with", 15),
        ("inmates talked with", 5) ]
    basis := "the observation material from the council meetings; the conversations gave contextual knowledge"
    access := "the researchers asked the prison management for permission to attend as participant observers; a team leader became their contact"
    origin := .thisPaper }

/-- the local progression and reintegration practices studied, as seen in the prison's council
    meeting. -/
def councilProgressionPractice : LocalPractice :=
  { name := "lokale progresjons- og tilbakeføringspraksiser (local progression and reintegration practices)"
    setting := "a high-security prison for convicted men in Norway"
    arena := "rådsmøtet, the council meeting where staff assess inmates' applications and vote for or against recommending them"
    matters :=
      [ "permisjoner (leave)",
        "overføring til lavere sikkerhet (transfer to lower security)",
        "løslatelse på to-tredjedels tid (release after two thirds of the sentence)" ] }

/-- case 1: a foreign citizen applies for transfer to lower security. -/
def councilCase1 : ObservedDeliberation :=
  { label := "Sak 1"
    fieldwork := prisonCouncilFieldwork
    practice := councilProgressionPractice
    selection := "one of four applications presented; how the four were chosen is not stated"
    request := "transfer to lower security"
    presented :=
      [ "foreign citizen, has served 2 years of the sentence",
        "not previously convicted and no earlier cases",
        "has not been granted escorted outings or leave before",
        "has no plan for the future, but shows good progression after a disciplinary breach some time ago",
        "has over 4 years left to serve",
        "has received advance notice of expulsion" ]
    remarks :=
      [ { speaker := "teamleder"
          words := "rådsmøtets klare anbefaling er at åpen soning kun ønskes for de som skal bli boende i Norge" } ]
    outcome := "the council votes against the application, with one abstention" }

/-- case 2: an inmate with a place in drug treatment applies for release after two thirds of the
    sentence. -/
def councilCase2 : ObservedDeliberation :=
  { label := "Sak 2"
    fieldwork := prisonCouncilFieldwork
    practice := councilProgressionPractice
    selection := "one of four applications presented; how the four were chosen is not stated"
    request := "release on probation after two thirds of the sentence"
    presented :=
      [ "serving a sentence for robbery and breaches of the road traffic act, narcotics and the medicines act",
        "several earlier sentences, serious and long-lasting drug problems",
        "has a place in a treatment institution for one year and seems very motivated",
        "has a partner and a child and wants to work on his role as a father",
        "several escorted outings and short leaves that went well",
        "behaves well on the wing and shows good progression" ]
    remarks :=
      [ { speaker := "fengselsbetjent"
          words := "Var det han som slåss den gangen?" },
        { speaker := "kontaktbetjent"
          words := "Ja, men litt tohodet troll det der" },
        { speaker := "kontaktbetjent"
          words := "Han har vært en hakkekylling og utsatt for mobbing på avdelingen. Han er lite ute i fellesskapet, men fungerer godt i avdelingen" } ]
    outcome := "the council votes unanimously for transfer to serving under § 12, so that he can serve the rest of the sentence in a treatment institution" }

/-- case 3: an inmate applies for leave to visit a grave and his family. -/
def councilCase3 : ObservedDeliberation :=
  { label := "Sak 3"
    fieldwork := prisonCouncilFieldwork
    practice := councilProgressionPractice
    selection := "one of four applications presented; how the four were chosen is not stated"
    request := "leave of 1 1/2 days to visit the grave of a close family member and his family"
    presented :=
      [ "has not had a visit from his family for 13 months",
        "serving a long sentence for homicide",
        "has committed vandalism and made threats in the prison" ]
    remarks :=
      [ { speaker := "rådsmøtedeltaker"
          words := "Har han fått informasjon om at det ikke er lurt å spørre om over et døgn første gang?" },
        { speaker := "rådsmøtedeltaker"
          words := "NN vil ikke delta i utdanning og progresjon inne i fengselet" },
        { speaker := "teamleder"
          words := "Dette er en permisjon uten mål og mening" },
        { speaker := "betjent"
          words := "Han viser ikke vilje" },
        { speaker := "not stated"
          words := "Han må vise intern progresjon først" },
        { speaker := "not stated"
          words := "Er det et innrømma drap?" },
        { speaker := "not stated"
          words := "dette er en sær innsatt, han protesterer mot systemet" },
        { speaker := "not stated"
          words := "Det er grunnen til at han ikke har villet motta besøk og ikke vil delta i aktiviteter." } ]
    outcome := "the council votes unanimously against the application" }

/-- case 4: a first-time inmate applies for release after two thirds of the sentence. -/
def councilCase4 : ObservedDeliberation :=
  { label := "Sak 4"
    fieldwork := prisonCouncilFieldwork
    practice := councilProgressionPractice
    selection := "one of four applications presented; how the four were chosen is not stated"
    request := "release after two thirds of the sentence"
    presented :=
      [ "Norwegian inmate sentenced for vandalism, breach of the road traffic act and violence against a public servant",
        "serving for the first time, no unsettled cases, but debt",
        "somewhat restless behaviour",
        "has completed a drug treatment programme and found housing on his own",
        "contacted old friends while on an escorted outing and lost leisure time for 10 days for it" ]
    remarks :=
      [ { speaker := "teamleder"
          words := "Det som taler for løslatelse er at han er ung, førstegangssoner, har skaffet bolig selv, har oversikt over gjeld, har møter med NAV, og skal ta kontakt med ruskonsulent og psykolog når han kommer ut" },
        { speaker := "sosialkonsulent"
          words := "Han virker troverdig, og ærlig i forhold til rus og kriminalitet." },
        { speaker := "sosialkonsulent"
          words := "Han har liten tid igjen. Det er kun tre måneder til endt tid. Jeg skjønner ikke poenget med å holde ham her lenger." },
        { speaker := "teamleder"
          words := "Jeg har mistillit til nettverket hans utenfor" },
        { speaker := "sosialkonsulent"
          words := "Kan vi endre situasjonen hans på 2 måneder eller er apparatet utenfor bedre i stand til å endre hans situasjon?" },
        { speaker := "teamleder"
          words := "Det må gå 4 måneder før han opparbeider tillit. Juristene vil gi avslag på søknaden når han ikke har hatt permisjon først og hatt et brudd. Derfor bør vi utsette saken inntil videre og melde den på nytt etter gjennomført permisjon." } ]
    outcome := "the council unanimously recommends postponing the case" }

/-- the fieldwork behind the paper. -/
def Rf0bd9c09a6705199 : Record EthnographicFieldwork :=
  { value := prisonCouncilFieldwork
    intake := W2298418696_intake }

/-- the first application observed. -/
def Rcc3318d6eb6428f4 : Record ObservedDeliberation :=
  { value := councilCase1
    intake := W2298418696_intake }

/-- the second application observed. -/
def Red9126e96a708f73 : Record ObservedDeliberation :=
  { value := councilCase2
    intake := W2298418696_intake }

/-- the third application observed. -/
def R332234f4eac04e78 : Record ObservedDeliberation :=
  { value := councilCase3
    intake := W2298418696_intake }

/-- the fourth application observed. -/
def Re5109eda43823551 : Record ObservedDeliberation :=
  { value := councilCase4
    intake := W2298418696_intake }

/-- a team leader on first-time inmates, repeat offenders and trust. -/
def R27abb6981b504a11 : Record QuotedRemark :=
  { value :=
      { speaker := "teamleder"
        words := "Med en førstegangsinnsatt har vi større tro på at det skal gå bra, om vi legger forholdene tilrette når han kommer ut. Dette er annerledes med en som sitter på sin tiende dom, kanskje for den samme kriminaliteten, og som kanskje hadde et brudd i forrige prøveperiode. Da har han jo ikke vist seg tilliten verdig." }
    intake := W2298418696_intake }

/-- trust in case 2: the inmate is classified in a way that earns him the members' trust. -/
def R0d214ca9cd6b8aa4 : Record CategoryReading :=
  { value :=
      { category := trustCategory
        practice := councilProgressionPractice
        role := .weighsFor
        wording := "rådsmøtedeltakerne klassifiserer den innsatte som har en som har brukt tiden i fengsel til å endre sin livssituasjon og dermed oppnår rådsmøtedeltakernes tillit"
        cases := [councilCase2]
        statedIn := "section 6, Toner i spill" }
    intake := W2298418696_intake }

/-- trust in case 3: distrust of the inmate sets the tone against his application. -/
def Rf24a45869976d2ed : Record CategoryReading :=
  { value :=
      { category := trustCategory
        practice := councilProgressionPractice
        role := .weighsAgainst
        wording := "Slik skapes det en tone av mistro og uvilje mot å anbefale hans søknad. Tonen i det fengselsfaglige skjønnet i denne saken preges av mistillit til den innsatte, noe som går på bekostning av å vurdere den omsøkte permisjonens betydning med tanke på progresjon- og tilbakeføring."
        cases := [councilCase3]
        statedIn := "section 5, Sak 3" }
    intake := W2298418696_intake }

/-- trust in case 4: lost trust has to be rebuilt. -/
def R1ba6b30010e33dd7 : Record CategoryReading :=
  { value :=
      { category := trustCategory
        practice := councilProgressionPractice
        role := .precondition
        wording := "I denne saken merker vi oss også hvordan tillit blir snakket fram og koblet til tid. Tap av tillit, som følge av brudd på felles fremstilling, må gjenoppbygges over tid."
        cases := [councilCase4]
        statedIn := "section 5, Sak 4" }
    intake := W2298418696_intake }

/-- time in case 1: the inmate's future is put on hold. -/
def R25236db4c9dd1bb4 : Record CategoryReading :=
  { value :=
      { category := timeCategory
        practice := councilProgressionPractice
        role := .formedByPractice
        wording := "Den innsattes fremtid ble her satt på vent idet saken beveget rådsmøtedeltakerne bort fra rådsmøtets vanlige rytme, der diskusjoner rundt sakens faktiske forhold som regel vies større plass."
        cases := [councilCase1]
        statedIn := "section 5, Sak 1" }
    intake := W2298418696_intake }

/-- time in case 2: the tones of the meeting create an active picture of time. -/
def R8b95cf0ad491f0b8 : Record CategoryReading :=
  { value :=
      { category := timeCategory
        practice := councilProgressionPractice
        role := .formedByPractice
        wording := "tonene skaper et aktivt tidsbilde og en bevegelse i retning av en progresjons- og tilbakeføringspraksis hvor den innsatte skal få hjelp til å takle sitt liv uten rus og kriminalitet"
        cases := [councilCase2]
        statedIn := "section 5, Sak 2" }
    intake := W2298418696_intake }

/-- time in case 4: the council demands time for trust to be regained. -/
def R0044d6e525165297 : Record CategoryReading :=
  { value :=
      { category := timeCategory
        practice := councilProgressionPractice
        role := .precondition
        wording := "At rådsmøtet fremsetter et krav om tid for å gjenvinne tillit, kan i et progresjons- og tilbakeføringsperspektiv leses som å bevege den innsatte inn i et rom hvor tiden står stille."
        cases := [councilCase4]
        statedIn := "section 5, Sak 4" }
    intake := W2298418696_intake }

/-- time in the team leader's account of the council: trust is tied to the past and seems to
    weaken with the number of sentences. -/
def R251967a9a3622c4d : Record CategoryReading :=
  { value :=
      { category := timeCategory
        practice := councilProgressionPractice
        role := .weighsAgainst
        wording := "Slik tillit snakkes frem i denne sammenhengen kobles den til fortid. Tilliten synes å svekkes i takt med antall dommer, uten at den knyttes til en vurdering av den innsattes her og nå situasjon."
        cases := []
        statedIn := "section 6, Toner i spill" }
    intake := W2298418696_intake }

/-- becoming in general: the council meeting as a room where prisoners become, through the way
    they are categorised. -/
def R779f999a2339eef1 : Record CategoryReading :=
  { value :=
      { category := becomingCategory
        practice := councilProgressionPractice
        role := .formedByPractice
        wording := "Slik kan også rådsmøtet, gjennom det som der skjer i øyeblikket, leses som et rom for fangers tilblivelse ved måten den innsatte kategoriseres på. Dette skaper i sin tur betingelser som posisjonerer den innsatte i hans progresjons- og tilbakeføringsprosess."
        cases := []
        statedIn := "section 7, Innsattes tilblivelse, tid & tillit" }
    intake := W2298418696_intake }

/-- becoming in case 3: who the inmate is thought to be takes the place of who he can become. -/
def Rf13076a3ec22fd7d : Record CategoryReading :=
  { value :=
      { category := becomingCategory
        practice := councilProgressionPractice
        role := .displaced
        wording := "Rådsmøtedeltakerne blir mer opptatt av de negative bildene som tegnes av ham; av hvem de mener han er i stedet for hvem de mener han kan bli (Deleuze 1987)."
        cases := [councilCase3]
        statedIn := "section 5, Sak 3" }
    intake := W2298418696_intake }

/-- the recorded readings of trust, time and becoming, in the order recorded. -/
def W2298418696_readings : List CategoryReading :=
  [ R0d214ca9cd6b8aa4.value,
    R25236db4c9dd1bb4.value,
    R779f999a2339eef1.value,
    Rf24a45869976d2ed.value,
    R1ba6b30010e33dd7.value,
    R8b95cf0ad491f0b8.value,
    R0044d6e525165297.value,
    R251967a9a3622c4d.value,
    Rf13076a3ec22fd7d.value ]

/-- The claim: meaningful categories such as trust, time and the process of becoming are, in
    various ways, woven into local progression and reintegration practices ("reversal" renders
    the Norwegian "tilbakeføring"). As in the paper, this is a finding of the authors' reading of
    the council meetings they observed. "In various ways" is taken of the categories together:
    the ways in which they enter the practice are not all the same. -/
theorem W2298418696_claim :
    WovenInto trustCategory councilProgressionPractice W2298418696_readings ∧
    WovenInto timeCategory councilProgressionPractice W2298418696_readings ∧
    WovenInto becomingCategory councilProgressionPractice W2298418696_readings ∧
    InVariousWays [trustCategory, timeCategory, becomingCategory]
      councilProgressionPractice W2298418696_readings := by
  have h1 : R0d214ca9cd6b8aa4.value ∈ W2298418696_readings := by
    unfold W2298418696_readings
    exact List.Mem.head _
  have h2 : R25236db4c9dd1bb4.value ∈ W2298418696_readings := by
    unfold W2298418696_readings
    exact List.Mem.tail _ (List.Mem.head _)
  have h3 : R779f999a2339eef1.value ∈ W2298418696_readings := by
    unfold W2298418696_readings
    exact List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _))
  have c1 : R0d214ca9cd6b8aa4.value.category ∈
      [trustCategory, timeCategory, becomingCategory] := by
    show trustCategory ∈ [trustCategory, timeCategory, becomingCategory]
    exact List.Mem.head _
  have c2 : R25236db4c9dd1bb4.value.category ∈
      [trustCategory, timeCategory, becomingCategory] := by
    show timeCategory ∈ [trustCategory, timeCategory, becomingCategory]
    exact List.Mem.tail _ (List.Mem.head _)
  have d : R0d214ca9cd6b8aa4.value.role ≠ R25236db4c9dd1bb4.value.role := by
    show CategoryRole.weighsFor ≠ CategoryRole.formedByPractice
    decide
  unfold WovenInto InVariousWays
  exact ⟨⟨R0d214ca9cd6b8aa4.value, h1, rfl, rfl⟩,
         ⟨R25236db4c9dd1bb4.value, h2, rfl, rfl⟩,
         ⟨R779f999a2339eef1.value, h3, rfl, rfl⟩,
         ⟨R0d214ca9cd6b8aa4.value, h1, R25236db4c9dd1bb4.value, h2,
          c1, c2, rfl, rfl, d⟩⟩

end Organum

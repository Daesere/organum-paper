import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4361983700_intake : Intake :=
  { source := "sha256:e07553bd63ca6dee40cf19a8f195db14759b0f7a55942e65f4c296e171150c42", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+9702ba8aab39+organum@v0.2.0", submitter := "organum-reader" }

/-- a group of businesses named by what they do and the administrative area they are in. -/
structure BusinessGroup where
  /-- what the businesses do -/
  activity : String
  /-- the district (kecamatan or equivalent) they are in -/
  district : String
  /-- the regency (kabupaten or equivalent) containing the district -/
  regency : String
  deriving Repr, DecidableEq

/-- a month of a calendar year. -/
structure CalendarMonth where
  /-- the year -/
  year : Nat
  /-- the month, 1 to 12 -/
  month : Nat
  deriving Repr, DecidableEq

/-- how sites or units were chosen for a study. -/
inductive SelectionMethod
  /-- every member of the population is taken -/
  | census
  /-- chosen deliberately by the researchers -/
  | purposive
  deriving Repr, DecidableEq

/-- the design of a survey of businesses: whom it covers, how they were chosen,
    how data were collected and when. -/
structure BusinessSurvey where
  /-- the population studied -/
  group : BusinessGroup
  /-- what one counted unit is, in the source's terms -/
  unit : String
  /-- number of units in the population -/
  populationSize : Nat
  /-- number of units in the sample -/
  sampleSize : Nat
  /-- how the units were chosen -/
  unitSelection : SelectionMethod
  /-- how the location was chosen -/
  siteSelection : SelectionMethod
  /-- the data collection methods the source lists for the study as a whole -/
  collection : List String
  /-- first month of the study -/
  start : CalendarMonth
  /-- last month of the study -/
  finish : CalendarMonth
  /-- where this is stated -/
  statedIn : String
  deriving Repr, DecidableEq

/-- a value that a survey of businesses reports about the group it studied. Unlike a bare
    `Record`, it carries the survey, the method for this value, and the source's wording. -/
structure ReportedInSurvey (α : Type) where
  /-- the survey reporting the value; the value is about its `group` -/
  survey : BusinessSurvey
  /-- what was observed -/
  observed : String
  /-- the value reported -/
  value : α
  /-- how this particular value was obtained; `none` when the source does not say -/
  obtainedBy : Option String
  /-- the source's own words -/
  wording : String
  /-- where the value is stated, and whether it is the paper's own or cited -/
  statedIn : String

/-- the part a party plays in the trade of a good. -/
inductive TradeParty
  /-- grows the raw material -/
  | farmer
  /-- gathers the raw material from others and sells it on (Indonesian: pengepul) -/
  | collector
  /-- makes the product from the raw material -/
  | maker
  /-- buys the finished product -/
  | consumer
  deriving Repr, DecidableEq

/-- where a trade party is, as precisely as the source puts it. -/
inductive PartyPlace
  /-- in the named regency -/
  | regency (name : String)
  /-- around the location of the businesses studied, with no area named -/
  | aroundBusiness
  deriving Repr, DecidableEq

/-- the regencies a raw material is reported to come from. It says nothing about who
    sells the material; for that see `PurchaseChannels`. -/
structure SupplyRegions where
  /-- the raw material -/
  material : String
  /-- the regencies named as its origin -/
  regencies : List String
  deriving Repr, DecidableEq

/-- one way a buyer gets a raw material. -/
inductive PurchaseChannel
  /-- bought directly from this party -/
  | directFrom (seller : TradeParty)
  /-- bought through this party as intermediary -/
  | through (intermediary : TradeParty)
  deriving Repr, DecidableEq

/-- the party the buyer deals with in a purchase channel. -/
def PurchaseChannel.dealsWith : PurchaseChannel → TradeParty
  | .directFrom p => p
  | .through p => p

/-- the alternative ways a group buys a raw material. It says nothing about where the
    sellers are; for regions of origin see `SupplyRegions`. -/
structure PurchaseChannels where
  /-- the raw material -/
  material : String
  /-- the party buying it -/
  buyer : TradeParty
  /-- the alternative channels reported -/
  channels : List PurchaseChannel
  /-- number of buyers using each channel, in order; `none` when the source does not say -/
  buyersPerChannel : Option (List Nat)
  deriving Repr, DecidableEq

/-- one box of a business network diagram. -/
inductive NetworkBox
  /-- a box labelled as the source of the named raw material -/
  | rawMaterialSource (material : String)
  /-- a box for a trade party, with its place when the label gives one -/
  | party (who : TradeParty) (place : Option PartyPlace)
  deriving Repr, DecidableEq

/-- a business network diagram: its boxes and the links drawn between them. -/
structure NetworkDiagram where
  /-- the boxes, as labelled -/
  boxes : List NetworkBox
  /-- the links, as pairs of positions in `boxes`; `none` when they cannot be read
      from the text the record was made from -/
  links : Option (List (Nat × Nat))
  deriving Repr, DecidableEq

/-- the survey of klangsah weaving businesses in Abiansemal District that this paper reports.
    The records of this file share it as the survey their values come from. -/
def W4361983700_survey : BusinessSurvey :=
  { group :=
      { activity := "weaving coconut leaves into klangsah (plaits of old coconut leaves)"
        district := "Abiansemal"
        regency := "Badung" }
    unit := "coconut-leaf weaving business (usaha penganyam daun kelapa); the abstract calls the 18 respondents klangsah weavers"
    populationSize := 18
    sampleSize := 18
    unitSelection := .census
    siteSelection := .purposive
    collection := ["interview", "documentation", "literature study"]
    start := { year := 2020, month := 11 }
    finish := { year := 2021, month := 1 }
    statedIn := "this paper, sections 2.1 to 2.3" }

/-- the survey of klangsah weaving businesses: population, census, methods and dates. -/
def R25bd604bf884d775 : Record BusinessSurvey where
  value := W4361983700_survey
  intake := W4361983700_intake

/-- the regencies the weavers' coconut leaves come from. -/
def Rd9e3eb8f53066ba4 : Record (ReportedInSurvey SupplyRegions) where
  value :=
    { survey := W4361983700_survey
      observed := "region of origin of the coconut leaves the weavers obtain"
      value :=
        { material := "coconut leaf"
          regencies := ["Jembrana", "Badung"] }
      obtainedBy := none
      wording := "asal pasokan daun kelapa yang didapat penganyam daun kelapa berasal dari Kabupaten Jembrana dan Kabupaten Badung"
      statedIn := "this paper, section 3.1.2 A; repeated in section 4.1" }
  intake := W4361983700_intake

/-- whom the weavers buy their coconut leaves from. -/
def Rf546ded59d8f1943 : Record (ReportedInSurvey PurchaseChannels) where
  value :=
    { survey := W4361983700_survey
      observed := "how the weavers buy their supply of coconut leaves"
      value :=
        { material := "coconut leaf"
          buyer := .maker
          channels := [.directFrom .farmer, .through .collector]
          buyersPerChannel := none }
      obtainedBy := none
      wording := "penganyam daun kelapa membeli pasokan daun kelapa langsung di petani atau melalui pengepul"
      statedIn := "this paper, section 3.1.2 B" }
  intake := W4361983700_intake

/-- the boxes of the paper's diagram of the weavers' business network. -/
def Rd3ea6f1ce76e0548 : Record (ReportedInSurvey NetworkDiagram) where
  value :=
    { survey := W4361983700_survey
      observed := "business network of the klangsah weavers, drawn schematically"
      value :=
        { boxes :=
            [ .rawMaterialSource "coconut leaf",
              .party .consumer none,
              .party .maker none,
              .party .farmer (some .aroundBusiness),
              .party .collector (some (.regency "Jembrana")) ]
          links := none }
      obtainedBy := none
      wording := "Sumber Bahan Baku (Daun Kelapa); Konsumen; Penganyam Klangsah; Petani (Sekitar Lokasi Usaha); Pengepul (Kabupaten Jembrana)"
      statedIn := "this paper, Figure 1" }
  intake := W4361983700_intake

/-- `group` gets `material` from the party `who` at `place`: the purchase channels reported
    for businesses of that activity and regency have them buying the material from that party,
    and the reported diagram of their network for that material puts the party at that place. -/
def SuppliedFrom (group : BusinessGroup) (material : String)
    (c : ReportedInSurvey PurchaseChannels) (d : ReportedInSurvey NetworkDiagram)
    (who : TradeParty) (place : Option PartyPlace) : Prop :=
  (c.survey.group.activity = group.activity ∧ c.survey.group.regency = group.regency) ∧
  (d.survey.group.activity = group.activity ∧ d.survey.group.regency = group.regency) ∧
  c.value.material = material ∧
  NetworkBox.rawMaterialSource material ∈ d.value.boxes ∧
  (∃ ch ∈ c.value.channels, ch.dealsWith = who) ∧
  NetworkBox.party who place ∈ d.value.boxes

/-- The claim: the raw material (coconut leaves) of the klangsah weavers of Badung Regency
    comes from collectors in Jembrana Regency and farmers around the business location, and
    from no other reported supplier. The second part is the same origin by region, which is
    how the paper defines origin of supply: the regencies reported are Jembrana and the
    businesses' own. -/
theorem W4361983700_claim :
    (∀ group : BusinessGroup,
      group.activity = R25bd604bf884d775.value.group.activity →
      group.regency = R25bd604bf884d775.value.group.regency →
      ∀ (who : TradeParty) (place : Option PartyPlace),
      SuppliedFrom group "coconut leaf"
          Rf546ded59d8f1943.value Rd3ea6f1ce76e0548.value who place ↔
        ((who = TradeParty.collector ∧ place = some (PartyPlace.regency "Jembrana")) ∨
         (who = TradeParty.farmer ∧ place = some PartyPlace.aroundBusiness))) ∧
    (∀ r : String, r ∈ Rd9e3eb8f53066ba4.value.value.regencies ↔
      (r = "Jembrana" ∨ r = R25bd604bf884d775.value.group.regency)) := by
  have h1 : ∀ ch ∈ Rf546ded59d8f1943.value.value.channels,
      ch.dealsWith = TradeParty.farmer ∨ ch.dealsWith = TradeParty.collector := by
    decide +kernel
  have h2 : ∀ b ∈ Rd3ea6f1ce76e0548.value.value.boxes,
      b = NetworkBox.rawMaterialSource "coconut leaf" ∨
      b = NetworkBox.party TradeParty.consumer none ∨
      b = NetworkBox.party TradeParty.maker none ∨
      b = NetworkBox.party TradeParty.farmer (some PartyPlace.aroundBusiness) ∨
      b = NetworkBox.party TradeParty.collector (some (PartyPlace.regency "Jembrana")) := by
    decide +kernel
  have h3 : ∀ r ∈ Rd9e3eb8f53066ba4.value.value.regencies,
      r = "Jembrana" ∨ r = R25bd604bf884d775.value.group.regency := by
    decide +kernel
  refine ⟨?_, ?_⟩
  · intro group ha hr who place
    unfold SuppliedFrom
    constructor
    · intro h
      obtain ⟨_, _, _, _, ⟨ch, hch, hw⟩, hb⟩ := h
      rcases h2 _ hb with h | h | h | h | h
      · cases h
      · cases h
        rcases h1 ch hch with h' | h'
        · exact absurd (h'.symm.trans hw) (by decide)
        · exact absurd (h'.symm.trans hw) (by decide)
      · cases h
        rcases h1 ch hch with h' | h'
        · exact absurd (h'.symm.trans hw) (by decide)
        · exact absurd (h'.symm.trans hw) (by decide)
      · cases h
        exact Or.inr ⟨rfl, rfl⟩
      · cases h
        exact Or.inl ⟨rfl, rfl⟩
    · intro h
      rcases h with ⟨hw, hp⟩ | ⟨hw, hp⟩
      · subst hw
        subst hp
        exact ⟨⟨ha.symm, hr.symm⟩, ⟨ha.symm, hr.symm⟩, rfl, by decide +kernel,
          ⟨PurchaseChannel.through TradeParty.collector, by decide +kernel, rfl⟩,
          by decide +kernel⟩
      · subst hw
        subst hp
        exact ⟨⟨ha.symm, hr.symm⟩, ⟨ha.symm, hr.symm⟩, rfl, by decide +kernel,
          ⟨PurchaseChannel.directFrom TradeParty.farmer, by decide +kernel, rfl⟩,
          by decide +kernel⟩
  · intro r
    constructor
    · intro h
      exact h3 r h
    · intro h
      rcases h with h | h
      · subst h
        decide +kernel
      · subst h
        decide +kernel

end Organum

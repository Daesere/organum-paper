import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4391943925_intake : Intake :=
  { source := "sha256:b57c12e44f17e79b288da2aa4b7fd4df8503cf8fa0939a935f597815e2fefbdb", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+e0eb8d749e74", submitter := "organum-reader" }

/-- a published work that a review cites as the source of a finding, identified
    by its authors as the review names them and its publication year. -/
structure CitedWork where
  /-- the authors as the citing paper names them -/
  authors : String
  /-- the year of publication -/
  year    : Nat
  deriving Repr

/-- how firmly a cited source states an effect: as something that is so
    ("had", "pose"), or only as something that can or could happen
    ("can", "could"). -/
inductive EffectModality where
  /-- stated as being so -/
  | asserted
  /-- stated as possible: "can" or "could" -/
  | possible
  deriving Repr, DecidableEq

/-- how a cited source frames an effect of a trade policy on a sector: as an
    opportunity (a gain or benefit to the sector), or as a challenge (a risk,
    problem or negative impact for the sector). The framing is the source's,
    not a judgement made here. -/
inductive EffectValence where
  /-- framed by the source as an opportunity or benefit -/
  | opportunity
  /-- framed by the source as a challenge, risk or negative impact -/
  | challenge
  deriving Repr, DecidableEq

/-- one effect that a cited study reports a trade agreement has or could have on
    livestock industries, in the citing paper's words. -/
structure ReportedTradeEffect where
  /-- the effect, in the citing paper's words -/
  wording  : String
  /-- how the source frames it -/
  valence  : EffectValence
  /-- how firmly it is stated -/
  modality : EffectModality
  deriving Repr

/-- a finding of a cited study on how a trade agreement affects livestock
    industries, as a review summarises it (secondary report: the review did not
    redo the study). -/
structure CitedTradeFinding where
  /-- the cited study -/
  source    : CitedWork
  /-- the trade agreement the study examined -/
  agreement : String
  /-- what aspect of livestock industries the study examined -/
  scope     : String
  /-- how the study obtained its finding, as the review describes it -/
  method    : String
  /-- the effects the study reports -/
  effects   : List ReportedTradeEffect
  deriving Repr

/-- Smith & Garcia (2020), as summarised in this review: the USMCA could increase
    market access and trade opportunities for livestock producers and could
    exacerbate environmental challenges without adequate safeguards. -/
def R19702178a5cd4beb : Record CitedTradeFinding :=
  { value :=
      { source := { authors := "Smith & Garcia", year := 2020 }
        agreement := "United States-Mexico-Canada Agreement (USMCA)"
        scope := "livestock production and sustainability"
        method := "economic modeling combined with environmental impact assessment techniques"
        effects :=
          [ { wording := "increased market access and trade opportunities for livestock producers",
              valence := .opportunity, modality := .possible },
            { wording := "exacerbate environmental challenges such as deforestation, water pollution, and greenhouse gas emissions without adequate safeguards",
              valence := .challenge, modality := .possible } ] }
    intake := W4391943925_intake }

/-- McInerney & Nguyen (2021), as summarised in this review: trade agreements such
    as the TPP can facilitate market access for livestock products and pose risks
    of disease transmission, which the study calls challenges posed by trade
    agreements to livestock health. -/
def R34dc035dd3fbd8c0 : Record CitedTradeFinding :=
  { value :=
      { source := { authors := "McInerney & Nguyen", year := 2021 }
        agreement := "Trans-Pacific Partnership (TPP)"
        scope := "spread and control of livestock diseases"
        method := "quantitative analysis of the agreement's animal health and disease control provisions with a qualitative assessment of their implications"
        effects :=
          [ { wording := "facilitate market access for livestock products",
              valence := .opportunity, modality := .possible },
            { wording := "risks of disease transmission due to increased trade flows and movement of animals",
              valence := .challenge, modality := .asserted } ] }
    intake := W4391943925_intake }

/-- the cited findings on trade agreements and livestock industries recorded in this file. -/
def W4391943925_findings : List CitedTradeFinding :=
  [R19702178a5cd4beb.value, R34dc035dd3fbd8c0.value]

/-- Claim 2: The relationship between international trade agreements and livestock industries is complex, offering both opportunities and challenges.

    Proved part: among the cited findings, some trade agreement is reported to
    offer livestock industries an opportunity, and some is reported to pose them
    a challenge.
    not stated: complex: the paper gives no test or criterion for when the relationship counts as complex. -/
theorem W4391943925_claim_2 :
    (∃ f ∈ W4391943925_findings, ∃ e ∈ f.effects, e.valence = .opportunity) ∧
    (∃ f ∈ W4391943925_findings, ∃ e ∈ f.effects, e.valence = .challenge) :=
  ⟨⟨R19702178a5cd4beb.value, List.Mem.head _, ⟨_, List.Mem.head _, rfl⟩⟩,
   ⟨R19702178a5cd4beb.value, List.Mem.head _,
     ⟨_, List.Mem.tail _ (List.Mem.head _), rfl⟩⟩⟩

end Organum

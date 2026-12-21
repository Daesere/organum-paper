import Organum.Core

namespace Organum

/-- how this file came in. -/
def W7252762483_intake : Intake :=
  { source := "sha256:b4aefd2c4dc921e41573ca681bc17e7fbfc972daaf0eb5e7ee10ba166b983cb2", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0", submitter := "organum-reader" }

/-- A block (group) of indicators in a composite assessment of the regional effect
    of standardizing public management. The three kinds distinguish indicators of
    territorial economic development, of the quality of regional management and of
    budget use, and of conditions perceived by the population. -/
inductive RegionalStandardizationEffectBlock where
  /-- indicators of the territory's economic development (e.g. GRP per capita). -/
  | economic
  /-- indicators of the quality of regional management and of budget spending. -/
  | budgetaryManagerial
  /-- indicators of social outcomes, of the environment and of services as perceived by the population. -/
  | social
  deriving DecidableEq, Repr

/-- A system of indicators that a paper proposes for a composite assessment,
    described by the blocks into which its indicators are grouped. It records a
    design choice the authors state. It is not a measurement and has no regional
    data behind it. -/
structure ProposedIndicatorBlocks where
  /-- what the indicator system is proposed to assess. -/
  assesses   : String
  /-- the blocks into which the indicators are grouped, in the order the paper lists them. -/
  blocks     : List RegionalStandardizationEffectBlock
  /-- where the grouping comes from and how it was obtained. -/
  provenance : String

/-- The blocks of indicators the authors identify for assessing the regional effect
    of management standardization. This is the authors' own methodological design in
    this paper; no index was computed for any region. -/
def Re9ff84f22bbc1a87 : Record ProposedIndicatorBlocks :=
  { value :=
      { assesses := "regional effect of management standardization, at the level of a region",
        blocks := [RegionalStandardizationEffectBlock.economic,
                   RegionalStandardizationEffectBlock.budgetaryManagerial,
                   RegionalStandardizationEffectBlock.social],
        provenance := "proposed by the authors of this paper as a methodological design; not measured, no regional data computed" },
    intake := W7252762483_intake }

/-- Claim 1: Due to the fact that the impact of management standardization on the quality of life of the population is predominantly indirect: through improving the quality of management, the efficiency of budget expenditures, the availability and quality of services, the transparency of procedures and the effectiveness of regional programs, three blocks of indi cators have been identified: economic, budgetary and managerial and social.

    Proved part: the indicator system the paper proposes groups its indicators into
    exactly three blocks, which are economic, budgetary-managerial and social.
not stated: predominantly indirect: the paper asserts that the impact is mostly indirect but gives no measure or test of how much of the impact is indirect.
not stated: due to: the paper gives the indirectness only as the authors' reason for the design. It offers no criterion that would show the grouping follows from that reason. -/
theorem W7252762483_claim_1 :
    Re9ff84f22bbc1a87.value.blocks =
      [RegionalStandardizationEffectBlock.economic,
       RegionalStandardizationEffectBlock.budgetaryManagerial,
       RegionalStandardizationEffectBlock.social] ∧
    Re9ff84f22bbc1a87.value.blocks.length = 3 :=
  ⟨rfl, rfl⟩

end Organum

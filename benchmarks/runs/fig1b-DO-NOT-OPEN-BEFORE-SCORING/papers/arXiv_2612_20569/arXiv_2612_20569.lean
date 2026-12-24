import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_20569_intake : Intake :=
  { source := "sha256:2e76e676ca2b326e0b5ec31d7f229c225397a5ca2d383826f793a1000cd748e3", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+726a56d6c6c7", submitter := "organum-reader" }

/-- ten raised to a natural power, as a rational number. -/
def ratTenPowNat : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * ratTenPowNat n

/-- ten raised to an integer power, as a rational number. It writes values that a paper prints
    as powers of ten, such as 10^-2, exactly as printed. -/
def ratTenPow : Int → Rat
  | .ofNat n => ratTenPowNat n
  | .negSucc n => 1 / ratTenPowNat (n + 1)

/-- The initial protoplanetary-disk compositions of the Bern Generation 3 planet-formation runs
    in Polman et al. (Paper II of "From protoplanetary disks to the elemental diversity of
    planets").
    `nominal`: solar metallicity (Magg et al. 2022). 60% of carbon is in amorphous carbon,
    treated as refractory. The equilibrium temperature is 580 K, so 90% of sulfur is in FeS.
    `hydrogenSulfideRich`: as nominal, but at 1100 K, so nearly all sulfur is in H2S.
    `sootBearing`: the same 60% of carbon is in soot of composition C1H0.77O0.14N0.035S0.02,
    treated as a volatile with the saturation coefficients of pyrene. -/
inductive SubNeptuneDiskModel
  /-- nominal disk composition, amorphous refractory carbon. -/
  | nominal
  /-- disk composition with nearly all sulfur in volatile H2S. -/
  | hydrogenSulfideRich
  /-- disk composition with volatile soot replacing amorphous carbon. -/
  | sootBearing
  deriving DecidableEq, Repr

/-- The five groups of simulated sub-Neptunes defined by Polman et al.
    Setup: masses 2 to 15 Earth masses; one 0.01 Earth-mass embryo per disk; a 0.4 solar-mass
    M dwarf; planetesimal accretion only; no entrapment in the group runs.
    Groups are defined by envelope mass fraction and envelope C/O after formation:
    `nominalInsideIceline` = N1 and `nominalOutsideIceline` = N2 (nominal disk);
    `sootInsideSootline` = S1, `sootBetweenLines` = S2 and `sootOutsideIceline` = S3
    (soot-bearing disk).
    Membership is fixed after formation and kept unchanged after equilibration. -/
inductive SubNeptuneGroup
  /-- group N1. -/
  | nominalInsideIceline
  /-- group N2. -/
  | nominalOutsideIceline
  /-- group S1. -/
  | sootInsideSootline
  /-- group S2. -/
  | sootBetweenLines
  /-- group S3. -/
  | sootOutsideIceline
  deriving DecidableEq, Repr

/-- Formation location of a planet relative to the water iceline and the sootline (the
    sublimation front of soot) of its disk, as a paper labels a group of planets. -/
inductive IcelineLocation
  /-- inside the water iceline. -/
  | insideWaterIceline
  /-- outside the water iceline. -/
  | outsideWaterIceline
  /-- inside the sootline. -/
  | insideSootline
  /-- between the sootline and the water iceline. -/
  | betweenSootlineAndWaterIceline
  deriving DecidableEq, Repr

/-- When an envelope property of a simulated planet is evaluated.
    `afterFormation`: at the end of the 20 Myr formation run, with no interior-envelope
    chemistry.
    `afterEquilibration`: after the partial chemical equilibration of the planet. Atmodeller
    treats envelope and mantle at a 3000 K surface temperature. Mcmodeller treats metal and
    silicate at 4200 K and 100 GPa. The two are coupled through one conserved oxygen budget. -/
inductive EquilibrationStage
  /-- after formation, before equilibration. -/
  | afterFormation
  /-- after chemical equilibration. -/
  | afterEquilibration
  deriving DecidableEq, Repr

/-- Envelope properties of a simulated planet.
    `envelopeMassFraction`: f_env, the envelope mass fraction (dimensionless).
    `envelopeMass`: the envelope mass itself.
    `envelopeMetallicity`: Z, the mass of all envelope volatiles except H and He gas divided by
    the total envelope mass (dimensionless).
    `envelopeCO`: the envelope C/O elemental ratio (dimensionless). -/
inductive EnvelopeQuantity
  /-- envelope mass fraction f_env. -/
  | envelopeMassFraction
  /-- envelope mass. -/
  | envelopeMass
  /-- envelope metallicity Z. -/
  | envelopeMetallicity
  /-- envelope C/O ratio. -/
  | envelopeCO
  deriving DecidableEq, Repr

/-- The membership criteria a paper applies to one group of its simulated sub-Neptunes after
    formation, with the formation location the group is labelled with.
    The f_env and envelope C/O ranges are given as printed in the paper. The paper does not say
    whether the ends are inclusive. -/
structure SubNeptuneGroupCriterion where
  /-- the group. -/
  group : SubNeptuneGroup
  /-- the disk composition the group is formed in. -/
  disk : SubNeptuneDiskModel
  /-- the formation location the group is labelled with. -/
  location : IcelineLocation
  /-- lower end of the f_env range. -/
  envFracLow : Rat
  /-- upper end of the f_env range. -/
  envFracHigh : Rat
  /-- lower end of the envelope C/O range. -/
  coLow : Rat
  /-- upper end of the envelope C/O range. -/
  coHigh : Rat

/-- What a reported value about simulated planets is about.
    `group g`: a whole group.
    `nearEnvelopeFractionMostly f g`: the planets with envelope mass fraction near `f`, which
    the paper says primarily correspond to group `g`. -/
inductive ReportedSubject
  /-- a whole group. -/
  | group (g : SubNeptuneGroup)
  /-- planets near an envelope mass fraction, primarily one group. -/
  | nearEnvelopeFractionMostly (envelopeFraction : Rat) (g : SubNeptuneGroup)
  deriving DecidableEq

/-- A value a paper reports as approximate ("about", "~") for a set of its simulated planets.
    No spread or tolerance is given. `stage` is `none` when the paper does not say at which
    stage the value holds. -/
structure SubNeptuneApproxValue where
  /-- what the value is about. -/
  subject : ReportedSubject
  /-- the disk compositions it is stated for. -/
  disks : List SubNeptuneDiskModel
  /-- the envelope quantity. -/
  quantity : EnvelopeQuantity
  /-- the stage, if stated. -/
  stage : Option EquilibrationStage
  /-- the approximate value. -/
  value : Rat

/-- A qualitative ordering between two groups of simulated planets that a paper states without
    numbers: `higherGroup` has the larger `quantity` than `lowerGroup` at `stage`. It is a group
    tendency, not a statement about every planet. -/
structure SubNeptuneGroupOrdering where
  /-- the quantity compared. -/
  quantity : EnvelopeQuantity
  /-- the stage at which it is compared. -/
  stage : EquilibrationStage
  /-- the group with the larger value. -/
  higherGroup : SubNeptuneGroup
  /-- the group with the smaller value. -/
  lowerGroup : SubNeptuneGroup

/-- What, in a formation model, sets a group's envelope (or its C/O) at the end of formation. -/
inductive EnvelopeOrigin
  /-- only nebular gas accreted from the local disk, with no icy volatiles. -/
  | localDiskGasOnly
  /-- volatile ice from accreted planetesimals, dissolved in the envelope. -/
  | accretedPlanetesimalIce
  /-- soot is the only solid accreted onto the envelope. -/
  | sootOnlyAccretedSolid
  deriving DecidableEq, Repr

/-- Which part of the envelope an origin statement is about. -/
inductive OriginAspect
  /-- the whole envelope. -/
  | wholeEnvelope
  /-- the envelope C/O ratio. -/
  | envelopeCORatio
  deriving DecidableEq, Repr

/-- A model result stating what sets a group's envelope (or an aspect of it) after formation. -/
structure SubNeptuneEnvelopeOriginReport where
  /-- the group. -/
  group : SubNeptuneGroup
  /-- the aspect of the envelope. -/
  aspect : OriginAspect
  /-- what sets it. -/
  origin : EnvelopeOrigin

/-- Direction of a change caused by chemical equilibration. -/
inductive ChangeDirection
  /-- the quantity rises. -/
  | increase
  /-- the quantity falls. -/
  | decrease
  deriving DecidableEq, Repr

/-- A change of a group's envelope quantity from after formation to after equilibration, as a
    paper reports it. `percentTypical` is the typical size of the change relative to the
    pre-equilibration value, in percent, when the paper gives one. -/
structure SubNeptuneEquilibrationChange where
  /-- the group. -/
  group : SubNeptuneGroup
  /-- the quantity. -/
  quantity : EnvelopeQuantity
  /-- the direction of the change. -/
  direction : ChangeDirection
  /-- typical relative size in percent, if stated. -/
  percentTypical : Option Rat

/-- Processes during interior-envelope chemical equilibration that a paper names as causes. -/
inductive EquilibrationProcess
  /-- oxygen leaving the silicate mantle for the envelope (outgassing). -/
  | oxygenMantleToEnvelope
  /-- hydrogen and helium dissolving from the envelope into the mantle. -/
  | hydrogenHeliumDissolutionIntoMantle
  /-- redistribution of oxygen between envelope, mantle and metallic core. -/
  | oxygenRedistributionEnvelopeMantleCore
  deriving DecidableEq, Repr

/-- Effects of equilibration on an envelope that a paper explains. -/
inductive EquilibrationEffect
  /-- the envelope composition is altered. -/
  | envelopeCompositionAltered
  /-- the envelope metallicity increases. -/
  | envelopeMetallicityIncrease
  /-- the envelope C/O changes. -/
  | envelopeCOChange
  deriving DecidableEq, Repr

/-- A model-based explanation in a paper: the named processes cause the effect. `subject` is
    `none` when the explanation is stated without restriction to one group. -/
structure SubNeptuneEquilibrationAttribution where
  /-- the group it is stated for, if any. -/
  subject : Option SubNeptuneGroup
  /-- the effect explained. -/
  effect : EquilibrationEffect
  /-- the causes named. -/
  causes : List EquilibrationProcess

/-- Observables by which a paper tries to tell its planet groups apart.
    `methaneMixingRatio`: the CH4 volume mixing ratio, computed with FastChem Cond at 300 K and
    1 mbar from the post-equilibration envelope elemental abundances. -/
inductive GroupObservable
  /-- envelope C/O alone. -/
  | envelopeCORatio
  /-- envelope metallicity alone. -/
  | envelopeMetallicityOnly
  /-- envelope C/O and metallicity combined. -/
  | envelopeCOAndMetallicity
  /-- CH4 volume mixing ratio from the atmosphere-chemistry calculation. -/
  | methaneMixingRatio
  deriving DecidableEq, Repr

/-- How well a paper says two sets of planet groups can be told apart. -/
inductive SeparationVerdict
  /-- distinct for the large majority of planets. -/
  | distinctForLargeMajority
  /-- can best be separated by this observable. -/
  | bestSeparated
  /-- tend to differ, with some overlap. -/
  | tendToDifferWithOverlap
  /-- can be clearly distinguished. -/
  | clearlyDistinguished
  deriving DecidableEq, Repr

/-- A paper's statement on whether a group can be told apart from other groups by an
    observable at a stage. -/
structure SubNeptuneGroupSeparation where
  /-- the stage. -/
  stage : EquilibrationStage
  /-- the observable used. -/
  observable : GroupObservable
  /-- the group. -/
  group : SubNeptuneGroup
  /-- the groups it is compared with. -/
  others : List SubNeptuneGroup
  /-- the verdict. -/
  verdict : SeparationVerdict

/-- Membership criteria of the nominal-disk group inside the water iceline, after formation. -/
def R52698c7d8725e052 : Record SubNeptuneGroupCriterion :=
  { value := { group := .nominalInsideIceline, disk := .nominal, location := .insideWaterIceline,
               envFracLow := 5 * ratTenPow (-3), envFracHigh := 1.5 * ratTenPow (-2),
               coLow := 0.7, coHigh := 1.5 },
    intake := arXiv_2612_20569_intake }

/-- Membership criteria of the nominal-disk group outside the water iceline, after formation. -/
def R50f08f40b5308677 : Record SubNeptuneGroupCriterion :=
  { value := { group := .nominalOutsideIceline, disk := .nominal, location := .outsideWaterIceline,
               envFracLow := 5 * ratTenPow (-3), envFracHigh := 5 * ratTenPow (-1),
               coLow := 0.02, coHigh := 0.2 },
    intake := arXiv_2612_20569_intake }

/-- Membership criteria of the soot-disk group inside the sootline, after formation. -/
def Rcc70537194281d54 : Record SubNeptuneGroupCriterion :=
  { value := { group := .sootInsideSootline, disk := .sootBearing, location := .insideSootline,
               envFracLow := 3 * ratTenPow (-3), envFracHigh := ratTenPow (-2),
               coLow := 1, coHigh := 1.7 },
    intake := arXiv_2612_20569_intake }

/-- Membership criteria of the soot-disk group between sootline and water iceline, after formation. -/
def Re9ba14bcdbf47400 : Record SubNeptuneGroupCriterion :=
  { value := { group := .sootBetweenLines, disk := .sootBearing,
               location := .betweenSootlineAndWaterIceline,
               envFracLow := ratTenPow (-2), envFracHigh := 6 * ratTenPow (-2),
               coLow := 3.5, coHigh := 7 },
    intake := arXiv_2612_20569_intake }

/-- Membership criteria of the soot-disk group outside the water iceline, after formation. -/
def Red8b3da7cc794328 : Record SubNeptuneGroupCriterion :=
  { value := { group := .sootOutsideIceline, disk := .sootBearing, location := .outsideWaterIceline,
               envFracLow := 4 * ratTenPow (-2), envFracHigh := 7 * ratTenPow (-1),
               coLow := 0.85, coHigh := 1.5 },
    intake := arXiv_2612_20569_intake }

/-- Pre-equilibration envelope metallicity of nominal and H2S-rich disk planets near the stated
    envelope mass fraction, which primarily belong to the nominal inside-iceline group. -/
def Rf7a1778fe6e9c977 : Record SubNeptuneApproxValue :=
  { value := { subject := .nearEnvelopeFractionMostly (ratTenPow (-2)) .nominalInsideIceline,
               disks := [.nominal, .hydrogenSulfideRich], quantity := .envelopeMetallicity,
               stage := some .afterFormation, value := 0.005 },
    intake := arXiv_2612_20569_intake }

/-- Pre-equilibration envelope metallicity of soot-disk planets near the stated envelope mass
    fraction, which primarily belong to the soot inside-sootline group. -/
def Rcb69ea275cbfa959 : Record SubNeptuneApproxValue :=
  { value := { subject := .nearEnvelopeFractionMostly (ratTenPow (-2)) .sootInsideSootline,
               disks := [.sootBearing], quantity := .envelopeMetallicity,
               stage := some .afterFormation, value := 0.01 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope mass fraction of the nominal inside-iceline group; stage not stated. -/
def Rb9ea7c824bcfb86d : Record SubNeptuneApproxValue :=
  { value := { subject := .group .nominalInsideIceline, disks := [.nominal],
               quantity := .envelopeMassFraction, stage := none, value := 0.01 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope metallicity of the nominal inside-iceline group before equilibration. -/
def Rd63192ff9c7c8c6d : Record SubNeptuneApproxValue :=
  { value := { subject := .group .nominalInsideIceline, disks := [.nominal],
               quantity := .envelopeMetallicity, stage := some .afterFormation, value := 0.01 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope metallicity of the nominal inside-iceline group after equilibration. -/
def R29528bf099eac0de : Record SubNeptuneApproxValue :=
  { value := { subject := .group .nominalInsideIceline, disks := [.nominal],
               quantity := .envelopeMetallicity, stage := some .afterEquilibration, value := 0.6 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope mass fraction of the nominal outside-iceline group; stage not stated. -/
def Rb6fd843db15aa84f : Record SubNeptuneApproxValue :=
  { value := { subject := .group .nominalOutsideIceline, disks := [.nominal],
               quantity := .envelopeMassFraction, stage := none, value := 0.1 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope metallicity of the soot inside-sootline group after equilibration. -/
def R75fe660ecf54140b : Record SubNeptuneApproxValue :=
  { value := { subject := .group .sootInsideSootline, disks := [.sootBearing],
               quantity := .envelopeMetallicity, stage := some .afterEquilibration, value := 0.25 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope metallicity of the soot outside-iceline group before equilibration. -/
def Rab114b8a6944f947 : Record SubNeptuneApproxValue :=
  { value := { subject := .group .sootOutsideIceline, disks := [.sootBearing],
               quantity := .envelopeMetallicity, stage := some .afterFormation, value := 0.6 },
    intake := arXiv_2612_20569_intake }

/-- Typical envelope metallicity of the soot outside-iceline group after equilibration. -/
def R57c6cfe43d5f6b10 : Record SubNeptuneApproxValue :=
  { value := { subject := .group .sootOutsideIceline, disks := [.sootBearing],
               quantity := .envelopeMetallicity, stage := some .afterEquilibration, value := 0.5 },
    intake := arXiv_2612_20569_intake }

/-- Typical post-equilibration envelope C/O of nominal-disk planets formed inside the water iceline. -/
def R0ee1ba0041f110ae : Record SubNeptuneApproxValue :=
  { value := { subject := .group .nominalInsideIceline, disks := [.nominal],
               quantity := .envelopeCO, stage := some .afterEquilibration,
               value := ratTenPow (-2) },
    intake := arXiv_2612_20569_intake }

/-- Typical post-equilibration envelope C/O of nominal-disk planets formed outside the water iceline. -/
def R618e79621c56b543 : Record SubNeptuneApproxValue :=
  { value := { subject := .group .nominalOutsideIceline, disks := [.nominal],
               quantity := .envelopeCO, stage := some .afterEquilibration,
               value := ratTenPow (-1) },
    intake := arXiv_2612_20569_intake }

/-- Typical post-equilibration envelope C/O of soot-disk planets formed inside the sootline. -/
def Refa06a055f085388 : Record SubNeptuneApproxValue :=
  { value := { subject := .group .sootInsideSootline, disks := [.sootBearing],
               quantity := .envelopeCO, stage := some .afterEquilibration, value := 0.03 },
    intake := arXiv_2612_20569_intake }

/-- Equilibration lowers the envelope C/O of the nominal outside-iceline group, typically by the
    stated percentage of its pre-equilibration value. -/
def Rc7d86d687143d9d2 : Record SubNeptuneEquilibrationChange :=
  { value := { group := .nominalOutsideIceline, quantity := .envelopeCO,
               direction := .decrease, percentTypical := some 25 },
    intake := arXiv_2612_20569_intake }

/-- Equilibration lowers the envelope C/O of the soot inside-sootline group; size not given. -/
def R172710b06f6123ef : Record SubNeptuneEquilibrationChange :=
  { value := { group := .sootInsideSootline, quantity := .envelopeCO,
               direction := .decrease, percentTypical := none },
    intake := arXiv_2612_20569_intake }

/-- After formation, the nominal outside-iceline group has larger envelope masses than the
    inside-iceline group. -/
def Rb4cdcd3f1caee0be : Record SubNeptuneGroupOrdering :=
  { value := { quantity := .envelopeMass, stage := .afterFormation,
               higherGroup := .nominalOutsideIceline, lowerGroup := .nominalInsideIceline },
    intake := arXiv_2612_20569_intake }

/-- After formation, the nominal outside-iceline group has higher envelope metallicities than
    the inside-iceline group. -/
def Re0cbab178c3f8950 : Record SubNeptuneGroupOrdering :=
  { value := { quantity := .envelopeMetallicity, stage := .afterFormation,
               higherGroup := .nominalOutsideIceline, lowerGroup := .nominalInsideIceline },
    intake := arXiv_2612_20569_intake }

/-- After formation, the soot outside-iceline group has higher envelope metallicities than the
    soot inside-sootline group. -/
def R119ad9e316ba4542 : Record SubNeptuneGroupOrdering :=
  { value := { quantity := .envelopeMetallicity, stage := .afterFormation,
               higherGroup := .sootOutsideIceline, lowerGroup := .sootInsideSootline },
    intake := arXiv_2612_20569_intake }

/-- After formation, the soot outside-iceline group has higher envelope C/O than the nominal
    outside-iceline group. -/
def Rc39fd5f0f39f3abf : Record SubNeptuneGroupOrdering :=
  { value := { quantity := .envelopeCO, stage := .afterFormation,
               higherGroup := .sootOutsideIceline, lowerGroup := .nominalOutsideIceline },
    intake := arXiv_2612_20569_intake }

/-- After equilibration, the nominal outside-iceline group has larger envelope C/O than the
    inside-iceline group. -/
def R6d762f1faf9885ad : Record SubNeptuneGroupOrdering :=
  { value := { quantity := .envelopeCO, stage := .afterEquilibration,
               higherGroup := .nominalOutsideIceline, lowerGroup := .nominalInsideIceline },
    intake := arXiv_2612_20569_intake }

/-- The envelopes of the nominal inside-iceline group consist purely of local disk gas. -/
def Ra2862c87fd713225 : Record SubNeptuneEnvelopeOriginReport :=
  { value := { group := .nominalInsideIceline, aspect := .wholeEnvelope,
               origin := .localDiskGasOnly },
    intake := arXiv_2612_20569_intake }

/-- The envelope C/O of the nominal outside-iceline group is set by accreted planetesimal ice,
    dissolved in the envelope. -/
def R7ad7494371f8f693 : Record SubNeptuneEnvelopeOriginReport :=
  { value := { group := .nominalOutsideIceline, aspect := .envelopeCORatio,
               origin := .accretedPlanetesimalIce },
    intake := arXiv_2612_20569_intake }

/-- For the soot group between the lines, soot is the only solid accreted onto the envelope. -/
def R36775b2da3f4bd5c : Record SubNeptuneEnvelopeOriginReport :=
  { value := { group := .sootBetweenLines, aspect := .wholeEnvelope,
               origin := .sootOnlyAccretedSolid },
    intake := arXiv_2612_20569_intake }

/-- The nominal inside-iceline group is strongly affected by oxygen moving from mantle to
    envelope during equilibration. -/
def R45dcf576da1e9146 : Record SubNeptuneEquilibrationAttribution :=
  { value := { subject := some .nominalInsideIceline, effect := .envelopeCompositionAltered,
               causes := [.oxygenMantleToEnvelope] },
    intake := arXiv_2612_20569_intake }

/-- The equilibration increase in envelope metallicity is explained by hydrogen and helium
    dissolution into the mantle and by oxygen outgassing. -/
def R4e5ec791f538d1e5 : Record SubNeptuneEquilibrationAttribution :=
  { value := { subject := none, effect := .envelopeMetallicityIncrease,
               causes := [.hydrogenHeliumDissolutionIntoMantle, .oxygenMantleToEnvelope] },
    intake := arXiv_2612_20569_intake }

/-- Equilibration changes in envelope C/O are governed by the redistribution of oxygen between
    envelope, mantle and metallic core. -/
def Ra4b84d9ecaf60d2e : Record SubNeptuneEquilibrationAttribution :=
  { value := { subject := none, effect := .envelopeCOChange,
               causes := [.oxygenRedistributionEnvelopeMantleCore] },
    intake := arXiv_2612_20569_intake }

/-- After equilibration, the nominal inside- and outside-iceline groups are distinct for the
    large majority of planets in C/O and metallicity combined. -/
def Rbb486ca20bc2862e : Record SubNeptuneGroupSeparation :=
  { value := { stage := .afterEquilibration, observable := .envelopeCOAndMetallicity,
               group := .nominalInsideIceline, others := [.nominalOutsideIceline],
               verdict := .distinctForLargeMajority },
    intake := arXiv_2612_20569_intake }

/-- After equilibration, the soot inside-sootline group is best separated from the other two
    soot groups by envelope C/O. -/
def Ra98a8f8248b51b01 : Record SubNeptuneGroupSeparation :=
  { value := { stage := .afterEquilibration, observable := .envelopeCORatio,
               group := .sootInsideSootline, others := [.sootBetweenLines, .sootOutsideIceline],
               verdict := .bestSeparated },
    intake := arXiv_2612_20569_intake }

/-- After equilibration, the soot outside-iceline group tends to have lower metallicities than
    the group between the lines, with some overlap. -/
def R540d51e709c3818a : Record SubNeptuneGroupSeparation :=
  { value := { stage := .afterEquilibration, observable := .envelopeMetallicityOnly,
               group := .sootOutsideIceline, others := [.sootBetweenLines],
               verdict := .tendToDifferWithOverlap },
    intake := arXiv_2612_20569_intake }

/-- After equilibration, the nominal inside- and outside-iceline groups are clearly
    distinguished by the computed CH4 abundance. -/
def Rb1b3c75b1d4ec46f : Record SubNeptuneGroupSeparation :=
  { value := { stage := .afterEquilibration, observable := .methaneMixingRatio,
               group := .nominalInsideIceline, others := [.nominalOutsideIceline],
               verdict := .clearlyDistinguished },
    intake := arXiv_2612_20569_intake }

/-- Claim 1: Without soot, planets forming inside the water iceline emerge with lower envelope masses (envelope mass fraction of ~0.01), lower envelope metallicities, and C/O ratios of ~1 resulting from accreted nebular gas.

What is proved over the records:
- N1 is the nominal-disk group inside the water iceline.
- After formation, N1 has lower envelope mass and metallicity than N2.
- Its typical f_env is 0.01, inside its f_env criterion.
- C/O 1 lies inside its C/O criterion.
- Its envelope is purely local (nebular) disk gas.

The "~" values are checked against the group criterion ranges the paper prints. -/
theorem arXiv_2612_20569_claim_1 :
    R52698c7d8725e052.value.group = .nominalInsideIceline ∧
    R52698c7d8725e052.value.disk = .nominal ∧
    R52698c7d8725e052.value.location = .insideWaterIceline ∧
    Rb4cdcd3f1caee0be.value.quantity = .envelopeMass ∧
    Rb4cdcd3f1caee0be.value.stage = .afterFormation ∧
    Rb4cdcd3f1caee0be.value.lowerGroup = .nominalInsideIceline ∧
    Rb4cdcd3f1caee0be.value.higherGroup = .nominalOutsideIceline ∧
    Rb9ea7c824bcfb86d.value.subject = .group .nominalInsideIceline ∧
    Rb9ea7c824bcfb86d.value.quantity = .envelopeMassFraction ∧
    Rb9ea7c824bcfb86d.value.value = (0.01 : Rat) ∧
    R52698c7d8725e052.value.envFracLow ≤ (0.01 : Rat) ∧
    (0.01 : Rat) ≤ R52698c7d8725e052.value.envFracHigh ∧
    Re0cbab178c3f8950.value.quantity = .envelopeMetallicity ∧
    Re0cbab178c3f8950.value.stage = .afterFormation ∧
    Re0cbab178c3f8950.value.lowerGroup = .nominalInsideIceline ∧
    Re0cbab178c3f8950.value.higherGroup = .nominalOutsideIceline ∧
    R52698c7d8725e052.value.coLow ≤ (1 : Rat) ∧
    (1 : Rat) ≤ R52698c7d8725e052.value.coHigh ∧
    Ra2862c87fd713225.value.group = .nominalInsideIceline ∧
    Ra2862c87fd713225.value.aspect = .wholeEnvelope ∧
    Ra2862c87fd713225.value.origin = .localDiskGasOnly := by
  decide +kernel

/-- Claim 2: Outside of the water iceline, planets with a larger envelope mass fraction and a higher Z are formed with low C/O ratios of ~0.1, stemming from enrichment by planetesimals.

What is proved over the records:
- N2 is the nominal-disk group outside the water iceline.
- Its typical f_env (0.1) exceeds N1's (0.01).
- The paper orders its envelope mass and metallicity after formation above N1's.
- C/O 0.1 lies inside its C/O criterion.
- "low" is tested against N1: N2's C/O range lies wholly below N1's.
- Its envelope C/O is set by accreted planetesimal ice. -/
theorem arXiv_2612_20569_claim_2 :
    R50f08f40b5308677.value.group = .nominalOutsideIceline ∧
    R50f08f40b5308677.value.disk = .nominal ∧
    R50f08f40b5308677.value.location = .outsideWaterIceline ∧
    Rb6fd843db15aa84f.value.subject = .group .nominalOutsideIceline ∧
    Rb6fd843db15aa84f.value.quantity = .envelopeMassFraction ∧
    Rb9ea7c824bcfb86d.value.subject = .group .nominalInsideIceline ∧
    Rb9ea7c824bcfb86d.value.quantity = .envelopeMassFraction ∧
    Rb9ea7c824bcfb86d.value.value < Rb6fd843db15aa84f.value.value ∧
    Rb4cdcd3f1caee0be.value.quantity = .envelopeMass ∧
    Rb4cdcd3f1caee0be.value.higherGroup = .nominalOutsideIceline ∧
    Rb4cdcd3f1caee0be.value.lowerGroup = .nominalInsideIceline ∧
    Re0cbab178c3f8950.value.quantity = .envelopeMetallicity ∧
    Re0cbab178c3f8950.value.stage = .afterFormation ∧
    Re0cbab178c3f8950.value.higherGroup = .nominalOutsideIceline ∧
    Re0cbab178c3f8950.value.lowerGroup = .nominalInsideIceline ∧
    R50f08f40b5308677.value.coLow ≤ (0.1 : Rat) ∧
    (0.1 : Rat) ≤ R50f08f40b5308677.value.coHigh ∧
    R50f08f40b5308677.value.coHigh < R52698c7d8725e052.value.coLow ∧
    R7ad7494371f8f693.value.group = .nominalOutsideIceline ∧
    R7ad7494371f8f693.value.aspect = .envelopeCORatio ∧
    R7ad7494371f8f693.value.origin = .accretedPlanetesimalIce := by
  decide +kernel

/-- Claim 3: With the inclusion of soot, soot-rich planets with C/O ratios between three and seven are formed between the soot- and water iceline, while planets outside of the water iceline now also have a high C/O~1.

What is proved over the records:
- S2 is the soot-disk group between the lines.
- Its C/O criterion (3.5 to 7) lies within 3 to 7.
- Soot is the only solid accreted onto its envelope.
- S3 is the soot-disk group outside the water iceline, and C/O 1 lies in its criterion.
- "high" is tested against N2: the paper orders S3's C/O above N2's, and S3's C/O range lies
  wholly above N2's. -/
theorem arXiv_2612_20569_claim_3 :
    Re9ba14bcdbf47400.value.group = .sootBetweenLines ∧
    Re9ba14bcdbf47400.value.disk = .sootBearing ∧
    Re9ba14bcdbf47400.value.location = .betweenSootlineAndWaterIceline ∧
    (3 : Rat) ≤ Re9ba14bcdbf47400.value.coLow ∧
    Re9ba14bcdbf47400.value.coHigh ≤ (7 : Rat) ∧
    R36775b2da3f4bd5c.value.group = .sootBetweenLines ∧
    R36775b2da3f4bd5c.value.origin = .sootOnlyAccretedSolid ∧
    Red8b3da7cc794328.value.group = .sootOutsideIceline ∧
    Red8b3da7cc794328.value.disk = .sootBearing ∧
    Red8b3da7cc794328.value.location = .outsideWaterIceline ∧
    Red8b3da7cc794328.value.coLow ≤ (1 : Rat) ∧
    (1 : Rat) ≤ Red8b3da7cc794328.value.coHigh ∧
    Rc39fd5f0f39f3abf.value.quantity = .envelopeCO ∧
    Rc39fd5f0f39f3abf.value.higherGroup = .sootOutsideIceline ∧
    Rc39fd5f0f39f3abf.value.lowerGroup = .nominalOutsideIceline ∧
    R50f08f40b5308677.value.coHigh < Red8b3da7cc794328.value.coLow := by
  decide +kernel

/-- Claim 4: Chemical equilibration strongly alters the atmospheric composition for some groups.

What is proved over the records, with N1 as witness:
- Its typical envelope metallicity rises from 0.01 before to 0.6 after equilibration.
- Its typical post-equilibration C/O lies below the lower end of its formation C/O criterion.
- The paper attributes the alteration of its envelope composition to oxygen moving from
  mantle to envelope.

not stated: strongly: the paper gives no threshold for how large a change counts as strong. -/
theorem arXiv_2612_20569_claim_4 :
    Rd63192ff9c7c8c6d.value.subject = .group .nominalInsideIceline ∧
    Rd63192ff9c7c8c6d.value.quantity = .envelopeMetallicity ∧
    Rd63192ff9c7c8c6d.value.stage = some .afterFormation ∧
    R29528bf099eac0de.value.subject = .group .nominalInsideIceline ∧
    R29528bf099eac0de.value.quantity = .envelopeMetallicity ∧
    R29528bf099eac0de.value.stage = some .afterEquilibration ∧
    Rd63192ff9c7c8c6d.value.value < R29528bf099eac0de.value.value ∧
    R0ee1ba0041f110ae.value.subject = .group .nominalInsideIceline ∧
    R0ee1ba0041f110ae.value.stage = some .afterEquilibration ∧
    R0ee1ba0041f110ae.value.value < R52698c7d8725e052.value.coLow ∧
    R45dcf576da1e9146.value.subject = some .nominalInsideIceline ∧
    R45dcf576da1e9146.value.effect = .envelopeCompositionAltered := by
  decide +kernel

/-- Claim 5: Planets forming inside of the iceline (respectively sootline) have low Z from formation, with their envelope metallicity significantly increasing as a result of equilibration due to the partitioning of oxygen from the mantle into the envelope, while hydrogen dissolves into the mantle.

What is proved over the records:
- N1 (inside the water iceline) and S1 (inside the sootline) have lower Z after formation
  than N2 and S3 respectively, as the paper orders them.
- N1's Z rises from about 0.01, or about 0.005 under the other reported reading, to 0.6.
- S1's Z rises from about 0.01 to 0.25.
- The paper attributes the metallicity increase to hydrogen and helium dissolution into the
  mantle and to oxygen outgassing from the mantle.

not stated: significantly: the paper gives no threshold for a significant increase. -/
theorem arXiv_2612_20569_claim_5 :
    R52698c7d8725e052.value.location = .insideWaterIceline ∧
    Rcc70537194281d54.value.group = .sootInsideSootline ∧
    Rcc70537194281d54.value.location = .insideSootline ∧
    Re0cbab178c3f8950.value.quantity = .envelopeMetallicity ∧
    Re0cbab178c3f8950.value.stage = .afterFormation ∧
    Re0cbab178c3f8950.value.lowerGroup = .nominalInsideIceline ∧
    R119ad9e316ba4542.value.quantity = .envelopeMetallicity ∧
    R119ad9e316ba4542.value.stage = .afterFormation ∧
    R119ad9e316ba4542.value.lowerGroup = .sootInsideSootline ∧
    Rd63192ff9c7c8c6d.value.value < R29528bf099eac0de.value.value ∧
    Rf7a1778fe6e9c977.value.subject =
      .nearEnvelopeFractionMostly (ratTenPow (-2)) .nominalInsideIceline ∧
    Rf7a1778fe6e9c977.value.stage = some .afterFormation ∧
    Rf7a1778fe6e9c977.value.value < R29528bf099eac0de.value.value ∧
    Rcb69ea275cbfa959.value.subject =
      .nearEnvelopeFractionMostly (ratTenPow (-2)) .sootInsideSootline ∧
    Rcb69ea275cbfa959.value.stage = some .afterFormation ∧
    R75fe660ecf54140b.value.subject = .group .sootInsideSootline ∧
    R75fe660ecf54140b.value.stage = some .afterEquilibration ∧
    Rcb69ea275cbfa959.value.value < R75fe660ecf54140b.value.value ∧
    R4e5ec791f538d1e5.value.effect = .envelopeMetallicityIncrease ∧
    R4e5ec791f538d1e5.value.causes =
      [.hydrogenHeliumDissolutionIntoMantle, .oxygenMantleToEnvelope] := by
  decide +kernel

/-- Claim 6: Their C/O thereby also decreases.

What is proved over the records, for N1 and S1:
- Each group's typical post-equilibration C/O lies below the lower end of its formation C/O
  criterion.
- The paper reports S1 driven to lower C/O.
- For "thereby", the paper attributes C/O changes to oxygen redistribution. -/
theorem arXiv_2612_20569_claim_6 :
    R0ee1ba0041f110ae.value.subject = .group .nominalInsideIceline ∧
    R0ee1ba0041f110ae.value.quantity = .envelopeCO ∧
    R0ee1ba0041f110ae.value.stage = some .afterEquilibration ∧
    R0ee1ba0041f110ae.value.value < R52698c7d8725e052.value.coLow ∧
    Refa06a055f085388.value.subject = .group .sootInsideSootline ∧
    Refa06a055f085388.value.quantity = .envelopeCO ∧
    Refa06a055f085388.value.stage = some .afterEquilibration ∧
    Refa06a055f085388.value.value < Rcc70537194281d54.value.coLow ∧
    R172710b06f6123ef.value.group = .sootInsideSootline ∧
    R172710b06f6123ef.value.quantity = .envelopeCO ∧
    R172710b06f6123ef.value.direction = .decrease ∧
    Ra4b84d9ecaf60d2e.value.effect = .envelopeCOChange ∧
    Ra4b84d9ecaf60d2e.value.causes = [.oxygenRedistributionEnvelopeMantleCore] := by
  decide +kernel

/-- Claim 7: For disks without soot, equilibration leads to planets formed inside the iceline with a lower C/O than those forming outside of it, inverting the relation from formation.

What is proved over the records:
- After equilibration, the typical C/O of N1 (~10^-2) is below that of N2 (~10^-1), and the
  paper orders N2's C/O above N1's.
- After formation, N1's whole C/O criterion range lies above N2's. -/
theorem arXiv_2612_20569_claim_7 :
    R52698c7d8725e052.value.disk = .nominal ∧
    R50f08f40b5308677.value.disk = .nominal ∧
    R0ee1ba0041f110ae.value.subject = .group .nominalInsideIceline ∧
    R0ee1ba0041f110ae.value.quantity = .envelopeCO ∧
    R0ee1ba0041f110ae.value.stage = some .afterEquilibration ∧
    R618e79621c56b543.value.subject = .group .nominalOutsideIceline ∧
    R618e79621c56b543.value.quantity = .envelopeCO ∧
    R618e79621c56b543.value.stage = some .afterEquilibration ∧
    R0ee1ba0041f110ae.value.value < R618e79621c56b543.value.value ∧
    R6d762f1faf9885ad.value.quantity = .envelopeCO ∧
    R6d762f1faf9885ad.value.stage = .afterEquilibration ∧
    R6d762f1faf9885ad.value.higherGroup = .nominalOutsideIceline ∧
    R6d762f1faf9885ad.value.lowerGroup = .nominalInsideIceline ∧
    R50f08f40b5308677.value.coHigh < R52698c7d8725e052.value.coLow := by
  decide +kernel

/-- Claim 8: For planets forming outside of the iceline, the impact of equilibration is modest.

What is proved over the records:
- For N2 (outside the water iceline), equilibration lowers C/O by typically 25 percent.
- For S3 (outside the water iceline), Z falls from about 0.6 to about 0.5.

not stated: modest: the paper gives no threshold for a modest change. -/
theorem arXiv_2612_20569_claim_8 :
    R50f08f40b5308677.value.location = .outsideWaterIceline ∧
    Rc7d86d687143d9d2.value.group = .nominalOutsideIceline ∧
    Rc7d86d687143d9d2.value.quantity = .envelopeCO ∧
    Rc7d86d687143d9d2.value.direction = .decrease ∧
    Rc7d86d687143d9d2.value.percentTypical = some 25 ∧
    Red8b3da7cc794328.value.location = .outsideWaterIceline ∧
    Rab114b8a6944f947.value.subject = .group .sootOutsideIceline ∧
    Rab114b8a6944f947.value.stage = some .afterFormation ∧
    R57c6cfe43d5f6b10.value.subject = .group .sootOutsideIceline ∧
    R57c6cfe43d5f6b10.value.stage = some .afterEquilibration ∧
    Rab114b8a6944f947.value.value = (0.6 : Rat) ∧
    R57c6cfe43d5f6b10.value.value = (0.5 : Rat) ∧
    R57c6cfe43d5f6b10.value.value < Rab114b8a6944f947.value.value := by
  decide +kernel

/-- Claim 9: This implies that formation plays a large role in shaping the final composition, and different formation pathways can still be discerned after equilibration.

What is proved over the records, all after equilibration:
- N1 and N2 are distinct for the large majority of planets in C/O and Z combined, with N1's
  typical C/O below N2's.
- N1 and N2 are clearly distinguished by CH4.
- S1 is best separated from S2 and S3 by C/O.
- S3 tends to lower Z than S2, with some overlap.

not stated: large role: the paper gives no measure of how large formation's role is. -/
theorem arXiv_2612_20569_claim_9 :
    Rbb486ca20bc2862e.value.stage = .afterEquilibration ∧
    Rbb486ca20bc2862e.value.observable = .envelopeCOAndMetallicity ∧
    Rbb486ca20bc2862e.value.group = .nominalInsideIceline ∧
    Rbb486ca20bc2862e.value.others = [.nominalOutsideIceline] ∧
    Rbb486ca20bc2862e.value.verdict = .distinctForLargeMajority ∧
    R0ee1ba0041f110ae.value.value < R618e79621c56b543.value.value ∧
    Rb1b3c75b1d4ec46f.value.stage = .afterEquilibration ∧
    Rb1b3c75b1d4ec46f.value.observable = .methaneMixingRatio ∧
    Rb1b3c75b1d4ec46f.value.verdict = .clearlyDistinguished ∧
    Ra98a8f8248b51b01.value.stage = .afterEquilibration ∧
    Ra98a8f8248b51b01.value.observable = .envelopeCORatio ∧
    Ra98a8f8248b51b01.value.group = .sootInsideSootline ∧
    Ra98a8f8248b51b01.value.others = [.sootBetweenLines, .sootOutsideIceline] ∧
    Ra98a8f8248b51b01.value.verdict = .bestSeparated ∧
    R540d51e709c3818a.value.stage = .afterEquilibration ∧
    R540d51e709c3818a.value.observable = .envelopeMetallicityOnly ∧
    R540d51e709c3818a.value.verdict = .tendToDifferWithOverlap := by
  decide +kernel

end Organum

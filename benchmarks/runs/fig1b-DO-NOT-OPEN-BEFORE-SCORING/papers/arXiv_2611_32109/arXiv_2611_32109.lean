import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_32109_intake : Intake :=
  { source := "sha256:c10487d486a4aed0643117fbedd78cbf0124e77ccc6efbbcce5b99edcdfb579c", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+9f37c28e6f9d", submitter := "organum-reader" }

/-- one of the three Galilean satellites that form the Laplace resonant chain
    (Io, Europa, Ganymede). -/
inductive LaplaceChainMoon where
  /-- Io, the innermost member of the chain. -/
  | io
  /-- Europa, the middle member of the chain. -/
  | europa
  /-- Ganymede, the outermost member of the chain. -/
  | ganymede
  deriving DecidableEq, Repr

/-- how a satellite meets a sweeping Jovian tidal resonance, i.e. a resonance
    between the satellite's tidal forcing frequency and a normal mode of the planet. -/
inductive JovianResonanceEncounterKind where
  /-- resonance lock: the satellite is captured and its orbit tracks the drifting
      mode resonance. -/
  | lock
  /-- resonance crossing: the satellite passes through the region of maximum
      dissipation, entering and leaving on opposite sides. This is a transient encounter. -/
  | crossing
  /-- the source does not say whether the encounter is a lock or a crossing. -/
  | unspecified
  deriving DecidableEq, Repr

/-- which satellite, if any, is already locked to a Jovian mode when an encounter happens. -/
inductive PriorJovianLock where
  /-- no satellite is resonance locked. -/
  | noLock
  /-- the named satellite is already resonance locked. -/
  | locked (moon : LaplaceChainMoon)
  /-- the source does not say. -/
  | unspecified
  deriving DecidableEq, Repr

/-- an effect on the satellite system reported to follow an encounter with a
    Jovian tidal resonance. -/
inductive JovianEncounterEffect where
  /-- the migration of a satellite is altered (`none`: satellite not named). -/
  | migrationAltered (moon : Option LaplaceChainMoon)
  /-- the migration rate of the named satellite changes temporarily. -/
  | migrationTemporarilyChanged (moon : LaplaceChainMoon)
  /-- the Laplace resonant chain is carried outward with its resonances intact. -/
  | chainCarriedOutward
  /-- the encounter does not carry the chain outward. -/
  | chainNotCarriedOutward
  /-- orbital eccentricity is excited (`none`: satellite not named). -/
  | eccentricityExcited (moon : Option LaplaceChainMoon)
  /-- the libration center of the Laplace angle is shifted. The libration state
      (symmetric about pi or asymmetric) is defined by this center. -/
  | librationCenterShifted
  /-- the libration of the Laplace angle is perturbed, with no change of state stated. -/
  | librationPerturbed
  /-- the Laplace resonance survives the encounter. -/
  | laplaceResonanceSurvives
  /-- the Laplace resonance (the resonant chain) is disrupted or broken. -/
  | laplaceResonanceBroken
  /-- the named satellite is left behind by the outward-migrating others. -/
  | moonLeftBehind (moon : LaplaceChainMoon)
  /-- the named satellite stays locked to its Jovian mode during the encounter. -/
  | lockRetained (moon : LaplaceChainMoon)
  deriving DecidableEq, Repr

/-- how far a reported simulation finding reaches over the runs. -/
inductive SimulationFindingScope where
  /-- each listed effect is reported to occur in some of the runs ("can"). -/
  | inSomeRuns
  /-- the listed effects are reported for every such encounter in the runs. -/
  | inAllRuns
  /-- the finding is reported for one named simulation. -/
  | inOneRun
  deriving DecidableEq, Repr

/-- a reported outcome of satellite encounters with Jovian tidal resonances in
    N-body simulations. -/
structure JovianEncounterFinding where
  /-- the Jupiter interior model(s) whose tidal profile was used. -/
  interiorModels : String
  /-- the satellite that meets the resonance (`none`: not named). -/
  encounteringMoon : Option LaplaceChainMoon
  /-- lock, crossing, or unspecified. -/
  encounter : JovianResonanceEncounterKind
  /-- which satellite was already locked before the encounter. -/
  priorLock : PriorJovianLock
  /-- the reported effects. -/
  effects : List JovianEncounterEffect
  /-- how far over the runs the finding reaches. -/
  scope : SimulationFindingScope
  /-- conditions under which it is reported. -/
  condition : String
  /-- how it was obtained and how runs were selected. -/
  method : String
  /-- where it comes from. -/
  source : String

/-- how the upper value of transient episodes of tidal power is qualified. -/
inductive EpisodeOrderBound where
  /-- episodes approach that order. -/
  | approaching
  /-- episodes reach up to that order. -/
  | reachingUpTo
  deriving DecidableEq, Repr

/-- what the reported variation of tidal heating is attributed to. -/
inductive TidalHeatingVariationDriver where
  /-- changes in Europa's eccentricity as the satellites encounter and become
      locked to Jovian oscillation modes. -/
  | europaEccentricityChangesFromJovianResonanceEncounters
  /-- eccentricity variations of Europa, with no cause stated in the same passage. -/
  | europaEccentricityVariations
  deriving DecidableEq, Repr

/-- an order-of-magnitude summary of tidal power in watts: the general level lies
    between ten to the `baselineLowOrderExp` and ten to the `baselineHighOrderExp` W,
    and shorter episodes reach about ten to the `episodeOrderExp` W. -/
structure TidalPowerOrderSummary where
  /-- the body in which the heat is produced. -/
  body : String
  /-- decimal exponent of the lower end of the general power level, in W. -/
  baselineLowOrderExp : Nat
  /-- decimal exponent of the upper end of the general power level, in W. -/
  baselineHighOrderExp : Nat
  /-- decimal exponent of the power of episodes, in W. -/
  episodeOrderExp : Nat
  /-- how the episode value is qualified. -/
  episodeBound : EpisodeOrderBound
  /-- what the variation is attributed to (`none`: not stated). -/
  driver : Option TidalHeatingVariationDriver
  /-- which simulations. -/
  sample : String
  /-- how the power was obtained. -/
  method : String
  /-- conditions. -/
  condition : String
  /-- where it comes from. -/
  source : String

/-- the eccentricity-damping set-up of the satellites in the frequency-dependent
    integrations. Io's timescale is `ioTauEMantissa` times ten to the
    `ioTauEDecimalExp` years. Europa's and Ganymede's are given as multiples of Io's. -/
structure SatelliteEccentricityDampingSetup where
  /-- mantissa of Io's eccentricity-damping timescale, in yr. -/
  ioTauEMantissa : Nat
  /-- decimal exponent of Io's eccentricity-damping timescale, in yr. -/
  ioTauEDecimalExp : Nat
  /-- Europa's eccentricity-damping timescale divided by Io's. -/
  europaTauERatioToIo : Nat
  /-- Ganymede's eccentricity-damping timescale divided by Io's. -/
  ganymedeTauERatioToIo : Nat
  /-- whether the timescales are held constant within each integration. -/
  heldConstantWithinRun : Bool
  /-- whether thermal feedback in the moons is modelled. -/
  satelliteThermalFeedbackModelled : Bool
  /-- which integrations it applies to. -/
  scope : String
  /-- how the values were chosen. -/
  basis : String
  /-- where it comes from. -/
  source : String

/-- Summary of what encounters with sweeping Jovian mode resonances do, given at
    the start of the frequency-dependent results. -/
def R82420e7d63a42795 : Record JovianEncounterFinding :=
  { value :=
      { interiorModels := "Compact, Smooth and Sharp dilute-core models of Jupiter",
        encounteringMoon := none,
        encounter := JovianResonanceEncounterKind.unspecified,
        priorLock := PriorJovianLock.unspecified,
        effects := [JovianEncounterEffect.migrationAltered none,
                    JovianEncounterEffect.eccentricityExcited none,
                    JovianEncounterEffect.librationCenterShifted,
                    JovianEncounterEffect.laplaceResonanceBroken],
        scope := SimulationFindingScope.inSomeRuns,
        condition := "Jovian mode resonances sweeping through the satellite system as mode frequencies drift; satellite eccentricity-damping timescales fixed within each integration",
        method := "REBOUNDx N-body integrations of Io, Europa and Ganymede with frequency-dependent tidal migration timescales",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Outcome of Io locking to a Jovian tidal resonance. -/
def R4db108b18a618973 : Record JovianEncounterFinding :=
  { value :=
      { interiorModels := "Compact, Smooth and Sharp dilute-core models of Jupiter",
        encounteringMoon := some LaplaceChainMoon.io,
        encounter := JovianResonanceEncounterKind.lock,
        priorLock := PriorJovianLock.unspecified,
        effects := [JovianEncounterEffect.chainCarriedOutward,
                    JovianEncounterEffect.laplaceResonanceSurvives],
        scope := SimulationFindingScope.inSomeRuns,
        condition := "satellites initialized in the Laplace resonance",
        method := "REBOUNDx N-body integrations; outcomes identified by manual inspection over initial conditions, tidal parameters and interior models; encounters whose outcome is sensitive to the numerical prescription excluded",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Outcome of Europa locking when the coupled resonances remain intact. -/
def Rfc1dd078aeb1f132 : Record JovianEncounterFinding :=
  { value :=
      { interiorModels := "Compact, Smooth and Sharp dilute-core models of Jupiter",
        encounteringMoon := some LaplaceChainMoon.europa,
        encounter := JovianResonanceEncounterKind.lock,
        priorLock := PriorJovianLock.unspecified,
        effects := [JovianEncounterEffect.chainCarriedOutward],
        scope := SimulationFindingScope.inSomeRuns,
        condition := "provided the coupled resonances remain intact",
        method := "REBOUNDx N-body integrations; outcomes identified by manual inspection",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Other outcome of Europa locking: Io left behind and the Laplace resonance disrupted. -/
def R0ec88c13ba370b23 : Record JovianEncounterFinding :=
  { value :=
      { interiorModels := "Compact, Smooth and Sharp dilute-core models of Jupiter",
        encounteringMoon := some LaplaceChainMoon.europa,
        encounter := JovianResonanceEncounterKind.lock,
        priorLock := PriorJovianLock.unspecified,
        effects := [JovianEncounterEffect.moonLeftBehind LaplaceChainMoon.io,
                    JovianEncounterEffect.laplaceResonanceBroken],
        scope := SimulationFindingScope.inSomeRuns,
        condition := "other cases of Europa locking",
        method := "REBOUNDx N-body integrations; outcomes identified by manual inspection",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Outcome of Ganymede locking, reported for the simulations of the paper. -/
def R6bbf3f8a9062d6f4 : Record JovianEncounterFinding :=
  { value :=
      { interiorModels := "Compact, Smooth and Sharp dilute-core models of Jupiter",
        encounteringMoon := some LaplaceChainMoon.ganymede,
        encounter := JovianResonanceEncounterKind.lock,
        priorLock := PriorJovianLock.unspecified,
        effects := [JovianEncounterEffect.chainNotCarriedOutward,
                    JovianEncounterEffect.moonLeftBehind LaplaceChainMoon.io,
                    JovianEncounterEffect.moonLeftBehind LaplaceChainMoon.europa,
                    JovianEncounterEffect.laplaceResonanceBroken],
        scope := SimulationFindingScope.inAllRuns,
        condition := "in the simulations of this paper",
        method := "REBOUNDx N-body integrations; outcomes identified by manual inspection",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Io's resonance crossings in the Sharp-core simulation after Europa had become
    resonance locked. -/
def R8a30db79d679a61d : Record JovianEncounterFinding :=
  { value :=
      { interiorModels := "Sharp dilute-core model of Jupiter",
        encounteringMoon := some LaplaceChainMoon.io,
        encounter := JovianResonanceEncounterKind.crossing,
        priorLock := PriorJovianLock.locked LaplaceChainMoon.europa,
        effects := [JovianEncounterEffect.migrationTemporarilyChanged LaplaceChainMoon.io,
                    JovianEncounterEffect.eccentricityExcited (some LaplaceChainMoon.europa),
                    JovianEncounterEffect.librationPerturbed,
                    JovianEncounterEffect.lockRetained LaplaceChainMoon.europa,
                    JovianEncounterEffect.laplaceResonanceSurvives],
        scope := SimulationFindingScope.inOneRun,
        condition := "Europa already locked to a Jovian mode; Io crosses Jovian tidal resonances",
        method := "REBOUNDx N-body integration with the Sharp-core tidal migration profile",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Europa's tidal power in the representative simulations, as given in the discussion. -/
def R8fc3401e69876e37 : Record TidalPowerOrderSummary :=
  { value :=
      { body := "Europa",
        baselineLowOrderExp := 11,
        baselineHighOrderExp := 12,
        episodeOrderExp := 13,
        episodeBound := EpisodeOrderBound.approaching,
        driver := some TidalHeatingVariationDriver.europaEccentricityChangesFromJovianResonanceEncounters,
        sample := "representative Compact, Smooth and Sharp core simulations",
        method := "inferred from Europa's eccentricity with the conventional tidal heating relation and the adopted eccentricity-damping timescale, not a coupled thermal-evolution model",
        condition := "adopted eccentricity-damping timescale",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Europa's background tidal power in the representative simulations, as given
    in the conclusions. -/
def Rfed2687c36dc0404 : Record TidalPowerOrderSummary :=
  { value :=
      { body := "Europa",
        baselineLowOrderExp := 11,
        baselineHighOrderExp := 12,
        episodeOrderExp := 13,
        episodeBound := EpisodeOrderBound.reachingUpTo,
        driver := some TidalHeatingVariationDriver.europaEccentricityVariations,
        sample := "representative simulations",
        method := "inferred from Europa's eccentricity variations",
        condition := "adopted damping prescription",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- The satellites' eccentricity-damping set-up in the frequency-dependent integrations. -/
def Ra8e44373fb69ff01 : Record SatelliteEccentricityDampingSetup :=
  { value :=
      { ioTauEMantissa := 6,
        ioTauEDecimalExp := 6,
        europaTauERatioToIo := 50,
        ganymedeTauERatioToIo := 50,
        heldConstantWithinRun := true,
        satelliteThermalFeedbackModelled := false,
        scope := "each frequency-dependent integration",
        basis := "chosen to isolate the effects of moon interior rheological feedbacks; motivated by order-of-magnitude tidal-damping estimates and treated as model parameters",
        source := "this paper" },
    intake := arXiv_2611_32109_intake }

/-- Claim 1: Encounters with a Jovian tidal resonance can alter the libration state of the Laplace angle, excite orbital eccentricity, and/or destroy the Laplace resonant chain.

    Read as: each of the three effects is reported in some encounters. A shift of the
    Laplace angle's libration center is a change of libration state, since the paper
    defines the states by their libration center. -/
theorem arXiv_2611_32109_claim_1 :
    R82420e7d63a42795.value.scope = SimulationFindingScope.inSomeRuns ∧
    JovianEncounterEffect.librationCenterShifted ∈ R82420e7d63a42795.value.effects ∧
    JovianEncounterEffect.eccentricityExcited none ∈ R82420e7d63a42795.value.effects ∧
    JovianEncounterEffect.laplaceResonanceBroken ∈ R82420e7d63a42795.value.effects := by
  decide

/-- Claim 2: The outcome of the satellite system depends on which moon experiences enhanced tidal migration.

    Read as: a lock of Io can carry the chain outward, while a lock of Ganymede, in all
    runs, does not. The same kind of encounter by different moons gives different outcomes. -/
theorem arXiv_2611_32109_claim_2 :
    R4db108b18a618973.value.encounter = JovianResonanceEncounterKind.lock ∧
    R6bbf3f8a9062d6f4.value.encounter = JovianResonanceEncounterKind.lock ∧
    R4db108b18a618973.value.encounteringMoon ≠ R6bbf3f8a9062d6f4.value.encounteringMoon ∧
    JovianEncounterEffect.chainCarriedOutward ∈ R4db108b18a618973.value.effects ∧
    R6bbf3f8a9062d6f4.value.scope = SimulationFindingScope.inAllRuns ∧
    JovianEncounterEffect.chainNotCarriedOutward ∈ R6bbf3f8a9062d6f4.value.effects := by
  decide

/-- Claim 3: Resonance locks involving Io or Europa can sustain outward migration of the Laplace resonant chain, whereas Ganymede locks destroy the chain. -/
theorem arXiv_2611_32109_claim_3 :
    (R4db108b18a618973.value.encounteringMoon = some LaplaceChainMoon.io ∧
      R4db108b18a618973.value.encounter = JovianResonanceEncounterKind.lock ∧
      JovianEncounterEffect.chainCarriedOutward ∈ R4db108b18a618973.value.effects) ∧
    (Rfc1dd078aeb1f132.value.encounteringMoon = some LaplaceChainMoon.europa ∧
      Rfc1dd078aeb1f132.value.encounter = JovianResonanceEncounterKind.lock ∧
      JovianEncounterEffect.chainCarriedOutward ∈ Rfc1dd078aeb1f132.value.effects) ∧
    (R6bbf3f8a9062d6f4.value.encounteringMoon = some LaplaceChainMoon.ganymede ∧
      R6bbf3f8a9062d6f4.value.encounter = JovianResonanceEncounterKind.lock ∧
      R6bbf3f8a9062d6f4.value.scope = SimulationFindingScope.inAllRuns ∧
      JovianEncounterEffect.laplaceResonanceBroken ∈ R6bbf3f8a9062d6f4.value.effects) := by
  decide

/-- Claim 4: Notably, transient resonance crossings can excite Europa's eccentricity without breaking the Laplace resonance. -/
theorem arXiv_2611_32109_claim_4 :
    R8a30db79d679a61d.value.encounter = JovianResonanceEncounterKind.crossing ∧
    JovianEncounterEffect.eccentricityExcited (some LaplaceChainMoon.europa)
      ∈ R8a30db79d679a61d.value.effects ∧
    JovianEncounterEffect.laplaceResonanceSurvives ∈ R8a30db79d679a61d.value.effects ∧
    JovianEncounterEffect.laplaceResonanceBroken ∉ R8a30db79d679a61d.value.effects := by
  decide

/-- Claim 5: Under our adopted eccentricity-damping prescription, the baseline tidal power is typically of the order $10^{11}$-$10^{12}$ W, with transient episodes reaching roughly an order of magnitude higher power.

    Read as: in both summaries the general level spans the orders eleven to twelve
    (decimal exponents, W) and episodes lie one order above the upper end of that level. -/
theorem arXiv_2611_32109_claim_5 :
    (R8fc3401e69876e37.value.baselineLowOrderExp = 11 ∧
      R8fc3401e69876e37.value.baselineHighOrderExp = 12 ∧
      R8fc3401e69876e37.value.episodeOrderExp =
        R8fc3401e69876e37.value.baselineHighOrderExp + 1) ∧
    (Rfed2687c36dc0404.value.baselineLowOrderExp = 11 ∧
      Rfed2687c36dc0404.value.baselineHighOrderExp = 12 ∧
      Rfed2687c36dc0404.value.episodeOrderExp =
        Rfed2687c36dc0404.value.baselineHighOrderExp + 1) := by
  decide

/-- Claim 6: These results provide a mechanism for episodic tidal heating on Europa without requiring thermal feedback within the satellites.

    Read as: with satellite eccentricity damping held constant and no thermal feedback
    modelled, Europa's tidal power shows episodes above its general level. These are
    attributed to eccentricity changes from encounters with Jovian oscillation modes. -/
theorem arXiv_2611_32109_claim_6 :
    Ra8e44373fb69ff01.value.satelliteThermalFeedbackModelled = false ∧
    Ra8e44373fb69ff01.value.heldConstantWithinRun = true ∧
    R8fc3401e69876e37.value.driver =
      some TidalHeatingVariationDriver.europaEccentricityChangesFromJovianResonanceEncounters ∧
    R8fc3401e69876e37.value.baselineHighOrderExp < R8fc3401e69876e37.value.episodeOrderExp := by
  decide

end Organum

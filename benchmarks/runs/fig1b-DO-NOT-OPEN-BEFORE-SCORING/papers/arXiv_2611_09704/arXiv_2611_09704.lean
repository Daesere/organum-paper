import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_09704_intake : Intake :=
  { source := "sha256:e7ec0f050ffaf9e9ee3a932c74d61eae96e8e234a7956ddf8740d56da7906d40", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- a crystallographic point group (Schoenflies label) used to classify the
    symmetry of a quantum-dot Hamiltonian, of its confinement geometry, or of
    the optical selection rules a spectrum resembles. No existing word in the
    library names point groups. -/
inductive QDPointGroup where
  /-- D3h: threefold axis, three vertical mirrors and a horizontal mirror. -/
  | D3h
  /-- C3v: threefold axis and three vertical mirrors. -/
  | C3v
  /-- C2v: a twofold axis and two mirror planes containing it. -/
  | C2v
  /-- Cs: a single mirror plane. -/
  | Cs
  /-- C3: a threefold rotation axis only. -/
  | C3
  /-- C1: the identity only. -/
  | C1
  deriving DecidableEq, Repr

/-- the number of spatial symmetry operations of the point group. -/
def QDPointGroup.order : QDPointGroup → Nat
  | .D3h => 12
  | .C3v => 6
  | .C2v => 4
  | .Cs => 2
  | .C3 => 3
  | .C1 => 1

/-- a type-III magnetic point group G(H) at a fixed magnetic field: the parent
    point group G of the zero-field system and its subgroup H of operations
    that remain unitary; the operations of G − H reverse the field and remain
    symmetries only combined with time reversal. -/
structure QDMagneticPointGroup where
  /-- the parent point group G (zero field). -/
  parent : QDPointGroup
  /-- the unitary subgroup H. -/
  unitary : QDPointGroup
  deriving DecidableEq, Repr

/-- a Cartesian polarisation direction of an emitted photon in the [111]
    frame of the dot (x, y in the growth plane, z along the growth axis). -/
inductive QDDipoleAxis where
  /-- in-plane x. -/
  | x
  /-- in-plane y. -/
  | y
  /-- along the growth axis z. -/
  | z
  deriving DecidableEq, Repr

/-- how a paper reports the oscillator strengths of a set of transitions in a
    calculated spectrum, in its own qualitative terms. -/
inductive QDOscillatorStrengthReport where
  /-- reported as strongly suppressed relative to the dominant transitions. -/
  | stronglySuppressed
  deriving DecidableEq, Repr

/-- the in-plane polarisation character that a set of selection rules
    requires or permits for an allowed transition. -/
inductive QDInPlanePolarisation where
  /-- the rules require circular polarisation. -/
  | circular
  /-- the rules permit general elliptical polarisation. -/
  | elliptical
  deriving DecidableEq, Repr

/-- one optical transition counted in a reported spectrum. Its polarisation,
    if known, is given by the record that holds it. -/
structure QDCountedTransition where
  /-- the paper's label for the transition, if it gives one. -/
  label : Option String

/-- a calculated zero-field excitonic spectrum of a quantum dot, compared by
    the paper with the selection rules of point groups: the exact symmetry of
    the Hamiltonian, the reference group whose allowed transitions the
    dominant lines coincide with, and how the extra channels (allowed by the
    exact symmetry but forbidden by the reference) are reported. Unlike
    `ModelExperimentComparison`, it pairs no numbers with measurements. -/
structure ZeroFieldSpectrumSymmetryReport where
  /-- the modelled dot structure. -/
  structureDesc : String
  /-- the excitonic complex. -/
  complex : String
  /-- how the spectrum was computed, and by whom. -/
  method : String
  /-- the exact symmetry of the full zero-field Hamiltonian. -/
  exactSymmetry : QDPointGroup
  /-- the reference group whose allowed transitions the dominant lines coincide with, as the paper reports. -/
  dominantCoincideWith : QDPointGroup
  /-- polarisations of the dominant lines, if stated. -/
  dominantPolarisations : Option (List QDDipoleAxis)
  /-- the reported strength of the extra channels allowed by the exact symmetry but forbidden by the reference. -/
  extraChannels : QDOscillatorStrengthReport
  /-- polarisations of lines reported as much weaker, if stated. -/
  weakLines : Option (List QDDipoleAxis)
  /-- e such that a weak line becomes visible after magnification by 10^e, if stated. -/
  weakLineMagnificationExponent : Option Nat

/-- a calculated trion spectrum of a quantum dot in a magnetic field along
    the growth axis (Faraday geometry), as the paper reports it. -/
structure FaradayTrionSpectrumReport where
  /-- the modelled dot structure. -/
  structureDesc : String
  /-- the excitonic complex. -/
  complex : String
  /-- how the spectrum was computed, and by whom. -/
  method : String
  /-- the direction of the applied field. -/
  fieldDirection : String
  /-- the lowest field of the computed range, in tesla. -/
  fieldMinTesla : Nat
  /-- the highest field of the computed range, in tesla. -/
  fieldMaxTesla : Nat
  /-- the dominant transitions obtained. -/
  dominantTransitions : List QDCountedTransition
  /-- the magnetic point group whose reference helicity pattern the dominant transitions follow, as reported. -/
  helicityPatternFollows : QDMagneticPointGroup
  /-- the exact magnetic point group of the system at finite field. -/
  exactMagneticGroup : QDMagneticPointGroup
  /-- e such that the opposite-helicity component of each dominant transition
      is suppressed to approximately the 10^e level relative to its dominant
      circular component (weak-to-strong circular intensity ratio). -/
  oppositeHelicityLevelExponent : Int
  /-- whether each transition also carries a weak z-polarised component. -/
  zComponentsPresent : Bool
  /-- whether the dominant helicity assignments stay unchanged over the field range. -/
  helicityAssignmentsUnchangedOverRange : Bool

/-- the optical selection rules a magnetic point group gives for the trion
    in Faraday geometry: which transitions are allowed with in-plane
    polarisation, and how the rest behave. -/
structure FaradayTrionSelectionRules where
  /-- the magnetic point group. -/
  group : QDMagneticPointGroup
  /-- the trion and hole basis assumed. -/
  complex : String
  /-- the field direction. -/
  fieldDirection : String
  /-- one entry per transition allowed with in-plane polarisation, with the polarisation character the rules require or permit. -/
  inPlaneAllowed : List QDInPlanePolarisation
  /-- whether the transitions not allowed in-plane are allowed only in z polarisation, if stated. -/
  othersOnlyZ : Option Bool
  /-- whether z-polarised components are symmetry allowed, if stated. -/
  zAllowed : Option Bool
  /-- how the rules were obtained, and where they come from. -/
  derivation : String

/-- a trion line pattern in Faraday geometry observed experimentally in a
    cited study, as the paper reports it. Unlike `ModelExperimentComparison`,
    it holds a reported pattern, not paired predicted and measured values. -/
structure ObservedFaradayTrionPattern where
  /-- the dots measured. -/
  system : String
  /-- the field configuration. -/
  fieldDirection : String
  /-- the study the observation comes from. -/
  study : String
  /-- the trion transitions observed. -/
  lines : List QDCountedTransition
  /-- the point group whose expected pattern the observation resembles, as reported. -/
  resembles : Option QDPointGroup
  /-- the point group the observation is reported inconsistent with, if stated. -/
  inconsistentWith : Option QDPointGroup

/-- the dominant optical response of a zero-field spectrum is like the
    reference group `g`, by the paper's criterion: the dominant transitions
    coincide with those `g` allows, and the extra channels permitted only by
    the exact lower symmetry are reported as strongly suppressed. -/
abbrev DominantResponseLike (s : ZeroFieldSpectrumSymmetryReport) (g : QDPointGroup) : Prop :=
  s.dominantCoincideWith = g ∧ s.extraChannels = QDOscillatorStrengthReport.stronglySuppressed

/-- the truncated dot structure used throughout. -/
private def truncatedDot : String :=
  "site-controlled [111]-oriented GaAs/(Al,Ga)As quantum dot modelled as an equilateral triangular prism intersected by an (Al,Ga)As vertical quantum wire, with one corner of both dot and wire truncated by 30%"

/-- the untruncated (ideal) dot structure. -/
private def idealDot : String :=
  "site-controlled [111]-oriented GaAs/(Al,Ga)As quantum dot modelled as an equilateral triangular prism intersected by an (Al,Ga)As vertical quantum wire, without truncation (ideal geometry)"

/-- the calculation method of the paper. -/
private def calculationMethod : String :=
  "eight-band k·p envelope-function theory with strain and piezoelectric potential, a self-consistent Hartree single-particle basis and configuration interaction over the bound states, polarisation-resolved spectra from Fermi's golden rule; computed in this paper"

/-- zero-field spectrum of the heavy-hole-dominant ground exciton of the truncated dot. -/
def Ra777830e83c474fe : Record ZeroFieldSpectrumSymmetryReport :=
  { value :=
      { structureDesc := truncatedDot,
        complex := "neutral exciton whose dominant configuration is the electron ground state with the heavy-hole-dominant hole ground state",
        method := calculationMethod,
        exactSymmetry := QDPointGroup.Cs,
        dominantCoincideWith := QDPointGroup.C2v,
        dominantPolarisations := some [QDDipoleAxis.x, QDDipoleAxis.y],
        extraChannels := QDOscillatorStrengthReport.stronglySuppressed,
        weakLines := some [QDDipoleAxis.z],
        weakLineMagnificationExponent := some 3 },
    intake := arXiv_2611_09704_intake }

/-- zero-field spectrum of the light-hole-dominant excited exciton of the truncated dot. -/
def Ra640f4136d352c75 : Record ZeroFieldSpectrumSymmetryReport :=
  { value :=
      { structureDesc := truncatedDot,
        complex := "neutral exciton whose dominant configuration is the electron ground state with the light-hole-dominant second excited hole state",
        method := calculationMethod,
        exactSymmetry := QDPointGroup.Cs,
        dominantCoincideWith := QDPointGroup.C2v,
        dominantPolarisations := none,
        extraChannels := QDOscillatorStrengthReport.stronglySuppressed,
        weakLines := none,
        weakLineMagnificationExponent := none },
    intake := arXiv_2611_09704_intake }

/-- zero-field spectrum of the heavy-hole-dominant ground exciton of the ideal dot. -/
def R9e26c42fa3e97b52 : Record ZeroFieldSpectrumSymmetryReport :=
  { value :=
      { structureDesc := idealDot,
        complex := "neutral exciton whose dominant configuration is the electron ground state with the heavy-hole-dominant hole ground state",
        method := calculationMethod,
        exactSymmetry := QDPointGroup.C3v,
        dominantCoincideWith := QDPointGroup.D3h,
        dominantPolarisations := none,
        extraChannels := QDOscillatorStrengthReport.stronglySuppressed,
        weakLines := none,
        weakLineMagnificationExponent := some 6 },
    intake := arXiv_2611_09704_intake }

/-- calculated Faraday-geometry trion spectrum of the truncated dot. -/
def R5d5b1c8c60810e85 : Record FaradayTrionSpectrumReport :=
  { value :=
      { structureDesc := truncatedDot,
        complex := "positively charged trion ground state",
        method := calculationMethod,
        fieldDirection := "along the [111] growth direction (Faraday geometry)",
        fieldMinTesla := 0,
        fieldMaxTesla := 9,
        dominantTransitions := [{ label := some "ν1" }, { label := some "ν2" },
                                { label := some "ν3" }, { label := some "ν4" }],
        helicityPatternFollows := { parent := QDPointGroup.C3v, unitary := QDPointGroup.C3 },
        exactMagneticGroup := { parent := QDPointGroup.Cs, unitary := QDPointGroup.C1 },
        oppositeHelicityLevelExponent := -3,
        zComponentsPresent := true,
        helicityAssignmentsUnchangedOverRange := true },
    intake := arXiv_2611_09704_intake }

/-- trion selection rules of the C3v(C3) magnetic point group in Faraday geometry. -/
def Rfe5c248e62165d48 : Record FaradayTrionSelectionRules :=
  { value :=
      { group := { parent := QDPointGroup.C3v, unitary := QDPointGroup.C3 },
        complex := "positively charged trion of one electron and two heavy-hole states",
        fieldDirection := "B parallel to [111], along the threefold rotation axis (Faraday geometry)",
        inPlaneAllowed := [QDInPlanePolarisation.circular, QDInPlanePolarisation.circular,
                           QDInPlanePolarisation.circular, QDInPlanePolarisation.circular],
        othersOnlyZ := none,
        zAllowed := none,
        derivation := "group-theoretical selection rules of the magnetic point group, summarised in this paper following Durnev et al. (cited)" },
    intake := arXiv_2611_09704_intake }

/-- trion selection rules of the C2v(Cs) magnetic point group in Faraday geometry. -/
def R62f078c452b76ebf : Record FaradayTrionSelectionRules :=
  { value :=
      { group := { parent := QDPointGroup.C2v, unitary := QDPointGroup.Cs },
        complex := "positively charged trion with a pure heavy-hole two-hole singlet",
        fieldDirection := "B parallel to [111], perpendicular to the in-plane twofold axis (Faraday geometry)",
        inPlaneAllowed := [QDInPlanePolarisation.circular, QDInPlanePolarisation.circular],
        othersOnlyZ := some true,
        zAllowed := some true,
        derivation := "derived in this paper (supplementary information) from the mirror eigenvalues of the unitary subgroup" },
    intake := arXiv_2611_09704_intake }

/-- trion selection rules of the Cs(C1) magnetic point group in Faraday geometry. -/
def R1c11363b5a674ff2 : Record FaradayTrionSelectionRules :=
  { value :=
      { group := { parent := QDPointGroup.Cs, unitary := QDPointGroup.C1 },
        complex := "positively charged trion with a pure heavy-hole two-hole singlet",
        fieldDirection := "B parallel to [111] (Faraday geometry)",
        inPlaneAllowed := [QDInPlanePolarisation.elliptical, QDInPlanePolarisation.elliptical,
                           QDInPlanePolarisation.elliptical, QDInPlanePolarisation.elliptical],
        othersOnlyZ := none,
        zAllowed := some true,
        derivation := "derived in this paper (supplementary information) from the surviving anti-unitary symmetry" },
    intake := arXiv_2611_09704_intake }

/-- the trion pattern observed by Durnev et al. in droplet dots. -/
def R950f3b5399ad3cea : Record ObservedFaradayTrionPattern :=
  { value :=
      { system := "[111]-oriented GaAs/(Al,Ga)As droplet quantum dots",
        fieldDirection := "applied magnetic field; the field configuration of the observation is not restated in the passage",
        study := "Durnev et al. (cited)",
        lines := [{ label := none }, { label := none }, { label := none }, { label := none }],
        resembles := some QDPointGroup.C3v,
        inconsistentWith := some QDPointGroup.C2v },
    intake := arXiv_2611_09704_intake }

/-- the trion response observed by Barcan et al. in site-controlled dots. -/
def R625a22e88f4bc381 : Record ObservedFaradayTrionPattern :=
  { value :=
      { system := "site-controlled (In,Ga)As quantum dots",
        fieldDirection := "Faraday geometry",
        study := "Barcan et al. (cited)",
        lines := [{ label := none }, { label := none }, { label := none }, { label := none }],
        resembles := some QDPointGroup.C3v,
        inconsistentWith := none },
    intake := arXiv_2611_09704_intake }

/-- Claim 1: At zero field, the optical response remains predominantly $C_{2v}$-like because the additional low-symmetry transitions carry only weak oscillator strengths.

    Stated for both calculated excitons of the truncated dot: the dominant
    lines coincide with the C2v-allowed ones, the exact symmetry is the lower
    Cs, and the extra Cs-only channels are reported strongly suppressed; by
    the paper's criterion the C2v-likeness rests on that suppression. -/
theorem arXiv_2611_09704_claim_1 :
    DominantResponseLike Ra777830e83c474fe.value QDPointGroup.C2v ∧
    Ra777830e83c474fe.value.exactSymmetry = QDPointGroup.Cs ∧
    Ra777830e83c474fe.value.exactSymmetry.order < Ra777830e83c474fe.value.dominantCoincideWith.order ∧
    DominantResponseLike Ra640f4136d352c75.value QDPointGroup.C2v ∧
    Ra640f4136d352c75.value.exactSymmetry = QDPointGroup.Cs ∧
    Ra640f4136d352c75.value.exactSymmetry.order < Ra640f4136d352c75.value.dominantCoincideWith.order := by
  decide +kernel

/-- Claim 2: In Faraday geometry, the same reduced-symmetry structure produces four dominant, nearly circularly polarised trion transitions, reproducing the experimentally observed $C_{3v}$-like response.

    Same structure as the zero-field Cs records; four dominant transitions
    following the C3v(C3) helicity pattern (four in-plane lines), with the
    opposite helicity at about the 10^-3 level; the count matches both cited
    experiments, which resemble the C3v pattern.
    not stated: nearly circularly polarised: the paper reports an opposite-helicity level of about 10^-3 but gives no ellipticity threshold for "nearly circular". -/
theorem arXiv_2611_09704_claim_2 :
    R5d5b1c8c60810e85.value.structureDesc = Ra777830e83c474fe.value.structureDesc ∧
    Ra777830e83c474fe.value.exactSymmetry = QDPointGroup.Cs ∧
    R5d5b1c8c60810e85.value.exactMagneticGroup.parent = QDPointGroup.Cs ∧
    R5d5b1c8c60810e85.value.dominantTransitions.length = 4 ∧
    R5d5b1c8c60810e85.value.oppositeHelicityLevelExponent = -3 ∧
    R5d5b1c8c60810e85.value.helicityPatternFollows = Rfe5c248e62165d48.value.group ∧
    Rfe5c248e62165d48.value.group.parent = QDPointGroup.C3v ∧
    Rfe5c248e62165d48.value.inPlaneAllowed.length = R5d5b1c8c60810e85.value.dominantTransitions.length ∧
    R950f3b5399ad3cea.value.lines.length = R5d5b1c8c60810e85.value.dominantTransitions.length ∧
    R950f3b5399ad3cea.value.resembles = some QDPointGroup.C3v ∧
    R625a22e88f4bc381.value.lines.length = R5d5b1c8c60810e85.value.dominantTransitions.length ∧
    R625a22e88f4bc381.value.resembles = some QDPointGroup.C3v := by
  refine ⟨rfl, ?_⟩
  decide +kernel

/-- Claim 3: By contrast, an exact $C_{2v}$ description inferred from the zero-field spectrum permits only two such trion transitions and therefore fails at finite field.

    The C2v(Cs) group, whose parent is the C2v the zero-field spectrum
    resembles, allows two in-plane transitions, fewer than the four dominant
    calculated and the four observed in each cited experiment (the paper's
    criterion of incompatibility). -/
theorem arXiv_2611_09704_claim_3 :
    R62f078c452b76ebf.value.group.parent = Ra777830e83c474fe.value.dominantCoincideWith ∧
    R62f078c452b76ebf.value.group.unitary = QDPointGroup.Cs ∧
    R62f078c452b76ebf.value.inPlaneAllowed.length = 2 ∧
    R62f078c452b76ebf.value.inPlaneAllowed.length < R5d5b1c8c60810e85.value.dominantTransitions.length ∧
    R62f078c452b76ebf.value.inPlaneAllowed.length < R950f3b5399ad3cea.value.lines.length ∧
    R62f078c452b76ebf.value.inPlaneAllowed.length < R625a22e88f4bc381.value.lines.length := by
  decide +kernel

/-- Claim 4: Our results thus provide a unified description of the zero and finite magnetic field optical response without any restoration or enhancement of the underlying structural symmetry.

    One structure underlies both regimes; its exact symmetry is Cs at zero
    field and Cs(C1), with parent Cs, at finite field, below the C2v and C3v
    its responses resemble; zero-field responses are C2v-like, the Faraday
    response follows C3v(C3), and Cs(C1) permits as many in-plane transitions
    as the dominant ones, matching the observed count. -/
theorem arXiv_2611_09704_claim_4 :
    R5d5b1c8c60810e85.value.structureDesc = Ra777830e83c474fe.value.structureDesc ∧
    R5d5b1c8c60810e85.value.structureDesc = Ra640f4136d352c75.value.structureDesc ∧
    DominantResponseLike Ra777830e83c474fe.value QDPointGroup.C2v ∧
    DominantResponseLike Ra640f4136d352c75.value QDPointGroup.C2v ∧
    Ra777830e83c474fe.value.exactSymmetry = QDPointGroup.Cs ∧
    Ra640f4136d352c75.value.exactSymmetry = QDPointGroup.Cs ∧
    Ra777830e83c474fe.value.exactSymmetry.order < Ra777830e83c474fe.value.dominantCoincideWith.order ∧
    R5d5b1c8c60810e85.value.exactMagneticGroup.parent = Ra777830e83c474fe.value.exactSymmetry ∧
    R5d5b1c8c60810e85.value.helicityPatternFollows.parent = QDPointGroup.C3v ∧
    R5d5b1c8c60810e85.value.exactMagneticGroup.parent.order < R5d5b1c8c60810e85.value.helicityPatternFollows.parent.order ∧
    R1c11363b5a674ff2.value.group = R5d5b1c8c60810e85.value.exactMagneticGroup ∧
    R5d5b1c8c60810e85.value.dominantTransitions.length ≤ R1c11363b5a674ff2.value.inPlaneAllowed.length ∧
    R5d5b1c8c60810e85.value.dominantTransitions.length = R950f3b5399ad3cea.value.lines.length := by
  refine ⟨rfl, rfl, ?_⟩
  decide +kernel

/-- Claim 5: we demonstrate that a higher-symmetry-like optical spectrum does not uniquely identify the exact symmetry of a QD

    Shown by the paper's calculated spectra: the truncated dot's spectrum is
    C2v-like while its exact symmetry is the lower Cs, and the ideal dot's
    spectrum is D3h-like while its exact symmetry is the lower C3v. -/
theorem arXiv_2611_09704_claim_5 :
    DominantResponseLike Ra777830e83c474fe.value QDPointGroup.C2v ∧
    Ra777830e83c474fe.value.exactSymmetry = QDPointGroup.Cs ∧
    Ra777830e83c474fe.value.exactSymmetry ≠ Ra777830e83c474fe.value.dominantCoincideWith ∧
    Ra777830e83c474fe.value.exactSymmetry.order < Ra777830e83c474fe.value.dominantCoincideWith.order ∧
    DominantResponseLike R9e26c42fa3e97b52.value QDPointGroup.D3h ∧
    R9e26c42fa3e97b52.value.exactSymmetry = QDPointGroup.C3v ∧
    R9e26c42fa3e97b52.value.exactSymmetry ≠ R9e26c42fa3e97b52.value.dominantCoincideWith ∧
    R9e26c42fa3e97b52.value.exactSymmetry.order < R9e26c42fa3e97b52.value.dominantCoincideWith.order := by
  decide +kernel

end Organum

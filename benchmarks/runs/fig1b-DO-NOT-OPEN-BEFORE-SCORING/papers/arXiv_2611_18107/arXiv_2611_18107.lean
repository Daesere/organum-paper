import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_18107_intake : Intake :=
  { source := "sha256:d2900c9ecbb9f1ec26c8295e67808e953f3bca21beaaf5b4347f5d2ec44c055e", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+861f65b065c3", submitter := "organum-reader" }

/-- A single numerical quantity as a paper states it. It holds what the quantity is about,
    its value and unit, and whether the paper qualifies it as approximate ("approximately",
    "roughly", "~"). It also holds how the quantity was obtained, the conditions it holds
    for, and where it comes from. The library has no closer word. -/
structure StatedQuantity where
  /-- what the quantity is, including which reading of the text it records -/
  about       : String
  /-- the value as stated -/
  value       : Rat
  /-- the unit as stated -/
  unit        : String
  /-- whether the paper qualifies the value as approximate -/
  approximate : Bool
  /-- how the value was obtained -/
  obtained    : String
  /-- the conditions the value holds for -/
  conditions  : String
  /-- where the value comes from (this paper, a cited work, or unattributed) -/
  source      : String

/-- A closed interval as a paper states it, with its lower and upper ends, unit and
    context. It differs from `StatedQuantity` because it holds two ends rather than one
    value. -/
structure StatedInterval where
  /-- what the interval bounds -/
  about      : String
  /-- the lower end as stated -/
  lower      : Rat
  /-- the upper end as stated -/
  upper      : Rat
  /-- the unit of both ends -/
  unit       : String
  /-- how the interval was chosen or obtained -/
  obtained   : String
  /-- where it comes from -/
  source     : String

/-- A design of randomly generated stellar surface configurations. It gives the range of
    the number of active regions placed on a surface, and how many random surfaces are
    built for each count. It also says what one active region consists of and what is
    drawn at random. It differs from `StatedQuantity` because it describes a sampling
    design, not one measured value. -/
structure RandomActiveRegionDesign where
  /-- what one active region (feature) consists of -/
  feature           : String
  /-- the smallest number of features per surface -/
  minFeatures       : Nat
  /-- the largest number of features per surface -/
  maxFeatures       : Nat
  /-- the number of random surfaces built for each number of features -/
  surfacesPerCount  : Nat
  /-- what is drawn at random for each surface -/
  randomised        : String
  /-- where the design comes from -/
  source            : String

/-- The Ariel Tier 3 sensitivity threshold, reading A (as stated in the abstract). -/
def R3f9292a0b6f29bcc : Record StatedQuantity :=
  { value :=
      { about := "Ariel Tier 3 sensitivity threshold, reading A: the value stated in the abstract (the conclusions state a different value for the same threshold)"
        value := (20 : Rat)
        unit := "ppm"
        approximate := true
        obtained := "stated by the paper as a property of the Ariel mission; no derivation given"
        conditions := "Ariel Tier 3 spectral resolution"
        source := "stated in this paper without attribution to a cited work" }
    intake := arXiv_2611_18107_intake }

/-- The Ariel Tier 3 sensitivity threshold, reading B (as stated in the conclusions). -/
def Raad8d88d36578591 : Record StatedQuantity :=
  { value :=
      { about := "Ariel Tier 3 sensitivity threshold, reading B: the value stated in the conclusions (the abstract states a different value for the same threshold)"
        value := (200 : Rat)
        unit := "ppm"
        approximate := true
        obtained := "stated by the paper as a property of the Ariel mission; no derivation given"
        conditions := "Ariel Tier 3 spectral resolution"
        source := "stated in this paper without attribution to a cited work" }
    intake := arXiv_2611_18107_intake }

/-- The wavelength range over which the contamination spectra are computed. -/
def Ra091905b5909650f : Record StatedInterval :=
  { value :=
      { about := "wavelength range of the computed facular and spot contamination spectra, the full Ariel wavelength range"
        lower := (0.5 : Rat)
        upper := (7.8 : Rat)
        unit := "micrometre"
        obtained := "chosen to match the full Ariel wavelength range"
        source := "this paper" }
    intake := arXiv_2611_18107_intake }

/-- The number of forward-modelled spectra generated with StarSim for each spectral type. -/
def Re0eea7cc8e86efe8 : Record StatedQuantity :=
  { value :=
      { about := "number of heterogeneous stellar spectra generated with StarSim for each spectral type considered"
        value := (200 : Rat)
        unit := "spectra per spectral type"
        approximate := true
        obtained := "surface-resolved forward model StarSim with randomly generated active region configurations"
        conditions := "each spectral type considered in the paper"
        source := "this paper" }
    intake := arXiv_2611_18107_intake }

/-- The design of the random active-region configurations (the activity levels considered). -/
def R8bf9413b3c874d6a : Record RandomActiveRegionDesign :=
  { value :=
      { feature := "one magnetic feature consists of a spot and faculae pair"
        minFeatures := 1
        maxFeatures := 10
        surfacesPerCount := 20
        randomised := "size distributions, longitudes, and latitudes of the features"
        source := "this paper" }
    intake := arXiv_2611_18107_intake }

/-- The surface magnetic field strength of the magnetized atmospheres used for faculae. -/
def Rbcfaee24681c154b : Record StatedQuantity :=
  { value :=
      { about := "surface magnetic field strength of the magnetized atmosphere spectra used for the faculae component"
        value := (200 : Rat)
        unit := "G"
        approximate := false
        obtained := "choice of spectra from a cited grid of magnetized stellar atmospheres"
        conditions := "faculae component of all spectral types"
        source := "cited work (Kostogryz et al.)" }
    intake := arXiv_2611_18107_intake }

end Organum

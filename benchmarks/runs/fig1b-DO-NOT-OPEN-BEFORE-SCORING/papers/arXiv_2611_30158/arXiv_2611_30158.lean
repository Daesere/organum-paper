import Organum.Core
import Organum.arXiv_2611_10271

namespace Organum

/-- how this file came in. -/
def arXiv_2611_30158_intake : Intake :=
  { source := "sha256:702111a64e347b487e437a04ba7f1a10df64e5b4479e48962dfc94629638185b", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+a7d02bc1f7f9", submitter := "organum-reader" }

/-- A number printed in scientific notation with a negative power of ten,
    coefficient × 10^(−n), with its unit in words and whether the text marks it
    as approximate. Differs from `StatedQuantity`, which holds one plain `Rat`,
    by keeping the coefficient and the power of ten as printed (e.g. "3×10^{-4}"),
    so that the printed form can be checked against the text. -/
structure NegPowerTenQuantity where
  /-- the coefficient as printed -/
  coefficient : Rat
  /-- n in the factor 10^(−n), as printed -/
  negPowerOfTen : Nat
  /-- the unit as printed, in words -/
  unit : String
  /-- true when the text marks the number as approximate -/
  approximate : Bool

/-- ten to a natural power, as a rational number. -/
def negPowerTenDivisor : Nat → Rat
  | 0 => 1
  | n + 1 => 10 * negPowerTenDivisor n

/-- the rational value coefficient × 10^(−n) of a `NegPowerTenQuantity`. -/
def NegPowerTenQuantity.toRat (q : NegPowerTenQuantity) : Rat :=
  q.coefficient / negPowerTenDivisor q.negPowerOfTen

/-- A mass the text assigns to a named reference body, expressed in another
    mass unit (e.g. a Jupiter mass in solar masses). -/
structure ReferenceBodyMass where
  /-- the body and how the text names its mass -/
  body : String
  /-- the mass as stated -/
  mass : NegPowerTenQuantity
  /-- where the equivalence comes from -/
  provenance : String

/-- The radius of the water snow line (where the disk midplane temperature
    equals a stated sublimation temperature) in a disk model, with the
    internal heating the model includes. -/
structure SnowLineLocation where
  /-- the sublimation temperature defining the snow line -/
  sublimationTemperature : StatedQuantity
  /-- the snow-line radius as stated -/
  snowLineRadius : StatedQuantity
  /-- which internal heating the model includes -/
  internalHeating : String
  /-- the conditions of the model -/
  conditions : String
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- The planet mass at which a disk model's water snow line reaches a stated
    radius, for a planet at a stated orbit and a disk of stated opacity.
    Differs from `SnowLineLocation` by tying the snow-line radius to the mass
    and orbit of a heating planet. -/
structure SnowLineAtPlanetMass where
  /-- the planet mass as stated -/
  planetMass : NegPowerTenQuantity
  /-- the planet's orbital radius -/
  planetOrbit : StatedQuantity
  /-- the disk opacity assumed -/
  opacity : StatedQuantity
  /-- the sublimation temperature defining the snow line -/
  sublimationTemperature : StatedQuantity
  /-- the snow-line radius reached -/
  snowLineRadius : StatedQuantity
  /-- the conditions of the model -/
  conditions : String
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- The direction in which a radius moves. -/
inductive SnowLineShiftDirection where
  /-- to larger orbital radius -/
  | outward
  /-- to smaller orbital radius -/
  | inward
  deriving DecidableEq, Repr

/-- A reported trend of the snow-line radius of a disk model as one model
    input is increased, with any exceptions the text gives. -/
structure SnowLineTrend where
  /-- the input that is increased -/
  varied : String
  /-- how the snow line moves as the input increases -/
  directionAsVariedIncreases : SnowLineShiftDirection
  /-- the disk opacity assumed -/
  opacity : StatedQuantity
  /-- exceptions to the trend that the text reports -/
  exceptions : String
  /-- how the trend was obtained -/
  method : String
  /-- where the trend comes from -/
  provenance : String

/-- A modelled disk midplane temperature at one radius with heating by
    planet-induced spiral shocks, and its ratio to the same disk without shock
    heating. -/
structure ShockHeatedTemperature where
  /-- the radius the temperature refers to -/
  radius : StatedQuantity
  /-- the planet that drives the shocks, as described -/
  planet : String
  /-- the planet's orbital radius -/
  planetOrbit : StatedQuantity
  /-- the disk opacity assumed -/
  opacity : StatedQuantity
  /-- the midplane temperature with shock heating -/
  temperature : StatedQuantity
  /-- its ratio to the temperature of the comparison disk -/
  ratioToNoShock : StatedQuantity
  /-- the comparison disk -/
  comparison : String
  /-- the conditions of the model -/
  conditions : String
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- A modelled increase of the disk midplane temperature at one radius due to
    heating by planet-induced spiral shocks, relative to a stated comparison
    disk. Differs from `ShockHeatedTemperature` by recording the difference,
    not the temperature and the ratio. -/
structure ShockHeatingTemperatureIncrease where
  /-- the radius the increase refers to -/
  radius : StatedQuantity
  /-- the planet that drives the shocks, as described -/
  planet : String
  /-- the planet's orbital radius -/
  planetOrbit : StatedQuantity
  /-- the disk opacity assumed -/
  opacity : StatedQuantity
  /-- the temperature increase as stated -/
  increase : StatedQuantity
  /-- what the increase is relative to -/
  comparison : String
  /-- the conditions of the model -/
  conditions : String
  /-- how the value was obtained -/
  method : String
  /-- where the value comes from -/
  provenance : String

/-- Snow line of the optically thick disk model without shock heating. -/
def R37293b42f436702f : Record SnowLineLocation :=
  { value :=
      { sublimationTemperature := { value := (170 : Rat), unit := "K", approximate := false }
        snowLineRadius := { value := (0.6 : Rat), unit := "au", approximate := false }
        internalHeating := "none: shock heating rate Q_sh = 0, disk heated only by stellar irradiation"
        conditions := "optically thick disk model of the paper: solar-mass, solar-luminosity star, fixed minimum-mass-solar-nebula surface density profile, fixed starlight grazing angle, wind-driven accretion with negligible interior accretion heating"
        method := "midplane temperature from the balance of irradiation heating and radiative cooling; snow line taken where the midplane temperature equals the water sublimation temperature"
        provenance := "this paper, model calculation" },
    intake := arXiv_2611_30158_intake }

/-- Planet mass at which the snow line reaches 1 au for a disk with opacity
    1 cm^2 g^-1 and a planet at 5 au. -/
def R9b4549ca21c7f75e : Record SnowLineAtPlanetMass :=
  { value :=
      { planetMass := { coefficient := (3 : Rat), negPowerOfTen := 4, unit := "solar masses", approximate := true }
        planetOrbit := { value := (5 : Rat), unit := "au", approximate := false }
        opacity := { value := (1 : Rat), unit := "cm^2 g^-1", approximate := false }
        sublimationTemperature := { value := (170 : Rat), unit := "K", approximate := false }
        snowLineRadius := { value := (1 : Rat), unit := "au", approximate := false }
        conditions := "constant opacity; fixed surface density profile inversely proportional to radius, with 1.7×10^3 g cm^-2 at 1 au; solar-mass, solar-luminosity star; wind-driven accretion disk with negligible interior accretion heating"
        method := "midplane temperature from the thermal balance of irradiation heating, shock heating with the paper's empirical total entropy jump formula, and radiative cooling, solved iteratively; snow line read from the paper's map of midplane temperature over orbital radius and planet mass"
        provenance := "this paper, model calculation" },
    intake := arXiv_2611_30158_intake }

/-- The paper's equivalence of one Jupiter mass to about 10^-3 solar masses. -/
def Rb4d3a3a631be8d64 : Record ReferenceBodyMass :=
  { value :=
      { body := "Jupiter: the paper writes a planet mass of 10^-3 solar masses as approximately one Jupiter mass"
        mass := { coefficient := (1 : Rat), negPowerOfTen := 3, unit := "solar masses", approximate := true }
        provenance := "this paper, stated as an equivalence for the planet mass used in its temperature model" },
    intake := arXiv_2611_30158_intake }

/-- The trend of the snow line with planet mass for opacity 1 cm^2 g^-1. -/
def Rbf59afd8b68b819a : Record SnowLineTrend :=
  { value :=
      { varied := "planet mass, for the planet at the paper's fixed orbit"
        directionAsVariedIncreases := SnowLineShiftDirection.outward
        opacity := { value := (1 : Rat), unit := "cm^2 g^-1", approximate := false }
        exceptions := "the paper reports that for certain narrow ranges of planet mass the disk has multiple snow lines, from the non-monotonic temperature distribution caused by multiple spiral shocks"
        method := "model midplane temperature over orbital radius and planet mass, with shock heating from the paper's empirical total entropy jump formula"
        provenance := "this paper, model calculation" },
    intake := arXiv_2611_30158_intake }

/-- Midplane temperature at 1 au with shock heating by a Jupiter-mass planet
    at 5 au, opacity 1 cm^2 g^-1. -/
def R1d147235b8ac2559 : Record ShockHeatedTemperature :=
  { value :=
      { radius := { value := (1 : Rat), unit := "au", approximate := false }
        planet := "planet of mass M_p = 10^-3 solar masses (approximately one Jupiter mass)"
        planetOrbit := { value := (5 : Rat), unit := "au", approximate := false }
        opacity := { value := (1 : Rat), unit := "cm^2 g^-1", approximate := false }
        temperature := { value := (300 : Rat), unit := "K", approximate := true }
        ratioToNoShock := { value := (2 : Rat), unit := "dimensionless (the text says a factor of two)", approximate := true }
        comparison := "the same disk model without shock heating"
        conditions := "fixed surface density profile; constant opacity; solar-mass, solar-luminosity star; wind-driven accretion disk with negligible interior accretion heating"
        method := "midplane temperature from the thermal balance of irradiation heating, shock heating with the paper's empirical total entropy jump formula, and radiative cooling, solved iteratively"
        provenance := "this paper, model calculation" },
    intake := arXiv_2611_30158_intake }

/-- Temperature increase at 1 au from shock heating by a Jupiter-mass planet
    at 5 au, opacity 1 cm^2 g^-1. -/
def R0615839a2e962903 : Record ShockHeatingTemperatureIncrease :=
  { value :=
      { radius := { value := (1 : Rat), unit := "au", approximate := false }
        planet := "Jupiter-mass planet"
        planetOrbit := { value := (5 : Rat), unit := "au", approximate := false }
        opacity := { value := (1 : Rat), unit := "cm^2 g^-1", approximate := false }
        increase := { value := (150 : Rat), unit := "K", approximate := true }
        comparison := "the irradiation-dominated case"
        conditions := "surface density at 1 au of 1.7×10^3 g cm^-2; fixed surface density profile; constant opacity"
        method := "midplane temperature from the thermal balance of irradiation heating, shock heating with the paper's empirical total entropy jump formula, and radiative cooling"
        provenance := "this paper, model calculation" },
    intake := arXiv_2611_30158_intake }

/-- Temperature increase at 1 au from shock heating by a Jupiter-mass planet
    at 5 au, opacity 0.1 cm^2 g^-1. -/
def Rbf62957cc58512f0 : Record ShockHeatingTemperatureIncrease :=
  { value :=
      { radius := { value := (1 : Rat), unit := "au", approximate := false }
        planet := "Jupiter-mass planet"
        planetOrbit := { value := (5 : Rat), unit := "au", approximate := false }
        opacity := { value := (0.1 : Rat), unit := "cm^2 g^-1", approximate := false }
        increase := { value := (20 : Rat), unit := "K", approximate := false }
        comparison := "the disk without shock heating; the text says the temperature at 1 au increases by this amount"
        conditions := "fixed surface density profile; constant opacity; disk heating dominated by stellar irradiation"
        method := "midplane temperature from the thermal balance of irradiation heating, shock heating with the paper's empirical total entropy jump formula, and radiative cooling"
        provenance := "this paper, model calculation" },
    intake := arXiv_2611_30158_intake }

/-- Claim 1: We find that shock heating can substantially increase the disk temperature in inner regions far from the planet when the planetary mass and disk optical depth are sufficiently high.
    Stated over the records: for a Jupiter-mass planet at 5 au and opacity
    1 cm^2 g^-1, the midplane temperature at 1 au (interior to the planet's
    orbit) is raised by shock heating (an increase of about 150 K, and a
    temperature about a factor of two above the disk without shock heating),
    and at the lower opacity 0.1 cm^2 g^-1 the increase at 1 au is smaller.
    not stated: substantially: the paper gives no threshold for a substantial temperature increase.
    not stated: far: the paper gives no distance from the planet that counts as far; the records only place 1 au interior to the 5 au orbit.
    not stated: sufficiently high: the paper gives no threshold planet mass or optical depth for this statement. -/
theorem arXiv_2611_30158_claim_1 :
    R0615839a2e962903.value.radius.value < R0615839a2e962903.value.planetOrbit.value ∧
    R0615839a2e962903.value.opacity.value = (1 : Rat) ∧
    (0 : Rat) < R0615839a2e962903.value.increase.value ∧
    R1d147235b8ac2559.value.radius.value < R1d147235b8ac2559.value.planetOrbit.value ∧
    (1 : Rat) < R1d147235b8ac2559.value.ratioToNoShock.value ∧
    Rbf62957cc58512f0.value.opacity.value < R0615839a2e962903.value.opacity.value ∧
    Rbf62957cc58512f0.value.increase.value < R0615839a2e962903.value.increase.value := by
  decide +kernel

/-- Claim 2: For example, assuming a fixed surface density profile and an opacity of $κ= 1~\rm cm^2\,g^{-1}$, a planet with one-third of Jupiter's current mass at 5 au can shift the snow line outward beyond 1 au.
    Stated over the records: for opacity 1 and a planet at 5 au, the snow line
    reaches 1 au at a planet mass of about 3×10^-4 solar masses, which is below
    one-third of the paper's Jupiter mass of about 10^-3 solar masses; 1 au is
    outward of the 0.6 au snow line without shock heating; and the snow line
    moves outward as the planet mass increases at this opacity. -/
theorem arXiv_2611_30158_claim_2 :
    R9b4549ca21c7f75e.value.planetOrbit.value = (5 : Rat) ∧
    R9b4549ca21c7f75e.value.opacity.value = (1 : Rat) ∧
    R9b4549ca21c7f75e.value.planetMass.toRat < (1 / 3 : Rat) * Rb4d3a3a631be8d64.value.mass.toRat ∧
    R9b4549ca21c7f75e.value.snowLineRadius.value = (1 : Rat) ∧
    R37293b42f436702f.value.snowLineRadius.value < R9b4549ca21c7f75e.value.snowLineRadius.value ∧
    Rbf59afd8b68b819a.value.directionAsVariedIncreases = SnowLineShiftDirection.outward ∧
    Rbf59afd8b68b819a.value.opacity.value = (1 : Rat) := by
  decide +kernel

end Organum

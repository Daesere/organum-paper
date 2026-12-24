import Organum.Core
import Organum.arXiv_2612_15932

namespace Organum

/-- how this file came in. -/
def arXiv_2611_17849_intake : Intake :=
  { source := "sha256:30a09999158d73a58c377c2d03c476a44294929951aaef84c239ba3b0337b687", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+fd508ae78ae9", submitter := "organum-reader" }

/-- The centre-of-mass energy of a lepton–nucleus collision configuration, given both
for the whole nucleus and per nucleon. It differs from a beam energy in that it
characterises the collision, not one beam. -/
structure CollisionEnergy where
  /-- the colliding beams. -/
  collision       : String
  /-- the collider options the value is listed for. -/
  options         : String
  /-- the centre-of-mass energy of the lepton–nucleus collision as stated. -/
  sqrtS           : Rat
  /-- the lepton–nucleon centre-of-mass energy as stated. -/
  sqrtSPerNucleon : Rat
  /-- the unit of both energies. -/
  unit            : String
  /-- how the values were obtained. -/
  howObtained     : String
  /-- where the values come from. -/
  source          : String

/-- A quantity written as a mantissa times a positive power of ten, with its unit
(e.g. "2.67 in units of ten to the thirtieth per square centimetre per second").
It differs from `ScaledCount` in that the scale is an arbitrary power of ten and the
quantity carries a physical unit. -/
structure SciQuantity where
  /-- the number as written. -/
  mantissa : Rat
  /-- the power of ten it multiplies. -/
  exponent : Nat
  /-- the physical unit. -/
  unit     : String

/-- What a stated collider luminosity is normalised to. -/
inductive LuminosityBasis where
  /-- luminosity of lepton–nucleus collisions, per nucleus. -/
  | perNucleus
  /-- luminosity per nucleon, the nucleus luminosity times the mass number. -/
  | perNucleon
  deriving DecidableEq, Repr

/-- A collider luminosity as stated for one collider configuration. It differs from
a throughput or rate of events in that it is the beam-crossing figure of merit, not
a count of produced events. -/
structure CollisionLuminosity where
  /-- the colliding beams. -/
  collision   : String
  /-- the collider option (here the booster) it holds for. -/
  option      : String
  /-- what the value is normalised to. -/
  basis       : LuminosityBasis
  /-- the value as stated. -/
  value       : SciQuantity
  /-- how it was obtained. -/
  howObtained : String
  /-- conditions it holds for. -/
  conditions  : String
  /-- where it comes from. -/
  source      : String

/-- A stated possible multiplicative increase of a quantity, given as a range
low–high, from a named means. It differs from a measured ratio in that it is a
projection the paper states could be achieved, not a computed or measured value. -/
structure ProjectedGainRange where
  /-- what quantity would be increased. -/
  quantity : String
  /-- by what means. -/
  means    : String
  /-- the lower end of the factor. -/
  low      : Rat
  /-- the upper end of the factor. -/
  high     : Rat
  /-- how the factor was obtained, if the paper says. -/
  basis    : Option String
  /-- where the statement comes from. -/
  source   : String

private def energyHow : String :=
  "listed in the table of main parameters of the antimuon–nucleus colliders; the per nucleon value is defined there as twice the square root of the antimuon beam energy times the nucleus beam energy per nucleon"

/-- Centre-of-mass energies of antimuon–lead collisions. -/
def R10cba66f6c6b0763 : Record CollisionEnergy :=
  { value :=
      { collision := "antimuon–lead (μ-Pb)",
        options := "listed with the same value for the μTRISTAN-based and the LHeC-based booster options",
        sqrtS := (47.9 : Rat), sqrtSPerNucleon := (3.32 : Rat), unit := "TeV",
        howObtained := energyHow, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Centre-of-mass energies of antimuon–xenon collisions. -/
def Rbf09d5f70f934e64 : Record CollisionEnergy :=
  { value :=
      { collision := "antimuon–xenon (μ-Xe)",
        options := "listed with the same value for the μTRISTAN-based and the LHeC-based booster options",
        sqrtS := (37.5 : Rat), sqrtSPerNucleon := (3.30 : Rat), unit := "TeV",
        howObtained := energyHow, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Centre-of-mass energies of antimuon–oxygen collisions. -/
def Rcbbf7c9804223410 : Record CollisionEnergy :=
  { value :=
      { collision := "antimuon–oxygen (μ-O)",
        options := "listed with the same value for the μTRISTAN-based and the LHeC-based booster options",
        sqrtS := (13.1 : Rat), sqrtSPerNucleon := (3.27 : Rat), unit := "TeV",
        howObtained := energyHow, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Centre-of-mass energies of antimuon–neon collisions. -/
def R252b26f0689eaf89 : Record CollisionEnergy :=
  { value :=
      { collision := "antimuon–neon (μ-Ne)",
        options := "listed with the same value for the μTRISTAN-based and the LHeC-based booster options",
        sqrtS := (14.6 : Rat), sqrtSPerNucleon := (3.27 : Rat), unit := "TeV",
        howObtained := energyHow, source := "this paper" },
    intake := arXiv_2611_17849_intake }

private def lumiHow : String :=
  "simulated with the AloHEP software from the antimuon and nucleus beam parameters, with matched beam sizes at the interaction point"

private def lumiConditions : String :=
  "averaged over the muon decay between successive injections; lead beam parameters adopted from the LHeC CDR"

private def lumiUnit : String := "per square centimetre per second"

/-- Luminosity of antimuon–lead collisions with the μTRISTAN-based booster. -/
def Raccb8e78410e7092 : Record CollisionLuminosity :=
  { value :=
      { collision := "antimuon–lead (μ-Pb)", option := "μTRISTAN-based booster",
        basis := .perNucleus,
        value := { mantissa := (2.67 : Rat), exponent := 30, unit := lumiUnit },
        howObtained := lumiHow, conditions := lumiConditions, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Luminosity of antimuon–lead collisions with the LHeC ERL-based booster. -/
def Re526f212e7abd228 : Record CollisionLuminosity :=
  { value :=
      { collision := "antimuon–lead (μ-Pb)", option := "LHeC ERL-based booster",
        basis := .perNucleus,
        value := { mantissa := (2.16 : Rat), exponent := 30, unit := lumiUnit },
        howObtained := lumiHow, conditions := lumiConditions, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Luminosity per nucleon of antimuon–lead collisions with the μTRISTAN-based booster. -/
def R7dd2e36fcf0e897a : Record CollisionLuminosity :=
  { value :=
      { collision := "antimuon–lead (μ-Pb)", option := "μTRISTAN-based booster",
        basis := .perNucleon,
        value := { mantissa := (5.55 : Rat), exponent := 32, unit := lumiUnit },
        howObtained := lumiHow ++ "; per nucleon value defined as the mass number times the luminosity",
        conditions := lumiConditions, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Luminosity per nucleon of antimuon–lead collisions with the LHeC ERL-based booster. -/
def Rebbbfd898c4f58ea : Record CollisionLuminosity :=
  { value :=
      { collision := "antimuon–lead (μ-Pb)", option := "LHeC ERL-based booster",
        basis := .perNucleon,
        value := { mantissa := (4.49 : Rat), exponent := 32, unit := lumiUnit },
        howObtained := lumiHow ++ "; per nucleon value defined as the mass number times the luminosity",
        conditions := lumiConditions, source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Stated possible luminosity gain from Brinkmann–Dohlus dynamic focusing. -/
def Rd58216133ade430b : Record ProjectedGainRange :=
  { value :=
      { quantity := "luminosity of the antimuon–nucleus collider",
        means := "Brinkmann–Dohlus dynamic focusing at the interaction region, made possible by the very short ultra-cold antimuon bunches (scheme cited to Brinkmann and Dohlus)",
        low := (2 : Rat), high := (3 : Rat),
        basis := none,
        source := "this paper" },
    intake := arXiv_2611_17849_intake }

/-- Claim 1: Collisions with Pb, Xe, O and Ne beams provide centre-of-mass energies from 13.1 to 47.9 TeV, i.e. about 3.3 TeV per nucleon.

The lowest of the four centre-of-mass energies (oxygen) is 13.1 TeV and the highest
(lead) is 47.9 TeV, every species lying between them; "about 3.3" is read at the
stated precision: each per-nucleon energy rounds to 3.3 TeV at one decimal place. -/
theorem arXiv_2611_17849_claim_1 :
    Rcbbf7c9804223410.value.sqrtS = (13.1 : Rat) ∧
    R10cba66f6c6b0763.value.sqrtS = (47.9 : Rat) ∧
    Rcbbf7c9804223410.value.sqrtS ≤ Rbf09d5f70f934e64.value.sqrtS ∧
    Rbf09d5f70f934e64.value.sqrtS ≤ R10cba66f6c6b0763.value.sqrtS ∧
    Rcbbf7c9804223410.value.sqrtS ≤ R252b26f0689eaf89.value.sqrtS ∧
    R252b26f0689eaf89.value.sqrtS ≤ R10cba66f6c6b0763.value.sqrtS ∧
    WithinHalfUnit R10cba66f6c6b0763.value.sqrtSPerNucleon (3.3 : Rat) (1 / 10) ∧
    WithinHalfUnit Rbf09d5f70f934e64.value.sqrtSPerNucleon (3.3 : Rat) (1 / 10) ∧
    WithinHalfUnit Rcbbf7c9804223410.value.sqrtSPerNucleon (3.3 : Rat) (1 / 10) ∧
    WithinHalfUnit R252b26f0689eaf89.value.sqrtSPerNucleon (3.3 : Rat) (1 / 10) := by
  decide +kernel

/-- Claim 2: For $μ$-Pb collisions, the luminosity reaches $2.7\times10^{30}$ ($2.2\times10^{30}$) cm$^{-2}$s$^{-1}$ with the $μ$TRISTAN-type (ERL-based) booster, i.e. $5.6\times10^{32}$ ($4.5\times10^{32}$) cm$^{-2}$s$^{-1}$ per nucleon, which a Brinkmann-Dohlus dynamic focusing scheme could increase by a factor of 2-3.

Each stated luminosity has the stated power of ten and its mantissa rounds to the
claimed one at one decimal place; the dynamic-focusing gain is the range the paper
states, two to three. -/
theorem arXiv_2611_17849_claim_2 :
    Raccb8e78410e7092.value.basis = .perNucleus ∧
    Raccb8e78410e7092.value.value.exponent = 30 ∧
    WithinHalfUnit Raccb8e78410e7092.value.value.mantissa (2.7 : Rat) (1 / 10) ∧
    Re526f212e7abd228.value.basis = .perNucleus ∧
    Re526f212e7abd228.value.value.exponent = 30 ∧
    WithinHalfUnit Re526f212e7abd228.value.value.mantissa (2.2 : Rat) (1 / 10) ∧
    R7dd2e36fcf0e897a.value.basis = .perNucleon ∧
    R7dd2e36fcf0e897a.value.value.exponent = 32 ∧
    WithinHalfUnit R7dd2e36fcf0e897a.value.value.mantissa (5.6 : Rat) (1 / 10) ∧
    Rebbbfd898c4f58ea.value.basis = .perNucleon ∧
    Rebbbfd898c4f58ea.value.value.exponent = 32 ∧
    WithinHalfUnit Rebbbfd898c4f58ea.value.value.mantissa (4.5 : Rat) (1 / 10) ∧
    Rd58216133ade430b.value.low = (2 : Rat) ∧
    Rd58216133ade430b.value.high = (3 : Rat) := by
  decide +kernel

end Organum

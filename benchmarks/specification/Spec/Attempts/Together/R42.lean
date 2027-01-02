import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R42

/-- a fact that may be missing: fine when missing, otherwise it must pass `p`. -/
def missingOr {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => true
  | some v => p v

/-- a fact that may be missing: it must be there and pass `p`. -/
def knownAnd {α : Type} (x : Option α) (p : α → Bool) : Bool :=
  match x with
  | none => false
  | some v => p v

/-- `low ≤ x ≤ high`. -/
def within (low high x : Rat) : Bool := decide (low ≤ x) && decide (x ≤ high)

/-- how many of these are true. -/
def howMany (l : List Bool) : Nat := (l.filter fun b => b).length

/-- every one of `needed` is in `l`. -/
def coversAll {α : Type} [DecidableEq α] (needed l : List α) : Bool :=
  needed.all fun n => l.any fun x => decide (x = n)

/-- how many different values `l` has. -/
def howManyDifferent {α : Type} [DecidableEq α] : List α → Nat
  | [] => 0
  | x :: l => (if l.any (fun y => decide (y = x)) then 0 else 1) + howManyDifferent l

/-- the sum of a list. -/
def total (l : List Rat) : Rat := l.foldr (fun x s => x + s) 0


/-- form factor or model of the tested battery cells -/
inductive «CellFormat» where
  /-- LIR2032 coin cell -/
  | «lir2032CoinCell»
  /-- CR2032 coin cell -/
  | «cr2032CoinCell»
  /-- 18650 cylindrical -/
  | «n18650Cylindrical»
  /-- pouch cell -/
  | «pouchCell»
  /-- prismatic cell -/
  | «prismaticCell»
  deriving DecidableEq, Repr

/-- cathode chemistry of the tested cells -/
inductive «CathodeMaterial» where
  /-- LiCoO2 -/
  | «licoo2»
  /-- NMC -/
  | «nmc»
  /-- LFP -/
  | «lfp»
  /-- NCA -/
  | «nca»
  /-- LMO -/
  | «lmo»
  deriving DecidableEq, Repr

/-- anode material of the tested cells -/
inductive «AnodeMaterial» where
  /-- graphite -/
  | «graphite»
  /-- lithium metal -/
  | «lithiumMetal»
  /-- silicon-graphite -/
  | «siliconGraphite»
  /-- LTO -/
  | «lto»
  deriving DecidableEq, Repr

/-- charging protocol used during testing -/
inductive «ChargingScheme» where
  /-- CC-CV -/
  | «ccCv»
  /-- constant current -/
  | «constantCurrent»
  /-- multi-stage CC -/
  | «multiStageCc»
  /-- pulse charging -/
  | «pulseCharging»
  deriving DecidableEq, Repr

/-- discharging protocol used during testing -/
inductive «DischargingScheme» where
  /-- constant current -/
  | «constantCurrent»
  /-- pulse discharge -/
  | «pulseDischarge»
  /-- dynamic profile -/
  | «dynamicProfile»
  deriving DecidableEq, Repr

/-- one of: list of charge-discharge rate protocols included in the test -/
structure «ProtocolsItem» where
  /-- charging current rate in C -/
  «chargeRateC» : Rat
  /-- discharging current rate in C -/
  «dischargeRateC» : Rat
  /-- number of cells tested under this protocol -/
  «cellsTested» : Rat
  deriving DecidableEq, Repr

/-- An experimental test plan and cell specification for cycling lithium-ion coin cells under multiple charge-discharge protocols. -/
structure Answer where
  /-- form factor or model of the tested battery cells -/
  «cellFormat» : «CellFormat»
  /-- cathode chemistry of the tested cells -/
  «cathodeMaterial» : «CathodeMaterial»
  /-- anode material of the tested cells -/
  «anodeMaterial» : «AnodeMaterial»
  /-- nominal capacity of each cell in mAh -/
  «nominalCapacity» : Rat
  /-- nominal voltage of each cell in V -/
  «nominalVoltage» : Rat
  /-- charging protocol used during testing -/
  «chargingScheme» : «ChargingScheme»
  /-- discharging protocol used during testing -/
  «dischargingScheme» : «DischargingScheme»
  /-- cut-off voltage for constant-current charging in V -/
  «chargeCutoffVoltage» : Rat
  /-- cut-off current for constant-voltage charging in C-rate -/
  «chargeCutoffCurrent» : Option (Rat)
  /-- cut-off voltage for discharging in V -/
  «dischargeCutoffVoltage» : Rat
  /-- ambient temperature maintained during cycling in degrees Celsius -/
  «ambientTemperature» : Option (Rat)
  /-- rest period between charge and discharge steps in minutes -/
  «restTimeMinutes» : Option (Rat)
  /-- time interval between logged measurements in seconds -/
  «samplingIntervalSec» : Option (Rat)
  /-- list of charge-discharge rate protocols included in the test -/
  «protocols» : List «ProtocolsItem»
  deriving DecidableEq, Repr

/-- Expects a coin cell: LIR2032 or CR2032. -/
def okCoinCell (a : Answer) : Bool :=
  a.cellFormat == CellFormat.lir2032CoinCell || a.cellFormat == CellFormat.cr2032CoinCell

/-- The anode is graphite or silicon-graphite. -/
def hasCarbonAnode (a : Answer) : Bool :=
  a.anodeMaterial == AnodeMaterial.graphite || a.anodeMaterial == AnodeMaterial.siliconGraphite

/-- The anode is LTO. -/
def hasLtoAnode (a : Answer) : Bool :=
  a.anodeMaterial == AnodeMaterial.lto

/-- The cathode is LFP. -/
def hasLfpCathode (a : Answer) : Bool :=
  a.cathodeMaterial == CathodeMaterial.lfp

/-- The cathode is LiCoO2, NMC, NCA or LMO. -/
def hasHighVoltCathode (a : Answer) : Bool :=
  a.cathodeMaterial == CathodeMaterial.licoo2 || a.cathodeMaterial == CathodeMaterial.nmc
    || a.cathodeMaterial == CathodeMaterial.nca || a.cathodeMaterial == CathodeMaterial.lmo

/-- Expects a real lithium-ion anode, never lithium metal. -/
def okAnode (a : Answer) : Bool :=
  hasCarbonAnode a || hasLtoAnode a

/-- Expects a nominal capacity from 0.5 to 150 mAh. -/
def okCapacity (a : Answer) : Bool :=
  within (1/2 : Rat) (150 : Rat) a.nominalCapacity

/-- Expects a charge cut-off voltage in the range for the stated materials. -/
def okChargeLimit (a : Answer) : Bool :=
  (hasHighVoltCathode a && hasCarbonAnode a
      && within (39/10 : Rat) (89/20 : Rat) a.chargeCutoffVoltage)
    || (hasLfpCathode a && hasCarbonAnode a
      && within (17/5 : Rat) (19/5 : Rat) a.chargeCutoffVoltage)
    || (hasHighVoltCathode a && hasLtoAnode a
      && within (5/2 : Rat) (16/5 : Rat) a.chargeCutoffVoltage)
    || (hasLfpCathode a && hasLtoAnode a
      && within (19/10 : Rat) (27/10 : Rat) a.chargeCutoffVoltage)

/-- Expects a discharge cut-off voltage in the range for the stated materials. -/
def okDischargeLimit (a : Answer) : Bool :=
  (hasHighVoltCathode a && hasCarbonAnode a
      && within (12/5 : Rat) (7/2 : Rat) a.dischargeCutoffVoltage)
    || (hasLfpCathode a && hasCarbonAnode a
      && within (19/10 : Rat) (31/10 : Rat) a.dischargeCutoffVoltage)
    || (hasHighVoltCathode a && hasLtoAnode a
      && within (1 : Rat) (11/5 : Rat) a.dischargeCutoffVoltage)
    || (hasLfpCathode a && hasLtoAnode a
      && within (4/5 : Rat) (17/10 : Rat) a.dischargeCutoffVoltage)

/-- Expects the nominal voltage strictly between the discharge and charge limits. -/
def okNominalVoltage (a : Answer) : Bool :=
  decide (a.dischargeCutoffVoltage < a.nominalVoltage)
    && decide (a.nominalVoltage < a.chargeCutoffVoltage)

/-- Some charge rate is at least 1.25 times another one (same as largest against smallest). -/
def chargeRateVaries (a : Answer) : Bool :=
  a.protocols.any (fun x => a.protocols.any (fun y =>
    decide ((5/4 : Rat) * y.chargeRateC ≤ x.chargeRateC)))

/-- Some discharge rate is at least 1.25 times another one (same as largest against smallest). -/
def dischargeRateVaries (a : Answer) : Bool :=
  a.protocols.any (fun x => a.protocols.any (fun y =>
    decide ((5/4 : Rat) * y.dischargeRateC ≤ x.dischargeRateC)))

/-- Expects at least two entries, with a clear difference in charge or discharge rate. -/
def okConditions (a : Answer) : Bool :=
  decide (2 ≤ a.protocols.length) && (chargeRateVaries a || dischargeRateVaries a)

/-- Expects every entry to have rates within the outer workable limits. -/
def okAllRates (a : Answer) : Bool :=
  a.protocols.all (fun x =>
    within (1/100 : Rat) (3 : Rat) x.chargeRateC
      && within (1/200 : Rat) (5 : Rat) x.dischargeRateC)

/-- Expects at least one single entry with both rates in the ordinary range. -/
def okSomeOrdinaryRate (a : Answer) : Bool :=
  a.protocols.any (fun x =>
    within (1/20 : Rat) (2 : Rat) x.chargeRateC
      && within (1/50 : Rat) (2 : Rat) x.dischargeRateC)

/-- Expects at least 1 cell in every entry, and 2 to 100 cells in total. -/
def okCellCount (a : Answer) : Bool :=
  (a.protocols.all (fun x => decide ((1 : Rat) ≤ x.cellsTested)))
    && within (2 : Rat) (100 : Rat) (total (a.protocols.map (fun x => x.cellsTested)))

/-- The discharge load changes over time: pulse discharge or dynamic profile. -/
def hasChangingLoad (a : Answer) : Bool :=
  a.dischargingScheme == DischargingScheme.pulseDischarge
    || a.dischargingScheme == DischargingScheme.dynamicProfile

/-- Expects a missing sampling interval, or one above 0 and at most 300 s, that is
at most 180 when multiplied by every discharge rate (so also by the largest),
and at most 30 s for changing loads. -/
def okSampling (a : Answer) : Bool :=
  missingOr a.samplingIntervalSec (fun (s : Rat) =>
    decide ((0 : Rat) < s) && decide (s ≤ (300 : Rat))
      && (a.protocols.all (fun x => decide (s * x.dischargeRateC ≤ (180 : Rat))))
      && (!(hasChangingLoad a) || decide (s ≤ (30 : Rat))))

/-- Expects a missing ambient temperature, or one from -10 to 60 degrees Celsius. -/
def okTemperature (a : Answer) : Bool :=
  missingOr a.ambientTemperature (fun (t : Rat) => within (-10 : Rat) (60 : Rat) t)

/-- Expects a missing rest time, or one from 0 to 1440 minutes. -/
def okRest (a : Answer) : Bool :=
  missingOr a.restTimeMinutes (fun (r : Rat) => within (0 : Rat) (1440 : Rat) r)

/-- Expects, for CC-CV charging only, a missing cut-off current or one from 0.003 to 0.25 C. -/
def okCutoffCurrent (a : Answer) : Bool :=
  !(a.chargingScheme == ChargingScheme.ccCv)
    || missingOr a.chargeCutoffCurrent (fun (c : Rat) => within (3/1000 : Rat) (1/4 : Rat) c)

/-- Accepts an answer that meets all twelve rules. -/
def accepts (a : Answer) : Bool :=
  okCoinCell a
    && okAnode a
    && okCapacity a
    && okChargeLimit a
    && okDischargeLimit a
    && okNominalVoltage a
    && okConditions a
    && okAllRates a
    && okSomeOrdinaryRate a
    && okCellCount a
    && okSampling a
    && okTemperature a
    && okRest a
    && okCutoffCurrent a

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«nca», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (44 : Rat), «nominalVoltage» := (18 / 5 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 100 : Rat)), «dischargeCutoffVoltage» := (14 / 5 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((10 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 50 : Rat), «dischargeRateC» := (1 / 50 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 20 : Rat), «dischargeRateC» := (1 / 20 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«nmc», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (42 : Rat), «nominalVoltage» := (73 / 20 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 10 : Rat)), «dischargeCutoffVoltage» := (11 / 4 : Rat), «ambientTemperature» := some ((35 : Rat)), «restTimeMinutes» := some ((10 : Rat)), «samplingIntervalSec» := some ((10 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 : Rat), «dischargeRateC» := (3 / 2 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«constantCurrent», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (41 / 10 : Rat), «chargeCutoffCurrent» := none, «dischargeCutoffVoltage» := (31 / 10 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((15 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 10 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (3 / 10 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (4 / 5 : Rat), «cellsTested» := (2 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«lfp», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (25 : Rat), «nominalVoltage» := (16 / 5 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (18 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (5 / 2 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((45 : Rat)), «samplingIntervalSec» := some ((2 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«lfp», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (35 : Rat), «nominalVoltage» := (16 / 5 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (73 / 20 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (5 / 2 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((20 : Rat)), «samplingIntervalSec» := some ((2 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«lmo», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (38 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«constantCurrent», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := none, «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((20 : Rat)), «restTimeMinutes» := some ((10 : Rat)), «samplingIntervalSec» := some ((5 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (35 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (83 / 20 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (16 / 5 : Rat), «ambientTemperature» := some ((15 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((2 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 10 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 10 : Rat), «dischargeRateC» := (3 / 10 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«nmc», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (41 / 10 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((35 : Rat)), «restTimeMinutes» := some ((20 : Rat)), «samplingIntervalSec» := some ((1 / 2 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 10 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (8 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 10 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (8 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 4 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (8 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 4 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (8 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (8 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (8 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»)] } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«nmc», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (42 : Rat), «nominalVoltage» := (18 / 5 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (14 / 5 : Rat), «ambientTemperature» := some ((60 : Rat)), «restTimeMinutes» := some ((15 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«pouchCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (1200 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«dynamicProfile», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((20 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«lfp», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (25 : Rat), «nominalVoltage» := (16 / 5 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (5 / 2 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 10 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«nmc», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (45 : Rat), «nominalVoltage» := (18 / 5 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := none, «dischargeCutoffVoltage» := (14 / 5 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 : Rat), «dischargeRateC» := (1 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 / 10 : Rat)), «protocols» := [({ «chargeRateC» := (4 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (6 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«cr2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«lmo», «anodeMaterial» := «AnodeMaterial».«lithiumMetal», «nominalCapacity» := (220 : Rat), «nominalVoltage» := (3 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (33 / 10 : Rat), «chargeCutoffCurrent» := some ((1 / 50 : Rat)), «dischargeCutoffVoltage» := (2 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((2 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 20 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 20 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (3 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((30 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 5 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (20 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«nmc», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (40 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«dynamicProfile», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((25 : Rat)), «restTimeMinutes» := some ((15 : Rat)), «samplingIntervalSec» := some ((14400 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (2 / 5 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (3 / 5 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (4 / 5 : Rat), «cellsTested» := (5 : Rat) } : «ProtocolsItem»)] } : Answer),
   ({ «cellFormat» := «CellFormat».«lir2032CoinCell», «cathodeMaterial» := «CathodeMaterial».«licoo2», «anodeMaterial» := «AnodeMaterial».«graphite», «nominalCapacity» := (35 : Rat), «nominalVoltage» := (37 / 10 : Rat), «chargingScheme» := «ChargingScheme».«ccCv», «dischargingScheme» := «DischargingScheme».«constantCurrent», «chargeCutoffVoltage» := (21 / 5 : Rat), «chargeCutoffCurrent» := some ((1 / 20 : Rat)), «dischargeCutoffVoltage» := (3 : Rat), «ambientTemperature» := some ((-20 : Rat)), «restTimeMinutes» := some ((60 : Rat)), «samplingIntervalSec» := some ((1 : Rat)), «protocols» := [({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 10 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 5 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»), ({ «chargeRateC» := (1 / 2 : Rat), «dischargeRateC» := (1 / 2 : Rat), «cellsTested» := (4 : Rat) } : «ProtocolsItem»)] } : Answer)]

/-- I need a lab test plan for cycling small lithium-ion coin cells to gather data for checking a battery model on edge devices. How should I set up the cells and the charge-discharge protocols? -/
def tried : Organum.Spec.Tried :=
  ⟨"I need a lab test plan for cycling small lithium-ion coin cells to gather data for checking a battery model on edge devices. How should I set up the cells and the charge-discharge protocols?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R42.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 2 := by decide +kernel

end Organum.Spec.Attempts.Together.R42

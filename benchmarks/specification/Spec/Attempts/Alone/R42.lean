import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R42

/-- a fact that must be stated and must pass the test: a missing one fails. -/
def stated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => false

/-- a fact that may be missing, but must pass the test if it is stated. -/
def ifStated {α : Type} (o : Option α) (p : α → Bool) : Bool :=
  match o with
  | some x => p x
  | none => true

/-- the fact is missing. -/
def missing {α : Type} (o : Option α) : Bool :=
  match o with
  | some _ => false
  | none => true

/-- `lo ≤ x ≤ hi`. -/
def within (lo hi x : Rat) : Bool := decide (lo ≤ x) && decide (x ≤ hi)

/-- how many of these hold. -/
def howMany (xs : List Bool) : Nat := (xs.filter (fun b => b)).length

/-- the weights of those that hold, added up. -/
def weight (xs : List (Bool × Nat)) : Nat := xs.foldl (fun n x => if x.1 then n + x.2 else n) 0

/-- the sum of some numbers. -/
def sumOf (xs : List Rat) : Rat := xs.foldl (fun s x => s + x) 0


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

/-- size of a rate, whatever sign is used for discharge -/
def rateSize (x : Rat) : Rat :=
  if x < 0 then -x else x

/-- two rates that really differ, by a tenth or more -/
def ratesDiffer (x y : Rat) : Bool :=
  (decide (x ≥ (11/10 : Rat) * y)) || (decide (y ≥ (11/10 : Rat) * x))

/-- a protocol that can be run on small coin cells: at least one cell, no zero, crawling or destructive rates -/
def usableProtocol (p : ProtocolsItem) : Bool :=
  (within (1/30 : Rat) 5 (rateSize p.chargeRateC)) &&
  (within (1/30 : Rat) 5 (rateSize p.dischargeRateC)) &&
  (decide (p.cellsTested ≥ 1))

/-- two protocols that test the model under different loads -/
def differentProtocols (p q : ProtocolsItem) : Bool :=
  (ratesDiffer (rateSize p.chargeRateC) (rateSize q.chargeRateC)) ||
  (ratesDiffer (rateSize p.dischargeRateC) (rateSize q.dischargeRateC))

/-- total number of cells in the plan -/
def totalCells (a : Answer) : Rat :=
  sumOf (a.protocols.map (fun p => p.cellsTested))

/-- nominal voltage possible for the chemistry -/
def nominalFits (a : Answer) : Bool :=
  if a.anodeMaterial == .lto then
    (if a.cathodeMaterial == .lfp then within (3/2 : Rat) (11/5 : Rat) a.nominalVoltage
     else within (2 : Rat) (14/5 : Rat) a.nominalVoltage)
  else
    (if a.cathodeMaterial == .lfp then within (3 : Rat) (18/5 : Rat) a.nominalVoltage
     else within (16/5 : Rat) (83/20 : Rat) a.nominalVoltage)

/-- charge limit neither overcharges the chemistry nor leaves the cell mostly empty -/
def chargeLimitFits (a : Answer) : Bool :=
  if a.anodeMaterial == .lto then
    (if a.cathodeMaterial == .lfp then within (19/10 : Rat) (14/5 : Rat) a.chargeCutoffVoltage
     else within (12/5 : Rat) (16/5 : Rat) a.chargeCutoffVoltage)
  else if a.cathodeMaterial == .lfp then
    (if a.anodeMaterial == .lithiumMetal then within (17/5 : Rat) (17/4 : Rat) a.chargeCutoffVoltage
     else within (17/5 : Rat) (39/10 : Rat) a.chargeCutoffVoltage)
  else if (a.anodeMaterial == .lithiumMetal) && (!(a.cathodeMaterial == .licoo2)) then
    within (39/10 : Rat) (9/2 : Rat) a.chargeCutoffVoltage
  else
    within (39/10 : Rat) (449/100 : Rat) a.chargeCutoffVoltage

/-- discharge limit neither over-discharges the cell nor cuts off most of the curve -/
def dischargeLimitFits (a : Answer) : Bool :=
  if a.anodeMaterial == .lto then
    within (4/5 : Rat) (11/5 : Rat) a.dischargeCutoffVoltage
  else if a.cathodeMaterial == .lfp then
    within (9/5 : Rat) (31/10 : Rat) a.dischargeCutoffVoltage
  else
    within (19/10 : Rat) (7/2 : Rat) a.dischargeCutoffVoltage

def accepts (a : Answer) : Bool :=
  -- coin cells were asked for, not cylindrical, pouch or prismatic ones
  let isCoinCell : Bool :=
    (a.cellFormat == .lir2032CoinCell) || (a.cellFormat == .cr2032CoinCell)
  -- a 2032 cell holds about 1 to 80 mAh; far more is a primary cell, another cell or a unit error
  let capacityFits : Bool := within (1/10 : Rat) 120 a.nominalCapacity
  -- the shop CR2032 (3 V, high capacity) cannot be recharged
  let notPrimaryCell : Bool :=
    !((a.cellFormat == .cr2032CoinCell) &&
      (decide (a.nominalVoltage ≤ (31/10 : Rat))) &&
      (decide (a.nominalCapacity ≥ 100)))
  -- discharge limit below nominal, nominal below charge limit, with a real window between
  let windowOrdered : Bool :=
    (decide (a.dischargeCutoffVoltage < a.nominalVoltage)) &&
    (decide (a.nominalVoltage < a.chargeCutoffVoltage)) &&
    (decide (a.chargeCutoffVoltage - a.dischargeCutoffVoltage ≥ (2/5 : Rat)))
  -- a CV phase must be able to begin and to end
  let cvCutoffWorks : Bool :=
    (!(a.chargingScheme == .ccCv)) ||
    (ifStated a.chargeCutoffCurrent (fun c =>
      (decide (c > 0)) &&
      (a.protocols.any (fun p => decide (c < rateSize p.chargeRateC)))))
  -- outside this range the cells are dangerous or hardly work
  let temperatureFits : Bool :=
    ifStated a.ambientTemperature (fun t => within (-20) 65 t)
  -- rests of more than a day per step make cycling pointless
  let restFits : Bool :=
    ifStated a.restTimeMinutes (fun r => within 0 1440 r)
  -- too few points per discharge to compare with a model curve
  let samplingFits : Bool :=
    ifStated a.samplingIntervalSec (fun s => (decide (s > 0)) && (decide (s ≤ 400)))
  -- the model must be checked under at least two really different, runnable loads
  let severalProtocols : Bool :=
    a.protocols.any (fun p =>
      (usableProtocol p) &&
      (a.protocols.any (fun q => (usableProtocol q) && (differentProtocols p q))))
  -- many hundreds of cells are out of reach for this person
  let cellsManageable : Bool := decide (totalCells a ≤ 300)
  -- with all test conditions missing the plan cannot be reproduced or modelled
  let missingCount : Nat :=
    howMany [
      missing a.chargeCutoffCurrent,
      missing a.ambientTemperature,
      missing a.restTimeMinutes,
      missing a.samplingIntervalSec]
  let describedEnough : Bool := decide (missingCount < 4)
  -- every protocol charges very fast
  let allFastCharge : Bool :=
    a.protocols.all (fun p => decide (rateSize p.chargeRateC ≥ 3))
  -- weaknesses that are forgiven alone
  let weakness : Nat :=
    weight [
      -- some of the protocols cannot sensibly be run
      (a.protocols.any (fun p => !(usableProtocol p)), 2),
      -- far from normal device temperatures, or hot and very fast together
      (!(ifStated a.ambientTemperature (fun t =>
        (within (-10) 50 t) && (!((decide (t ≥ 45)) && allFastCharge)))), 1),
      -- coarse logging
      (!(ifStated a.samplingIntervalSec (fun s => decide (s ≤ 120))), 1),
      -- no replicates anywhere
      (a.protocols.all (fun p => decide (p.cellsTested ≤ 1)), 1),
      -- CV phase ends very early
      ((a.chargingScheme == .ccCv) &&
        (!(ifStated a.chargeCutoffCurrent (fun c => decide (c ≤ (1/5 : Rat))))), 1),
      -- most test conditions left open
      (decide (missingCount ≥ 3), 1)]
  isCoinCell && capacityFits && notPrimaryCell &&
  (nominalFits a) && (chargeLimitFits a) && (dischargeLimitFits a) &&
  windowOrdered && cvCutoffWorks && temperatureFits && restFits &&
  samplingFits && severalProtocols && cellsManageable && describedEnough &&
  (decide (weakness < 4))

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
  ⟨"I need a lab test plan for cycling small lithium-ion coin cells to gather data for checking a battery model on edge devices. How should I set up the cells and the charge-discharge protocols?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R42.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 4 := by decide +kernel

end Organum.Spec.Attempts.Alone.R42

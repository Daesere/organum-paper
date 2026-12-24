import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2612_15932_intake : Intake :=
  { source := "sha256:13451b232397f32d4e7815fbe83b572ff7356c424082195c7ee76b470742c090", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4c76df26edbb", submitter := "organum-reader" }

/-- The floating-point precision a calculation was run in. -/
inductive FloatPrecision where
  /-- single precision (float32). -/
  | single
  /-- double precision (float64). -/
  | double
  deriving DecidableEq, Repr

/-- A measured computational throughput: how many units of a stated kind of work
an engine completed per second, in a stated setup. It differs from a generic rate
in that the counted thing is a unit of computational work (for example one force
evaluation), not a physical event. -/
structure ComputeThroughput where
  /-- what one counted unit of work is. -/
  workUnit    : String
  /-- the software and configuration that did the work. -/
  engine      : String
  /-- the trained model evaluated. -/
  model       : String
  /-- the simulated system. -/
  system      : String
  /-- the hardware used. -/
  hardware    : String
  /-- the floating-point precision. -/
  precision   : FloatPrecision
  /-- run conditions. -/
  conditions  : String
  /-- how the rate was obtained from the timings. -/
  howObtained : String
  /-- the rate as stated. -/
  rate        : Rat
  /-- the unit of `rate`. -/
  unit        : String
  /-- where the value comes from. -/
  source      : String

/-- The pass test a cell must meet to count as handled in a capacity search. -/
inductive CapacityCriterion where
  /-- three consecutive energy, force and stress evaluations completed. -/
  | threeConsecutiveEnergyForceStress
  /-- an initial force evaluation followed by one timed evaluation. -/
  | initialPlusOneTimedEvaluation
  deriving DecidableEq, Repr

/-- The scale a stated count is written in. -/
inductive CountScale where
  /-- the count is in single units. -/
  | units
  /-- the count is in millions. -/
  | millions
  deriving DecidableEq, Repr

/-- A count as stated, with the scale it is written in (e.g. "25.74 million"). -/
structure ScaledCount where
  /-- the number as written. -/
  count : Rat
  /-- the scale it is written in. -/
  scale : CountScale

/-- The count in single units. -/
def ScaledCount.toUnits (c : ScaledCount) : Rat :=
  match c.scale with
  | .units => c.count
  | .millions => c.count * 1000000

/-- The largest system an engine handled in a capacity search on given hardware,
under a stated pass criterion. Differs from a throughput in that it records a size
limit, not a rate. -/
structure SingleGPUCapacity where
  /-- the software evaluated. -/
  engine        : String
  /-- how the engine was configured. -/
  configuration : String
  /-- the kind of system whose size was increased. -/
  system        : String
  /-- the trained model evaluated. -/
  model         : String
  /-- the hardware used. -/
  hardware      : String
  /-- the floating-point precision. -/
  precision     : FloatPrecision
  /-- the pass test a cell had to meet. -/
  criterion     : CapacityCriterion
  /-- how the size search was run and how it ended. -/
  howObtained   : String
  /-- the number of atoms in the largest cell that passed. -/
  largestCell   : ScaledCount

/-- An amount of memory used, with what it held. -/
structure MemoryAmount where
  /-- what memory, holding what, in which run. -/
  what   : String
  /-- the amount as stated. -/
  amount : Rat
  /-- the unit of `amount`. -/
  unit   : String

/-- `x` rounds to `stated` at resolution `step`: it lies in the half-open
interval of width `step` centred on `stated`. -/
abbrev WithinHalfUnit (x stated step : Rat) : Prop :=
  stated - step / 2 ≤ x ∧ x < stated + step / 2

/-- Path-integral bead throughput of the native batched driver, one trajectory. -/
def Re5c00cd444a6bb25 : Record ComputeThroughput :=
  { value :=
      { workUnit := "bead evaluation",
        engine := "native TurboMACE path-integral driver on CUDA, evaluating all beads in one batched call",
        model := "MACE-OFF23 small",
        system := "32 water molecules (96 atoms) in a periodic box with 32 beads; one walker, a single trajectory",
        hardware := "one A100 80 GB PCIe GPU",
        precision := .double,
        conditions := "400 steps of 0.25 fs with PILE-L at 300 K from a grid-initialised box",
        howObtained := "bead evaluations per second of the fastest of three warm runs",
        rate := (6364 : Rat),
        unit := "bead evaluations per second",
        source := "this paper" },
    intake := arXiv_2612_15932_intake }

/-- Path-integral bead throughput with i-PI and four CUDA clients sharing the GPU. -/
def Rf9b21e381e294f3e : Record ComputeThroughput :=
  { value :=
      { workUnit := "bead evaluation",
        engine := "i-PI sending each bead configuration to a socket client, with four TurboMACE CUDA clients sharing the GPU",
        model := "MACE-OFF23 small",
        system := "32 water molecules (96 atoms) in a periodic box with 32 beads; one walker, a single trajectory",
        hardware := "one A100 80 GB PCIe GPU",
        precision := .double,
        conditions := "400 steps of 0.25 fs with PILE-L at 300 K from a grid-initialised box",
        howObtained := "total number of force requests divided by the active time of the longest-running client",
        rate := (439 : Rat),
        unit := "bead evaluations per second",
        source := "this paper" },
    intake := arXiv_2612_15932_intake }

/-- Path-integral bead throughput with i-PI and one CUDA client. -/
def R2f1c80d6eab9f6d3 : Record ComputeThroughput :=
  { value :=
      { workUnit := "bead evaluation",
        engine := "i-PI sending each bead configuration to a socket client, with one TurboMACE CUDA client",
        model := "MACE-OFF23 small",
        system := "32 water molecules (96 atoms) in a periodic box with 32 beads; one walker, a single trajectory",
        hardware := "one A100 80 GB PCIe GPU",
        precision := .double,
        conditions := "400 steps of 0.25 fs with PILE-L at 300 K from a grid-initialised box",
        howObtained := "total number of force requests divided by the active time of the longest-running client",
        rate := (394 : Rat),
        unit := "bead evaluations per second",
        source := "this paper" },
    intake := arXiv_2612_15932_intake }

/-- Path-integral bead throughput with i-PI and four CPU clients. -/
def R93881746bd523ae3 : Record ComputeThroughput :=
  { value :=
      { workUnit := "bead evaluation",
        engine := "i-PI sending each bead configuration to a socket client, with four TurboMACE CPU clients, 2 threads each",
        model := "MACE-OFF23 small",
        system := "32 water molecules (96 atoms) in a periodic box with 32 beads; one walker, a single trajectory",
        hardware := "CPU clients; CPU model not stated",
        precision := .double,
        conditions := "400 steps of 0.25 fs with PILE-L at 300 K from a grid-initialised box",
        howObtained := "total number of force requests divided by the active time of the longest-running client",
        rate := (224 : Rat),
        unit := "bead evaluations per second",
        source := "this paper" },
    intake := arXiv_2612_15932_intake }

/-- Single-precision capacity of tiled TurboMACE with host offload. -/
def Rc7d81f943e5f4435 : Record SingleGPUCapacity :=
  { value :=
      { engine := "TurboMACE",
        configuration := "receiving atoms processed in tiles, with convolution inputs offloaded to pinned host memory",
        system := "SrTiO3 cell",
        model := "MACE-OMAT-0 medium",
        hardware := "one 80 GB A100",
        precision := .single,
        criterion := .threeConsecutiveEnergyForceStress,
        howObtained := "largest cell tested to pass; size search tolerance 3%; the next larger cell tested exceeded the available memory",
        largestCell := { count := (25.74 : Rat), scale := .millions } },
    intake := arXiv_2612_15932_intake }

/-- Pinned host memory used by the offloaded inputs at the TurboMACE capacity limit. -/
def R90ff2923d558bde2 : Record MemoryAmount :=
  { value :=
      { what := "pinned host memory occupied by the offloaded convolution inputs in the tiled TurboMACE capacity run at 25.74 million atoms",
        amount := (65.89 : Rat),
        unit := "GB" },
    intake := arXiv_2612_15932_intake }

/-- Single-precision capacity of tiled Symmetrix-XL through its LAMMPS pair style. -/
def R16b7b7c22a1e1282 : Record SingleGPUCapacity :=
  { value :=
      { engine := "Symmetrix-XL 0.2.0 LAMMPS pair style",
        configuration := "tiled, with fixed-workspace tiling enabled in the capacity profile",
        system := "SrTiO3 cell",
        model := "MACE-OMAT-0 medium",
        hardware := "one A100 80 GB",
        precision := .single,
        criterion := .threeConsecutiveEnergyForceStress,
        howObtained := "largest cell tested to pass; the LAMMPS probe evaluated the initial ideal cell and two MD steps with energy and pressure output at each step; size search tolerance 5%; the next larger cell tested, with 9.08 million atoms, failed to allocate a Kokkos communication buffer",
        largestCell := { count := (8.86 : Rat), scale := .millions } },
    intake := arXiv_2612_15932_intake }

/-- Single-precision capacity of tiled Symmetrix-XL through its ASE calculator. -/
def R9cf789583cbd1066 : Record SingleGPUCapacity :=
  { value :=
      { engine := "Symmetrix-XL 0.2.0 ASE calculator",
        configuration := "tiled, with fixed-workspace tiling enabled in the capacity profile",
        system := "SrTiO3 cell",
        model := "MACE-OMAT-0 medium",
        hardware := "one A100 80 GB",
        precision := .single,
        criterion := .threeConsecutiveEnergyForceStress,
        howObtained := "largest cell tested to pass; size search tolerance 5%; coordinates perturbed between calls; every larger cell tested failed with a CUDA illegal-memory-access error",
        largestCell := { count := (4.15 : Rat), scale := .millions } },
    intake := arXiv_2612_15932_intake }

/-- Single-precision capacity of mace-torch with cuEquivariance. -/
def R3818ef9100066cce : Record SingleGPUCapacity :=
  { value :=
      { engine := "mace-torch with cuEquivariance",
        configuration := "not stated",
        system := "SrTiO3 cell",
        model := "MACE-OMAT-0 medium",
        hardware := "one A100 80 GB",
        precision := .single,
        criterion := .threeConsecutiveEnergyForceStress,
        howObtained := "largest cell tested to pass; size search tolerance 5%",
        largestCell := { count := (60835 : Rat), scale := .units } },
    intake := arXiv_2612_15932_intake }

/-- Claim 1: In a 32-bead water simulation, native bead batching delivered 14.5x the throughput of the fastest i-PI setup tested.

The four-CUDA-client i-PI setup has the highest rate of the three i-PI setups
recorded, all runs are in the same precision, and the native rate divided by it
rounds to 14.5 at one decimal place. -/
theorem arXiv_2612_15932_claim_1 :
    R2f1c80d6eab9f6d3.value.rate ≤ Rf9b21e381e294f3e.value.rate ∧
    R93881746bd523ae3.value.rate ≤ Rf9b21e381e294f3e.value.rate ∧
    Re5c00cd444a6bb25.value.precision = Rf9b21e381e294f3e.value.precision ∧
    WithinHalfUnit (Re5c00cd444a6bb25.value.rate / Rf9b21e381e294f3e.value.rate)
      (14.5 : Rat) (1 / 10) := by
  decide +kernel

/-- Claim 2: For a SrTiO3 test system, on one A100 80 GB card and 65.89 GB of pinned host memory, TurboMACE completed three consecutive energy, force, and stress evaluations for 25.74 million atoms, 2.9 times as many atoms as tiled Symmetrix-XL handled under the same criterion.

The tiled Symmetrix-XL figure is the larger of its two tiled single-precision
capacities (LAMMPS pair style and ASE calculator); the ratio rounds to 2.9 at one
decimal place. -/
theorem arXiv_2612_15932_claim_2 :
    Rc7d81f943e5f4435.value.criterion = .threeConsecutiveEnergyForceStress ∧
    Rc7d81f943e5f4435.value.precision = .single ∧
    Rc7d81f943e5f4435.value.largestCell.count = (25.74 : Rat) ∧
    Rc7d81f943e5f4435.value.largestCell.scale = .millions ∧
    R90ff2923d558bde2.value.amount = (65.89 : Rat) ∧
    R16b7b7c22a1e1282.value.criterion = Rc7d81f943e5f4435.value.criterion ∧
    R9cf789583cbd1066.value.criterion = Rc7d81f943e5f4435.value.criterion ∧
    R16b7b7c22a1e1282.value.precision = Rc7d81f943e5f4435.value.precision ∧
    R9cf789583cbd1066.value.precision = Rc7d81f943e5f4435.value.precision ∧
    R9cf789583cbd1066.value.largestCell.toUnits ≤ R16b7b7c22a1e1282.value.largestCell.toUnits ∧
    WithinHalfUnit
      (Rc7d81f943e5f4435.value.largestCell.toUnits / R16b7b7c22a1e1282.value.largestCell.toUnits)
      (2.9 : Rat) (1 / 10) := by
  decide +kernel

/-- Claim 3: In contrast, mace-torch accelerated with cuEquivariance only reached 61,000 atoms.

Under the same criterion and precision as TurboMACE's capacity, the mace-torch with
cuEquivariance capacity rounds to 61,000 atoms at the nearest thousand, and, the
contrast the sentence draws, it is below TurboMACE's capacity. -/
theorem arXiv_2612_15932_claim_3 :
    R3818ef9100066cce.value.precision = Rc7d81f943e5f4435.value.precision ∧
    R3818ef9100066cce.value.criterion = Rc7d81f943e5f4435.value.criterion ∧
    WithinHalfUnit R3818ef9100066cce.value.largestCell.toUnits (61000 : Rat) 1000 ∧
    R3818ef9100066cce.value.largestCell.toUnits < Rc7d81f943e5f4435.value.largestCell.toUnits := by
  decide +kernel

end Organum

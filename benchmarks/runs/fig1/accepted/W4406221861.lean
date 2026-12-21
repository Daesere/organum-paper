import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4406221861_intake : Intake :=
  { source := "sha256:2bb13b21a2faed6de33dc4462a00c16385135a8c0c9c82782698b3d603a014a5", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+08d351e09490", submitter := "organum-reader" }

/-- A CPU speculation mechanism that a speculative semantics of an assembly-like language
    can model: what the CPU speculates over. Each constructor names the mechanism, not the
    attack class that exploits it (see `SpectreAttackClass`). -/
inductive CpuSpeculationMechanism where
  /-- speculation over the outcome of conditional branches (the B semantics). -/
  | branch
  /-- speculation over the target of indirect jumps (the J semantics). -/
  | indirectJump
  /-- speculative bypass of stores by later loads (the S semantics). -/
  | storeBypass
  /-- return misprediction through the return-stack buffer (the R semantics). -/
  | returnStackBuffer
  /-- straight-line speculation past return instructions (the SLS semantics). -/
  | straightLine
  deriving DecidableEq

/-- A class of Spectre attacks, named as in the attack literature. Differs from
    `CpuSpeculationMechanism`: an attack class is an exploit family, not a CPU behaviour. -/
inductive SpectreAttackClass where
  /-- Spectre-PHT. -/
  | pht
  /-- Spectre-BTB. -/
  | btb
  /-- Spectre-RSB. -/
  | rsb
  /-- Spectre-STL. -/
  | stl
  /-- Spectre-SLS. -/
  | sls
  deriving DecidableEq

/-- How a compiler countermeasure against Spectre works: by inserting speculation barriers
    (fence), by return trampolines that trap speculation (retpoline), or by masking values
    with a speculation flag (speculative load hardening and its variants). -/
inductive SpectreCountermeasureKind where
  /-- inserts speculation barriers (fences). -/
  | fence
  /-- replaces jumps or returns by a return trampoline. -/
  | retpoline
  /-- masks loads, stores and operands with a speculation flag. -/
  | speculativeLoadHardening
  deriving DecidableEq

/-- A compiler pass implementing a Spectre countermeasure, as modelled in a secure
    compilation analysis. -/
inductive SpectreCompilerPass where
  /-- fences after return instructions against straight-line speculation. -/
  | fenceStraightLine
  /-- retpoline replacing indirect jumps. -/
  | retpolineJumps
  /-- retpoline replacing indirect jumps, with an extra fence after the trampoline return. -/
  | retpolineFenceJumps
  /-- retpoline replacing return instructions. -/
  | retpolineReturns
  /-- fences after call instructions against return misprediction. -/
  | fenceReturns
  /-- fences after store instructions. -/
  | fenceStores
  /-- ultimate speculative load hardening for branches. -/
  | ultimateSLH
  /-- strong speculative load hardening for branches. -/
  | strongSLH
  /-- fences after branch instructions. -/
  | fenceBranches
  deriving DecidableEq

/-- A secure compilation criterion for speculative leaks. -/
inductive SecureCompilationCriterion where
  /-- robust speculative safety preservation. -/
  | rssp
  /-- conditional robust speculative safety preservation, for a base semantics and an
      extension semantics. -/
  | crssp
  /-- robust speculative non-interference preservation. -/
  | rsnip
  deriving DecidableEq

/-- The attacker observer under which a speculative semantics is taken. -/
inductive SpeculativeLeakObserver where
  /-- control flow and memory accesses (the constant-time observer). -/
  | constantTime
  /-- the constant-time observer extended with operands of variable-latency instructions. -/
  | constantTimeVariableLatency
  deriving DecidableEq

/-- Where a reported result was established. -/
inductive ResultProvenance where
  /-- established in the paper the record comes from. -/
  | thisPaper
  /-- taken from a cited work, by its citation key. -/
  | citedWork (citeKey : String)

/-- A Spectre countermeasure as analysed in a secure compilation study: the compiler pass,
    how it works, the base speculative semantics it targets (as the list of mechanisms it
    models), the observer, the criterion proved for that base semantics, and where that
    proof comes from. -/
structure AnalyzedSpectreCountermeasure where
  /-- the compiler pass. -/
  compiler : SpectreCompilerPass
  /-- how the countermeasure works. -/
  kind : SpectreCountermeasureKind
  /-- the mechanisms modelled by its base speculative semantics. -/
  base : List CpuSpeculationMechanism
  /-- the observer of the base semantics. -/
  observer : SpeculativeLeakObserver
  /-- the criterion proved for the compiler w.r.t. the base semantics. -/
  baseCriterion : SecureCompilationCriterion
  /-- where that proof comes from. -/
  provenance : ResultProvenance

/-- A lifted security guarantee of a compiler: a criterion proved for a base semantics and an
    extension semantics (each given by the mechanisms it models); the combined semantics
    models `base ++ extension`. -/
structure LiftedCompilerGuarantee where
  /-- the compiler pass. -/
  compiler : SpectreCompilerPass
  /-- mechanisms of the base semantics. -/
  base : List CpuSpeculationMechanism
  /-- mechanisms of the extension semantics. -/
  extension : List CpuSpeculationMechanism
  /-- the criterion established. -/
  criterion : SecureCompilationCriterion

/-- The scope of an analysis of Spectre countermeasures: how many countermeasures, and which
    attack classes they cover. -/
structure SpectreAnalysisScope where
  /-- the number of countermeasures analysed. -/
  countermeasureCount : Nat
  /-- the Spectre attack classes covered. -/
  attackClasses : List SpectreAttackClass

/-- A negative compilation result: for every speculative semantics at least as strong as the
    combination of the mechanisms `atLeast`, the listed compilers do (`satisfied = true`) or
    do not (`satisfied = false`) meet the criterion. -/
structure NegativeCompilationResult where
  /-- the compilers concerned. -/
  compilers : List SpectreCompilerPass
  /-- the mechanisms of the weakest semantics from which the result holds upward. -/
  atLeast : List CpuSpeculationMechanism
  /-- the criterion. -/
  criterion : SecureCompilationCriterion
  /-- whether the criterion is met. -/
  satisfied : Bool

/-- every mechanism of `a` is also in `b`. A semantics modelling the mechanisms of `b` is
    then at least as strong as one modelling those of `a` (a composed semantics is stronger
    than its parts). -/
abbrev speculationMechanismsWithin (a b : List CpuSpeculationMechanism) : Prop :=
  ∀ m ∈ a, m ∈ b

/-- `a` and `b` list the same speculation mechanisms. -/
abbrev sameSpeculationMechanisms (a b : List CpuSpeculationMechanism) : Prop :=
  (∀ m ∈ a, m ∈ b) ∧ (∀ m ∈ b, m ∈ a)

/-- Fences for returns straight-line: fence-based, base semantics straight-line speculation,
    proved RSSP w.r.t. that base semantics in this paper. -/
def Rf1f6bc8746af987f : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .fenceStraightLine, kind := .fence, base := [.straightLine],
               observer := .constantTime, baseCriterion := .rssp, provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Retpoline for returns: retpoline-based, base semantics return-stack-buffer speculation,
    proved RSSP w.r.t. that base semantics in this paper. -/
def Rcee75cb69d9b82c8 : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .retpolineReturns, kind := .retpoline, base := [.returnStackBuffer],
               observer := .constantTime, baseCriterion := .rssp, provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Fences for returns: fence-based, base semantics return-stack-buffer speculation,
    proved RSSP w.r.t. that base semantics in this paper. -/
def R6dd88874a863a875 : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .fenceReturns, kind := .fence, base := [.returnStackBuffer],
               observer := .constantTime, baseCriterion := .rssp, provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Retpoline for jumps: retpoline-based, base semantics indirect-jump speculation,
    proved RSSP w.r.t. that base semantics in this paper. -/
def Rb6f8b5000da34aa3 : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .retpolineJumps, kind := .retpoline, base := [.indirectJump],
               observer := .constantTime, baseCriterion := .rssp, provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Retpoline with fence for jumps: retpoline-based, base semantics indirect-jump
    speculation, proved RSSP w.r.t. that base semantics in this paper. -/
def Rb4ae91770a5f3849 : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .retpolineFenceJumps, kind := .retpoline, base := [.indirectJump],
               observer := .constantTime, baseCriterion := .rssp, provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Fences for stores: fence-based, base semantics store-bypass speculation,
    proved RSSP w.r.t. that base semantics in this paper. -/
def R89ad8ad535290222 : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .fenceStores, kind := .fence, base := [.storeBypass],
               observer := .constantTime, baseCriterion := .rssp, provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Ultimate speculative load hardening for branches: SLH-based, base semantics branch
    speculation under the constant-time plus variable-latency observer, proved RSSP w.r.t.
    that base semantics in this paper. -/
def R1a7a72e569e6551c : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .ultimateSLH, kind := .speculativeLoadHardening, base := [.branch],
               observer := .constantTimeVariableLatency, baseCriterion := .rssp,
               provenance := .thisPaper },
    intake := W4406221861_intake }

/-- Strong speculative load hardening for branches: SLH-based, base semantics branch
    speculation, RSSP w.r.t. that base semantics, result cited from earlier work. -/
def Rf5b5134a56575531 : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .strongSLH, kind := .speculativeLoadHardening, base := [.branch],
               observer := .constantTime, baseCriterion := .rssp,
               provenance := .citedWork "S_sec_comp" },
    intake := W4406221861_intake }

/-- Fences for branches: fence-based, base semantics branch speculation, RSSP w.r.t. that
    base semantics, result cited from earlier work. -/
def R72bd3e4bf7ce4e6e : Record AnalyzedSpectreCountermeasure :=
  { value := { compiler := .fenceBranches, kind := .fence, base := [.branch],
               observer := .constantTime, baseCriterion := .rssp,
               provenance := .citedWork "S_sec_comp" },
    intake := W4406221861_intake }

/-- Lifted guarantees of fences for stores: CRSSP for base store-bypass with extension
    branch + indirect jump + return-stack buffer, and with extension branch + indirect jump
    + straight-line; stated in this paper. -/
def R8042ddc70fbbdfc3 : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .fenceStores, base := [.storeBypass],
                 extension := [.branch, .indirectJump, .returnStackBuffer], criterion := .crssp },
               { compiler := .fenceStores, base := [.storeBypass],
                 extension := [.branch, .indirectJump, .straightLine], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- Lifted guarantee of fences for returns straight-line: CRSSP for base straight-line with
    extension branch + indirect jump + store-bypass; stated in this paper. -/
def Re603063b5f4cd473 : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .fenceStraightLine, base := [.straightLine],
                 extension := [.branch, .indirectJump, .storeBypass], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- Lifted guarantee of fences for returns: CRSSP for base return-stack buffer with
    extension branch + indirect jump + store-bypass; stated in this paper. -/
def R5f1ce1d1dd01a635 : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .fenceReturns, base := [.returnStackBuffer],
                 extension := [.branch, .indirectJump, .storeBypass], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- Lifted guarantee of retpoline for jumps: CRSSP for base indirect jump with extension
    branch + store-bypass + return-stack buffer; stated in this paper. -/
def R6cbba5160323caa7 : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .retpolineJumps, base := [.indirectJump],
                 extension := [.branch, .storeBypass, .returnStackBuffer], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- Lifted guarantees of retpoline with fence for jumps: CRSSP for base indirect jump with
    extension branch + store-bypass + return-stack buffer, and with extension branch +
    store-bypass + straight-line; stated in this paper. -/
def R62a74f2a1b5a56e4 : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .retpolineFenceJumps, base := [.indirectJump],
                 extension := [.branch, .storeBypass, .returnStackBuffer], criterion := .crssp },
               { compiler := .retpolineFenceJumps, base := [.indirectJump],
                 extension := [.branch, .storeBypass, .straightLine], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- Lifted guarantee of retpoline for returns: CRSSP for base return-stack buffer with
    extension branch + indirect jump + store-bypass; stated in this paper. -/
def R34b8489a88f3c8ae : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .retpolineReturns, base := [.returnStackBuffer],
                 extension := [.branch, .indirectJump, .storeBypass], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- Lifted guarantees of fences for branches: CRSSP for base branch with extension indirect
    jump + store-bypass + return-stack buffer, and with extension indirect jump +
    store-bypass + straight-line; stated in this paper. -/
def R914d4907da16f013 : Record (List LiftedCompilerGuarantee) :=
  { value := [ { compiler := .fenceBranches, base := [.branch],
                 extension := [.indirectJump, .storeBypass, .returnStackBuffer], criterion := .crssp },
               { compiler := .fenceBranches, base := [.branch],
                 extension := [.indirectJump, .storeBypass, .straightLine], criterion := .crssp } ],
    intake := W4406221861_intake }

/-- The strongest speculative semantics (attacker models) considered in this paper, each as
    the list of mechanisms it models: branch + indirect jump + store-bypass + return-stack
    buffer, and branch + indirect jump + store-bypass + straight-line; there is no single
    strongest one. -/
def Rb5ec6f3cc86be09e : Record (List (List CpuSpeculationMechanism)) :=
  { value := [ [CpuSpeculationMechanism.branch, CpuSpeculationMechanism.indirectJump,
                CpuSpeculationMechanism.storeBypass, CpuSpeculationMechanism.returnStackBuffer],
               [CpuSpeculationMechanism.branch, CpuSpeculationMechanism.indirectJump,
                CpuSpeculationMechanism.storeBypass, CpuSpeculationMechanism.straightLine] ],
    intake := W4406221861_intake }

/-- Scope of this paper's countermeasure analysis: the number of countermeasures analysed and
    the Spectre attack classes they cover. -/
def Rf2e4b405be888dab : Record SpectreAnalysisScope :=
  { value := { countermeasureCount := 9, attackClasses := [.pht, .btb, .rsb, .stl, .sls] },
    intake := W4406221861_intake }

/-- The speculation mechanisms modelled by the speculative semantics considered in this paper. -/
def Re0e6c005ad827aa1 : Record (List CpuSpeculationMechanism) :=
  { value := [.branch, .storeBypass, .indirectJump, .returnStackBuffer, .straightLine],
    intake := W4406221861_intake }

/-- This paper's insecurity result for speculative load hardening: for any speculative
    semantics at least as strong as branch + indirect jump, strong SLH and ultimate SLH are
    not RSNIP. -/
def Rcb3c74ab5a575fa9 : Record NegativeCompilationResult :=
  { value := { compilers := [.strongSLH, .ultimateSLH], atLeast := [.branch, .indirectJump],
               criterion := .rsnip, satisfied := false },
    intake := W4406221861_intake }

/-- the analysed countermeasures of this file's records, as one list. -/
def W4406221861_countermeasures : List AnalyzedSpectreCountermeasure :=
  [Rf1f6bc8746af987f.value, Rcee75cb69d9b82c8.value, R6dd88874a863a875.value,
   Rb6f8b5000da34aa3.value, Rb4ae91770a5f3849.value, R89ad8ad535290222.value,
   R1a7a72e569e6551c.value, Rf5b5134a56575531.value, R72bd3e4bf7ce4e6e.value]

/-- the lifted guarantees recorded in this file, as one list. -/
def W4406221861_lifted : List LiftedCompilerGuarantee :=
  R8042ddc70fbbdfc3.value ++ Re603063b5f4cd473.value ++ R5f1ce1d1dd01a635.value ++
  R6cbba5160323caa7.value ++ R62a74f2a1b5a56e4.value ++ R34b8489a88f3c8ae.value ++
  R914d4907da16f013.value

/-- Claim 1: Our analysis spans 9 different countermeasures against 5 classes of Spectre attacks, which we proved secure against a speculative semantics accounting for 5 different speculation mechanisms.

Negation proved. Read as: the analysis has 9 countermeasures and 5 attack classes, the
semantics cover 5 mechanisms, and some speculative semantics considered in the paper accounts
for all 5 mechanisms (against which the countermeasures were proved secure). Every considered
semantics lies below one of the strongest considered semantics, so it would have to be one of
them. Each of those lacks either return-stack-buffer or straight-line speculation, so the
conjunction fails, although the counts 9 and 5 hold. -/
theorem W4406221861_claim_1 :
    ¬ (Rf2e4b405be888dab.value.countermeasureCount = 9 ∧
       Rf2e4b405be888dab.value.attackClasses.length = 5 ∧
       Re0e6c005ad827aa1.value.length = 5 ∧
       ∃ s ∈ Rb5ec6f3cc86be09e.value, speculationMechanismsWithin Re0e6c005ad827aa1.value s) := by
  decide

/-- Claim 2: Our analysis highlights that fence-based and retpoline-based countermeasures can be securely lifted to the strongest speculative semantics under study.

Read as: every fence-based or retpoline-based countermeasure has a recorded lifted guarantee
(criterion CRSSP) whose combined semantics (base plus extension) models the same mechanisms as
one of the strongest semantics considered. The paper says there is no single strongest
semantics, so "the strongest" is read as one of the two strongest. -/
theorem W4406221861_claim_2 :
    ∀ c ∈ W4406221861_countermeasures,
      (c.kind = SpectreCountermeasureKind.fence ∨ c.kind = SpectreCountermeasureKind.retpoline) →
      ∃ g ∈ W4406221861_lifted, g.compiler = c.compiler ∧
        g.criterion = SecureCompilationCriterion.crssp ∧
        ∃ s ∈ Rb5ec6f3cc86be09e.value, sameSpeculationMechanisms (g.base ++ g.extension) s := by
  decide

/-- Claim 3: In contrast, countermeasures based on speculative load hardening cannot be securely lifted to semantics supporting indirect jump speculation.

Read as: every SLH-based countermeasure is covered by the recorded insecurity result (not
RSNIP). Any semantics that extends its base semantics with indirect-jump speculation models
every mechanism of the result's lower bound, so the result applies to it. -/
theorem W4406221861_claim_3 :
    ∀ c ∈ W4406221861_countermeasures,
      c.kind = SpectreCountermeasureKind.speculativeLoadHardening →
      c.compiler ∈ Rcb3c74ab5a575fa9.value.compilers ∧
      Rcb3c74ab5a575fa9.value.criterion = SecureCompilationCriterion.rsnip ∧
      Rcb3c74ab5a575fa9.value.satisfied = false ∧
      speculationMechanismsWithin Rcb3c74ab5a575fa9.value.atLeast
        (CpuSpeculationMechanism.indirectJump :: c.base) := by
  decide

end Organum

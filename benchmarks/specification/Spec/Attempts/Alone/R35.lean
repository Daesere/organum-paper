import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Alone.R35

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


/-- When the ban on midwifery was implemented relative to the institutional organization of childbirth. -/
inductive «BanTimingRelation» where
  /-- before institutionalization -/
  | «beforeInstitutionalization»
  /-- at the same time -/
  | «atTheSameTime»
  /-- after institutionalization -/
  | «afterInstitutionalization»
  /-- not specified -/
  | «notSpecified»
  deriving DecidableEq, Repr

/-- The type of midwifery examined in the study. -/
inductive «MidwiferyType» where
  /-- traditional midwifery -/
  | «traditionalMidwifery»
  /-- nurse-midwifery -/
  | «nurseMidwifery»
  /-- both traditional and formal -/
  | «bothTraditionalAndFormal»
  deriving DecidableEq, Repr

/-- The geographic scope of the study. -/
inductive «GeographicScope» where
  /-- Colombia -/
  | «colombia»
  /-- multiple Latin American countries -/
  | «multipleLatinAmericanCountries»
  /-- global comparison -/
  | «globalComparison»
  deriving DecidableEq, Repr

/-- The main type of evidence relied upon in the study. -/
inductive «PrimarySourceType» where
  /-- archival records -/
  | «archivalRecords»
  /-- secondary literature -/
  | «secondaryLiterature»
  /-- interviews -/
  | «interviews»
  /-- legal statutes -/
  | «legalStatutes»
  /-- mixed sources -/
  | «mixedSources»
  deriving DecidableEq, Repr

/-- An answer is a historical and theoretical study analyzing the origins of the ban on traditional midwifery and the institutionalization of childbirth in Colombia. -/
structure Answer where
  /-- Whether the study presents a historical genealogy of the midwifery ban and the beginnings of institutionalized childbirth in Colombia. -/
  «genealogyIncluded» : Bool
  /-- Whether the study includes methodological notes describing its analytical approach. -/
  «methodologicalNotesIncluded» : Option (Bool)
  /-- Whether decolonial theory is used as part of the analysis. -/
  «decolonialTheoryUsed» : Bool
  /-- Whether decolonial feminism is used as part of the analysis. -/
  «decolonialFeminismUsed» : Bool
  /-- The number of strands of Marxist feminism incorporated into the analysis (count). -/
  «marxistFeminismStrands» : Option (Rat)
  /-- Whether Feminist Social Reproduction Theory is used or proposed as a complementary framework. -/
  «socialReproductionTheoryUsed» : Bool
  /-- The number of main theoretical sections or parts into which the analysis is divided (count). -/
  «analyticalPartsCount» : Option (Rat)
  /-- Whether racism is identified as connected to the ban on midwifery and the institutionalization of childbirth. -/
  «racismLinked» : Bool
  /-- Whether patriarchy is identified as connected to the ban on midwifery and the institutionalization of childbirth. -/
  «patriarchyLinked» : Bool
  /-- Whether labor supply and demand are identified as connected to the ban on midwifery and the institutionalization of childbirth. -/
  «laborSupplyDemandLinked» : Bool
  /-- When the ban on midwifery was implemented relative to the institutional organization of childbirth. -/
  «banTimingRelation» : «BanTimingRelation»
  /-- The type of midwifery examined in the study. -/
  «midwiferyType» : «MidwiferyType»
  /-- The geographic scope of the study. -/
  «geographicScope» : «GeographicScope»
  /-- The main type of evidence relied upon in the study. -/
  «primarySourceType» : Option («PrimarySourceType»)
  deriving DecidableEq, Repr

/-- Without the history of the ban and of early institutional childbirth,
    there is no account of how the ban came about. -/
def noHistory (a : Answer) : Bool :=
  !a.genealogyIncluded

/-- The person asks about Colombia; a regional or worldwide study dilutes
    or loses the specific Colombian reasons. -/
def wrongPlace (a : Answer) : Bool :=
  !(a.geographicScope == .colombia)

/-- Nurse-midwives are another group, often the one that replaced the
    traditional midwives whose ban is asked about. -/
def wrongMidwives (a : Answer) : Bool :=
  a.midwiferyType == .nurseMidwifery

/-- How many driving factors are tied to the ban. -/
def driverCount (a : Answer) : Nat :=
  howMany [a.racismLinked, a.patriarchyLinked, a.laborSupplyDemandLinked]

/-- No driving factor is named at all, so the "why" stays unanswered. -/
def noReasonGiven (a : Answer) : Bool :=
  driverCount a == 0

/-- Zero parts means that nothing is analysed; dozens are not a credible study. -/
def absurdPartsCount (a : Answer) : Bool :=
  !(ifStated a.analyticalPartsCount (fun n => within 1 15 n))

/-- A negative number of strands, or far more than exist, is not credible. -/
def absurdStrandsCount (a : Answer) : Bool :=
  !(ifStated a.marxistFeminismStrands (fun n => within 0 12 n))

/-- Method, sources, structure, extent of theory and timing: when nearly all of
    these are left out, the reader cannot tell what the account rests on. -/
def tooMuchMissing (a : Answer) : Bool :=
  decide (howMany [
    missing a.methodologicalNotesIncluded,
    missing a.marxistFeminismStrands,
    missing a.analyticalPartsCount,
    missing a.primarySourceType,
    a.banTimingRelation == .notSpecified
  ] ≥ 4)

/-- No theoretical framework is known to be used. -/
def noFramework (a : Answer) : Bool :=
  (!a.decolonialTheoryUsed) && (!a.decolonialFeminismUsed)
    && (!a.socialReproductionTheoryUsed)
    && (!(stated a.marxistFeminismStrands (fun n => decide (n > 0))))

/-- Weaknesses that are forgiven alone, but not when several come together. -/
def tooManyWeaknesses (a : Answer) : Bool :=
  decide (weight [
    -- the causes are named, but no framework explains how they worked
    (noFramework a, 2),
    -- memories say little about the motives of authorities decades ago
    (a.primarySourceType == some .interviews, 1),
    -- a later ban fits the "when" of the question less well
    (a.banTimingRelation == .afterInstitutionalization, 1),
    -- only one driving factor is given
    (driverCount a == 1, 1),
    -- a very thin analysis
    (stated a.analyticalPartsCount (fun n => decide (n < 2)), 1)
  ] ≥ 4)

def accepts (a : Answer) : Bool :=
  (!(noHistory a))
    && (!(wrongPlace a))
    && (!(wrongMidwives a))
    && (!(noReasonGiven a))
    && (!(absurdPartsCount a))
    && (!(absurdStrandsCount a))
    && (!(tooMuchMissing a))
    && (!(tooManyWeaknesses a))

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((3 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := none } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((3 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((5 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«bothTraditionalAndFormal», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«archivalRecords») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((2 : Rat)), «racismLinked» := false, «patriarchyLinked» := true, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«afterInstitutionalization», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«legalStatutes») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((3 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«archivalRecords») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((4 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«globalComparison», «primarySourceType» := some («PrimarySourceType».«secondaryLiterature») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (false), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((4 : Rat)), «racismLinked» := true, «patriarchyLinked» := false, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«afterInstitutionalization», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«mixedSources») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((1 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((2 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«archivalRecords») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((2 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«afterInstitutionalization», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«interviews») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (false), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((1 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«secondaryLiterature») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((1 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((3 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«multipleLatinAmericanCountries», «primarySourceType» := some («PrimarySourceType».«mixedSources») } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (false), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((0 : Rat)), «racismLinked» := false, «patriarchyLinked» := true, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«secondaryLiterature») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (false), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((1 : Rat)), «racismLinked» := true, «patriarchyLinked» := false, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«multipleLatinAmericanCountries», «primarySourceType» := some («PrimarySourceType».«interviews») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((3 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«globalComparison», «primarySourceType» := some («PrimarySourceType».«secondaryLiterature») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((2 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«interviews») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (false), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((1 : Rat)), «racismLinked» := true, «patriarchyLinked» := false, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«interviews») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((2 : Rat)), «racismLinked» := false, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«bothTraditionalAndFormal», «geographicScope» := «GeographicScope».«multipleLatinAmericanCountries», «primarySourceType» := some («PrimarySourceType».«secondaryLiterature») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((1 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((3 : Rat)), «racismLinked» := false, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«afterInstitutionalization», «midwiferyType» := «MidwiferyType».«nurseMidwifery», «geographicScope» := «GeographicScope».«multipleLatinAmericanCountries», «primarySourceType» := some («PrimarySourceType».«legalStatutes») } : Answer),
   ({ «genealogyIncluded» := true, «methodologicalNotesIncluded» := some (false), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((0 : Rat)), «racismLinked» := false, «patriarchyLinked» := false, «laborSupplyDemandLinked» := false, «banTimingRelation» := «BanTimingRelation».«notSpecified», «midwiferyType» := «MidwiferyType».«bothTraditionalAndFormal», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«archivalRecords») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := true, «decolonialFeminismUsed» := true, «marxistFeminismStrands» := some ((2 : Rat)), «socialReproductionTheoryUsed» := true, «analyticalPartsCount» := some ((4 : Rat)), «racismLinked» := true, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«atTheSameTime», «midwiferyType» := «MidwiferyType».«traditionalMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«secondaryLiterature») } : Answer),
   ({ «genealogyIncluded» := false, «methodologicalNotesIncluded» := some (true), «decolonialTheoryUsed» := false, «decolonialFeminismUsed» := false, «marxistFeminismStrands» := some ((0 : Rat)), «socialReproductionTheoryUsed» := false, «analyticalPartsCount» := some ((2 : Rat)), «racismLinked» := false, «patriarchyLinked» := true, «laborSupplyDemandLinked» := true, «banTimingRelation» := «BanTimingRelation».«afterInstitutionalization», «midwiferyType» := «MidwiferyType».«nurseMidwifery», «geographicScope» := «GeographicScope».«colombia», «primarySourceType» := some («PrimarySourceType».«legalStatutes») } : Answer)]

/-- Why did Colombia ban traditional midwifery when it institutionalized childbirth? -/
def tried : Organum.Spec.Tried :=
  ⟨"Why did Colombia ban traditional midwifery when it institutionalized childbirth?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Alone.R35.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 3 := by decide +kernel

end Organum.Spec.Attempts.Alone.R35

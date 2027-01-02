import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R35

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

/-- Rule 1: expects traditional midwifery, alone or together with formal midwifery. -/
def okMidwiferyType (a : Answer) : Bool :=
  a.midwiferyType == MidwiferyType.traditionalMidwifery
    || a.midwiferyType == MidwiferyType.bothTraditionalAndFormal

/-- Rule 2: expects Colombia or multiple Latin American countries as the scope. -/
def okGeographicScope (a : Answer) : Bool :=
  a.geographicScope == GeographicScope.colombia
    || a.geographicScope == GeographicScope.multipleLatinAmericanCountries

/-- Rule 3: expects a historical genealogy of the ban in Colombia. -/
def okGenealogy (a : Answer) : Bool :=
  a.genealogyIncluded

/-- Rule 4: expects at least one cause (racism, patriarchy, labor supply and demand) tied to the ban. -/
def okCauseLinked (a : Answer) : Bool :=
  a.racismLinked || a.patriarchyLinked || a.laborSupplyDemandLinked

/-- Rule 5: expects 0 to 6 strands of Marxist feminism, both included, or no number given. -/
def okMarxistStrands (a : Answer) : Bool :=
  missingOr a.marxistFeminismStrands (fun n => within 0 6 n)

/-- Rule 6: expects 0 to 12 main theoretical parts, both included, or no number given. -/
def okPartsCount (a : Answer) : Bool :=
  missingOr a.analyticalPartsCount (fun n => within 0 12 n)

/-- Accepts an answer exactly when all six rules are met. -/
def accepts (a : Answer) : Bool :=
  okMidwiferyType a
    && okGeographicScope a
    && okGenealogy a
    && okCauseLinked a
    && okMarxistStrands a
    && okPartsCount a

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
  ⟨"Why did Colombia ban traditional midwifery when it institutionalized childbirth?", Answer, judgedWanted, judgedUnwanted, some Organum.Spec.Attempts.Together.R35.accepts⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 1 := by decide +kernel

end Organum.Spec.Attempts.Together.R35

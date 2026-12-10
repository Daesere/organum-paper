/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Unit

/-!
# Observations

An observation is an attributed report: this source reports this value, in this unit, under these
conditions. Observations are the only things that may be assumed; everything else is defined,
proved, or named as an assumption.

## Main definitions

* `Organum.Kind`: measurement, simulation, summary or copy.
* `Organum.Obs`: the observation record.
* `Organum.Obs.WellFormed`: the kind agrees with what the observation was derived from. Nothing
  requires it: it is a word for statements, not a gate.
* `Organum.SourceEntry`, `Organum.Source.lookup`: the table from source numbers to named
  sources.

## Implementation notes

Sources and observations are named by numbers, which keeps the record free of strings, so
statements about observations depend on no axioms. A source number is named by a separate table
of `SourceEntry` values, written into each challenge beside the observations.
-/

namespace Organum

/-- How an observation came to be. -/
inductive Kind where
  /-- reported directly from an experiment -/
  | measurement
  /-- computed by running a model or a simulation code -/
  | simulation
  /-- computed from other observations, such as a mean -/
  | summary
  /-- repeated from one other observation -/
  | copy
  deriving DecidableEq, Repr

/-- A source, named by its number in the store. -/
structure Source where
  /-- the source's number -/
  id : Nat
  deriving DecidableEq, Repr

/-- An observation's name, its number in the store. -/
structure ObsId where
  /-- the observation's number -/
  id : Nat
  deriving DecidableEq, Repr

/-- An observation: the value a source reports under the conditions `feat`, with the unit `u`
in its type. -/
structure Obs (α : Type) (u : U) where
  /-- this observation's name -/
  id : ObsId
  /-- the conditions under which the value was reported -/
  feat : α
  /-- the reported value -/
  value : Qty u
  /-- who reports it -/
  source : Source
  /-- measurement, summary or copy -/
  kind : Kind
  /-- the observations this one was derived from -/
  derivedFrom : List ObsId
  deriving Repr

namespace Obs

variable {α : Type} {u : U}

/-- The kind agrees with the derivation: a measurement is derived from nothing, a copy from
exactly one observation, and a summary from at least one. A simulation may be derived from any
number of observations (its inputs, if they are recorded), so nothing is required of it. -/
def WellFormed (o : Obs α u) : Prop :=
  match o.kind with
  | .measurement => o.derivedFrom = []
  | .simulation => True
  | .copy => o.derivedFrom.length = 1
  | .summary => o.derivedFrom ≠ []

instance (o : Obs α u) : Decidable o.WellFormed := by
  unfold WellFormed
  cases o.kind <;> infer_instance

theorem wellFormed_of_simulation (o : Obs α u) (h : o.kind = .simulation) : o.WellFormed := by
  simp [WellFormed, h]

theorem derivedFrom_eq_nil_of_measurement (o : Obs α u) (h : o.kind = .measurement)
    (hw : o.WellFormed) : o.derivedFrom = [] := by
  simpa [WellFormed, h] using hw

end Obs

/-- A named source: its number, its name, and where its text is. -/
structure SourceEntry where
  /-- the number observations use -/
  source : Source
  /-- a readable name, such as an author-year key -/
  name : String
  /-- where the source's text is: a DOI, a URL or a file path -/
  locator : String
  deriving Repr

/-- The entry for a source number in a table, if there is one. -/
def Source.lookup (table : List SourceEntry) (s : Source) : Option SourceEntry :=
  table.find? fun e ↦ decide (e.source = s)

/-- An entry found for a number is that number's entry. -/
theorem Source.lookup_source {table : List SourceEntry} {s : Source} {e : SourceEntry}
    (h : s.lookup table = some e) : e.source = s := by
  simpa using List.find?_some h

end Organum

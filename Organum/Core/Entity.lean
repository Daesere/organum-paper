/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Organum.Core.Observation
import Organum.Core.Provenance

/-!
# Entities, value shapes and relations

A paper is read into three things. First its **entities**: each material, sample, system or group
it talks about, declared once, with what identifies it. Then its **reports**: one observation per
value, whose subject is one of those entities and whose value has one of a fixed set of shapes.
Then the **relations** between them, each of one of a fixed set of kinds.

A read of a paper writes its observations as `Organum.Report`. `Organum.Obs` stays for the files
already written with it.

## Main definitions

* `Organum.Entity`: a kind word, and the formula, phase and label that tell the entity apart.
* `Organum.Value`: point, interval, bound, category, count or proportion, statistic over a set,
  comparison of two reports, fit parameter, trend, point of a series.
* `Organum.Report`: an observation of an entity.
* `Organum.Relation`: same entity, repeats, derived from, compared with, part of, series of.
-/

namespace Organum

/-- An entity's number within its paper. -/
structure EntityId where
  /-- the entity's number -/
  id : Nat
  deriving DecidableEq, Repr

/-- A material, sample, system or group that a paper talks about, declared once per paper. The kind
word `κ` says what sort of thing it is; the other fields say which one it is, as the paper names it.
A field the paper does not give is left empty. -/
structure Entity (κ : Type) [Subject κ] where
  /-- the entity's number -/
  id : EntityId
  /-- what sort of thing it is -/
  kind : κ
  /-- the chemical formula, as the paper writes it -/
  formula : String := ""
  /-- the phase, polymorph or form, such as `rocksalt` or `monolayer` -/
  phase : String := ""
  /-- the name of this sample, system or group, when formula and phase do not tell it apart -/
  label : String := ""
  deriving Repr

/-- Which side of a bound the quantity lies on. -/
inductive Side where
  /-- the quantity lies below the number -/
  | below
  /-- the quantity lies above the number -/
  | above
  deriving DecidableEq, Repr

/-- How two reports are compared. -/
inductive Comparison where
  /-- the first minus the second -/
  | difference
  /-- the first divided by the second -/
  | ratio
  deriving DecidableEq, Repr

/-- Which way a quantity goes as another one grows. -/
inductive Direction where
  /-- it grows -/
  | increasing
  /-- it falls -/
  | decreasing
  /-- it stays about the same -/
  | unchanged
  /-- it first goes one way and then the other -/
  | nonMonotonic
  deriving DecidableEq, Repr

/-- The value of the condition that is varied along a series, at one point of it. -/
structure Setting where
  /-- which condition is varied, as the paper names it -/
  condition : String
  /-- the unit of the condition -/
  unit : U
  /-- the number of units -/
  value : Int
  deriving DecidableEq, Repr

/-- The shape of a reported value, in the unit `u`. -/
inductive Value (u : U) where
  /-- one number, with its uncertainty if the paper gives one -/
  | point (v : Qty u) (uncertainty : Option (Qty u) := none)
  /-- a range from `lo` to `hi` -/
  | interval (lo hi : Qty u)
  /-- the quantity is reported to lie on one side of `v` -/
  | bound (side : Side) (v : Qty u)
  /-- a class or a yes-or-no answer rather than a number -/
  | category (name : String)
  /-- a number of things or a fraction of them; `total` is the size of the whole, if stated -/
  | count (v : Qty u) (total : Option Nat := none)
  /-- a statistic over a set of `n` members; the report's subject is the set -/
  | statistic (v : Qty u) (n : Option Nat := none)
  /-- the difference or ratio of two reports, `a` against `b`, with its size if stated -/
  | comparison (how : Comparison) (a b : ObsId) (v : Option (Qty u) := none)
  /-- a parameter of a fit or of a trend line, with its uncertainty if stated -/
  | parameter (v : Qty u) (uncertainty : Option (Qty u) := none)
  /-- a trend without a number: which way the quantity goes as `condition` grows -/
  | trend (condition : String) (direction : Direction)
  /-- one point of a series: the value at one setting of the varied condition -/
  | seriesPoint (v : Qty u) (varied : Setting)
  deriving DecidableEq, Repr

/-- An observation of an entity: the value a source reports for a property of it, under conditions
and by a method. The subject is a declared `Organum.Entity`; refer to the declaration by name
instead of writing the entity out again. -/
structure Report (κ π γ μ : Type) [Subject κ] [Property π] [Conditions γ] [ObsMethod μ]
    (u : U) where
  /-- this observation's name -/
  id : ObsId
  /-- the entity the value is about -/
  subject : Entity κ
  /-- which quantity or attribute is reported -/
  property : π
  /-- what the value depends on -/
  conditions : γ
  /-- how the value was obtained -/
  method : μ
  /-- the reported value, in its shape -/
  value : Value u
  /-- who reports it -/
  source : Source
  /-- measurement, simulation, summary or copy -/
  kind : Kind
  /-- the block of data the value belongs to -/
  block : Option BlockId := none
  deriving Repr

/-- How entities and observations of a paper relate. -/
inductive Relation where
  /-- two entity declarations name one and the same thing -/
  | sameEntity (a b : EntityId)
  /-- `later` states again what `first` states -/
  | repeats (later first : ObsId)
  /-- `result` is computed from `inputs` -/
  | derivedFrom (result : ObsId) (inputs : List ObsId)
  /-- the paper sets `a` against `b` -/
  | comparedWith (a b : ObsId)
  /-- the entity `part` is a member or a piece of the entity `whole` -/
  | partOf (part whole : EntityId)
  /-- the observations are the points of one series -/
  | seriesOf (points : List ObsId)
  deriving DecidableEq, Repr

end Organum

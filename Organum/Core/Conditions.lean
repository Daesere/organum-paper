/-
Copyright (c) 2026 Thomas Lewis. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Thomas Lewis
-/
import Mathlib.Data.Finset.Basic

/-!
# Conditions

The conditions of an observation are any Lean type with an `Organum.Conditions` instance:
`Organum.Obs σ π γ μ u` takes them as `γ`. A challenge writes them as a structure with one field
per condition, and each field is one of

* a number: an `Int`;
* a label: a value of an inductive type with one constructor per label, deriving `DecidableEq`;
* a finite set of labels: a `Finset` of such a type.

This module imports `Finset`, so a challenge that imports `Organum` can state the third kind.
Nothing else is needed: labels and finite sets are ordinary Lean.
-/

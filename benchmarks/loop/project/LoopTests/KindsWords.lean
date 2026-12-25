import LoopTests.Words
/-! The records and the words of the challenges on other kinds of data. -/
namespace Organum.LoopTests

/-- a planet, as the catalogue gives it: mass and radius in Jupiters, its year in days, its distance in parsecs. -/
structure Planet where
  id : String
  mass : Rat
  radius : Rat
  period : Rat
  distance : Rat
  deriving DecidableEq

/-- what a paper reports on one outcome: "increased", "decreased" or "no difference". `none` = unknown. -/
structure Finding where
  id : String
  paper : String
  said : Option String
  deriving DecidableEq

/-- the cells counted in one blood picture. `none` = unknown. -/
structure Picture where
  id : String
  /-- the ten pictures it was drawn with. -/
  batch : String
  platelets : Option Nat
  white : Option Nat
  deriving DecidableEq

/-- the main sound of one recording. `none` = unknown. -/
structure Clip where
  id : String
  sound : Option String
  deriving DecidableEq

/-- how many of a paper's outcomes went this way. -/
def outcomes (t : List Finding) (paper way : String) : Nat := t.countP (fun f => f.paper == paper && f.said == some way)
/-- the papers of a table, once each. -/
def papers (t : List Finding) : List String := (t.map (·.paper)).eraseDups
/-- a picture's counts, 0 where unknown; `known` says that both are there. -/
def Picture.p (x : Picture) : Nat := x.platelets.getD 0
def Picture.w (x : Picture) : Nat := x.white.getD 0
def Picture.known (x : Picture) : Bool := x.platelets.isSome && x.white.isSome
/-- the batches of a table, once each. -/
def batches (t : List Picture) : List String := (t.map (·.batch)).eraseDups
/-- a number added up over the pictures of a batch whose counts are both known. -/
def total (t : List Picture) (f : Picture → Nat) (batch : String) : Nat := ((t.filter (fun x => x.batch == batch && x.known)).map f).sum
/-- in how many recordings a sound was heard. -/
def times (t : List Clip) (sound : String) : Nat := t.countP (fun c => c.sound == some sound)
end Organum.LoopTests

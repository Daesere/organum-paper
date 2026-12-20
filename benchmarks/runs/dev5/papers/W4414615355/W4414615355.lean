import Organum.Core

/-!
# W4414615355

What the paper reports about quantum computers and the cryptography banks use.
There is no theorem here: the paper asserts that the threat reaches online/mobile
banking, payment operations and corporate communications, but reports no
observation about any of the three and no test for a challenge or a threat.
-/

namespace Organum

/-- how this file came in. -/
def W4414615355_intake : Intake :=
  { source := "sha256:ff2debd4193cd46ea1ce33c17ce34628b64729aab6f48b90d2d3c1e6cff523f0", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+ba7184cc25aa+organum@v0.2.0+c97f97b4f2f9", submitter := "organum-reader" }

/-- where a reported statement comes from: the paper being read, or a work it
    cites. Differs from `Intake`, which says how the entry reached the library. -/
inductive StatementOrigin where
  /-- stated by the paper itself, with no work cited for it. -/
  | thisPaper
  /-- attributed by the paper to a cited work, named by authors and title. -/
  | citedWork (reference : String)
  deriving Repr, DecidableEq

/-- the kind of computer a statement is about. The core has no word for this. -/
inductive ComputerKind where
  /-- a classical (conventional) computer. -/
  | classical
  /-- a quantum computer. -/
  | quantum
  deriving Repr, DecidableEq

/-- what is reported about solving a class of problems with some kind of computer.
    It keeps "potentially can" apart from a demonstrated solution. -/
inductive ReportedSolvability where
  /-- reported as not solvable. -/
  | cannotBeSolved
  /-- reported as potentially solvable, with no demonstration reported. -/
  | potentiallyCanBeSolved
  /-- reported as actually solved. -/
  | hasBeenSolved
  deriving Repr, DecidableEq

/-- a report that protective schemes are based on mathematical problems, with what
    is said of solving those problems on classical and on quantum computers.
    Differs from `BreakingAbilityReport`, which is about breaking the algorithms,
    not about the problems under them. -/
structure HardnessBasisReport where
  /-- the schemes the report is about. -/
  schemes : String
  /-- what the schemes are said to protect. -/
  protects : List String
  /-- what the schemes are said to be based on. -/
  basedOn : String
  /-- what is said of solving those problems with classical computers. -/
  onClassical : ReportedSolvability
  /-- what is said of solving those problems with quantum computers. -/
  onQuantum : ReportedSolvability
  /-- how the finding was obtained; `none` if the paper does not say. -/
  obtainedBy : Option String
  /-- where the statement comes from. -/
  origin : StatementOrigin
  deriving Repr, DecidableEq

/-- what the algorithms named after "such as" are examples of, when a sentence
    says that some of the most widely used algorithms can be broken. -/
inductive ExamplesOf where
  /-- the named algorithms are examples of those that can be broken. -/
  | breakableOnes
  /-- the named algorithms are examples of the most widely used ones. -/
  | widelyUsedOnes
  deriving Repr, DecidableEq

/-- a report that a kind of computer is able to break some algorithms of a class,
    and what it is regarded as because of that. Differs from
    `HardnessBasisReport`, which is about the underlying problems. -/
structure BreakingAbilityReport where
  /-- the kind of computer said to have the ability. -/
  breaker : ComputerKind
  /-- the class of algorithms, some of which it is said to be able to break. -/
  someOf : String
  /-- the algorithms named as examples. -/
  examples : List String
  /-- what the named algorithms are examples of, in this reading. -/
  examplesOf : ExamplesOf
  /-- what the computers are regarded as because of this ability. -/
  regardedAs : String
  /-- who regards them so; `none` if the paper does not say. -/
  regardedBy : Option String
  /-- how the ability was established; `none` if the paper does not say. -/
  obtainedBy : Option String
  /-- where the statement comes from. -/
  origin : StatementOrigin
  deriving Repr, DecidableEq

/-- a report that an attack is possible in which data are taken at one time and
    decrypted at a later one. It reports a possibility, not an observed attack. -/
structure DeferredDecryptionReport where
  /-- the name given to the attack. -/
  attackName : String
  /-- who could carry it out. -/
  actor : String
  /-- what can be done today. -/
  possibleToday : List String
  /-- what is intended for later. -/
  laterIntent : String
  /-- the condition under which the later step is expected. -/
  laterWhen : String
  /-- observed cases of the attack; `none` if the paper reports none. -/
  observedCases : Option String
  /-- where the statement comes from. -/
  origin : StatementOrigin
  deriving Repr, DecidableEq

/-- a stated view of when a technology will appear. -/
inductive ArrivalExpectation where
  /-- it may appear within the span given, in the source's own wording and unit. -/
  | mayAppearWithin (wording : String)
  /-- it will appear only after many years, with no number given. -/
  | manyYearsAway
  /-- it may never be realised. -/
  | mayNeverBeRealised
  deriving Repr, DecidableEq

/-- a view held by someone about when a technology will appear. It is an opinion
    or estimate, not an observation that the technology exists. -/
structure ArrivalView where
  /-- who holds the view. -/
  heldBy : String
  /-- the technology the view is about. -/
  technology : String
  /-- the view itself. -/
  expectation : ArrivalExpectation
  /-- what the view is based on; `none` if the paper does not say. -/
  basedOn : Option String
  /-- how the people behind the view were selected; `none` if not said. -/
  selection : Option String
  /-- where the statement comes from. -/
  origin : StatementOrigin
  deriving Repr, DecidableEq

/-- the paper's report of Van Meter et al.: the cryptography protecting financial
    data is based on problems classical computers cannot solve and a quantum
    computer potentially can. -/
def R59a712304f140445 : Record HardnessBasisReport :=
  { value :=
      { schemes := "modern cryptography and encryption schemes"
        protects := ["data of consumers of financial services", "reporting of banks"]
        basedOn := "mathematical problems"
        onClassical := .cannotBeSolved
        onQuantum := .potentiallyCanBeSolved
        obtainedBy := none
        origin := .citedWork
          "Van Meter, Itoh, Ladd: Architecture-dependent execution time of Shor's algorithm" }
    intake := W4414615355_intake }

/-- the paper's report that quantum computers are able to break some of the most
    widely used algorithms, read with AES, RSA and ECC as examples of those that
    can be broken. -/
def R0aa75f3a26a6bc67 : Record BreakingAbilityReport :=
  { value :=
      { breaker := .quantum
        someOf := "the most widely used cryptographic algorithms"
        examples := ["AES", "RSA", "ECC"]
        examplesOf := .breakableOnes
        regardedAs := "a serious threat to financial stability"
        regardedBy := none
        obtainedBy := none
        origin := .citedWork
          "Van Meter, Itoh, Ladd: Architecture-dependent execution time of Shor's algorithm" }
    intake := W4414615355_intake }

/-- the same sentence, read with AES, RSA and ECC as examples of the most widely
    used algorithms, without saying which of them can be broken. -/
def R7b754e5e3f8df704 : Record BreakingAbilityReport :=
  { value :=
      { breaker := .quantum
        someOf := "the most widely used cryptographic algorithms"
        examples := ["AES", "RSA", "ECC"]
        examplesOf := .widelyUsedOnes
        regardedAs := "a serious threat to financial stability"
        regardedBy := none
        obtainedBy := none
        origin := .citedWork
          "Van Meter, Itoh, Ladd: Architecture-dependent execution time of Shor's algorithm" }
    intake := W4414615355_intake }

/-- the paper's report, citing Doerr et al., that attackers can intercept and
    store data today in order to decrypt them later. -/
def Rb742800507ac1836 : Record DeferredDecryptionReport :=
  { value :=
      { attackName := "harvest now, decrypt later"
        actor := "malicious actors"
        possibleToday := ["intercept data", "store data"]
        laterIntent := "decrypt the data in the future"
        laterWhen := "when quantum computers become widely available"
        observedCases := none
        origin := .citedWork
          "Doerr, Gambacorta, Leach, Legros, Whyte: Cyber risk in central banking" }
    intake := W4414615355_intake }

/-- the estimate of Mosca and Piani of when a cryptographically relevant quantum
    computer may appear, with the span kept in the paper's wording. -/
def R1937b1d6b54d69f6 : Record ArrivalView :=
  { value :=
      { heldBy := "Mosca and Piani"
        technology := "cryptographically relevant quantum computer"
        expectation := .mayAppearWithin "п'яти-тридцяти років"
        basedOn := some "a survey of leading world experts in quantum computing"
        selection := none
        origin := .citedWork "Mosca, Piani: Quantum threat timeline report" }
    intake := W4414615355_intake }

/-- the two expert views the paper reports, citing Dyakonov, on when a practical
    quantum computer will appear. -/
def Rf8f9acb456566a6d : Record (List ArrivalView) :=
  { value :=
      [ { heldBy := "many experts"
          technology := "practical quantum computer"
          expectation := .manyYearsAway
          basedOn := none
          selection := none
          origin := .citedWork "Dyakonov: The case against quantum computing" },
        { heldBy := "some experts"
          technology := "practical quantum computer"
          expectation := .mayNeverBeRealised
          basedOn := none
          selection := none
          origin := .citedWork "Dyakonov: The case against quantum computing" } ]
    intake := W4414615355_intake }

end Organum

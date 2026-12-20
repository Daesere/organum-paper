import Organum.Core
import Organum.W7117981572

namespace Organum

/-- how this file came in. -/
def W4414615355_intake : Intake :=
  { source := "sha256:ff2debd4193cd46ea1ce33c17ce34628b64729aab6f48b90d2d3c1e6cff523f0", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+54a01f71d2a2+organum@v0.2.0+35defdd0211b", submitter := "organum-reader" }

/-- the kind of computer a statement speaks of, by the physics it computes with. -/
inductive ComputingParadigm where
  | classical
  | quantum
  deriving DecidableEq, Repr

/-- how strongly a source says that something can be done: it says it can be, it
    says it potentially can be, or it says it cannot be. -/
inductive StatedAbility where
  | able
  | potentiallyAble
  | notAble
  deriving DecidableEq, Repr

/-- cryptographic algorithms, by their usual short names. -/
inductive CipherName where
  | aes
  | rsa
  | ecc
  deriving DecidableEq, Repr

/-- a statement that a kind of computer can or cannot break cryptographic
    algorithms. `examples` are the algorithms the source names; `group` says, in
    words, which larger group they are named as examples of. -/
structure CipherBreakingStatement where
  computer : ComputingParadigm
  ability  : StatedAbility
  group    : String
  examples : List CipherName
  source   : StatedSource

/-- what protective cryptography rests on, and which kinds of computer can solve
    the problems it rests on. Unlike `CipherBreakingStatement`, it speaks of the
    underlying problems and names no algorithm. -/
structure CryptographicBasis where
  schemes    : String
  protects   : List String
  restsOn    : String
  solvableBy : List (ComputingParadigm × StatedAbility)
  source     : StatedSource

/-- a way in which attackers could act, as a source describes it. `none` or an
    empty list means the source does not give that part. Unlike
    `CipherBreakingStatement`, it describes conduct and aims, not what a computer
    is able to do. -/
structure AttackScenario where
  name      : Option String
  actors    : List String
  steps     : List String
  targets   : List String
  aims      : List String
  condition : Option String
  source    : StatedSource

/-- quantum computers are stated to be able to break some of the most widely used
    cryptographic algorithms. -/
def R2eab42250ae7a4da : Record CipherBreakingStatement :=
  { value :=
      { computer := .quantum
        ability := .able
        group := "some of the most widely used cryptographic algorithms"
        examples := [.aes, .rsa, .ecc]
        source :=
          { place := "main text, passage on quantum computers as a threat to financial stability"
            cited := [9]
            obtained := "stated by the paper with a citation; how it was established is not described" } }
    intake := W4414615355_intake }

/-- the cryptography protecting financial data rests on mathematical problems that
    classical computers cannot solve and a quantum computer potentially can. -/
def R7569a99ab76dddb4 : Record CryptographicBasis :=
  { value :=
      { schemes := "modern cryptography and encryption schemes"
        protects := ["data of consumers of financial services", "reporting of banks"]
        restsOn := "mathematical problems, not named"
        solvableBy := [(.classical, .notAble), (.quantum, .potentiallyAble)]
        source :=
          { place := "main text, review of recent research and publications"
            cited := [9]
            obtained := "reported as a finding of the cited work; its method is not described" } }
    intake := W4414615355_intake }

/-- attackers can intercept and store data today in order to decrypt it once quantum
    computers are widely available. -/
def R4ddcc85c4bebc1c1 : Record AttackScenario :=
  { value :=
      { name := some "harvest now, decrypt later"
        actors := ["malicious actors"]
        steps :=
          [ "intercept and store data today",
            "decrypt the data in the future" ]
        targets := []
        aims := []
        condition := some "the decryption is intended for when quantum computers become widely available"
        source :=
          { place := "main text, review of recent research and publications"
            cited := [10]
            obtained := "stated by the paper as a possibility, with a citation" } }
    intake := W4414615355_intake }

/-- attackers could use quantum computers against banks and other critical
    infrastructure if the breaking of cryptography becomes widespread. -/
def Rb4578a094d25fbfd : Record AttackScenario :=
  { value :=
      { name := none
        actors := ["malicious actors, including hostile states or criminal enterprises"]
        steps := ["use quantum computers to attack the targets"]
        targets := ["banks", "other critical infrastructure"]
        aims :=
          [ "theft of data",
            "reputational harm",
            "destruction of client confidentiality" ]
        condition := some "if it becomes a mass phenomenon"
        source :=
          { place := "main text, passage on quantum computers as a threat to financial stability"
            cited := []
            obtained := "stated by the paper as a possibility, no citation attached to the sentence" } }
    intake := W4414615355_intake }

end Organum

import Organum.Core

namespace Organum

/-- how this file came in. -/
def arXiv_2611_34118_intake : Intake :=
  { source := "sha256:1b0e8eb4e397c071f158b3b7644c39d4ad80211ef3c7e12de62d53b7434f93f8", entered := "2026-12-23",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+5168c769bbf7", submitter := "organum-reader" }

/-- A Hermann–Mauguin space-group symbol of a crystal structure, as printed in a table. -/
inductive CrystalSpaceGroupSymbol where
  /-- space group F-43m -/
  | fFourBarThreeM
  /-- space group Fm-3m -/
  | fmThreeBarM
  /-- space group Pm-3m -/
  | pmThreeBarM
  /-- space group Fd-3m -/
  | fdThreeBarM
  /-- space group R3m -/
  | rThreeM
  /-- space group P-6m2 -/
  | pSixBarMTwo
  /-- space group P6_3mc -/
  | pSixSubThreeMC
  deriving DecidableEq, Repr

/-- One row of a table of first-principles zone-center optical phonons and occupied-manifold
    quantum-metric gain of a two-atom crystal structure. Computed in this paper with VASP,
    projector augmented-wave datasets and the PBEsol functional. The frequency is the lowest
    zone-center optical frequency without the nonanalytic correction (the TO frequency for
    cubic crystals; for trigonal and hexagonal structures the mode transverse for q → 0 along
    the c axis). The metric gain is ΔG = (Tr G − Σ_κ Tr G_κ^ion)/N_ion, the signed trace of the
    occupied-manifold quantum metric (Wannier90 invariant spread, spinor spread halved) minus
    the isolated-ion spreads (nominal shell occupations, fixed PBEsol reference orbitals in a
    20 Å cubic cell), per atom. Nominal charges are assigned with pymatgen. -/
structure TwoAtomPhononMetricEntry where
  /-- chemical formula -/
  formula : String
  /-- space group of the structure -/
  spaceGroup : CrystalSpaceGroupSymbol
  /-- valency V: magnitude of the nominal charge; elemental group-IV structures are given V = 4 -/
  valency : Nat
  /-- coordination number N_nn -/
  coordination : Nat
  /-- ΔG, in Å² per atom -/
  metricGainA2PerAtom : Rat
  /-- ω_TO, in THz -/
  toFrequencyTHz : Rat
  /-- ω_TO (μ/m₀)^{1/2}, in THz, with μ the reduced mass and m₀ the atomic mass unit -/
  massScaledTOFrequencyTHz : Rat

/-- Supplemental table entry: AgBr, fFourBarThreeM. -/
def Rcf752776734db658 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AgBr", .fFourBarThreeM, 1, 4, 0.84, 3.61, 24.47⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AgI, fFourBarThreeM, first listing. -/
def R90b1e171c773ee32 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AgI", .fFourBarThreeM, 1, 4, 1.06, 3.33, 25.40⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AgI, fFourBarThreeM, second listing. -/
def R44b07d0b1147ae74 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AgI", .fFourBarThreeM, 1, 4, 1.07, 3.29, 25.12⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CuBr, fFourBarThreeM. -/
def R6effbd846895aa2d : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CuBr", .fFourBarThreeM, 1, 4, 0.82, 4.58, 27.27⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CuCl, fFourBarThreeM. -/
def Ra0f13270bd544d22 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CuCl", .fFourBarThreeM, 1, 4, 0.63, 5.08, 24.22⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AgBr, fmThreeBarM. -/
def R84b050f44d0d0d36 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AgBr", .fmThreeBarM, 1, 6, 1.06, 2.83, 19.18⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AgCl, fmThreeBarM. -/
def Rf89347e14d5ac7b6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AgCl", .fmThreeBarM, 1, 6, 0.83, 3.93, 20.29⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AgI, fmThreeBarM. -/
def Rf2a60ef518462433 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AgI", .fmThreeBarM, 1, 6, 1.46, 2.23, 17.06⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsBr, fmThreeBarM. -/
def R7af6faee1d898ef7 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsBr", .fmThreeBarM, 1, 6, 0.57, 2.40, 16.94⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsCl, fmThreeBarM. -/
def R1a770fd4ebb34d6a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsCl", .fmThreeBarM, 1, 6, 0.50, 3.31, 17.51⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsF, fmThreeBarM. -/
def R2f8b787dbcfcb2e3 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsF", .fmThreeBarM, 1, 6, 0.36, 4.53, 18.48⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsH, fmThreeBarM. -/
def R85b8ef556997fb78 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsH", .fmThreeBarM, 1, 6, 0.50, 13.41, 13.41⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsI, fmThreeBarM. -/
def Rc837393660f6b89d : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsI", .fmThreeBarM, 1, 6, 0.69, 1.96, 15.78⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KBr, fmThreeBarM. -/
def R08f0b7a4d8423c05 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KBr", .fmThreeBarM, 1, 6, 0.46, 3.51, 17.98⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KCl, fmThreeBarM. -/
def Rfba1ad94f2a8a721 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KCl", .fmThreeBarM, 1, 6, 0.37, 4.74, 20.46⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KF, fmThreeBarM. -/
def R8587945648bc4b26 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KF", .fmThreeBarM, 1, 6, 0.25, 6.92, 24.73⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KH, fmThreeBarM. -/
def Rabdaf4b10f529b45 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KH", .fmThreeBarM, 1, 6, 0.30, 15.55, 15.42⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KI, fmThreeBarM. -/
def Rd4c639c8bb651db1 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KI", .fmThreeBarM, 1, 6, 0.56, 3.02, 16.51⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: LiBr, fmThreeBarM. -/
def R58887c6b966ab27e : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"LiBr", .fmThreeBarM, 1, 6, 0.44, 5.33, 13.46⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: LiCl, fmThreeBarM. -/
def Rc980cea19a1b9640 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"LiCl", .fmThreeBarM, 1, 6, 0.33, 6.21, 14.97⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: LiF, fmThreeBarM. -/
def R49d2df25549af984 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"LiF", .fmThreeBarM, 1, 6, 0.16, 9.61, 21.66⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: LiH, fmThreeBarM. -/
def R40cb599ff9018772 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"LiH", .fmThreeBarM, 1, 6, 0.20, 18.95, 17.78⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: LiI, fmThreeBarM. -/
def R90c887514b596a11 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"LiI", .fmThreeBarM, 1, 6, 0.64, 4.84, 12.42⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: NaBr, fmThreeBarM. -/
def Re281b4ae00170387 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"NaBr", .fmThreeBarM, 1, 6, 0.41, 4.38, 18.51⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: NaCl, fmThreeBarM. -/
def Rcfe88733b367827a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"NaCl", .fmThreeBarM, 1, 6, 0.31, 5.92, 22.11⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: NaF, fmThreeBarM. -/
def Ref49f7533a4b8a74 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"NaF", .fmThreeBarM, 1, 6, 0.17, 9.42, 30.39⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: NaH, fmThreeBarM. -/
def Re9149182e28bd521 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"NaH", .fmThreeBarM, 1, 6, 0.22, 19.05, 18.72⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: NaI, fmThreeBarM. -/
def R0a16bfa19c575d3d : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"NaI", .fmThreeBarM, 1, 6, 0.56, 3.96, 17.48⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbBr, fmThreeBarM. -/
def Rade4e134bb41bdd2 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbBr", .fmThreeBarM, 1, 6, 0.50, 2.80, 18.00⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbCl, fmThreeBarM. -/
def R30e0d962f7e0d4b7 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbCl", .fmThreeBarM, 1, 6, 0.41, 3.81, 19.10⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbF, fmThreeBarM. -/
def R7a94679743e8ed39 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbF", .fmThreeBarM, 1, 6, 0.29, 5.73, 22.58⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbH, fmThreeBarM. -/
def R2c29e112cf186ad5 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbH", .fmThreeBarM, 1, 6, 0.37, 14.37, 14.35⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbI, fmThreeBarM. -/
def R3f9fee03a509d344 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbI", .fmThreeBarM, 1, 6, 0.60, 2.31, 16.52⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: TlBr, fmThreeBarM. -/
def Ra0980a781da8f1e6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"TlBr", .fmThreeBarM, 1, 6, 1.20, 2.00, 15.12⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: TlCl, fmThreeBarM. -/
def Rdabca64d12fe3854 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"TlCl", .fmThreeBarM, 1, 6, 0.93, 2.55, 14.00⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: TlI, fmThreeBarM. -/
def R065eecd321a7d7f2 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"TlI", .fmThreeBarM, 1, 6, 1.54, 1.83, 16.22⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsBr, pmThreeBarM. -/
def R82fa840576b1dd31 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsBr", .pmThreeBarM, 1, 8, 0.60, 2.29, 16.20⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsCl, pmThreeBarM. -/
def R708c062ab661356d : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsCl", .pmThreeBarM, 1, 8, 0.50, 3.18, 16.84⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsH, pmThreeBarM. -/
def Rd2162c238aac2d6d : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsH", .pmThreeBarM, 1, 8, 0.53, 11.97, 11.97⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CsI, pmThreeBarM. -/
def R0c0407da1f0b84c2 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CsI", .pmThreeBarM, 1, 8, 0.69, 1.82, 14.64⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KBr, pmThreeBarM. -/
def R0675fcf74d169fb7 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KBr", .pmThreeBarM, 1, 8, 0.46, 2.75, 14.10⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KCl, pmThreeBarM. -/
def Rab8c996bf88f3ff6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KCl", .pmThreeBarM, 1, 8, 0.38, 3.93, 16.96⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KF, pmThreeBarM. -/
def Rb4d05715515c327e : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KF", .pmThreeBarM, 1, 8, 0.25, 6.01, 21.47⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: KI, pmThreeBarM. -/
def Rd95516b1ffa15f04 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"KI", .pmThreeBarM, 1, 8, 0.60, 2.41, 13.18⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbBr, pmThreeBarM. -/
def R35a96da7e8a0cdcf : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbBr", .pmThreeBarM, 1, 8, 0.50, 2.44, 15.67⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbCl, pmThreeBarM. -/
def Rba7221b0e6d8898a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbCl", .pmThreeBarM, 1, 8, 0.42, 3.47, 17.38⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbF, pmThreeBarM. -/
def R130e11f5ca5657e7 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbF", .pmThreeBarM, 1, 8, 0.29, 5.13, 20.23⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: RbI, pmThreeBarM. -/
def Rd6699938ca7ee985 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"RbI", .pmThreeBarM, 1, 8, 0.64, 1.94, 13.85⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: TlBr, pmThreeBarM. -/
def R7ccc034c754dd9ab : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"TlBr", .pmThreeBarM, 1, 8, 1.21, 1.51, 11.46⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: TlCl, pmThreeBarM. -/
def R63b9ea4843685b91 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"TlCl", .pmThreeBarM, 1, 8, 0.97, 1.76, 9.69⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: TlI, pmThreeBarM. -/
def R5a0f4dd315585671 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"TlI", .pmThreeBarM, 1, 8, 1.47, 1.06, 9.34⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BeO, fFourBarThreeM. -/
def Rbff170f038d9583f : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BeO", .fFourBarThreeM, 2, 4, 0.27, 22.42, 53.84⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BeS, fFourBarThreeM. -/
def R660d0ff1468a4a08 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BeS", .fFourBarThreeM, 2, 4, 0.55, 17.39, 46.13⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BeSe, fFourBarThreeM. -/
def R47026ec682046ba3 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BeSe", .fFourBarThreeM, 2, 4, 0.68, 15.15, 43.10⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BeTe, fFourBarThreeM. -/
def R3034e7a735859673 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BeTe", .fFourBarThreeM, 2, 4, 0.91, 13.99, 40.60⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CaSe, fFourBarThreeM. -/
def Rb1023b357f0b3cf0 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CaSe", .fFourBarThreeM, 2, 4, 0.97, 6.03, 31.07⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CdS, fFourBarThreeM. -/
def R3c2bc8b7d9e85421 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CdS", .fFourBarThreeM, 2, 4, 0.78, 7.21, 36.03⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CdSe, fFourBarThreeM. -/
def R8c7aaa50549dd343 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CdSe", .fFourBarThreeM, 2, 4, 1.40, 5.14, 34.98⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CdTe, fFourBarThreeM. -/
def R2ca39bd07c7fd359 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CdTe", .fFourBarThreeM, 2, 4, 1.70, 4.36, 33.71⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgS, fFourBarThreeM. -/
def R152288e39fc42f50 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgS", .fFourBarThreeM, 2, 4, 0.70, 10.04, 37.31⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgSe, fFourBarThreeM. -/
def R80d7e4cdefef4274 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgSe", .fFourBarThreeM, 2, 4, 0.86, 8.12, 35.00⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgTe, fFourBarThreeM. -/
def R460472f06ab6bf03 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgTe", .fFourBarThreeM, 2, 4, 1.10, 7.10, 32.07⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ZnO, fFourBarThreeM. -/
def Rc3913afa7b07e0d8 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ZnO", .fFourBarThreeM, 2, 4, 0.63, 12.29, 44.08⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ZnS, fFourBarThreeM. -/
def Rc534175eddc4e007 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ZnS", .fFourBarThreeM, 2, 4, 0.92, 8.50, 39.43⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ZnSe, fFourBarThreeM. -/
def R50451a14ccf1f680 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ZnSe", .fFourBarThreeM, 2, 4, 1.14, 6.40, 38.30⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ZnTe, fFourBarThreeM. -/
def R4a507b3ff661334a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ZnTe", .fFourBarThreeM, 2, 4, 1.44, 5.35, 35.21⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BaO, fmThreeBarM. -/
def R1f744079ba2b858a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BaO", .fmThreeBarM, 2, 6, 1.00, 3.49, 13.22⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BaS, fmThreeBarM. -/
def Rd1be8848c6de69b2 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BaS", .fmThreeBarM, 2, 6, 1.28, 4.54, 23.15⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BaSe, fmThreeBarM. -/
def R62176833a632bcf2 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BaSe", .fmThreeBarM, 2, 6, 1.44, 3.32, 23.49⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BaTe, fmThreeBarM. -/
def R07b5c3ae138288ec : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BaTe", .fmThreeBarM, 2, 6, 1.63, 2.89, 23.54⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BeO, fmThreeBarM. -/
def R4a0e8fdca94bdb60 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BeO", .fmThreeBarM, 2, 6, 0.31, 6.62, 15.90⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CaO, fmThreeBarM. -/
def R41ff2b23b7b80351 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CaO", .fmThreeBarM, 2, 6, 0.67, 8.92, 30.15⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CaS, fmThreeBarM. -/
def R159f1220511c091a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CaS", .fmThreeBarM, 2, 6, 0.94, 7.07, 29.86⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CaSe, fmThreeBarM. -/
def Rf3bda00b31f66df9 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CaSe", .fmThreeBarM, 2, 6, 1.09, 5.49, 28.32⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: CaTe, fmThreeBarM. -/
def R4667568896e10ff3 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"CaTe", .fmThreeBarM, 2, 6, 1.31, 4.90, 27.07⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GeTe, rThreeM. -/
def Rc5699f2b25dd67f2 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GeTe", .rThreeM, 2, 6, 4.37, 2.44, 16.62⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgO, fmThreeBarM. -/
def R676a69db04a55957 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgO", .fmThreeBarM, 2, 6, 0.40, 12.64, 39.25⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgO, pSixBarMTwo. -/
def Rbc893ab0d5f6af51 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgO", .pSixBarMTwo, 2, 6, 0.44, 10.74, 33.37⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgS, fmThreeBarM. -/
def R63c50da7efc75df6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgS", .fmThreeBarM, 2, 6, 0.80, 7.49, 27.86⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgSe, fmThreeBarM. -/
def R2d0ab05596d4d1b6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgSe", .fmThreeBarM, 2, 6, 1.05, 5.83, 25.15⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: MgTe, fmThreeBarM. -/
def R0686cab8f2535b0e : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"MgTe", .fmThreeBarM, 2, 6, 1.52, 4.74, 21.43⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: PbS, fmThreeBarM. -/
def R005fdb95847f0c44 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"PbS", .fmThreeBarM, 2, 6, 2.79, 2.70, 14.24⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: PbSe, fmThreeBarM. -/
def R62272db990cb771f : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"PbSe", .fmThreeBarM, 2, 6, 3.26, 1.89, 14.26⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: PbTe, fmThreeBarM. -/
def R6f597940ee04ba89 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"PbTe", .fmThreeBarM, 2, 6, 4.11, 1.51, 13.45⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SnTe, fmThreeBarM. -/
def R6b535a75adf4944f : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SnTe", .fmThreeBarM, 2, 6, 4.98, 1.44, 11.27⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SrO, fmThreeBarM. -/
def R658d15fcce3ea688 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SrO", .fmThreeBarM, 2, 6, 0.78, 6.73, 24.74⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SrS, fmThreeBarM. -/
def R47fbf6155ba980c5 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SrS", .fmThreeBarM, 2, 6, 1.04, 5.70, 27.62⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SrSe, fmThreeBarM. -/
def R5b6afdac1bddbb4f : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SrSe", .fmThreeBarM, 2, 6, 1.16, 4.16, 26.79⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SrTe, fmThreeBarM. -/
def R4d1f69acdb30c3dd : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SrTe", .fmThreeBarM, 2, 6, 1.39, 3.61, 26.03⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: YbS, fmThreeBarM. -/
def Ra65a39c6675eafc8 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"YbS", .fmThreeBarM, 2, 6, 0.97, 6.19, 32.19⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: YbTe, fmThreeBarM. -/
def R863b6eafc2532879 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"YbTe", .fmThreeBarM, 2, 6, 1.35, 3.40, 29.15⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ZnO, fmThreeBarM. -/
def R1da9a2ebd6c21c1a : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ZnO", .fmThreeBarM, 2, 6, 0.64, 8.03, 28.80⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BaTe, pmThreeBarM. -/
def Rc11de2ee466eef0d : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BaTe", .pmThreeBarM, 2, 8, 1.80, 2.12, 17.23⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AlAs, fFourBarThreeM. -/
def R0601fce5589f4cb4 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AlAs", .fFourBarThreeM, 3, 4, 1.34, 10.49, 46.70⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AlN, fFourBarThreeM. -/
def R5212c6d173c61a44 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AlN", .fFourBarThreeM, 3, 4, 0.61, 19.82, 60.18⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AlP, fFourBarThreeM. -/
def Rdfb1f6f7832f19bf : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AlP", .fFourBarThreeM, 3, 4, 1.13, 12.90, 49.00⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AlSb, fFourBarThreeM. -/
def R1943982f38a6184f : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AlSb", .fFourBarThreeM, 3, 4, 1.69, 9.24, 43.42⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BAs, fFourBarThreeM. -/
def R27445e1c23382da1 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BAs", .fFourBarThreeM, 3, 4, 0.50, 20.61, 63.35⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BN, fFourBarThreeM. -/
def R59579373668adc93 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BN", .fFourBarThreeM, 3, 4, 0.27, 31.87, 78.72⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: BP, fFourBarThreeM. -/
def Re3e99d8eecaaa485 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"BP", .fFourBarThreeM, 3, 4, 0.41, 24.08, 68.16⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GaAs, fFourBarThreeM. -/
def R3bcc48a0620c4f74 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GaAs", .fFourBarThreeM, 3, 4, 1.75, 7.85, 47.16⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GaN, pSixSubThreeMC. -/
def Rf84ff725e3c97571 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GaN", .pSixSubThreeMC, 3, 4, 0.80, 4.05, 13.83⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GaN, fFourBarThreeM. -/
def Rbb74590a0149fa12 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GaN", .fFourBarThreeM, 3, 4, 0.83, 16.30, 55.67⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GaP, fFourBarThreeM. -/
def Rb79e92f27538603e : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GaP", .fFourBarThreeM, 3, 4, 1.46, 10.65, 49.34⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: PrN, fFourBarThreeM. -/
def R93d4a026c5d154d7 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"PrN", .fFourBarThreeM, 3, 4, 1.99, 12.33, 44.00⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ScN, fFourBarThreeM. -/
def R0b66ea3e9273ccc6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ScN", .fFourBarThreeM, 3, 4, 1.18, 15.53, 50.75⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: ScP, fFourBarThreeM. -/
def R73b3a3ba8b982bb7 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"ScP", .fFourBarThreeM, 3, 4, 1.46, 9.65, 41.33⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: AlN, fmThreeBarM. -/
def Rb7b3c80e7ffcb1bb : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"AlN", .fmThreeBarM, 3, 6, 0.58, 14.61, 44.37⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GaN, fmThreeBarM. -/
def R7692a559bbd1d3cc : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GaN", .fmThreeBarM, 3, 6, 1.00, 7.91, 27.02⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: C, fdThreeBarM. -/
def R056c6c53f0de4a63 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"C", .fdThreeBarM, 4, 4, -0.09, 39.22, 96.10⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: Ge, fdThreeBarM. -/
def R251cc3d28ebbf832 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"Ge", .fdThreeBarM, 4, 4, 2.04, 8.24, 49.63⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: GeC, fFourBarThreeM. -/
def Rf8df1641a3d95f2f : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"GeC", .fFourBarThreeM, 4, 4, 0.99, 19.69, 63.20⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: Si, fdThreeBarM. -/
def R018bee1b7c4caf37 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"Si", .fdThreeBarM, 4, 4, 1.08, 15.08, 56.51⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SiC, fFourBarThreeM. -/
def R1008746cc83a9d6c : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SiC", .fFourBarThreeM, 4, 4, 0.69, 23.47, 68.09⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SiGe, fFourBarThreeM. -/
def Rd072829f3a4ca852 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SiGe", .fFourBarThreeM, 4, 4, 1.30, 12.12, 54.55⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SiSn, fFourBarThreeM. -/
def Rafe1a76aca4905f6 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SiSn", .fFourBarThreeM, 4, 4, 2.11, 10.26, 48.89⟩, intake := arXiv_2611_34118_intake }
/-- Supplemental table entry: SnC, fFourBarThreeM. -/
def R1d0b6c6575f1e055 : Record TwoAtomPhononMetricEntry :=
  { value := ⟨"SnC", .fFourBarThreeM, 4, 4, 1.55, 16.57, 54.74⟩, intake := arXiv_2611_34118_intake }

/-- The supplemental-table entries of computed two-atom structures, in table order. -/
def arXiv_2611_34118_tableEntries : List (Record TwoAtomPhononMetricEntry) :=
  [Rcf752776734db658, R90b1e171c773ee32, R44b07d0b1147ae74, R6effbd846895aa2d, Ra0f13270bd544d22,
   R84b050f44d0d0d36, Rf89347e14d5ac7b6, Rf2a60ef518462433, R7af6faee1d898ef7, R1a770fd4ebb34d6a,
   R2f8b787dbcfcb2e3, R85b8ef556997fb78, Rc837393660f6b89d, R08f0b7a4d8423c05, Rfba1ad94f2a8a721,
   R8587945648bc4b26, Rabdaf4b10f529b45, Rd4c639c8bb651db1, R58887c6b966ab27e, Rc980cea19a1b9640,
   R49d2df25549af984, R40cb599ff9018772, R90c887514b596a11, Re281b4ae00170387, Rcfe88733b367827a,
   Ref49f7533a4b8a74, Re9149182e28bd521, R0a16bfa19c575d3d, Rade4e134bb41bdd2, R30e0d962f7e0d4b7,
   R7a94679743e8ed39, R2c29e112cf186ad5, R3f9fee03a509d344, Ra0980a781da8f1e6, Rdabca64d12fe3854,
   R065eecd321a7d7f2, R82fa840576b1dd31, R708c062ab661356d, Rd2162c238aac2d6d, R0c0407da1f0b84c2,
   R0675fcf74d169fb7, Rab8c996bf88f3ff6, Rb4d05715515c327e, Rd95516b1ffa15f04, R35a96da7e8a0cdcf,
   Rba7221b0e6d8898a, R130e11f5ca5657e7, Rd6699938ca7ee985, R7ccc034c754dd9ab, R63b9ea4843685b91,
   R5a0f4dd315585671, Rbff170f038d9583f, R660d0ff1468a4a08, R47026ec682046ba3, R3034e7a735859673,
   Rb1023b357f0b3cf0, R3c2bc8b7d9e85421, R8c7aaa50549dd343, R2ca39bd07c7fd359, R152288e39fc42f50,
   R80d7e4cdefef4274, R460472f06ab6bf03, Rc3913afa7b07e0d8, Rc534175eddc4e007, R50451a14ccf1f680,
   R4a507b3ff661334a, R1f744079ba2b858a, Rd1be8848c6de69b2, R62176833a632bcf2, R07b5c3ae138288ec,
   R4a0e8fdca94bdb60, R41ff2b23b7b80351, R159f1220511c091a, Rf3bda00b31f66df9, R4667568896e10ff3,
   Rc5699f2b25dd67f2, R676a69db04a55957, Rbc893ab0d5f6af51, R63c50da7efc75df6, R2d0ab05596d4d1b6,
   R0686cab8f2535b0e, R005fdb95847f0c44, R62272db990cb771f, R6f597940ee04ba89, R6b535a75adf4944f,
   R658d15fcce3ea688, R47fbf6155ba980c5, R5b6afdac1bddbb4f, R4d1f69acdb30c3dd, Ra65a39c6675eafc8,
   R863b6eafc2532879, R1da9a2ebd6c21c1a, Rc11de2ee466eef0d, R0601fce5589f4cb4, R5212c6d173c61a44,
   Rdfb1f6f7832f19bf, R1943982f38a6184f, R27445e1c23382da1, R59579373668adc93, Re3e99d8eecaaa485,
   R3bcc48a0620c4f74, Rf84ff725e3c97571, Rbb74590a0149fa12, Rb79e92f27538603e, R93d4a026c5d154d7,
   R0b66ea3e9273ccc6, R73b3a3ba8b982bb7, Rb7b3c80e7ffcb1bb, R7692a559bbd1d3cc, R056c6c53f0de4a63,
   R251cc3d28ebbf832, Rf8df1641a3d95f2f, R018bee1b7c4caf37, R1008746cc83a9d6c, Rd072829f3a4ca852,
   Rafe1a76aca4905f6, R1d0b6c6575f1e055]

/-- A ferroelectric compound whose computed path from its nonpolar reference structure to its
    minimum-energy polar structure is followed. -/
inductive PolarPathCompound where
  /-- GeTe (ionic reference Ge²⁺/Te²⁻, two-atom Wannier cell) -/
  | germaniumTelluride
  /-- LiBeSb (ionic reference Li⁺/Be²⁺/Sb³⁻, six-atom Wannier cell; lattice parameters vary along the path) -/
  | lithiumBerylliumAntimonide
  /-- BaTiO₃ (ionic reference Ba²⁺/Ti⁴⁺/O²⁻, five-atom Wannier cell) -/
  | bariumTitanate
  deriving DecidableEq, Repr

/-- A computed quantity followed along a polar-distortion path. -/
inductive PolarPathQuantity where
  /-- the signed metric gain ΔG per atom relative to the isolated-ion reference -/
  | metricGain
  /-- the squared frequency of the tracked polar zone-center TO mode (DFPT in VASP); negative denotes an imaginary frequency -/
  | toFrequencySquared
  /-- the localization of the representative Wannier bond orbital (from atomic initial guesses,
      the orbital of the same anion's p_z orbitals tracked along the path) -/
  | representativeOrbitalLocalization
  deriving DecidableEq, Repr

/-- The direction of change of a computed quantity along a path of structures, from the
    path's first structure to its last, as a text reports it in words. Differs from a numeric
    difference in holding only the reported direction. -/
inductive ReportedDirectionAlongPath where
  /-- the quantity becomes smaller -/
  | decreases
  /-- the quantity becomes larger -/
  | increases
  /-- the quantity is negative at the first structure and positive at the last -/
  | risesThroughZero
  deriving DecidableEq, Repr

/-- A reported change of one quantity along this paper's computed paths from the nonpolar
    reference structure to the minimum-energy polar structure, holding for each listed compound. -/
structure PolarPathTrend where
  /-- compounds for which the change is reported -/
  compounds : List PolarPathCompound
  /-- the quantity followed -/
  quantity  : PolarPathQuantity
  /-- its direction of change, nonpolar to polar -/
  direction : ReportedDirectionAlongPath

/-- Representative Wannier bond orbital becomes more localized from nonpolar to polar structure. -/
def Rc2879bcfee6acacb : Record PolarPathTrend :=
  { value := { compounds := [.germaniumTelluride, .lithiumBerylliumAntimonide, .bariumTitanate],
               quantity := .representativeOrbitalLocalization, direction := .increases },
    intake := arXiv_2611_34118_intake }

/-- Metric gain decreases along the polar-distortion paths. -/
def R9c9abd5dd4a6106c : Record PolarPathTrend :=
  { value := { compounds := [.germaniumTelluride, .lithiumBerylliumAntimonide, .bariumTitanate],
               quantity := .metricGain, direction := .decreases },
    intake := arXiv_2611_34118_intake }

/-- Squared TO frequency rises through zero along the polar-distortion paths. -/
def Ra8062aa4660fa496 : Record PolarPathTrend :=
  { value := { compounds := [.germaniumTelluride, .lithiumBerylliumAntimonide, .bariumTitanate],
               quantity := .toFrequencySquared, direction := .risesThroughZero },
    intake := arXiv_2611_34118_intake }

/-- A feature of a computed or cited hydrostatic-pressure scan of a crystal, as reported in words. -/
inductive HydrostaticScanFeature where
  /-- band inversion at the L point (a topological transition) induced by the pressure -/
  | bandInversionAtL
  /-- the calculated direct gap at L narrows to a minimum and then reopens -/
  | directGapAtLNarrowsToMinimumThenReopens
  /-- the L-point band characters (L6+ and L6-) exchange across the transition -/
  | lPointBandCharactersExchange
  /-- the metric gain ΔG increases sharply, accompanying the gap minimum -/
  | metricGainSharpIncrease
  /-- across the crossover ω_TO² shifts below the extrapolation of its low-pressure linear trend,
      coinciding with the increase of ΔG -/
  | toFrequencySquaredBelowLowPressureTrend
  deriving DecidableEq, Repr

/-- A reported feature of a hydrostatic-pressure scan of one crystal. -/
structure HydrostaticScanObservation where
  /-- chemical formula of the scanned crystal -/
  formula         : String
  /-- space group of the scanned crystal, one value for the whole scan (rocksalt is Fm-3m) -/
  spaceGroup      : CrystalSpaceGroupSymbol
  /-- the reported feature -/
  feature         : HydrostaticScanFeature
  /-- pressure in GPa near which the feature is reported, if the text gives one -/
  nearPressureGPa : Option Rat
  /-- how it was obtained and where it comes from -/
  provenance      : String

/-- Calculated direct gap at L of rocksalt PbSe narrows to a minimum and reopens near the stated pressure. -/
def Rd2aa29d0c73ccbb5 : Record HydrostaticScanObservation :=
  { value := { formula := "PbSe", spaceGroup := .fmThreeBarM,
               feature := .directGapAtLNarrowsToMinimumThenReopens, nearPressureGPa := some 2,
               provenance := "this paper: r2SCAN with spin-orbit coupling, rocksalt PbSe under hydrostatic pressure, read from the text's description of the scan" },
    intake := arXiv_2611_34118_intake }

/-- L-point band characters of rocksalt PbSe exchange across the pressure-induced transition. -/
def R093785938f9bbb20 : Record HydrostaticScanObservation :=
  { value := { formula := "PbSe", spaceGroup := .fmThreeBarM,
               feature := .lPointBandCharactersExchange, nearPressureGPa := none,
               provenance := "this paper: r2SCAN with spin-orbit coupling, rocksalt PbSe under hydrostatic pressure, band ordering as reported by Chen et al." },
    intake := arXiv_2611_34118_intake }

/-- Sharp increase of the metric gain of rocksalt PbSe accompanying the gap minimum. -/
def R0a53072fb153b43e : Record HydrostaticScanObservation :=
  { value := { formula := "PbSe", spaceGroup := .fmThreeBarM,
               feature := .metricGainSharpIncrease, nearPressureGPa := some 2,
               provenance := "this paper: r2SCAN with spin-orbit coupling, rocksalt PbSe under hydrostatic pressure, read from the text's description of the scan" },
    intake := arXiv_2611_34118_intake }

/-- Squared TO frequency of rocksalt PbSe falls below its extrapolated low-pressure trend across the crossover. -/
def Re6ab78066b837419 : Record HydrostaticScanObservation :=
  { value := { formula := "PbSe", spaceGroup := .fmThreeBarM,
               feature := .toFrequencySquaredBelowLowPressureTrend, nearPressureGPa := none,
               provenance := "this paper: r2SCAN with spin-orbit coupling, rocksalt PbSe under hydrostatic pressure; trend lines are linear fits on either side of the crossover excluding points near the gap minimum" },
    intake := arXiv_2611_34118_intake }

/-- Pressure-induced band inversion at L in rocksalt PbSe. -/
def R8574faa3a4d2899b : Record HydrostaticScanObservation :=
  { value := { formula := "PbSe", spaceGroup := .fmThreeBarM,
               feature := .bandInversionAtL, nearPressureGPa := none,
               provenance := "cited: Chen et al., hydrostatic pressure induces a topological transition through band inversion at L in rocksalt PbSe, as stated by this paper" },
    intake := arXiv_2611_34118_intake }

/-- Claim 2: First-principles calculations of more than a hundred compounds demonstrate that greater quantum metric generally accompanies softer phonons.
    The supported part: the paper's table of first-principles results holds more than one hundred
    entries (117), each a compound in a given space group with its computed metric gain and TO
    frequency; the paper itself counts these as structures. Read with compounds as distinct
    chemical formulas, the table holds 88.
    not stated: generally: the paper gives no correlation measure, statistical test or threshold for how general the within-group trend between larger ΔG and lower mass-scaled TO frequency must be. -/
theorem arXiv_2611_34118_claim_2 : 100 < arXiv_2611_34118_tableEntries.length := by
  decide

/-- Claim 3: In ferroelectric GeTe, LiBeSb, and BaTiO$_3$, polar distortion localizes the bonding orbitals, reduces quantum metric, and stabilizes the soft mode of the nonpolar structure.
    Along the computed paths from the nonpolar reference to the minimum-energy polar structure,
    for each of the three compounds the representative Wannier bond orbital becomes more
    localized, ΔG decreases, and ω_TO² rises through zero: negative (an imaginary, unstable soft
    mode) at the nonpolar structure and positive (stable) at the polar one. -/
theorem arXiv_2611_34118_claim_3 :
    PolarPathCompound.germaniumTelluride ∈ Rc2879bcfee6acacb.value.compounds ∧
    PolarPathCompound.lithiumBerylliumAntimonide ∈ Rc2879bcfee6acacb.value.compounds ∧
    PolarPathCompound.bariumTitanate ∈ Rc2879bcfee6acacb.value.compounds ∧
    Rc2879bcfee6acacb.value.quantity = .representativeOrbitalLocalization ∧
    Rc2879bcfee6acacb.value.direction = .increases ∧
    PolarPathCompound.germaniumTelluride ∈ R9c9abd5dd4a6106c.value.compounds ∧
    PolarPathCompound.lithiumBerylliumAntimonide ∈ R9c9abd5dd4a6106c.value.compounds ∧
    PolarPathCompound.bariumTitanate ∈ R9c9abd5dd4a6106c.value.compounds ∧
    R9c9abd5dd4a6106c.value.quantity = .metricGain ∧
    R9c9abd5dd4a6106c.value.direction = .decreases ∧
    PolarPathCompound.germaniumTelluride ∈ Ra8062aa4660fa496.value.compounds ∧
    PolarPathCompound.lithiumBerylliumAntimonide ∈ Ra8062aa4660fa496.value.compounds ∧
    PolarPathCompound.bariumTitanate ∈ Ra8062aa4660fa496.value.compounds ∧
    Ra8062aa4660fa496.value.quantity = .toFrequencySquared ∧
    Ra8062aa4660fa496.value.direction = .risesThroughZero := by
  decide

/-- Claim 4: In PbSe, pressure-induced band inversion is accompanied by an enhanced quantum metric and phonon softening without change in crystal symmetry and bonding.
    Band inversion at L (cited) with the computed gap closing and reopening and exchange of the
    L-point band characters; a sharp increase of ΔG; ω_TO² below its extrapolated low-pressure
    trend (softening relative to the compression trend); every observation is of the same
    rocksalt (Fm-3m) PbSe scan.
    not stated: bonding: the paper reports no bonding descriptor (Wannier bond orbitals, RD or RO) for PbSe along the pressure scan, so it gives no test that the bonding is unchanged. -/
theorem arXiv_2611_34118_claim_4 :
    R8574faa3a4d2899b.value.formula = "PbSe" ∧
    R8574faa3a4d2899b.value.feature = .bandInversionAtL ∧
    Rd2aa29d0c73ccbb5.value.formula = "PbSe" ∧
    Rd2aa29d0c73ccbb5.value.feature = .directGapAtLNarrowsToMinimumThenReopens ∧
    R093785938f9bbb20.value.formula = "PbSe" ∧
    R093785938f9bbb20.value.feature = .lPointBandCharactersExchange ∧
    R0a53072fb153b43e.value.formula = "PbSe" ∧
    R0a53072fb153b43e.value.feature = .metricGainSharpIncrease ∧
    Re6ab78066b837419.value.formula = "PbSe" ∧
    Re6ab78066b837419.value.feature = .toFrequencySquaredBelowLowPressureTrend ∧
    R8574faa3a4d2899b.value.spaceGroup = .fmThreeBarM ∧
    Rd2aa29d0c73ccbb5.value.spaceGroup = .fmThreeBarM ∧
    R093785938f9bbb20.value.spaceGroup = .fmThreeBarM ∧
    R0a53072fb153b43e.value.spaceGroup = .fmThreeBarM ∧
    Re6ab78066b837419.value.spaceGroup = .fmThreeBarM :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

end Organum

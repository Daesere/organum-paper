import Organum.Core

namespace Organum

/-- how this file came in. -/
def W4379031259_intake : Intake :=
  { source := "sha256:7c30d30f7e2434b7d02d917fa6283491715b1e95ac98a7c91ad1a77501a05712", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+8d33999d9099", submitter := "organum-reader" }

/-- The main key audit matter that an independent auditor's report on one set of
    financial statements discloses, as a source reports it. It holds the company,
    the financial statements audited, the report, the matter named, and how the
    source got it. -/
structure MainKeyAuditMatterReport where
  /-- the audited company, as named by the source -/
  company : String
  /-- the financial statements the report is on, as the source names them -/
  financialStatements : String
  /-- the report in which the matter is disclosed -/
  report : String
  /-- the main key audit matter disclosed, in the source's words -/
  mainKeyAuditMatter : String
  /-- how the source obtained this, in its words -/
  obtainedBy : String
  deriving Repr

/-- One share price of one listed company on one stated date, as a source reports it,
    in whole Indonesian rupiah (IDR) per share. `priceKind` gives which price of the day
    it is (closing, opening, ...) when the source says so, and is `none` when it does not. -/
structure ListedSharePriceIDR where
  /-- the listed company -/
  company : String
  /-- the date as the source states it -/
  dateAsStated : String
  /-- which price of the day; `none` when the source does not say -/
  priceKind : Option String
  /-- the price, IDR per share -/
  priceIDRPerShare : Nat
  /-- where the source says the price comes from -/
  obtainedFrom : String
  deriving Repr

/-- A word a source uses for how a price moved over a period when it prints no series. -/
inductive DescribedPriceMovement where
  /-- the source says the price fluctuated -/
  | fluctuated
  /-- the source says the price rose -/
  | rose
  /-- the source says the price fell -/
  | fell
  /-- the source says the price stayed the same -/
  | unchanged
  deriving Repr, DecidableEq

/-- A source's description, in words only, of how a company's share price moved over a
    stated period. The source gives no price series. `obtainedFrom` is `none` when the
    source does not say where the description comes from. -/
structure DescribedSharePriceMovement where
  /-- the listed company -/
  company : String
  /-- the period as the source states it -/
  periodAsStated : String
  /-- the word the source uses for the movement -/
  movement : DescribedPriceMovement
  /-- where the description comes from, if stated -/
  obtainedFrom : Option String
  deriving Repr

/-- The main key audit matter in the independent auditor's report on PT Bank Amar
    Indonesia Tbk's Q2 2022 financial statements, as this paper reports it. -/
def Rfed6db5fd3693f4e : Record MainKeyAuditMatterReport :=
  { value :=
      { company := "PT Bank Amar Indonesia Tbk",
        financialStatements := "financial statements of PT Bank Amar Indonesia Tbk Q2 of 2022",
        report := "independent auditor's report",
        mainKeyAuditMatter := "allowance for impairment losses on loans",
        obtainedBy := "data analysis of the financial statements" },
    intake := W4379031259_intake }

/-- PT Bank Amar Indonesia Tbk's share price at the end of the fourth quarter of 2021
    (December 30 2021), from IDX data, as this paper reports it. -/
def R717795028b7ec372 : Record ListedSharePriceIDR :=
  { value :=
      { company := "PT Bank Amar Indonesia Tbk",
        dateAsStated := "end of the fourth quarter of 2021 or December 30 2021",
        priceKind := none,
        priceIDRPerShare := 388,
        obtainedFrom := "Indonesia Stock Exchange (IDX)" },
    intake := W4379031259_intake }

/-- PT Bank Amar Indonesia Tbk's share price on June 30 2022, from IDX data, as this
    paper reports it. -/
def R823525391e6be8a8 : Record ListedSharePriceIDR :=
  { value :=
      { company := "PT Bank Amar Indonesia Tbk",
        dateAsStated := "June 30 2022",
        priceKind := none,
        priceIDRPerShare := 302,
        obtainedFrom := "Indonesia Stock Exchange (IDX)" },
    intake := W4379031259_intake }

/-- The paper's description in words of PT Bank Amar Indonesia Tbk's share price from
    October to the end of November 2022, after the Q2 audited report was published:
    it fluctuated. The paper prints no series and does not say where this description
    comes from. -/
def Rcd2ea9b7f72f0726 : Record DescribedSharePriceMovement :=
  { value :=
      { company := "PT Bank Amar Indonesia Tbk",
        periodAsStated := "October to the end of November 2022 (after publishing the Q2 audited financial report)",
        movement := DescribedPriceMovement.fluctuated,
        obtainedFrom := none },
    intake := W4379031259_intake }

/-- Claim 1: Based on the results of data analysis of the financial statements of PT Bank Amar Indonesia Tbk Q2 of 2022, in the independent auditor's report, the main audit item disclosed is the allowance for impairment losses on loans. -/
theorem W4379031259_claim_1 :
    Rfed6db5fd3693f4e.value.mainKeyAuditMatter = "allowance for impairment losses on loans" :=
  rfl

/-- Claim 2: Based on data obtained from the Indonesia Stock Exchange (IDX), the share price per share at the end of the fourth quarter of 2021 and the share price on June 30, 2022, has fluctuated.
    Proved: the two recorded IDX prices differ.
    not stated: fluctuated: the paper reports only two prices for these dates and gives no test of fluctuation (a rise and a fall) for them; two points can show a change but not a fluctuation. -/
theorem W4379031259_claim_2 :
    R717795028b7ec372.value.priceIDRPerShare ≠ R823525391e6be8a8.value.priceIDRPerShare := by
  decide

end Organum

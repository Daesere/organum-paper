import Organum.Core
import Organum.W4323670390

namespace Organum

/-- how this file came in. -/
def W7220573819_intake : Intake :=
  { source := "sha256:9452cfd790068fddbb34e8a37d4e96aff86a455d6db7aaa4da9f56d41b28b3d3", entered := "2026-12-21",
    route := "formaliser:claude-opus-5-5+ed12ada8dd93+organum@v0.2.0+4db4e3623195", submitter := "organum-reader" }

/-- The part of a questionnaire on prebiotic and probiotic food intake that an item belongs to.
    `prebiotic`: foods listed as containing prebiotics. `probiotic`: foods listed as containing
    live probiotics. No library word classifies food items this way. -/
inductive BioticFoodGroup where
  /-- an item of the prebiotic-food part. -/
  | prebiotic
  /-- an item of the probiotic-food part. -/
  | probiotic
  deriving DecidableEq, Repr

/-- The reference method a dietary questionnaire is compared with in a relative validity study. -/
inductive IntakeReferenceMethod where
  /-- a food record kept by the participant over three days. -/
  | threeDayFoodRecord
  deriving DecidableEq, Repr

/-- A p value as a paper prints it. `exact` is a printed value. `below` is printed only as an
    upper bound (for example "<0.01"): the p value lies below `bound`. It differs from the
    library's `PrintedValue`, which keeps any numeral, in that it says whether the figure is the
    p value itself or only a bound on it. -/
inductive ReportedPValue where
  /-- the p value as printed. -/
  | exact (v : Rat)
  /-- the p value is printed only as lying below this bound. -/
  | below (bound : Rat)
  deriving DecidableEq, Repr

/-- The printed figure shows the p value is below `a`: an exact value below `a`, or a bound
    at or below `a`. -/
def ReportedPValue.establishedBelow : ReportedPValue → Rat → Bool
  | .exact v, a => decide (v < a)
  | .below b, a => !decide (a < b)

/-- The printed figure shows the p value is above `a`. A figure printed only as an upper bound
    never shows this. -/
def ReportedPValue.establishedAbove : ReportedPValue → Rat → Bool
  | .exact v, a => decide (a < v)
  | .below _, _ => false

/-- The item-level content validity index (I-CVI) of one questionnaire item, from an expert
    panel, before and after the questionnaire was revised. The I-CVI is the share of experts
    who rate the item relevant. No library word covers content validity indices. -/
structure ItemContentValidityIndex where
  /-- the questionnaire. -/
  instrument : String
  /-- the item's number in the paper's item list (the same numbering in every table). -/
  itemNumber : Nat
  /-- the part of the questionnaire the item belongs to. -/
  group : BioticFoodGroup
  /-- the experts and the rating rule. -/
  panel : String
  /-- I-CVI in the first version. -/
  beforeRevision : Rat
  /-- I-CVI in the revised version. -/
  afterRevision : Rat
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The scale-level content validity index (S-CVI) of a whole questionnaire, before and after
    revision: the number of items the experts agree on divided by the number of items. It
    differs from `ItemContentValidityIndex`, which is for one item. -/
structure ScaleContentValidityIndex where
  /-- the questionnaire. -/
  instrument : String
  /-- the experts and the rating rule. -/
  panel : String
  /-- how the index is computed. -/
  method : String
  /-- S-CVI of the first version. -/
  beforeRevision : Rat
  /-- S-CVI of the revised version. -/
  afterRevision : Rat
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The test-retest agreement of one questionnaire item: a correlation coefficient between the
    answers of the same participants at two administrations, with its p value. -/
structure ItemTestRetestCorrelation where
  /-- the questionnaire. -/
  instrument : String
  /-- the item's number in the paper's item list. -/
  itemNumber : Nat
  /-- the part of the questionnaire the item belongs to. -/
  group : BioticFoodGroup
  /-- the participants and the design. -/
  design : String
  /-- the coefficient and test used. -/
  method : String
  /-- the printed correlation coefficient. -/
  coefficient : Rat
  /-- the printed p value. -/
  pValue : ReportedPValue
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- A paired comparison of intake measured by a questionnaire and by a reference method in the
    same participants: the printed medians and 25th and 75th percentiles of each method, and the
    p value of the paired test. Values are kept as `PrintedValue`. -/
structure PairedIntakeComparison where
  /-- the questionnaire. -/
  instrument : String
  /-- the reference method. -/
  reference : IntakeReferenceMethod
  /-- the food group whose intake is compared. -/
  group : BioticFoodGroup
  /-- the participants. -/
  participants : String
  /-- the unit of intake. -/
  unit : String
  /-- questionnaire median. -/
  instrumentMedian : PrintedValue
  /-- questionnaire 25th percentile. -/
  instrumentLowerQuartile : PrintedValue
  /-- questionnaire 75th percentile. -/
  instrumentUpperQuartile : PrintedValue
  /-- reference median. -/
  referenceMedian : PrintedValue
  /-- reference 25th percentile. -/
  referenceLowerQuartile : PrintedValue
  /-- reference 75th percentile. -/
  referenceUpperQuartile : PrintedValue
  /-- a note on how a figure is printed, when needed. -/
  printedNote : Option String
  /-- the paired test. -/
  test : String
  /-- the printed p value. -/
  pValue : ReportedPValue
  /-- where in the paper the figures sit. -/
  placement : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The participants of a questionnaire validation study. -/
structure ValidationSample where
  /-- who the participants are. -/
  description : String
  /-- number of participants. -/
  participantCount : Nat
  /-- lowest age in years. -/
  minimumAge : Nat
  /-- highest age in years. -/
  maximumAge : Nat
  /-- the assessments they took part in. -/
  assessments : String
  /-- where the figures come from. -/
  source : String
  deriving Repr

/-- The cut-off the paper applies to content validity indices: a value at or above it is
    acceptable (the paper cites Polit and Beck for the scale-level cut-off). -/
def contentValidityAcceptanceCutoff : Rat := 0.8

/-- The significance level the paper fixes for its tests: p below it is significant. -/
def semiFFQSignificanceLevel : Rat := 0.05

/-- the questionnaire's description. -/
private def ffqText : String :=
  "semi-quantitative food frequency questionnaire on intake of foods containing prebiotics or probiotics over the past month, nine frequency categories, developed for Thai adults; revised version after expert review"

/-- the expert panel and rating rule. -/
private def panelText : String :=
  "content experts in food and nutrition, food science, pharmacy, internal medicine and public health; each rated each item as not relevant, somewhat relevant, quite relevant or highly relevant; quite or highly relevant counts as agreement; I-CVI is the number of agreeing experts divided by the number of experts"

/-- the source text. -/
private def srcText : String := "this paper, measured by the authors"

/-- the value of one item's I-CVI row. -/
private def cviItem (n : Nat) (g : BioticFoodGroup) (b a : Rat) : ItemContentValidityIndex :=
  { instrument := ffqText, itemNumber := n, group := g, panel := panelText,
    beforeRevision := b, afterRevision := a,
    placement := "content validity index table, row of this item, columns before and after revision",
    source := srcText }

/-- the value of one item's test-retest row. -/
private def retestItem (n : Nat) (g : BioticFoodGroup) (c bound : Rat) : ItemTestRetestCorrelation :=
  { instrument := ffqText, itemNumber := n, group := g,
    design := "the revised questionnaire answered twice by the same Thai adult participants, one to two weeks apart; daily intake of the item from each administration",
    method := "Spearman's correlation coefficient between the two administrations; p value from Spearman's correlation",
    coefficient := c, pValue := .below bound,
    placement := "test-retest Spearman correlation table, row of this item",
    source := srcText }

/-- Item 1 (cereals). -/
def Re0cd0089cfb663d1 : Record ItemContentValidityIndex :=
  { value := cviItem 1 .prebiotic 0.8 1.0, intake := W7220573819_intake }
/-- Item 2 (dried legumes). -/
def Rb31b6d0d4016a7ca : Record ItemContentValidityIndex :=
  { value := cviItem 2 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 3 (nuts). -/
def R2056c5462f03463a : Record ItemContentValidityIndex :=
  { value := cviItem 3 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 4 (onions, shallots). -/
def R944594c94a389b03 : Record ItemContentValidityIndex :=
  { value := cviItem 4 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 5 (garlic). -/
def R80a882abf3777b01 : Record ItemContentValidityIndex :=
  { value := cviItem 5 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 6 (spring onion). -/
def Re5080c5b524222ab : Record ItemContentValidityIndex :=
  { value := cviItem 6 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 7 (eggplant). -/
def R65b4b4628251467b : Record ItemContentValidityIndex :=
  { value := cviItem 7 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 8 (carrot, cucumber). -/
def R28f65c3a95386810 : Record ItemContentValidityIndex :=
  { value := cviItem 8 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 9 (broccoli, Chinese kale, morning glory). -/
def R72777b16d7b1fd25 : Record ItemContentValidityIndex :=
  { value := cviItem 9 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 10 (bitter gourd). -/
def R3157111edfef7975 : Record ItemContentValidityIndex :=
  { value := cviItem 10 .prebiotic 0.8 0.8, intake := W7220573819_intake }
/-- Item 11 (cabbage, cauliflower, Chinese cabbage). -/
def Rfbe21f69c9956ec5 : Record ItemContentValidityIndex :=
  { value := cviItem 11 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 12 (bean sprouts, yardlong bean). -/
def Rf4d7626f8f4af7a8 : Record ItemContentValidityIndex :=
  { value := cviItem 12 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 13 (mushrooms). -/
def R753a2694a13c8056 : Record ItemContentValidityIndex :=
  { value := cviItem 13 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 14 (watermelon). -/
def R60067d7f3e070d7a : Record ItemContentValidityIndex :=
  { value := cviItem 14 .prebiotic 0.6 0.6, intake := W7220573819_intake }
/-- Item 15 (ripe banana). -/
def R98c34144e4aa4d71 : Record ItemContentValidityIndex :=
  { value := cviItem 15 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 16 (unripe banana). -/
def Rc01043516e369e94 : Record ItemContentValidityIndex :=
  { value := cviItem 16 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 17 (unripe banana powder). -/
def R27a1aa19c979b8af : Record ItemContentValidityIndex :=
  { value := cviItem 17 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 18 (apple). -/
def R9b107197341e4f16 : Record ItemContentValidityIndex :=
  { value := cviItem 18 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 19 (orange). -/
def R92143132743eb359 : Record ItemContentValidityIndex :=
  { value := cviItem 19 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 20 (pomelo). -/
def R6f3bb501552f8f3a : Record ItemContentValidityIndex :=
  { value := cviItem 20 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 21 (guava). -/
def R80a74284635ba352 : Record ItemContentValidityIndex :=
  { value := cviItem 21 .prebiotic 0.8 0.8, intake := W7220573819_intake }
/-- Item 22 (unripe mango). -/
def R1dd312ed181c2532 : Record ItemContentValidityIndex :=
  { value := cviItem 22 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 23 (ripe mango). -/
def R1a3e4787169c3941 : Record ItemContentValidityIndex :=
  { value := cviItem 23 .prebiotic 0.8 0.8, intake := W7220573819_intake }
/-- Item 24 (unripe papaya). -/
def R5377e2243004cdac : Record ItemContentValidityIndex :=
  { value := cviItem 24 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 25 (ripe papaya). -/
def R9bca7f276d08eb44 : Record ItemContentValidityIndex :=
  { value := cviItem 25 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 26 (pineapple). -/
def R5057ae218f2622e7 : Record ItemContentValidityIndex :=
  { value := cviItem 26 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 27 (coconut flesh). -/
def R29544d8be944b485 : Record ItemContentValidityIndex :=
  { value := cviItem 27 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 28 (pear). -/
def R6cca863b10668243 : Record ItemContentValidityIndex :=
  { value := cviItem 28 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 29 (baked or dried fruit). -/
def R30abd6581f7aac16 : Record ItemContentValidityIndex :=
  { value := cviItem 29 .prebiotic 0.8 1.0, intake := W7220573819_intake }
/-- Item 30 (drinks with added dietary fibre). -/
def Rb8f104b4b0d7a9d6 : Record ItemContentValidityIndex :=
  { value := cviItem 30 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 31 (instant cereal drinks). -/
def Re607cc8255cf9afe : Record ItemContentValidityIndex :=
  { value := cviItem 31 .prebiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 32 (uncooked pickled vegetables). -/
def R53c51d5380e1b7bd : Record ItemContentValidityIndex :=
  { value := cviItem 32 .probiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 33 (pickled fruit). -/
def Rdc41caf2d2d0eb35 : Record ItemContentValidityIndex :=
  { value := cviItem 33 .probiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 34 (uncooked fermented pork). -/
def R01be9259b3bac058 : Record ItemContentValidityIndex :=
  { value := cviItem 34 .probiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 35 (uncooked fermented fish). -/
def R93a46670f9d7a2df : Record ItemContentValidityIndex :=
  { value := cviItem 35 .probiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 36 (kombucha, fermented tea). -/
def Rcc6659f9730c78e0 : Record ItemContentValidityIndex :=
  { value := cviItem 36 .probiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 37 (probiotic yoghurt). -/
def R571c91bc4bddbb5d : Record ItemContentValidityIndex :=
  { value := cviItem 37 .probiotic 1.0 1.0, intake := W7220573819_intake }
/-- Item 38 (probiotic fermented milk). -/
def R46d5cc5042498c6e : Record ItemContentValidityIndex :=
  { value := cviItem 38 .probiotic 1.0 1.0, intake := W7220573819_intake }

/-- The I-CVI rows of the items 1 to 38 that make up the revised questionnaire. -/
def semiFFQRevisedItemCVIs : List (Record ItemContentValidityIndex) :=
  [Re0cd0089cfb663d1, Rb31b6d0d4016a7ca, R2056c5462f03463a, R944594c94a389b03,
   R80a882abf3777b01, Re5080c5b524222ab, R65b4b4628251467b, R28f65c3a95386810,
   R72777b16d7b1fd25, R3157111edfef7975, Rfbe21f69c9956ec5, Rf4d7626f8f4af7a8,
   R753a2694a13c8056, R60067d7f3e070d7a, R98c34144e4aa4d71, Rc01043516e369e94,
   R27a1aa19c979b8af, R9b107197341e4f16, R92143132743eb359, R6f3bb501552f8f3a,
   R80a74284635ba352, R1dd312ed181c2532, R1a3e4787169c3941, R5377e2243004cdac,
   R9bca7f276d08eb44, R5057ae218f2622e7, R29544d8be944b485, R6cca863b10668243,
   R30abd6581f7aac16, Rb8f104b4b0d7a9d6, Re607cc8255cf9afe, R53c51d5380e1b7bd,
   Rdc41caf2d2d0eb35, R01be9259b3bac058, R93a46670f9d7a2df, Rcc6659f9730c78e0,
   R571c91bc4bddbb5d, R46d5cc5042498c6e]

/-- Scale-level content validity index of the questionnaire, before and after revision. -/
def R3efa1cbd5a94981d : Record ScaleContentValidityIndex :=
  { value :=
      { instrument := ffqText, panel := panelText,
        method := "number of items the experts agree on divided by the number of items",
        beforeRevision := 0.79, afterRevision := 0.97,
        placement := "content validity index table, S-CVI row, columns before and after revision",
        source := srcText },
    intake := W7220573819_intake }

/-- Test-retest, item 1 (cereals). -/
def Rd97f6c9a5ef5d1ff : Record ItemTestRetestCorrelation :=
  { value := retestItem 1 .prebiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 2 (dried legumes). -/
def Rd0ddffe1bf154cf2 : Record ItemTestRetestCorrelation :=
  { value := retestItem 2 .prebiotic 0.940 0.01, intake := W7220573819_intake }
/-- Test-retest, item 3 (nuts). -/
def R9cc412b27abe8d78 : Record ItemTestRetestCorrelation :=
  { value := retestItem 3 .prebiotic 0.935 0.01, intake := W7220573819_intake }
/-- Test-retest, item 4 (onions, shallots). -/
def Rc04f0eeac57bc8ae : Record ItemTestRetestCorrelation :=
  { value := retestItem 4 .prebiotic 0.797 0.01, intake := W7220573819_intake }
/-- Test-retest, item 5 (garlic). -/
def R5ffe46f475670a15 : Record ItemTestRetestCorrelation :=
  { value := retestItem 5 .prebiotic 0.893 0.01, intake := W7220573819_intake }
/-- Test-retest, item 6 (spring onion). -/
def R0910e1de9ed94d22 : Record ItemTestRetestCorrelation :=
  { value := retestItem 6 .prebiotic 0.871 0.01, intake := W7220573819_intake }
/-- Test-retest, item 7 (eggplant). -/
def R2b8b59d0bd65cb62 : Record ItemTestRetestCorrelation :=
  { value := retestItem 7 .prebiotic 0.976 0.01, intake := W7220573819_intake }
/-- Test-retest, item 8 (carrot, cucumber). -/
def R69189129cb974298 : Record ItemTestRetestCorrelation :=
  { value := retestItem 8 .prebiotic 0.642 0.01, intake := W7220573819_intake }
/-- Test-retest, item 9 (broccoli, Chinese kale, morning glory). -/
def Re53255eadef5526b : Record ItemTestRetestCorrelation :=
  { value := retestItem 9 .prebiotic 0.826 0.01, intake := W7220573819_intake }
/-- Test-retest, item 10 (bitter gourd). -/
def R682c27c87721f2fb : Record ItemTestRetestCorrelation :=
  { value := retestItem 10 .prebiotic 0.742 0.01, intake := W7220573819_intake }
/-- Test-retest, item 11 (cabbage, cauliflower, Chinese cabbage). -/
def R23338a95e6dda956 : Record ItemTestRetestCorrelation :=
  { value := retestItem 11 .prebiotic 0.863 0.01, intake := W7220573819_intake }
/-- Test-retest, item 12 (bean sprouts, yardlong bean). -/
def R9d641b03f2a71540 : Record ItemTestRetestCorrelation :=
  { value := retestItem 12 .prebiotic 0.700 0.01, intake := W7220573819_intake }
/-- Test-retest, item 13 (mushrooms). -/
def Rba30427bcd9df45d : Record ItemTestRetestCorrelation :=
  { value := retestItem 13 .prebiotic 0.855 0.01, intake := W7220573819_intake }
/-- Test-retest, item 14 (watermelon). -/
def R1e98fe8d7fad39d0 : Record ItemTestRetestCorrelation :=
  { value := retestItem 14 .prebiotic 0.802 0.01, intake := W7220573819_intake }
/-- Test-retest, item 15 (ripe banana). -/
def R2fbb582857ec9091 : Record ItemTestRetestCorrelation :=
  { value := retestItem 15 .prebiotic 0.813 0.01, intake := W7220573819_intake }
/-- Test-retest, item 16 (unripe banana). -/
def R80ceba7899ade69e : Record ItemTestRetestCorrelation :=
  { value := retestItem 16 .prebiotic 0.813 0.01, intake := W7220573819_intake }
/-- Test-retest, item 17 (unripe banana powder). -/
def R74f5aa84a5388fc8 : Record ItemTestRetestCorrelation :=
  { value := retestItem 17 .prebiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 18 (apple). -/
def R06a3e7740c5591b5 : Record ItemTestRetestCorrelation :=
  { value := retestItem 18 .prebiotic 0.927 0.01, intake := W7220573819_intake }
/-- Test-retest, item 19 (orange). -/
def Rea1eab10b716098d : Record ItemTestRetestCorrelation :=
  { value := retestItem 19 .prebiotic 0.843 0.01, intake := W7220573819_intake }
/-- Test-retest, item 20 (pomelo). -/
def R2bb4ff597a163eff : Record ItemTestRetestCorrelation :=
  { value := retestItem 20 .prebiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 21 (guava). -/
def R38c63ffe7f3bf0d0 : Record ItemTestRetestCorrelation :=
  { value := retestItem 21 .prebiotic 0.884 0.01, intake := W7220573819_intake }
/-- Test-retest, item 22 (unripe mango). -/
def Rb12d94bb98cbb1c9 : Record ItemTestRetestCorrelation :=
  { value := retestItem 22 .prebiotic 0.912 0.01, intake := W7220573819_intake }
/-- Test-retest, item 23 (ripe mango). -/
def R8d1732f0096aa9a6 : Record ItemTestRetestCorrelation :=
  { value := retestItem 23 .prebiotic 0.799 0.01, intake := W7220573819_intake }
/-- Test-retest, item 24 (unripe papaya). -/
def Rb382c3a2fdca8187 : Record ItemTestRetestCorrelation :=
  { value := retestItem 24 .prebiotic 0.904 0.01, intake := W7220573819_intake }
/-- Test-retest, item 25 (ripe papaya). -/
def R0687af7d0e2e81ce : Record ItemTestRetestCorrelation :=
  { value := retestItem 25 .prebiotic 0.618 0.01, intake := W7220573819_intake }
/-- Test-retest, item 26 (pineapple). -/
def R8ee1618a0bbb0d6b : Record ItemTestRetestCorrelation :=
  { value := retestItem 26 .prebiotic 0.819 0.01, intake := W7220573819_intake }
/-- Test-retest, item 27 (coconut flesh). -/
def Rb0cc7d0686405bcb : Record ItemTestRetestCorrelation :=
  { value := retestItem 27 .prebiotic 0.851 0.01, intake := W7220573819_intake }
/-- Test-retest, item 28 (pear). -/
def R0dea1cb8189f7a77 : Record ItemTestRetestCorrelation :=
  { value := retestItem 28 .prebiotic 0.850 0.01, intake := W7220573819_intake }
/-- Test-retest, item 29 (baked or dried fruit). -/
def Rc50ee30af6a3f84f : Record ItemTestRetestCorrelation :=
  { value := retestItem 29 .prebiotic 0.930 0.01, intake := W7220573819_intake }
/-- Test-retest, item 30 (drinks with added dietary fibre). -/
def Raa04a7c296d73da8 : Record ItemTestRetestCorrelation :=
  { value := retestItem 30 .prebiotic 0.910 0.01, intake := W7220573819_intake }
/-- Test-retest, item 31 (instant cereal drinks). -/
def Rddd8e6a0195f3aaf : Record ItemTestRetestCorrelation :=
  { value := retestItem 31 .prebiotic 0.802 0.01, intake := W7220573819_intake }
/-- Test-retest, item 32 (uncooked pickled vegetables). -/
def Rcc49321ecd51abb5 : Record ItemTestRetestCorrelation :=
  { value := retestItem 32 .probiotic 0.886 0.01, intake := W7220573819_intake }
/-- Test-retest, item 33 (pickled fruit). -/
def R85329aca324adf84 : Record ItemTestRetestCorrelation :=
  { value := retestItem 33 .probiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 34 (uncooked fermented pork). -/
def R9e75369aabf6880c : Record ItemTestRetestCorrelation :=
  { value := retestItem 34 .probiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 35 (uncooked fermented fish). -/
def Rffa78b19c02c9542 : Record ItemTestRetestCorrelation :=
  { value := retestItem 35 .probiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 36 (kombucha, fermented tea). -/
def R7ed0225c3255bead : Record ItemTestRetestCorrelation :=
  { value := retestItem 36 .probiotic 0.771 0.01, intake := W7220573819_intake }
/-- Test-retest, item 37 (probiotic yoghurt). -/
def Rad7074811d70cbbf : Record ItemTestRetestCorrelation :=
  { value := retestItem 37 .probiotic 1.000 0.01, intake := W7220573819_intake }
/-- Test-retest, item 38 (probiotic fermented milk). -/
def R4ae674dc5954a1f0 : Record ItemTestRetestCorrelation :=
  { value := retestItem 38 .probiotic 0.949 0.01, intake := W7220573819_intake }

/-- The test-retest rows of the items 1 to 38 of the revised questionnaire. -/
def semiFFQRetestCorrelations : List (Record ItemTestRetestCorrelation) :=
  [Rd97f6c9a5ef5d1ff, Rd0ddffe1bf154cf2, R9cc412b27abe8d78, Rc04f0eeac57bc8ae,
   R5ffe46f475670a15, R0910e1de9ed94d22, R2b8b59d0bd65cb62, R69189129cb974298,
   Re53255eadef5526b, R682c27c87721f2fb, R23338a95e6dda956, R9d641b03f2a71540,
   Rba30427bcd9df45d, R1e98fe8d7fad39d0, R2fbb582857ec9091, R80ceba7899ade69e,
   R74f5aa84a5388fc8, R06a3e7740c5591b5, Rea1eab10b716098d, R2bb4ff597a163eff,
   R38c63ffe7f3bf0d0, Rb12d94bb98cbb1c9, R8d1732f0096aa9a6, Rb382c3a2fdca8187,
   R0687af7d0e2e81ce, R8ee1618a0bbb0d6b, Rb0cc7d0686405bcb, R0dea1cb8189f7a77,
   Rc50ee30af6a3f84f, Raa04a7c296d73da8, Rddd8e6a0195f3aaf, Rcc49321ecd51abb5,
   R85329aca324adf84, R9e75369aabf6880c, Rffa78b19c02c9542, R7ed0225c3255bead,
   Rad7074811d70cbbf, R4ae674dc5954a1f0]

/-- Relative validity, prebiotic foods: questionnaire versus three-day food record. -/
def Ra474bcb09e1fc592 : Record PairedIntakeComparison :=
  { value :=
      { instrument := ffqText, reference := .threeDayFoodRecord, group := .prebiotic,
        participants := "Thai adults who kept a three-day food record (two weekdays and one weekend day) alongside answering the questionnaire",
        unit := "servings per day; food-record amounts converted to grams with INMUCAL-Nutrients, then to servings",
        instrumentMedian := .asPrinted "2.271", instrumentLowerQuartile := .num 1.34,
        instrumentUpperQuartile := .num 4.85,
        referenceMedian := .num 2.00, referenceLowerQuartile := .num 0.90,
        referenceUpperQuartile := .num 3.30,
        printedNote := some "the questionnaire median is printed with a trailing digit that may be the table's footnote mark for median and percentiles or part of the number; it is kept as printed",
        test := "Wilcoxon signed-rank test", pValue := .exact 0.177,
        placement := "relative validity table, prebiotic food row",
        source := srcText },
    intake := W7220573819_intake }

/-- Relative validity, probiotic foods: questionnaire versus three-day food record. -/
def R34c9886dbc814276 : Record PairedIntakeComparison :=
  { value :=
      { instrument := ffqText, reference := .threeDayFoodRecord, group := .probiotic,
        participants := "Thai adults who kept a three-day food record (two weekdays and one weekend day) alongside answering the questionnaire",
        unit := "servings per day; food-record amounts converted to grams with INMUCAL-Nutrients, then to servings",
        instrumentMedian := .num 0.07, instrumentLowerQuartile := .num 0.02,
        instrumentUpperQuartile := .num 0.20,
        referenceMedian := .num 0.00, referenceLowerQuartile := .num 0.00,
        referenceUpperQuartile := .num 0.10,
        printedNote := none,
        test := "Wilcoxon signed-rank test", pValue := .exact 0.796,
        placement := "relative validity table, probiotic food row",
        source := srcText },
    intake := W7220573819_intake }

/-- The validation sample. -/
def R5419abbea4b07668 : Record ValidationSample :=
  { value :=
      { description := "Thai adults",
        participantCount := 30, minimumAge := 20, maximumAge := 60,
        assessments := "test-retest reliability and relative validity assessments; the abstract gives one total for both",
        source := srcText },
    intake := W7220573819_intake }

/-- Claim 1: The semi-FFQ exhibited strong content validity (item-level index ≥ 0.8 for 37 items; scale-level index = 0.97) and robust test-retest reliability (p-values < 0.05).

    Proved part: among the items of the revised questionnaire, 37 have an I-CVI at or above
    0.8 (item 14 has 0.6); the revised S-CVI is 0.97; every item's test-retest p value, printed
    as below 0.01, is below 0.05.
    not stated: strong: the paper's only criterion is acceptability (CVI at or above 0.8); it gives no separate cut-off for strong content validity.
    not stated: robust: the paper gives no criterion for robust reliability beyond the significance of each Spearman correlation. -/
theorem W7220573819_claim_1 :
    (semiFFQRevisedItemCVIs.filter
        (fun r => !decide (r.value.afterRevision < (0.8 : Rat)))).length = 37 ∧
    R3efa1cbd5a94981d.value.afterRevision = (0.97 : Rat) ∧
    semiFFQRetestCorrelations.all
      (fun r => r.value.pValue.establishedBelow (0.05 : Rat)) = true := by
  decide +kernel

/-- Claim 2: It also demonstrated acceptable relative validity compared to the three-day food record (p-values > 0.05).

    Both Wilcoxon signed-rank comparisons with the three-day food record, prebiotic and
    probiotic foods, have p values above 0.05 (0.177 and 0.796). -/
theorem W7220573819_claim_2 :
    Ra474bcb09e1fc592.value.reference = .threeDayFoodRecord ∧
    Ra474bcb09e1fc592.value.group = .prebiotic ∧
    R34c9886dbc814276.value.reference = .threeDayFoodRecord ∧
    R34c9886dbc814276.value.group = .probiotic ∧
    Ra474bcb09e1fc592.value.pValue.establishedAbove (0.05 : Rat) = true ∧
    R34c9886dbc814276.value.pValue.establishedAbove (0.05 : Rat) = true := by
  decide +kernel

/-- Claim 3: Thus, the developed semi-FFQ is a valid and reliable tool for assessing prebiotic and probiotic intake among Thai adults.

    Proved part, over the paper's own criteria: the revised S-CVI is at or above the
    acceptance cut-off of 0.8 the paper cites; neither relative validity comparison is
    significant at the paper's level of 0.05 (both p values are above it); and every item's
    test-retest correlation is significant at that level. One item (item 14) has an I-CVI below
    the item-level cut-off and was kept by the authors; the theorem uses the scale-level
    criterion the paper applies to the whole questionnaire.
    not stated: among Thai adults: the evidence comes from thirty Thai adults aged 20 to 60 years; the paper gives no test for extending it to Thai adults in general. -/
theorem W7220573819_claim_3 :
    ¬ (R3efa1cbd5a94981d.value.afterRevision < contentValidityAcceptanceCutoff) ∧
    Ra474bcb09e1fc592.value.pValue.establishedAbove semiFFQSignificanceLevel = true ∧
    R34c9886dbc814276.value.pValue.establishedAbove semiFFQSignificanceLevel = true ∧
    semiFFQRetestCorrelations.all
      (fun r => r.value.pValue.establishedBelow semiFFQSignificanceLevel) = true := by
  decide +kernel

end Organum

import Spec.Challenge

/-! Written by evaluate.py. -/

namespace Organum.Spec.Attempts.Together.R28

/-- How much of Webb's figure the illustration shows. -/
inductive «Fact1» where
  /-- choice 1: head and shoulders -/
  | «choice1HeadAndShoulders»
  /-- choice 2: waist up -/
  | «choice2WaistUp»
  /-- choice 3: three-quarter length -/
  | «choice3ThreeQuarterLength»
  /-- choice 4: full length -/
  | «choice4FullLength»
  deriving DecidableEq, Repr

/-- The style of coat shown on Webb. -/
inductive «Fact4» where
  /-- choice 1: tailcoat -/
  | «choice1Tailcoat»
  /-- choice 2: frock coat -/
  | «choice2FrockCoat»
  /-- choice 3: other coat -/
  | «choice3OtherCoat»
  /-- choice 4: no coat visible -/
  | «choice4NoCoatVisible»
  deriving DecidableEq, Repr

/-- What Webb wears on his head in the illustration. -/
inductive «Fact5» where
  /-- choice 1: cocked hat -/
  | «choice1CockedHat»
  /-- choice 2: round hat -/
  | «choice2RoundHat»
  /-- choice 3: cap -/
  | «choice3Cap»
  /-- choice 4: other headwear -/
  | «choice4OtherHeadwear»
  /-- choice 5: nothing -/
  | «choice5Nothing»
  deriving DecidableEq, Repr

/-- The shape of the lower edge of the apron shown on Webb. -/
inductive «Fact6» where
  /-- choice 1: straight -/
  | «choice1Straight»
  /-- choice 2: rounded -/
  | «choice2Rounded»
  /-- choice 3: pointed -/
  | «choice3Pointed»
  /-- choice 4: other shape -/
  | «choice4OtherShape»
  /-- choice 5: not visible -/
  | «choice5NotVisible»
  deriving DecidableEq, Repr

/-- How the sash is worn in the illustration. -/
inductive «Fact7» where
  /-- choice 1: over the right shoulder -/
  | «choice1OverTheRightShoulder»
  /-- choice 2: over the left shoulder -/
  | «choice2OverTheLeftShoulder»
  /-- choice 3: around the neck -/
  | «choice3AroundTheNeck»
  /-- choice 4: around the waist -/
  | «choice4AroundTheWaist»
  /-- choice 5: other position -/
  | «choice5OtherPosition»
  /-- choice 6: no sash visible -/
  | «choice6NoSashVisible»
  deriving DecidableEq, Repr

/-- What the decoration depicts. -/
inductive «Fact9Fact1» where
  /-- choice 1: cross -/
  | «choice1Cross»
  /-- choice 2: skull and bones -/
  | «choice2SkullAndBones»
  /-- choice 3: square and compasses -/
  | «choice3SquareAndCompasses»
  /-- choice 4: star -/
  | «choice4Star»
  /-- choice 5: lettering -/
  | «choice5Lettering»
  /-- choice 6: other motif -/
  | «choice6OtherMotif»
  deriving DecidableEq, Repr

/-- Which item bears the decoration. -/
inductive «Fact9Fact2» where
  /-- choice 1: apron -/
  | «choice1Apron»
  /-- choice 2: sash -/
  | «choice2Sash»
  /-- choice 3: headwear -/
  | «choice3Headwear»
  /-- choice 4: coat -/
  | «choice4Coat»
  /-- choice 5: sword or scabbard -/
  | «choice5SwordOrScabbard»
  /-- choice 6: other item -/
  | «choice6OtherItem»
  deriving DecidableEq, Repr

/-- The source used for the appearance of this decoration. -/
inductive «Fact9Fact3» where
  /-- choice 1: surviving object -/
  | «choice1SurvivingObject»
  /-- choice 2: historical image -/
  | «choice2HistoricalImage»
  /-- choice 3: written description -/
  | «choice3WrittenDescription»
  /-- choice 4: multiple sources -/
  | «choice4MultipleSources»
  /-- choice 5: artist's invention -/
  | «choice5ArtistSInvention»
  deriving DecidableEq, Repr

/-- one of: The decorative motifs shown on Webb's regalia. -/
structure «Fact9Item» where
  /-- What the decoration depicts. -/
  «fact1» : «Fact9Fact1»
  /-- Which item bears the decoration. -/
  «fact2» : «Fact9Fact2»
  /-- The source used for the appearance of this decoration. -/
  «fact3» : Option («Fact9Fact3»)
  deriving DecidableEq, Repr

/-- An illustrated reconstruction of Webb in ceremonial dress, with notes on the historical sources and how the details were worked out. -/
structure Answer where
  /-- How much of Webb's figure the illustration shows. -/
  «fact1» : «Fact1»
  /-- Whether the illustration is in color. -/
  «fact2» : Bool
  /-- Whether a historical portrait of Webb was used to draw his likeness. -/
  «fact3» : Bool
  /-- The style of coat shown on Webb. -/
  «fact4» : «Fact4»
  /-- What Webb wears on his head in the illustration. -/
  «fact5» : «Fact5»
  /-- The shape of the lower edge of the apron shown on Webb. -/
  «fact6» : «Fact6»
  /-- How the sash is worn in the illustration. -/
  «fact7» : «Fact7»
  /-- Whether the illustration shows Webb carrying a sword. -/
  «fact8» : Bool
  /-- The decorative motifs shown on Webb's regalia. -/
  «fact9» : List «Fact9Item»
  /-- Whether the reconstruction draws on surviving regalia attributed to Webb. -/
  «fact10» : Bool
  /-- The number of pieces of other American Knights Templar regalia examined for comparison, in pieces. -/
  «fact11» : Option (Rat)
  /-- Whether close-up photographs were taken to examine the decoration on surviving regalia. -/
  «fact12» : Option (Bool)
  /-- Whether source images were digitally adjusted to bring out details of the regalia. -/
  «fact13» : Option (Bool)
  deriving DecidableEq, Repr

/-- answers that both judges call wanted -/
def judgedWanted : List Answer :=
  [({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice1OverTheRightShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice4Star», «fact2» := «Fact9Fact2».«choice3Headwear», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice6OtherMotif», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((12 : Rat)), «fact12» := some (true), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice3ThreeQuarterLength», «fact2» := false, «fact3» := true, «fact4» := «Fact4».«choice2FrockCoat», «fact5» := «Fact5».«choice2RoundHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice2OverTheLeftShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((4 : Rat)), «fact12» := some (true), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice3ThreeQuarterLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice2RoundHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice1OverTheRightShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice6OtherMotif», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((3 : Rat)), «fact12» := none, «fact13» := none } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := false, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice2RoundHat», «fact6» := «Fact6».«choice2Rounded», «fact7» := «Fact7».«choice2OverTheLeftShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice3WrittenDescription») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice6OtherItem», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((4 : Rat)), «fact12» := some (false), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice1OverTheRightShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice5Lettering», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice4Star», «fact2» := «Fact9Fact2».«choice3Headwear», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((8 : Rat)), «fact12» := some (true), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice3ThreeQuarterLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice2FrockCoat», «fact5» := «Fact5».«choice5Nothing», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice3AroundTheNeck», «fact8» := false, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice4Coat», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((5 : Rat)), «fact12» := some (true), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice3OtherCoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice5OtherPosition», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((15 : Rat)), «fact12» := some (false), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice3ThreeQuarterLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice5Nothing», «fact6» := «Fact6».«choice2Rounded», «fact7» := «Fact7».«choice2OverTheLeftShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice6OtherMotif», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice6OtherMotif», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((9 : Rat)), «fact12» := some (true), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice5Nothing», «fact6» := «Fact6».«choice1Straight», «fact7» := «Fact7».«choice2OverTheLeftShoulder», «fact8» := false, «fact9» := [({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice5Lettering», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice3WrittenDescription») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((18 : Rat)), «fact12» := some (true), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice2WaistUp», «fact2» := false, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice5Nothing», «fact6» := «Fact6».«choice5NotVisible», «fact7» := «Fact7».«choice2OverTheLeftShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice6OtherItem», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice5Lettering», «fact2» := «Fact9Fact2».«choice6OtherItem», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»)], «fact10» := true, «fact11» := none, «fact12» := none, «fact13» := none } : Answer)]

/-- answers that both judges call unwanted -/
def judgedUnwanted : List Answer :=
  [({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice5NotVisible», «fact7» := «Fact7».«choice6NoSashVisible», «fact8» := false, «fact9» := [({ «fact1» := «Fact9Fact1».«choice4Star», «fact2» := «Fact9Fact2».«choice4Coat», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice3Headwear», «fact3» := some («Fact9Fact3».«choice3WrittenDescription») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((2 : Rat)), «fact12» := some (false), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice1HeadAndShoulders», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice5Nothing», «fact6» := «Fact6».«choice5NotVisible», «fact7» := «Fact7».«choice6NoSashVisible», «fact8» := false, «fact9» := [], «fact10» := true, «fact11» := some ((8 : Rat)), «fact12» := some (true), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := false, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice1OverTheRightShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice4MultipleSources») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((15 : Rat)), «fact12» := some (true), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice3ThreeQuarterLength», «fact2» := true, «fact3» := false, «fact4» := «Fact4».«choice3OtherCoat», «fact5» := «Fact5».«choice4OtherHeadwear», «fact6» := «Fact6».«choice4OtherShape», «fact7» := «Fact7».«choice4AroundTheWaist», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice6OtherMotif», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice5Lettering», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice4Star», «fact2» := «Fact9Fact2».«choice4Coat», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((0 : Rat)), «fact12» := some (false), «fact13» := some (true) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice1OverTheRightShoulder», «fact8» := true, «fact9» := [], «fact10» := false, «fact11» := some ((0 : Rat)), «fact12» := some (false), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice4NoCoatVisible», «fact5» := «Fact5».«choice4OtherHeadwear», «fact6» := «Fact6».«choice5NotVisible», «fact7» := «Fact7».«choice6NoSashVisible», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice3Headwear», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice6OtherItem», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((0 : Rat)), «fact12» := some (false), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice3Pointed», «fact7» := «Fact7».«choice1OverTheRightShoulder», «fact8» := true, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice2SkullAndBones», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice4Star», «fact2» := «Fact9Fact2».«choice4Coat», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice5Lettering», «fact2» := «Fact9Fact2».«choice5SwordOrScabbard», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((0 : Rat)), «fact12» := some (false), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice1HeadAndShoulders», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice4NoCoatVisible», «fact5» := «Fact5».«choice1CockedHat», «fact6» := «Fact6».«choice5NotVisible», «fact7» := «Fact7».«choice6NoSashVisible», «fact8» := false, «fact9» := [({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice3Headwear», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»)], «fact10» := true, «fact11» := some ((5 : Rat)), «fact12» := some (true), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice4FullLength», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice2RoundHat», «fact6» := «Fact6».«choice2Rounded», «fact7» := «Fact7».«choice6NoSashVisible», «fact8» := false, «fact9» := [({ «fact1» := «Fact9Fact1».«choice3SquareAndCompasses», «fact2» := «Fact9Fact2».«choice1Apron», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice3SquareAndCompasses», «fact2» := «Fact9Fact2».«choice6OtherItem», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((0 : Rat)), «fact12» := some (false), «fact13» := some (false) } : Answer),
   ({ «fact1» := «Fact1».«choice2WaistUp», «fact2» := true, «fact3» := true, «fact4» := «Fact4».«choice1Tailcoat», «fact5» := «Fact5».«choice5Nothing», «fact6» := «Fact6».«choice5NotVisible», «fact7» := «Fact7».«choice3AroundTheNeck», «fact8» := false, «fact9» := [({ «fact1» := «Fact9Fact1».«choice3SquareAndCompasses», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice1SurvivingObject») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice3SquareAndCompasses», «fact2» := «Fact9Fact2».«choice6OtherItem», «fact3» := some («Fact9Fact3».«choice2HistoricalImage») } : «Fact9Item»), ({ «fact1» := «Fact9Fact1».«choice1Cross», «fact2» := «Fact9Fact2».«choice2Sash», «fact3» := some («Fact9Fact3».«choice5ArtistSInvention») } : «Fact9Item»)], «fact10» := false, «fact11» := some ((0 : Rat)), «fact12» := some (true), «fact13» := some (true) } : Answer)]

/-- Can you reconstruct what Thomas Smith Webb would have looked like dressed for a Masonic Knights Templar ceremony? -/
def tried : Organum.Spec.Tried :=
  ⟨"Can you reconstruct what Thomas Smith Webb would have looked like dressed for a Masonic Knights Templar ceremony?", Answer, judgedWanted, judgedUnwanted, none⟩

/-- the mistakes on this request, counted by Lean. -/
theorem mistakes : tried.mistakes = 10 := by decide +kernel

end Organum.Spec.Attempts.Together.R28

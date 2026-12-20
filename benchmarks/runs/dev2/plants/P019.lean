import Organum.Core

namespace Organum

/-- how this file came in. -/
def W3043666017_intake : Intake :=
  { source := "sha256:428dc98d6df97c05d6700edcb5e9dd8caadd128510fac99c512eca015102331b", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0", submitter := "organum-reader" }

/-- where a recorded statement originates: the paper being read, or a work that paper cites. -/
inductive WorkOrigin where
  /-- stated by the paper being read as its own -/
  | thisPaper
  /-- taken by the paper from the named work -/
  | cited (work : String)
  deriving Repr, DecidableEq

/-- an interpretation of a text or group of texts made by an analyst. Unlike `TextAttestation`,
    which holds what a text says, this holds what an analyst reads in it. -/
structure TextualReading (α : Type) where
  /-- the text or group of texts that is read -/
  subject : String
  /-- what is read in it -/
  content : α
  /-- how the reading was obtained, in the paper's terms -/
  method : String
  /-- which recorded variants the reading was made on and how they were chosen; `none` if not said -/
  basis : Option String
  /-- whose reading it is -/
  origin : WorkOrigin
  /-- place in the paper where the reading is given -/
  locus : String
  deriving Repr, DecidableEq

/-- a narrative motif described as the unity of a motivation, a deed and its consequence,
    with the meaning an analyst gives to the link between motivation and consequence. -/
structure NarrativeMotif where
  /-- the character named as having the motivation; `none` if the source names nobody -/
  bearer : Option String
  /-- the motivation -/
  motivation : String
  /-- the deed -/
  deed : String
  /-- the consequence -/
  consequence : String
  /-- the stated meaning (link of motivation and consequence) -/
  meaning : String
  /-- the stated type of the motif -/
  motifType : String
  /-- further words given with the type, such as on the motif's place in the sequence -/
  typeNote : Option String
  deriving Repr, DecidableEq

/-- one labelled part of an ordered description: a stage, a phase, a half of a plot, a device. -/
structure LabelledPart where
  /-- the label of the part -/
  label : String
  /-- what is said of the part -/
  description : String
  deriving Repr, DecidableEq

/-- two images, characters or scenes that an analyst sets side by side, and the stated relation.
    Unlike `LabelledPart`, it describes a pair and not one item. -/
structure TextParallel where
  /-- the first member -/
  first : String
  /-- the second member -/
  second : String
  /-- the relation between them, as stated -/
  relation : String
  deriving Repr, DecidableEq

/-- what a published text is reported to contain, with the edition and place cited for it. -/
structure TextAttestation where
  /-- the text or plot concerned -/
  subject : String
  /-- the content reported -/
  content : String
  /-- true if quoted word for word, false if paraphrased by the paper -/
  verbatim : Bool
  /-- the edition cited -/
  edition : String
  /-- the place cited within the edition -/
  place : String
  deriving Repr, DecidableEq

/-- a remark by a scholar that a paper quotes. Unlike `TextAttestation`, the quoted work is
    scholarship about the texts and not an edition of them. -/
structure QuotedRemark where
  /-- who made the remark -/
  author : String
  /-- the work and page cited -/
  work : String
  /-- what the remark is about -/
  subject : String
  /-- the quoted words, in order -/
  words : List String
  deriving Repr, DecidableEq

/-- a group of works cited together, with the name given to the group, if any. -/
structure CitedGroup where
  /-- the name of the group; `none` if the works are listed without one -/
  name : Option String
  /-- the works, as cited -/
  works : List String
  deriving Repr, DecidableEq

/-- one thesis of a view, with the works cited directly after it as examples. -/
structure CitedThesis where
  /-- the thesis, as worded by the paper -/
  thesis : String
  /-- works cited directly after the thesis; empty if there are none -/
  examples : List String
  deriving Repr, DecidableEq

/-- a view that a paper attributes to other scholars. It records the attribution and says nothing
    of whether the view is true. Unlike `QuotedRemark`, the wording is the attributing paper's. -/
structure AttributedView where
  /-- what the view is about -/
  subject : String
  /-- the theses of the view -/
  theses : List CitedThesis
  /-- those to whom the paper attributes the view as a whole -/
  holders : List CitedGroup
  /-- what the paper says of how common the view is; `none` if nothing -/
  spread : Option String
  /-- place in the paper -/
  locus : String
  deriving Repr, DecidableEq

/-- the paper's name for the Dunay songs. -/
private def dunayText : String := "былины о Дунае Ивановиче и Настасье королевне"

/-- the paper's name for the Potyk songs. -/
private def potykText : String := "былины о Михайле Потыке"

/-- a reading obtained in this paper by its axiological analysis; the paper does not say on which
    variants each reading was made or how variants were selected. -/
private def axReading {α : Type} (subject locus : String) (content : α) : TextualReading α :=
  { subject := subject
    content := content
    method := "аксиологический анализ былин: вектор внутреннего конфликта; действие греховного прилога; момент пленения грехом; момент преступления; наказание (или преображение через покаяние)"
    basis := none
    origin := WorkOrigin.thisPaper
    locus := locus }

/-- a row of the paper's table of motifs for the Dunay songs. -/
private def dunayMotif (m : NarrativeMotif) : TextualReading NarrativeMotif :=
  axReading dunayText "таблица, с. 26–27" m

/-- a row of the paper's table of motifs for the Potyk songs. -/
private def potykMotif (m : NarrativeMotif) : TextualReading NarrativeMotif :=
  axReading potykText "таблица, с. 35–37" m

/-- Dunay table, row 1. -/
def R43fb7e6893e662b5 : Record (TextualReading NarrativeMotif) :=
  { value := dunayMotif
      { bearer := some "Дунай"
        motivation := "блудное желание"
        deed := "Блудная связь с королевной"
        consequence := "Превозношение"
        meaning := "Связь без любви приводит к превозношению"
        motifType := "«блудное желание — превозношение»"
        typeNote := some "Последовательное расположение мотивов по принципу «нагнетания» страсти (первая фаза)" }
    intake := W3043666017_intake }

/-- Dunay table, row 2. -/
def Rc2a66eea1ed2488c : Record (TextualReading NarrativeMotif) :=
  { value := dunayMotif
      { bearer := some "Дунай"
        motivation := "превозношение"
        deed := "Публичное унижение возлюбленной (хвастовство о связи с королевной)"
        consequence := "Угроза гибели"
        meaning := "Связь ради удовлетворения превозношения гибельна"
        motifType := "«превозношение — гибель»"
        typeNote := some "Переход от одной страсти (блуд) к другой (гордость — превозношение)" }
    intake := W3043666017_intake }

/-- Dunay table, row 3. -/
def Ree9190b0176eeb4c : Record (TextualReading NarrativeMotif) :=
  { value := dunayMotif
      { bearer := some "Настасья"
        motivation := "блудное желание"
        deed := "Спасение Дуная от казни"
        consequence := "Превозношение над Дунаем"
        meaning := "Спасение человека не из сострадания, но ради блудной связи приводит к превозношению"
        motifType := "«блудное желание — превозношение»"
        typeNote := some "Первая фаза «нагнетания» страстей" }
    intake := W3043666017_intake }

/-- Dunay table, row 4. -/
def R4179a48706391cfb : Record (TextualReading NarrativeMotif) :=
  { value := dunayMotif
      { bearer := some "Настасья"
        motivation := "превозношение"
        deed := "Публичное унижение мужа (хвастовство о превосходстве над ним)"
        consequence := "Гибель"
        meaning := "Брак ради удовлетворения гордости приводит к гибели"
        motifType := "«превозношение — гибель»"
        typeNote := some "Переход от одной страсти к другой" }
    intake := W3043666017_intake }

/-- Potyk table, row 1. -/
def R98b0ff9735526945 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Страсть к вину"
        deed := "Пьянство"
        consequence := "Блудная страсть"
        meaning := "Страсть к вину прокладывает в душу человека дорогу для плотской страсти"
        motifType := "«страсть к вину — блудная страсть»"
        typeNote := some "Последовательное расположение мотивов по принципу «нагнетания» страсти (первая фаза)" }
    intake := W3043666017_intake }

/-- Potyk table, row 2. -/
def Re761eeff7053b306 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Блудная страсть"
        deed := "Принятие «заповеди великой»"
        consequence := "Отказ от богатырской миссии, добровольное пленение"
        meaning := "Блудная страсть, помрачающая ум и очерствляющая душу, не может освятиться даже в браке; христианский брак будет искажен ей"
        motifType := "«блуд — несвобода»"
        typeNote := some "Переход от одной страсти (вино) к другой (блуд)" }
    intake := W3043666017_intake }

/-- Potyk table, row 3. -/
def R235b505557e15409 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Блудная страсть"
        deed := "Отказ от миссии сострадания (Потык забывает про дань, необходимую для избавления пленных богатырей)"
        consequence := "Утрата силы"
        meaning := "Человек, охваченный блудной страстью, утрачивает способность сострадать, любить и приходить на помощь; блуд лишает силы, смелости"
        motifType := "«блуд — утрата силы»"
        typeNote := none }
    intake := W3043666017_intake }

/-- Potyk table, row 4. -/
def R2174a1546510ffc1 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Трусость"
        deed := "Ложь князю"
        consequence := "Утрата чести-хвалы богатырской, неверность"
        meaning := "Блудная страсть обкрадывает человека, лишает его призвания, чести"
        motifType := "«трусость — неверность» (утрата богатырства)"
        typeNote := none }
    intake := W3043666017_intake }

/-- Potyk table, row 5. -/
def R583d1c5f1ce17996 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Честь (защита «честной» богатырской заповеди)"
        deed := "Восстановление собственной богатырской чести (исполнение «заповеди великой»)"
        consequence := "Получение силы"
        meaning := "Верность слову может вести человека к ложной цели, но эта черта исцеляет от трусости и возвращает силу"
        motifType := "«честь (ревнование о богатырском слове) — возвращение силы»"
        typeNote := none }
    intake := W3043666017_intake }

/-- Potyk table, row 6. -/
def R54b6fd8bda6e0489 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Страсть к вину"
        deed := "Пьянство (принимает чару от Лебеди в шатре)"
        consequence := "Блудная страсть"
        meaning := "Страсть к вину разжигает плотскую страсть"
        motifType := "«страсть к вину — блудная страсть»"
        typeNote := none }
    intake := W3043666017_intake }

/-- Potyk table, row 7. -/
def R2c4d9a3c6936456c : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Блудная страсть"
        deed := "Герой повторно оставляет миссию сострадания (пленным богатырям) ради поиска Лебеди"
        consequence := "Утрата силы (герой терпит поражение в поединке от Лебеди)"
        meaning := "Человек, охваченный блудной страстью, вновь утрачивает способность сострадать, любить и приходить на помощь"
        motifType := "«блуд — утрата силы»"
        typeNote := some "является парным по отношению к мотиву «Потык забывает о миссии ради Лебеди»" }
    intake := W3043666017_intake }

/-- Potyk table, row 8. -/
def R65132c0c3f4468c2 : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Блудная страсть"
        deed := "Блуд"
        consequence := "Утрата свободы (герой прикован, запечатан в камень, пригвожден)"
        meaning := "Блудная страсть делает человека рабом и пленником"
        motifType := "«блуд — несвобода»"
        typeNote := some "парный по отношению к мотиву «Потык принимает заповедь»" }
    intake := W3043666017_intake }

/-- Potyk table, row 9. -/
def R634997698f8b360b : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Жалость, сострадание"
        deed := "Побратимы готовы просить милостыню ради спасения Потыка"
        consequence := "Потык освобожден от чар"
        meaning := "Жалость, сострадание избавляет из плена"
        motifType := "«сострадание — свобода»"
        typeNote := none }
    intake := W3043666017_intake }

/-- Potyk table, row 10. -/
def R581a4143aa8eec3b : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Жалость, сострадание"
        deed := "Дочь Вахромея спасает героя"
        consequence := "Потык спасен от гибели"
        meaning := "Жалость, сострадание избавляет от гибели"
        motifType := "«сострадание — спасение от гибели»"
        typeNote := none }
    intake := W3043666017_intake }

/-- Potyk table, row 11. -/
def R371d561384f72b9d : Record (TextualReading NarrativeMotif) :=
  { value := potykMotif
      { bearer := none
        motivation := "Честь (защита «честной» богатырской заповеди)"
        deed := "Исполнение обещания, данного дочери Вахромея"
        consequence := "Получение силы"
        meaning := "Верность слову возвращает силу"
        motifType := "«честь (ревнование о богатырском слове) — возвращение силы»"
        typeNote := none }
    intake := W3043666017_intake }

/-- the stages the paper reads in the Dunay songs. -/
def R2da50adf2dddab33 : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) dunayText "с. 22–24"
      [ { label := "1. Слабость или страсть героя"
          description := "блудная страсть; гордость и превозношение" },
        { label := "2. Прилог"
          description := "В былине «Дунай и Настасья» прилог к блуду происходит в тот момент, когда Настасья настигает Дуная, побеждает его и напоминает о прежних утехах. Прилог превозношения, хвастовства происходит в тот момент, когда Дунай находится под воздействием хмеля" },
        { label := "3. Пленение грехом"
          description := "одержимый желанием, он по греховной привычке вступает с ней в связь прежде венчания" },
        { label := "4. Момент преступления (блуд)"
          description := "Влюбленные не стремятся вступить в законный брак, но предаются любовным утехам «вкруг ракитова куста» и зачинают в блуде близнецов" },
        { label := "Момент преступления (превозношение, хвастовство)"
          description := "На пиру у Владимира пробуждается давняя страсть героя — хвастовство, желание превозношения и первенства" },
        { label := "5. Наказание"
          description := "Настасья — орудие, которым казнится герой. Хвастовство Настасьи является закономерной «расплатой» Дуная за его собственное прежнее хвастовство" } ]
    intake := W3043666017_intake }

/-- the stages the paper reads in the Potyk songs. -/
def Rf6da7f33378f53a5 : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) potykText "с. 29–32"
      [ { label := "1. Слабость или страсть, вызывающая симпатию слушателей"
          description := "страсть к вину и блудная страсть" },
        { label := "2. Прилог"
          description := "Прилог к блуду происходит в тот момент, когда Михайло впервые видит Авдотью (Марью) Лебедь Белую" },
        { label := "3. Пленение грехом"
          description := "одержимый страстью к королевне, герой полностью сосредоточен на задаче увезти ее в Киев — настолько, что забывает о дани, которую по поручению князя он должен получить от царя Подолянского" },
        { label := "4. Момент преступления"
          description := "Герой отказывается от «работы богатырской». Кроме того, герой нарушает договор с побратимами. Михайло не только проваливает миссию, но и лжет собственному князю" },
        { label := "5. Наказание"
          description := "Потык именно зачарован, но при этом лишен внутренних духовных сил, он уничтожен как богатырь и обречен на унижения от собственной неверной жены" } ]
    intake := W3043666017_intake }

/-- the spiritual meanings the paper reads in the Dunay song. -/
def R0e1cdd4526b6aacf : Record (TextualReading (List String)) :=
  { value := axReading (α := List String) dunayText "с. 24–25"
      [ "один грех породил другой грех",
        "человек, принимающий гордый помысел, становится жертвой дьявольских страстей",
        "Плод, зачатый в блуде, вырастает на погибель родителям",
        "Человек, не победивший блудную страсть, не сможет победить превозношение" ]
    intake := W3043666017_intake }

/-- the spiritual meanings the paper reads in the Potyk song. -/
def R2f22feabdf5ecb78 : Record (TextualReading (List String)) :=
  { value := axReading (α := List String) potykText "с. 32"
      [ "страсть к вину прокладывает в душу человека дорогу для плотской страсти, помрачающей ум и очерствляющей душу, которая не может освятиться даже в браке; христианский брак будет искажен",
        "Страстная всепоглощающая плотская «любовь» — ложная ценность, обман, окрадывающий человека и уводящий его от Божьего предназначения, от общественной миссии; человек, охваченный блудной страстью, утрачивает способность сострадать и любить",
        "Верность слову, упорство в исполнении завета могут вести человека к ложной цели, но они же укрепляют его в случае покаяния",
        "Жалость и благородство по отношению к врагу могут сделать врага другом; мир не делится по принципу «свой» — «чужой»: возлюбленная может стать врагом, а дочь врага — верной супругой" ]
    intake := W3043666017_intake }

/-- the parallels the paper reads in the Dunay songs. -/
def Rdc8a348bb543f375 : Record (TextualReading (List TextParallel)) :=
  { value := axReading (α := List TextParallel) dunayText "с. 25"
      [ { first := "князь Владимир и Апраксия, выходящие из собора после венчания"
          second := "только что въехавшие в город Дунай с Настасьей"
          relation := "в то время, пока князь с невестой были в храме, Дунай с возлюбленной предавались любовным утехам" },
        { first := "в первой былине официальная казнь не состоялась благодаря подмене осужденного (Дуная)"
          second := "во второй — казнь осужденной совершается под видом трагической случайности"
          relation := "Еще одну параллель образуют две «казни»" },
        { first := "Настасья Королевична"
          second := "Настасья Микулична"
          relation := "Тезоименитые поляницы, равно наделенные в девичестве богатырской силой, являются антиподами в духовном плане" } ]
    intake := W3043666017_intake }

/-- the parallels the paper reads in the Potyk songs. -/
def Re6e88567b3874b08 : Record (TextualReading (List TextParallel)) :=
  { value := axReading (α := List TextParallel) potykText "с. 32–34"
      [ { first := "пара страстных любовников, гибнущих в конце былины (Лебедь и Вахромей)"
          second := "пара будущих счастливых супругов (Михайло Потык и Марья Вахромеевна)"
          relation := "противопоставлена" },
        { first := "«змея подколодная», чьих детенышей Потык спас от гибели во время лесного пожара"
          second := "Марья Вахромеевна"
          relation := "Эта змея — «предтеча» Марьи, будущей жены богатыря. И змея, и Марья — представительницы «иного мира», «чужие»" },
        { first := "«змея подколодная» превращается в человека («чужая», подобная змее, иноземная королевна превращается в любимую невесту)"
          second := "жена Потыка под землей превращается в змею, чтобы наброситься на героя"
          relation := "Обратный параллелизм прочитывается и в логике превращений" } ]
    intake := W3043666017_intake }

/-- the other artistic devices (images and motifs of passion) the paper reads in the Dunay songs. -/
def R59b466d0bedf898e : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) dunayText "с. 25–26"
      [ { label := "Мотив страсти (блуд)"
          description := "кольцо, брошенное королевной на пол, обеспечивает возможность первого страстного поцелуя будущих любовников. Это кольцо возникает в конце былины, в него метят пущенной из лука стрелой" },
        { label := "Мотив страсти (гордость-превозношение)"
          description := "связан с образом чарочки" },
        { label := "Образ, указывающий на наказание"
          description := "близнецы в чреве Настасьи. В подавляющем большинстве вариантов младенцев двое, что может указывать на двойной грех родителей" },
        { label := "Образ, указывающий на путь исправления"
          description := "Божий замысел состоит в том, чтобы дети Дуная и Настасьи стали великими героями, однако это возможно только в том случае, если мать сможет их выносить — не только физически, но и духовно" } ]
    intake := W3043666017_intake }

/-- the other artistic devices (images and motifs of passion) the paper reads in the Potyk songs. -/
def R509ceed0483932fd : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) potykText "с. 34–35"
      [ { label := "Мотив страсти (блуд и пьянство)"
          description := "образ чаши, которую жена-колдунья предлагает Потыку всякий раз, когда он настигает ее и видит в шатре с любовником" },
        { label := "Образ, связанный с будущим наказанием и указывающий на «цену» преступления"
          description := "«бел-горюч камень». На этом камне три богатыря условились поделить добычу" },
        { label := "Образ, связанный с покаянием, «искуплением» греха"
          description := "принятие странниками на себя смиренного образа нищего — это духовная «работа», которую побратимы выполняют «за» Потыка для того, чтобы добиться его прощения свыше" } ]
    intake := W3043666017_intake }

/-- the arrangement of motifs the paper reads in the Dunay song. -/
def Re71d388e01642855 : Record (TextualReading String) :=
  { value := axReading (α := String) dunayText "с. 27"
      "две пары параллельных мотивов одного типа, причем для каждого героя первый мотив показывает развитие страсти от блуда к превозношению, а второй — преступление и наказание героя"
    intake := W3043666017_intake }

/-- what the paper says of each Dunay song taken separately, and of the two read together. -/
def Rc2262ce277ee653d : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) dunayText "с. 28–29"
      [ { label := "каждая былина по отдельности"
          description := "в функциональном плане каждая былина по отдельности бессмысленна" },
        { label := "первая часть"
          description := "не содержит демонстрации действия духовных законов и без второй части может восприниматься как произведение, созданное с целью лишь заинтересовать слушателя" },
        { label := "Вторая часть, в отрыве от первой"
          description := "превращается в жестокую бессмыслицу" },
        { label := "обе части"
          description := "Смысл мотивной структуры можно понять только тогда, когда мы прочитаем первую песню как своего рода психологическую приманку для слушателя" } ]
    intake := W3043666017_intake }

/-- how, on the paper's reading, the listener's evaluation changes over the Dunay songs. The paper
    reports no observation of actual listeners for it. -/
def Rcd07178890fb6b5e : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) dunayText "с. 28"
      [ { label := "поначалу"
          description := "симпатизируя Дунаю, слушатель поначалу высоко оценивает то, что богатырь вступил в связь с самой королевной" },
        { label := "Когда героя ведут на казнь"
          description := "симпатия слушателя достигает пика, ценность блудной страсти приравнивается к ценности самой жизни" },
        { label := "Когда королевна спасает Дуная и тому удается бежать"
          description := "в сознании слушателя утверждается ценность страстной любви" },
        { label := "вторая былина"
          description := "видит, что блуд и превозношение приводят возлюбленных к катастрофе" } ]
    intake := W3043666017_intake }

/-- the two-part structure of the Potyk plot and the motifs said to be repeated. The list is the one
    given in the text; its «блуд — гибель» does not appear as a type in the paper's table. -/
def Ra2d7c5e9a9a8eb83 : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) potykText "с. 38"
      [ { label := "строение"
          description := "Сюжет имеет двухчастное строение, во второй части повторяются (как бы на новом уровне, с новым эстетическим напряжением) мотивы из первой части" },
        { label := "повторяющиеся мотивы"
          description := "сначала — «страсть к вину — блудная страсть», затем — «блуд — несвобода», «блуд — гибель», «честь — возвращение силы»" },
        { label := "граница частей"
          description := "сюжет строится на основе двух мотивных комплексов — до и после освобождения Потыка из могилы" } ]
    intake := W3043666017_intake }

/-- how, on the paper's reading, the listener's evaluation differs between the parts of the Potyk
    plot. The paper reports no observation of actual listeners for it. -/
def R70d110a22afc86c9 : Record (TextualReading (List LabelledPart)) :=
  { value := axReading (α := List LabelledPart) potykText "с. 38"
      [ { label := "первая часть («фаза симпатии»)"
          description := "слушатель симпатизирует герою, его всепобеждающей страсти, заставляющей идти в могилу, а Лебедь воспринимается как положительный персонаж" },
        { label := "вторая часть («фаза переоценки»)"
          description := "происходит разоблачение коварной красавицы, мотивы нанизываются по той же схеме, что и в первой части, но теперь мы отнюдь не симпатизируем Потыку и, наконец, догадываемся о колдовской природе его страсти" } ]
    intake := W3043666017_intake }

/-- other plots the paper says have a similar two-part structure. -/
def R60cd3addca8360e2 : Record (TextualReading (List LabelledPart)) :=
  { value :=
      { subject := "сюжеты о Садке, о Василии Буслаеве, о Волхе Всеславиче"
        content :=
          [ { label := "о Садке"
              description := "«Садко богатый» — фаза симпатии, «Садков корабль на море стал» — фаза переоценки" },
            { label := "о Василии Буслаеве"
              description := "«Василий и новгородцы» — фаза симпатии, «Василий Буслаев молиться ездил» — фаза переоценки" },
            { label := "возможно, сюжет о Волхе Всеславиче"
              description := "до нас дошла только первая часть" } ]
        method := "указано как сходство с двухчастной структурой былин о Дунае; разбор этих сюжетов в статье не приведен"
        basis := none
        origin := WorkOrigin.thisPaper
        locus := "с. 29" }
    intake := W3043666017_intake }

/-- the view the paper says is widespread among scholars of the epic. The first group of works is
    cited after the word «представление»; two more are cited after the last thesis. -/
def Rcdb2448bf8895d80 : Record AttributedView :=
  { value :=
      { subject := "былины, русский эпос"
        theses :=
          [ { thesis := "о «бессмысленности» былин", examples := [] },
            { thesis := "о противоречивости разновременных смыслов русского эпоса", examples := [] },
            { thesis := "о «порче» его содержания за время бытования в той или иной среде (крестьянской, скоморошьей, каличьей, казачьей и др.)", examples := [] },
            { thesis := "об «инородности» якобы позднейших христианских концептов и идеологем"
              examples := ["Аникин, 1980: 263–264, 284", "Неклюдов: 148–149"] } ]
        holders :=
          [ { name := none
              works := ["Буслаев, 1887: 127", "Миллер В. Ф.: VI–VII", "Скафтымов: 36", "Никифоров: 240", "Плисецкий: 8", "Аникин, 1983: 12, 42", "Юдин: 3", "Левинтон: 166"] } ]
        spread := some "распространенное в среде эпосоведов"
        locus := "с. 38–39" }
    intake := W3043666017_intake }

/-- the view of the Russian epic as a «cultural layer», attributed without citations. -/
def R8c677b2078509f18 : Record AttributedView :=
  { value :=
      { subject := "русский эпос"
        theses :=
          [ { thesis := "русский эпос как своего рода «культурный слой», который состоит из разновременных идеологических, жанровых напластований, часто противоречивых (языческих и христианских; мифологических, героико-эпических и сказочных; связанных с творчеством профессиональных дружинных певцов, скоморохов, крестьян, казаков, беглых и т. д.)"
              examples := [] } ]
        holders := [ { name := some "Представители разных научных школ", works := [] } ]
        spread := none
        locus := "с. 21" }
    intake := W3043666017_intake }

/-- the view that the Dunay and Potyk plots contain archaic motifs, with those cited for it. -/
def R211cd39911d8845c : Record AttributedView :=
  { value :=
      { subject := "эпические сюжеты о Дунае Ивановиче и Михайле Потыке"
        theses :=
          [ { thesis := "содержат архаические мотивы, связанные с представлениями мифологического сознания, ритуалами и магическими практиками"
              examples := [] } ]
        holders :=
          [ { name := some "эпосоведы мифологической школы"
              works := ["Буслаев, 1861: 239", "Буслаев, 1987: 23, 48", "Миллер О. Ф.: 337, 340–357"] },
            { name := some "«неомифологи» и ритуалисты"
              works := ["Пропп: 143–146", "Мачинский: 171", "Черняева: 276", "Новичкова", "Еремина: 71–85", "Фроянов: 371–373", "Путилов, 1994: 125, 133", "Путилов, 1999: 158"] } ]
        spread := none
        locus := "с. 21" }
    intake := W3043666017_intake }

/-- the view that the same songs show joints of mutually exclusive concepts, with those cited for it. -/
def R2d1a5d27e1bb7cde : Record AttributedView :=
  { value :=
      { subject := "былины о Дунае Ивановиче и Михайле Потыке"
        theses :=
          [ { thesis := "«стыки» взаимоисключающих мировоззренческих концептов (заимствованных и переосмысленных либо относящихся к разным периодам русской истории)"
              examples := [] },
            { thesis := "целый ряд былинных мотивов и сцен связывали с позднейшими искажениями героического сюжета"
              examples := [] } ]
        holders :=
          [ { name := some "Сторонники миграционной теории и теории самозарождения сюжетов"
              works := ["Стасов: 669–680", "Веселовский: 294", "Лобода: 233–283", "Соколов", "Жирмунский: 109", "Халанский, 1885: 117", "Халанский, 1895: 649–651"] },
            { name := some "представители исторической школы былиноведения"
              works := ["Миллер В. Ф.: 223", "Рыбаков: 159–160, 168", "Аникин, 1980: 310–313", "Аникин, 1983: 315–317", "Азбелев: 122", "Смолицкий: 123"] } ]
        spread := none
        locus := "с. 21" }
    intake := W3043666017_intake }

/-- Hilferding's remarks on how singers keep the characters and on what preserves the songs. -/
def R7f95e6ede738dbb8 : Record QuotedRemark :=
  { value :=
      { author := "А. Ф. Гильфердинг"
        work := "Гильфердинг: XII (ссылка стоит после второй цитаты)"
        subject := "исполнение, сохранение и преемственная передача былин"
        words :=
          [ "Когда слушаешь наших народных рапсодов, — прежде всего дивишься тому, до какой степени все они, все без исключения, верно выдерживают характеры действующих в былинах лиц",
            "в сохранении и преемственной передаче былин, кроме механического действия памяти, должно участвовать какое-то коллективное, если можно так выразиться, поэтическое чутье в народе" ] }
    intake := W3043666017_intake }

/-- Stoyunin on Potyk and wine. -/
def R5550a64f2299d91c : Record QuotedRemark :=
  { value :=
      { author := "В. Стоюнин"
        work := "Стоюнин: 431"
        subject := "Михайло Потык"
        words := ["топит свои силы в вине"] }
    intake := W3043666017_intake }

/-- Stoyunin on Potyk keeping his promise after his wife's feigned death. -/
def Rdb3dd22c94d6a627 : Record QuotedRemark :=
  { value :=
      { author := "В. Стоюнин"
        work := "Стоюнин: 432"
        subject := "Михайло Потык после мнимой смерти жены"
        words := ["нисколько не задумывается точно выполнить данное ей обещание, как условие их брака"] }
    intake := W3043666017_intake }

/-- Balashov on what is central in the Dunay song; only two words are quoted directly. -/
def Rbcb775b53262ad80 : Record QuotedRemark :=
  { value :=
      { author := "Д. М. Балашов"
        work := "Балашов: 105"
        subject := "духовная коллизия в центре внимания певца и слушателя в былине о Дунае (пересказ статьи)"
        words := ["истинно трагическая"] }
    intake := W3043666017_intake }

/-- note 2: songs said to confirm directly that «Молодец и королевна» is the prehistory. -/
def Rc9e21ecd9afcc0e3 : Record TextAttestation :=
  { value :=
      { subject := "«Молодец и королевна»"
        content := "прямые подтверждения тому, что былина — предыстория отношений Дуная и Настасьи"
        verbatim := false
        edition := "Былины Печоры и Зимнего Берега: (Новые записи). М.; Л.: Изд-во АН СССР, 1961"
        place := "С. 109 (см., напр.)" }
    intake := W3043666017_intake }

/-- note 3: the princess saves Dunay by a substitution. -/
def Rcc9d9705a3451194 : Record TextAttestation :=
  { value :=
      { subject := "Дунай и Настасья"
        content := "за хвастовство герой осужден на казнь, однако одержимая страстью королевна спасает Дуная, подменив его на конюха, то есть приказывает убить невиновного"
        verbatim := false
        edition := "Архангельские былины и исторические песни, собранные А. Д. Григорьевым в 1899–1901 гг. СПб.: Тропа Троянова, 2003. Т. 2. Ч. 3: Кулой"
        place := "С. 108" }
    intake := W3043666017_intake }

/-- note 4: Nastasya reminds Dunay of the past. -/
def R7184a6f1c80cb8b0 : Record TextAttestation :=
  { value :=
      { subject := "«Дунай и Настасья»"
        content := "Что же ты, Дунаюшка, не о́познал? / А мы в о́дной дороженьке не езживали, / В одной беседушке не сиживали, / С одной чарочки не кушивали?"
        verbatim := true
        edition := "Онежские былины, записанные Александром Федоровичем Гильфердингом летом 1871 года. СПб., 1873. Т. 1"
        place := "Былина 94. Стб. 565" }
    intake := W3043666017_intake }

/-- note 5: the hero's boast about the princess. -/
def R419cb3876e14a4f9 : Record TextAttestation :=
  { value :=
      { subject := "«Молодец и королевна»"
        content := "С одново плеча платья поношено, / Королевну за ручку повожено, / С королевной на перинушке полежено"
        verbatim := true
        edition := "Былины в записях и пересказах XVII–XVIII веков. М.; Л.: Изд-во АН СССР, 1960"
        place := "С. 213" }
    intake := W3043666017_intake }

/-- note 6: the White Sea variant in which Dunay suggests the match. The stated purpose is the
    paper's interpretation and is part of its paraphrase. -/
def R05e96e6902a87b07 : Record TextAttestation :=
  { value :=
      { subject := "Дунай и Настасья, беломорское разночтение"
        content := "сбежав от казни в Киев, Дунай подает князю Владимиру идею свататься к дочери Ляховинского царя — с очевидной целью выступить в роли свата и таким образом снова свидеться с Настасьей"
        verbatim := false
        edition := "Беломорские старины и духовные стихи: Собрание А. В. Маркова. СПб.: Дмитрий Буланин, 2002"
        place := "С. 523–524, стихи 124–147" }
    intake := W3043666017_intake }

/-- note 7: the singer's words on the hero's lack of restraint. -/
def R79d81c796095ce3d : Record TextAttestation :=
  { value :=
      { subject := "Дунай и Настасья"
        content := "…не мог утерпеть тогда доброй молодец"
        verbatim := true
        edition := "Былины: в 25 т. СПб.: Наука; М.: Классика, 2001. Т. 1: Былины Печоры"
        place := "С. 538" }
    intake := W3043666017_intake }

/-- note 8: Dunay's boast at the feast. -/
def Ra165229418978abe : Record TextAttestation :=
  { value :=
      { subject := "«Дунай и Настасья»"
        content := "На пиру Дунаюшка росхвастался: / “Во всем городе во Киеве / Нет такого молодца на Дуная Ивановича: / Сам себя женил, а дру́га подарил”"
        verbatim := true
        edition := "Онежские былины, записанные Александром Федоровичем Гильфердингом летом 1871 года. СПб., 1873. Т. 1"
        place := "Былина 94. Стб. 566" }
    intake := W3043666017_intake }

/-- note 9: why Dunay kills Nastasya, in the paper's paraphrase. -/
def Re7933ea68282b332 : Record TextAttestation :=
  { value :=
      { subject := "Дунай и Настасья"
        content := "Дунай убивает Настасью именно из-за ее гордости и хвастовства"
        verbatim := false
        edition := "Беломорские старины и духовные стихи: Собрание А. В. Маркова. СПб.: Дмитрий Буланин, 2002"
        place := "С. 75" }
    intake := W3043666017_intake }

end Organum

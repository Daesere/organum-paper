import Organum.Core
import Organum.W2898260170

namespace Organum

/-- how this file came in. -/
def W4322212416_intake : Intake :=
  { source := "sha256:48deceaef53f779903483e2047e334429aad90603c89921e76dc2610ab2df498", entered := "2026-12-20",
    route := "formaliser:claude-opus-5-5+52b1a0aa7f82+organum@v0.2.0+39497f070407", submitter := "organum-reader" }

/-- an interview study as a paper describes it: whom it asked, how they were chosen, how the
    interviews were held and how they were analysed. It differs from `PatientCohort`, which
    describes patients followed for an outcome: here the members are people who were interviewed,
    and the data are their words. -/
structure QualitativeInterviewStudy where
  /-- the aim, as stated -/
  aim : String
  /-- the population the study is about, as stated -/
  population : String
  /-- the condition for being selected as a main participant, as stated -/
  eligibility : String
  /-- how participants were sampled, as stated -/
  sampling : String
  /-- when data collection stopped, as stated -/
  stopping : String
  /-- the groups interviewed, each with its stated number of people -/
  groups : List (String × Nat)
  /-- the stated number of interviews -/
  interviews : Nat
  /-- where the interviews were held, as stated -/
  setting : String
  /-- when the interviews were held, as stated -/
  period : String
  /-- the form of the interviews, as stated -/
  form : String
  /-- the main questions asked, each with the group it was put to -/
  questions : List (String × String)
  /-- each statement the paper makes about its method of analysis -/
  analysis : List String
  /-- the steps reported in support of trustworthiness -/
  trustworthiness : List String
  /-- the limitations the authors state -/
  limitations : List String
  /-- where the description comes from -/
  origin : ReportedOrigin

/-- when an interview took place relative to an operation. -/
inductive OperationTiming where
  /-- before the operation -/
  | before
  /-- during the operation -/
  | during
  /-- after the operation -/
  | after

/-- the capacity in which a person was interviewed about an operation. -/
inductive IntervieweeCapacity where
  /-- as a relative of a patient: the relationship and the type of surgery as printed, and the
      time of the interview relative to the surgery -/
  | relative (relationship : String) (surgery : String) (timing : OperationTiming)
  /-- as a health professional, with the profession as printed -/
  | professional (profession : String)

/-- one row of a table of interview participants. It differs from
    `QualitativeInterviewStudy`, which describes the whole study: this is one person in it. -/
structure IntervieweeRow where
  /-- the participant's number in the paper -/
  number : Nat
  /-- gender, as printed -/
  gender : String
  /-- age in years -/
  ageYears : Nat
  /-- the capacity in which the person was interviewed -/
  capacity : IntervieweeCapacity

/-- the participants of an interview study, listed one by one. -/
structure IntervieweeTable where
  /-- the study they took part in -/
  study : QualitativeInterviewStudy
  /-- the rows, in the order printed -/
  rows : List IntervieweeRow
  /-- the part of the paper that gives the table -/
  statedIn : String

/-- how many codes and categories a content analysis is reported to have produced. It holds
    the stated numbers only; the categories themselves are held by `DerivedMainCategory`. -/
structure CodingTally where
  /-- the study analysed -/
  study : QualitativeInterviewStudy
  /-- each kind of unit with its stated number -/
  counts : List (String × Nat)
  /-- the part of the paper that gives the numbers -/
  statedIn : String

/-- a main category that a content analysis derived from its data, with the categories below it.
    It differs from a category chosen beforehand to read the material with: this one is a result
    of the analysis. -/
structure DerivedMainCategory where
  /-- the study it was derived in -/
  study : QualitativeInterviewStudy
  /-- the name of the main category, as printed -/
  name : String
  /-- the generic categories under it, each with its subcategories, as printed -/
  generic : List (String × List String)
  /-- the part of the paper that gives the hierarchy -/
  statedIn : String

/-- what the authors of a study say, in their own words, on a topic of their analysis. It differs
    from `InterviewExcerpt`, which holds a participant's words: this holds the authors' account. -/
structure AnalystAccount where
  /-- what the account is about -/
  topic : String
  /-- the authors' words -/
  wording : String
  /-- the study whose data the account summarises; `none` if it is not given as a summary of
      one study's data -/
  study : Option QualitativeInterviewStudy
  /-- the part of the paper that gives it -/
  statedIn : String
  /-- where the content of the account comes from -/
  origin : ReportedOrigin

/-- words of an interviewee as a paper prints them. It differs from a remark quoted in its
    original language: the printed words may be a translation, and the excerpt keeps the
    participant's number and the category it is printed under. -/
structure InterviewExcerpt where
  /-- the study the interview belongs to -/
  study : QualitativeInterviewStudy
  /-- the participant's number; `none` if not stated -/
  participant : Option Nat
  /-- the participant's role as printed with the excerpt; `none` if not stated -/
  speaker : Option String
  /-- the words as printed -/
  words : String
  /-- the generic category the excerpt is printed under; `none` if not stated -/
  placedUnder : Option String
  /-- the part of the paper that prints it -/
  statedIn : String

/-- the interview study on the expectations of families of patients undergoing surgery. -/
def surgeryFamilyInterviewStudy : QualitativeInterviewStudy :=
  { aim := "to explain the expectations of the families of patients undergoing surgery"
    population := "the families of patients undergoing surgery"
    eligibility := "a family member was soon undergoing surgery, was currently undergoing surgery, or had a short period after surgery"
    sampling := "purposive sampling; an attempt was made to observe maximum variation"
    stopping := "data collection was completed when all categories were finished and no new categories appeared"
    groups := [("patients' family members", 25), ("nurses", 3), ("surgeon", 1)]
    interviews := 29
    setting := "at the hospital, mainly in surgery wards; private and public hospitals in Tehran, Iran; the hospitals are not named"
    period := "2019"
    form := "in-depth, semi-structured personal interviews with open questions, conducted by the first author, lasting 30 to 60 minutes, recorded and transcribed up to 24 hours after the interview"
    questions :=
      [ ("family", "What is your experience or feeling about your family member's surgery?"),
        ("family", "What effect does the family member surgery have on your life?"),
        ("family", "What do you expect from the surgery?"),
        ("family", "What do you expect from a nurse, doctor, or hospital?"),
        ("nurses and surgeon", "What do families expect from surgery?"),
        ("nurses and surgeon", "What effect does surgery have on families?"),
        ("nurses and surgeon", "How does the family experience surgery?"),
        ("nurses and surgeon", "What does the family expect from a doctor, nurse, or hospital?") ]
    analysis :=
      [ "conventional content analysis method",
        "the Elo and Kyngas model (18): open coding, category-making, and abstraction",
        "the categories were then identified by deductive content analysis and by data interpretation" ]
    trustworthiness :=
      [ "maximum variation in sampling attempted",
        "member check",
        "long-term engagement with the data",
        "an external researcher was asked to comment on the data",
        "results given to individuals outside the sample who had family surgery experiences, and the findings compared and confirmed" ]
    limitations :=
      [ "the stress of the families and the in-hospital interview might affect their interviews or responses",
        "restricted access to some articles in full text",
        "conducted only on family members of patients undergoing surgery and cannot be generalized to other families" ]
    origin := .thisPaper }

/-- the study the claim rests on. -/
def Re0995148bc9e15b6 : Record QualitativeInterviewStudy :=
  { value := surgeryFamilyInterviewStudy
    intake := W4322212416_intake }

/-- the 29 participants, as listed in Table 3. -/
def Ra0d72a45b1611c4d : Record IntervieweeTable :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        rows :=
          [ ⟨1, "Male", 70, .relative "Brother" "Femur fracture" .after⟩,
            ⟨2, "Male", 39, .relative "Spouse" "Breast cancer" .after⟩,
            ⟨3, "Female", 45, .relative "Child" "Spinal canal stenosis" .during⟩,
            ⟨4, "Female", 40, .relative "Sister" "Cesarean section" .after⟩,
            ⟨5, "Male", 60, .relative "Father" "Cleft palate repair" .after⟩,
            ⟨6, "Female", 50, .relative "Sister" "Hysterectomy" .after⟩,
            ⟨7, "Female", 45, .relative "Sister" "Leg fracture" .after⟩,
            ⟨8, "Female", 37, .relative "Sister" "Leg fracture" .after⟩,
            ⟨9, "Female", 56, .relative "Child" "Hemorrhoids" .after⟩,
            ⟨10, "Female", 25, .relative "Child" "Pelvic fracture" .after⟩,
            ⟨11, "Female", 41, .relative "Child" "Laminectomy" .during⟩,
            ⟨12, "Male", 77, .relative "Spouse" "Laminectomy" .during⟩,
            ⟨13, "Male", 48, .relative "Spouse" "Cervical herniated disc" .after⟩,
            ⟨14, "Female", 36, .relative "Sister" "Cesarean section" .after⟩,
            ⟨15, "Male", 35, .relative "Spouse" "Cesarean section" .after⟩,
            ⟨16, "Female", 55, .relative "Child" "Pelvic fracture" .after⟩,
            ⟨17, "Female", 33, .relative "Child" "Leg fracture" .before⟩,
            ⟨18, "Female", 51, .relative "Sister" "Hysterectomy" .after⟩,
            ⟨19, "Male", 30, .relative "Child" "Hysterectomy" .after⟩,
            ⟨20, "Female", 47, .relative "Mother" "Cesarean section" .after⟩,
            ⟨21, "Female", 40, .relative "Sister" "Cesarean section" .after⟩,
            ⟨22, "Female", 62, .relative "Sister" "Bowel surgery due to cancer" .after⟩,
            ⟨23, "Female", 60, .relative "Mother" "Ovarian cysts" .before⟩,
            ⟨24, "Female", 33, .relative "Child" "Bone structure repair" .after⟩,
            ⟨25, "Male", 26, .relative "Child" "Bone structure repair" .after⟩,
            ⟨26, "Female", 33, .professional "Nurse"⟩,
            ⟨27, "Male", 24, .professional "Nurse"⟩,
            ⟨28, "Female", 28, .professional "Nurse"⟩,
            ⟨29, "Female", 42, .professional "Physician"⟩ ]
        statedIn := "Table 3" }
    intake := W4322212416_intake }

/-- the stated numbers of codes and categories. The text says 36 subcategories; Table 4 as
    printed lists 35. -/
def R55b243c520b0f111 : Record CodingTally :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        counts :=
          [ ("primary codes without overlap", 811),
            ("primary codes with overlap", 446),
            ("subcategories", 36),
            ("generic categories", 11),
            ("main categories", 4) ]
        statedIn := "Results; also Abstract" }
    intake := W4322212416_intake }

/-- the first main category, as in Table 4. -/
def R893ee2a10a987d0a : Record DerivedMainCategory :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        name := "Endless confusion"
        generic :=
          [ ("Struggle to be optimistic",
              ["Fantasy expectations", "magnified hope"]),
            ("Trapped in a cage of tension",
              ["Bitter acceptance of surgery", "being swallowed by ambiguous circumstances", "self-blame"]),
            ("Struggle to calm down",
              ["Choosing spirituality", "ignoring worry", "aimless and scattered look for information",
               "looking forward to the end", "looking for help", "involuntary recalling of past memories"]),
            ("Struggle to be seen",
              ["Fearing", "always being ignored"]),
            ("Lasting disappointment",
              ["Intentional ignorance of the family", "meaninglessness expectations"]) ]
        statedIn := "Table 4" }
    intake := W4322212416_intake }

/-- the second main category, as in Table 4. -/
def R6f2bcfffdba060e3 : Record DerivedMainCategory :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        name := "Giving the family a share in the care"
        generic :=
          [ ("Family control over the care",
              ["Notifying the family of all the care details", "obtaining information from the family",
               "access to the healthcare team"]),
            ("Valuing the comments of family",
              ["Pain control as the basis of care", "doing things well"]) ]
        statedIn := "Table 4" }
    intake := W4322212416_intake }

/-- the third main category, as in Table 4. -/
def R5733ed72f89e7643 : Record DerivedMainCategory :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        name := "Exaggerated focus on obvious behaviors"
        generic :=
          [ ("Fear of not seeing cooperation",
              ["Absence of care coordination", "teamwork skills failure"]),
            ("Seeking sympathy",
              ["Being wishful for the nurse's friendliness", "trying to empathize with the nurse",
               "desire to play the advocate role by the nurse", "trying to trust the nurse",
               "hope for the physician's compassion", "considering the patient as a human being"]) ]
        statedIn := "Table 4" }
    intake := W4322212416_intake }

/-- the fourth main category, as in Table 4. The text calls its first generic category both
    "permanent" and "constant" connection with the patient. -/
def R041d259d0f63aa5f : Record DerivedMainCategory :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        name := "Accepting the existence of the family"
        generic :=
          [ ("Permanent connection with the patient",
              ["Always be informed of the patient's condition",
               "a constant presence at the patient's bedside"]),
            ("Pleasant environment",
              ["Tolerable atmosphere", "comfort", "financial concerns", "privacy",
               "controlling obvious mistakes"]) ]
        statedIn := "Table 4" }
    intake := W4322212416_intake }

/-- the authors on the first main category: families try to be seen, usually without success. -/
def R46aadf9f55fa072c : Record AnalystAccount :=
  { value :=
      { topic := "main category: Endless confusion"
        wording := "This main category is about the difficult conditions that the family experiences. They face high stress and, at the same time, try to be seen; however, the effort is usually unsuccessful."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.1"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on families not being given the opportunity to speak. -/
def Rb07ffb20fd0b9306 : Record AnalystAccount :=
  { value :=
      { topic := "generic category: Struggle to be seen"
        wording := "Nurses and physicians do not give families the opportunity to express reasonable demands. Sometimes, the family is afraid of expressing a protest. They do not find a supporter and are concerned about losing the services they receive."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.1 (d)"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on participants' reports that family needs were ignored. -/
def R88722a8ae1d23b60 : Record AnalystAccount :=
  { value :=
      { topic := "generic category: Struggle to be seen"
        wording := "Many participants pointed out that the nurse or physicians explicitly ignored family needs."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.1 (d)"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on what makes the family feel hopeless. -/
def Rfd22fa432d364194 : Record AnalystAccount :=
  { value :=
      { topic := "generic category: Lasting disappointment"
        wording := "The nurse's failure to meet the family's needs, the belief that the family should not expect, and ignoring the family cause the family to feel hopeless."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.1 (e)"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on the second main category: involvement, being asked, being informed. -/
def R7f2553a22f0eda37 : Record AnalystAccount :=
  { value :=
      { topic := "main category: Giving the Family a Share in Care"
        wording := "The family expects to be involved in the care, to be asked for their opinion, and to be informed of all details."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.2"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on the family's opinion in patient care. -/
def Rd2bb2d8626e9be0f : Record AnalystAccount :=
  { value :=
      { topic := "main category: Giving the Family a Share in Care"
        wording := "The second part of the main category is that the family expects their opinion to be included in patient care."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Discussion"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on the relation between nurses and families. -/
def R4e8351a99aa8731b : Record AnalystAccount :=
  { value :=
      { topic := "generic category: Seeking sympathy"
        wording := "The codes suggest that nurses need to change their behavior to establish new relationships with the family and depart from the previous stereotyped patterns. Perceiving carelessness, violence, and disrespect are major barriers to effective nurse-family interaction and deprive families of their confidence. Nevertheless, nurses find themselves unable to meet much of the family's expectations."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.3 (b)"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on whose behaviour the family focuses on when seeking empathy. -/
def R27954c0311b75f04 : Record AnalystAccount :=
  { value :=
      { topic := "main category: Exaggerated Focus on Obvious Behaviors"
        wording := "Again, the family focuses on the behavior of the nurse and the doctor, especially the nurse. Based on that, they judge whether they receive the sense of kindness, compassion, attention, and, ultimately, the empathy they need."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Discussion"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on the fourth main category, as given in the Results. -/
def R18705e390e34314d : Record AnalystAccount :=
  { value :=
      { topic := "main category: Accepting the Existence of the Family"
        wording := "This main category implies that the hospital setting must be designed in a way that at least one family member can constantly stay beside the patient, and the comfort of the family is also important."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Results, section 4.4"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on the fourth main category, as given in the Discussion. -/
def R92899e64171f2c54 : Record AnalystAccount :=
  { value :=
      { topic := "main category: Accepting the Existence of the Family"
        wording := "The fourth main category shows that the hospital staff should accept the presence of the family in the hospital. It means that they do not neglect the family, the needs of the family are important to them, and they provide facilities that benefit the presence of the family."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Discussion"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on families expecting to be heard. -/
def Rcfa99041b25089d5 : Record AnalystAccount :=
  { value :=
      { topic := "what families expect"
        wording := "In the end, families expect to be heard and supported. This issue requires that healthcare staff spends time."
        study := some surgeryFamilyInterviewStudy
        statedIn := "Discussion"
        origin := .thisPaper }
    intake := W4322212416_intake }

/-- the authors on the part of nurses in meeting expectations, given with a citation. -/
def R91b37fe9349af0af : Record AnalystAccount :=
  { value :=
      { topic := "the part of nurses in meeting the family's expectations"
        wording := "Overall, it is up to the nurses to meet a large part of the family's expectations because the nurse spends most of his/her time with them and has an understanding of the care environment that other staff lack (13)."
        study := none
        statedIn := "Discussion"
        origin := .cited "13. Laryionava K, Pfeil TA, Dietrich M, Reiter-Theil S, Hiddemann W, Winkler EC. The second patient? Family members of cancer patients and their role in end-of-life decision making. BMC Palliat Care. 2018;17(1):29." }
    intake := W4322212416_intake }

/-- a family member on not being cared about by the nurse. -/
def R994214b52b4b4798 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 8
        speaker := some "a family member"
        words := "I always have to thank because the nurse does not care about me. Maybe, the nurse stubbornly does not do my job."
        placedUnder := some "Struggle to be seen"
        statedIn := "Results, section 4.1 (d)" }
    intake := W4322212416_intake }

/-- a family member on having to beg nurses. -/
def R11f9b06791d7ee56 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 22
        speaker := some "a family member"
        words := "We have to beg the nurses to take care of our patients."
        placedUnder := some "Struggle to be seen"
        statedIn := "Results, section 4.1 (d)" }
    intake := W4322212416_intake }

/-- a meaning unit on fear of the nurse, as printed in the sample memo. -/
def R7fc3369c555e02b6 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := none
        speaker := none
        words := "I think that I have to respect her/him a lot in order to take care of my patient. I am afraid the nurse will stumble on me because I had an experience in a public hospital. I am afraid the nurse stumbles and does not do my job."
        placedUnder := none
        statedIn := "Table 1" }
    intake := W4322212416_intake }

/-- a meaning unit on fear of the nurse, as printed in the example of data analysis, where the
    first sentence is worded differently from Table 1. -/
def Re7e492d108fbf872 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := none
        speaker := none
        words := "I think that in order for the nurse to take care of my patient, I have to respect her a lot. I am afraid the nurse will stumble on me because I had an experience in a public hospital. I am afraid the nurse stumbles and does not do my job."
        placedUnder := some "Struggle to be seen"
        statedIn := "Table 2" }
    intake := W4322212416_intake }

/-- a family member on being told about the patient's condition. -/
def Rfd3a952fb20511e9 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 21
        speaker := some "a family member"
        words := "They must let us know about our patient's condition."
        placedUnder := some "Family control over care"
        statedIn := "Results, section 4.2 (a)" }
    intake := W4322212416_intake }

/-- a family member on how hospital staff should see the patient. -/
def R21ba2920897e2e9e : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 7
        speaker := some "a family member"
        words := "I expect the hospital staff to not see the patient as a tool or a repetitive thing."
        placedUnder := some "Seeking sympathy"
        statedIn := "Results, section 4.3 (b)" }
    intake := W4322212416_intake }

/-- a nurse on interaction with families. -/
def Raabfc04fe6564a2d : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 26
        speaker := some "a nurse"
        words := "You have to introduce yourself. You should tell the families that if you have a problem, inform me. Interaction is essential."
        placedUnder := some "Seeking sympathy"
        statedIn := "Results, section 4.3 (b)" }
    intake := W4322212416_intake }

/-- a family member on being understood and being allowed to be with the patient. -/
def R812b4d3e34fc67d0 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 2
        speaker := some "a family member"
        words := "I expect the hospital to understand. The nurses understand that the patient needs me to be there."
        placedUnder := some "Constant connection with the patient"
        statedIn := "Results, section 4.4 (a)" }
    intake := W4322212416_intake }

/-- a family member on the lack of a place to wait. -/
def Rcf8d33b9e2d869d8 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 14
        speaker := some "a family member"
        words := "We sat down in the lobby since the morning we arrived. There is no waiting room to sit there."
        placedUnder := some "Pleasant environment"
        statedIn := "Results, section 4.4 (b)" }
    intake := W4322212416_intake }

/-- a family member on the lack of a place to rest. -/
def Rc0b97a63fdf50ff6 : Record InterviewExcerpt :=
  { value :=
      { study := surgeryFamilyInterviewStudy
        participant := some 3
        speaker := some "a family member"
        words := "If I want to stay the night, I do not know where to rest."
        placedUnder := some "Pleasant environment"
        statedIn := "Results, section 4.4 (b)" }
    intake := W4322212416_intake }

end Organum

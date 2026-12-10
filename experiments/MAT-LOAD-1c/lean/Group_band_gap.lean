import Organum

/-!
# band_gap: the chemical system [["Co", "Li", "O", "P"]]

194 observations, kind simulation, each attributed to its Materials Project ID
and release in the source table.
-/

namespace GroupBandGap

/-- The elements of the chemical system. -/
inductive Label.system where
  | «Ag»
  | «Al»
  | «B»
  | «Ba»
  | «Bi»
  | «C»
  | «Ca»
  | «Cd»
  | «Ce»
  | «Cl»
  | «Co»
  | «Cr»
  | «Cu»
  | «F»
  | «Fe»
  | «Ga»
  | «Ge»
  | «H»
  | «Hf»
  | «I»
  | «K»
  | «La»
  | «Li»
  | «Mg»
  | «Mn»
  | «Mo»
  | «N»
  | «Na»
  | «Nb»
  | «Ni»
  | «O»
  | «P»
  | «Pb»
  | «Rb»
  | «Re»
  | «S»
  | «Sb»
  | «Se»
  | «Si»
  | «Sn»
  | «Sr»
  | «Ta»
  | «Te»
  | «Ti»
  | «U»
  | «V»
  | «W»
  | «Y»
  | «Zn»
  | «Zr»
  deriving DecidableEq, Repr

/-- The conditions: the chemical system, as a finite set of elements. -/
structure Feat where
  system : Finset Label.system
  deriving DecidableEq

/-- The unit of every value. -/
def unit : Organum.U := Organum.Materials.U.eV (-22)

/-- The named sources. -/
def sources : List Organum.SourceEntry := [
  { source := ⟨18915⟩, name := "mp-18915, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-18915" },
  { source := ⟨22042⟩, name := "mp-22042, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-22042" },
  { source := ⟨25889⟩, name := "mp-25889, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-25889" },
  { source := ⟨25953⟩, name := "mp-25953, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-25953" },
  { source := ⟨25995⟩, name := "mp-25995, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-25995" },
  { source := ⟨25996⟩, name := "mp-25996, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-25996" },
  { source := ⟨26015⟩, name := "mp-26015, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26015" },
  { source := ⟨26017⟩, name := "mp-26017, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26017" },
  { source := ⟨26021⟩, name := "mp-26021, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26021" },
  { source := ⟨26087⟩, name := "mp-26087, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26087" },
  { source := ⟨26088⟩, name := "mp-26088, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26088" },
  { source := ⟨26089⟩, name := "mp-26089, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26089" },
  { source := ⟨26135⟩, name := "mp-26135, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26135" },
  { source := ⟨26177⟩, name := "mp-26177, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26177" },
  { source := ⟨26197⟩, name := "mp-26197, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26197" },
  { source := ⟨26201⟩, name := "mp-26201, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26201" },
  { source := ⟨26203⟩, name := "mp-26203, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26203" },
  { source := ⟨26204⟩, name := "mp-26204, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26204" },
  { source := ⟨26333⟩, name := "mp-26333, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26333" },
  { source := ⟨26359⟩, name := "mp-26359, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26359" },
  { source := ⟨26361⟩, name := "mp-26361, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26361" },
  { source := ⟨26406⟩, name := "mp-26406, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26406" },
  { source := ⟨26423⟩, name := "mp-26423, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26423" },
  { source := ⟨26456⟩, name := "mp-26456, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26456" },
  { source := ⟨26515⟩, name := "mp-26515, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26515" },
  { source := ⟨26551⟩, name := "mp-26551, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26551" },
  { source := ⟨26567⟩, name := "mp-26567, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26567" },
  { source := ⟨26639⟩, name := "mp-26639, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26639" },
  { source := ⟨26647⟩, name := "mp-26647, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26647" },
  { source := ⟨26757⟩, name := "mp-26757, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26757" },
  { source := ⟨26847⟩, name := "mp-26847, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26847" },
  { source := ⟨26861⟩, name := "mp-26861, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26861" },
  { source := ⟨26919⟩, name := "mp-26919, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26919" },
  { source := ⟨26925⟩, name := "mp-26925, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26925" },
  { source := ⟨26989⟩, name := "mp-26989, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26989" },
  { source := ⟨26991⟩, name := "mp-26991, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26991" },
  { source := ⟨26995⟩, name := "mp-26995, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26995" },
  { source := ⟨26997⟩, name := "mp-26997, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-26997" },
  { source := ⟨27043⟩, name := "mp-27043, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-27043" },
  { source := ⟨27045⟩, name := "mp-27045, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-27045" },
  { source := ⟨31557⟩, name := "mp-31557, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-31557" },
  { source := ⟨31560⟩, name := "mp-31560, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-31560" },
  { source := ⟨31600⟩, name := "mp-31600, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-31600" },
  { source := ⟨31603⟩, name := "mp-31603, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-31603" },
  { source := ⟨31604⟩, name := "mp-31604, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-31604" },
  { source := ⟨31614⟩, name := "mp-31614, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-31614" },
  { source := ⟨504230⟩, name := "mp-504230, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-504230" },
  { source := ⟨504262⟩, name := "mp-504262, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-504262" },
  { source := ⟨504263⟩, name := "mp-504263, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-504263" },
  { source := ⟨504376⟩, name := "mp-504376, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-504376" },
  { source := ⟨540064⟩, name := "mp-540064, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-540064" },
  { source := ⟨540133⟩, name := "mp-540133, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-540133" },
  { source := ⟨540257⟩, name := "mp-540257, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-540257" },
  { source := ⟨540469⟩, name := "mp-540469, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-540469" },
  { source := ⟨540530⟩, name := "mp-540530, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-540530" },
  { source := ⟨583967⟩, name := "mp-583967, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-583967" },
  { source := ⟨583985⟩, name := "mp-583985, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-583985" },
  { source := ⟨584122⟩, name := "mp-584122, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584122" },
  { source := ⟨584239⟩, name := "mp-584239, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584239" },
  { source := ⟨584450⟩, name := "mp-584450, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584450" },
  { source := ⟨584674⟩, name := "mp-584674, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584674" },
  { source := ⟨584742⟩, name := "mp-584742, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584742" },
  { source := ⟨584817⟩, name := "mp-584817, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584817" },
  { source := ⟨584942⟩, name := "mp-584942, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-584942" },
  { source := ⟨690004⟩, name := "mp-690004, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-690004" },
  { source := ⟨697726⟩, name := "mp-697726, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-697726" },
  { source := ⟨699346⟩, name := "mp-699346, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-699346" },
  { source := ⟨705277⟩, name := "mp-705277, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705277" },
  { source := ⟨705301⟩, name := "mp-705301, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705301" },
  { source := ⟨705332⟩, name := "mp-705332, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705332" },
  { source := ⟨705336⟩, name := "mp-705336, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705336" },
  { source := ⟨705362⟩, name := "mp-705362, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705362" },
  { source := ⟨705372⟩, name := "mp-705372, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705372" },
  { source := ⟨705373⟩, name := "mp-705373, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705373" },
  { source := ⟨705379⟩, name := "mp-705379, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705379" },
  { source := ⟨705429⟩, name := "mp-705429, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-705429" },
  { source := ⟨727147⟩, name := "mp-727147, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-727147" },
  { source := ⟨729135⟩, name := "mp-729135, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-729135" },
  { source := ⟨752622⟩, name := "mp-752622, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-752622" },
  { source := ⟨752664⟩, name := "mp-752664, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-752664" },
  { source := ⟨753554⟩, name := "mp-753554, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-753554" },
  { source := ⟨753562⟩, name := "mp-753562, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-753562" },
  { source := ⟨753577⟩, name := "mp-753577, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-753577" },
  { source := ⟨753786⟩, name := "mp-753786, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-753786" },
  { source := ⟨753804⟩, name := "mp-753804, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-753804" },
  { source := ⟨753924⟩, name := "mp-753924, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-753924" },
  { source := ⟨754127⟩, name := "mp-754127, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-754127" },
  { source := ⟨754170⟩, name := "mp-754170, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-754170" },
  { source := ⟨754697⟩, name := "mp-754697, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-754697" },
  { source := ⟨756993⟩, name := "mp-756993, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-756993" },
  { source := ⟨757007⟩, name := "mp-757007, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757007" },
  { source := ⟨757018⟩, name := "mp-757018, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757018" },
  { source := ⟨757366⟩, name := "mp-757366, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757366" },
  { source := ⟨757368⟩, name := "mp-757368, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757368" },
  { source := ⟨757369⟩, name := "mp-757369, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757369" },
  { source := ⟨757405⟩, name := "mp-757405, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757405" },
  { source := ⟨757411⟩, name := "mp-757411, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757411" },
  { source := ⟨757437⟩, name := "mp-757437, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757437" },
  { source := ⟨757506⟩, name := "mp-757506, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757506" },
  { source := ⟨757520⟩, name := "mp-757520, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757520" },
  { source := ⟨757563⟩, name := "mp-757563, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757563" },
  { source := ⟨757630⟩, name := "mp-757630, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757630" },
  { source := ⟨757650⟩, name := "mp-757650, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757650" },
  { source := ⟨757672⟩, name := "mp-757672, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757672" },
  { source := ⟨757776⟩, name := "mp-757776, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757776" },
  { source := ⟨757780⟩, name := "mp-757780, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757780" },
  { source := ⟨757804⟩, name := "mp-757804, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757804" },
  { source := ⟨757807⟩, name := "mp-757807, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757807" },
  { source := ⟨757831⟩, name := "mp-757831, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757831" },
  { source := ⟨757837⟩, name := "mp-757837, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757837" },
  { source := ⟨757839⟩, name := "mp-757839, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757839" },
  { source := ⟨757848⟩, name := "mp-757848, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757848" },
  { source := ⟨757869⟩, name := "mp-757869, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757869" },
  { source := ⟨757880⟩, name := "mp-757880, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757880" },
  { source := ⟨757894⟩, name := "mp-757894, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757894" },
  { source := ⟨757902⟩, name := "mp-757902, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757902" },
  { source := ⟨757928⟩, name := "mp-757928, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757928" },
  { source := ⟨757936⟩, name := "mp-757936, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757936" },
  { source := ⟨757938⟩, name := "mp-757938, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757938" },
  { source := ⟨757962⟩, name := "mp-757962, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757962" },
  { source := ⟨757969⟩, name := "mp-757969, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-757969" },
  { source := ⟨758022⟩, name := "mp-758022, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758022" },
  { source := ⟨758064⟩, name := "mp-758064, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758064" },
  { source := ⟨758067⟩, name := "mp-758067, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758067" },
  { source := ⟨758092⟩, name := "mp-758092, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758092" },
  { source := ⟨758248⟩, name := "mp-758248, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758248" },
  { source := ⟨758304⟩, name := "mp-758304, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758304" },
  { source := ⟨758309⟩, name := "mp-758309, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758309" },
  { source := ⟨758373⟩, name := "mp-758373, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758373" },
  { source := ⟨758543⟩, name := "mp-758543, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758543" },
  { source := ⟨758552⟩, name := "mp-758552, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758552" },
  { source := ⟨758783⟩, name := "mp-758783, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-758783" },
  { source := ⟨759062⟩, name := "mp-759062, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-759062" },
  { source := ⟨761656⟩, name := "mp-761656, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-761656" },
  { source := ⟨761780⟩, name := "mp-761780, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-761780" },
  { source := ⟨762018⟩, name := "mp-762018, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-762018" },
  { source := ⟨762034⟩, name := "mp-762034, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-762034" },
  { source := ⟨764732⟩, name := "mp-764732, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-764732" },
  { source := ⟨765347⟩, name := "mp-765347, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-765347" },
  { source := ⟨766426⟩, name := "mp-766426, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-766426" },
  { source := ⟨766451⟩, name := "mp-766451, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-766451" },
  { source := ⟨766459⟩, name := "mp-766459, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-766459" },
  { source := ⟨766523⟩, name := "mp-766523, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-766523" },
  { source := ⟨766811⟩, name := "mp-766811, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-766811" },
  { source := ⟨766880⟩, name := "mp-766880, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-766880" },
  { source := ⟨769575⟩, name := "mp-769575, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-769575" },
  { source := ⟨772438⟩, name := "mp-772438, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-772438" },
  { source := ⟨772516⟩, name := "mp-772516, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-772516" },
  { source := ⟨772654⟩, name := "mp-772654, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-772654" },
  { source := ⟨773159⟩, name := "mp-773159, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-773159" },
  { source := ⟨774352⟩, name := "mp-774352, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-774352" },
  { source := ⟨775012⟩, name := "mp-775012, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-775012" },
  { source := ⟨775324⟩, name := "mp-775324, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-775324" },
  { source := ⟨775872⟩, name := "mp-775872, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-775872" },
  { source := ⟨776223⟩, name := "mp-776223, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-776223" },
  { source := ⟨776295⟩, name := "mp-776295, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-776295" },
  { source := ⟨776308⟩, name := "mp-776308, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-776308" },
  { source := ⟨778006⟩, name := "mp-778006, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-778006" },
  { source := ⟨778384⟩, name := "mp-778384, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-778384" },
  { source := ⟨778815⟩, name := "mp-778815, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-778815" },
  { source := ⟨780435⟩, name := "mp-780435, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-780435" },
  { source := ⟨780586⟩, name := "mp-780586, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-780586" },
  { source := ⟨780762⟩, name := "mp-780762, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-780762" },
  { source := ⟨807720⟩, name := "mp-807720, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-807720" },
  { source := ⟨818640⟩, name := "mp-818640, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-818640" },
  { source := ⟨863373⟩, name := "mp-863373, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863373" },
  { source := ⟨863378⟩, name := "mp-863378, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863378" },
  { source := ⟨863381⟩, name := "mp-863381, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863381" },
  { source := ⟨863386⟩, name := "mp-863386, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863386" },
  { source := ⟨863390⟩, name := "mp-863390, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863390" },
  { source := ⟨863391⟩, name := "mp-863391, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863391" },
  { source := ⟨863395⟩, name := "mp-863395, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-863395" },
  { source := ⟨889033⟩, name := "mp-889033, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-889033" },
  { source := ⟨1013912⟩, name := "mp-1013912, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1013912" },
  { source := ⟨1013953⟩, name := "mp-1013953, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1013953" },
  { source := ⟨1101526⟩, name := "mp-1101526, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1101526" },
  { source := ⟨1101531⟩, name := "mp-1101531, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1101531" },
  { source := ⟨1176778⟩, name := "mp-1176778, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1176778" },
  { source := ⟨1176782⟩, name := "mp-1176782, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1176782" },
  { source := ⟨1176783⟩, name := "mp-1176783, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1176783" },
  { source := ⟨1176787⟩, name := "mp-1176787, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1176787" },
  { source := ⟨1176798⟩, name := "mp-1176798, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1176798" },
  { source := ⟨1306746⟩, name := "mp-1306746, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1306746" },
  { source := ⟨1311311⟩, name := "mp-1311311, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1311311" },
  { source := ⟨1569230⟩, name := "mp-1569230, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1569230" },
  { source := ⟨1575669⟩, name := "mp-1575669, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1575669" },
  { source := ⟨1639240⟩, name := "mp-1639240, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1639240" },
  { source := ⟨1642784⟩, name := "mp-1642784, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1642784" },
  { source := ⟨1643968⟩, name := "mp-1643968, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1643968" },
  { source := ⟨1647114⟩, name := "mp-1647114, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1647114" },
  { source := ⟨1661354⟩, name := "mp-1661354, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1661354" },
  { source := ⟨1662129⟩, name := "mp-1662129, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1662129" },
  { source := ⟨1662205⟩, name := "mp-1662205, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1662205" },
  { source := ⟨1662822⟩, name := "mp-1662822, Materials Project release 2026.09.28; derived: band gap from the MP electronic-structure calculation", locator := "https://next-gen.materialsproject.org/materials/mp-1662822" }
]

def obs : List (Organum.Obs Feat unit) := [
  { id := ⟨18915⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨24571000000000000000000⟩, source := ⟨18915⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨22042⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27489000000000003000000⟩, source := ⟨22042⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨25889⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32922000000000002000000⟩, source := ⟨25889⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨25953⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29335000000000000000000⟩, source := ⟨25953⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨25995⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32951000000000000000000⟩, source := ⟨25995⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨25996⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8078000000000000000000⟩, source := ⟨25996⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26015⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32647000000000000000000⟩, source := ⟨26015⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26017⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨7424999999999997000000⟩, source := ⟨26017⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26021⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29248000000000003000000⟩, source := ⟨26021⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26087⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨11106000000000003000000⟩, source := ⟨26087⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26088⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨26088⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26089⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29977000000000000000000⟩, source := ⟨26089⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26135⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8463999999999999000000⟩, source := ⟨26135⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26177⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨921999999999999500000⟩, source := ⟨26177⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26197⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨18192000000000004000000⟩, source := ⟨26197⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26201⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨11451000000000002000000⟩, source := ⟨26201⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26203⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32819999999999996000000⟩, source := ⟨26203⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26204⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨11541000000000000000000⟩, source := ⟨26204⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26333⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29940999999999995000000⟩, source := ⟨26333⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26359⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32344000000000000000000⟩, source := ⟨26359⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26361⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨10286657604678542000000⟩, source := ⟨26361⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26406⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨14178000000000002000000⟩, source := ⟨26406⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26423⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9979999999999999000000⟩, source := ⟨26423⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26456⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨3883000000000000000000⟩, source := ⟨26456⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26515⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31796999999999995000000⟩, source := ⟨26515⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26551⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25118000000000005000000⟩, source := ⟨26551⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26567⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨2668000000000000400000⟩, source := ⟨26567⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26639⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨12396000000000000000000⟩, source := ⟨26639⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26647⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨2174000000000000400000⟩, source := ⟨26647⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26757⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26302000000000000000000⟩, source := ⟨26757⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26847⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6966999999999999000000⟩, source := ⟨26847⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26861⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨16952000000000000000000⟩, source := ⟨26861⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26919⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27419999999999995000000⟩, source := ⟨26919⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26925⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨13687000000000000000000⟩, source := ⟨26925⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26989⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31380000000000000000000⟩, source := ⟨26989⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26991⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30315000000000000000000⟩, source := ⟨26991⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26995⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨13537000000000001000000⟩, source := ⟨26995⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨26997⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨20482000000000000000000⟩, source := ⟨26997⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨27043⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9251000000000003000000⟩, source := ⟨27043⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨27045⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26999000000000000000000⟩, source := ⟨27045⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨31557⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29974000000000000000000⟩, source := ⟨31557⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨31560⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31540000000000000000000⟩, source := ⟨31560⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨31600⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8740000000000000000000⟩, source := ⟨31600⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨31603⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨12302000000000000000000⟩, source := ⟨31603⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨31604⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31026000000000000000000⟩, source := ⟨31604⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨31614⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9617034734314038000000⟩, source := ⟨31614⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨504230⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30638000000000000000000⟩, source := ⟨504230⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨504262⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨33070000000000000000000⟩, source := ⟨504262⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨504263⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨21437000000000000000000⟩, source := ⟨504263⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨504376⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨22221000000000000000000⟩, source := ⟨504376⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨540064⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9577000000000001000000⟩, source := ⟨540064⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨540133⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6818000000000000000000⟩, source := ⟨540133⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨540257⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32959000000000005000000⟩, source := ⟨540257⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨540469⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29025999999999996000000⟩, source := ⟨540469⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨540530⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28594999999999997000000⟩, source := ⟨540530⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨583967⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨620999999999999300000⟩, source := ⟨583967⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨583985⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨21880000000000000000000⟩, source := ⟨583985⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584122⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28175999999999997000000⟩, source := ⟨584122⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584239⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25679999999999996000000⟩, source := ⟨584239⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584450⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨15143000000000000000000⟩, source := ⟨584450⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584674⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31495000000000000000000⟩, source := ⟨584674⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584742⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨11008000000000002000000⟩, source := ⟨584742⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584817⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨60999999999999940000⟩, source := ⟨584817⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨584942⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨17867000000000000000000⟩, source := ⟨584942⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨690004⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8352999999999999000000⟩, source := ⟨690004⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨697726⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30107999999999997000000⟩, source := ⟨697726⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨699346⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30534000000000000000000⟩, source := ⟨699346⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705277⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32054000000000000000000⟩, source := ⟨705277⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705301⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨12293000000000000000000⟩, source := ⟨705301⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705332⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨705332⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705336⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27885000000000000000000⟩, source := ⟨705336⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705362⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8796999999999999000000⟩, source := ⟨705362⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705372⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨149000000000000240000⟩, source := ⟨705372⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705373⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨705373⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705379⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9000000000000119000⟩, source := ⟨705379⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨705429⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨23657000000000004000000⟩, source := ⟨705429⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨727147⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨727147⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨729135⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨1360000000000001200000⟩, source := ⟨729135⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨752622⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28138000000000000000000⟩, source := ⟨752622⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨752664⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27611999999999997000000⟩, source := ⟨752664⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨753554⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29865000000000000000000⟩, source := ⟨753554⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨753562⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨54000000000000710000⟩, source := ⟨753562⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨753577⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9204999999999999000000⟩, source := ⟨753577⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨753786⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨3112000000000000300000⟩, source := ⟨753786⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨753804⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨5239000000000000000000⟩, source := ⟨753804⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨753924⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨3360999999999999500000⟩, source := ⟨753924⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨754127⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6136999999999999000000⟩, source := ⟨754127⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨754170⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨11067999999999998000000⟩, source := ⟨754170⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨754697⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨24368000000000000000000⟩, source := ⟨754697⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨756993⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32618000000000000000000⟩, source := ⟨756993⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757007⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨757007⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757018⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28051000000000000000000⟩, source := ⟨757018⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757366⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28650999999999995000000⟩, source := ⟨757366⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757368⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27229000000000000000000⟩, source := ⟨757368⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757369⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28826000000000005000000⟩, source := ⟨757369⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757405⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28316000000000000000000⟩, source := ⟨757405⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757411⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29702000000000000000000⟩, source := ⟨757411⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757437⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25608999999999997000000⟩, source := ⟨757437⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757506⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25356000000000000000000⟩, source := ⟨757506⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757520⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25252000000000000000000⟩, source := ⟨757520⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757563⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨594999999999998860000⟩, source := ⟨757563⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757630⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30892000000000000000000⟩, source := ⟨757630⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757650⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26024000000000003000000⟩, source := ⟨757650⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757672⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27779999999999996000000⟩, source := ⟨757672⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757776⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29887000000000000000000⟩, source := ⟨757776⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757780⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨18255000000000000000000⟩, source := ⟨757780⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757804⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31147000000000000000000⟩, source := ⟨757804⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757807⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨23923000000000005000000⟩, source := ⟨757807⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757831⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26475999999999997000000⟩, source := ⟨757831⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757837⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27269000000000000000000⟩, source := ⟨757837⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757839⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25854999999999997000000⟩, source := ⟨757839⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757848⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨22452000000000000000000⟩, source := ⟨757848⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757869⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26359000000000004000000⟩, source := ⟨757869⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757880⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29618000000000000000000⟩, source := ⟨757880⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757894⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨24381999999999997000000⟩, source := ⟨757894⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757902⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29087000000000005000000⟩, source := ⟨757902⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757928⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨24138000000000000000000⟩, source := ⟨757928⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757936⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31546000000000003000000⟩, source := ⟨757936⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757938⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28085999999999998000000⟩, source := ⟨757938⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757962⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28761000000000000000000⟩, source := ⟨757962⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨757969⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32883999999999993000000⟩, source := ⟨757969⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758022⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32239000000000000000000⟩, source := ⟨758022⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758064⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29880000000000000000000⟩, source := ⟨758064⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758067⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8091000000000002000000⟩, source := ⟨758067⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758092⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨23118000000000000000000⟩, source := ⟨758092⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758248⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29506000000000006000000⟩, source := ⟨758248⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758304⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨758304⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758309⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨758309⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758373⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31530000000000005000000⟩, source := ⟨758373⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758543⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30730000000000004000000⟩, source := ⟨758543⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758552⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨22678000000000003000000⟩, source := ⟨758552⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨758783⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27054000000000000000000⟩, source := ⟨758783⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨759062⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29922000000000000000000⟩, source := ⟨759062⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨761656⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28352000000000000000000⟩, source := ⟨761656⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨761780⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26111999999999997000000⟩, source := ⟨761780⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨762018⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31973000000000000000000⟩, source := ⟨762018⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨762034⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨10645000000000000000000⟩, source := ⟨762034⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨764732⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨764732⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨765347⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27695999999999996000000⟩, source := ⟨765347⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨766426⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8592000000000000000000⟩, source := ⟨766426⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨766451⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨3402000000000000600000⟩, source := ⟨766451⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨766459⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨4981000000000000400000⟩, source := ⟨766459⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨766523⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6711999999999999000000⟩, source := ⟨766523⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨766811⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29396999999999998000000⟩, source := ⟨766811⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨766880⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨3906000000000000000000⟩, source := ⟨766880⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨769575⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29488000000000000000000⟩, source := ⟨769575⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨772438⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28127000000000004000000⟩, source := ⟨772438⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨772516⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28169000000000000000000⟩, source := ⟨772516⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨772654⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨4115999999999999700000⟩, source := ⟨772654⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨773159⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨7849000000000002000000⟩, source := ⟨773159⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨774352⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨10198999999999998000000⟩, source := ⟨774352⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨775012⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨262999999999999900000⟩, source := ⟨775012⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨775324⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨68000000000001390000⟩, source := ⟨775324⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨775872⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨775872⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨776223⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨776223⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨776295⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28356000000000003000000⟩, source := ⟨776295⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨776308⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨739000000000000200000⟩, source := ⟨776308⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨778006⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨33286999999999995000000⟩, source := ⟨778006⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨778384⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28710999999999998000000⟩, source := ⟨778384⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨778815⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29811000000000005000000⟩, source := ⟨778815⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨780435⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨27403999999999997000000⟩, source := ⟨780435⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨780586⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨10671000000000000000000⟩, source := ⟨780586⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨780762⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨40000000000000036000⟩, source := ⟨780762⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨807720⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨807720⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨818640⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨12964000000000000000000⟩, source := ⟨818640⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863373⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25669000000000000000000⟩, source := ⟨863373⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863378⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨25233000000000000000000⟩, source := ⟨863378⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863381⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨22736000000000000000000⟩, source := ⟨863381⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863386⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29031000000000002000000⟩, source := ⟨863386⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863390⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31696999999999997000000⟩, source := ⟨863390⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863391⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨863391⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨863395⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨22777000000000003000000⟩, source := ⟨863395⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨889033⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨889033⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1013912⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨1013912⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1013953⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨478000000000000650000⟩, source := ⟨1013953⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1101526⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31948000000000000000000⟩, source := ⟨1101526⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1101531⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨15756000000000001000000⟩, source := ⟨1101531⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1176778⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨34951999999999996000000⟩, source := ⟨1176778⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1176782⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6652000000000000000000⟩, source := ⟨1176782⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1176783⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨1176783⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1176787⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨9974000000000001000000⟩, source := ⟨1176787⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1176798⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨0⟩, source := ⟨1176798⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1306746⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6564000000000001000000⟩, source := ⟨1306746⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1311311⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29939000000000000000000⟩, source := ⟨1311311⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1569230⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨8244000000000000000000⟩, source := ⟨1569230⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1575669⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32057000000000000000000⟩, source := ⟨1575669⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1639240⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨29360000000000000000000⟩, source := ⟨1639240⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1642784⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨31793000000000000000000⟩, source := ⟨1642784⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1643968⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨30816000000000003000000⟩, source := ⟨1643968⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1647114⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨6919000000000000000000⟩, source := ⟨1647114⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1661354⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32657999999999996000000⟩, source := ⟨1661354⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1662129⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨28983999999999996000000⟩, source := ⟨1662129⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1662205⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨32554000000000000000000⟩, source := ⟨1662205⟩, kind := .simulation, derivedFrom := [] },
  { id := ⟨1662822⟩, feat := { system := ({Label.system.«Co», Label.system.«Li», Label.system.«O», Label.system.«P»} : Finset Label.system) }, value := ⟨26862999999999997000000⟩, source := ⟨1662822⟩, kind := .simulation, derivedFrom := [] }
]

/-- The group's cases as the coverage theorem takes them: conditions and value. -/
def cases : List (Feat × Int) := obs.map fun o ↦ (o.feat, o.value.v)

/-- The level used for this type-check only. -/
def level : Organum.Level := ⟨9, 10, by decide, by decide⟩

/-- **The coverage theorem on this group.** For any predictor and width on these
conditions fixed before the withheld cases are seen, the conformal band has likelihood
at least the level, whatever the withheld cases of the group are, and in particular for
the group's own cases. -/
theorem covers (f : Feat → Int) (w : Feat → Nat) :
    (Organum.DrawHypothesis.uniformAmongWithheld.likelihood
      (Organum.Conformal.band level f w) cases).AtLeast level :=
  Organum.Conformal.band_valid level f w cases

/-- All observations are simulations. -/
theorem all_simulation : ∀ o ∈ obs, o.kind = .simulation := by decide +kernel

end GroupBandGap

#print axioms GroupBandGap.covers
#print axioms GroupBandGap.all_simulation

import Results.Tally
import Results.Raw.Trials1
import Results.Raw.Trials2
import Results.Raw.Trials3
import Results.Raw.Trials4
import Results.Raw.Trials5

/-!
# Results.PartA

Fig. 2, past-trials test, Part A: the corrected rate on 5,079 past trials, each
predicted from the trials posted before its half-year opened.
-/

namespace Organum.Results
open Organum

/-- predict each window's trials from every trial of the earlier windows, and pair
    the prediction with the outcome. -/
def rolling : List Trial → List (List Trial) → List (Rat × Bool)
  | _, [] => []
  | earlier, w :: ws => w.map (fun x => (rate earlier x, x.excluded)) ++ rolling (earlier ++ w) ws

/-- the same from running counts, as fractions. -/
def rollingFast : Counts → List (List Trial) → List Frac
  | _, [] => []
  | c, w :: ws => c.forced fun c => w.map c.frac ++ rollingFast (Counts.addAll w c) ws

theorem rolling_eq (ws : List (List Trial)) : ∀ (c : Counts) (l : List Trial), c.Of l →
    l.length + ws.flatten.length < 65536 → l.all Trial.coded = true → ws.all (fun w => w.all Trial.coded) = true →
    rolling l ws = (rollingFast c ws).map Frac.pair := by
  induction ws with
  | nil => intros; rfl
  | cons w ws ih =>
    intro c l h hn hl hw
    simp only [List.all_cons, Bool.and_eq_true] at hw
    simp only [List.flatten_cons, List.length_append] at hn
    simp only [rolling, rollingFast, Counts.forced_eq, List.map_append, List.map_map]
    rw [ih _ _ (of_addAll w h (by omega)) (by simp only [List.length_append]; omega) (by simp only [List.all_append, hl, hw.1]; rfl) hw.2]
    congr 1
    apply List.map_congr_left
    intro x hx
    rw [Function.comp, (frac_eq c x).2, fast_eq h (by omega) hl x (List.all_eq_true.mp hw.1 x hx)]

theorem rolling_den (ws : List (List Trial)) : ∀ c : Counts,
    (rollingFast c ws).all (fun f => Nat.blt 0 f.den) = true := by
  induction ws with
  | nil => intro; rfl
  | cons w ws ih =>
    intro c
    simp only [rollingFast, Counts.forced_eq, List.all_append, ih, Bool.and_true, List.all_map, List.all_eq_true]
    intro x _
    simpa using (frac_eq c x).1

/-- the trials posted before 2012, which only serve as earlier trials. -/
def before2012 : List Trial := trials0.value

/-- the 23 half-years from January 2012 to June 2023. -/
def halfYears : List (List Trial) :=
  [trials1.value, trials2.value, trials3.value, trials4.value, trials5.value, trials6.value,
   trials7.value, trials8.value, trials9.value, trials10.value, trials11.value, trials12.value,
   trials13.value, trials14.value, trials15.value, trials16.value, trials17.value, trials18.value,
   trials19.value, trials20.value, trials21.value, trials22.value, trials23.value]

/-- Part A: every prediction with its outcome. -/
def partA : List (Rat × Bool) := rolling before2012 halfYears

theorem coded_before : before2012.all Trial.coded = true := by decide +kernel
theorem coded_half : halfYears.all (fun w => w.all Trial.coded) = true := by decide +kernel

theorem few_before : ([] : List Trial).length + before2012.length < 65536 := by decide +kernel
theorem few_all : before2012.length + halfYears.flatten.length < 65536 := by decide +kernel

/-- the running counts at the start of 2012. -/
def start2012 : Counts := Counts.addAll before2012 .zero

theorem partA_fast : partA = (rollingFast start2012 halfYears).map Frac.pair :=
  rolling_eq _ _ _ (by simpa [start2012] using of_addAll before2012 of_zero few_before) few_all coded_before coded_half

end Organum.Results

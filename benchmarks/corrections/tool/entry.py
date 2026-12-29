"""The 342 decisions of the correction demonstration as work of the Organum tool: a table per trial arm, a challenge per task,
and an answer file per saved decision. Calls no model. It only writes text; run.py gives it to the tool."""
import json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent), str(HERE.parent.parent / "fig2b")]
import demo                                    # noqa: E402
from reference import F, rid                   # noqa: E402
from scale import P, step_text                 # noqa: E402

PROJECT = "Trials"
EVENTS = ("constipation", "diarrhoea", "dizziness", "fatigue", "headache", "nausea", "rash", "vomiting")
RAT, BOOL, TEXT = "Rat", "Bool", "String"
COLUMNS = [("id", TEXT, rid), ("family", TEXT, "family"), ("improvement", RAT, "improvement"), ("favours", BOOL, "favours_drug"), ("detected", BOOL, "effect_detected"),
           ("ciLo", RAT, "contrast_lo"), ("ciHi", RAT, "contrast_hi"), ("saeRate", RAT, "sae_rate"), ("compSaeRate", RAT, "comparator_sae_rate"), ("otherAeRate", RAT, "other_ae_rate"),
           ("eventTable", BOOL, lambda r: r["named_aes"] is not None), *((e, RAT, lambda r, e=e: (r["named_aes"] or {}).get(e)) for e in EVENTS),
           ("aeThreshold", RAT, lambda r: None if r["ae_threshold"] is None else F(r["ae_threshold"]) / 100), ("activeComp", BOOL, lambda r: r["comparator_type"] == "ACTIVE_COMPARATOR"),
           ("minAge", RAT, "min_age_years"), ("maxAge", RAT, "max_age_years"), ("weeks", RAT, "weeks"), ("second", RAT, "second"), ("drug", TEXT, "drug_key"), ("compDrug", TEXT, "comparator_drug_key")]
ALWAYS = {"id", "family", "improvement", "eventTable", "activeComp"}      # never empty


def cell(v, kind):
    if v is None: return ""
    if kind == BOOL: return "true" if v else "false"
    if kind == TEXT: return '"' + v.replace('"', '""') + '"'
    v = F(v)
    n = v.denominator
    for p in (2, 5):
        while n % p == 0: n //= p
    assert n == 1, v                           # every value was written as a decimal
    places = 0
    while (v * 10 ** places).denominator != 1: places += 1
    return f"{'-' * (v < 0)}{abs(v.numerator) // v.denominator}" + (f".{int(abs(v) * 10 ** places) % 10 ** places:0{places}d}" if places else "")


def table(r):
    """One arm as a CSV file with one row."""
    get = lambda k: k(r) if callable(k) else r[k]
    return ",".join(n for n, _, _ in COLUMNS) + "\n" + ",".join(cell(get(k), t) for _, t, k in COLUMNS) + "\n"


def names(arms):
    """A short name for each arm: its trial and a number."""
    out, seen = {}, {}
    for i, r in arms.items():
        seen[r["nct"]] = n = seen.get(r["nct"], 0) + 1
        out[i] = f"{r['nct'].lower()}_{n}"
    return out


def words():
    """The Lean words of the locked run, unchanged but for descriptions, and the row that a table fills."""
    text = demo.lean_words()
    body = text[text.index("namespace Organum\n") + len("namespace Organum\n"):text.index("/-- how this file came in. -/")]
    old = "minus comparator rate); 0 when either is unknown. -/"
    assert old in body
    body = body.replace(old, "minus comparator rate); an unknown rate counts as 0. -/")
    opt = lambda n, t: t if n in ALWAYS else f"Option {t}"
    row = "\n".join(f"  {n} : {opt(n, t)}" for n, t, _ in COLUMNS)
    events = ", ".join(f'("{e}", p.{e})' for e in EVENTS)
    fields = [n for n, _, _ in COLUMNS if n not in EVENTS and n != "eventTable"]
    return f"""import Organum.Core

/-! What a recorded trial arm is, and the words that the requests are made of. -/

namespace Organum.{PROJECT}
{body}
/-- one row of a data file: an arm as posted, with a column for each named adverse event. An event with no share in a trial that has an event table was not listed. -/
structure Posted where
{row}
  deriving Repr, DecidableEq

/-- the arm that a row describes. -/
def Posted.arm (p : Posted) : ArmRecord :=
  {{ {', '.join(f'{f} := p.{f}' + ('.getD ""' if f in ("drug", "compDrug") else "") for f in fields)},
    events := if p.eventTable then some ([{events}].filterMap (fun e => e.2.map (fun s => (e.1, s)))) else none }}

/-- a choice from a list: the named arm meets P and none that meets P scores higher, or nothing is named and no arm meets P. -/
def chosen (pool : List ArmRecord) (P : ArmRecord → Bool) (s : ArmRecord → Rat) : Option String → Bool
  | some i => pickBestId pool P s i
  | none => abstainRight pool P

end Organum.{PROJECT}
"""


def lean_name(x): return x["id"].replace("-", "_")
def file_name(x): return "C" + lean_name(x)[1:] + ".lean"


def challenge(x, name_of):
    """The request of a task as a challenge about its records. The words are the task's own English."""
    t, steps = lean_name(x), x["steps"]
    pool = [f"{name_of[i]}.value" for i in x["pool"]]
    chunks = [" ++ ".join(pool[k:k + 8]) for k in range(0, len(pool), 8)]
    lists, says, keeps = [], [], []
    prev = f"{t}_records"
    for j, st in enumerate(map(tuple, steps), 1):
        en = step_text(st)[1].replace("the previous list", "the records below" if j == 1 else f"the list that step {j - 1} kept").replace("If none qualifies, abstain.", "If none qualifies, name none.")
        says.append(en if len(steps) == 1 else f"Step {j}. {en}")
        if st[0] == "pick": lists.append(f"chosen {prev} {P(st[1])} ArmRecord.{st[2]} pick = true")
        else:
            k = f"kept{j}"
            keeps.append(k)
            lists.append(f"setMeets {prev} {P(st[1])} {k} = true" if st[0] == "set" else f"topKMeets {prev} ArmRecord.{st[2]} {st[1]} {k} = true")
            prev = f"({prev}.filter (fun a => {k}.contains a.id))"
    rule = " An unknown share of serious adverse events counts as 0 in a ranking." if any(s[-1] in ("lowSae", "lowExcessSae") for s in steps if s[0] != "set") else ""
    joined = " ++\n  ".join(f"({c})" for c in chunks)
    return ("".join(f"import {PROJECT}.Data.{name_of[i][0].upper() + name_of[i][1:]}\n" for i in x["pool"]) + f"""
/-! Task {x['id']} of the locked run. Written with Claude Opus 5.6. -/

namespace Organum.{PROJECT}

/-- the {len(pool)} trial arms that the task gave. -/
def {t}_records : List ArmRecord :=
  ({joined}).map Posted.arm

/-- {' '.join(says)}{rule} -/
def {t} {f"({' '.join(keeps)} : List String) " if keeps else ""}(pick : Option String) : Prop :=
  {" ∧ ".join(lists) if len(lists) == 1 else " ∧\n  ".join(lists)}

end Organum.{PROJECT}
""")


def answer(x, ans):
    """The saved decision, as an answer to the challenge."""
    t, q = lean_name(x), lambda s: json.dumps(s, ensure_ascii=False)
    given = [f"[{', '.join(map(q, a['keep']))}]" if "keep" in a else "none" if a.get("abstain") else f"(some {q(a['pick'])})" for a in ans]
    return f"/-- the decision saved for task {x['id']}. -/\ntheorem answer : {t} {' '.join(given)} := by\n  unfold {t}\n  decide +kernel\n"

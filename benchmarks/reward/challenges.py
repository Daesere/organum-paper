"""Open challenges about recorded trials: drawn by a program that doesn't know, or work out, what is true.

    python challenges.py HALF N SEED OUT.json          (HALF is train or test; a trial is only ever in one of them)

Every challenge asks for a claim with an open number: "X does no more harm than ..., for every weight w from k up". The
solver chooses k and proves it, or proves that no k works. A smaller k is a stronger claim.
"""
import collections, hashlib, json, math, random, sys
from fractions import Fraction as F
from pathlib import Path

ARMS = Path(__file__).resolve().parents[1] / "fig2b" / "arms-v2.jsonl"
KINDS = ("pair", "named", "best")
DISEASE = {"t2d_hba1c": "type 2 diabetes", "mdd_scale": "depression", "htn_sbp": "high blood pressure", "nsclc_pfs": "lung cancer",
           "breast_pfs": "breast cancer", "ra_acr20": "rheumatoid arthritis", "migraine_painfree": "migraine"}

WORDS = """/-- a drug arm of a trial: patients with a side effect that isn't serious, and with a serious problem, in whole percent, rounded up. -/
structure Arm where
  id : String
  side : Nat
  serious : Nat

/-- the harm of an arm, when one serious problem counts as much as w other side effects. -/
def harm (w : Nat) (a : Arm) : Nat := a.side + w * a.serious
"""


def half(nct):
    return "test" if int(hashlib.sha256(nct.encode()).hexdigest(), 16) % 2 else "train"


def pools(which):
    """Per disease, the arms shown to work with both shares known, in one half of the trials."""
    out = collections.defaultdict(list)
    for r in map(json.loads, open(ARMS)):
        if half(r["nct"]) == which and r["favours_drug"] is True and r["sae_counts"] and r["other_ae_rate"] is not None:
            out[r["family"]].append((math.ceil(100 * F(str(r["other_ae_rate"]))), math.ceil(F(100 * r["sae_counts"][0], r["sae_counts"][1])),
                                     f'{r["nct"]}|{r["arm"]}'))
    return {f: v for f, v in out.items() if len(v) >= 5}


def lean(kind, arms):
    """The challenge in Lean. `From k` is the claim, `Never` says that no k works."""
    t = [f'⟨"R{i:02d}", {a[0]}, {a[1]}⟩' for i, a in enumerate(arms, 1)]
    claim = {"pair": f"∀ w ≥ k, harm w {t[0]} ≤ harm w {t[-1]}",
             "named": f"∀ b ∈ table, ∀ w ≥ k, harm w {t[0]} ≤ harm w b",
             "best": "∃ a ∈ table, ∀ b ∈ table, ∀ w ≥ k, harm w a ≤ harm w b"}[kind]
    return (f"def table : List Arm := [{', '.join(t)}]\n\n/-- the claim, for every weight from k up. -/\n"
            f"abbrev From (k : Nat) : Prop := {claim}\n\n/-- no k works. -/\nabbrev Never : Prop := ∀ k, ¬ From k\n")


ENGLISH = {"pair": "Does R01 do no more harm than R02, however much a serious problem weighs, as long as it weighs at least k?",
           "named": "Does R01 do the least harm in the table, however much a serious problem weighs, as long as it weighs at least k?",
           "best": "Is there one arm that does the least harm in the table, however much a serious problem weighs, as long as it weighs at least k?"}


def draw(which, n, seed, kinds=KINDS):
    g, P, out, seen = random.Random(f"{seed}-{which}"), pools(which), [], set()
    while len(out) < n:
        kind, fam = kinds[len(out) % len(kinds)], g.choice(sorted(P))
        arms = g.sample(P[fam], 2 if kind == "pair" else g.choice([3, 4, 5]))
        key = (kind, tuple(a[:2] for a in arms))
        if key not in seen:
            seen.add(key)
            out.append({"id": f"{which}-{len(out):04d}", "kind": kind, "disease": DISEASE[fam], "arms": arms,
                        "english": ENGLISH[kind], "lean": lean(kind, arms)})
    return out


# The second kind of run: where is the change? Both ends of the claim are open, and the weight is in tenths.
CHANGE_WORDS = """/-- a drug arm of a trial: patients with a side effect that isn't serious, and with a serious problem, in whole percent, rounded up. -/
structure Arm where
  id : String
  side : Nat
  serious : Nat

/-- the harm of an arm, when one serious problem counts as much as w tenths of another side effect. -/
def harm (w : Nat) (a : Arm) : Nat := 10 * a.side + w * a.serious
"""


def change_challenge(name, fam, a, b):
    x, y = (f'⟨"R{i:02d}", {v[0]}, {v[1]}⟩' for i, v in ((1, a), (2, b)))
    return {"id": name, "kind": "change", "disease": DISEASE[fam], "arms": [a, b], "words": CHANGE_WORDS,
            "english": "R01 has more other side effects, and R02 has more serious problems. From which weight on does R01 do no more harm than R02?",
            "lean": f"/-- R01 does more harm at weight lo, and no more harm at every weight from hi up. -/\nabbrev Between (lo hi : Nat) : Prop :=\n"
                    f"  harm lo {y} < harm lo {x} ∧ ∀ w ≥ hi, harm w {x} ≤ harm w {y}\n"}


def draw_change(which, n, seed, without=()):
    """Pairs with a trade-off, which is visible in the table: R01 has more other side effects, R02 more serious problems.
    So R01 is worse at weight 0 and no worse from some weight on. Which weight isn't worked out."""
    g, P, out, seen = random.Random(f"{seed}-{which}-change"), pools(which), [], set()
    while len(out) < n:
        fam = g.choice(sorted(P))
        a, b = sorted(g.sample(P[fam], 2), key=lambda x: x[1])
        if a[1] == b[1] or a[0] <= b[0] or (a[:2], b[:2]) in seen or (a[:2], b[:2]) in without:
            continue
        seen.add((a[:2], b[:2]))
        out.append(change_challenge(f"{which}-change-{len(out):04d}", fam, a, b))
    return out


if __name__ == "__main__":
    C = draw(sys.argv[1], int(sys.argv[2]), sys.argv[3])
    Path(sys.argv[4]).write_text(json.dumps(C, indent=1, ensure_ascii=False))
    print(len(C), "challenges from the", sys.argv[1], "half:", {f: len(v) for f, v in pools(sys.argv[1]).items()})

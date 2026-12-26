"""Fig. 1's numbers from the judges' rulings: writes Results/Raw/Judged.lean and Results/Meaning.lean.

    python3 scripts/fig1.py            write them
    python3 scripts/fig1.py --check    fail if a file on disk differs from what the saved run gives

Until 26 December 2026 this only checked the theorems in a private folder, because an author audit was to be blind.
The author then dropped that audit and opened the results (benchmarks/audit-fig1/changes.md).
"""
import json, sys
from pathlib import Path

from records import B, ROOT, balanced, intake, module, sha

sys.path.insert(0, str(B / "reader"))
import bound, judge  # noqa: E402

RUN = B / "runs/fig1"
KIND = {True: "some true", False: "some false", None: "none"}


def papers():
    """Every scored paper in drawn order, as Lean text."""
    m = json.loads((RUN / "manifest.json").read_text())
    drawn = [p["id"] for p in m["papers"]] if "papers" in m else sorted(p.name for p in (RUN / "papers").iterdir())
    out = []
    for pid in drawn:
        d = RUN / "papers" / pid
        r = json.loads((d / "result.json").read_text()) if (d / "result.json").exists() else None
        if not r or r["status"] in ("outside frame", "unretrievable", "no claim", "tagger failed"):
            continue
        rulings = []
        for f in (judge.gate_file(d), d / "judge-headline.json"):
            j = json.loads(f.read_text()) if f.exists() and r["status"] == "full" else None
            rulings.append(j["claims"] if j else [])
        answers = {judge.norm(e["claim"]): e.get("status") for e in r.get("claim_map") or []}
        claims = []
        for i, c in enumerate(r["frozen"]):
            g, h = (KIND[bool(js[i].get("passes")) if i < len(js) and js[i].get("verdict") else None] for js in rulings)
            claims.append(f"⟨{g}, {h}, {str(answers.get(judge.norm(c)) == 'not stated').lower()}⟩")
        jf = d / "judge-headline.json"
        cost = json.loads(jf.read_text())["usd"] if jf.exists() else 0
        lean = (d / f"{r['key']}.lean").exists() if r.get("key") else False
        out.append(f"⟨{str(lean).lower()}, {str(bool(r.get('joined'))).lower()}, [{', '.join(claims)}], {round(r['usd'] * 1e8)}, {round(cost * 1e8)}⟩")
    return out


def raw():
    src = sha("runs/fig1/manifest.json") + "; papers/*/{result,judge,judge-headline}.json beside it"
    body = ("/-- the 59 scored papers of the locked run, with what the two judges ruled on each frozen claim. -/\n"
            "def judged : Record (List JudgedPaper) :=\n  { value := [\n  " + ",\n  ".join(papers())
            + f"],\n    intake := {intake(src, 'output: the reader and the two judge models named in the manifest; not repeated by Lean')} }}")
    return module("Results.Raw.Judged", "The judges' rulings of Fig. 1.", body, ("Results.Judged",)).replace("records.py", "fig1.py")


THEOREMS = [  # name, what it says, statement; the values are the paper's
    ("papers_scored", "papers scored.", "judged.value.length = 59"),
    ("claims_frozen", "frozen claims.", "(judged.value.flatMap (·.claims)).length = 114"),
    ("claims_both", "claims both judges passed.", "(judged.value.flatMap (·.claims)).countP (·.both) = 28"),
    ("passed_with_theorem", "of those, claims with a theorem.", "(judged.value.flatMap (·.claims)).countP (fun c => c.both && !c.notStated) = 12"),
    ("passed_not_stated", "of those, claims that the read answered \"not stated\".", "(judged.value.flatMap (·.claims)).countP (fun c => c.both && c.notStated) = 16"),
    ("claims_not_stated", "claims answered \"not stated\".", "(judged.value.flatMap (·.claims)).countP (·.notStated) = 29"),
    ("not_stated_share", "their share, in percent.",
     'Prints (100 * ((judged.value.flatMap (·.claims)).countP (·.notStated) : Rat) / (judged.value.flatMap (·.claims)).length) "25"'),
    ("files_compiled", "files that compiled.", "judged.value.countP (·.compiled) = 57"),
    ("files_joined", "files that joined the library.", "judged.value.countP (·.joined) = 21"),
    ("mean_score", "the primary result: the mean paper score.", 'Prints (meanScore (·.both) judged.value) "0.246"'),
    ("mean_score_gate", "the mean score by the gate judge alone.", 'Prints (meanScore (·.byGate) judged.value) "0.483"'),
    ("mean_score_headline", "the mean score by the headline judge alone.", 'Prints (meanScore (·.byHeadline) judged.value) "0.271"'),
    ("read_cost_paper", "reading cost per paper, in dollars.",
     'Prints (((judged.value.map (·.readCost)).sum : Rat) / 100000000 / judged.value.length) "1.50"'),
    ("read_cost_claim", "reading cost per frozen claim, in dollars.",
     'Prints (((judged.value.map (·.readCost)).sum : Rat) / 100000000 / (judged.value.flatMap (·.claims)).length) "0.78"'),
    ("full_cost_claim", "the same with the headline judge.",
     'Prints ((((judged.value.map (fun p => p.readCost + p.judgeCost)).sum : Nat) : Rat) / 100000000 / (judged.value.flatMap (·.claims)).length) "1.05"'),
]
INTERVALS = '''/-- the 95% interval of the mean paper score. -/
theorem mean_score_interval : AzumaPrints (meanScore (·.both) judged.value) judged.value.length "0.069" "0.423" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- the corrected bound. -/
theorem corrected_bound : CorrectedPrints (meanScore (·.both) judged.value) judged.value.length 9 51 "-0.347" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, 308725 / 1000000, 308727 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩ <;>
    decide +kernel
'''


def theorems():
    body = "\n\n".join(f"/-- {d} -/\ntheorem {n} : {s} := by decide +kernel" for n, d, s in THEOREMS) + "\n\n" + INTERVALS
    return module("Results.Meaning", "The numbers of Fig. 1, from the judges' rulings.", body.rstrip(), ("Results.Raw.Judged",)).replace("records.py", "fig1.py")


def main(check):
    files = {"Results/Raw/Judged.lean": raw(), "Results/Meaning.lean": theorems()}
    if check:
        bad = [n for n, t in files.items() if not (ROOT / n).exists() or (ROOT / n).read_text() != t]
        if bad:
            sys.exit("not what the saved run gives: " + ", ".join(bad))
    else:
        for n, t in files.items():
            (ROOT / n).write_text(t)
    print("the judges' rulings", "match the saved run" if check else "written")


if __name__ == "__main__":
    main("--check" in sys.argv)

"""The numbers of the two reading runs from the judges' rulings: writes Results/Raw/Judged.lean and
Results/Meaning.lean (Fig. 1), and Results/Raw/JudgedArxiv.lean and Results/MeaningArxiv.lean (Fig. 1b, arXiv).

    python3 scripts/fig1.py            write them
    python3 scripts/fig1.py --check    fail if a file on disk differs from what the saved run gives
    python3 scripts/fig1.py --extract RUN_FOLDER   save the arXiv run's rulings to benchmarks/runs/fig1b/rulings.json

The arXiv run's full folder is on branch fig1b-real (8e6eda8); this branch keeps only the rulings taken from it.

Until 26 December 2026 this only checked the theorems in a private folder, because an author audit was to be blind.
The author then dropped that audit and opened the results (benchmarks/audit-fig1/changes.md).
"""
import json, sys
from pathlib import Path

from records import B, ROOT, balanced, intake, module, sha

sys.path.insert(0, str(B / "reader"))
import bound, judge  # noqa: E402

RUN = B / "runs/fig1"
ARXIV = B / "runs/fig1b/rulings.json"
ARXIV_COMMIT = "8e6eda88de9797a16839591a55a9b1183dba1068"
KIND = {True: "some true", False: "some false", None: "none"}


def rulings_of(run):
    """Every scored paper of a run in drawn order: compiled, joined, claims, reading cost, judge's cost."""
    m = json.loads((run / "manifest.json").read_text())
    drawn = [p["id"] for p in m["papers"]] if "papers" in m else sorted(p.name for p in (run / "papers").iterdir())
    out = []
    for pid in drawn:
        d = run / "papers" / pid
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
            g, h = (bool(js[i].get("passes")) if i < len(js) and js[i].get("verdict") else None for js in rulings)
            claims.append([g, h, answers.get(judge.norm(c)) == "not stated"])
        jf = d / "judge-headline.json"
        cost = json.loads(jf.read_text())["usd"] if jf.exists() else 0
        lean = (d / f"{r['key']}.lean").exists() if r.get("key") else False
        out.append({"id": pid, "compiled": lean, "joined": bool(r.get("joined")), "claims": claims,
                    "read": round(r["usd"] * 1e8), "judge": round(cost * 1e8)})
    return out


def lean_text(papers):
    low = lambda b: str(b).lower()
    return ",\n  ".join(
        f"⟨{low(p['compiled'])}, {low(p['joined'])}, [{', '.join(f'⟨{KIND[g]}, {KIND[h]}, {low(n)}⟩' for g, h, n in p['claims'])}], {p['read']}, {p['judge']}⟩"
        for p in papers)


def raw():
    src = sha("runs/fig1/manifest.json") + "; papers/*/{result,judge,judge-headline}.json beside it"
    body = ("/-- the 59 scored papers of the locked run, with what the two judges ruled on each frozen claim. -/\n"
            "def judged : Record (List JudgedPaper) :=\n  { value := [\n  " + lean_text(rulings_of(RUN))
            + f"],\n    intake := {intake(src, 'output: the reader and the two judge models named in the manifest; not repeated by Lean')} }}")
    return module("Results.Raw.Judged", "The judges' rulings of Fig. 1.", body, ("Results.Judged",)).replace("records.py", "fig1.py")


def raw_arxiv():
    src = f"runs/fig1b/rulings.json, taken from the run folder at commit {ARXIV_COMMIT}; {sha('runs/fig1b/rulings.json')}"
    body = ("/-- the 100 papers of the arXiv run, with what the two judges ruled on each frozen claim. -/\n"
            "def judgedArxiv : Record (List JudgedPaper) :=\n  { value := [\n  " + lean_text(json.loads(ARXIV.read_text()))
            + f"],\n    intake := {intake(src, 'output: the reader and the two judge models named in the manifest; not repeated by Lean')} }}")
    return module("Results.Raw.JudgedArxiv", "The judges' rulings of the arXiv run (Fig. 1b).", body, ("Results.Judged",)).replace("records.py", "fig1.py")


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
ALL = "(judgedArxiv.value.flatMap (·.claims))"
ARXIV_THEOREMS = [
    ("arxiv_papers", "papers read.", "judgedArxiv.value.length = 100"),
    ("arxiv_claims", "frozen claims.", f"{ALL}.length = 181"),
    ("arxiv_both", "claims both judges passed.", f"{ALL}.countP (·.both) = 42"),
    ("arxiv_with_theorem", "of those, claims with a theorem: the accepted claims.", f"{ALL}.countP (fun c => c.both && !c.notStated) = 36"),
    ("arxiv_accepted_share", "their share of all frozen claims.", f'Prints (({ALL}.countP (fun c => c.both && !c.notStated) : Rat) / {ALL}.length) "0.199"'),
    ("arxiv_not_stated_passed", "of those, claims that the read answered \"not stated\".", f"{ALL}.countP (fun c => c.both && c.notStated) = 6"),
    ("arxiv_failed", "claims that did not pass both.", f"{ALL}.countP (!·.both) = 139"),
    ("arxiv_not_stated", "claims answered \"not stated\".", f"{ALL}.countP (·.notStated) = 17"),
    ("arxiv_compiled", "files that compiled.", "judgedArxiv.value.countP (·.compiled) = 99"),
    ("arxiv_mean_score", "the mean paper score.", 'Prints (meanScore (·.both) judgedArxiv.value) "0.235"'),
    ("arxiv_mean_gate", "the mean score by the gate judge alone.", 'Prints (meanScore (·.byGate) judgedArxiv.value) "0.905"'),
    ("arxiv_mean_headline", "the mean score by the headline judge alone.", 'Prints (meanScore (·.byHeadline) judgedArxiv.value) "0.245"'),
    ("arxiv_cost_paper", "reading cost per paper, in dollars.", 'Prints (((judgedArxiv.value.map (·.readCost)).sum : Rat) / 100000000 / judgedArxiv.value.length) "2.62"'),
]
ARXIV_INTERVALS = '''/-- the 95% interval of the mean paper score. -/
theorem arxiv_interval : AzumaPrints (meanScore (·.both) judgedArxiv.value) judgedArxiv.value.length "0.099" "0.371" := by
  refine ⟨135808 / 1000000, 135816 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- the corrected bound, with the first run's planted errors. -/
theorem arxiv_corrected_bound : CorrectedPrints (meanScore (·.both) judgedArxiv.value) judgedArxiv.value.length 9 51 "-0.303" := by
  refine ⟨135808 / 1000000, 135816 / 1000000, 308725 / 1000000, 308727 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩ <;>
    decide +kernel
'''
INTERVALS = '''/-- the 95% interval of the mean paper score. -/
theorem mean_score_interval : AzumaPrints (meanScore (·.both) judged.value) judged.value.length "0.069" "0.423" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩ <;> decide +kernel

/-- the corrected bound. -/
theorem corrected_bound : CorrectedPrints (meanScore (·.both) judged.value) judged.value.length 9 51 "-0.347" := by
  refine ⟨176805 / 1000000, 176815 / 1000000, 308725 / 1000000, 308727 / 1000000, ⟨?_, ?_, ?_, ?_⟩, ⟨?_, ?_, ?_⟩, ?_, ?_, ?_⟩ <;>
    decide +kernel
'''


def theorems(name, about, rows, intervals, raw_module):
    body = "\n\n".join(f"/-- {d} -/\ntheorem {n} : {s} := by decide +kernel" for n, d, s in rows) + "\n\n" + intervals
    return module(name, about, body.rstrip(), (raw_module,)).replace("records.py", "fig1.py")


def main(args):
    if args[:1] == ["--extract"]:
        rows = rulings_of(Path(args[1]))
        ARXIV.parent.mkdir(exist_ok=True)
        ARXIV.write_text("[\n" + ",\n".join(json.dumps(p) for p in rows) + "\n]\n")
        print(len(rows), "papers saved")
        return
    files = {"Results/Raw/Judged.lean": raw(),
             "Results/Meaning.lean": theorems("Results.Meaning", "The numbers of Fig. 1, from the judges' rulings.", THEOREMS, INTERVALS, "Results.Raw.Judged"),
             "Results/Raw/JudgedArxiv.lean": raw_arxiv(),
             "Results/MeaningArxiv.lean": theorems("Results.MeaningArxiv", "The numbers of the arXiv run (Fig. 1b), from the judges' rulings.",
                                                   ARXIV_THEOREMS, ARXIV_INTERVALS, "Results.Raw.JudgedArxiv")}
    if "--check" in args:
        bad = [n for n, t in files.items() if not (ROOT / n).exists() or (ROOT / n).read_text() != t]
        if bad:
            sys.exit("not what the saved run gives: " + ", ".join(bad))
    else:
        for n, t in files.items():
            (ROOT / n).write_text(t)
    print("the judges' rulings", "match the saved runs" if "--check" in args else "written")


if __name__ == "__main__":
    main(sys.argv[1:])

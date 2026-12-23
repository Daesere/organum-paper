"""Fig. 1's numbers from the judges' rulings, checked in Lean without showing any ruling.

    python3 scripts/fig1.py                 check: writes the rulings to a private scratch folder, builds the
                                            theorems there, prints only how many hold, deletes the folder
    python3 scripts/fig1.py --publish       writes Results/Raw/Judged.lean and Results/Meaning.lean

--publish shows every ruling, so it is for after the author's blind audit only: it asks for the exported audit
answers (--audit FILE) and stops if any of the 45 is missing. A failed check names the theorem and nothing else.
"""
import argparse, json, os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

from records import B, ROOT, balanced, intake, module, sha

sys.path.insert(0, str(B / "reader"))
import bound, judge  # noqa: E402

RUN = B / "runs/fig1"
AUDIT_ITEMS = 45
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


def check():
    env = {**os.environ}
    subprocess.run(["lake", "build", "Results.Judged"], cwd=ROOT, check=True, capture_output=True)
    path = subprocess.run(["lake", "env", "printenv", "LEAN_PATH"], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()
    # the project's own Lean: in the scratch folder, elan would not know which version to run
    prefix = subprocess.run(["lean", "--print-prefix"], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()
    lean = str(Path(prefix) / "bin/lean")
    with tempfile.TemporaryDirectory() as t:          # mode 700, removed at the end
        t = Path(t)
        (t / "Results/Raw").mkdir(parents=True)
        for f in (ROOT / ".lake/build/lib/lean/Results").glob("*.olean*"):      # one folder must hold all of Results
            shutil.copy(f, t / "Results")
        env["LEAN_PATH"] = f"{t}:{path}"
        (t / "Results/Raw/Judged.lean").write_text(raw())
        (t / "Results/Meaning.lean").write_text(theorems())
        r = subprocess.run([lean, "Results/Raw/Judged.lean", "-o", "Results/Raw/Judged.olean"], cwd=t, env=env, capture_output=True, text=True)
        if r.returncode:
            sys.exit("the rulings file did not compile (message withheld)")
        r = subprocess.run([lean, "Results/Meaning.lean"], cwd=t, env=env, capture_output=True, text=True)
        lines = theorems().split("\n")
        bad = set()
        for n in re.findall(r"Meaning\.lean:(\d+):\d+: error", r.stdout):
            bad.add(next((l.split()[1] for l in reversed(lines[:int(n)]) if l.startswith("theorem ")), "the file itself"))
        total = sum(l.startswith("theorem ") for l in lines)
        print(f"{total - len(bad)} of {total} theorems hold" + (f"; not: {', '.join(sorted(bad))}" if bad else ""))
        return not bad and not r.returncode


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--publish", action="store_true")
    ap.add_argument("--audit", help="the exported audit answers")
    a = ap.parse_args()
    if not a.publish:
        sys.exit(0 if check() else 1)
    done = [k for k, v in json.loads(Path(a.audit).read_text())["answers"].items() if v.get("verdict")] if a.audit else []
    if len(done) < AUDIT_ITEMS:
        sys.exit(f"the blind audit is not finished ({len(done)} of {AUDIT_ITEMS} answers): nothing written")
    (ROOT / "Results/Raw/Judged.lean").write_text(raw())
    (ROOT / "Results/Meaning.lean").write_text(theorems())
    print("Results/Raw/Judged.lean and Results/Meaning.lean written")


if __name__ == "__main__":
    main()

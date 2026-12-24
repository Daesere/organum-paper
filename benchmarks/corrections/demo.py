"""The correction demonstration (DESIGN.md): named records, decisions proved from them, a correction, and what
loses its proof. No model is called; the answers are the ones saved by the locked Haiku run.

    python demo.py build WS SNAPSHOT SAFETY    a copy of Organum with the trial records and 342 decisions
    python demo.py correct WS NAME [ID ...]    add replacements and retractions (every corrected record of the run if no ID)
    python demo.py status WS OUT.json          every claim's label, from Organum's certificates
    python demo.py again WS STATUS.json OUT    prove the affected decisions again from the replacements (kernel)
    python demo.py refute WS AGAIN.json OUT    the kernel proves the failing step of each lost decision false
    python demo.py sweep WS OUT.json           each correction alone, and each record withdrawn alone (compiled)

WS is scratch space. Organum's Core, Entries.lean and check.py are used unchanged.
"""
import collections, glob, gzip, hashlib, json, os, re, shutil, subprocess, sys
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
sys.path.insert(0, str(HERE.parent / "fig2b"))
from reference import lean_arm  # noqa: E402
from scale import step_check  # noqa: E402

RUN = HERE.parent / "runs" / "fig2b-cx"
GATED = RUN / "gated-claude-haiku-5-5"
CORE = REPO / ".lake" / "packages" / "organum"
DAY, CHUNK, PER_FILE = "2026-12-23", 40, 5
INTAKE = ('{{ source := "{0}", entered := "%s", route := "{1}", submitter := "demonstration" }}' % DAY)
LIMITS = "leanOptions = { maxHeartbeats = 0, maxRecDepth = 200000 }\n"
EX = "NCT01419197|Trastuzumab emtansine"


def saved():
    """Accepted decisions of the gated arm: (task, the accepted answer of each step)."""
    D = json.loads((RUN / "tasks.json").read_text())
    out = []
    for x in D["tasks"]:
        if not json.loads((GATED / "results" / f"{x['id']}.json").read_text())["final"]:
            continue
        steps = json.loads((GATED / "replies" / f"{x['id']}.json").read_text())["steps"]
        ans = [next(a["answer"] for a in s["attempts"] if a.get("proved")) for s in steps]
        assert len(ans) == len(x["steps"])
        out.append((x, ans))
    return D, out


def arg(a):
    return a["keep"] if "keep" in a else None if a.get("abstain") else a["pick"]


def lean_words():
    """The ArmRecord words, copied from the paper's Lean file (docstrings added where it has none)."""
    t = (REPO / "Lewis2026.lean").read_text()
    a = t.index("/-- a drug arm of a trial against its comparator arm")
    b = t.index("/-- a trial whose result is hidden, with Organum's certified prediction")
    body = re.sub(r"(?m)(?<!-/\n)^def (smaller|bigger|lowSae|lowOtherAe|narrow) ", r"/-- a score to rank arms by. -/\ndef \1 ", t[a:b])
    return f"import Organum.Core\n\nnamespace Organum\n\n{body}\n/-- how this file came in. -/\ndef Arms_intake : Intake := {INTAKE.format('none', 'manual')}\n\nend Organum\n"


def record(r, src, note=""):
    """(name, Lean text) of a trial arm as a named record; the name is its hash, by check.py's rule."""
    clean = lambda s: s.replace("-/", "- /").replace("/-", "/ -").replace("\n", " ")
    text = (f"/-- {r['nct']}: {clean(r['arm'])} against {clean(r['comparator'])}, as posted on ClinicalTrials.gov.{note} -/\n"
            f"def R : Record ArmRecord :=\n  {{ value := {lean_arm(r)},\n    intake := {INTAKE.format(src, 'fetch:clinicaltrials.gov/api/v2')} }}")
    name = "R" + hashlib.sha256(text.encode()).hexdigest()[:16]
    return name, text.replace("\ndef R :", f"\ndef {name} :", 1)


def studies(job):
    path, want = job
    return {s["protocolSection"]["identificationModule"]["nctId"]: s for s in json.loads(gzip.decompress(Path(path).read_bytes()))["studies"]
            if s["protocolSection"]["identificationModule"]["nctId"] in want}


def sources(snap, safety, want):
    """Per trial, the saved source as one object (outcomes and adverse events as fetched) and its hash."""
    got = [{}, {}]
    with ProcessPoolExecutor(4) as ex:
        for k, pat in enumerate((f"{snap}/pages/*.gz", f"{safety}/*.gz")):
            for d in ex.map(studies, [(f, want) for f in sorted(glob.glob(pat))]):
                got[k].update(d)
    obj = {n: json.dumps({"study": got[0][n], "adverse_events": got[1].get(n)}, sort_keys=True, separators=(",", ":")).encode() for n in want}
    return obj, {n: "sha256:" + hashlib.sha256(b).hexdigest() for n, b in obj.items()}


def pool_lean(names):
    parts = [", ".join(f"{n}.value" for n in names[i:i + CHUNK]) for i in range(0, len(names), CHUNK)]
    return " ++\n  ".join(f"[{p}]" for p in parts)


def ident(tid):
    return tid.replace("-", "_")


def decision(x, ans, name_of, answers=None):
    """One decision: the list it was given, a claim per step, and the decision proved from its steps."""
    t, L, props = ident(x["id"]), [], []
    for j, (st, a) in enumerate(zip(x["steps"], ans)):
        if j == 0:
            L.append(f"/-- the records task {x['id']} was given. -/\ndef {t}_list1 : List ArmRecord :=\n  {pool_lean([name_of[i] for i in x['pool']])}")
        else:
            L.append(f"/-- the records step {j} kept. -/\ndef {t}_list{j + 1} : List ArmRecord :=\n  {t}_list{j}.filter (fun a => {t}_answer{j}.contains a.id)")
        if "keep" in a:   # a kept list gets a name, so the statement does not repeat it
            L.append(f"/-- the saved answer to step {j + 1}. -/\ndef {t}_answer{j + 1} : List String := {json.dumps(a['keep'])}")
            p = step_check(st, f"{t}_list{j + 1}", ["@"]).replace('["@"]', f"{t}_answer{j + 1}")
        else:
            p = step_check(st, f"{t}_list{j + 1}", arg(a))
        props.append(f"({p})")
        L.append(f"/-- the saved answer to step {j + 1} meets its requirement. -/\ntheorem {t}_step{j + 1} : {p} := by decide +kernel")
    proof = f"{t}_step1" if len(ans) == 1 else "⟨" + ", ".join(f"{t}_step{j + 1}" for j in range(len(ans))) + "⟩"
    L.append(f"/-- the decision of task {x['id']}, from all its steps. -/\ntheorem {t}_decision :\n    " + " ∧\n    ".join(props) + f" :=\n  {proof}")
    return "\n\n".join(L)


def module(ws, stem, body, imports, intake=True):
    end = f"\n\n/-- how this file came in. -/\ndef {stem}_intake : Intake := {INTAKE.format('none', 'manual')}" if intake else ""
    (Path(ws) / "Organum" / f"{stem}.lean").write_text(
        "".join(f"import Organum.{i}\n" for i in imports) + f"\nnamespace Organum\n\n{body}{end}\n\nend Organum\n")


def lake(ws, *a):
    env = {**os.environ, "LEAN_NUM_THREADS": "3"}   # the largest checks need several GB each
    return subprocess.run(["lake", *a], cwd=ws, capture_output=True, text=True, env=env)


def build(ws, snap, safety):
    ws = Path(ws)
    ws.mkdir()
    for f in ("Organum/Core.lean", "scripts", "lakefile.toml", "lake-manifest.json", "lean-toolchain", "MAINTAINERS"):
        (shutil.copytree if (CORE / f).is_dir() else shutil.copy)(CORE / f, ws / f) if (ws / f).parent.mkdir(exist_ok=True) is None else None
    D, S = saved()
    obj, src = sources(snap, safety, {r["nct"] for r in D["arms"].values()})
    (ws / "example-source.json").write_bytes(obj[EX.split("|")[0]])
    (ws / "Organum" / "Arms.lean").write_text(lean_words())
    name_of, texts = {}, []
    for i, r in D["arms"].items():
        name_of[i], t = record(r, src[r["nct"]])
        texts.append(t)
    files = [texts[i:i + 100] for i in range(0, len(texts), 100)]
    for k, t in enumerate(files):
        module(ws, f"Trials{k}", "\n\n".join(t), ["Arms"], intake=False)
    trials = [f"Trials{k}" for k in range(len(files))]
    n = -(-len(S) // PER_FILE)
    for k in range(n):   # every n-th decision, so the largest ones do not share a file
        module(ws, f"Decisions{k:02d}", "\n\n".join(decision(x, a, name_of) for x, a in S[k::n]), trials)
    # the run's gate raised the same two limits; set here because Organum's rules bar `set_option` in a file
    (ws / "lakefile.toml").write_text((ws / "lakefile.toml").read_text().replace("defaultTargets", LIMITS + "defaultTargets"))
    (ws / "names.json").write_text(json.dumps({"records": name_of, "sources": src, "trials": trials}, indent=1))
    r = lake(ws, "build")
    print(r.stdout[-1500:], r.stderr[-1500:])
    print(len(S), "decisions,", len(name_of), "records, build", "passes" if r.returncode == 0 else "FAILS")
    sys.exit(r.returncode)


def fixes():
    """The records of the run that the table's owner corrected (fig2b/ae_groups.py): new row, and what was wrong."""
    key = lambda r: f"{r['nct']}|{r['arm']}"
    new = {key(r): r for r in map(json.loads, open(HERE.parent / "fig2b" / "arms-v2.jsonl"))}
    why = json.loads((HERE.parent / "fig2b" / "ae-changes.json").read_text())["changed"]
    old = json.loads((RUN / "tasks.json").read_text())["arms"]
    out = {}
    for i, c in why.items():
        if i in old and lean_arm(old[i]) != lean_arm(new[i]):
            f = [k for k in c["fields"] if k.endswith("counts")] or c["fields"]
            out[i] = {"record": new[i], "reason": "; ".join(f"{k} was {c['old'][k]}, posted for the randomised group as {c['new'][k]}" if c["new"][k] is not None
                                                            else f"{k} was {c['old'][k]}, not posted for this arm" for k in f)}
    return out


def correct(ws, stem, *ids):
    N, F = json.loads((Path(ws) / "names.json").read_text()), fixes()
    L, new = [], {}
    for i in ids or F:
        old = N["records"][i]
        name, text = record(F[i]["record"], N["sources"][i.split("|")[0]], " Adverse events read again from the randomised arm's group.")
        reason = json.dumps(f"replaced by {name}: {F[i]['reason']}", ensure_ascii=False)
        L += [text, f"/-- a wrong participant group was read. -/\ndef Retract_{old} : Retraction :=\n  {{ record := \"{old}\", reason := {reason} }}"]
        new[old] = name
    module(ws, stem, "\n\n".join(L), N["trials"])
    r = lake(ws, "build")
    print(len(new), "records corrected; build", r.returncode, r.stdout[-800:] if r.returncode else "")


def status(ws, out):
    r = subprocess.run([sys.executable, "scripts/check.py", "certificates"], cwd=ws, capture_output=True, text=True, check=True)
    C = json.loads(r.stdout)
    S = {k: {"label": "rests on a retracted record" if c["retracted"] else "current", "retracted": list(c["retracted"]),
             "records": c["records"], "axioms": c["axioms"]} for k, c in C.items()}
    Path(out).write_text(json.dumps(S, indent=1))
    for kind in ("_step", "_decision"):
        print(kind[1:], dict(collections.Counter(v["label"] for k, v in S.items() if kind in k)))


def replacements(ws):
    """old record -> its replacement, read from the retractions' reasons."""
    return dict(re.findall(r'record := "(R\w+)", reason := "replaced by (R\w+):', "\n".join(p.read_text() for p in (Path(ws) / "Organum").glob("Fix*.lean"))))


def kernel_batch(ws, k, items, name_of, imports):
    f = Path(ws) / f"again{k}.lean"
    text = "".join(f"import Organum.{i}\n" for i in imports) + "\nnamespace Organum.Again\nopen Organum\n\n"
    text += "\n\n".join(decision(x, a, name_of) + f"\n\n#print axioms {ident(x['id'])}_decision" for x, a in items) + "\n\nend Organum.Again\n"
    f.write_text(text)
    r = lake(ws, "env", "lean", str(f.name))
    out, lines, res = r.stdout + r.stderr, text.split("\n"), {}
    bad = collections.defaultdict(list)
    for m in re.finditer(r"(?m)^\S+\.lean:(\d+):\d+: error: ?(.*(?:\n(?!\S+\.lean:\d+).*)*)", out):
        th = next(re.match(r"theorem (\w+)", l).group(1) for l in reversed(lines[:int(m[1])]) if l.startswith("theorem "))
        kind = "not proved" if re.match(r"Tactic `decide` (failed to reduce|proved that)", m[2]) else "error: " + m[2][:200]
        bad[th].append(kind)
    for x, a in items:
        t = ident(x["id"])
        ax = re.search(rf"{t}_decision' (depends on axioms: \[(.*?)\]|does not depend on any axioms)", out, re.S)
        steps = {th: v for th, v in bad.items() if th.startswith(t + "_")}
        lost = "sorryAx" in (ax[2] or "") if ax else None
        assert ax and lost == bool(steps), (t, ax and ax[0], steps)
        res[x["id"]] = {"decision": "loses its proof" if lost else "proved again", "failed_steps": steps}
    return res


def again(ws, status_file, out):
    N, _ = json.loads((Path(ws) / "names.json").read_text()), None
    S, rep = json.loads(Path(status_file).read_text()), replacements(ws)
    name_of = {i: rep.get(n, n) for i, n in N["records"].items()}
    todo = [(x, a) for x, a in saved()[1] if S[f"Organum.{ident(x['id'])}_decision"]["label"] != "current"]
    big = [t for t in todo if t[0]["kind"] == "M" and t[0]["level"] >= 1600]   # several GB each: one at a time
    rest = [t for t in todo if t not in big]
    batches = [[t] for t in big] + [rest[k::20] for k in range(20) if rest[k::20]]
    imports = N["trials"] + [p.stem for p in (Path(ws) / "Organum").glob("Fix*.lean")]
    job = lambda k: kernel_batch(ws, k, batches[k], name_of, imports)
    with ThreadPoolExecutor(1) as heavy, ThreadPoolExecutor(2) as light:
        parts = [f.result() for f in [(heavy if k < len(big) else light).submit(job, k) for k in range(len(batches))]]
    R = {k: v for p in parts for k, v in p.items()}
    Path(out).write_text(json.dumps(dict(sorted(R.items())), indent=1, ensure_ascii=False))
    print(len(R), "affected decisions:", dict(collections.Counter(v["decision"] for v in R.values())),
          "| failed steps:", dict(collections.Counter(r if r == "not proved" else "error" for v in R.values() for s in v["failed_steps"].values() for r in s)))


def refute(ws, again_file, out):
    """For every decision that lost its proof: the kernel proves that its first failing step is now false."""
    N, R, rep = json.loads((Path(ws) / "names.json").read_text()), json.loads(Path(again_file).read_text()), replacements(ws)
    name_of = {i: rep.get(n, n) for i, n in N["records"].items()}
    head = "".join(f"import Organum.{i}\n" for i in N["trials"] + [p.stem for p in (Path(ws) / "Organum").glob("Fix*.lean")])

    def one(t):
        x, a = t
        j = min(int(s[-1]) for s in R[x["id"]]["failed_steps"])
        text = re.sub(r"\n\n/-- [^\n]*\ntheorem [\s\S]*?(?=\n\n|$)", "", decision(x, a, name_of))   # the lists and answers only
        ans = f"{ident(x['id'])}_answer{j}"
        p = step_check(x["steps"][j - 1], f"{ident(x['id'])}_list{j}", ["@"] if "keep" in a[j - 1] else arg(a[j - 1])).replace('["@"]', ans)
        f = Path(ws) / f"refute_{ident(x['id'])}.lean"
        f.write_text(f"{head}\nnamespace Organum.Again\nopen Organum\n\n{text}\n\ntheorem wrong : ({p.removesuffix(' = true')}) = false := by decide +kernel\n#print axioms wrong\n\nend Organum.Again\n")
        r = lake(ws, "env", "lean", f.name)
        ax = re.search(r"wrong' depends on axioms: \[(.*?)\]", r.stdout, re.S)
        return x["id"], {"step": j, "refuted": r.returncode == 0 and bool(ax) and "sorryAx" not in ax[1]}

    todo = [t for t in saved()[1] if R.get(t[0]["id"], {}).get("failed_steps")]
    big = lambda t: t[0]["kind"] == "M" and t[0]["level"] >= 1600
    with ThreadPoolExecutor(1) as heavy, ThreadPoolExecutor(2) as light:
        res = dict(f.result() for f in [(heavy if big(t) else light).submit(one, t) for t in todo])
    Path(out).write_text(json.dumps(res, indent=1))
    print(sum(v["refuted"] for v in res.values()), "of", len(res), "refuted by the kernel; not:", [k for k, v in res.items() if not v["refuted"]])


def sweep(ws, out):
    """Change one record at a time; evaluate every decision that rests on it with the same Lean words, compiled."""
    ws, (D, S), F = Path(ws), saved(), fixes()
    idx = {i: k for k, i in enumerate(D["arms"])}
    recs = list(D["arms"].values())
    L = ["import Organum.Arms", "open Organum", ""]
    for k, r in enumerate(recs):
        L.append(f"def r{k} : ArmRecord := {lean_arm(r)}")
    for i, f in F.items():
        L.append(f"def n{idx[i]} : ArmRecord := {lean_arm(f['record'])}")
    chunks = [", ".join(f"r{k}" for k in range(i, min(i + 50, len(recs)))) for i in range(0, len(recs), 50)]
    L.append("def recs : Array ArmRecord := (" + " ++ ".join(f"[{c}]" for c in chunks) + ").toArray")
    L.append("def fixed : List (Nat × ArmRecord) := [" + ", ".join(f"({idx[i]}, n{idx[i]})" for i in F) + "]")
    for n, (x, ans) in enumerate(S):
        steps = []
        for j, (st, a) in enumerate(zip(x["steps"], ans)):
            steps.append(f"  let ok := ok && ({step_check(st, 'prev', arg(a))[:-len(' = true')]})")
            if "keep" in a:
                steps.append(f"  let prev := prev.filter (fun a => {json.dumps(a['keep'])}.contains a.id)")
        L.append(f"def d{n} (prev : List ArmRecord) : Bool :=\n  let ok := true\n" + "\n".join(steps) + "\n  ok")
        L.append(f"def p{n} : Array Nat := #{[idx[i] for i in x['pool']]}")
    L.append("def decisions : Array (Array Nat × (List ArmRecord → Bool)) := #[" + ", ".join(f"(p{n}, d{n})" for n in range(len(S))) + "]")
    L.append("""
def run (kind : String) (k : Nat) (new : Option ArmRecord) : IO Unit := do
  let mut rests := 0
  let mut lost : Array Nat := #[]
  for n in [0:decisions.size] do
    let (p, d) := decisions[n]!
    if p.contains k then
      rests := rests + 1
      let l := p.toList.filterMap (fun i => if i == k then new else recs[i]?)
      if !d l then lost := lost.push n
  IO.println s!"{kind} {k} {rests} {lost}"

def main : IO Unit := do
  for n in [0:decisions.size] do
    let (p, d) := decisions[n]!
    if !d (p.toList.filterMap (recs[·]?)) then IO.println s!"before {n} fails"
  let all := decisions.size.fold (init := #[]) fun n _ acc =>
    let (p, d) := decisions[n]!
    if d (p.toList.filterMap fun i => (fixed.lookup i).orElse fun _ => recs[i]?) then acc else acc.push n
  IO.println s!"all 0 0 {all}"
  for (k, r) in fixed do run "corrected" k (some r)
  for k in [0:recs.size] do run "withdrawn" k none
""")
    (ws / "Sweep.lean").write_text("\n".join(L))
    toml = ws / "lakefile.toml"
    if "sweep" not in toml.read_text():
        toml.write_text(toml.read_text() + '\n[[lean_exe]]\nname = "sweep"\nroot = "Sweep"\n')
    b = lake(ws, "build", "sweep")
    if b.returncode:
        sys.exit(b.stdout[-3000:] + b.stderr[-1000:])
    r = lake(ws, "exe", "sweep")
    ids, rid_ = [x["id"] for x, _ in S], list(D["arms"])
    res = {"before_fails": [], "all": None, "corrected": {}, "withdrawn": {}}
    for line in r.stdout.splitlines():
        kind, k, rests, lost = line.split(" ", 3)
        if kind == "before":
            res["before_fails"].append(ids[int(k)])
            continue
        lost = [ids[n] for n in json.loads(lost.removeprefix("#"))]
        if kind == "all":
            res["all"] = lost
        else:
            res[kind][rid_[int(k)]] = {"rests": int(rests), "lost": lost}
    Path(out).write_text(json.dumps(res, indent=1, ensure_ascii=False))
    print("before: failing", len(res["before_fails"]), "| all corrections together: lost", len(res["all"]))
    for kind in ("corrected", "withdrawn"):
        v = list(res[kind].values())
        used = [q for q in v if q["rests"]]
        print(kind, len(v), "records; rested on by (mean)", round(sum(q["rests"] for q in v) / len(v), 1), "; pairs", sum(q["rests"] for q in v),
              "lost", sum(len(q["lost"]) for q in v), "; changes with no loss", sum(not q["lost"] for q in used), "of", len(used),
              "; most lost", max(len(q["lost"]) for q in v))


if __name__ == "__main__":
    {"build": build, "correct": correct, "status": status, "again": again, "refute": refute, "sweep": sweep}[sys.argv[1]](*sys.argv[2:])

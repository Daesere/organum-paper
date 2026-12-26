"""The decision gate of the demonstration (DESIGN.md, step 5), and Organum's own contribution check beside it.

decide(): accepts a submitted file only if one of its theorems proves the challenge we wrote.
  1. Text rules: Organum's check.py, and strict() below. Nothing in the file may run while it is built.
  2. Our challenge is built first, on its own. Then Lean builds the file.
  3. The kernel replays the file (`leanchecker`), so nothing can enter unchecked.
  4. Gate.lean loads both compiled files as data and asks the kernel whether the theorem proves the challenge.
     Nothing is parsed or elaborated beside the submission, so it cannot change what the challenge says.
  5. Its axioms are within Lean's three.
  6. Only with current=True: no record it rests on is retracted. Whoever deploys the gate chooses this.
"""
import json, os, re, resource, signal, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


TIMEOUT = 300                                      # seconds of processor time for one process: a busy machine cannot use it up
WALL = 3600                                        # seconds on the clock; reaching this is the machine's fault, not the file's
FREE = int(os.environ.get("GATE_FREE_MB", "0"))    # wait for this much free memory before starting a process
MEMORY = int(os.environ.get("GATE_MB", "8192"))    # for Lean building one file: its own limit, reported as an error
# What check.py's text rules miss (found 23 Dec 2026; see results/family.json): a command later on a line, the
# other ways to declare notation, reading a local file, an import that does not start its line.
# Also: a quote inside a character literal ('"'), a raw or interpolated string or a « » name makes check.py read code
# as text, which hides everything after it; and `1axiom` is a number followed by `axiom`. So the code is read again
# here, and whatever could make this reading differ from Lean's is refused.
WORDS = """axiom sorry native_decide run_cmd run_tac run_elab run_meta by_elab elab macro syntax notation initialize unsafe
extern implemented_by set_option attribute macro_rules elab_rules builtin_initialize declare_syntax_cat infix infixl infixr
prefix postfix notation3 include_str include_bytes load_dynlib dbg_trace simproc""".split()


def read_code(text):
    """(code without comments and strings, why it cannot be read safely or None)"""
    out, i, n = [], 0, len(text)
    while i < n:
        two = text[i:i + 2]
        if two == "/-":
            if text[i:i + 4] in ("/--/", "/-!/"):
                return "", "an unclear comment"
            depth, i = 1, i + 2
            while i < n and depth:
                two = text[i:i + 2]
                step = {"/-": 1, "-/": -1}.get(two, 0)
                depth, i = depth + step, i + (2 if step else 1)
            out.append(" ")
        elif two == "--":
            while i < n and text[i] != "\n":
                i += 1
        elif text[i] == '"':
            before = "".join(out[-80:])
            run = re.search(r"[\w'.]*$", before.rstrip("#"))[0]
            if before.endswith(("'", "'\\")) or before.rstrip().endswith("!"):
                return "", "a quote in a character literal or an interpolated string"
            if run.endswith("r") and not re.fullmatch(r"[A-Za-z_]{2,}", run):
                return "", "a raw string"
            i += 1
            while i < n and text[i] != '"':
                i += 2 if text[i] == "\\" else 1
            i += 1
            out.append('""')
        elif text[i] in "«»":
            return "", "a « » name"
        else:
            out.append(text[i])
            i += 1
    return "".join(out), None


def strict(text):
    code, bad = read_code(text)
    if bad:
        return [bad]
    out = [f"forbidden `{w}`" for w in WORDS if re.search(rf"(?<![A-Za-z])(?<![A-Za-z]_){w}(?![\w'])", code)]
    out += [f"forbidden {what}" for pat, what in ((r"#[a-z]", "`#` command"), (r"@\s*\[", "attribute"),
                                                 (r"(?<![\w'])0[xXbBoO]", "non-decimal number")) if re.search(pat, code)]
    if len(re.findall(r"(?<![A-Za-z])import(?![\w'])", code)) != len(re.findall(r"(?m)^import Organum\.\w+$", code)):
        out.append("an import that is not a plain `import Organum.X` line")
    return out


MACHINE = re.compile(r"Resource temporarily unavailable|failed to create thread|No space left|Too many open files")


def free_mb():
    return int(re.search(r"MemAvailable:\s*(\d+)", Path("/proc/meminfo").read_text())[1]) // 1024


def wait_for_memory():
    for _ in range(120):
        if free_mb() >= FREE:
            return
        time.sleep(10)
    raise RuntimeError(f"less than {FREE} MB of memory was free for 20 minutes")


def sh(ws, *a, **env):
    for wait in (2, 10, 30, None):
        wait_for_memory()
        try:
            r = subprocess.run(a, cwd=ws, capture_output=True, text=True, env={**os.environ, **env}, timeout=WALL,
                               preexec_fn=lambda: resource.setrlimit(resource.RLIMIT_CPU, (TIMEOUT, TIMEOUT + 10)))
        except subprocess.TimeoutExpired:
            raise RuntimeError(f"a check took over {WALL} s on the clock")
        if r.returncode in (-signal.SIGXCPU, 128 + signal.SIGXCPU):
            return subprocess.CompletedProcess(a, 124, "", "error: stopped after the time limit")
        killed = r.returncode in (-signal.SIGKILL, 128 + signal.SIGKILL)       # by the system, for memory
        if r.returncode == 0 or not (killed or MACHINE.search(r.stdout + r.stderr)):
            return r
        if wait is None:       # the machine failed, not the file: this must never count as a refusal
            raise RuntimeError("the machine ran out of a resource" + " (memory)" * killed + ": " + (r.stderr + r.stdout)[-300:])
        time.sleep(wait)


def text_rules(ws, stem, extra=True):
    r = sh(ws, sys.executable, "-B", "-c", "import sys, re; sys.path.insert(0, 'scripts'); import check; "
           f"p = 'Organum/{stem}.lean'; check.shape(p); print('\\n'.join(check.errors))")
    if r.returncode:
        return ["the file cannot be read by the checker"]
    bad = [e.split(": ", 1)[1] for e in r.stdout.strip().splitlines()]
    if extra:
        bad += [e for e in strict((Path(ws) / "Organum" / f"{stem}.lean").read_text(encoding="utf-8")) if e not in bad]
    return bad


def compile_module(ws, stem):
    out = f".lake/build/lib/lean/Organum/{stem}.olean"
    r = sh(ws, "lake", "env", "lean", "-M", str(MEMORY), "-DmaxRecDepth=200000", "-DmaxHeartbeats=0", "-o", out, "-i", out[:-5] + "ilean", f"Organum/{stem}.lean")
    m = re.search(r"error: ?(.*(?:\n(?!\S+\.lean:).*)*)", r.stdout + r.stderr)
    return None if r.returncode == 0 else re.sub(r"\s+", " ", m[1] if m else (r.stdout + r.stderr))[:220]


def retracted(ws):
    return set(re.findall(r'record := "(R\w+)"', "\n".join(p.read_text() for p in (Path(ws) / "Organum").glob("Fix*.lean"))))


def replay(ws, *stems):
    r = sh(ws, "lake", "env", "leanchecker", *(f"Organum.{s}" for s in stems))
    return None if r.returncode == 0 else re.sub(r"\s+", " ", (r.stdout + r.stderr).strip())[:220]


def decide(ws, stem, theorem, challenge, imports, current=False, rules=True):
    """{"accepted", "why", "records", "retracted"} for the theorem of Organum/<stem>.lean against the challenge.
    rules=False skips the text rules, to test the comparison alone; never use it on a file from a model."""
    ws = Path(ws)
    no = lambda why, **k: {"accepted": False, "why": why, **k}
    bad = text_rules(ws, stem) if rules else []
    if bad:
        return no("text rules: " + "; ".join(bad))
    c = f"Challenge_{stem}"
    path = ws / "Organum" / f"{c}.lean"
    path.write_text("".join(f"import Organum.{i}\n" for i in imports)
                    + f"\nnamespace Organum\n\n/-- our challenge. -/\ndef {c} : Prop := {challenge}\n\nend Organum\n")
    try:
        err = compile_module(ws, c)
        if err:
            raise RuntimeError("our own challenge does not build: " + err)
        err = compile_module(ws, stem)
        if err:
            return no("Lean does not build it: " + err)
        err = replay(ws, stem)
        if err:
            return no("kernel replay: " + err)
        r = sh(ws, "lake", "env", "lean", "--run", str(HERE / "Gate.lean"), f"Organum.{c}", f"Organum.{stem}", f"Organum.{c}", f"Organum.{theorem}")
        if r.returncode:
            return no("the comparison stopped: " + (r.stderr + r.stdout)[-200:])
        g = json.loads(r.stdout.strip().splitlines()[-1])
    finally:
        path.unlink()
    if not g["ok"]:
        return no(g["why"][:220])
    extra = set(g["axioms"]) - AXIOMS
    if extra:
        return no(f"axioms {sorted(extra)}")
    recs = sorted(r.split(".")[-1] for r in g["records"])
    old = sorted(set(recs) & retracted(ws))
    if current and old:
        return no("rests on a retracted record: " + ", ".join(old), records=recs, retracted=old)
    return {"accepted": True, "why": "", "records": recs, "retracted": old}


def library(ws, stem, submitter="model"):
    """Organum's contribution check for one new file: its text rules (and strict()) first, so that nothing a model
    wrote runs here; then the build, the kernel replay, axioms, docstrings and how each record says it came in.
    Organum's CI does the same with `lake check` in a sandbox."""
    ws = Path(ws)
    bad = text_rules(ws, stem)
    if bad:
        return {"accepted": False, "why": "text rules: " + "; ".join(bad)}
    err = compile_module(ws, stem)
    if err:
        return {"accepted": False, "why": "Lean does not build it: " + err}
    err = replay(ws, stem)
    if err:
        return {"accepted": False, "why": "kernel replay: " + err}
    r = sh(ws, "lake", "env", "lean", "--run", "scripts/Entries.lean", f"Organum.{stem}")
    if r.returncode:
        return {"accepted": False, "why": "cannot be loaded: " + (r.stderr + r.stdout)[-200:]}
    es = [json.loads(l) for l in r.stdout.splitlines()]
    why = [f"{e.get('name', stem)}: {x}" for e in es for x in e["errors"]]
    why += [f"axioms {a}" for a in sorted({a for e in es for a in e.get("axioms", [])} - AXIOMS)]
    for e in es:
        it = e.get("intake") or {}
        if e.get("kind") == "record" and (it.get("route") != "manual" or it.get("submitter") != submitter):
            why.append(f"{e['name']}: route must be manual and submitter {submitter}")
    if why:
        return {"accepted": False, "why": "; ".join(why)[:400]}
    old = retracted(ws)
    short = lambda n: n.split(".")[-1]
    return {"accepted": True, "why": "", "entries": es,
            "certificates": {e["name"].split(".", 1)[1]: {"axioms": e["axioms"], "records": sorted(map(short, e["records"])),
                             "retracted": sorted(set(map(short, e["records"])) & old)} for e in es if e.get("kind") == "claim"}}

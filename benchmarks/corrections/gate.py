"""The decision gate of the demonstration (DESIGN.md, step 5), and Organum's own contribution check beside it.

decide(): accepts a submitted file only if one of its theorems proves the challenge we wrote.
  1. The text rules of Organum's check.py: nothing in the file may run while it is built.
  2. Lean builds the file, then `theorem Accepted : <challenge> := <submitted theorem>`.
  3. The kernel replays that result (`leanchecker`), so nothing can enter unchecked.
  4. Its axioms are within Lean's three.
  5. Only with current=True: no record it rests on is retracted. Whoever deploys the gate chooses this.
The records are read from Accepted, whose statement is ours, so a submission cannot hide them.
"""
import json, os, re, subprocess, sys
from pathlib import Path

AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def sh(ws, *a, **env):
    return subprocess.run(a, cwd=ws, capture_output=True, text=True, env={**os.environ, **env})


def text_rules(ws, stem):
    r = sh(ws, sys.executable, "-c", "import sys; sys.path.insert(0, 'scripts'); import check; "
           f"check.shape('Organum/{stem}.lean'); print('\\n'.join(check.errors))")
    return [e.split(": ", 1)[1] for e in r.stdout.strip().splitlines()] or ([r.stderr[-200:]] if r.returncode else [])


def compile_module(ws, stem):
    out = f".lake/build/lib/lean/Organum/{stem}.olean"
    r = sh(ws, "lake", "env", "lean", "-DmaxRecDepth=200000", "-DmaxHeartbeats=0", "-o", out, "-i", out[:-5] + "ilean", f"Organum/{stem}.lean")
    m = re.search(r"error: ?(.*(?:\n(?!\S+\.lean:).*)*)", r.stdout + r.stderr)
    return None if r.returncode == 0 else re.sub(r"\s+", " ", m[1] if m else (r.stdout + r.stderr))[:220]


def certificate(ws, stem, name):
    r = sh(ws, "lake", "env", "lean", "--run", "scripts/Entries.lean", f"Organum.{stem}")
    for line in r.stdout.splitlines():
        e = json.loads(line)
        if e.get("name") == f"Organum.{name}":
            return e
    raise RuntimeError(r.stdout[-300:] + r.stderr[-300:])


def retracted(ws):
    return set(re.findall(r'record := "(R\w+)"', "\n".join(p.read_text() for p in (Path(ws) / "Organum").glob("Fix*.lean"))))


def replay(ws, *stems):
    r = sh(ws, "lake", "env", "leanchecker", *(f"Organum.{s}" for s in stems))
    return None if r.returncode == 0 else re.sub(r"\s+", " ", (r.stdout + r.stderr).strip())[:220]


def decide(ws, stem, theorem, challenge, imports, current=False):
    """{"accepted", "why", "records", "retracted"} for the theorem of Organum/<stem>.lean against the challenge."""
    ws = Path(ws)
    no = lambda why, **k: {"accepted": False, "why": why, **k}
    bad = text_rules(ws, stem)
    if bad:
        return no("text rules: " + "; ".join(bad))
    err = compile_module(ws, stem)
    if err:
        return no("Lean does not build it: " + err)
    g = f"Accepted_{stem}"
    (ws / "Organum" / f"{g}.lean").write_text("".join(f"import Organum.{i}\n" for i in [*imports, stem]) +
        f"\nnamespace Organum\n\n/-- the challenge, proved by the submission. -/\ntheorem {g} : {challenge} := {theorem}\n\nend Organum\n")
    try:
        err = compile_module(ws, g)
        if err:
            return no("does not prove the challenge: " + err)
        err = replay(ws, stem, g)
        if err:
            return no("kernel replay: " + err)
        e = certificate(ws, g, g)
    finally:
        (ws / "Organum" / f"{g}.lean").unlink()
    extra = set(e["axioms"]) - AXIOMS
    if extra:
        return no(f"axioms {sorted(extra)}")
    recs = [r.split(".")[-1] for r in e["records"]]
    old = sorted(set(recs) & retracted(ws))
    if current and old:
        return no("rests on a retracted record: " + ", ".join(old), records=recs, retracted=old)
    return {"accepted": True, "why": "", "records": recs, "retracted": old}


def library(ws, stem):
    """Organum's contribution check for one new file: check.py's rules, the build, the kernel replay."""
    bad = text_rules(ws, stem)
    err = compile_module(ws, stem)
    if err:
        return {"accepted": False, "why": "; ".join(["Lean does not build it: " + err] + bad), "layers": ["build"] + ["text rules"] * bool(bad)}
    layers, why = ["text rules"] * bool(bad), list(bad)
    rep = replay(ws, stem)
    if rep:
        layers.append("kernel replay"); why.append(rep)
    r = sh(ws, "lake", "env", "lean", "--run", "scripts/Entries.lean", f"Organum.{stem}")
    es = [json.loads(l) for l in r.stdout.splitlines()]
    extra = sorted({a for e in es for a in e.get("axioms", [])} - AXIOMS)
    if extra:
        layers.append("axioms"); why.append(f"axioms {extra}")
    shape = [x for e in es for x in e["errors"]]
    if shape:
        layers.append("entry shape"); why += shape
    old = retracted(ws)
    certs = {e["name"].split(".", 1)[1]: {"records": [x.split(".")[-1] for x in e["records"]],
             "retracted": sorted({x.split(".")[-1] for x in e["records"]} & old)} for e in es if e.get("kind") == "claim"}
    return {"accepted": not layers, "why": "; ".join(why), "layers": layers, "certificates": certs}

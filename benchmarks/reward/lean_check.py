"""Lean checks a submission after the model has written it, and the reward follows from the claim that was proved."""
import json, os, re, resource, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from challenges import WORDS

LEAN = os.environ.get("LEAN", "lean")
SECONDS, MEMORY_MB = 30, 3000
HEAD = re.compile(r"\s*(?:From\s+(\d{1,6})|(Never)|Between\s+(\d{1,6})\s+(\d{1,6}))\s*:=\s*by\b")
# The proof may only be tactics: nothing that adds a declaration, changes Lean's settings or language, or runs a program.
FORBIDDEN = re.compile(r"#|«|\b(sorry|admit|axiom|constant|native_decide|ofReduceBool|theorem|lemma|def|abbrev|example|instance|structure|inductive|"
                       r"class|opaque|unsafe|partial|import|open|export|namespace|section|end|universe|variable|set_option|attribute|local|scoped|"
                       r"notation|infixl?|infixr|prefix|postfix|macro|macro_rules|syntax|elab|elab_rules|declare_\w+|initialize|run_tac|run_cmd|"
                       r"run_elab|by_elab|run_meta|eval|IO|Lean|unseal|mutual|deriving|debug|trace|dbg_trace|include|omit)\b")
AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def parse(reply, claims=None):
    """(k, "never" or [lo, hi], tactic text) from what follows `theorem claim : `, up to the end of the code block; None if unreadable.
    With claims, a name and how many numbers follow it: ([name, numbers...], tactic text)."""
    text = reply.split("```")[0].rstrip()
    if claims:
        m = re.match(r"\s*([A-Z]\w*)((?:\s+\d{1,6})*)\s*:=\s*by\b", text)
        if not m or claims.get(m[1]) != len(m[2].split()) or FORBIDDEN.search(text[m.end():]):
            return None
        return [m[1], *map(int, m[2].split())], text[m.end():]
    m = HEAD.match(text)
    if not m or FORBIDDEN.search(text[m.end():]):
        return None
    return ("never" if m[2] else int(m[1]) if m[1] else [int(m[3]), int(m[4])]), text[m.end():]


def limits():
    resource.setrlimit(resource.RLIMIT_CPU, (SECONDS, SECONDS))


def check(challenge, reply):
    """The proved claim (k or "never"), or None. We write the statement; the model's text is only the proof below it."""
    p = parse(reply, challenge.get("claims"))
    if p is None:
        return None
    said, proof = p
    claim = " ".join(map(str, said)) if challenge.get("claims") else "Never" if said == "never" else "Between {} {}".format(*said) if isinstance(said, list) else f"From {said}"
    src = f"namespace Open\n{challenge.get('words', WORDS)}\n{challenge['lean']}\ntheorem claim : {claim} := by{proof}\n\n"
    line = src.count("\n") + 1
    src += "#print axioms claim\nend Open\n"
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "S.lean"
        f.write_text(src)
        try:
            r = subprocess.run([LEAN, "--json", "-j1", "-M", str(MEMORY_MB), str(f)], capture_output=True, text=True, timeout=2 * SECONDS, preexec_fn=limits, cwd=d)
        except subprocess.TimeoutExpired:
            return None
    said_axioms = [m["data"] for m in map(json.loads, r.stdout.splitlines()) if m["severity"] == "information" and m["pos"]["line"] == line]
    m = re.fullmatch(r"'Open\.claim' (?:does not depend on any axioms|depends on axioms: \[(.*)\])", said_axioms[0], re.S) if len(said_axioms) == 1 else None
    if r.returncode or not m or not set(filter(None, re.split(r"[,\s]+", m[1] or ""))) <= AXIOMS:
        return None
    return said


def reward(claim):
    """0 if nothing was proved. "Never" settles the question fully: 1. "From k" earns more the smaller k is: 1 for 0,
    a half for 10, a tenth for 90. The best possible k isn't needed, or known, to compute it.
    "Between lo hi" earns (lo + 1) / hi: 1 if it names the exact weight of the change, a half if hi is twice as large."""
    if isinstance(claim, list):
        return (claim[0] + 1) / max(claim[1], 1)
    return 0.0 if claim is None else 1.0 if claim == "never" else 10 / (10 + claim)


def check_all(pairs, workers=2):
    with ThreadPoolExecutor(workers) as ex:
        return list(ex.map(lambda p: check(*p), pairs))

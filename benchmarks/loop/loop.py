"""What every loop test shares: the lock file, saved steps, one Lean check at a time, and attempts at a challenge.
Rules: SPEC.md, section 1. The screen shows progress and cost, never a verdict."""
import concurrent.futures as cf
import csv
import fcntl
import hashlib
import importlib
import json
import os
import random
import re
import resource
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROJECT = Path(os.environ.get("LOOP_PROJECT", HERE / "project"))
RESULTS = Path(os.environ.get("LOOP_RESULTS", HERE / "results"))
OPUS, SONNET = "claude-opus-5-5", "claude-sonnet-5-5"
NS = "Organum.LoopTests"
CAP, CALLS, TRIES = 2.50, 4, 3
CPU, WALL, MEMORY = 300, 600, 4096                             # one Lean check: seconds, seconds, MB
AXIOMS = {"propext", "Quot.sound", "Classical.choice"}
FORBIDDEN = re.compile(r"\b(sorry|admit|native_decide|axiom|unsafe|partial|import|macro|macro_rules|syntax|notation|infix[lr]?|prefix|"
                       r"postfix|elab|elab_rules|by_elab|term_elab|run_cmd|run_tac|run_meta|\w*simproc\w*|\w*propagator|binder_predicate|declare_\w+|register_\w+|"
                       r"initialize|builtin_\w+|set_option|attribute|extern|implemented_by|opaque|instance|deriving|unseal|export|end|"
                       r"namespace|mutual|meta|include_str|_root_|Lean|IO)\b|@\[|#[a-z]\w*|\b\w+!\s*\"|\br#*\"|«|\+native")
# $ per token at list price: input, output, cache write, cache read (as in reader/llm.py)
PRICE = {OPUS: (4e-6, 20e-6, 5e-6, 0.20e-6), SONNET: (2e-6, 10e-6, 2.5e-6, 0.10e-6),
         "claude-haiku-5-5": (0.10e-6, 0.50e-6, 0.125e-6, 0.010e-6), "google/gemini-helium": (1.5e-6, 7.5e-6, 1.5e-6, 1.5e-6)}
BUDGET = float(os.environ.get("LOOP_BUDGET", "250"))            # for everything in the results folder together
USAGE = ("input_tokens", "output_tokens", "cache_creation_input_tokens", "cache_read_input_tokens")
LIMIT = re.compile(r"hit your [\w -]*limit|usage limit|rate limit|limit \S* ?resets|resets \d{1,2}(?::\d{2})?\s*(?:am|pm)", re.I)
FLAGGED = re.compile(r"refus|flagged|usage policy|safety classifier", re.I)
CUT = "(the reply was cut off because it was too long)"
one_lean, purse = threading.Lock(), threading.Lock()
money = {"spent": None, "held": 0.0}


class Stop(Exception):
    """The run cannot go on now. Nothing is lost: the same command goes on from here."""


class Refused(Exception):
    """The model declined. The attempt ends unsolved and says so."""


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def save(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.name + ".part")
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(value if isinstance(value, str) else json.dumps(value, indent=1, ensure_ascii=False))
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def alone():
    """Refuses a second copy. The lock is dropped when the program ends, however it ends."""
    RESULTS.mkdir(parents=True, exist_ok=True)
    f = open(RESULTS / ".running", "w")
    try:
        fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        sys.exit("another copy is already running")
    return f


# --- the model --------------------------------------------------------------------------------------------------------

class Claude:
    """The pinned `claude` program on the subscription: one fresh conversation a call, no tools, no saved session."""
    def __init__(self, effort="high"):
        if os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN"):
            sys.exit("unset ANTHROPIC_API_KEY and ANTHROPIC_AUTH_TOKEN first, or the API would be billed")
        self.exe, self.effort = os.path.realpath(os.environ["READER_CLAUDE"]), effort
        self.env = {**{k: os.environ[k] for k in ("HOME", "USER") if k in os.environ}, "PATH": "/usr/local/bin:/usr/bin:/bin",
                    "LANG": "C.UTF-8", "DISABLE_AUTOUPDATER": "1", "CLAUDE_CODE_MAX_OUTPUT_TOKENS": "32000"}

    def call(self, model, system, content):
        """content: a list of parts, as the Claude API takes them. (text, usage)"""
        with tempfile.TemporaryDirectory() as cwd, tempfile.TemporaryDirectory() as sd:
            save(f"{sd}/system.txt", system)
            r = subprocess.run([self.exe, "-p", "--model", model, "--effort", self.effort, "--tools", "", "--system-prompt-file",
                                f"{sd}/system.txt", "--input-format", "stream-json", "--output-format", "stream-json", "--verbose",
                                "--no-session-persistence", "--setting-sources", "", "--strict-mcp-config",
                                "--settings", '{"switchModelsOnFlag": false}'], cwd=cwd, env=self.env,
                               input=json.dumps({"type": "user", "message": {"role": "user", "content": content}}) + "\n",
                               capture_output=True, text=True, timeout=3600)
        end = {}
        for line in r.stdout.splitlines():
            if line.startswith("{") and '"result"' in line:
                j = json.loads(line)
                end = j if j.get("type") == "result" else end
        text = end.get("result") or ""
        if (not end or end.get("is_error") or not text) and LIMIT.search(text + r.stdout[-2000:] + r.stderr):
            raise Stop(f"usage limit reached: {(text or r.stderr)[-200:]}")
        if end.get("stop_reason") == "refusal" or end.get("is_error") and FLAGGED.search(json.dumps(end)[:2000]):
            raise Refused(text[:200])
        u = end.get("usage") or {}
        usage = {**{k: u.get(k, 0) or 0 for k in USAGE}, "served_model": sorted(end.get("modelUsage") or {})}
        if end.get("stop_reason") == "max_tokens" or "output token maximum" in text:
            return CUT, usage
        if any(not m.startswith(model) for m in usage["served_model"]):
            raise Stop(f"asked for {model}, served by {usage['served_model']}")
        if not text or end.get("is_error"):
            raise RuntimeError(f"no answer (exit {r.returncode}): {(text or r.stderr or r.stdout)[-300:]}")
        return text, usage


class OpenRouter:
    """A model of another maker, paid for with OPENROUTER_API_KEY. No other model may stand in for it."""
    def __init__(self):
        self.key = os.environ.get("OPENROUTER_API_KEY") or sys.exit("set OPENROUTER_API_KEY first")

    def call(self, model, system, content):
        body = {"model": model, "messages": [{"role": "system", "content": system}, {"role": "user", "content": content}],
                "usage": {"include": True}, "max_tokens": 8000, "provider": {"allow_fallbacks": False}}
        req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(body).encode(),
                                     headers={"Authorization": f"Bearer {self.key}", "Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=600) as r:
            j = json.load(r)
        if "error" in j:
            raise RuntimeError(f"OpenRouter: {str(j['error'])[:300]}")
        if not str(j.get("model")).startswith(model):
            raise Stop(f"asked for {model}, served by {j.get('model')}")
        u = j.get("usage") or {}
        return j["choices"][0]["message"]["content"] or "(empty)", {"input_tokens": u.get("prompt_tokens", 0), "output_tokens": u.get("completion_tokens", 0),
                                                                   "cost": u.get("cost") or 0.0, "served_model": [j.get("model")]}


def client(effort="high"):
    if os.environ.get("LOOP_FAKE"):                             # made-up replies, for trials: no model is called
        return importlib.import_module(os.environ["LOOP_FAKE"]).Client()
    return Claude(effort)


def usd(model, usage):
    return usage["cost"] if "cost" in usage else sum(usage.get(k, 0) * p for k, p in zip(USAGE, PRICE[model]))


def already_spent():
    return sum(r["usd"] for f in RESULTS.glob("**/*.json") if f.parent != RESULTS for r in read(f).get("replies", []))


def call(c, model, system, content):
    """One reply. Trouble is tried three times, then stops the run. The most a call can cost is set aside first, so the
    budget holds with four calls at once."""
    most = usd(model, {"cache_creation_input_tokens": 60000, "output_tokens": 128000})        # the program itself asks up to four times 32,000
    with purse:
        money["spent"] = already_spent() if money["spent"] is None else money["spent"]
        if money["spent"] + money["held"] + most > BUDGET:
            raise Stop(f"the next call could pass the budget of ${BUDGET:.0f} (${money['spent']:.2f} spent)")
        money["held"] += most
    cost, err = 0.0, None
    try:
        for _ in range(3):
            try:
                text, usage = c.call(model, system, content)
                cost += usd(model, usage)
                return text, usage
            except (RuntimeError, ValueError, subprocess.TimeoutExpired, OSError) as e:
                err = str(e)[:300]
                if isinstance(e, subprocess.TimeoutExpired):   # its cost is unknown, so it counts as the most it can be
                    cost += most
                    save(RESULTS / f"lost/{time.time_ns()}.json", {"replies": [{"usd": most, "why": "no reply in an hour"}]})
        raise Stop(f"no answer from the model three times: {err}")
    finally:
        with purse:
            money["held"] -= most
            money["spent"] += cost


def talk(turns):
    """The program takes one message, so earlier turns go in labelled."""
    if len(turns) > 1:
        turns = [f"[Turn {i}: {'you replied' if i % 2 == 0 else 'message to you'}]\n{t}" for i, t in enumerate(turns, 1)]
        turns.append("[End of turns] Reply to the last message only.")
    return [{"type": "text", "text": "\n\n".join(turns)}]


def blocks(text, lang):
    return re.findall(rf"```{lang}[ \t]*\n(.*?)```", text, re.S)


# --- Lean -------------------------------------------------------------------------------------------------------------

def limits():
    resource.setrlimit(resource.RLIMIT_CPU, (CPU, CPU + 5))


def lean(module, text):
    """Compiles one text as a file of the project, alone. (ok, output). It is only a try: the project's own files are
    left as they are. A machine failure is tried again, then stops the run."""
    path = PROJECT / ".tries" / f"{module}.lean"
    save(path, text)
    olean = PROJECT / ".lake/build/lib/lean" / (module.replace(".", "/") + ".olean")
    olean.parent.mkdir(parents=True, exist_ok=True)
    why = ""
    for _ in range(3):
        with one_lean:
            try:
                r = subprocess.run(["lake", "env", "lean", "-DmaxErrors=100000", "-M", str(MEMORY), "-o", str(olean), str(path)],
                                   cwd=PROJECT, capture_output=True, text=True, timeout=WALL, preexec_fn=limits)
            except subprocess.TimeoutExpired:
                why = "it took too long on the clock"
                continue
        out = (r.stdout + r.stderr).replace(str(path) + ":", "line ").replace(str(PROJECT), "")
        if r.returncode in (-24, 152) or r.returncode == 137 and "CPU" in out:
            return False, f"Lean was stopped after {CPU} seconds of computing. Use a cheaper proof."
        if r.returncode < 0 or r.returncode > 128:
            why = f"Lean was killed (code {r.returncode}), perhaps for lack of memory"
            continue
        return r.returncode == 0 and "declaration uses 'sorry'" not in out, out
    raise Stop(f"{module}: {why}, three times. Close other programs and start again.")


def build(*modules):
    with one_lean:
        r = subprocess.run(["lake", "build", *modules], cwd=PROJECT, capture_output=True, text=True)
    if r.returncode:
        sys.exit("lake build failed:\n" + (r.stdout + r.stderr)[-3000:])


def uses(module, theorem, prefix):
    with one_lean:
        r = subprocess.run(["lake", "env", "lean", "--run", str(HERE / "uses.lean"), module, theorem, prefix], cwd=PROJECT,
                           capture_output=True, text=True)
    if r.returncode:
        raise Stop("uses.lean failed: " + r.stderr[-500:])
    return r.stdout.split()


# --- one attempt ------------------------------------------------------------------------------------------------------

def plain(code):
    """The code without comments and with empty strings, to look for forbidden words. Read from left to right, as Lean
    does, so that a quote mark in a comment cannot hide the code after it. None if something is left open."""
    out, i, deep = [], 0, 0
    while i < len(code):
        two = code[i:i + 2]
        if deep:
            deep += (two == "/-") - (two == "-/")
            i += 2 if two in ("/-", "-/") else 1
        elif two == "/-":
            deep, i = 1, i + 2
            out.append(" ")
        elif two == "--":
            i = (code + "\n").index("\n", i)
        elif m := re.compile(r"'(?:\\[^\n]|[^\\'\n])'").match(code, i):
            out.append("' '")
            i = m.end()
        elif code[i] == '"':
            m = re.compile(r'"(?:\\.|[^"\\])*"', re.S).match(code, i)
            if not m:
                return None
            out.append('""')
            i = m.end()
        else:
            out.append(code[i])
            i += 1
    return None if deep else "".join(out)


def answer(reply, names):
    """(name or None for NONE, lean code, complaint, whether the complaint is only an unknown name)"""
    a, code = blocks(reply, "answer"), blocks(reply, "lean")
    if names is None and code:                                  # a lemma: only a proof is asked for
        a = ["none"]
    if not a or not code:
        return None, None, "Your reply must have one ```lean block." if names is None else "Your reply must have one ```answer block and one ```lean block.", False
    said = " ".join(a[-1].split()).strip('"`')
    known = {n.lower(): n for n in names or ()}
    name = None if said.lower() == "none" else known.get(said.lower())
    if name is None and said.lower() != "none":
        return None, None, f"The name {json.dumps(said)} is not in the records.", True
    bare = plain(code[-1])
    if bare is None:
        return name, None, "A comment or a string is not closed.", False
    bad = FORBIDDEN.search(bare)
    if bad:
        return name, None, f"Not allowed: {bad.group(0).strip()}", False
    return name, code[-1], None, False


def certify(c, name, code, module, imports, statement="Solves {q} {a}", spaces=None):
    """(accepted, message). Our own line states the claim, so the reply cannot change it; a last theorem outside the
    reply's namespace states it once more with full names."""
    a = "none" if name is None else f"(some {json.dumps(name, ensure_ascii=False)})"
    full = a.replace("(some ", "(_root_.Option.some ") if name else "_root_.Option.none"
    home = f"{NS}.{c['id']}"
    mine = module.rsplit(".", 1)[1].removeprefix(c["id"])
    raw = json.dumps(name or "NONE", ensure_ascii=False)
    fixed, n = re.subn(r"\btheorem\s+claim\b.*?:=", lambda _: "theorem claim : " + statement.format(q="Q", a=a, n=raw) + " :=", code, count=1, flags=re.S)
    if not n:
        return False, "There is no `theorem claim : ... := ...` in your Lean block."
    last, scope = f"{home}.{mine}.certified", ""
    if spaces:                                                  # a lemma stated with short names, away from the reply's own
        last, scope = f"{NS}.Stated.{mine}", f"open {spaces} in\n"
    text = ("".join(f"import {i}\n" for i in imports) + f"/-! An answer to challenge {c['id']}. -/\n"
                   f"namespace {home}.{mine}\n{fixed}\nend {home}.{mine}\n\n{scope}/-- the answer to {c['id']}, as the challenge states it. -/\n"
                   f"theorem {last} : " + statement.format(q=f"_root_.{home}.Q", a=full, n=raw).replace("Solves", f"_root_.{NS}.Solves")
                   + f" :=\n  _root_.{home}.{mine}.claim\n\n#print axioms {last}\n")
    ok, out = lean(module, text)
    if not ok:
        return False, out[:4000]
    got = re.search(r"depends on axioms: \[(.*?)\]", out, re.S)
    if last not in out or got and not {x.strip() for x in got.group(1).split(",")} <= AXIOMS:
        return False, "Your proof uses an axiom that is not allowed."
    save(PROJECT / (module.replace(".", "/") + ".lean"), text.split("\n#print axioms")[0])
    return True, ""


def attempt(who, unit, model, system, message, c, names, imports, module, tries, cap=CAP, **kw):
    """Up to `tries` tries at one challenge. Every reply is saved before it is checked."""
    path = RESULTS / f"{unit}.json"
    s = read(path) if path.exists() else {"id": c["id"], "model": model, "replies": [], "done": False}
    while not s["done"]:
        if s["replies"] and "verdict" not in s["replies"][-1]:                    # a reply that is saved but not checked
            r = s["replies"][-1]
            if " ".join(blocks(r["text"], "answer")[-1:]).strip().lower() == "unknown":
                r.update(verdict="gave up", free=False)
                s.update(done=True, accepted=False, stopped="gave up")
                save(path, s)
                break
            name, code, complaint, unknown = answer(r["text"], names)
            first = unknown and not any(x.get("free") for x in s["replies"])
            ok = False
            if not complaint:
                ok, complaint = certify(c, name, code, module, imports, **kw)
            r.update(verdict="accepted" if ok else complaint, free=first, answer="NONE" if name is None else name)
            if ok:
                s.update(done=True, accepted=True, answer=r["answer"])
            save(path, s)
            continue
        used = sum(not r["free"] for r in s["replies"])
        spent = sum(r["usd"] for r in s["replies"])
        most = max([r["usd"] for r in s["replies"]] + [0.3 * cap])
        if used >= tries or spent + most > cap:
            s.update(done=True, accepted=False, stopped="tries" if used >= tries else "money")
            save(path, s)
            break
        turns = [message]
        for r in s["replies"]:
            turns += [r["text"], f"{r['verdict']} This didn't use a try. Reply again with both blocks." if r["free"]
                      else f"This was not accepted:\n\n{r['verdict']}\n\nReply again with both blocks."]
        try:
            text, usage = call(who, model, system, talk(turns))
        except Refused as e:
            s.update(done=True, accepted=False, stopped=f"refused: {e}")
            save(path, s)
            break
        s["replies"].append({"text": text, "usage": usage, "usd": usd(model, usage)})
        save(path, s)
    return s


def run(jobs, label):
    """Runs the jobs, four at a time, and says only how far it is and what it has cost."""
    done, spent, stopped = 0, 0.0, []

    def one(job):
        if stopped:
            return
        try:
            return job()
        except Stop as e:
            stopped.append(str(e))
    with cf.ThreadPoolExecutor(CALLS) as pool:
        for f in cf.as_completed([pool.submit(one, j) for j in jobs]):
            s = f.result()
            if s:
                done += 1
                spent += sum(r["usd"] for r in s["replies"])
                print(f"{label}: {done} of {len(jobs)} finished, ${spent:.2f} at list price", flush=True)
    if stopped:
        sys.exit(f"Stopped: {stopped[0]}\nNothing is lost. The same command goes on from here.")

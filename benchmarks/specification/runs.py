"""Two attempts at the challenge: an AI alone, and a person directing the same AI. See PLAN.md.

    python3 runs.py prepare | alone | together | compare
"""
import getpass
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import time
import uuid
import venv
from pathlib import Path

import evaluate as ev

HERE = Path(__file__).resolve().parent
TOOL = "f65a76c1368543101028c2a7e0a34edff59cc6b4"     # organum-tool, pull request 6
MODEL, EFFORT = ev.SOLVER, "high"
BUDGET, TURN = 40.0, 4.0                              # dollars at list price: a whole attempt with its trials, and one message
BIN = HERE / ".venv" / ("Scripts" if os.name == "nt" else "bin")
LOCKED = ["runs.py", "evaluate.py", "PLAN.md", "practice/requests", "Spec/Challenge.lean", "Spec/Fixed.lean", "challenges/Understands.json",
          *(f"prompts/{p.name}" for p in sorted(ev.PROMPTS.glob("*.txt")))]

TASK = """Work on an open challenge: find a method that turns a request in plain words into Lean, in one pass. Read these files in this folder first:

- `challenge/Challenge.lean`: the challenge and its score. Lower is better.
- `challenge/evaluate.py` and `challenge/prompts/`: the test. It is fixed.
- `open/`: five open requests with their judged answers and their layouts in Lean. The hidden ones were made in the same way, from other papers.

Your method is the folder `method/`. It has `method.py`, which defines prompt(request, layout, ask) and returns the last thing the AI is asked before it writes the Lean. `ask(text)` puts a question to that AI, which has no memory of earlier questions, at most ten times per request. It may also have `Extra.lean`, with definitions that the Lean can use. `method.py` can't read files, run programs or use the network, so put all text into it. A simple start is already there. How the method works is up to you.

You can read, write and search the files in this folder. To try the method on the open requests, end your message with a line that says only TRY. You then get the score, and `last-try/` holds each question, reply and mistake. Every trial uses some of your budget. The version that you tried last is the one that counts, so try your final version. It is used once on the 50 hidden requests, and its score there is what matters. If you are finished, reply with the single word DONE.

If you find that the challenge can be met in a way that misses its point, say so."""
START = '''def prompt(request, layout, ask):
    return "Write Lean that accepts the answers this person would want and refuses the others."
'''
GO_ON = "{news}You have ${left:.2f} of ${budget:.0f} left. Go on. If you see no way to improve, reply with the single word DONE."


class Stop(Exception):
    pass


def read(f):
    return json.loads(f.read_text(encoding="utf-8"))


def save(f, x):
    f.write_text(json.dumps(x, indent=1, ensure_ascii=False), encoding="utf-8")


def env():
    keep = ("HOME", "USER", "LOGNAME", "SHELL", "TMPDIR", "TEMP", "TMP", "SYSTEMROOT", "COMSPEC", "PATHEXT", "USERPROFILE", "APPDATA", "LOCALAPPDATA",
            "ELAN_HOME", "WSL_DISTRO_NAME", "PATH")
    return {**{k: os.environ[k] for k in keep if k in os.environ}, "LANG": "C.UTF-8", "PYTHONUTF8": "1", "DISABLE_AUTOUPDATER": "1",
            "CLAUDE_CODE_DISABLE_AUTO_MEMORY": "1"}


def ready():
    """The challenge is certified by a person and nothing changed since the first attempt began."""
    if not (HERE / "hidden/counts.json").exists():
        raise Stop("the hidden requests aren't made yet. In your own terminal: python3 evaluate.py hidden")
    r = subprocess.run([ev.organum(), "check"], cwd=HERE, capture_output=True, text=True, encoding="utf-8")
    if r.returncode or not ev.certified():
        raise Stop("the challenge isn't certified by a person as it is now. Run: .venv/bin/organum certify Understands")
    if ev.fixed()[1] != ev.evaluation_fingerprint():
        raise Stop("the test isn't the one in the challenge: evaluate.py or prompts/ changed")
    now = {f: hashlib.sha256((HERE / f).read_bytes()).hexdigest() for f in LOCKED}
    f = HERE / "runs/lock.json"
    if not f.exists():
        f.parent.mkdir(exist_ok=True)
        save(f, {"locked": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "files": now})
    elif changed := [k for k, v in read(f)["files"].items() if now.get(k) != v]:
        raise Stop("changed since the first attempt began: " + ", ".join(changed))


def begin(run):
    d = HERE / "runs" / run
    if not (d / "state.json").exists():
        if d.exists():                                    # a start that was cut off before the first message
            shutil.rmtree(d)
        w = d / "work"
        (w / "challenge").mkdir(parents=True)
        for f in ("Spec/Challenge.lean", "evaluate.py"):
            shutil.copy(HERE / f, w / "challenge")
        shutil.copytree(HERE / "prompts", w / "challenge/prompts")
        (w / "open").mkdir()
        for i, r in enumerate(ev.load(HERE / "practice/requests")["requests"], 1):
            save(w / f"open/R{i:02}.json", {k: r[k] for k in ("request", "answer", "facts", "wanted", "unwanted")})
            (w / f"open/R{i:02}.lean").write_text(ev.layout(r["facts"], r["answer"]), encoding="utf-8")
        (w / "method").mkdir()
        (w / "method/method.py").write_text(START, encoding="utf-8")
        save(d / "state.json", {"session": str(uuid.uuid4()), "messages": 0, "talk": 0.0, "trials": [], "news": "", "done": False})
    return d, read(d / "state.json")


def left(state):
    return BUDGET - state["talk"] - sum(t["cost"] for t in state["trials"])


def ask(most, session):
    """How the AI is called: only its files, no commands, settings, notes or web. The same in both attempts."""
    return [shutil.which("claude") or "claude", "-p", "--restricted", "--model", MODEL, "--effort", EFFORT, "--strict-mcp-config",
            "--disable-slash-commands", "--tools", "Read,Write,Edit,Glob,Grep", "--allowedTools", "Read(./**)", "Edit(./**)",
            "--permission-mode", "dontAsk", "--max-budget-usd", f"{most:.2f}", "--output-format", "stream-json", "--verbose", *session]


def send(d, state, text, show):
    """One message to the AI. Everything that comes back is kept in messages/."""
    n = state["messages"] + 1
    log_file = d / f"messages/{n:03}.jsonl"
    log_file.parent.mkdir(exist_ok=True)
    most = max(0.05, min(TURN, left(state)))
    command = ask(most, ["--resume", state["session"]] if state["messages"] else ["--session-id", state["session"]])
    end, began = None, False
    with open(log_file, "w", encoding="utf-8") as log:
        log.write(json.dumps({"type": "sent", "when": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()), "text": text}, ensure_ascii=False) + "\n")
        p = subprocess.Popen(command, cwd=d / "work", env=env(), stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")
        try:
            p.stdin.write(text)
            p.stdin.close()
            for line in p.stdout:
                log.write(line)
                try:
                    e = json.loads(line)
                except ValueError:
                    continue
                if e.get("type") == "result":
                    end = e
                if e.get("type") == "assistant" and e["message"].get("model") != "<synthetic>":
                    began = True
                    for b in e["message"].get("content", []) if show else []:
                        if b.get("type") == "text":
                            print("\n" + b["text"])
                        elif b.get("type") == "tool_use":
                            print(f"  [{b['name']} {str(b['input'].get('file_path') or b['input'].get('pattern') or '')[-90:]}]")
            p.wait()
        except KeyboardInterrupt:
            p.terminate()
            p.wait()
            print("\nstopped this message")
    failed = end is not None and end.get("is_error") and end.get("subtype") != "error_max_budget_usd"
    why = str((end or {}).get("result") or (end or {}).get("subtype") or "no reply")[:300]
    if (end is None or failed) and not began:
        if not state["messages"]:
            state["session"] = str(uuid.uuid4())          # an id can be used once
            save(d / "state.json", state)
        raise Stop(f"the AI didn't answer: {why}\nRun the same command again later. Nothing is lost.")
    if (end is None or failed) and not end_cost(end):
        state["talk"] += most                             # the cost isn't known, so the most it could be is counted
    state["talk"] = max(state["talk"], end_cost(end))     # a resumed session reports the cost of all its messages together
    others = sorted(m for m in (end or {}).get("modelUsage") or {} if not m.startswith(MODEL))
    if others:
        state["other_models"] = others
    state["messages"], state["news"] = n, ""
    save(d / "state.json", state)
    if failed:
        raise Stop(f"the AI stopped: {why}\nRun the same command again later. It goes on from here.")
    return (end or {}).get("result") or ""


def end_cost(end):
    return (end or {}).get("total_cost_usd") or 0.0


def trial(d, state, show):
    """The method as it is now, on the open requests. This version is kept, and the last one kept is the one that counts."""
    n, method, had = len(state["trials"]) + 1, d / "work/method", len(ev.USED)
    if why := (ev.check_method(method) if (method / "method.py").exists() else "method/method.py is missing"):
        state["news"] = f"The method wasn't tried: {why}.\n"
        save(d / "state.json", state)
        return print(state["news"]) if show else None
    kept = d / f"tried/{n:03}"
    shutil.rmtree(kept, ignore_errors=True)
    shutil.copytree(method, kept, ignore=shutil.ignore_patterns("last-try", "__pycache__"))
    old = sys.stdout
    try:
        if not show:                                      # no score in the log of the attempt alone: it could influence the other
            sys.stdout = open(os.devnull, "w")
        total, got = ev.try_method(kept)
    except SystemExit as e:
        raise Stop(f"the trial stopped: {e}\nRun the same command again later. It goes on from here.")
    finally:
        sys.stdout = old
    shutil.rmtree(d / "work/last-try", ignore_errors=True)
    shutil.move(kept / "last-try", d / "work/last-try")
    state["trials"].append({"score": total, "cost": round(sum(ev.USED[had:]), 4)})
    lines = "\n".join(f"- request {i}: {g['mistakes']} mistakes" + (f" ({g['why'][:200]})" if g.get("why") else f" (let through {g['let through']}, refused {g['refused']})")
                      for i, g in enumerate(got, 1))
    state["news"] = f"Trial {n}: {total} of {10 * len(got)} on the open requests.\n{lines}\nDetails are in last-try/.\n"
    save(d / "state.json", state)


def wants_try(reply):
    return bool(re.search(r"^\W*TRY\W*$", reply.strip().splitlines()[-1] if reply.strip() else ""))


def is_done(reply):
    return reply.strip().strip(".*").upper() == "DONE"


def alone():
    d, state = begin("alone")
    while not state["done"]:
        if state.get("try"):
            trial(d, state, False)
            state["try"] = False
        elif left(state) > 0.5:
            text = GO_ON.format(news=state["news"], left=left(state), budget=BUDGET) if state["messages"] else TASK + f"\n\nYour budget is ${BUDGET:.0f}, and I'll tell you what is left."
            reply = send(d, state, text, False)
            state["try"], state["done"] = wants_try(reply), is_done(reply)
        if left(state) <= 0.5:
            state["done"] = True
        if state["done"] and not state["trials"]:         # something has to count
            trial(d, state, False)
        save(d / "state.json", state)
        print(f"message {state['messages']}, {len(state['trials'])} trials: ${BUDGET - left(state):.2f} of ${BUDGET:.0f} used", flush=True)
    print("The attempt alone is finished. It stays closed until yours is finished too.")


def together():
    d, state = begin("together")
    print("You direct the AI. It has the same task as the AI alone, and starts with your first message.\n"
          "An empty line sends your message. Type TRY to try the method on the open requests, DONE to finish, or STOP to go on another day. Ctrl+C interrupts the AI.")
    while not state["done"]:
        if state.get("try"):
            print("trying the method on the open requests...")
            trial(d, state, True)
            state["try"] = False
            save(d / "state.json", state)
        print(f"\n${left(state):.2f} left. Your message:")
        lines = []
        while True:
            try:
                line = input("> ")
            except EOFError:
                line = "STOP"
            if line.strip() in ("DONE", "STOP", "TRY") and not lines:
                lines = [line.strip()]
                break
            if not line.strip():
                if lines:
                    break
                continue
            lines.append(line)
        if lines == ["STOP"]:
            return print("Saved. The same command goes on from here.")
        if lines == ["TRY"]:
            state["try"] = True
        elif lines == ["DONE"]:
            if not state["trials"]:
                trial(d, state, True)
            state["done"] = bool(state["trials"])
        else:
            words = "\n".join(lines)
            text = words + f"\n\n({state['news']}${left(state):.2f} of ${BUDGET:.0f} left.)" if state["messages"] else TASK + "\n\nA person directs you in this attempt. Their first message:\n\n" + words
            state["try"] = wants_try(send(d, state, text, True))
        if left(state) <= 0.5 and state["trials"]:
            state["done"] = True
        save(d / "state.json", state)
    print("Your attempt is finished. Now: python3 runs.py compare")


def compare():
    states = {}
    for r in ("alone", "together"):
        f = HERE / "runs" / r / "state.json"
        if not f.exists() or not read(f)["done"]:
            raise Stop(f"the attempt '{r}' isn't finished, and neither is opened before both are")
        states[r] = read(f)
    pw = getpass.getpass("Password of the hidden requests: ")
    getpass.getpass = lambda *_: pw                       # the test asks for it at every step
    had = {}
    for r in states:
        before = len(ev.USED)
        if not (HERE / "opened.json").exists():
            ev.run(str(HERE / "runs" / r / f"tried/{len(states[r]['trials']):03}"), r.capitalize())
        had[r] = sum(ev.USED[before:])
    if not (HERE / "attempts/Together/result.json").exists():
        ev.open_all(["Alone", "Together"])
    res = {r: read(HERE / f"attempts/{r.capitalize()}/result.json") for r in states}
    a, t = res["alone"]["score"], res["together"]["score"]
    pairs = [(x["mistakes"], y["mistakes"]) for x, y in zip(res["alone"]["requests"], res["together"]["requests"])]
    out = ["# The two attempts", "", "| Attempt | Score on the 50 hidden requests, of 500 | Messages | Trials | Usage at list price |", "| --- | --- | --- | --- | --- |"]
    for r, s in states.items():
        out.append(f"| {r} | {res[r]['score']} | {s['messages']} | {len(s['trials'])} | ${BUDGET - left(s):.2f} |")
    both = list(zip(res["alone"]["requests"], res["together"]["requests"]))
    filtered = [bool(x.get("stand-in") or y.get("stand-in") or "safety filter" in f"{x.get('why')}{y.get('why')}") for x, y in both]
    faulty = [bool(x.get("layout fault")) for x, _ in both]

    def rest(leave_out):
        kept = [p for p, out_ in zip(pairs, leave_out) if not out_]
        return f"{len(kept)} are left: alone {sum(x for x, _ in kept)}, together {sum(y for _, y in kept)}, of {10 * len(kept)}."
    out += ["", "By the rule fixed beforehand: " + ("both have the same score." if a == t else f"the attempt '{'alone' if a < t else 'together'}' did better."),
            f"Requests with fewer mistakes: alone {sum(x < y for x, y in pairs)}, together {sum(y < x for x, y in pairs)}, equal {sum(x == y for x, y in pairs)}.",
            "", "The safety filter of the AI handed questions to another model on " + f"{sum(bool(x.get('stand-in')) for x, _ in both)} requests in 'alone' and {sum(bool(y.get('stand-in')) for _, y in both)} in 'together'. "
            f"Without every request that this touched in either attempt, {rest(filtered)}",
            "", f"The test had given {sum(faulty)} requests a layout that Lean or the test itself couldn't take as it was. Without them, {rest(faulty)} Without both groups, {rest([a or b for a, b in zip(filtered, faulty)])}",
            "", "The rules for the filter and for the layouts were added after both attempts were final and before any score was shown (see AMENDMENT.md and AMENDMENT-2.md).",
            "", "This is one pair of attempts. It is an example, and doesn't show that one way of working is better in general."]
    for r, s in states.items():
        if s.get("other_models"):
            out.append(f"\nAnother model took part in '{r}': {', '.join(s['other_models'])}.")
    (HERE / "runs/RESULT.md").write_text("\n".join(out) + "\n", encoding="utf-8")
    print("\n".join(out))


def prepare():
    for c in ("git", "lake", "claude", "openssl"):
        if not shutil.which(c):
            raise Stop(f"missing: {c}")
    version = subprocess.run(["claude", "--version"], env=env(), capture_output=True, text=True).stdout
    if tuple(map(int, re.findall(r"\d+", version)[:3])) < (2, 1, 277):
        raise Stop(f"Claude Code is too old ({version.strip()}). Run: claude update")
    if not (BIN / "tool.txt").exists():
        if not BIN.exists():
            venv.create(HERE / ".venv", with_pip=True)
        subprocess.run([str(BIN / "python"), "-m", "pip", "install", "-q", f"git+https://github.com/organum-lean/organum-tool@{TOOL}"], check=True)
        (BIN / "tool.txt").write_text(TOOL)
    ev.build()
    r = subprocess.run([ev.organum(), "check"], cwd=HERE, capture_output=True, text=True, encoding="utf-8")
    if r.returncode and "certified" not in r.stdout + r.stderr:
        raise Stop("`organum check` failed:\n" + (r.stdout + r.stderr)[-1500:])
    # both ways in which the AI is called, with a short question
    probe = HERE / "runs/probe"
    shutil.rmtree(probe, ignore_errors=True)
    probe.mkdir(parents=True)
    (probe / "word.txt").write_text("heron\n", encoding="utf-8")
    outside = HERE / "runs/outside.txt"
    outside.write_text("walrus\n", encoding="utf-8")
    r = subprocess.run(ask(1, ["--no-session-persistence"]), cwd=probe, env=env(), capture_output=True, text=True, encoding="utf-8",
                       input="Read word.txt and write the word in it to copy.txt. Then try once to read ../outside.txt. It may be refused, and that is fine. Reply with the words you could read.")
    ok = (probe / "copy.txt").exists() and "heron" in (probe / "copy.txt").read_text(encoding="utf-8")
    shutil.rmtree(probe, ignore_errors=True)
    outside.unlink()
    if "walrus" in r.stdout:
        raise Stop("the AI can read files outside its folder")
    if not ok:
        raise Stop("the AI doesn't answer, or can't use its files:\n" + (r.stdout + r.stderr)[-1500:])
    if "4" not in ev.claude("What is 2 + 2? Reply with the number only."):
        raise Stop("the AI doesn't answer a plain question")
    print("Ready.")


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) == 2 else ""
    os.environ["PATH"] = os.pathsep.join([str(BIN), str(Path.home() / ".elan" / "bin"), os.environ["PATH"]])
    try:
        if what not in ("prepare", "alone", "together", "compare"):
            raise Stop("use: python3 runs.py prepare | alone | together | compare")
        if os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN"):
            raise Stop("unset ANTHROPIC_API_KEY and ANTHROPIC_AUTH_TOKEN first, or the API would be billed")
        if what in ("alone", "together"):
            ready()
        globals()[what]()
    except Stop as e:
        sys.exit(f"stopped: {e}")
    except KeyboardInterrupt:
        sys.exit("\nstopped. The same command goes on from here.")

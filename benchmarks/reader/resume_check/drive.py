"""The crash test's driver: read.py with stand-in models and real Lean; dies (os._exit) at event KILL_AT."""
import json, os, re, sys
sys.path.insert(0, os.environ["READER"])
import read, llm, judge   # noqa

KILL_AT = int(os.environ.get("KILL_AT", "0"))
LOG = open(os.environ["EVLOG"], "a")
n = [0]


def event(what):
    n[0] += 1
    LOG.write(json.dumps({"n": n[0], "what": what}) + "\n"); LOG.flush()
    if n[0] == KILL_AT:
        os._exit(137)


real_put = read.put
def put(path, text):
    event(f"put-before {path.parent.name}/{path.name}")
    real_put(path, text)
    event(f"put-after {path.parent.name}/{path.name}")
read.put = put

real_run = read.run
def run(cmd, cwd, timeout=1800):
    event(f"run-before {' '.join(cmd[:3])}")
    out = real_run(cmd, cwd, timeout)
    event(f"run-after {' '.join(cmd[:3])}")
    return out
read.run = run

TEXT = {"A": "We measured a melting point of 450 K. It is higher than 400 K.",
        "B": "We measured a melting point of 450 K. It is higher than 400 K. Batch B.",
        "C": "We measured a melting point of 450 K. It is higher than 400 K. Batch C."}


class Fake:
    def __init__(self, route, effort="high", max_tokens=64000, mismatch_log=None):
        import threading
        self.route, self.effort, self.max_tokens = route, effort, max_tokens
        self.stop, self.lock, self.stop_reason = threading.Event(), threading.Lock(), None
        self.version, self.exe = f"fake {route}", None

    def call(self, model, system, turns):
        u = turns[0]["content"]
        key = (re.search(r"Write `Organum/(\w+)\.lean`", u) or re.search(r"Batch (\w)", u) or [None, "?"])[1]
        if system.startswith("You check a formalisation"):
            bad = self.route == "openrouter" and "Batch B" in u
            text = "```json\n" + json.dumps({"records": [{"name": "x", "faithful": True, "why": "ok"}], "outside_records": [],
                     "theorem": {"faithful": not bad, "why": "ok"}, "not_stated_marks": []}) + "\n```"
        elif "## The library's index" in u:
            text = '```json\n{"names": []}\n```'
        else:
            intake = re.search(r"```lean\n(.*?)```", u, re.S)[1]
            tries = sum(t["role"] == "assistant" for t in turns)
            if key.endswith("B") and tries == 0:
                intake = "-- (left out)"
            lean = (f"import Organum.Core\n\nnamespace Organum\n\n{intake}\n"
                    f"/-- melting point of the sample, in kelvin. -/\ndef R0000000000000001 : Record Nat := "
                    f"{{ value := 450, intake := {key}_intake }}\n\n"
                    f"/-- Claim 1: The melting point was 450 K. -/\ntheorem {key}_claim_1 : R0000000000000001.value = 450 := rfl\n\n"
                    f"/-- Claim 2: It is higher than 400 K. -/\ntheorem {key}_claim_2 : 400 < R0000000000000001.value := by decide\n\n"
                    "end Organum\n")
            meta = {"records": [{"name": "R0000000000000001", "quote": "a melting point of 450 K"}],
                    "claims": [{"claim": "The melting point was 450 K.", "theorem": f"{key}_claim_1", "status": "proved"},
                               {"claim": "It is higher than 400 K.", "theorem": f"{key}_claim_2", "status": "proved"}]}
            text = f"```lean\n{lean}```\n\n```json\n{json.dumps(meta)}\n```"
        usage = {"input_tokens": 1000, "output_tokens": 100, "served_model": model}
        if self.route == "openrouter":
            usage["cost"] = 0.01
        event(f"call {model} {key}")
        return text, usage


llm.LLM = Fake
read.ORGANUM = "file://" + os.path.expanduser(os.environ["ORGANUM_REPO"])
sys.argv = ["read.py"] + sys.argv[1:]
read.main()

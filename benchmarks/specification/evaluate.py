#!/usr/bin/env python3
"""The test of the challenge `Understands`. It is part of the challenge, and is fixed before anyone looks for a solution.

  python3 evaluate.py practice         make 5 open requests, for trying methods out (about $4 at OpenRouter, a guess)
  python3 evaluate.py hidden           make the 50 hidden requests and lock them with your password (about $45, a guess)
  python3 evaluate.py try METHOD       score a method on the open requests, as often as you like
  python3 evaluate.py run METHOD NAME  use a finished method once on the hidden requests; no score is shown
  python3 evaluate.py open NAME ...    score these attempts together, once, and open the hidden requests

METHOD is a folder with method.py, which defines prompt(request, layout, ask), and perhaps Extra.lean. See README.md.
"""
import ast
import concurrent.futures as cf
import getpass
import hashlib
import json
import os
import random
import re
import secrets
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
PROMPTS = HERE / "prompts"

# ---- what is fixed ----
JUDGES = ["openai/gpt-6.3-astra", "google/gemini-helium"]  # they also write the requests (in turn) and the answers (both)
CHEAP_FIRST = JUDGES[::-1]                                  # the order in which they judge
EFFORT = "medium"
SOLVER = "claude-opus-5-6"                                 # the only AI that a method can use
SOLVER_EFFORT = "high"
# Amendment of December 26, 2026, made when both attempts were final and before any score was seen: the solver's AI has a safety
# filter that can hand a question to one of these models. Its reply then counts, for every attempt. If the filter lets no model
# answer, the request counts as "no Lean" for every attempt.
STAND_INS = {"claude-opus-5", "claude-opus-5-5", "claude-opus-4-8"}
ASKS = 10                                                  # questions a method may ask it before the Lean is written
SETS = {"practice": {"n": 5, "seed": 1227, "cap": 8.0}, "hidden": {"n": 50, "seed": 2612, "cap": 70.0}}
EACH = 10                                                  # wanted and unwanted answers per request
FILTER = "type:article,language:en,has_abstract:true,is_retracted:false,from_publication_date:2026-11-01,to_publication_date:2026-12-20"
MIN_WORDS = 120                                            # shorter abstracts are passed over
BATCH = 8                                                  # answers a judge sees at a time
LEAN_SECONDS = 180
# Lean that could get around the check, or run code
BANNED = re.compile(r"\b(import|axiom|sorry|admit|native_decide|unsafe|partial|noncomputable|macro|macro_rules|syntax|elab|elab_rules|"
                    r"notation|infix|infixl|infixr|prefix|postfix|run_cmd|run_elab|run_meta|initialize|builtin_initialize|extern|implemented_by|csimp|"
                    r"opaque|constant|set_option|IO|unsafeCast|ofReduceBool|namespace|section|end\s+Organum)\b|#\w|@\[|\battribute\b")
RESERVED = set("""at from end by do if then else let in have show fun match with where def theorem lemma example structure class instance inductive
    abbrev open variable universe axiom import section namespace mutual private protected deriving extends for return break continue
    try catch finally unless true false not and or Type Prop Sort calc using this mk sorry partial unsafe macro syntax prefix infix notation
    nomatch nofun suffices obtain rec casesOn recOn noConfusion set_option attribute""".split())
# Second amendment, December 27, 2026: RESERVED misses some of Lean's words, so a layout can have a name that Lean can't read. In the
# files that are scored, every name of a layout is therefore written as «name», which is the same name to Lean.
QUOTED = "«{}»".format


def sha(data):
    return hashlib.sha256(data if isinstance(data, bytes) else data.encode()).hexdigest()


def canonical(x):
    return json.dumps(x, sort_keys=True, ensure_ascii=False, separators=(",", ":"))


def evaluation_fingerprint():
    """One fingerprint for this script and its four instructions (line endings don't matter)."""
    files = [Path(__file__).resolve(), *sorted(PROMPTS.glob("*.txt"))]
    return sha("".join(f"{f.name} {sha(f.read_bytes().replace(bytes([13]), b''))}\n" for f in files))


def fetch(req):
    """JSON from the network. A busy or broken connection is tried again, up to four times."""
    for wait in (5, 20, 60, None):
        try:
            return json.load(urllib.request.urlopen(req, timeout=900))
        except urllib.error.HTTPError as e:
            if wait is None or e.code not in (408, 409, 429, 500, 502, 503, 504, 529):
                raise SystemExit(f"stopped: {req.full_url.split('?')[0]} answered {e.code}. Finished requests are saved.")
        except (OSError, ValueError) as e:
            if wait is None:
                raise SystemExit(f"stopped: no connection ({type(e).__name__}). Finished requests are saved.")
        time.sleep(wait)


# ---- the two outside models ----
class Outside:
    def __init__(self, cap, bill):
        self.key = os.environ.get("OPENROUTER_API_KEY") or sys.exit("set OPENROUTER_API_KEY first")
        self.cap, self.bill, self.lock = cap, bill, threading.Lock()
        self.spent = float(bill.read_text()) if bill.exists() else 0.0      # over all starts

    def ask(self, model, system, text):
        """One question, answered in JSON. A reply that isn't JSON is asked for once more."""
        for last in (False, True):
            if self.spent > self.cap:
                raise SystemExit(f"stopped: ${self.spent:.2f} spent, the limit is ${self.cap:.0f}. Finished requests are saved.")
            body = {"model": model, "messages": [{"role": "system", "content": system}, {"role": "user", "content": text}],
                    "reasoning": {"effort": EFFORT}, "usage": {"include": True}, "max_tokens": 32000,
                    "provider": {"allow_fallbacks": False}}
            req = urllib.request.Request("https://openrouter.ai/api/v1/chat/completions", data=json.dumps(body).encode(),
                                         headers={"Authorization": f"Bearer {self.key}", "Content-Type": "application/json"})
            j = fetch(req)
            if "error" in j:
                raise RuntimeError(f"OpenRouter: {j['error']}")
            with self.lock:
                self.spent += (j.get("usage") or {}).get("cost") or 0.0
                self.bill.write_text(f"{self.spent:.4f}")
            if not str(j.get("model", "")).startswith(model):
                raise SystemExit(f"stopped: asked for {model}, but {j.get('model')} answered")
            try:
                return read_json(j["choices"][0]["message"]["content"] or "")
            except ValueError:
                if last:
                    return {"not JSON": str(j["choices"][0]["message"]["content"])[:2000], "ended": j["choices"][0].get("finish_reason")}


def read_json(text):
    a, b = text.find("{"), text.rfind("}")
    x = json.loads(text[a:b + 1]) if a >= 0 else None
    if not isinstance(x, dict):
        raise ValueError("no JSON object")
    return x


# ---- papers ----
def papers(seed):
    """Abstracts in a random order that the seed fixes. OpenAlex changes daily, so the saved set, not the seed, is what counts."""
    q = {"filter": FILTER, "sample": 400, "seed": seed, "per_page": 200, "select": "id,title,abstract_inverted_index"}
    if os.environ.get("OPENALEX_API_KEY"):
        q["api_key"] = os.environ["OPENALEX_API_KEY"]
    for page in (1, 2):
        url = "https://api.openalex.org/works?" + urllib.parse.urlencode({**q, "page": page})
        for w in fetch(urllib.request.Request(url))["results"]:
            words = sorted((p, t) for t, ps in (w.get("abstract_inverted_index") or {}).items() for p in ps)
            if len(words) >= MIN_WORDS:
                yield {"id": w["id"].rsplit("/", 1)[-1], "title": w.get("title"), "abstract": " ".join(t for _, t in words)}


# ---- the layout of an answer ----
def cap(s):
    return s[0].upper() + s[1:]


def option_name(phrase):
    parts = re.findall(r"[A-Za-z0-9]+", phrase)
    name = (parts[0].lower() + "".join(cap(p.lower()) for p in parts[1:])) if parts else ""
    if name[:1].isdigit():
        name = "n" + name
    return name + "_" if name in RESERVED else name


def check_facts(facts, inner=False):
    """The layout is usable, or ValueError."""
    if not isinstance(facts, list) or not (2 <= len(facts) <= 5 if inner else 8 <= len(facts) <= 18):
        raise ValueError("number of facts")
    seen = set()
    for f in facts:
        if not re.fullmatch(r"[a-z][A-Za-z0-9]{1,40}", f["name"]) or f["name"] in RESERVED or f["name"] in seen:
            raise ValueError("fact name " + str(f["name"]))
        seen.add(f["name"])
        if not isinstance(f["says"], str) or not f["says"].strip():
            raise ValueError("fact without words")
        if f["kind"] == "choice":
            names = [option_name(o) for o in f["options"]]
            if not 2 <= len(names) <= 8 or len(set(names)) < len(names) or not all(names):
                raise ValueError("options")
        elif f["kind"] == "list" and not inner:
            check_facts(f["facts"], True)
        elif f["kind"] not in ("yes/no", "number"):
            raise ValueError("kind")
    if sum(f["kind"] == "list" for f in facts) > 1:
        raise ValueError("more than one list")


def check_answer(facts, a):
    """The answer fits the layout, or ValueError."""
    if not isinstance(a, dict) or set(a) != {f["name"] for f in facts}:
        raise ValueError("facts")
    for f in facts:
        v, k = a[f["name"]], f["kind"]
        if v is None:
            ok = bool(f.get("can_be_missing"))
        elif k == "yes/no":
            ok = isinstance(v, bool)
        elif k == "number":
            ok = isinstance(v, (int, float)) and not isinstance(v, bool) and abs(v) < 1e12
        elif k == "choice":
            ok = v in f["options"]
        else:
            ok = isinstance(v, list) and len(v) <= 8
            for x in v if ok else []:
                check_answer(f["facts"], x)
        if not ok:
            raise ValueError(f["name"])


def tidy(facts, a):
    """Slips in the form of an answer, put right without changing what it says. What it lacks is named in the error."""
    if not isinstance(a, dict):
        raise ValueError("an answer isn't an object")
    out = {}
    for f in facts:
        n, k, v = f["name"], f["kind"], a.get(f["name"])
        if isinstance(v, str) and k != "choice":
            t = v.strip().lower()
            v = {"yes": True, "true": True, "no": False, "false": False}.get(t, v) if k == "yes/no" else v
            if k == "number" and re.fullmatch(r"-?\d+(\.\d+)?", t):
                v = float(t) if "." in t else int(t)
        if k == "choice" and isinstance(v, str):
            v = next((o for o in f["options"] if o.strip().lower() == v.strip().lower()), v)
        if v in ("", "null", "not stated") and f.get("can_be_missing"):
            v = None
        if v is None and not f.get("can_be_missing"):
            raise ValueError(f"{n} is missing")
        if k == "list" and isinstance(v, list):
            v = [tidy(f["facts"], x) for x in v]
        out[n] = v
    try:
        check_answer(facts, out)
    except ValueError as e:
        raise ValueError(f"{e} doesn't fit its kind")
    return out


def words(facts, a, indent=""):
    """An answer in plain words. The judges see this, made from the same facts that Lean gets."""
    out = []
    for f in facts:
        v = a[f["name"]]
        if v is None:
            t = "not stated"
        elif f["kind"] == "yes/no":
            t = "yes" if v else "no"
        elif f["kind"] == "list":
            t = "".join(f"\n{indent}  {i}.\n" + words(f["facts"], x, indent + "    ") for i, x in enumerate(v, 1)) or "none"
        else:
            t = str(v)
        out.append(f"{indent}- {f['says']}: {t}")
    return "\n".join(out)


def doc(s):
    return "/-- " + re.sub(r"\s+", " ", s).replace("-/", "- /").replace("/-", "/ -").strip() + " -/"


def kind_name(f, inside=""):
    return inside + cap(f["name"])


def layout(facts, says, name="Answer", inside="", q=str):
    """The layout in Lean. `q` says how names are written: as they are for a method, QUOTED in the files that are scored."""
    before, fields = "", ""
    for f in facts:
        t = {"yes/no": "Bool", "number": "Rat"}.get(f["kind"]) or q(kind_name(f, inside))
        if f["kind"] == "choice":
            before += f"{doc(f['says'])}\ninductive {t} where\n" + "".join(f"  {doc(o)}\n  | {q(option_name(o))}\n" for o in f["options"])
            before += "  deriving DecidableEq, Repr\n\n"
        if f["kind"] == "list":
            t = kind_name(f, inside)
            before += layout(f["facts"], "one of: " + f["says"], t + "Item", t, q) + "\n"
            t = f"List {q(t + 'Item')}"
        fields += f"  {doc(f['says'])}\n  {q(f['name'])} : " + (f"Option ({t})" if f.get("can_be_missing") else t) + "\n"
    return f"{before}{doc(says)}\nstructure {q(name) if inside else name} where\n{fields}  deriving DecidableEq, Repr\n"


def value(facts, a, name="Answer", inside="", q=QUOTED):
    """An answer in Lean, for the files that are scored."""
    out = []
    for f in facts:
        v, k = a[f["name"]], f["kind"]
        if v is None:
            t = "none"
        else:
            if k == "yes/no":
                t = "true" if v else "false"
            elif k == "number":
                x = Fraction(str(v))
                t = f"({x.numerator} / {x.denominator} : Rat)" if x.denominator > 1 else f"({x.numerator} : Rat)"
            elif k == "choice":
                t = f"{q(kind_name(f, inside))}.{q(option_name(v))}"
            else:
                n = kind_name(f, inside)
                t = "[" + ", ".join(value(f["facts"], x, n + "Item", n, q) for x in v) + "]"
            if f.get("can_be_missing"):
                t = f"some ({t})"
        out.append(f"{q(f['name'])} := {t}")
    return "({ " + ", ".join(out) + f" }} : {q(name) if inside else name})"


# ---- making a set ----
def make_one(out, i, paper, seed):
    """One request with its judged answers, or the reason why this paper gives none."""
    rng = random.Random(f"{seed} {i}")
    r = out.ask(JUDGES[i % 2], (PROMPTS / "request.txt").read_text("utf-8"), paper["abstract"])
    if not r.get("usable"):
        return {"paper": paper["id"], "dropped": "no request"}
    try:
        facts = r["facts"]
        check_facts(facts)
        layout(facts, r["answer"])
        if not 5 <= len(r["request"].split()) <= 60:
            raise ValueError("length")
    except (KeyError, TypeError, ValueError, AttributeError):
        return {"paper": paper["id"], "dropped": "unusable layout"}
    shown = {"request": r["request"], "answer": r["answer"], "facts": facts}
    cands, seen, refused = [], set(), []
    for m in JUDGES:
        ask = json.dumps(shown, ensure_ascii=False, indent=1)
        for last in (False, True):              # answers in the wrong form are asked for once more, with what was wrong
            got = out.ask(m, (PROMPTS / "answers.txt").read_text("utf-8"), ask)
            fine, wrong = [], [] if "wanted" in got else ["the reply had no list of answers"]
            for meant in ("wanted", "unwanted"):
                for x in got.get(meant) or []:
                    try:
                        fine.append((meant, tidy(facts, x)))
                    except (ValueError, TypeError, AttributeError) as e:
                        wrong.append(str(e))
            if wrong:
                refused.append({"by": m, "wrong": wrong, "reply": got if "not JSON" in got else str(got)[:3000]})
            if len(fine) >= 16 or last:
                break
            ask += "\n\nYour earlier reply couldn't be used: " + "; ".join(sorted(set(wrong))[:12] or ["too few answers"]) + ". Write all 20 answers again."
        for meant, x in fine:
            if canonical(x) not in seen:
                seen.add(canonical(x))
                cands.append({"answer": x, "by": m, "meant": meant, "verdicts": {}})
    whole = {"paper": paper["id"], **shown, "cands": cands, "refused": refused}
    if len(cands) < 2 * EACH:
        return {**whole, "dropped": "too few answers"}

    def judge(m, part):
        text = f"Request: {r['request']}\n\nWhat an answer is: {r['answer']}\n\n" + "\n\n".join(
            f"Answer {n}\n{words(facts, c['answer'])}" for n, c in enumerate(part, 1))
        v = out.ask(m, (PROMPTS / "judge.txt").read_text("utf-8"), text)
        for n, c in enumerate(part, 1):
            c["verdicts"][m] = v.get(str(n), "unclear")

    def both(w):
        return [c["answer"] for c in order if [c["verdicts"].get(m) for m in JUDGES] == [w, w]]
    # The cheaper judge goes first. The other sees only answers that can still count, in a random order, until there are enough:
    # the first ten agreed answers in a random order are a random ten.
    first, second = CHEAP_FIRST
    order = rng.sample(cands, len(cands))
    for k in range(0, len(order), BATCH):
        judge(first, order[k:k + BATCH])
    order = rng.sample(cands, len(cands))
    left = [c for c in order if c["verdicts"][first] in ("yes", "no")]
    while True:
        open_ = {w: sum(c["verdicts"][first] == w for c in left) for w in ("yes", "no")}
        have = {w: len(both(w)) for w in ("yes", "no")}
        if min(have.values()) >= EACH:
            return {**whole, "wanted": both("yes")[:EACH], "unwanted": both("no")[:EACH]}
        if any(have[w] + open_[w] < EACH for w in have):
            return {**whole, "dropped": "too few agreed answers"}
        need = [c for c in left if have[c["verdicts"][first]] < EACH][:BATCH]
        judge(second, need)
        left = [c for c in left if c not in need]


def make(name):
    n, seed, money = (SETS[name][k] for k in ("n", "seed", "cap"))
    folder = HERE / name
    if (folder / "counts.json").exists():
        sys.exit(f"the {name} requests are already made")
    folder.mkdir(exist_ok=True)
    pw = new_password(folder) if name == "hidden" else None
    drawn = folder / "drawn"
    if not drawn.exists():
        known = {r["paper"] for r in load(HERE / "practice" / "requests")["requests"]} if name == "hidden" else set()
        save(drawn, [p for p in papers(seed) if p["id"] not in known], pw)
    out, drawn, done, stopped = Outside(money, folder / "spent.txt"), load(drawn, pw), {}, None

    def work(k):
        f = folder / "parts" / f"{k:03}"
        if not f.exists():
            save(f, make_one(out, k, drawn[k], seed), pw)
        return load(f, pw)

    def ready():
        """The first n requests that worked, in the drawn order, and how many papers that took. A paper still at work blocks the rest."""
        kept = []
        for k in range(len(drawn)):
            if k not in done:
                return kept, k
            kept += [done[k]] if "wanted" in done[k] else []
            if len(kept) == n:
                return kept, k + 1
        return kept, len(drawn)
    done.update({int(f.name): load(f, pw) for f in sorted((folder / "parts").glob("[0-9]*")) if f.name.isdigit()})
    with cf.ThreadPoolExecutor(5) as ex:
        waiting, todo = {}, iter([k for k in range(len(drawn)) if k not in done])
        while len(ready()[0]) < n:
            while not stopped and len(waiting) < 5 and (k := next(todo, None)) is not None:
                waiting[ex.submit(work, k)] = k
            if not waiting:
                break
            for f in cf.wait(waiting, return_when=cf.FIRST_COMPLETED).done:
                k = waiting.pop(f)
                try:
                    done[k] = f.result()
                except SystemExit as e:             # the limit or the network: let the others finish, then stop
                    stopped = stopped or str(e)
            print(f"{len(ready()[0])} of {n} requests ready, {len(done)} papers used, ${out.spent:.2f} spent", flush=True)
    kept, used = ready()
    if len(kept) < n:
        sys.exit(stopped or "the drawn papers are used up")
    done = [done[k] for k in range(used)]
    reasons = [d["dropped"] for d in done if "dropped" in d]
    cands = [c for d in done for c in d.get("cands", [])]
    pairs = [(c["meant"], list(c["verdicts"].values())) for c in cands if len(c["verdicts"]) == 2]
    counts = {"papers used": used, "dropped": {r: reasons.count(r) for r in sorted(set(reasons))}, "replies in the wrong form": sum(len(d.get("refused", [])) for d in done),
              "answers seen by both judges": len(pairs),
              "judges agree on yes or no": sum(v in (["yes", "yes"], ["no", "no"]) for _, v in pairs),
              "judges say the opposite": sum(sorted(v) == ["no", "yes"] for _, v in pairs),
              "both judges say the opposite of what the writer meant": sum(v == (["no", "no"] if m == "wanted" else ["yes", "yes"]) for m, v in pairs)}
    full = {"salt": secrets.token_hex(16), "requests": [{k: v for k, v in d.items() if k not in ("cands", "refused")} for d in kept]}
    save(folder / "requests", full, pw)
    if name == "hidden":
        write_fixed(sha(canonical(full)))
    (folder / "counts.json").write_text(json.dumps(counts, indent=1), "utf-8")
    print(json.dumps(counts, indent=1))
    if name == "hidden":
        print("The hidden requests are locked, and their fingerprint is in Spec/Fixed.lean. Read Spec/Challenge.lean, then certify it.")


def write_fixed(hidden):
    (HERE / "Spec" / "Fixed.lean").write_text(f'''/-! Written by evaluate.py. A fingerprint changes when anything in its files changes. -/

namespace Organum.Spec

/-- fingerprint of the 50 hidden requests with their answers. -/
def hiddenRequests : String := "{hidden}"
/-- fingerprint of the test: evaluate.py and its instructions to the AIs. -/
def theTest : String := "{evaluation_fingerprint()}"

end Organum.Spec
''', "utf-8")


# ---- the password ----
def openssl(args, data, pw):
    exe = shutil.which("openssl") or next((p for p in (r"C:\Program Files\Git\usr\bin\openssl.exe",) if os.path.exists(p)), None)
    if not exe:
        sys.exit("openssl is missing")
    r = subprocess.run([exe, "enc", "-aes-256-cbc", "-pbkdf2", "-iter", "300000", *args, "-pass", "env:SET_PASSWORD"], input=data,
                       capture_output=True, env={**os.environ, "SET_PASSWORD": pw})
    if r.returncode:
        raise ValueError("wrong password")
    return r.stdout


def save(path, x, pw=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    data = canonical(x).encode()
    data = openssl(["-salt"], data, pw) if pw else data
    tmp = path.with_name(path.name + ".new")
    tmp.write_bytes(data)
    tmp.replace(path)


def load(path, pw=None):
    data = path.read_bytes()
    try:
        return json.loads(openssl(["-d"], data, pw) if pw else data)
    except ValueError:
        sys.exit("wrong password")


def new_password(folder):
    check = folder / "password-check"
    if check.exists():
        return password(folder)
    pw = getpass.getpass("Choose a password for the hidden requests, and don't give it to an AI: ")
    if len(pw) < 8 or getpass.getpass("Again: ") != pw:
        sys.exit("the passwords differ, or the password has fewer than 8 characters")
    save(check, {"ok": True}, pw)
    return pw


def password(folder):
    pw = getpass.getpass("Password of the hidden requests: ")
    load(folder / "password-check", pw)
    return pw


def fixed():
    text = (HERE / "Spec" / "Fixed.lean").read_text("utf-8")
    return re.findall(r': String := "([0-9a-f]*)"', text)


def hidden_set(pw):
    """The hidden requests, if nothing changed since the challenge was certified."""
    hidden, test = fixed()
    full = load(HERE / "hidden" / "requests", pw)
    if sha(canonical(full)) != hidden:
        sys.exit("the hidden requests aren't the ones in the challenge")
    if evaluation_fingerprint() != test:
        sys.exit("the test isn't the one in the challenge: evaluate.py or prompts/ changed")
    r = subprocess.run([organum(), "check"], cwd=HERE, capture_output=True, text=True)
    if r.returncode or not certified():
        sys.exit("the challenge isn't certified as it is now. Run `organum list` to see why.")
    return full["requests"]


def organum():
    local = [HERE / ".venv" / "bin" / "organum", HERE / ".venv" / "Scripts" / "organum.exe"]
    return next((str(p) for p in local if p.exists()), None) or shutil.which("organum") or sys.exit("organum is missing")


def certified():
    """A person certified the challenge. `organum check` has already refused one that changed since."""
    f = HERE / "challenges" / "Understands.json"
    return f.exists() and not json.loads(f.read_text("utf-8"))["ai"]


# ---- using a method ----
USED = []           # dollars at list price of every question to the solver's AI since the start
ALLOWED = {"re", "json", "math", "string", "textwrap", "itertools", "functools", "collections", "random", "statistics", "difflib"}


def check_method(folder):
    """method.py only prepares questions: it can't read files, run programs or reach the network, so `ask` is its only way out."""
    try:
        tree_ = ast.parse((folder / "method.py").read_text("utf-8"))
    except (SyntaxError, UnicodeDecodeError) as e:
        return f"method.py isn't valid Python: {e}"
    for x in ast.walk(tree_):
        names = [a.name for a in x.names] if isinstance(x, ast.Import) else [x.module or "."] if isinstance(x, ast.ImportFrom) else []
        if any(n.split(".")[0] not in ALLOWED for n in names):
            return f"method.py may not import {', '.join(names)}. Allowed: {', '.join(sorted(ALLOWED))}"
        word = x.id if isinstance(x, ast.Name) else x.attr if isinstance(x, ast.Attribute) else ""
        if word in ("open", "exec", "eval", "compile", "globals", "locals", "vars", "getattr", "setattr", "delattr", "input", "breakpoint", "sys", "os") or word.startswith("__"):
            return f"method.py may not use {word}"
    if not any(isinstance(x, ast.FunctionDef) and x.name == "prompt" for x in tree_.body):
        return "method.py doesn't define prompt(request, layout, ask)"
    others = [p.name for p in folder.iterdir() if p.name not in ("method.py", "Extra.lean", "last-try", "__pycache__")]
    return f"a method has only method.py and Extra.lean, not {', '.join(others)}" if others else None


class Refused(Exception):
    """The safety filter let no model answer."""


def claude(text, models=None):
    """One question to the solver's AI, without tools and without memory of earlier questions. `models` collects who answered."""
    env = {k: v for k, v in os.environ.items() if not k.startswith(("CLAUDE", "ANTHROPIC", "OPENROUTER", "SET_PASSWORD"))}
    with tempfile.TemporaryDirectory() as cwd:
        r = subprocess.run([shutil.which("claude") or "claude", "-p", "--model", SOLVER, "--effort", SOLVER_EFFORT, "--tools", "",
                            "--output-format", "json", "--no-session-persistence", "--setting-sources", "", "--strict-mcp-config",
                            "--system-prompt", "You are a careful assistant."],
                           input=text, capture_output=True, text=True, encoding="utf-8", cwd=cwd, env=env, timeout=3600)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        raise SystemExit(f"the AI didn't answer: {(r.stderr or r.stdout)[:200]}")
    USED.append(j.get("total_cost_usd") or 0.0)
    used = {re.sub(r"-\d{8}$", "", m) for m in j.get("modelUsage") or {}}
    if used - {SOLVER} - STAND_INS:
        raise SystemExit(f"stopped: another model answered: {sorted(j['modelUsage'])}")
    if models is not None:
        models |= used
    if j.get("stop_reason") == "refusal":
        raise Refused
    if j.get("is_error") or not isinstance(j.get("result"), str):
        raise SystemExit(f"the AI didn't answer: {str(j.get('result'))[:200]}")
    return j["result"]


def child(folder):
    """Runs a method's Python apart from the test: it gets a request and a layout, and nothing else."""
    sys.path.insert(0, folder)
    wire, sys.stdout = sys.stdout, sys.stderr
    import method

    def ask(text):
        print(json.dumps({"ask": str(text)}), file=wire, flush=True)
        got = json.loads(sys.stdin.readline())
        if "reply" not in got:
            raise RuntimeError("no more questions allowed")
        return got["reply"]
    given = json.loads(sys.stdin.readline())
    print(json.dumps({"prompt": method.prompt(given["request"], given["layout"], ask)}), file=wire, flush=True)


def write_lean(folder, r):
    """One pass: the method may ask its AI up to ten questions, then hands over one last prompt. The reply is the Lean, as it is."""
    text = layout(r["facts"], r["answer"])
    env = {k: v for k, v in os.environ.items() if not k.startswith(("OPENROUTER", "SET_PASSWORD"))}
    p = subprocess.Popen([sys.executable, str(Path(__file__).resolve()), "_child", str(folder)], stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                         stderr=subprocess.PIPE, text=True, encoding="utf-8", cwd=folder, env=env)
    log, models = [], set()
    try:
        p.stdin.write(json.dumps({"request": r["request"], "layout": text}) + "\n")
        p.stdin.flush()
        for line in p.stdout:
            m = json.loads(line)
            if "prompt" in m:
                extra = folder / "Extra.lean"
                full = (f"{m['prompt']}\n\nThe request:\n{r['request']}\n\nThe layout of an answer:\n```lean\n{text}```\n\n" +
                        (f"These definitions are already there, before the layout:\n```lean\n{extra.read_text('utf-8')}\n```\n\n" if extra.exists() else "") +
                        (PROMPTS / "method.txt").read_text("utf-8"))
                reply = claude(full, models)
                blocks = re.findall(r"```lean[^\n]*\n(.*?)```", reply, re.S)
                return {"lean": blocks[0] if len(blocks) == 1 else None, "log": log + [["last", full, reply]], "models": sorted(models)}
            asked = sum(x[0] == "ask" for x in log)
            answer = {"reply": claude(m["ask"], models)} if asked < ASKS else {"stop": True}
            log.append(["ask", m["ask"], answer.get("reply", "refused: no questions left")])
            p.stdin.write(json.dumps(answer) + "\n")
            p.stdin.flush()
        return {"lean": None, "log": log + [["failed", "", p.stderr.read()[-2000:]]], "models": sorted(models)}
    except Refused:
        return {"lean": None, "log": log + [["refused", "", ""]], "models": sorted(models), "refused": True}
    finally:
        p.kill()
        p.wait()


def lean(text, where):
    """Compiles one file. Returns whether it worked, and what Lean said."""
    where.parent.mkdir(parents=True, exist_ok=True)
    where.write_text(text, "utf-8")
    try:
        r = subprocess.run(["lake", "env", "lean", str(where)], cwd=HERE, capture_output=True, text=True, encoding="utf-8", timeout=LEAN_SECONDS)
    except subprocess.TimeoutExpired:
        return False, "too slow"
    return r.returncode == 0, r.stdout + r.stderr


def names(facts):
    """Every name that a layout gives to a fact or an option."""
    return {n for f in facts for n in (f["name"], *map(option_name, f["options"] if f["kind"] == "choice" else ()), *(names(f["facts"]) if f["kind"] == "list" else ()))}


def banned(text, own=()):
    """Lean that isn't allowed. Comments and texts in quotes don't count, and neither do the layout's own names after a dot or in «»."""
    bare = re.sub(r"/-.*?-/|--[^\n]*|\"(?:\\.|[^\"\\])*\"", " ", text, flags=re.S)
    if own:
        word = "(?:" + "|".join(map(re.escape, sorted(own))) + ")"
        bare = re.sub(rf"(?<=\.){word}\b|«{word}»", " ", bare)
    return BANNED.search(bare)


def file_for(r, space, extra, code, judged, mistakes=None, q=QUOTED):
    """The Lean file of one request: its layout, the method's Lean, the judged answers and the mistakes."""
    out = f"import Spec.Challenge\n\n/-! Written by evaluate.py. -/\n\nnamespace {space}\n\n"
    if code is not None:
        out += (extra + "\n\n" if extra else "")
    out += layout(r["facts"], r["answer"], q=q) + "\n"
    if code is not None:
        out += code.strip() + "\n\n"
    if not judged:
        return out + f"example : Answer → Bool := {space}.accepts\n\nend {space}\n"
    for k in ("wanted", "unwanted"):
        out += f"{doc('answers that both judges call ' + k)}\ndef judged{cap(k)} : List Answer :=\n  [" + ",\n   ".join(value(r["facts"], a, q=q) for a in r[k]) + "]\n\n"
    text = json.dumps(r["request"], ensure_ascii=False)
    out += (f"{doc(r['request'])}\ndef tried : Organum.Spec.Tried :=\n  ⟨{text}, Answer, judgedWanted, judgedUnwanted, "
            + (f"some {space}.accepts" if code is not None else "none") + "⟩\n\n")
    if mistakes is None:
        return out + f"#eval (tried.mistakes, Organum.Spec.Tried.letThrough tried {space}.accepts, Organum.Spec.Tried.refused tried {space}.accepts)\n\nend {space}\n"
    return out + f"/-- the mistakes on this request, counted by Lean. -/\ntheorem mistakes : tried.mistakes = {mistakes} := by decide +kernel\n\nend {space}\n"


def score_one(r, extra, code, space, path):
    """Mistakes on one request. Leaves a file in which Lean has checked them."""
    why, result = None, None
    if r.get("layout fault") == "other":
        why = "Lean can't read the layout of this request, so it counts as no Lean in every attempt"
    elif code is None:
        why = "no Lean"
    elif banned(code, names(r["facts"])) or (extra and banned(extra)):
        why = "Lean that isn't allowed"
    else:
        with tempfile.TemporaryDirectory() as t:
            ok, said = lean(file_for(r, space, extra, code, False), Path(t) / "A.lean")
            if not ok:
                why = "doesn't compile: " + said[:300]
            else:
                ok, said = lean(file_for(r, space, extra, code, True), Path(t) / "B.lean")
                m = re.search(r"\((\d+), (\d+), (\d+)\)", said)
                if not ok or not m:
                    why = "can't be computed: " + said[:300]
                else:
                    result = list(map(int, m.groups()))
                    ok, said = lean(file_for(r, space, extra, code, True, result[0]), path)
                    if not ok:
                        why = "Lean's kernel can't compute it"
    if why:
        ok, said = lean(file_for(r, space, extra, None, True, 10), path)
        if not ok:
            raise SystemExit("the test itself is broken: " + path.stem + " can't be read by Lean. No score was shown.")
        return {"mistakes": 10, "why": why}
    return {"mistakes": result[0], "let through": result[1], "refused": result[2]}


def plain(facts, answers):
    """The same facts and answers under names that can't clash with anything."""
    facts, answers = [dict(f) for f in facts], [dict(a) for a in answers]
    for i, f in enumerate(facts, 1):
        old, f["name"] = f["name"], f"fact{i}"
        got = [a.pop(old) for a in answers]
        if f["kind"] == "choice":
            new = {o: f"choice {j}: {o}" for j, o in enumerate(f["options"], 1)}
            f["options"], got = list(new.values()), [new.get(v) for v in got]
        if f["kind"] == "list":
            inner = [x for v in got for x in v or []]
            f["facts"], inner = plain(f["facts"], inner)
            rest = iter(inner)
            got = [None if v is None else [next(rest) for _ in v] for v in got]
        for a, v in zip(answers, got):
            a[f["name"]] = v
    return facts, answers


def check_layouts(rs):
    """Before anything is scored: can Lean read the layout and the judged answers of every request? Returns the requests as they are
    scored. "layout fault" is "name" if one of its names is a word that Lean or this test keeps for itself, which QUOTED and `banned`
    put right. It is "other" if Lean still can't read it: then it gets plain names, and counts as no Lean in every attempt."""
    def one(job):
        i, r = job
        with tempfile.TemporaryDirectory() as t:
            def reads(r, q):
                return lean(file_for(r, f"Organum.Spec.Layout.R{i:02}", "", None, True, 10, q), Path(t) / "L.lean")[0]
            if reads(r, QUOTED):
                own = any(BANNED.search(n) for n in names(r["facts"]))
                return {**r, "layout fault": "name"} if own or not reads(r, str) else r
            text = re.sub(r"[\x00-\x1f\x7f]", " ", r["request"])
            facts, answers = plain(r["facts"], r["wanted"] + r["unwanted"])
            r = {**r, "request": text, "facts": facts, "wanted": answers[:len(r["wanted"])], "unwanted": answers[len(r["wanted"]):], "layout fault": "other"}
            if not reads(r, QUOTED):
                raise SystemExit(f"Lean can't read request {i}, even with plain names. Nothing was scored.")
            return r
    with cf.ThreadPoolExecutor(3) as ex:
        out = list(ex.map(one, enumerate(rs, 1)))
    n = {k: sum(r.get("layout fault") == k for r in out) for k in ("name", "other")}
    print(f"Lean can read all {len(out)} requests now. {n['name']} had a name that Lean or the test keeps for itself, and {n['other']} had another fault.", flush=True)
    return out


def score_all(rs, replies, extra, name, folder, prefix):
    """Scores one attempt on a set."""
    jobs = [(r, extra, w["lean"], f"Organum.Spec.{prefix}{name}.R{i:02}", folder / f"R{i:02}.lean") for i, (r, w) in enumerate(zip(rs, replies), 1)]
    with cf.ThreadPoolExecutor(3) as ex:
        return list(ex.map(lambda j: score_one(*j), jobs))


def method_folder(m):
    m = Path(m).resolve()
    if not (m / "method.py").exists():
        sys.exit(f"{m} has no method.py")
    if why := check_method(m):
        sys.exit(why)
    return m


def extra_of(m):
    return (m / "Extra.lean").read_text("utf-8") if (m / "Extra.lean").exists() else ""


def build():
    r = subprocess.run(["lake", "build"], cwd=HERE, capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        sys.exit("the challenge doesn't build: " + (r.stdout + r.stderr)[-800:])


def try_method(m):
    build()
    m = method_folder(m)
    rs = load(HERE / "practice" / "requests")["requests"]
    with cf.ThreadPoolExecutor(3) as ex:
        replies = list(ex.map(lambda r: write_lean(m, r), rs))
    with tempfile.TemporaryDirectory() as t:
        got = score_all(rs, replies, extra_of(m), "Try", Path(t), "")
    out = m / "last-try"
    out.mkdir(exist_ok=True)
    for i, (r, w, g) in enumerate(zip(rs, replies, got), 1):
        (out / f"R{i:02}.json").write_text(json.dumps({"request": r["request"], "result": g, **w}, indent=1, ensure_ascii=False), "utf-8")
        print(f"request {i}: {g}")
    total = sum(g["mistakes"] for g in got)
    print(f"score on the {len(rs)} open requests: {total} of {10 * len(rs)}, lower is better")
    return total, got


def run(m, name):
    if not re.fullmatch(r"[A-Z][A-Za-z0-9]{0,30}", name):
        sys.exit("NAME must start with a capital and have only letters and digits")
    if (HERE / "opened.json").exists():
        sys.exit("the hidden requests have been opened. A new attempt needs new ones.")
    build()
    m, home = method_folder(m), HERE / "attempts" / name
    if not home.exists():
        shutil.copytree(m, home / "method", ignore=shutil.ignore_patterns("last-try", "__pycache__"))
    elif canonical(tree(home / "method")) != canonical(tree(m)):
        sys.exit(f"{name} was started with another version of this method. Each attempt has one method.")
    pw = password(HERE / "hidden")
    rs = hidden_set(pw)

    def work(i):
        f = home / "replies" / f"{i:02}"
        if not f.exists():                      # a request that has its Lean is never asked again
            save(f, write_lean(home / "method", rs[i]), pw)
        return 1
    with cf.ThreadPoolExecutor(3) as ex:
        for f in cf.as_completed([ex.submit(work, i) for i in range(len(rs))]):
            try:
                f.result()
            except BaseException:
                ex.shutdown(wait=False, cancel_futures=True)
                raise
            print(f"{len([x for x in (home / 'replies').iterdir() if x.name.isdigit()])} of {len(rs)} requests written", flush=True)
    (home / "finished.json").write_text(json.dumps({"method": sha(canonical(tree(home / "method")))}), "utf-8")
    print(f"{name} is finished. Its score stays closed until all attempts are opened together.")


def tree(folder):
    return {str(p.relative_to(folder).as_posix()): sha(p.read_bytes()) for p in sorted(folder.rglob("*"))
            if p.is_file() and "last-try" not in p.parts and "__pycache__" not in p.parts}


def open_all(names):
    shutil.rmtree(HERE / "Spec" / "Attempts", ignore_errors=True)      # what a scoring that stopped has left. It is all written again
    build()
    started = sorted(p.name for p in (HERE / "attempts").glob("*") if p.is_dir())
    missing = [n for n in started if not (HERE / "attempts" / n / "finished.json").exists()]
    if sorted(names) != started or missing:
        sys.exit(f"name every attempt that was started: {', '.join(started)}. Not finished: {', '.join(missing) or 'none'}.")
    pw = password(HERE / "hidden")
    rs = hidden_set(pw)
    (HERE / "opened.json").write_text(json.dumps(names), "utf-8")
    hidden, test = fixed()
    every = {n: [load(HERE / "attempts" / n / "replies" / f"{i:02}", pw) for i in range(len(rs))] for n in names}
    scored, every_got = check_layouts(rs), {}
    refused = {i for w in every.values() for i, x in enumerate(w) if x.get("refused")}
    for name in names:
        home, out = HERE / "attempts" / name, HERE / "Spec" / "Attempts" / name
        replies = [{**x, "lean": None} if i in refused else x for i, x in enumerate(every[name])]
        if sha(canonical(tree(home / "method"))) != json.loads((home / "finished.json").read_text())["method"]:
            sys.exit(f"the method of {name} changed after it was used")
        got = score_all(scored, replies, extra_of(home / "method"), name, out, "Attempts.")
        for i, (g, x) in enumerate(zip(got, every[name])):
            g["stand-in"] = bool(set(x.get("models") or []) - {SOLVER})
            if scored[i].get("layout fault"):
                g["layout fault"] = scored[i]["layout fault"]
            if i in refused:
                g["why"] = "the safety filter let no model answer in at least one attempt, so this counts as no Lean in every attempt"
        total, ids = sum(g["mistakes"] for g in got), [f"R{i:02}" for i in range(1, len(rs) + 1)]
        (out.parent / f"{name}.lean").write_text(
            "".join(f"import Spec.Attempts.{name}.{i}\n" for i in ids) + f"\n/-! Written by evaluate.py. -/\n\nnamespace Organum.Spec.Attempts.{name}\n\n"
            f"/-- what this attempt did on the 50 requests. -/\ndef attempt : Organum.Spec.Attempt :=\n  ⟨\"{hidden}\", \"{test}\",\n   ["
            + ", ".join(f"{i}.tried" for i in ids) + f"]⟩\n\n/-- the score of this attempt. -/\ntheorem answer : Organum.Spec.Understands {total} attempt := by\n"
            f"  decide +kernel\n\nend Organum.Spec.Attempts.{name}\n", "utf-8")
        every_got[name] = {"score": total, "requests": got}
        (home / "written.json").write_text(json.dumps(replies, indent=1, ensure_ascii=False), "utf-8")
        print(f"{name} is counted. Its score is shown when all attempts are.", flush=True)
    save(HERE / "hidden" / "requests-opened.json", {"requests": rs})
    build()
    for name, x in every_got.items():
        save(HERE / "attempts" / name / "result.json", x)
        print(f"{name}: {x['score']} of {10 * len(rs)}, lower is better")
    print("Lean has checked the scores: Spec/Attempts/")


if __name__ == "__main__":
    a = sys.argv[1:]
    if len(a) == 1 and a[0] in SETS:
        make(a[0])
    elif len(a) == 2 and a[0] == "try":
        try_method(a[1])
    elif len(a) == 3 and a[0] == "run":
        run(a[1], a[2])
    elif len(a) > 1 and a[0] == "open":
        open_all(a[1:])
    elif len(a) == 2 and a[0] == "_child":
        child(a[1])
    else:
        sys.exit(__doc__)

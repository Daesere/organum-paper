"""The reader: one paper -> one Organum contribution file, Organum/<Id>.lean.

  python3 read.py --run NAME --papers ../dev.json --route sub|api [--model claude-opus-5-5]
                  [--library v0.2.0] [--add DIR] [--grow] [--jobs 4] [--tries 3] [--real]

For each paper: fetch its text (arXiv LaTeX source, else PDF text), list the abstract's claims
(tagger.md) and draw one by seed, ask the model for the file (rules.md), then build it against
the pinned Organum library exactly as Organum's CI would: `lake build`, `check.py name`,
`check.py check`, axioms of the claim. Lean's errors go back to the model, up to --tries.

Everything is under ~/organum-data/reader/<run>/: manifest.json (the setup, pinned, and every launch's
environment), lake/ (fetched bytes and texts by sha256),
library/ (the Organum checkout), papers/<id>/ (text, claims, replies, final file, result.json).
Resumable: a saved reply is never asked again and a paper with result.json is done. A usage
limit on the subscription stops the run (exit 2): run the same command later.
"""
import argparse
import concurrent.futures
import datetime
import hashlib
import json
import os
import random
import re
import shutil
import subprocess
import sys
import threading
import time
import unicodedata
import urllib.error
from fractions import Fraction
from pathlib import Path

import fetch
import judge
import llm

HERE = Path(__file__).resolve().parent
BENCH = HERE.parent
ORGANUM = "https://github.com/organum-lean/Organum"
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
SUBMITTER = "organum-reader"
LEAN_ERRORS = 12000                       # characters of Lean output sent back to the model
LOCK = threading.Lock()                   # one build at a time in the library checkout


def put(path, text):
    """Write a file so that a crash leaves either the old file or the whole new one, never part of it."""
    tmp = path.with_name(path.name + ".tmp")
    with open(tmp, "w") as f:
        f.write(text)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)


def sha(b):
    return hashlib.sha256(b).hexdigest()


def run(cmd, cwd, timeout=1800):
    """(exit code, output without lake's progress and trace lines)."""
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=timeout)
    out = (r.stdout + r.stderr).splitlines()
    return r.returncode, "\n".join(l for l in out if not re.match(r"\s*(trace:|[✔✖⚠] \[|Build completed)", l)).strip()


# ---------------------------------------------------------------- library

def library(data, tag, add):
    """Organum at `tag`, plus the files in `add`, cloned once into the run's folder and built."""
    lib = data / "library"
    if not lib.exists():
        rc, out = run(["git", "clone", "--quiet", "--depth", "1", "--branch", tag, ORGANUM, str(lib)], data)
        if rc:
            sys.exit(f"cannot clone Organum {tag}: {out}")
        for f in sorted(Path(add).glob("*.lean")) if add else []:
            shutil.copy(f, lib / "Organum" / f.name)
    rc, out = run(["lake", "build"], lib)
    if rc:
        sys.exit(f"the library does not build:\n{out[-3000:]}")
    return lib


def describe(lib, tag):
    """What the reader can see of the library: {"label", "core", "index", "files", "imports", "names"}.
    The label is the tag, plus a hash of every file beyond Core when there are any. The index has
    one line per declaration beyond Core: name, kind, file, first line, docstring."""
    files = sorted((lib / "Organum").glob("*.lean"))
    extra = [f for f in files if f.name != "Core.lean"]
    texts = {f.stem: f.read_text() for f in extra}
    index, names = [], set()
    for e in entries(lib, ["Organum." + f.stem for f in extra]) if extra else []:
        if "name" not in e or not e.get("lines"):
            continue
        stem = e["module"].split(".", 1)[1]
        body = texts[stem].splitlines()[e["lines"][0] - 1:e["lines"][1]]
        joined = "\n".join(body)
        doc = re.search(r"/--(.*?)-/", joined, re.S)
        rest = joined[doc.end():] if doc else joined
        head = next((l.strip() for l in rest.splitlines() if l.strip()), "")
        short = e["name"].rsplit(".", 1)[-1]
        names.add(short)
        index.append(f"{short} | {e['kind']} | Organum/{stem}.lean | {head[:160]} | "
                     f"{' '.join((doc.group(1) if doc else '').split())[:240]}")
    return {"label": tag + ("+" + sha(b"".join(f.read_bytes() for f in extra))[:12] if extra else ""),
            "core": (lib / "Organum" / "Core.lean").read_text(), "index": index, "files": texts,
            "imports": {k: re.findall(r"(?m)^import Organum\.(\w+)", t) for k, t in texts.items()},
            "names": names}


def grow(cfg, lib, key, final):
    """--grow: a file that compiled and passed the judge joins the library, so later papers can use it."""
    with LOCK:
        # accepted/ first: it is what a resume rebuilds the library from (reconcile)
        (cfg["data"] / "accepted").mkdir(exist_ok=True)
        put(cfg["data"] / "accepted" / f"{key}.lean", final)
        put(lib / "Organum" / f"{key}.lean", final)
        rc, out = run(["lake", "build"], lib)
        if rc:      # cannot happen after build() passed; stop rather than read on a broken library
            raise RuntimeError(f"library does not build after adding {key}: {out[-2000:]}")
        cfg["lib"] = describe(lib, cfg["library"])


def reconcile(data, lib, keys):
    """After a crash: the library holds a paper of this run only if its file is in accepted/ and its read finished
    (result.json). A file left by a build the crash cut short is removed, and an accepted file the crash kept out is
    put back, so each paper is read again on the library it first had. Returns what changed."""
    acc = data / "accepted"
    accepted = {f.stem: f.read_text() for f in acc.glob("*.lean")} if acc.exists() else {}
    changed = []
    for k in sorted(accepted):      # joined, but the crash came before its result: it is read again and joins again
        if k in keys and not (data / "papers" / k / "result.json").exists():
            (acc / f"{k}.lean").unlink()
            del accepted[k]
            changed.append(f"took {k} out again: its read had not finished")
    for k in sorted(keys):
        f = lib / "Organum" / f"{k}.lean"
        if k in accepted:
            if not f.exists() or f.read_text() != accepted[k]:
                put(f, accepted[k])
                changed.append(f"restored {k}")
        elif f.exists():
            f.unlink()
            changed.append(f"removed {k} (left by an interrupted build)")
    for t in (lib / "Organum").glob("*.tmp"):
        t.unlink()
    return changed


def closure(lib, stems):
    """The files named and every library file they import."""
    out, todo = set(), list(stems)
    while todo:
        s = todo.pop()
        if s in out or s not in lib["files"]:
            continue
        out.add(s)
        todo += lib["imports"][s]
    return sorted(out)


def entries(lib, modules):
    rc, out = run(["lake", "env", "lean", "--run", "scripts/Entries.lean", *modules], lib)
    if rc:
        raise RuntimeError(out)
    return [json.loads(l) for l in out.splitlines() if l.startswith("{")]


def build(lib, key, lean, claim_wanted, claim_names=None):
    """Build one file as Organum's CI would. Returns (ok, errors, final text, facts).
    claim_names (a full read): the theorems the file must hold, instead of `<key>_claim`."""
    path = lib / "Organum" / f"{key}.lean"
    with LOCK:
        try:
            path.write_text(lean)
            rc, out = run(["lake", "build", f"Organum.{key}"], lib)
            if rc:
                return False, out, lean, {}
            rc, out = run([sys.executable, "scripts/check.py", "name", f"Organum/{key}.lean"], lib)
            if rc:
                return False, out, lean, {}
            named = path.read_text()
            rc, out = run(["lake", "build", f"Organum.{key}"], lib)
            if rc:
                return False, out, named, {}
            rc, out = run([sys.executable, "scripts/check.py", "check"], lib)
            if rc:
                return False, "\n".join(l for l in out.splitlines() if "::error::" in l) or out, named, {}
            all_es = entries(lib, [f"Organum.{key}"])
            es = [e for e in all_es if "name" in e]
            file_intake = next((e["intake"] for e in all_es if "name" not in e), None)
            problems = []
            for e in es:      # a record that says it came in another way would mislabel its provenance
                if e["kind"] == "record" and e.get("intake") != file_intake:
                    problems.append(f"{e['name']}: its intake must be {key}_intake")
            claim = next((e for e in es if e["name"] == f"Organum.{key}_claim"), None)
            if claim_names is None and claim_wanted and (not claim or claim["kind"] != "claim"):
                problems.append(f"no theorem named {key}_claim")
            certificates = {}
            for n in claim_names or []:
                t = next((e for e in es if e["name"] == f"Organum.{n}"), None)
                if not t or t["kind"] != "claim":
                    problems.append(f"no theorem named {n}")
                else:
                    certificates[n] = {"axioms": t["axioms"], "records": t["records"]}
            for e in es:
                extra = set(e.get("axioms", [])) - STANDARD_AXIOMS
                if extra:
                    problems.append(f"{e['name']} uses axioms {sorted(extra)}")
            if problems:
                return False, "\n".join(problems), named, {}
            kinds = {}
            for e in es:
                kinds[e["kind"]] = kinds.get(e["kind"], 0) + 1
            if claim_names is not None:
                return True, "", named, {"kinds": kinds, "certificates": certificates}
            return True, "", named, {"kinds": kinds, "certificate": claim and {"axioms": claim["axioms"],
                                                                               "records": claim["records"]}}
        finally:
            path.unlink(missing_ok=True)


# ---------------------------------------------------------------- quotes

def flat(s):
    return "".join(unicodedata.normalize("NFKC", s).replace("\u00ad", "").split())


def not_in_text(meta, text):
    """The reply's quoted passages that are not word for word in the fetched text. Only what text
    extraction does is forgiven: spacing (PDF text has stray spaces inside words and brackets, so
    all white space is ignored), ligatures, and a word hyphenated over a line end."""
    quotes = [e.get("quote") or "" for k in ("records", "not_recorded") for e in meta.get(k) or []]
    quotes += meta.get("quoted") or []
    texts = [flat(t) for t in (text, re.sub(r"-\n\s*", "", text), re.sub(r"-\n\s*", "-", text))]
    return [q for q in quotes if not flat(q) or not any(flat(q) in t for t in texts)]


# ---------------------------------------------------------------- numbers

# a record's numbers are the numeric literals in its own code; strings and comments are not read
RECORD_DEF = re.compile(r"(?m)^(?:private )?def (R[0-9a-f]{16})(?![\w'])")
DECL = re.compile(r"(?m)^(?:/--|(?:private )?(?:def|abbrev|theorem|structure|inductive) |end Organum)")
LITERAL = re.compile(r"(?<![\w.])\d+(?:\.\d+)?(?:[eE]-?\d+)?(?![\w]|\.\d)")
PRINTED = re.compile(r"⟨[\s(\-]*(\d+(?:\.(\d+))?)[\s)]*,\s*(\d+)\s*⟩")      # ⟨value, decimals printed⟩
QUOTED_NUMBER = re.compile(r"\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:[.,]\d+)?|(?<!\d)\.\d+")


NUMBER_WORDS = {w: str(i) for i, w in enumerate(
    "zero one two three four five six seven eight nine ten eleven twelve thirteen fourteen fifteen sixteen "
    "seventeen eighteen nineteen twenty".split())}
NUMBER_WORDS.update({"thirty": "30", "forty": "40", "fifty": "50", "sixty": "60", "seventy": "70", "eighty": "80",
                     "ninety": "90", "hundred": "100", "thousand": "1000", "million": "1000000"})
# a number written as a word, with the helper that turns it into a number: NumberWord.three.toNat, .three, three
WORD_TERM = re.compile(r"(?<![\w'.])\.?(?:[A-Za-z_][\w']*\.)*(%s)(?:\.to(?:Nat|Int|Rat|Float))?(?![\w'])(?=\s*(?:[),⟩}\]:|]|$))" % "|".join(NUMBER_WORDS), re.M)
# (a number word is a leaf: `.one .lithiumIon`, a constructor applied to an argument, is not a number)
# arithmetic on numerals: its value is the number the record holds
ARITH = re.compile(r"\d+(?:\.\d+)?(?:\s*[-+*/]\s*\d+(?:\.\d+)?)+")
# a number made by any other helper cannot be read by code
OTHER_TERM = re.compile(r"\.(?:toNat|toInt|toRat|toFloat|ofNat|natAbs|succ)\b|\bNat\.(?:succ|zero)\b|\bOfNat\b|\bnat_lit\b")


def _value(m):
    """The value of arithmetic on numerals (the regex lets through only digits, dots, + - * / and brackets)."""
    expr = re.sub(r"\d+(?:\.\d+)?", lambda n: f"Fraction('{n.group(0)}')", m.group(0))
    try:
        v = eval(expr, {"__builtins__": {}, "Fraction": Fraction})      # noqa: S307 - characters restricted above
    except (SyntaxError, ZeroDivisionError):
        return " ? "
    return " " + (str(int(v)) if v.denominator == 1 else format(float(v), "g")) + " "


def record_numbers(lean):
    """{record name: the numbers of its value}: numeral literals, numbers written as words (`three`,
    `NumberWord.three.toNat`) and values of arithmetic on numerals count alike; a number made by any other
    helper (`.toNat` of something else, `Nat.succ`) is listed as "expr:<text>" and can never be found.
    The count of decimals in ⟨value, decimals⟩ and in a `decimals :=` field says how a number is printed
    and is not one of the paper's."""
    code = re.sub(r'"(?:[^"\\]|\\.)*"|/-(?!-).*?-/|--[^\n]*',
                  lambda m: re.sub(r"[^\n]", " ", m.group(0)), lean, flags=re.S)
    out = {}
    for h in RECORD_DEF.finditer(code):
        nxt = DECL.search(lean, h.end())
        body = code[h.end():nxt.start() if nxt else len(code)].partition(":=")[2]
        body = re.sub(r"\bdecimals\s*:=\s*\d+", " ", body)
        body = PRINTED.sub(lambda m: m.group(0) if int(m.group(3)) < len(m.group(2) or "") or int(m.group(3)) > 8
                           else f"⟨{m.group(1)}⟩", body)
        body = ARITH.sub(_value, body)
        body = WORD_TERM.sub(lambda m: f" {NUMBER_WORDS[m.group(1)]} ", body)
        other = [f"expr:{m.group(0)}" for m in OTHER_TERM.finditer(body)]
        out[h.group(1)] = LITERAL.findall(body) + other
    return out


def appears(literal, quote):
    """The number is written in the quoted passage, as numerals or as a word (`three`). Only notation is
    forgiven: spacing, a decimal comma or middle dot, thousands separators, a missing leading zero, trailing zeros."""
    if literal.startswith("expr:") or literal == "?":
        return False
    want = float(literal)
    q = unicodedata.normalize("NFKC", quote).replace("\u00ad", "").replace("·", ".")
    if any(float(NUMBER_WORDS[w]) == want for w in re.findall(r"[a-z]+", q.lower()) if w in NUMBER_WORDS):
        return True
    for token in QUOTED_NUMBER.findall(q):
        readings = [token.replace(",", "")] if re.fullmatch(r"\d{1,3}(?:,\d{3})+(?:\.\d+)?", token) else []
        readings.append(token.replace(",", "."))
        if "." not in literal:              # "F1,6", "[56,60]": the comma separates two whole numbers
            readings += token.split(",")
        for r in readings:
            if r.count(".") <= 1 and float(r) == want:
                return True
    packed = "".join(q.split()).replace(",", ".")
    return len(literal.replace(".", "")) >= 3 and literal in packed      # stray spaces inside a number


def numbers_unquoted(meta, lean):
    """What is wrong with the records' quotes: a record with none, or a number not in them."""
    quotes = {}
    for e in meta.get("records") or []:
        quotes.setdefault(e.get("name"), []).append(e.get("quote") or "")
    out = []
    for name, numbers in record_numbers(lean).items():
        if name not in quotes:
            out.append(f"{name}: no entry in \"records\" gives its quoted passage")
            continue
        missing = [n for n in dict.fromkeys(numbers) if not any(appears(n, q) for q in quotes[name])]
        if missing:
            out.append(f"{name}: {', '.join(m[5:] if m.startswith('expr:') else m for m in missing)} not in its quoted "
                       f"passage(s)" + (" (a number must be written as a numeral, a number word or arithmetic on "
                                        "numerals: code cannot read other helpers)" if any(m.startswith("expr:") for m in missing) else ""))
    return out


def marks_problems(meta, lean, claim):
    """What is wrong with the "not stated" marks: each marked word must be a word of the claim and have its
    `not stated: <word>` line in the file, and each such line in the file must be listed."""
    listed = [m.get("word") for m in meta.get("not_stated_words") or [] if isinstance(m, dict)]
    out = []
    for w in listed:
        if not isinstance(w, str) or not w.strip():
            out.append("a \"not_stated_words\" entry has no word")
        elif not re.search(rf"(?<!\w){re.escape(w.strip())}(?!\w)", claim, re.I):
            out.append(f"\"{w}\" is not a word of the claim")
        elif not re.search(rf"(?i)not stated:\s*{re.escape(w.strip())}(?!\w)", lean):
            out.append(f"no line `not stated: {w.strip()}: <why>` in the file")
    for w in re.findall(r"(?i)not stated:\s*([^:\n]+?)\s*:", lean):
        if w.strip().lower() not in [x.strip().lower() for x in listed if isinstance(x, str)]:
            out.append(f"the file marks \"{w.strip()}\" but \"not_stated_words\" does not list it")
    return out


# ---------------------------------------------------------------- one paper

def key_of(paper):
    """The file name: the paper's id as a Lean identifier (OpenAlex ids are W<digits>)."""
    k = re.sub(r"\W", "_", paper["id"])
    return k if k[0].isalpha() else "P" + k


class Paper:
    def __init__(self, cfg, paper, lib):
        self.cfg, self.p, self.lib = cfg, paper, lib
        self.key = key_of(paper)
        self.dir = cfg["data"] / "papers" / self.key
        self.dir.mkdir(parents=True, exist_ok=True)
        self.calls = []
        self.ilog = self.dir / "interrupted.json"
        self.interrupted = json.loads(self.ilog.read_text()) if self.ilog.exists() else []

    def ask(self, name, model, system, turns):
        """A saved reply is never asked again."""
        f, started = self.dir / f"{name}.json", self.dir / f"{name}.started"
        if f.exists():
            r = json.loads(f.read_text())
            started.unlink(missing_ok=True)     # saved, then the crash came before the marker went
        else:
            if started.exists():        # a call the last session sent but never saw back: asked once more
                self.interrupted.append({"name": name, "started": started.read_text().strip()})
                put(self.ilog, json.dumps(self.interrupted, indent=1))
            put(started, datetime.datetime.now(datetime.timezone.utc).isoformat())
            t0 = time.time()
            text, usage = self.cfg["llm"].call(model, system, turns)
            r = {"model": model, "text": text, "usage": usage, "usd": llm.usd(model, usage),
                 "seconds": round(time.time() - t0)}
            put(f, json.dumps(r, indent=1))
            started.unlink(missing_ok=True)
        self.calls.append({"name": name, "usd": r["usd"], "usage": r["usage"], "seconds": r.get("seconds")})
        return r["text"]

    def saved(self, client, prefix):
        """A client whose replies are saved one by one under <prefix>-<n>.json, so that a judge interrupted between its
        calls asks only the calls it had not got back. Same calls, same order, as the bare client."""
        paper, n = self, [0]

        class Saved:
            def call(self, model, system, turns):
                n[0] += 1
                f, started = paper.dir / f"{prefix}-{n[0]}.json", paper.dir / f"{prefix}-{n[0]}.started"
                if f.exists():
                    started.unlink(missing_ok=True)
                    r = json.loads(f.read_text())
                    return r["text"], r["usage"]
                if started.exists():
                    paper.interrupted.append({"name": f"{prefix}-{n[0]}", "started": started.read_text().strip()})
                    put(paper.ilog, json.dumps(paper.interrupted, indent=1))
                put(started, datetime.datetime.now(datetime.timezone.utc).isoformat())
                text, u = client.call(model, system, turns)
                put(f, json.dumps({"model": model, "text": text, "usage": u}, indent=1))
                started.unlink(missing_ok=True)
                return text, u
        return Saved()

    def done(self, **result):
        result.update(id=self.p["id"], key=self.key, calls=self.calls,
                      usd=round(sum(c["usd"] for c in self.calls), 4))
        if self.interrupted:
            result["interrupted_calls"] = self.interrupted
        put(self.dir / "result.json", json.dumps(result, indent=1))
        return result

    def go(self):
        try:
            return self.read()
        except llm.Refused as e:
            return self.done(status="refused", reason=str(e))

    def headline(self, text, frozen, cmap, final):
        """The headline judge inside the read (--join both), written as judge.py writes it, so judge.py skips it."""
        cfg = self.cfg
        hf = self.dir / "judge-headline.json"
        if not hf.exists():
            cap = cfg.get("headline_max_usd")
            if cap is not None:
                spent = sum(json.loads(f.read_text()).get("usd", 0) for f in (cfg["data"] / "papers").glob("*/judge-headline.json"))
                if spent >= cap:
                    cfg["headline_llm"].stop.set()
                    raise llm.UsageLimit(f"headline judge spend ${spent:.2f} reached --headline-max-usd {cap}")
            try:
                j = judge.judge_frozen(self.saved(cfg["headline_llm"], "headline-call"), cfg["headline_model"], text, frozen, cmap, final)
            except urllib.error.HTTPError as e:
                if e.code in (402, 403):        # OpenRouter credit or the key's limit: stop, resume later
                    cfg["headline_llm"].stop.set()
                    raise llm.UsageLimit(f"OpenRouter {e.code}") from None
                raise
            put(hf, json.dumps({**j, "judge": cfg["headline_meta"]}, indent=1))
        h = json.loads(hf.read_text())
        self.calls.append({"name": "headline", "usd": h["usd"], "usage": h["usage"], "seconds": h.get("seconds")})
        return h

    def library_block(self, text, claim):
        """Lookup: which library files this read gets (all of them would not scale). (files, prompt block)"""
        lib = self.cfg["lib"]
        cfg = self.cfg
        chosen = []
        legacy = self.dir / "lookup.json"
        if lib["index"] and legacy.exists() and "text" not in json.loads(legacy.read_text()):
            # written before the fix: lookup.json held the chosen files, not the reply; keep that choice as it was
            put(self.dir / "lookup-files.json", legacy.read_text())
            legacy.unlink()
        lf = self.dir / "lookup-files.json"
        if lib["index"] and lf.exists() and not legacy.exists():
            rec = json.loads(lf.read_text())
            if rec.get("library") != lib["label"]:
                raise RuntimeError(f"{self.key}: its lookup was made on library {rec.get('library')}, not {lib['label']}")
            self.calls.append({"name": "lookup", "usd": 0.0, "usage": {}, "seconds": None,
                               "note": "reply not kept (saved before the resume fix); its chosen files are reused"})
            chosen = rec["files"]
        elif lib["index"]:
            reply = self.ask("lookup", cfg["lookup_model"], cfg["lookup_prompt"], [{"role": "user", "content":
                             "## The library's index\n\n" + "\n".join(lib["index"]) +
                             f"\n\n## The paper\n\n{text}\n\n## The claim\n\n{claim}"}])
            try:
                wanted = [n for n in llm.parse_json(reply)["names"] if isinstance(n, str)]
            except (ValueError, KeyError, TypeError):
                wanted = []
            where = {line.split(" | ")[0]: line.split(" | ")[2][len("Organum/"):-len(".lean")] for line in lib["index"]}
            chosen = closure(lib, {where[n] for n in wanted if n in where})
            # its own file: lookup.json is ask()'s saved reply, which a resume must read back
            put(self.dir / "lookup-files.json", json.dumps({"library": lib["label"], "names": wanted, "files": chosen}, indent=1))
        return chosen, ("## Library files that may be relevant (Organum " + lib["label"] + ")\n\n" +
                        ("\n\n".join(f"### Organum/{f}.lean\n```lean\n{lib['files'][f]}\n```" for f in chosen)
                         or "(none)") + "\n\n")

    def read_full(self, text, digest):
        """A full read (--full): every claim sentence the tagger listed, one theorem (or a "not stated" entry) per
        claim in one file; the paper's frozen claims are the ones judged and scored."""
        cfg, key = self.cfg, self.key
        allc, frozen = self.p.get("claims_all") or [], self.p.get("claims") or []
        if not allc or not frozen:
            return self.done(status="no claim", full=True)
        put(self.dir / "claim.json", json.dumps({"claims": allc, "frozen": frozen}, indent=1))
        lib = cfg["lib"]
        chosen, library_block = self.library_block(text, "\n".join(allc))
        intake = (f"/-- how this file came in. -/\ndef {key}_intake : Intake :=\n"
                  f"  {{ source := \"sha256:{digest}\", entered := \"{cfg['entered']}\",\n"
                  f"    route := \"{cfg['route_id']}{lib['label']}\", submitter := \"{SUBMITTER}\" }}")
        listing = "\n".join(f"{k}. {c}" for k, c in enumerate(allc, 1))
        user = (library_block + f"## The paper\n\n{text}\n\n## The claims\n\n{listing}\n\n## The file\n\n"
                f"Write `Organum/{key}.lean`. Its intake, to include exactly:\n\n```lean\n{intake}\n```\n\n"
                f"Name the theorem of claim k `{key}_claim_k`.")
        turns = [{"role": "user", "content": user}]
        index = {judge.norm(c): k for k, c in enumerate(allc, 1)}
        errors = ""
        for k in range(1, cfg["tries"] + 1):
            reply = self.ask(f"reader{k}", cfg["model"], cfg["reader_prompt"], turns)
            leans = llm.blocks(reply, "lean")
            try:
                meta = llm.parse_json(reply)
            except ValueError:
                meta = {}
            entries = [e for e in meta.get("claims") or [] if isinstance(e, dict)]
            merged = {**meta, "not_stated_words": [w for e in entries for w in e.get("not_stated_words") or []
                                                   if isinstance(w, dict)]}
            problems = []
            for e in entries:
                n, t = index.get(judge.norm(str(e.get("claim")))), e.get("theorem")
                if n is None:
                    problems.append(f"\"claim\": {json.dumps(str(e.get('claim'))[:80])} is not one of the listed claims, word for word")
                elif t and t != f"{key}_claim_{n}":
                    problems.append(f"claim {n}: its theorem must be named {key}_claim_{n}")
                elif bool(t) == (e.get("status") == "not stated"):
                    problems.append(f"claim {n}: a theorem goes with \"proved\" or \"negation proved\", none with \"not stated\"")
                elif t and not re.search(rf"Claim {n}:", leans[-1] if leans else ""):
                    problems.append(f"claim {n}: its theorem's docstring does not start with `Claim {n}: ` and the claim sentence")
            names = [e["theorem"] for e in entries if e.get("theorem")]
            missing = not_in_text(meta, text)
            unquoted = numbers_unquoted(meta, leans[-1]) if leans else []
            marks = marks_problems(merged, leans[-1], " ".join(allc)) if leans else []
            if missing:
                errors = ("These quoted passages are not word for word in the paper's text:\n\n"
                          + "\n".join(f"- {json.dumps(q, ensure_ascii=False)}" for q in missing))
            elif not leans:
                errors = "Your reply has no ```lean block."
            elif intake not in leans[-1]:
                errors = "The file does not include the intake exactly as given."
            elif problems:
                errors = "The \"claims\" entries are wrong:\n\n" + "\n".join(f"- {m}" for m in problems)
            elif marks:
                errors = "The \"not stated\" marks are wrong:\n\n" + "\n".join(f"- {m}" for m in marks)
            elif unquoted:
                errors = ("Every number in a record must be in that record's quoted passage, and the passage must be "
                          "about that quantity and sample:\n\n" + "\n".join(f"- {u}" for u in unquoted))
            else:
                ok, errors, final, facts = build(self.lib, key, leans[-1], True, names)
                if ok:
                    put(self.dir / f"{key}.lean", final)
                    words = set(re.findall(r"[A-Za-z_][\w.']*", final))
                    reused = sorted(n for n in lib["names"] if n in words and not n.endswith("_intake"))
                    cmap = [{"k": index[judge.norm(str(e["claim"]))], "claim": allc[index[judge.norm(str(e["claim"]))] - 1],
                             "theorem": e.get("theorem"), "status": e.get("status"), "why": e.get("why_not_stated")}
                            for e in entries]
                    joined = None
                    if cfg["grow"]:      # the gate: compiled, and both frozen claims judged faithful
                        jf = self.dir / "judge.json"
                        if not jf.exists():
                            put(jf, json.dumps(judge.judge_frozen(self.saved(cfg["llm"], "judge-call"), cfg["judge_model"], text, frozen,
                                                                  cmap, final), indent=1))
                        j = json.loads(jf.read_text())
                        self.calls.append({"name": "judge", "usd": j["usd"], "usage": j["usage"], "seconds": j.get("seconds")})
                        joined = j["passes"]
                        if cfg.get("join") == "both":     # Fig. 1b: accepted = compiled and both judges pass
                            h = self.headline(text, frozen, cmap, final)
                            joined = joined and h["passes"]
                        if joined:
                            grow(cfg, self.lib, key, final)
                    return self.done(status="full", full=True, claims_all=allc, frozen=frozen, claim_map=cmap, tries=k,
                                     meta=meta, reused_words=reused, library=lib["label"], lookup=chosen, joined=joined,
                                     **facts)
            (self.dir / f"errors{k}.txt").write_text(errors)
            turns = turns + [{"role": "assistant", "content": reply},
                             {"role": "user", "content": "The file was not accepted:\n\n" + errors[:LEAN_ERRORS]
                              + "\n\nReply again with the whole corrected file and the JSON, as before."}]
        return self.done(status="failed", full=True, claims_all=allc, frozen=frozen, tries=cfg["tries"],
                         last_errors=errors[:LEAN_ERRORS])

    def read(self):
        cfg = self.cfg
        tf = self.dir / "text.txt"
        if not tf.exists() or not (self.dir / "source.json").exists():     # a fetch the crash cut short is made again
            if self.p.get("text_path"):                 # a seed source, fetched by seeds.py
                text, info = Path(self.p["text_path"]).read_text(), self.p.get("source", {})
            else:
                text, info = fetch.fetch_paper(self.p, cfg["data"] / "lake")
            put(self.dir / "source.json", json.dumps(info, indent=1))
            if text is None:
                return self.done(status="outside frame", reason=info["reason"])
            put(tf, text)
        text = tf.read_text()
        digest = sha(text.encode())
        put(cfg["data"] / "lake" / digest, text)
        if cfg["full"]:
            return self.read_full(text, digest)

        # the claim: every claim sentence of the abstract, one drawn by seed
        claims = self.p.get("claims")
        if claims is None:
            reply = self.ask("tagger", cfg["tagger_model"], cfg["tagger_prompt"],
                             [{"role": "user", "content": "## Abstract\n\n" + self.p["abstract"]}])
            try:
                claims = llm.parse_json(reply)["claims"]
            except (ValueError, KeyError, TypeError):
                return self.done(status="tagger failed")
            flat = " ".join(self.p["abstract"].split())
            claims = [c for c in claims if " ".join(c.split()) in flat]     # verbatim only
        if not claims:
            return self.done(status="no claim")
        claim = random.Random(f"{cfg['seed']}:{self.p['id']}").choice(claims)
        (self.dir / "claim.json").write_text(json.dumps({"claims": claims, "drawn": claim}, indent=1))

        lib = cfg["lib"]
        chosen, library_block = self.library_block(text, claim)

        intake = (f"/-- how this file came in. -/\ndef {self.key}_intake : Intake :=\n"
                  f"  {{ source := \"sha256:{digest}\", entered := \"{cfg['entered']}\",\n"
                  f"    route := \"{cfg['route_id']}{lib['label']}\", submitter := \"{SUBMITTER}\" }}")
        user = (library_block + f"## The paper\n\n{text}\n\n## The claim\n\n{claim}\n\n## The file\n\n"
                f"Write `Organum/{self.key}.lean`. Its intake, to include exactly:\n\n```lean\n{intake}\n```\n\n"
                f"Name the claim's theorem `{self.key}_claim`.")
        turns = [{"role": "user", "content": user}]
        status, errors, number_retries = "failed", "", 0
        for k in range(1, cfg["tries"] + 1):
            reply = self.ask(f"reader{k}", cfg["model"], cfg["reader_prompt"], turns)
            leans = llm.blocks(reply, "lean")
            try:
                meta = llm.parse_json(reply)
            except ValueError:
                meta = {}
            missing = not_in_text(meta, text)
            unquoted = numbers_unquoted(meta, leans[-1]) if leans else []
            marks = marks_problems(meta, leans[-1], claim) if leans else []
            if missing:
                errors = ("These quoted passages are not word for word in the paper's text:\n\n"
                          + "\n".join(f"- {json.dumps(q, ensure_ascii=False)}" for q in missing))
            elif meta.get("claim") == "not stated" and not leans:
                return self.done(status="not stated", claim=claim, tries=k, number_retries=number_retries,
                                 why=meta.get("why_not_stated"))
            elif not leans:
                errors = "Your reply has no ```lean block."
            elif intake not in leans[-1]:
                errors = "The file does not include the intake exactly as given."
            elif marks:
                errors = "The \"not stated\" marks are wrong:\n\n" + "\n".join(f"- {m}" for m in marks)
            elif unquoted:
                number_retries += 1
                errors = ("Every number in a record must be in that record's quoted passage, and the passage must be "
                          "about that quantity and sample:\n\n" + "\n".join(f"- {u}" for u in unquoted))
            else:
                ok, errors, final, facts = build(self.lib, self.key, leans[-1], meta.get("claim") != "not stated")
                if ok:
                    (self.dir / f"{self.key}.lean").write_text(final)
                    # each quoted record's name as the reader wrote it -> its hash name in the file
                    meta["record_names"] = dict(zip(record_numbers(leans[-1]), record_numbers(final)))
                    words = set(re.findall(r"[A-Za-z_][\w.']*", final))
                    reused = sorted(n for n in lib["names"] if n in words and not n.endswith("_intake"))
                    joined = None
                    if cfg["grow"]:      # the gate: compiled and judged faithful
                        jf = self.dir / "judge.json"
                        if not jf.exists():
                            jf.write_text(json.dumps(judge.judge_file(cfg["llm"], cfg["judge_model"], text, claim, final),
                                                     indent=1))
                        j = json.loads(jf.read_text())
                        self.calls.append({"name": "judge", "usd": j["usd"], "usage": j["usage"]})
                        # no theorem: the records alone decide whether they join
                        joined = j["passes"] if meta.get("claim") != "not stated" else judge.records_pass(j["verdict"])
                        if joined:
                            grow(cfg, self.lib, self.key, final)
                    return self.done(status=meta.get("claim", "proved"), claim=claim, tries=k, meta=meta,
                                     reused_words=reused, library=lib["label"], lookup=chosen, joined=joined,
                                     number_retries=number_retries, **facts)
            (self.dir / f"errors{k}.txt").write_text(errors)
            turns = turns + [{"role": "assistant", "content": reply},
                             {"role": "user", "content": "The file was not accepted:\n\n" + errors[:LEAN_ERRORS]
                              + "\n\nReply again with the whole corrected file and the JSON, as before."}]
        return self.done(status=status, claim=claim, tries=cfg["tries"], number_retries=number_retries, last_errors=errors[:LEAN_ERRORS])


# ---------------------------------------------------------------- the run

def test_guard(a, papers):
    """Dev runs never read a paper of the locked test set."""
    test_f = BENCH / "test.json"
    test = {p["id"] for p in json.load(open(test_f))["papers"]} if test_f.exists() else set()
    hit = sorted(test & {p["id"] for p in papers})
    if hit and not a.real:
        sys.exit(f"{len(hit)} papers are in the locked test set ({hit[:3]}...): dev runs never read them")
    added = {f.stem for f in Path(a.add).glob("*.lean")} if a.add else set()
    leak = sorted(added & {key_of({"id": t}) for t in test})
    if leak:
        sys.exit(f"--add holds files read from test papers ({leak[:3]}...): the library must hold nothing from the test")


def frozen_guard(setup, env, lib_files, papers_file, first_launch, f=None):
    """--real only with everything in benchmarks/frozen.json, from a clean checkout. Refuses on any difference:
    the setup (every key but the paper list's hash), the client's version, the headline judge's prompt, the draw's
    seed and size, the plant seed's pin, the library's starting files, and uncommitted changes."""
    f = Path(f) if f else BENCH / "frozen.json"
    if not f.exists():
        sys.exit(f"--real: {f} does not exist yet (the pre-registration is not locked)")
    frozen = json.load(open(f))
    diff = {k: (v, setup.get(k)) for k, v in frozen["setup"].items() if setup.get(k) != v}
    diff.update({k: (None, setup[k]) for k in setup if k not in frozen["setup"] and k != "papers_sha256"})
    for k, v in (("client", env["client"]), ("python", env["python"]), ("lean", env["lean"])):
        if frozen[k] != v:
            diff[k] = (frozen[k], v)
    if frozen.get("client_path") != env.get("client_path"):
        diff["client_path"] = (frozen.get("client_path"), env.get("client_path"))
    if frozen["headline_judge"]["prompt"] != setup["judge_prompt"]:
        diff["headline_judge.prompt"] = (frozen["headline_judge"]["prompt"], setup["judge_prompt"])
    if first_launch and lib_files != frozen["library_start_files"]:
        diff["library_start_files"] = (frozen["library_start_files"], lib_files)
    drawn = json.load(open(papers_file))
    if drawn.get("seed") != frozen["draw"]["seed"]:
        diff["draw.seed"] = (frozen["draw"]["seed"], drawn.get("seed"))
    if len(drawn["papers"]) != frozen["draw"]["n"]:
        diff["draw.n"] = (frozen["draw"]["n"], len(drawn["papers"]))
    cf = drawn.get("claims_frozen") or {}
    for k, v in (("n_claims", frozen["claims"]["n_claims"]), ("n_papers", frozen["draw"]["n"]),
                 ("n_drawn", frozen["draw"]["drawn"])):
        if cf.get(k) != v:
            diff[f"claims.{k}"] = (v, cf.get(k))
    if cf.get("claim_rule", "all") != frozen["claims"].get("rule", "all"):
        diff["claims.rule"] = (frozen["claims"].get("rule", "all"), cf.get("claim_rule", "all"))
    for k in ("script", "categories", "window"):          # an arXiv draw (Fig. 1b) also pins these
        if k in frozen["draw"] and drawn.get(k) != frozen["draw"][k]:
            diff[f"draw.{k}"] = (frozen["draw"][k], drawn.get(k))
    if not all(p.get("claims") for p in drawn["papers"]):
        diff["claims.every_paper"] = ("at least one claim", "a paper has none")
    if (not all(p.get("claims") is not None for p in drawn["papers"]) or cf.get("tagger_prompt") != setup["tagger_prompt"]
            or cf.get("tagger_model") != setup["tagger_model"] or cf.get("seed") != setup["claim_seed"]):
        diff["claims"] = ("fixed by freeze.py with the frozen tagger, prompt and seed", "not so")
    if diff:
        sys.exit(f"--real: setup differs from {f.name} (frozen, now): {diff}")
    if env["code_dirty"] or env["repo_dirty"]:
        sys.exit("--real: the checkout has uncommitted changes")


def reader_prompts(full):
    """(reader prompt, tagger prompt); a full read adds full.md to rules.md."""
    rules = (HERE / "rules.md").read_text() + ((HERE / "full.md").read_text() if full else "")
    return rules, (HERE / "tagger.md").read_text()


def version(cmd, cwd=None):
    try:
        r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=120)
        return (r.stdout or r.stderr).strip()
    except (OSError, subprocess.SubprocessError) as e:
        return f"unavailable: {e}"


def pypdf_version():
    try:
        import pypdf
        return pypdf.__version__
    except ImportError:
        return "not installed"


def build_setup(a, lib, label, client, reader_prompt, tagger_prompt):
    """The setup of a run: everything that decides what a read is (`a`: the parsed arguments)."""
    return {"model": a.model, "tagger_model": a.tagger_model, "route": a.route,
            "call_settings": llm.settings(a.route, a.effort, client.max_tokens),
            "reader_prompt": sha(reader_prompt.encode()), "tagger_prompt": sha(tagger_prompt.encode()),
            "lookup_model": a.lookup_model, "lookup_prompt": sha((HERE / "lookup.md").read_bytes()),
            "judge_model": a.judge_model if a.grow else None,
            # the gate's effort, thinking and environment, named so that --real checks them
            "judge_settings": llm.settings(a.route, a.effort, client.max_tokens) if a.grow else None,
            "judge_prompt": sha((HERE / "judge.md").read_bytes()) if a.grow else None,
            "code_sha256": sha(b"".join(f.read_bytes() for f in sorted(HERE.glob("*.py")))),
            "library": a.library, "library_commit": version(["git", "rev-parse", "HEAD"], lib),
            "library_label": label if not a.grow else f"{a.library} (grows)",
            "toolchain": (lib / "lean-toolchain").read_text().strip(), "pypdf": pypdf_version(),
            "add_files": {f.name: sha(f.read_bytes()) for f in sorted(Path(a.add).glob("*.lean"))} if a.add else {},
            "papers_sha256": sha(Path(a.papers).read_bytes()),
            "claim_seed": a.seed, "tries": a.tries, "grow": a.grow, "real": a.real,
            **({"join": "both", "headline_model": a.headline_model,
                "headline_settings": llm.settings("openrouter", "high", judge.MAX_TOKENS)}
               if getattr(a, "join", "gate") == "both" else {}),
            **({"full": True} if a.full else {})}


def environment(lib, client, client_path=None):
    """What this launch ran on: recorded for every session of a run."""
    return {"started": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
            "code_commit": version(["git", "rev-parse", "HEAD"], HERE),
            "code_dirty": bool(version(["git", "status", "--porcelain", "--", "."], HERE)),
            "repo_dirty": bool(version(["git", "status", "--porcelain"], HERE)),
            "client": client, "client_path": client_path, "python": sys.version.split()[0],
            "lean": version(["lake", "env", "lean", "--version"], lib)}


def parser():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("--papers", required=True)
    ap.add_argument("--route", choices=["sub", "api"], required=True)
    ap.add_argument("--model", default="claude-opus-5-5")
    ap.add_argument("--tagger-model", default="claude-sonnet-5-5")
    ap.add_argument("--lookup-model", default="claude-sonnet-5-5")
    ap.add_argument("--judge-model", default="claude-sonnet-5-5", help="the --grow gate")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--library", default="v0.2.0", help="Organum tag")
    ap.add_argument("--add", help="folder of accepted entry files added to the library (e.g. a seed run's accepted/)")
    ap.add_argument("--seed", type=int, default=0, help="seed of the claim draw")
    ap.add_argument("--tries", type=int, default=3)
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--grow", action="store_true",
                    help="read in list order, one at a time; a file that compiles and passes the judge joins the "
                         "library and is copied to <run>/accepted/ (later runs can take that folder with --add)")
    ap.add_argument("--join", choices=["gate", "both"], default="gate",
                    help="with --grow and --full: a file joins (its claims are accepted) when it compiles and the gate "
                         "judge passes every scored claim (gate, Fig. 1), or the gate and the headline judge both do "
                         "(both, Fig. 1b; the headline judge then runs inside the read, via OpenRouter)")
    ap.add_argument("--headline-model", default=judge.HEADLINE_MODEL, help="with --join both")
    ap.add_argument("--headline-max-usd", type=float,
                    help="with --join both: start no headline call once the run's headline judge files add up to this; "
                         "the run stops (exit 2) and resumes when started again with a higher cap")
    ap.add_argument("--only", nargs="*", help="paper ids to read (default: all)")
    ap.add_argument("--full", action="store_true",
                    help="a full read: every claim of papers' \"claims_all\" in one file (full.md added to rules.md); "
                         "the frozen \"claims\" are judged by both judges and scored")
    ap.add_argument("--real", action="store_true", help="the pre-registered run")
    ap.add_argument("--frozen", default=str(BENCH / "frozen.json"),
                    help="the lock a --real run must match (Fig. 1: frozen.json; Fig. 1b: frozen-1b.json)")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    return ap


def main():
    ap = parser()
    a = ap.parse_args()

    papers = json.load(open(a.papers))["papers"]
    if a.only:
        papers = [p for p in papers if p["id"] in a.only]
    test_guard(a, papers)
    data = Path(a.data) / a.run
    (data / "lake").mkdir(parents=True, exist_ok=True)
    reader_prompt, tagger_prompt = reader_prompts(a.full)
    lib = library(data, a.library, a.add)
    for c in reconcile(data, lib, {key_of(p) for p in json.load(open(a.papers))["papers"]}):
        print(f"library: {c}", flush=True)
    if (data / "accepted").exists():
        rc, out = run(["lake", "build"], lib)
        if rc:
            sys.exit(f"the library does not build after the resume check:\n{out[-3000:]}")
    lib_view = describe(lib, a.library)
    label = lib_view["label"]
    client = llm.LLM(a.route, effort=a.effort, mismatch_log=data / "served-mismatch.jsonl")

    # The setup: everything that decides what a read is. A run keeps one setup; frozen.json pins it for the real run.
    setup = build_setup(a, lib, label, client, reader_prompt, tagger_prompt)
    env = {**environment(lib, client.version, getattr(client, "exe", None)), "papers_file": os.path.relpath(Path(a.papers).resolve(), data.resolve())}
    mf = data / "manifest.json"
    if a.real:
        frozen_guard(setup, env, sorted(f.stem for f in (lib / "Organum").glob("*.lean")), a.papers, not mf.exists(), a.frozen)
    if mf.exists():
        old = json.loads(mf.read_text())
        diff = {k: (old["setup"].get(k), v) for k, v in setup.items() if old["setup"].get(k) != v}
        if diff:
            sys.exit(f"run {a.run} was started with another setup (then, now): {diff}. Use a new --run name.")
        manifest = old
    else:
        manifest = {"setup": setup, "entered": datetime.datetime.now(datetime.timezone.utc).date().isoformat(),
                    "sessions": []}
    if a.real:
        lock = {"file": os.path.relpath(Path(a.frozen).resolve(), BENCH.resolve()), "sha256": sha(Path(a.frozen).read_bytes())}
        if manifest.get("lock", lock) != lock:
            sys.exit(f"run {a.run} was started under the lock {manifest['lock']}, not {lock}")
        manifest["lock"] = lock
    manifest["sessions"].append(env)
    manifest["unfetchable_at_draw"] = len(json.load(open(a.papers)).get("unfetchable", []))
    put(mf, json.dumps(manifest, indent=1))
    entered = manifest["entered"]
    route_id = f"formaliser:{a.model}+{setup['reader_prompt'][:12]}+organum@"     # + the library label at each read
    cfg = {"data": data, "llm": client, "model": a.model, "tagger_model": a.tagger_model,
           "reader_prompt": f"{reader_prompt}\n## Organum/Core.lean\n\n```lean\n{lib_view['core']}\n```\n",
           "tagger_prompt": tagger_prompt, "lookup_model": a.lookup_model, "lookup_prompt": (HERE / "lookup.md").read_text(),
           "judge_model": a.judge_model, "seed": a.seed, "tries": a.tries, "entered": entered,
           "route_id": route_id, "lib": lib_view, "library": a.library, "grow": a.grow, "full": a.full,
           "join": a.join}
    if a.join == "both":
        if not (a.grow and a.full):
            sys.exit("--join both needs --grow and --full")
        h = llm.LLM("openrouter", effort="high", max_tokens=judge.MAX_TOKENS, mismatch_log=data / "served-mismatch.jsonl")
        h.stop = client.stop            # a stop on either route stops the whole run
        cfg.update(headline_llm=h, headline_model=a.headline_model, headline_max_usd=a.headline_max_usd,
                   headline_meta={"model": a.headline_model, "route": "openrouter",
                                  "settings": llm.settings("openrouter", "high", judge.MAX_TOKENS),
                                  "prompt": setup["judge_prompt"], "client": h.version})
        (data / "judge-headline.json").write_text(json.dumps(cfg["headline_meta"], indent=1))

    todo = [p for p in papers if not (data / "papers" / key_of(p) / "result.json").exists()]
    print(f"run {a.run}: {len(papers) - len(todo)} done, {len(todo)} to read; route {a.route}; {route_id}{label}", flush=True)
    stopped = mismatch = False
    errors = []
    with concurrent.futures.ThreadPoolExecutor(1 if a.grow else a.jobs) as ex:
        futs = {ex.submit(Paper(cfg, p, lib).go): p["id"] for p in todo}
        for f in concurrent.futures.as_completed(futs):
            try:
                r = f.result()
                print(f"{r['id']}: {r['status']} (tries {r.get('tries', '-')}, ${r['usd']:.2f})", flush=True)
            except concurrent.futures.CancelledError:
                continue
            except llm.ServedModelMismatch as e:
                mismatch = True
                print(f"{futs[f]}: {e}", flush=True)
            except llm.UsageLimit as e:
                stopped = True
                print(f"{futs[f]}: usage limit ({e})", flush=True)
            except Exception as e:      # noqa: BLE001 - reported, and the run exits 1
                errors.append(futs[f])
                import traceback
                print(f"{futs[f]}: error {type(e).__name__}: {e}\n{traceback.format_exc()}", flush=True)
                if a.grow:      # papers are read in drawn order on a growing library: none may be read past a gap
                    for g in futs:
                        g.cancel()
    if errors:
        print(f"Stopped with an error on {', '.join(errors)} (above). Nothing else was skipped over"
              + (": a growing run stops at the first error." if a.grow else "."))
        sys.exit(1)
    if mismatch:
        print(f"Stopped: a call was served by a model other than the one asked for. Read {data / 'served-mismatch.jsonl'}, "
              "record it as a deviation, then move it aside to go on.")
        sys.exit(3)
    if stopped:
        print("Stopped at the subscription's usage limit. Run the same command again later.")
        sys.exit(2)


if __name__ == "__main__":
    main()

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
import random
import re
import shutil
import subprocess
import sys
import threading
import time
from pathlib import Path

import fetch
import llm

HERE = Path(__file__).resolve().parent
BENCH = HERE.parent
ORGANUM = "https://github.com/organum-lean/Organum"
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
SUBMITTER = "organum-reader"
LEAN_ERRORS = 12000                       # characters of Lean output sent back to the model
LOCK = threading.Lock()                   # one build at a time in the library checkout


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
    """(label, text for the prompt, names declared beyond Core). The label is the tag, plus a
    hash of every file beyond Core when there are any."""
    files = sorted((lib / "Organum").glob("*.lean"))
    extra = [f for f in files if f.name != "Core.lean"]
    label = tag + ("+" + sha(b"".join(f.read_bytes() for f in extra))[:12] if extra else "")
    text = "\n\n".join(f"### Organum/{f.name}\n```lean\n{f.read_text()}\n```" for f in files)
    names = {e["name"].rsplit(".", 1)[-1] for e in entries(lib, ["Organum." + f.stem for f in extra]) if "name" in e} \
        if extra else set()
    return label, text, names


def grow(cfg, lib, key, final):
    """--grow: an accepted file joins the library, so the next paper reads its words."""
    with LOCK:
        (lib / "Organum" / f"{key}.lean").write_text(final)
        rc, out = run(["lake", "build"], lib)
        if rc:      # cannot happen after build() passed; stop rather than read on a broken library
            raise RuntimeError(f"library does not build after adding {key}: {out[-2000:]}")
        (cfg["data"] / "accepted").mkdir(exist_ok=True)
        (cfg["data"] / "accepted" / f"{key}.lean").write_text(final)
        label, text, names = describe(lib, cfg["library"])
        cfg["reader_prompt"] = f"{cfg['rules']}\n## The library (Organum {label})\n\n{text}\n"
        cfg["library_names"] = names


def entries(lib, modules):
    rc, out = run(["lake", "env", "lean", "--run", "scripts/Entries.lean", *modules], lib)
    if rc:
        raise RuntimeError(out)
    return [json.loads(l) for l in out.splitlines() if l.startswith("{")]


def build(lib, key, lean, claim_wanted):
    """Build one file as Organum's CI would. Returns (ok, errors, final text, facts)."""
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
            if claim_wanted and (not claim or claim["kind"] != "claim"):
                problems.append(f"no theorem named {key}_claim")
            for e in es:
                extra = set(e.get("axioms", [])) - STANDARD_AXIOMS
                if extra:
                    problems.append(f"{e['name']} uses axioms {sorted(extra)}")
            if problems:
                return False, "\n".join(problems), named, {}
            kinds = {}
            for e in es:
                kinds[e["kind"]] = kinds.get(e["kind"], 0) + 1
            return True, "", named, {"kinds": kinds, "certificate": claim and {"axioms": claim["axioms"],
                                                                               "records": claim["records"]}}
        finally:
            path.unlink(missing_ok=True)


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

    def ask(self, name, model, system, turns):
        """A saved reply is never asked again."""
        f = self.dir / f"{name}.json"
        if f.exists():
            r = json.loads(f.read_text())
        else:
            t0 = time.time()
            text, usage = self.cfg["llm"].call(model, system, turns)
            r = {"model": model, "text": text, "usage": usage, "usd": llm.usd(model, usage),
                 "seconds": round(time.time() - t0)}
            f.write_text(json.dumps(r, indent=1))
        self.calls.append({"name": name, "usd": r["usd"], "usage": r["usage"]})
        return r["text"]

    def done(self, **result):
        result.update(id=self.p["id"], key=self.key, calls=self.calls,
                      usd=round(sum(c["usd"] for c in self.calls), 4))
        (self.dir / "result.json").write_text(json.dumps(result, indent=1))
        return result

    def go(self):
        try:
            return self.read()
        except llm.Refused as e:
            return self.done(status="refused", reason=str(e))

    def read(self):
        cfg = self.cfg
        tf = self.dir / "text.txt"
        if not tf.exists():
            if self.p.get("text_path"):                 # a seed source, fetched by seeds.py
                text, info = Path(self.p["text_path"]).read_text(), self.p.get("source", {})
            else:
                text, info = fetch.fetch_paper(self.p, cfg["data"] / "lake")
            (self.dir / "source.json").write_text(json.dumps(info, indent=1))
            if text is None:
                return self.done(status="unretrievable", reason=info["reason"])
            tf.write_text(text)
        text = tf.read_text()
        digest = sha(text.encode())
        (cfg["data"] / "lake" / digest).write_text(text)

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

        intake = (f"/-- how this file came in. -/\ndef {self.key}_intake : Intake :=\n"
                  f"  {{ source := \"sha256:{digest}\", entered := \"{cfg['entered']}\",\n"
                  f"    route := \"{cfg['route_id']}\", submitter := \"{SUBMITTER}\" }}")
        user = (f"## The paper\n\n{text}\n\n## The claim\n\n{claim}\n\n## The file\n\n"
                f"Write `Organum/{self.key}.lean`. Its intake, to include exactly:\n\n```lean\n{intake}\n```\n\n"
                f"Name the claim's theorem `{self.key}_claim`.")
        turns = [{"role": "user", "content": user}]
        status, errors = "failed", ""
        for k in range(1, cfg["tries"] + 1):
            reply = self.ask(f"reader{k}", cfg["model"], cfg["reader_prompt"], turns)
            leans = llm.blocks(reply, "lean")
            try:
                meta = llm.parse_json(reply)
            except ValueError:
                meta = {}
            if meta.get("claim") == "not stated" and not leans:
                return self.done(status="not stated", claim=claim, tries=k, why=meta.get("why_not_stated"))
            if not leans:
                errors = "Your reply has no ```lean block."
            elif intake not in leans[-1]:
                errors = "The file does not include the intake exactly as given."
            else:
                ok, errors, final, facts = build(self.lib, self.key, leans[-1], meta.get("claim") != "not stated")
                if ok:
                    (self.dir / f"{self.key}.lean").write_text(final)
                    words = set(re.findall(r"[A-Za-z_][\w.']*", final))
                    reused = sorted(n for n in cfg["library_names"] if n in words and not n.endswith("_intake"))
                    if cfg["grow"]:
                        grow(cfg, self.lib, self.key, final)
                    return self.done(status=meta.get("claim", "proved"), claim=claim, tries=k, meta=meta,
                                     reused_words=reused, **facts)
            (self.dir / f"errors{k}.txt").write_text(errors)
            turns = turns + [{"role": "assistant", "content": reply},
                             {"role": "user", "content": "The file was not accepted:\n\n" + errors[:LEAN_ERRORS]
                              + "\n\nReply again with the whole corrected file and the JSON, as before."}]
        return self.done(status=status, claim=claim, tries=cfg["tries"], last_errors=errors[:LEAN_ERRORS])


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


def frozen_guard(setup, env):
    """--real only with the setup in benchmarks/frozen.json, from a clean checkout."""
    f = BENCH / "frozen.json"
    if not f.exists():
        sys.exit("--real: benchmarks/frozen.json does not exist yet (the pre-registration is not locked)")
    frozen = json.load(open(f))
    diff = {k: (v, setup.get(k)) for k, v in frozen.items() if setup.get(k) != v}
    if diff:
        sys.exit(f"--real: setup differs from benchmarks/frozen.json (frozen, now): {diff}")
    if env["code_dirty"]:
        sys.exit("--real: the checkout has uncommitted changes")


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


def environment(lib, client):
    """What this launch ran on: recorded for every session of a run."""
    return {"started": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
            "code_commit": version(["git", "rev-parse", "HEAD"], HERE),
            "code_dirty": bool(version(["git", "status", "--porcelain", "--", "."], HERE)),
            "client": client, "python": sys.version.split()[0],
            "lean": version(["lake", "env", "lean", "--version"], lib)}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--run", required=True)
    ap.add_argument("--papers", required=True)
    ap.add_argument("--route", choices=["sub", "api"], required=True)
    ap.add_argument("--model", default="claude-opus-5-5")
    ap.add_argument("--tagger-model", default="claude-sonnet-5-5")
    ap.add_argument("--effort", default="high")
    ap.add_argument("--library", default="v0.2.0", help="Organum tag")
    ap.add_argument("--add", help="folder of accepted entry files added to the library (e.g. a seed run's accepted/)")
    ap.add_argument("--seed", type=int, default=0, help="seed of the claim draw")
    ap.add_argument("--tries", type=int, default=3)
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--grow", action="store_true",
                    help="seed run: read in list order, one at a time; each accepted file joins the library "
                         "and is copied to <run>/accepted/ (pass that folder as --add to later runs)")
    ap.add_argument("--only", nargs="*", help="paper ids to read (default: all)")
    ap.add_argument("--real", action="store_true", help="the pre-registered run")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()

    papers = json.load(open(a.papers))["papers"]
    if a.only:
        papers = [p for p in papers if p["id"] in a.only]
    if a.grow and a.real:
        sys.exit("--grow is for seed runs, not the pre-registered run")
    test_guard(a, papers)
    data = Path(a.data) / a.run
    (data / "lake").mkdir(parents=True, exist_ok=True)
    reader_prompt, tagger_prompt = (HERE / "rules.md").read_text(), (HERE / "tagger.md").read_text()
    lib = library(data, a.library, a.add)
    label, lib_text, names = describe(lib, a.library)
    client = llm.LLM(a.route, effort=a.effort)

    # The setup: everything that decides what a read is. A run keeps one setup; frozen.json pins it for the real run.
    setup = {"model": a.model, "tagger_model": a.tagger_model, "route": a.route,
             "call_settings": llm.settings(a.route, a.effort, client.max_tokens),
             "reader_prompt": sha(reader_prompt.encode()), "tagger_prompt": sha(tagger_prompt.encode()),
             "code_sha256": sha(b"".join(f.read_bytes() for f in sorted(HERE.glob("*.py")))),
             "library": a.library, "library_commit": version(["git", "rev-parse", "HEAD"], lib),
             "library_label": label if not a.grow else f"{a.library} (grows)",
             "toolchain": (lib / "lean-toolchain").read_text().strip(), "pypdf": pypdf_version(),
             "add_files": {f.name: sha(f.read_bytes()) for f in sorted(Path(a.add).glob("*.lean"))} if a.add else {},
             "papers_sha256": sha(Path(a.papers).read_bytes()),
             "claim_seed": a.seed, "tries": a.tries, "grow": a.grow, "real": a.real}
    env = {**environment(lib, client.version), "papers_file": str(Path(a.papers).resolve())}
    if a.real:
        frozen_guard(setup, env)
    mf = data / "manifest.json"
    if mf.exists():
        old = json.loads(mf.read_text())
        diff = {k: (old["setup"].get(k), v) for k, v in setup.items() if old["setup"].get(k) != v}
        if diff:
            sys.exit(f"run {a.run} was started with another setup (then, now): {diff}. Use a new --run name.")
        manifest = old
    else:
        manifest = {"setup": setup, "entered": datetime.datetime.now(datetime.timezone.utc).date().isoformat(),
                    "sessions": []}
    manifest["sessions"].append(env)
    mf.write_text(json.dumps(manifest, indent=1))
    entered = manifest["entered"]
    route_id = f"formaliser:{a.model}+{setup['reader_prompt'][:12]}+organum@{label}"
    cfg = {"data": data, "llm": client, "model": a.model, "tagger_model": a.tagger_model,
           "reader_prompt": f"{reader_prompt}\n## The library (Organum {label})\n\n{lib_text}\n",
           "tagger_prompt": tagger_prompt, "seed": a.seed, "tries": a.tries, "entered": entered,
           "route_id": route_id, "library_names": names, "rules": reader_prompt, "library": a.library,
           "grow": a.grow}

    todo = [p for p in papers if not (data / "papers" / key_of(p) / "result.json").exists()]
    print(f"run {a.run}: {len(papers) - len(todo)} done, {len(todo)} to read; route {a.route}; {route_id}", flush=True)
    stopped = False
    with concurrent.futures.ThreadPoolExecutor(1 if a.grow else a.jobs) as ex:
        futs = {ex.submit(Paper(cfg, p, lib).go): p["id"] for p in todo}
        for f in concurrent.futures.as_completed(futs):
            try:
                r = f.result()
                print(f"{r['id']}: {r['status']} (tries {r.get('tries', '-')}, ${r['usd']:.2f})", flush=True)
            except llm.UsageLimit as e:
                stopped = True
                print(f"{futs[f]}: usage limit ({e})", flush=True)
            except Exception as e:      # noqa: BLE001 - one paper's crash must not stop the others
                print(f"{futs[f]}: error {type(e).__name__}: {e}", flush=True)
    if stopped:
        print("Stopped at the subscription's usage limit. Run the same command again later.")
        sys.exit(2)


if __name__ == "__main__":
    main()

"""MAT-READ-7a step 5: the reads. Opus, layer by layer; layer 0 (the 12 sources) left only, the dev layers left then right of each
section back to back, both from the same library; after a layer only left's new words join the library.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run7a.py [layer ...]      (default: every layer not finished)

Resumable: every reply is saved under ~/organum-data/mat-read-7a/replies/ and a saved call is never made again; a section whose
compile/<name>.json exists is not compiled again. A usage limit stops the run (exit 2): run the same command later.
The calls have the harness's sub-route guards. The prompt is spec, format, library (system), then paper (its own block with a
cache mark), then the section, so a layer's calls read the library from the cache."""
import json
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(ROOT / "harness"), str(ROOT / "experiments" / "MAT-READ-5"), str(HERE)]
import prep7a  # noqa: E402
import run6b  # noqa: E402
from organum_harness import libindex, llm  # noqa: E402

DATA = prep7a.DATA
REPLIES, STATE, FILES = DATA / "replies", DATA / "compile", DATA / "lean"
MAX_OUT = "128000"
WORK = libindex.Work(prep7a.FROZEN, DATA / "work")
for m_ in json.loads((prep7a.M5 / "6b" / "l0.json").read_text())["why_module"]:
    for s_ in (".lean", ".olean"):
        (WORK.work / "Reading" / f"{m_}{s_}").unlink(missing_ok=True)

# run6b's walk, with entity and data-block declarations as roots too, and their names said apart.
WORDS = run6b.WORDS.replace(
    "let isUnit ← forallTelescope d.type fun _ b => return b.isConstOf ``Organum.U\n      if isUnit then roots := roots.push n",
    "let isUnit ← forallTelescope d.type fun _ b => return b.isConstOf ``Organum.U\n"
    "      let isEnt ← forallTelescope d.type fun _ b => do\n"
    "        let f := (← whnfR b).getAppFn\n"
    "        return f.isConstOf ``Organum.Entity || f.isConstOf ``Organum.DataBlock\n"
    "      if isEnt then logInfo m!\"@@ENT {n}@@\"\n"
    "      if isUnit || isEnt then roots := roots.push n")
assert WORDS != run6b.WORDS

EARLIER = ("## Declared earlier in this read\n\nNew words written while formalising earlier sections, and the entities and data blocks "
           "of this paper declared in them. They are now part of the library: `import Reading.All6b` gives them, so use them and do "
           "not define or declare them again.\n\n```lean\n%s\n```\n\n")
LAYER_WORDS = ("\n\n## Words added by earlier layers\n\nWords written while formalising earlier papers. They are part of the library: "
               "`import Reading.All6b` gives them, so use them and do not define them again.\n\n```lean\n%s\n```")


def with_words(lean: str, mods: list) -> str:
    return run6b.with_words(lean, mods)


def compile_(lean: str, mods: list) -> tuple[bool, str]:
    """The file as compiled, with the check that nothing is assumed silently."""
    if not lean.strip():
        return False, "no lean block in the reply"
    return WORK.check("import OrganumTest.ClaimCheck\n" + with_words(lean, mods) + "\n#check_claims\n", timeout=1800)


# ---- calls
def call(name: str, model: str, system: str, paper: str | None, user: str) -> dict:
    f = REPLIES / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    if llm.STOP.is_set():
        raise llm.UsageLimit("stopped by an earlier limit")
    content = ([{"type": "text", "text": paper, "cache_control": {"type": "ephemeral", "ttl": "1h"}}] if paper else []) + \
        [{"type": "text", "text": user}]
    msg = json.dumps({"type": "user", "message": {"role": "user", "content": content}}) + "\n"
    env = llm.child_env({"CLAUDE_CODE_MAX_OUTPUT_TOKENS": MAX_OUT})
    for attempt in (1, 2):
        with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
            sf = Path(sd) / "system.txt"
            sf.write_text(llm.SUB_SYSTEM + "\n\n" + system)
            cmd = llm.sub_command(model, str(sf))
            cmd[cmd.index("--output-format") + 1] = "stream-json"
            cmd += ["--input-format", "stream-json", "--verbose"]
            llm._log_command_once(cmd)
            t = time.time()
            try:
                r = subprocess.run(cmd, input=msg, cwd=d, env=env, capture_output=True, text=True, timeout=3600)
            except subprocess.TimeoutExpired:
                log(f"{name} attempt {attempt}: timed out")
                continue
        lines = [json.loads(x) for x in r.stdout.splitlines() if x.startswith("{")]
        j = next((x for x in lines if x.get("type") == "result"), None)
        text = str((j or {}).get("result") or "")
        bad = j is None or j.get("is_error") or not text
        said = text[:400] if not bad else (json.dumps(j)[:900] if j else r.stdout[-900:] + r.stderr[-600:])
        rejected = bad and any(x.get("type") == "rate_limit_event" and (x.get("rate_limit_info") or {}).get("status") == "rejected"
                               for x in lines)
        if rejected or llm.LIMIT.search(said) and (bad or len(text) < 600):
            llm.STOP.set()
            (REPLIES / f"{name}.limit.txt").write_text(said)
            raise llm.UsageLimit(said[:300])
        if bad:
            (REPLIES / f"{name}.failed{attempt}.txt").write_text(r.stdout[-20000:] + "\n--- stderr ---\n" + r.stderr[-5000:])
            log(f"{name} attempt {attempt}: no answer: {said[:200]}")
            continue
        j["seconds"] = round(time.time() - t)
        j["asked_model"] = model
        f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
        u = j.get("usage") or {}
        log(f"{name} {j['seconds']}s stop {j.get('stop_reason')} out {u.get('output_tokens')} write "
            f"{u.get('cache_creation_input_tokens')} read {u.get('cache_read_input_tokens')} ${j.get('total_cost_usd', 0):.2f}")
        return j
    raise RuntimeError(f"{name}: two calls without an answer")


_log = threading.Lock()


def log(s: str):
    with _log:
        print(time.strftime("%H:%M:%S"), s, flush=True)


# ---- words
INSTANCE = re.compile(r"instance(?:\s+[\w'.]+)?\s*:\s*((?:Organum\.)?(?:Subject|Property|Conditions|ObsMethod))\s+([\w'.]+)\s*:=\s*⟨⟩\s*$")


def cut_after(text: str) -> str:
    """A declaration's text without the namespace, instance or section heading lines after it. A line inside a comment does not
    end it (6b's split did: a doc line beginning with `end` or `section` cut the declaration)."""
    mask = re.sub(r"/-.*?-/", lambda m: m[0][:3] + re.sub(r"[^\n]", " ", m[0][3:-2]) + "-/", text, flags=re.S)
    if m := re.search(r"(?m)^(?=(?:namespace|end|section|open|instance)\b|/-!)", mask):
        text = text[:m.start()]
    if text.count("/-") > text.count("-/"):
        text = text[:text.rfind("/-")]
    return text.rstrip()


def with_namespaces(text: str) -> str:
    """`text` with every namespace it opens declared first: a namespace that only the file's records make is not there when its
    words are compiled alone."""
    names = dict.fromkeys(n for ln in re.findall(r"(?m)^open ([\w. ]+)$", text) for n in ln.split() if n not in ("Organum", "scoped"))
    return "".join(f"namespace {n}\nend {n}\n" for n in names) + text


def modules_of(name: str, lean: str, mods: list, paper: str) -> dict:
    """Writes a section's new words to Reading.<name> and its entities and blocks to Reading.<name>E."""
    _, out = WORK.check("import Lean.Elab.Command\n" + with_words(lean, mods) + "\n" + WORDS, timeout=1800)
    want = set(re.findall(r"@@WORD (\S+?)@@", out))
    ents = set(re.findall(r"@@ENT (\S+?)@@", out))
    slots = re.findall(r"@@SLOT (\S+) (\S+?)@@", out)
    lines = lean.splitlines()
    opens = list(dict.fromkeys(ln for ln in lines if re.match(r"open [\w. ]+$", ln)))
    chunks, got = {False: [], True: []}, {False: [], True: []}
    for d in libindex.merge.spans(lean):
        if d["name"] not in want:
            continue
        ns = run6b.namespaces_at(lines, d["start"])
        text = "\n".join(lines[d["start"]:d["end"]]).rstrip()
        text = cut_after(text)
        chunk = "".join(f"namespace {n}\n" for n in ns) + text + "".join(f"\nend {n}" for n in reversed(ns))
        e = d["name"] in ents
        chunks[e].append(chunk + "".join(f"\ninstance : {c} {n} := ⟨⟩" for c, n in slots if n == d["name"]))
        got[e].append(d["name"])
    # a class instance the file declares for a library type (not one of its own words) is carried too, under a name of its own
    inst = []
    for at, ln in enumerate(lines):
        m = INSTANCE.match(ln)
        if m and not any(w == m[2] or w.endswith("." + m[2]) for w in want):
            ns = run6b.namespaces_at(lines, at)
            chunk = ("".join(f"namespace {n}\n" for n in ns) + f"instance i_{name}_{len(inst)} : {m[1]} {m[2]} := ⟨⟩"
                     + "".join(f"\nend {n}" for n in reversed(ns)))
            inst.append((f"instance {m[1]} {'.'.join(ns)} {m[2]}", chunk))
    chunks[False] = [c for _, c in inst] + chunks[False]
    made, here = [], list(mods)
    for e, mod in ((False, name), (True, name + "E")):
        if not chunks[e]:
            continue
        body = with_namespaces("\n".join(opens) + "\n\n" + "\n\n".join(chunks[e]))
        ok, out = WORK.build(mod, "import Organum\nimport Reading.All6b\n" + "".join(f"import Reading.{m}\n" for m in here) + body + "\n")
        if not ok:
            (STATE / f"words_{mod}.failed.txt").write_text(body + "\n---\n" + out)
            log(f"{mod} did not compile; not carried forward")
            continue
        here.append(mod)
        made.append([mod, paper if e else None, f"-- {'entities and blocks' if e else 'words'} of module Reading.{mod}\n{body.strip()}"])
    words = [[n, with_namespaces("\n".join(["section", *opens, c, "end"]))]
             for n, c in zip([k for k, _ in inst] + got[False], chunks[False])]
    return {"made": made, "new_words": got[False], "entities": got[True], "chunks": words}


def section(tag: str, key: str, p: dict, i: int, system: str, paper_block: str, libs: list, carried: list) -> dict:
    """One section of one read: call, compile, one repair, words. Saved; a saved section is returned as it is."""
    name = f"{tag}_{p['id']}_{i:02d}"
    state = STATE / f"{name}.json"
    if state.exists():
        return json.loads(state.read_text())
    mods = libs + [c[0] for c in carried]
    tail = (EARLIER % "\n\n".join(c[2] for c in carried) if carried else "") + run6b.TAIL % p["sections"][i]
    first = call(f"{name}.1", llm.OPUS, system, paper_block, tail)["result"]
    lean = run6b.blocks(first, "lean")
    ok, out = compile_(lean, mods)
    res = {"key": key, "tag": tag, "i": i, "first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-12000:],
           "repaired": None, "mods": mods}
    if not ok:
        user = llm.sub_prompt([{"role": "user", "content": tail}, {"role": "assistant", "content": first},
                               {"role": "user", "content": run6b.REPAIR % out[:30000]}])
        second = call(f"{name}.2", llm.OPUS, system, paper_block, user)["result"]
        lean = run6b.blocks(second, "lean") or lean
        ok, out = compile_(lean, mods)
        res.update(repaired=ok, second_errors=len(re.findall(r": error", out)), second_out=out[-12000:])
    m = re.search(r"@@CLAIMS (\d+)@@", out)
    res.update(ok=ok, claims=int(m[1]) if m else None)
    res.update(modules_of(f"W7{tag}_{p['id']}_{i:02d}", lean, mods, key))
    (FILES / f"{name}.lean").write_text(with_words(lean, mods))
    state.write_text(json.dumps(res, indent=1, ensure_ascii=False))
    log(f"{name} {'ok' if res['first_ok'] else 'repair ok' if res['repaired'] else 'FAILED'} words {len(res['new_words'])} "
        f"entities {len(res['entities'])}")
    return res


def library_of(layer: int) -> tuple[str, list]:
    """The system prompt of a layer's calls, and the word modules of earlier layers."""
    base = (HERE / "spec7a.md").read_text().rstrip() + "\n\n" + prep7a.FORMAT + "\n\n" + (DATA / "library.txt").read_text()
    libs, texts = [], []
    for n in range(layer):
        got = json.loads((DATA / f"layer{n}.json").read_text())
        if got["module"]:
            libs.append(got["module"])
            texts.append(got["text"])
    return base + (LAYER_WORDS % "\n\n".join(texts) if texts else ""), libs


def join(layer: int, papers: dict, libs: list):
    """Left's new words of a layer become one module of the library; a name already taken, or a word that does not compile beside
    the others, is left out."""
    chunks, seen, dropped = [], set(), []
    for key, p in papers.items():
        for i in range(len(p["sections"])):
            for n, c in json.loads((STATE / f"L_{p['id']}_{i:02d}.json").read_text())["chunks"]:
                if n in seen:
                    dropped.append([n, key, "name already taken"])
                else:
                    seen.add(n)
                    chunks.append([n, c if c.startswith("namespace ") else with_namespaces(c), key])
    head = "import Organum\nimport Reading.All6b\n" + "".join(f"import Reading.{m}\n" for m in libs)
    module = f"Lib7_{layer}"
    while chunks:
        text = head + "\n\n".join(c for _, c, _ in chunks) + "\n"
        ok, out = WORK.build(module, text)
        if ok:
            break
        errors = sorted({int(x) for x in re.findall(rf"{module}\.lean:(\d+):\d+: error", out)})
        assert errors, out[-2000:]
        line, bad = head.count("\n"), []                  # every word an error falls in is left out in one go
        for k, (n, c, key) in enumerate(chunks):
            start, line = line, line + c.count("\n") + 2
            if any(start < at <= line for at in errors):
                bad.append(k)
        assert bad, out[-2000:]
        for k in reversed(bad):
            n, _, key = chunks.pop(k)
            dropped.append([n, key, "does not compile beside the others"])
        log(f"{module}: {len(bad)} words failed to compile, {len(chunks)} left")
    (DATA / f"layer{layer}.json").write_text(json.dumps(
        {"module": module if chunks else None, "text": "\n\n".join(c for _, c, _ in chunks), "words": [n for n, _, _ in chunks],
         "dropped": dropped}, indent=1, ensure_ascii=False))
    log(f"layer {layer}: {len(chunks)} words join the library, {len(dropped)} left out")


def cost(prefix_ids: list) -> float:
    return sum(json.loads(f.read_text()).get("total_cost_usd", 0) for f in REPLIES.glob("*.json")
               if f.name.split("_", 1)[1].rsplit("_", 1)[0] in prefix_ids)


def run_layer(layer: int, papers: dict):
    system, libs = library_of(layer)
    (DATA / f"system{layer}.txt").write_text(system)
    tags = ["L"] if layer == 0 else ["L", "R"]
    warm = threading.Event()                          # the first call of a layer writes the library to the cache

    def paper(n_key):
        n, key = n_key
        p = papers[key]
        if n and not warm.is_set():
            warm.wait(240)
        head = f"## The paper ({'arXiv ' if p['kind'] == 'dev' else 'source '}{key})\n\n<paper>\n{p['text']}\n</paper>\n"
        carried = {t: [] for t in tags}
        for i in range(len(p["sections"])):
            for t in tags:
                res = section(t, key, p, i, system, head, libs, carried[t])
                carried[t] += res["made"]
                warm.set()

    order = sorted(papers, key=lambda k: -len(papers[k]["sections"]))        # the longest first
    with ThreadPoolExecutor(6) as ex:
        jobs = {k: ex.submit(paper, (n, k)) for n, k in enumerate(order)}
    failed = {k: f.exception() for k, f in jobs.items() if f.exception()}
    for k, e in failed.items():
        log(f"{k} stopped: {type(e).__name__}: {str(e)[:300]}")
    spent = cost([p["id"] for p in papers.values()])
    log(f"layer {layer}: ${spent:.2f} imputed so far for its saved calls")
    if failed:
        sys.exit(2)
    join(layer, papers, libs)


def main(layers: list):
    for d in (REPLIES, STATE, FILES):
        d.mkdir(parents=True, exist_ok=True)
    llm.SUB_LOG["path"] = str(DATA / "sub_command.log")
    allp = json.loads((DATA / "papers.json").read_text())
    for layer in layers or sorted({p["layer"] for p in allp.values()}):
        if (DATA / f"layer{layer}.json").exists():
            continue
        run_layer(layer, {k: p for k, p in allp.items() if p["layer"] == layer})


if __name__ == "__main__":
    if os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("7a runs on the subscription route only (ORG_ROUTE=sub)")
    main([int(a) for a in sys.argv[1:]])

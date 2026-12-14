"""MAT-READ-6b step 4: two reads by Opus and two by Sonnet of the eight sections from L0; compile, one repair call on errors.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run6b.py run [O1 S1 ...]     the calls (subscription only)
The calls have the harness's sub-route guards (llm.sub_command). Every reply is saved in ~/organum-data/mat-read-5/6b/replies/ and
a saved call is never made again. Within a read the sections go in order; each sees the new words (types and units, not records)
of the read's earlier sections. Reads never see each other's words."""
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import libindex, llm  # noqa: E402

DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6b"
REPLIES = OUT / "replies"
FROZEN = DATA.parent / "mat-read-1d" / "frozen"
MODELS = {"O": llm.OPUS, "S": llm.SONNET}
READS = ["O1", "O2", "S1", "S2"]
MAX_OUT = "128000"
REPAIR = ("The file did not compile. The compiler said:\n```\n%s\n```\nReply with the whole corrected file in a ```lean block; "
          "repeat the ```json block only if it changes.")
TAIL = ("## The section to formalise\n\nFormalise this section of the paper above. Its text, from its heading to the next:\n\n"
        "<section>\n%s\n</section>\n")
EARLIER = ("## New words defined earlier in this read\n\nWords written while formalising earlier sections. They are now part of the "
           "library: `import Reading.All6b` gives them, so use them and do not define them again.\n\n```lean\n%s\n```\n\n")

WORK = libindex.Work(FROZEN, OUT / "work")
for m_ in json.loads((OUT / "l0.json").read_text())["why_module"]:       # Work() links every frozen file again; L0 has not these
    for s_ in (".lean", ".olean"):
        (WORK.work / "Reading" / f"{m_}{s_}").unlink(missing_ok=True)

# The file's own type and unit declarations, what they need from the same file, and the slots each type fills.
WORDS = r'''
open Lean Meta Elab Command in
run_cmd liftTermElabM do
  let env ← getEnv
  let locals : NameSet := env.constants.map₂.toList.foldl (fun s (n, _) => s.insert n) {}
  let mut roots : Array Name := #[]
  for (n, ci) in env.constants.map₂.toList do
    if n.isInternalDetail then continue
    match ci with
    | .inductInfo _ => roots := roots.push n
    | .defnInfo d =>
      let isUnit ← forallTelescope d.type fun _ b => return b.isConstOf ``Organum.U
      if isUnit then roots := roots.push n
    | _ => pure ()
  let mut todo := roots.toList
  let mut seen : NameSet := {}
  while !todo.isEmpty do
    let n := todo.head!
    todo := todo.tail!
    if seen.contains n || !locals.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | continue
    let mut used := ci.type.getUsedConstants
    if let some v := ci.value? then used := used ++ v.getUsedConstants
    if let .inductInfo i := ci then
      for (m, _) in env.constants.map₂.toList do       -- a field's default value is its own constant
        if n.isPrefixOf m && (m.toString.endsWith "_default" || m.toString.endsWith "_autoParam") then
          used := used.push m
          used := used ++ ((env.find? m).get!.value?.map (·.getUsedConstants)).getD #[]
      for c in i.ctors do
        used := used ++ (env.find? c).get!.type.getUsedConstants
    todo := used.toList ++ todo
  for n in seen.toList do
    logInfo m!"@@WORD {n}@@"
  for n in roots do
    if let some (.inductInfo i) := env.find? n then
      if i.numParams == 0 then
        for cls in [``Organum.Subject, ``Organum.Property, ``Organum.Conditions, ``Organum.ObsMethod] do
          try
            let t ← mkAppM cls #[mkConst n]
            if (← synthInstance? t).isSome then logInfo m!"@@SLOT {cls} {n}@@"
          catch _ => pure ()
'''


def blocks(text: str, lang: str) -> str:
    found = re.findall(r"^```" + lang + r"[^\n]*\n(.*?)^```", text, re.S | re.M)
    return max(found, key=len) if found else ""


def call(name: str, model: str, head: str, user: str) -> dict:
    f = REPLIES / f"{name}.json"
    if f.exists():
        return json.loads(f.read_text())
    env = llm.child_env({"CLAUDE_CODE_MAX_OUTPUT_TOKENS": MAX_OUT})
    with tempfile.TemporaryDirectory() as d, tempfile.TemporaryDirectory() as sd:
        system = Path(sd) / "system.txt"
        system.write_text(llm.SUB_SYSTEM + "\n\n" + head)
        cmd = llm.sub_command(model, str(system))
        llm._log_command_once(cmd)
        t = time.time()
        r = subprocess.run(cmd, input=user, cwd=d, env=env, capture_output=True, text=True, timeout=3600)
    try:
        j = json.loads(r.stdout)
    except ValueError:
        (REPLIES / f"{name}.failed.txt").write_text(r.stdout + "\n--- stderr ---\n" + r.stderr)
        raise RuntimeError(f"STOPPED {name}: no JSON reply (exit {r.returncode}): {(r.stderr or r.stdout)[:600]}")
    j["seconds"] = round(time.time() - t)
    if j.get("is_error") or not j.get("result"):
        (REPLIES / f"{name}.failed.txt").write_text(json.dumps(j, indent=1))
        raise RuntimeError(f"STOPPED {name}: {json.dumps(j)[:900]}")
    f.write_text(json.dumps(j, ensure_ascii=False, indent=1))
    u = j.get("usage") or {}
    print(name, f"done in {j['seconds']}s; stop {j.get('stop_reason')}; out {u.get('output_tokens')} write {u.get('cache_creation_input_tokens')} "
          f"read {u.get('cache_read_input_tokens')} ${j.get('total_cost_usd', 0):.2f}", flush=True)
    return j


def with_words(lean: str, mods: list[str]) -> str:
    """The reply's file as compiled: its `import Reading.All6b` followed by the read's earlier word modules."""
    extra = "".join(f"import Reading.{m}\n" for m in mods)
    imports = [ln for ln in lean.splitlines() if ln.startswith("import ")]
    body = "\n".join(ln for ln in lean.splitlines() if not ln.startswith("import "))
    return "".join(ln + "\n" for ln in dict.fromkeys(["import Reading.All6b", *imports])) + extra + body


def compile_(lean: str, mods: list[str]) -> tuple[bool, str]:
    if not lean.strip():
        return False, "no lean block in the reply"
    return WORK.check(with_words(lean, mods), timeout=1800)


def namespaces_at(lines: list[str], at: int) -> list[str]:
    stack = []
    code = re.sub(r"/-.*?-/", lambda m: "\n" * m.group(0).count("\n"), "\n".join(lines[:at]), flags=re.S).split("\n")
    for ln in code:
        if m := re.match(r"(namespace|section)\b\s*(\S*)", ln):
            stack.append((m.group(1), m.group(2)))
        elif re.match(r"end\b", ln) and stack:
            stack.pop()
    return [n for kind, n in stack if kind == "namespace"]


def words_module(name: str, lean: str, mods: list[str]) -> tuple[str | None, list[str], str]:
    """Writes Reading.<name> holding the new words of a section's file. (module or None, the words' names, the text shown)."""
    src = "import Lean.Elab.Command\n" + with_words(lean, mods) + "\n" + WORDS
    _, out = WORK.check(src, timeout=1800)
    want = set(re.findall(r"@@WORD (\S+?)@@", out))
    slots = re.findall(r"@@SLOT (\S+) (\S+?)@@", out)
    lines = lean.splitlines()
    chunks, got = [], []
    for d in libindex.merge.spans(lean):
        if d["name"] not in want:
            continue
        ns = namespaces_at(lines, d["start"])
        text = "\n".join(lines[d["start"]:d["end"]]).rstrip()
        text = re.split(r"(?m)^(?=(?:namespace|end|section|open|instance)\b|/-!)", text)[0].rstrip()
        chunk = "".join(f"namespace {n}\n" for n in ns) + text + "".join(f"\nend {n}" for n in reversed(ns))
        # a type's slot instances go straight after it: a later word may already need them
        chunks.append(chunk + "".join(f"\ninstance : {c} {n} := ⟨⟩" for c, n in slots if n == d["name"]))
        got.append(d["name"])
    if not chunks:
        return None, [], ""
    opens = [ln for ln in lines if re.match(r"open [\w. ]+$", ln)]
    body = "\n".join(dict.fromkeys(opens)) + "\n\n" + "\n\n".join(chunks)
    text = "import Organum\nimport Reading.All6b\n" + "".join(f"import Reading.{m}\n" for m in mods) + body + "\n"
    ok, log = WORK.build(name, text)
    if not ok:
        (OUT / f"words_{name}.failed.txt").write_text(text + "\n---\n" + log)
        print(name, "word module did not compile; its words are not carried forward", flush=True)
        return None, got, ""
    return name, got, f"-- words of module Reading.{name}\n{body.strip()}"


def read(tag: str, prompts: list[dict]):
    model = MODELS[tag[0]]
    mods, shown = [], []
    for n, x in enumerate(prompts):
        name = f"{tag}_{x['key']}"
        tail = (EARLIER % "\n\n".join(shown) if shown else "") + TAIL % x["section"]
        first = call(f"{name}.1", model, x["head"], tail)["result"]
        lean = blocks(first, "lean")
        ok, out = compile_(lean, mods)
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-20000:], "repaired": None,
               "earlier_modules": list(mods)}
        if not ok:
            user = llm.sub_prompt([{"role": "user", "content": tail}, {"role": "assistant", "content": first},
                                   {"role": "user", "content": REPAIR % out[:30000]}])
            second = call(f"{name}.2", model, x["head"], user)["result"]
            lean = blocks(second, "lean") or lean
            ok2, out2 = compile_(lean, mods)
            res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-20000:])
        mod, words, text = words_module(f"R{tag}_{n}", lean, mods)
        res.update(new_words=words, word_module=mod)
        if mod:
            mods.append(mod)
            shown.append(text)
        (OUT / f"compile_{name}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        (OUT / f"{name}.lean").write_text(with_words(lean, res["earlier_modules"]))
        print(name, "compile:", "ok" if res["first_ok"] else f"failed ({res['first_errors']} errors), repair " + ("ok" if res["repaired"] else "failed"),
              "| new words", len(words), flush=True)


def run(tags: list[str]):
    REPLIES.mkdir(parents=True, exist_ok=True)
    llm.SUB_LOG["path"] = str(OUT / "sub_command.log")
    prompts = json.loads((OUT / "prompts.json").read_text())
    with ThreadPoolExecutor(len(tags)) as ex:
        jobs = {t: ex.submit(read, t, prompts) for t in tags}
    failed = {t: f.exception() for t, f in jobs.items() if f.exception()}
    for t, e in failed.items():
        print(t, repr(e)[:1500])
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    if sys.argv[1:2] != ["run"]:
        sys.exit(__doc__)
    if os.environ.get("ORG_ROUTE") != "sub":
        sys.exit("6b runs on the subscription route only (ORG_ROUTE=sub)")
    run(sys.argv[2:] or READS)

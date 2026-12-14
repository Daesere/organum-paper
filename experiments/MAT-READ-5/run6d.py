"""MAT-READ-6d step 4: two reads by Opus (R1, R2) of 6b's eight sections from L0; compile, one repair call on errors.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u run6d.py run [R1 R2]     the calls (subscription only)
The calls, the compile and the repair are run6b's. What differs: within a read a section also sees the entities declared by the
earlier sections of the same paper (new words carry across both papers, as in 6b). Reads never see each other's words or entities."""
import json
import os
import re
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import run6b
from organum_harness import libindex, llm

DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6d"
READS = ["R1", "R2"]

# 6b's work folder holds L0 compiled; take it without 6b's own word modules.
if not (OUT / "work").exists():
    shutil.copytree(DATA / "6b" / "work", OUT / "work", symlinks=True, ignore=shutil.ignore_patterns("RO[12]_*", "RS[12]_*"))
run6b.OUT, run6b.REPLIES = OUT, OUT / "replies"
run6b.WORK = WORK = libindex.Work(run6b.FROZEN, OUT / "work")
for m_ in json.loads((DATA / "6b" / "l0.json").read_text())["why_module"]:
    for s_ in (".lean", ".olean"):
        (WORK.work / "Reading" / f"{m_}{s_}").unlink(missing_ok=True)

EARLIER = ("## Declared earlier in this read\n\nNew words written while formalising earlier sections, and the entities of this paper "
           "declared in them. They are now part of the library: `import Reading.All6b` gives them, so use them and do not define or "
           "declare them again.\n\n```lean\n%s\n```\n\n")

# run6b's walk, with entity declarations as roots too, and their names said apart.
WORDS = run6b.WORDS.replace(
    "let isUnit ← forallTelescope d.type fun _ b => return b.isConstOf ``Organum.U\n      if isUnit then roots := roots.push n",
    "let isUnit ← forallTelescope d.type fun _ b => return b.isConstOf ``Organum.U\n"
    "      let isEnt ← forallTelescope d.type fun _ b => return (← whnfR b).getAppFn.isConstOf ``Organum.Entity\n"
    "      if isEnt then logInfo m!\"@@ENT {n}@@\"\n"
    "      if isUnit || isEnt then roots := roots.push n")
assert WORDS != run6b.WORDS


def modules_of(name: str, lean: str, mods: list[str], paper: str) -> tuple[list, list, list]:
    """Writes the section's new words to Reading.<name> and its entities to Reading.<name>E.
    ([(module, paper or None, text shown)], the new words' names, the entities' names)."""
    src = "import Lean.Elab.Command\n" + run6b.with_words(lean, mods) + "\n" + WORDS
    _, out = WORK.check(src, timeout=1800)
    want = set(re.findall(r"@@WORD (\S+?)@@", out))
    ents = set(re.findall(r"@@ENT (\S+?)@@", out))
    slots = re.findall(r"@@SLOT (\S+) (\S+?)@@", out)
    lines = lean.splitlines()
    chunks, got = {False: [], True: []}, {False: [], True: []}
    for d in libindex.merge.spans(lean):
        if d["name"] not in want:
            continue
        ns = run6b.namespaces_at(lines, d["start"])
        text = "\n".join(lines[d["start"]:d["end"]]).rstrip()
        text = re.split(r"(?m)^(?=(?:namespace|end|section|open|instance)\b|/-!)", text)[0].rstrip()
        chunk = "".join(f"namespace {n}\n" for n in ns) + text + "".join(f"\nend {n}" for n in reversed(ns))
        e = d["name"] in ents
        chunks[e].append(chunk + "".join(f"\ninstance : {c} {n} := ⟨⟩" for c, n in slots if n == d["name"]))
        got[e].append(d["name"])
    opens = [ln for ln in lines if re.match(r"open [\w. ]+$", ln)]
    made, here = [], list(mods)
    for e, mod in ((False, name), (True, name + "E")):
        if not chunks[e]:
            continue
        body = "\n".join(dict.fromkeys(opens)) + "\n\n" + "\n\n".join(chunks[e])
        text = "import Organum\nimport Reading.All6b\n" + "".join(f"import Reading.{m}\n" for m in here) + body + "\n"
        ok, log = WORK.build(mod, text)
        if not ok:
            (OUT / f"words_{mod}.failed.txt").write_text(text + "\n---\n" + log)
            print(mod, "did not compile; not carried forward", flush=True)
            continue
        here.append(mod)
        made.append((mod, paper if e else None, f"-- {'entities' if e else 'words'} of module Reading.{mod}\n{body.strip()}"))
    return made, got[False], got[True]


def read(tag: str, prompts: list[dict]):
    carried = []                                                   # (module, paper or None, text)
    for n, x in enumerate(prompts):
        name = f"{tag}_{x['key']}"
        seen = [c for c in carried if c[1] in (None, x["paper"])]
        mods = [c[0] for c in seen]
        tail = (EARLIER % "\n\n".join(c[2] for c in seen) if seen else "") + run6b.TAIL % x["section"]
        first = run6b.call(f"{name}.1", llm.OPUS, x["head"], tail)["result"]
        lean = run6b.blocks(first, "lean")
        ok, out = run6b.compile_(lean, mods)
        res = {"first_ok": ok, "first_errors": len(re.findall(r": error", out)), "first_out": out[-20000:], "repaired": None,
               "earlier_modules": mods}
        if not ok:
            user = llm.sub_prompt([{"role": "user", "content": tail}, {"role": "assistant", "content": first},
                                   {"role": "user", "content": run6b.REPAIR % out[:30000]}])
            second = run6b.call(f"{name}.2", llm.OPUS, x["head"], user)["result"]
            lean = run6b.blocks(second, "lean") or lean
            ok2, out2 = run6b.compile_(lean, mods)
            res.update(repaired=ok2, second_errors=len(re.findall(r": error", out2)), second_out=out2[-20000:])
        made, words, entities = modules_of(f"R{tag}_{n}", lean, mods, x["paper"])
        carried += made
        res.update(new_words=words, entities=entities, word_modules=[m for m, _, _ in made])
        (OUT / f"compile_{name}.json").write_text(json.dumps(res, indent=1, ensure_ascii=False))
        (OUT / f"{name}.lean").write_text(run6b.with_words(lean, mods))
        print(name, "compile:", "ok" if ok else f"failed ({res['first_errors']} errors), repair " + ("ok" if res["repaired"] else "failed"),
              "| new words", len(words), "| entities", len(entities), flush=True)


def run(tags: list[str]):
    run6b.REPLIES.mkdir(parents=True, exist_ok=True)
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
        sys.exit("6d runs on the subscription route only (ORG_ROUTE=sub)")
    run(sys.argv[2:] or READS)

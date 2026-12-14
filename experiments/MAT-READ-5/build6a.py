"""MAT-READ-6a steps 1-2, code only: the library Opus's files compile against, the sections, and the prompts. No model call.

  python3 -u build6a.py
Writes to ~/organum-data/mat-read-5/6a/: work/ (Reading.All6a imports every module shown), prompts.json."""
import json
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "harness"))
from organum_harness import latexparse, libindex  # noqa: E402

DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "6a"
FROZEN = DATA.parent / "mat-read-1d" / "frozen"
SRC = DATA.parent / "mat-read-3" / "3p" / "src"
P1, P2 = "2104.10991", "2103.17110"
BENCH = json.loads((HERE / "bench5a.json").read_text())

# (section key, heading as it starts in the source, the drawn numbers in it)
SECTIONS = {
    P1: [("P1-corr", "Correlation functional construction", ["T1r2c2.v1", "T1r3c4.v1"]),
         ("P1-results", "Results and Discussions", ["T2r15c3.v1"]),
         ("P1-solids", "General assessment for solids",
          ["T3r4c5.v1", "T3r8c5.v1", "T3r6c4.v1", "T3r10c2.v2", "T3r14c3.v1", "T3r11c2.v2", "T3r4c4.v1", "T3r16c2.v1",
           "T3r5c4.v1", "T3r11c3.v1", "T3r8c4.v1", "S123.v1"]),
         ("P1-pt", "Transition pressure and structural stability", ["T4r6c4.v1", "T4r6c5.v1"]),
         ("P1-thermo", "General thermochemical assessment", ["T5r14c4.v1"])],
    P2: [("P2-2.1.1", "2.1.1.", ["S157.v1", "S128.v3"]),
         ("P2-2.1.2", "2.1.2.", ["S179.v7"]),
         ("P2-2.3", "2.3 ", ["T2r1c41.v1"]),
         ("P2-2.4", "2.4 ", ["S466.v1", "S475.v20", "S475.v5"])],
}

FORMAT = """## Your reply

Reply with exactly two fenced blocks.

1. A ```lean block: one Lean file holding your new words, records, relations and claims. It is compiled as it is, on its own. `import Reading.All6a` gives the whole library shown below (the core and every word and unit).
2. A ```json block:
{"observations": [{"quote": "<the words of the paper>", "record": "<Lean name>", "fields": {"about": "", "quantity": "", "value": "", "unit": "", "obtained": "", "state": "", "source": ""}}],
 "not_recorded": [{"quote": "", "reason": ""}],
 "ambiguous_in_spec": [""]}
with one entry in "observations" per observation."""


def paper_text(k: str) -> str:
    if k == P2:
        return (DATA.parent / "mat-read-1" / "papers" / f"{k}.txt").read_text()
    main, files = latexparse.source_files(SRC / k)
    tex = latexparse.inline_inputs(latexparse.strip_comments(main.read_text(errors="replace")), main.parent)
    bbl = "\n".join(p.read_text(errors="replace") for p in files if p.suffix.lower() == ".bbl" and p.stem == main.stem)
    return tex + "\n\n% ---- the reference list (.bbl) ----\n" + bbl


def cut(k: str, text: str, heading: str) -> str:
    """From the heading to the next heading of any level."""
    if k == P1:
        marks = list(re.finditer(r"^\\(?:sub)*section\*?\{(.*?)\}", text, re.M))
        ends = [m.start() for m in marks] + [text.index("% ---- the reference list")]
        hit = [m for m in marks if m.group(1).strip().startswith(heading)]
    else:
        marks = list(re.finditer(r"^(?:1\. INTRO|2\.\d(?:\.\d\.)? +[A-Z‘]|3\. LAYERED|Acknowledgements\.|References\.).*$", text, re.M))
        ends = [m.start() for m in marks] + [len(text)]
        hit = [m for m in marks if m.group(0).startswith(heading)]
    assert len(hit) == 1, (k, heading, len(hit))
    return text[hit[0].start():min(e for e in ends if e > hit[0].start())].rstrip()


def records_of(work, module: str) -> set[str]:
    """The index words of one target paper's frozen module that are records or record builders (their type, as Lean gives it, names
    Obs). The index filter looks for "Obs" in the written signature, so records whose type is inferred got through."""
    names = [ln.split(" | ")[1] for ln in BENCH["index"].splitlines() if ln.startswith(f"Reading.{module} | ") and ln.split(" | ")[2].startswith("def")]
    ok, out = work.check(f"import Reading.{module}\nset_option format.width 4000\n" + "".join(f"#check @{n}\n" for n in names))
    assert ok, out[:2000]
    types = out.split("\n")
    assert len([x for x in types if x]) >= len(names), (module, len(names), len(types))
    return {n for n in names for m in re.finditer(rf"^@?{re.escape(n)} : (.*(?:\n  .*)*)", out, re.M) if re.search(r"Obs\b", m.group(1))}


def library() -> tuple[str, str, list[str]]:
    """(core, the rest of the library text, the modules to import), from what 5i built for the same index."""
    work = libindex.Work(FROZEN, OUT / "work")
    five = DATA / "5f" / "layer_work" / "Reading"
    for f in sorted(five.iterdir()):
        if re.match(r"W3[bcd]", f.name) and f.suffix in (".lean", ".olean"):
            dest = work.work / "Reading" / f.name
            if not dest.exists():
                shutil.copy(f.resolve(), dest)
    head = json.loads((DATA / "5i" / "prompts.json").read_text())[0]["prompt"].split("\x1e")[0]
    units = head[head.index("## Unit words"):head.index("## The library index")]
    units = "\n".join(x for x in units.splitlines() if not x.startswith("W3n."))
    index = head[head.index("## The library index"):head.index("## The definition of every")].rstrip()
    defs = head[head.index("## The definition of every"):].rstrip()
    assert index.count("\nReading.") == len(BENCH["index"].splitlines())
    unit_names = {x.split(" | ")[0] for x in units.splitlines() if x.startswith("W3")}
    unit_mods, unit_src = [], []
    for f in sorted((work.work / "Reading").glob("W3*U*.lean")):
        text = f.read_text()
        got = {f"{f.name[:3]}.{n}" for n in re.findall(r"^def (\w+)", text, re.M)}
        got = {f"{ns}.{n}" for ns in re.findall(r"^namespace (\w+)", text, re.M)[:1] for n in re.findall(r"^def (\w+)", text, re.M)}
        if got & unit_names:
            unit_mods.append(f.stem)
            unit_src.append(f"-- {', '.join(sorted(got))}\n" + text[text.index("namespace"):].strip())
            unit_names -= got
    assert not unit_names, ("unit words with no module", sorted(unit_names))
    mods = sorted({m.removeprefix("Reading.") for m in (ln.split(" | ")[0] for ln in BENCH["index"].splitlines())} | set(unit_mods))
    core_files = [HERE.parents[1] / "Organum" / "Core" / f"{n}.lean" for n in
                  ("Unit", "Observation", "Block", "Draw", "Coverage", "CoverageAt", "Likelihood", "Band", "Quantity", "Conditions")]
    core_files += [HERE.parents[1] / "Organum" / "Materials" / f"{n}.lean" for n in ("Units", "Words")]
    core = "## The library's core (Lean)\n\n```lean\n" + "\n\n".join(f"-- file {f.parent.name}/{f.name}\n{f.read_text().rstrip()}" for f in core_files) + "\n```"
    rest = f"{units}\n\n## The unit words' definitions (Lean)\n\n" + "\n\n".join(unit_src) + f"\n\n{index}\n\n{defs}"
    ok, out = work.build("All6a", "import Organum\n" + "".join(f"import Reading.{m}\n" for m in mods))
    assert ok, out[:3000]
    drop = set().union(*(records_of(work, f"P{k.replace('.', '_')}") for k in (P1, P2)))
    kept = [ln for ln in rest.split("\n") if not (ln.startswith("Reading.P") and ln.split(" | ")[1] in drop)]
    rest = "\n".join(kept)
    head_, tail_ = rest[:rest.index("## The definition of every")], rest[rest.index("## The definition of every"):]
    entries = re.split(r"(?m)^(?=-- \S+: write it in full)", tail_)
    rest = head_ + "".join(e for e in entries if not (e.startswith("-- ") and e[3:].split(":")[0] in drop)).rstrip()
    print("records of the target papers left out of the index and definitions:", len(drop), sorted(drop)[:4], "...")
    (OUT / "dropped.json").write_text(json.dumps(sorted(drop)))
    return core, rest, mods


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    spec = (HERE / "task5i.md").read_text().rstrip()
    core, rest, mods = library()
    drawn = json.loads((HERE / "draw5i.json").read_text())["numbers"]
    assert sorted((n["paper"], n["id"]) for n in drawn) == sorted((k, i) for k, ss in SECTIONS.items() for _, _, ids in ss for i in ids)
    prompts = []
    for k, sections in SECTIONS.items():
        text = paper_text(k)
        items = {i["id"]: i for i in json.loads((DATA / "5f" / "read_r1" / f"{k}.json").read_text())["items"]}
        constant = f"{spec}\n\n{FORMAT}\n\n{core}\n\n{rest}\n\n## The paper (arXiv {k})\n\n<paper>\n{text}\n</paper>\n"
        for key, heading, ids in sections:
            part = cut(k, text, heading)
            for i in ids:                                   # the material can bear on the task: each drawn value is in its section
                v = items[i]["values"][0]["text"].lstrip("+-−")
                assert v in part, (key, i, v)
            tail = f"## The section to formalise\n\nFormalise this section of the paper above. Its text, from its heading to the next:\n\n<section>\n{part}\n</section>\n"
            prompts.append({"key": key, "paper": k, "heading": heading, "ids": ids, "section": part, "head": constant, "tail": tail})
            print(key, heading, "| section chars", len(part), "| drawn", len(ids), "| tables", part.count("\\begin{table") if k == P1 else len(re.findall(r"^Table \d\. ", part, re.M)))
        print(k, "constant chars", len(constant), "of which paper", len(text))
    (OUT / "prompts.json").write_text(json.dumps(prompts, ensure_ascii=False))
    print("modules imported", len(mods))


if __name__ == "__main__":
    main()

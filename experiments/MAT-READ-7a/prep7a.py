"""MAT-READ-7a steps 2-3, code only: the spec, the library, the papers' sections and the layer order. No model call.

  python3 -u prep7a.py
Writes spec7a.md here and, under ~/organum-data/mat-read-7a/: papers.json (layer, sections), library.txt, work/ (the library
compiled against this round's core)."""
import json
import re
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "harness"))
from organum_harness import latexparse, libindex  # noqa: E402

DATA = Path.home() / "organum-data" / "mat-read-7a"
M5 = Path.home() / "organum-data" / "mat-read-5"
SOURCES = Path.home() / "organum-data" / "mat-read-1b" / "sources"
FROZEN = M5.parent / "mat-read-1d" / "frozen"
CAP = 12000                                                    # characters of paper text in one call
AFTER_2 = ("Record once per block of data how it was generated (observational, randomized, instrumented, time-ordered, panel, or "
           "computed), how any assignment was made, and the population or sampling frame.")
AFTER_8 = "A claim may rest on premises only if they are named as hypotheses; never assume anything silently."
FORMAT = """## Your reply

Reply with exactly two fenced blocks.

1. A ```lean block: one Lean file holding your new words, records, relations and claims. It is compiled as it is, on its own. `import Reading.All6b` gives the whole library shown below (the core and every word and unit).
2. A ```json block:
{"observations": [{"quote": "<the words of the paper>", "record": "<Lean name>", "fields": {"about": "", "quantity": "", "value": "", "unit": "", "obtained": "", "state": "", "source": ""}}],
 "not_recorded": [{"quote": "", "reason": ""}],
 "ambiguous_in_spec": [""]}
with one entry in "observations" per observation.

The paper's reference list is not given: a reference's key is the citation as the text writes it (the \\cite key, or `ref12` for [12])."""


def spec() -> str:
    lines = (ROOT / "experiments" / "MAT-READ-5" / "task6d.md").read_text().rstrip().split("\n")
    at3 = next(i for i, ln in enumerate(lines) if ln.startswith("3. "))        # after rule 2 and its source sentence
    lines.insert(at3, AFTER_2)
    at9 = next(i for i, ln in enumerate(lines) if ln.startswith("9. "))
    lines.insert(at9, AFTER_8)
    return "\n".join(lines)


def library() -> str:
    head = json.loads((M5 / "6d" / "prompts.json").read_text())[0]["head"]
    lib = head[head.index("## The library's core"):head.index("## The paper (arXiv")].rstrip()
    a, b = lib.index("-- file Core/Entity.lean"), lib.index("-- file Materials/Units.lean")
    new = "".join(f"-- file Core/{n}.lean\n" + (ROOT / "Organum" / "Core" / f"{n}.lean").read_text().rstrip() + "\n\n"
                  for n in ("Provenance", "Claim", "Entity"))
    return lib[:a] + new + lib[b:]


# ---- texts
def pack(pieces: list[str]) -> list[str]:
    """Consecutive pieces joined up to CAP; a piece longer than CAP is cut at paragraph or line ends."""
    small = []
    for p in pieces:
        while len(p) > CAP:
            cut = max(p.rfind("\n\n", CAP // 2, CAP), -1)
            if cut < 0:
                cut = p.rfind("\n", CAP // 2, CAP)
            if cut < 0:
                cut = CAP
            small.append(p[:cut])
            p = p[cut:]
        small.append(p)
    out = []
    for p in small:
        p = p.strip()
        if not p:
            continue
        if out and len(out[-1]) + len(p) + 2 <= CAP:
            out[-1] += "\n\n" + p
        else:
            out.append(p)
    return out


HEADING = re.compile(r"(?m)^(?=(?:\d{1,2}(?:\.\d{1,2})*\.?|[IVX]{1,5}\.)[ \t]+[A-Z][^\n]{2,70}$|(?:[A-Z][A-Z ,\-]{6,60})$)")
REFS = re.compile(r"(?mi)^[ \t]*(?:\d{1,2}\.?[ \t]+|[IVX]+\.[ \t]+)?(?:references(?: and notes)?|bibliography|r e f e r e n c e s)[ \t]*:?[ \t]*$")
ACK = re.compile(r"(?mi)^[ \t]*(?:\d{1,2}\.?[ \t]+|[IVX]+\.[ \t]+)?acknowledge?ments?\b")


def pdf_body(text: str) -> tuple[str, list[str]]:
    """The text without the reference list, acknowledgements and the author block; what was cut, in words."""
    cut = []
    hits = [m for m in REFS.finditer(text) if m.start() > len(text) * 0.5]
    if hits:
        cut.append(f"references from '{hits[-1].group(0).strip()}' ({len(text) - hits[-1].start()} chars)")
        text = text[:hits[-1].start()]
    else:
        starts = [m for m in re.finditer(r"(?m)^[ \t]*(?:\[1\]|1\.)[ \t]+[A-Z]\.", text) if m.start() > len(text) * 0.6]
        if starts:
            cut.append(f"references from the first numbered entry ({len(text) - starts[-1].start()} chars)")
            text = text[:starts[-1].start()]
    if m := ACK.search(text, len(text) // 2):
        next_head = HEADING.search(text, m.end() + 200)
        end = next_head.start() if next_head else len(text)
        cut.append(f"acknowledgements ({end - m.start()} chars)")
        text = text[:m.start()] + text[end:]
    if (m := re.search(r"(?m)^[ \t]*(?:Abstract|ABSTRACT)\b", text[:4000])) and m.start() > 200:
        first = text.split("\n")
        title = "\n".join(first[:3])
        cut.append(f"author block ({m.start() - len(title)} chars)")
        text = title + "\n" + text[m.start():]
    return text.strip(), cut


def tex_body(folder: Path) -> tuple[str, list[str]] | None:
    main, _ = latexparse.source_files(folder)
    if main is None:
        return None
    tex = latexparse.inline_inputs(latexparse.strip_comments(main.read_text(errors="replace")), main.parent)
    tex, macros = latexparse.take_macros(tex)
    tex = latexparse.expand_macros(tex, macros)
    if r"\begin{document}" not in tex:
        return None
    title = re.search(r"\\title(?:\[[^\]]*\])?\s*\{", tex)
    title = latexparse.group(tex, title.end() - 1)[0] if title else ""
    body = tex.split(r"\begin{document}", 1)[1].split(r"\end{document}")[0]
    cut = []
    abstract = re.search(r"\\begin\{abstract\}.*?\\end\{abstract\}|\\abstract\s*\{", body, re.S)
    if abstract:
        a = abstract.group(0) if abstract.group(0).startswith(r"\begin") else \
            r"\abstract{" + (latexparse.group(body, abstract.end() - 1)[0] or "") + "}"
        rest = body[:abstract.start()] + body[abstract.end():]
    else:
        a, rest = "", body
    # the front matter: authors, affiliations, dates
    for cmd in ("author", "affiliation", "address", "email", "thanks", "date", "altaffiliation", "institute"):
        while m := re.search(rf"\\{cmd}\*?(?:\[[^\]]*\])?\s*\{{", rest):
            _, end = latexparse.group(rest, m.end() - 1)
            end = end if end > m.end() else m.end()
            rest = rest[:m.start()] + rest[end:]
    for pat, name in ((r"\\begin\{thebibliography\}.*?\\end\{thebibliography\}", "bibliography"), (r"\\bibliography\s*\{[^}]*\}", "bibliography"),
                      (r"\\begin\{acknowledge?ments?\}.*?\\end\{acknowledge?ments?\}", "acknowledgements"),
                      (r"\\(?:sub)*section\*?\s*\{\s*Acknowledge?ments?[^}]*\}.*?(?=\\(?:sub)*section|\\appendix|\Z)", "acknowledgements"),
                      (r"\\acknowledge?ments?\b.*?(?=\\(?:sub)*section|\\appendix|\n\s*\n\s*\n|\Z)", "acknowledgements")):
        rest, n = re.subn(pat, "", rest, flags=re.S)
        if n:
            cut.append(name)
    text = (f"\\title{{{title}}}\n" if title else "") + a + "\n" + rest
    return re.sub(r"\n\s*\n\s*\n+", "\n\n", text).strip(), cut


def paper(key: str, kind: str) -> dict:
    if kind == "source":
        text, cut = pdf_body((SOURCES / f"{key}.txt").read_text())
        return {"form": "pdf", "text": text, "cut": cut, "sections": pack(HEADING.split(text))}
    d = DATA / "papers" / key
    got = tex_body(d / "src")
    plain = pdf_body((d / "pdf.txt").read_text())[0]
    if got and len(got[0]) > 0.7 * len(plain):        # else the main file found is not the paper (1009.3412: the supplement)
        text, cut = got
        return {"form": "tex", "text": text, "cut": cut,
                "sections": pack(re.split(r"(?m)(?=^\\(?:sub)*section\*?\s*\{)", text))}
    text, cut = pdf_body((d / "pdf.txt").read_text())
    return {"form": "pdf", "text": text, "cut": cut, "sections": pack(HEADING.split(text))}


def norm(s: str) -> str:
    return re.sub(r"[^a-z0-9]", "", s.lower())


def cites(keys: list[str], dois: dict) -> dict:
    """Which dev paper's text names which other one: by arXiv id, DOI, or a run of the other's title words."""
    pdf = {k: (DATA / "papers" / k / "pdf.txt").read_text() for k in keys}
    titles = {}
    for k in keys:
        lines = [ln.strip() for ln in pdf[k].split("\n") if ln.strip() and not ln.startswith("arXiv:") and ln.strip() != "1"]
        titles[k] = norm(" ".join(lines[:2]))[:45]
    out = {}
    for a in keys:
        flat = norm(pdf[a])
        out[a] = [b for b in keys if b != a and (norm(b) in flat and len(norm(b)) > 7 or norm(dois[b]) in flat or titles[b][:30] in flat)]
    return out, titles


def main():
    DATA.mkdir(parents=True, exist_ok=True)
    (HERE / "spec7a.md").write_text(spec() + "\n")
    lib = library()
    (DATA / "library.txt").write_text(lib)

    rows = [ln.split("\t") for ln in (ROOT / "experiments" / "MAT-READ-4" / "ning_dev.tsv").read_text().split("\n")[1:] if ln]
    dois = {r[2]: r[1] for r in rows}
    dev = sorted(dois)                                          # arXiv ids of the new scheme sort by date
    cited, titles = cites(dev, dois)
    layers, placed = [], set()
    while len(placed) < len(dev):
        layer = [k for k in dev if k not in placed and set(cited[k]) <= placed][:5]
        assert layer, ("citation cycle", cited)
        layers.append(layer)
        placed |= set(layer)

    out = {}
    from importlib import util
    s = util.spec_from_file_location("sources", ROOT / "experiments" / "MAT-READ-0" / "sources.py")
    try:
        srcs = util.module_from_spec(s)
        sys.modules["requests"] = sys.modules["pypdf"] = type(sys)("stub")
        sys.modules["pypdf"].PdfReader = None
        s.loader.exec_module(srcs)
    finally:
        sys.modules.pop("requests", None)
        sys.modules.pop("pypdf", None)
    for key, _, _ in srcs.SOURCES:
        out[key] = {"layer": 0, "kind": "source", **paper(key, "source")}
    for n, layer in enumerate(layers, 1):
        for key in layer:
            out[key] = {"layer": n, "kind": "dev", **paper(key, "dev")}
    for k, v in out.items():
        v["id"] = "p" + norm(k)[:24]
        print(f"{v['layer']} {k[:36]:36} {v['form']} text {len(v['text']):6} sections {len(v['sections']):2} cut {v['cut']}")
    assert len({v["id"] for v in out.values()}) == len(out)
    (DATA / "papers.json").write_text(json.dumps(out, indent=1, ensure_ascii=False))
    print("dev citations among dev papers", cited)
    print("title keys", titles)

    # the material can bear on the task: every dev paper has numbers with units, and some speak of a gap
    for k in dev:
        t = out[k]["text"]
        n = len(re.findall(r"\d\s*(?:\$\s*)?(?:~|\\,|\;)?\s*(?:\\text(?:rm)?\{)?(?:m?eV|K\b|T\b|nm|GPa|fs|ps|ns|%|Ha\b|kcal)", t))
        gap = len(re.findall(r"(?i)band[ -]?gap|\bgap\b", t))
        print("material", k, "numbers with a unit", n, "| mentions of a gap", gap)
        assert n > 0 or gap > 0 or re.search(r"\d\.\d", t), k

    # ---- the library, compiled against this round's core
    work = DATA / "work"
    if not work.exists():
        shutil.copytree(M5 / "6b" / "work", work, symlinks=True, ignore=shutil.ignore_patterns("RO[12]_*", "RS[12]_*"))
    w = libindex.Work(FROZEN, work)
    for m_ in json.loads((M5 / "6b" / "l0.json").read_text())["why_module"]:
        for suffix in (".lean", ".olean"):
            (w.work / "Reading" / f"{m_}{suffix}").unlink(missing_ok=True)
    ok, log = w.check("import OrganumTest.ClaimCheck\nimport Reading.All6b\nopen Organum\n#check @Report.block\n#check @Outcome\n#check @Premise\n#check @DataBlock\n#check_claims\n")
    assert ok, log[:3000]
    print("library compiles against the new core; chars", len(lib))


if __name__ == "__main__":
    main()

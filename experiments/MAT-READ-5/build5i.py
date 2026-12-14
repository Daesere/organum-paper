"""MAT-READ-5i steps 1-2, code only: the spec (task5i.md), the draw (draw5i.json) and the prompts of step 3. No model call.

  env -u ANTHROPIC_API_KEY ORG_ROUTE=sub python3 -u build5i.py
Prompts are written to ~/organum-data/mat-read-5/5i/prompts.json.

The draw (seed 3), from the bench's 60 numbers less the three worked examples: 10 of the band-gap table, 5 of the other tables, 5 of
the prose, then 5 of the rest where 5f's two reads differ (in a slot word or the unit word).

"Definitions of every word it might use": all of them. Every word of the library index is given with its whole definition, in the
part of the prompt that all 25 calls share (and so read from the cache); no selection by the number, the key or 5f's answers."""
import inspect
import json
import random
import re
import sys
import tempfile
import os
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = Path.home() / "organum-data" / "mat-read-5"
OUT = DATA / "5i"
os.environ["ORG3D_D"] = tempfile.mkdtemp(prefix="build5i-")
sys.path.insert(0, str(HERE))
_argv, sys.argv = sys.argv, ["x", "check"]
import run5f  # noqa: E402  (5f's readers as they stood before stage 4; puts the harness on sys.path)
sys.argv = _argv
import run3p  # noqa: E402
from organum_harness import latexparse, llm, staged_3d, staged_4c  # noqa: E402
from score5a import unqualified  # noqa: E402
from words5a import SLOTS, resolver  # noqa: E402

P1 = "2104.10991"
EXAMPLES = [(P1, "T3r8c2.v1"), ("2103.17110", "S109.v1"), (P1, "S140.v2")]

BENCH = json.loads((HERE / "bench5a.json").read_text())
NUMS = {(n["paper"], n["id"]): n for n in BENCH["numbers"]}
RES = resolver({q: {} for q in BENCH["words"]}, BENCH["retired"])
BARE = unqualified(BENCH["index"])


def word(x) -> str:
    """A word as compared: resolved against the bench library; a word 5e or 5f defined (a proposal or W3n.*) is "new:<name>"."""
    if x is None:
        return "none"
    x = str(x).strip()
    if x.startswith("@"):
        return "new:" + x.split("|")[-1]
    if x.startswith("W3n."):
        return "new:" + x[4:]
    r = RES(BARE(x))
    return "none" if r in ("", "None") else r


def reads5f():
    out = {}
    for run in ("r1", "r2"):
        for k in BENCH["papers"]:
            d = json.loads((DATA / "5f" / f"read_{run}" / f"{k}.json").read_text())
            recs = {x["item"]: x for x in d["records"]}
            for it in d["items"]:
                if (k, it["id"]) not in NUMS:
                    continue
                s2, rec = it.get("s2") or {}, recs.get(it["id"])
                w = s2.get("words") or {}
                if rec:
                    w = {s: rec["types"][t] for s, t in zip(SLOTS, "SPCM")}
                out[run, k, it["id"]] = {"status": it["status"], "words": {s: word(w.get(s)) for s in SLOTS},
                                         "unit": word((rec or {}).get("unit_word") or it.get("unit_word")),
                                         "extent": (rec or {}).get("extent") or "exact", "record": rec}
    return out


def key_ok(key, slot, w) -> bool:
    return ("new" if w.startswith("new:") else w) in NUMS[key]["acceptable"][slot]


def draw(reads) -> dict:
    for key in EXAMPLES:
        for run in ("r1", "r2"):
            r = reads[(run, *key)]
            assert r["status"] == "record" and all(key_ok(key, s, r["words"][s]) for s in SLOTS), (key, run, r["status"], r["words"])
    rng = random.Random(3)
    left = [k for k in NUMS if k not in EXAMPLES]
    chosen = []
    for stratum, n in (("band-gap table", 10), ("other tables", 5), ("prose", 5)):
        chosen += [(k, stratum) for k in rng.sample([k for k in left if NUMS[k]["stratum"] == stratum], n)]
    taken = {k for k, _ in chosen}
    differ = [k for k in left if k not in taken
              and (reads[("r1", *k)]["words"], reads[("r1", *k)]["unit"]) != (reads[("r2", *k)]["words"], reads[("r2", *k)]["unit"])]
    print("numbers not yet drawn where 5f's reads differ:", len(differ))
    chosen += [(k, "reads differ") for k in rng.sample(differ, 5)]
    return {"seed": 3, "examples": [list(k) for k in EXAMPLES],
            "numbers": [{"paper": k[0], "id": k[1], "group": g, "stratum": NUMS[k]["stratum"]} for k, g in chosen]}


# ------------------------------------------------------------------------------------------------ the paper's text
class Paper:
    """The paper parsed again with every \\ref kept by its label, so that the sentences referring to a table can be found, and with
    the methods section whole (the pipeline cuts it at 1500 characters)."""

    def __init__(self, k):
        folder = latex_folder(k)
        main, files = latexparse.source_files(folder)
        tex = latexparse.inline_inputs(latexparse.strip_comments(main.read_text(errors="replace")), main.parent)
        bbls = [p for p in files if p.suffix.lower() == ".bbl"]
        own = [p for p in bbls if p.stem == main.stem] or bbls
        bbl = "\n".join(p.read_text(errors="replace") for p in own[:1])
        labels: dict[str, int] = {}
        marked = latexparse._REF.sub(lambda m: f"⟨ref {labels.setdefault(m.group(0)[m.group(0).index('{') + 1:-1].strip(), len(labels))}⟩", tex)
        src = inspect.getsource(latexparse.parse)
        assert src.count("[:1500]") == 1
        space = dict(vars(latexparse))
        exec(src.replace("[:1500]", ""), space)
        self.p = space["parse"](marked, bbl)
        # which labels sit in the float of which table: match the float's caption to the parsed table's
        self.table_labels: dict[str, set] = {}
        for m in re.finditer(r"\\begin\{(table\*?|longtable)\}(.*?)\\end\{\1\}", marked, re.S):
            body = m.group(2)
            cap = latexparse.detex(latexparse._caption(body)[0], latexparse.reference_numbers(marked, bbl))
            for t in self.p["tables"]:
                if norm(cap) and norm(cap) == norm(t["caption"]):
                    mine = {labels[x.strip()] for x in re.findall(r"\\label\s*\{([^}]*)\}", body) if x.strip() in labels}
                    self.table_labels.setdefault(t["id"], set()).update(mine)
        self.units = {u["id"]: u for u in self.p["units"]}
        self.title = next((u["text"] for u in self.p["units"] if u["text"].startswith("Title: ")), "")


def norm(s):
    return re.sub(r"\W+", "", re.sub(r"⟨ref \d+⟩|\[ref\]", "", s or "")).lower()


def latex_folder(k) -> Path:
    import step4_3p
    return step4_3p.SRC / k


def shown(text: str, own: set, name: str) -> str:
    return re.sub(r"⟨ref (\d+)⟩", lambda m: name if int(m.group(1)) in own else "[ref]", text)


def section_of(paper: Paper, parsed_reader, uid: str) -> str:
    """The paper's own text around one number: the paragraph, or the whole table with its caption, the text under it and every
    paragraph with a sentence that refers to it."""
    u = parsed_reader.units[uid]
    if u["kind"] != "row":
        mine = paper.units[uid]
        assert norm(mine["text"]) == norm(u["text"]), (uid, mine["text"], u["text"])
        par = [x["text"] for x in paper.p["units"] if x["kind"] == "sentence" and x.get("par") == mine.get("par")]
        return "Paragraph:\n" + shown(" ".join(par), set(), "")
    t = next(t for t in paper.p["tables"] if t["id"] == u["table"])
    old = next(t for t in parsed_reader.parsed["tables"] if t["id"] == u["table"])
    assert norm(t["caption"]) == norm(old["caption"])
    name, own = f"Table {t['label']}", paper.table_labels.get(t["id"], set())
    out = [f"{name}. Caption: {shown(t['caption'], own, t['label'])}"]
    out += [("header: " if i == 0 and not t["noheader"] else "row: ") + shown(paper.units[r]["text"], own, t["label"]) for i, r in enumerate(t["rows"])]
    # the text set under the table inside its float (footnotes), which the parser puts right after the rows
    ids = [x["id"] for x in paper.p["units"]]
    under = []
    for x in paper.p["units"][ids.index(t["rows"][-1]) + 1:]:
        if x["kind"] != "sentence" or not (under or "[note" in x["text"]) or (under and x.get("par") != under[0].get("par")):
            break
        under.append(x)
    if under:
        out += ["Under the table: " + shown(" ".join(x["text"] for x in under), own, t["label"])]
    pars = dict.fromkeys(x.get("par") for x in paper.p["units"]
                         if x["kind"] == "sentence" and any(int(n) in own for n in re.findall(r"⟨ref (\d+)⟩", x["text"])))
    for p in pars:
        out += ["Paragraph referring to it: " + shown(" ".join(x["text"] for x in paper.p["units"] if x["kind"] == "sentence" and x.get("par") == p), own, t["label"])]
    if not pars:
        out += ["(no sentence of the paper refers to this table by its label)"]
    return "\n".join(out)


# ------------------------------------------------------------------------------------------------ the spec
def quote(text: str) -> str:
    return "\n".join("> " + x if x else ">" for x in text.strip("\n").split("\n"))


def rule_text() -> tuple[str, str]:
    """(stage 2's block prompt up to its unit list, stage 4's prompt up to its unit list), as 5e and 5f sent them."""
    head = staged_4c.P2H
    assert head.count(staged_3d.FILL_ANCHOR) == 1
    head = head.replace(staged_3d.FILL_ANCHOR, "\n" + staged_3d.FILL + "\n" + staged_3d.FILL_ANCHOR)
    head = head[:head.index("Unit words (name | symbols):")]
    head = head.replace(", and list the other fitting words in `alternatives`", "")          # 5e on: the trimmed reply
    p4 = staged_3d.P4D[:staged_3d.P4D.index("Reply with one JSON list")]
    return head, p4


def example_text(reader, key, rec) -> str:
    it = reader.by_id()[key[1]]
    v = it["values"][0]
    cell = reader.cell_name(it["cells"][0]) if it["cells"] else ""
    where = f"cell: {cell}" if cell else f"sentence: \"{it['quote']}\""
    ans = {"status": "ok", "types": rec["types"], **rec["exprs"], "unit": {"word": rec["unit_word"]}, "obs_kind": rec["obs_kind"],
           "extent": rec.get("extent") or "exact"}
    return f"paper {key[0]}, number {key[1]}: \"{v['text']}\"\n{where}\n\n```json\n{json.dumps(ans, ensure_ascii=False, indent=1)}\n```"


def spec(examples: list[str]) -> str:
    head, p4 = rule_text()
    return "\n".join([
        "# MAT-READ-5i: formalising one number", "",
        "You are asked to write the record of ONE number of a materials-science paper, as our pipeline asks it of its models. The rules "
        "below are the pipeline's own prompts, quoted. The pipeline works in two steps (first choose the words, block by block; then write "
        "the record); here you do both for one number, in one reply. Where a quoted rule speaks of blocks, batches or reply formats, keep "
        "the rule about the content and use the reply format at the end of this task.", "",
        "## 1. What a record is, and how each slot is chosen (the word-choosing prompt)", "",
        quote(head), "",
        "## 2. The record itself (the record-writing prompt)", "",
        quote(p4), "",
        "## 3. The library's role", "",
        "Reuse the library's words; never redefine one. Propose a new word only if no word of the index fits, and then name the nearest "
        "words of the index and why each does not fit.", "",
        "## 4. Worked examples", "",
        "Three numbers where our record and our reference answer agree. They show the form, not every choice you will face.", "",
        *[f"### Example {i}\n\n{e}\n" for i, e in enumerate(examples, 1)],
        "## 5. Your reply", "",
        "First restate the task in 5 lines, and list anything in these instructions or in the material that is ambiguous. Then give the "
        "record, with one line of reasoning per slot. Reply with ONE JSON object in a single ```json block:", "",
        "```json",
        '{"restate": ["line 1", "line 2", "line 3", "line 4", "line 5"],',
        ' "ambiguities": ["..."],',
        ' "record": {"item": "<id>", "status": "ok", "types": {"S": "...", "P": "...", "C": "...", "M": "..."}, "subject": "...",',
        '            "property": "...", "conditions": "...", "method": "...", "unit": {"word": "..."}, "obs_kind": "simulation",',
        '            "extent": "exact|range|below|above", "why": ""},',
        ' "reasons": {"subject": "...", "property": "...", "conditions": "...", "method": "...", "unit": "...", "obs_kind": "..."},',
        ' "new": [{"name": "...", "slot": "...", "description": "...", "nearest": ["<index word>: why not"]}]}',
        "```",
        "In `types` give the qualified index name of each slot's word (`PUnit` for a slot the paper says nothing about, "
        "`new:<CamelCaseName>` for a new word); `subject`, `property`, `conditions` and `method` are Lean values of those types.", ""])


def pdf_section(reader, it) -> str:
    """The same for the paper the pipeline reads from PDF text (2103.17110, no LaTeX source). Its parsed "T2" is the paper's Table 1,
    flattened into one row, so the raw extracted block (caption to the next heading) is shown with it."""
    u = reader.units[it["unit"]]
    units = [x for x in reader.parsed["units"] if x["kind"] == "sentence"]
    if u["kind"] != "row":
        return "Paragraph:\n" + " ".join(x["text"] for x in units if x.get("par") == u["par"])
    assert u["table"] == "T2", "only the paper's Table 1 (parsed as T2) is handled"
    raw = (DATA.parent / "mat-read-1" / "papers" / "2103.17110.txt").read_text()
    a = raw.index("Table 1. Reduced mass")
    block = raw[a:a + re.search(r"\n\s*2\.4 Diamagnetic", raw[a:]).start()]
    row = " | ".join(f"⟦{c['text']}⟧" if c["id"] == it["cells"][0] else c["text"] for c in u["cells"])
    pars = dict.fromkeys(x.get("par") for x in units if re.search(r"Table 1\b", x["text"]))
    return "\n".join(["The table as extracted from the PDF (a superscript reference number follows its value):", block.strip(), "",
                      "The same table as the pipeline's parser read it, one flat row; the number asked about is in ⟦ ⟧:", row, ""]
                     + ["Paragraph referring to it: " + " ".join(x["text"] for x in units if x.get("par") == p) for p in pars])


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    reads = reads5f()
    picked = draw(reads)
    L, readers = run5f.prepare()
    r = {k: readers["r1", k] for k in BENCH["papers"]}
    text = spec([example_text(r[k], (k, i), reads["r1", k, i]["record"]) for k, i in EXAMPLES])
    (HERE / "task5i.md").write_text(text)
    (HERE / "draw5i.json").write_text(json.dumps(picked, indent=1) + "\n")
    index = "\n".join(x for x in BENCH["index"].splitlines())
    core = r[P1].core_text()
    units = r[P1].unit_block()
    constant = (f"{text}\n## The library's core (Lean)\n\n```lean\n{core}\n```\n\n## Unit words (name | symbols)\n\n{units}\n\n"
                f"## The library index (module | name | kind [fills slot] | type | documentation | fields)\n\n<index>\n{index}\n</index>\n")
    names = sorted(ln.split(" | ")[1] for ln in index.splitlines())
    defs = r[P1].defs_text(names, depth=0)
    have = {RES(q) for q in re.findall(r"^-- (\S+): write it in full", defs, re.M)}
    wanted = {w for n in picked["numbers"] for s in SLOTS for w in NUMS[n["paper"], n["id"]]["acceptable"][s]}
    wanted |= {w for n in picked["numbers"] for run in ("r1", "r2") for w in reads[(run, n["paper"], n["id"])]["words"].values()}
    wanted = {w for w in wanted if w not in ("none", "new", "PUnit") and not w.startswith("new:")}
    assert wanted <= have, ("words with no definition shown", sorted(wanted - have))
    constant += f"\n## The definition of every word of the index (Lean)\n\n{defs}\n"
    papers = {P1: Paper(P1)}                                      # 2103.17110 has no LaTeX source
    prompts, cover = [], {"key words": [0, 0], "5f words": [0, 0]}
    for n in picked["numbers"]:
        k, i = n["paper"], n["id"]
        rd, it = r[k], r[k].by_id()[i]
        p = papers.get(k)
        methods = shown(p.p["methods"], set(), "") if p else "(the paper has no methods section)"
        around = section_of(p, rd, it["unit"]) if p else pdf_section(rd, it)
        title = p.title if p else ""
        cell = rd.cell_name(it["cells"][0]) if it["cells"] else ""
        part = (f"## This number\n\nPaper {k}. {title}\n\nid {i}: \"{it['values'][0]['text']}\"\n" + (f"{cell}\n" if cell else f"number {it['vi']} of its {'cell' if it['cells'] else 'sentence'}'s numbers, in reading order: \"{it['quote']}\"\n")
                + f"\n## The paper's text around it\n\n{around}\n\n## The paper's methods section\n\n{methods}\n"
                )
        prompts.append({"paper": k, "id": i, "group": n["group"], "prompt": constant + llm.CUT + part})
    (OUT / "prompts.json").write_text(json.dumps(prompts, ensure_ascii=False))
    print("constant part", len(constant), "chars (spec", len(text), ", index", len(index), "); per number:",
          min(len(x["prompt"]) - len(constant) for x in prompts), "to", max(len(x["prompt"]) - len(constant) for x in prompts))
    print("definitions:", len(names), "words,", len(defs), "chars; every key and 5f word of the 25 has one")
    print("tables' labels found:", {k: {t: len(v) for t, v in p.table_labels.items()} for k, p in papers.items()},
          "; methods chars:", {k: len(p.p["methods"]) for k, p in papers.items()})
    for x in picked["numbers"]:
        print(x)


if __name__ == "__main__":
    main()

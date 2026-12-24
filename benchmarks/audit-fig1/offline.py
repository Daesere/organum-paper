"""Build the audit as one HTML file that works with no network.

  python3 offline.py set --run ../runs/fig1 --papers DIR -o fig1-audit.html
  python3 offline.py set --run ../runs/fig1 --papers DIR --with SET RUN DIR -o audits.html     two sets in one page

`set` holds set.json {"id", "title"} (answers are stored in the browser under the id, so it must be unique), items.json
and examples.json (build.item), parts.json {key: {part's Lean: reading}} for the parts of a theorem that parts.py cannot
read by rule, and optionally translations.json {quote: English}, notes.json {paper: a line shown above its text} and full/<paper>.txt, a
translation of the whole paper: a line `=== N` before the English of each page of the PDF. An optional about.txt says in the
guide what the set is for.
DIR/lake holds what the reader's run fetched, named by hash: the text the reader and the judges had, and the bytes it
came from. A paper read from LaTeX has no PDF there; put one in DIR/pdf/<id>.pdf. A set that comes without the run's Lean files
and fetched bytes has sources.json {paper: {"text_sha256", "url", "tier"}} instead, and the text in RUN/papers/<id>/text.txt.

With several sets in a page, each keeps its own id, answers and numbering. The export is then one file, which split.py cuts into
one file for each set, as the scoring scripts read them.

From the run it reads source.json and the Lean file's intake of each paper, to check the text and the bytes against their
hashes. It reads no verdict. Nothing it writes says how the judges ruled, or that they disagreed.
"""
import argparse
import base64
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "reader"))
import parts     # noqa: E402
import read      # noqa: E402


# --- places in a paper's text -----------------------------------------------------------------------------------

class Text:
    """A paper's text, searched by the reader's own rule for quotes (read.not_in_text): white space, ligatures, soft
    hyphens and line-end hyphens aside. Places are given in the original text, in UTF-16 units as a browser counts."""

    def __init__(self, text):
        self.text, self.u16 = text, [0]
        for c in text:
            self.u16.append(self.u16[-1] + (2 if ord(c) > 0xFFFF else 1))
        self.flats = []
        for rule in (None, "", "-"):
            gone = set()
            if rule is not None:
                for m in re.finditer(r"-\n\s*", text):
                    gone.update(range(m.start() + len(rule), m.end()))
            chars, at = [], []
            for m in re.finditer(r".[\u0300-\u036f]*", text, re.S):
                if m.start() in gone:
                    continue
                for c in read.flat(m[0]):
                    chars.append(c)
                    at.append((m.start(), m.end()))
            self.flats.append(("".join(chars), at))

    def find(self, s, within=None, fold=False, near=(), whole=False):
        """(start, end) of the first place of `s` in the text, inside `within` if given, or of the place closest to one of
        the places `near`; None if it is not there. With `whole`, not a place inside a longer word (MPa in "compares")."""
        want = read.flat(s)
        if fold:
            want = want.lower()
        for flat, at in self.flats if want else []:
            if fold and len(flat.lower()) == len(flat):
                flat = flat.lower()
            i, places = flat.find(want), []
            while i >= 0:
                a, b = at[i][0], at[i + len(want) - 1][1]
                inside = whole and (self.text[a - 1:a].isalnum() or self.text[b:b + 1].isalnum())
                if not inside and (not within or within[0] <= a and b <= within[1]):
                    if not near:
                        return a, b
                    places.append((a, b))
                i = flat.find(want, i + 1)
            if places:
                return min(places, key=lambda p: min(abs(p[0] - n[0]) for n in near))
        return None

    def number(self, literal, within):
        """Where a number is written inside a passage: numerals, or a number word."""
        a, b = within
        for m in read.QUOTED_NUMBER.finditer(self.text, a, b):
            if read.appears(literal, m[0]):
                return m.span()
        for m in re.finditer(r"[A-Za-z]+", self.text[a:b]):
            if read.appears(literal, m[0]):
                return a + m.start(), a + m.end()
        return self.find(literal, within)

    def out(self, span):
        return span and [self.u16[span[0]], self.u16[span[1]]]


# --- a record as a table -----------------------------------------------------------------------------------------

def code_only(s):
    """Without line comments (outside strings)."""
    return re.sub(r'("(?:[^"\\]|\\.)*")|--[^\n]*', lambda m: m[1] or "", s)


def lines(s):
    """Cut before every line that starts a field (`name :=`) outside brackets and strings."""
    out, start = [], 0
    for m in re.finditer(r"\n\s*(?=[\w.]+\s*:=)", s):
        head = re.sub(r'"(?:[^"\\]|\\.)*"', "", s[start:m.start()])
        if head.count('"') == 0 and all(head.count(a) == head.count(b) for a, b in zip(parts.OPEN, parts.CLOSE)):
            out.append(s[start:m.start()].strip())
            start = m.end()
    return out + [s[start:].strip()]


def assignments(s):
    """{a := x, b := y} as [(a, x), (b, y)]; None if it is anything else."""
    s = s.strip()
    if not (s.startswith("{") and s.endswith("}")):
        return None
    # Lean lets a new line stand for the comma between two fields
    fields = [f for p in parts.split_top(s[1:-1], ",") for f in lines(p) if f]
    out = [re.match(r"([\w.]+)\s*:=\s*(.*)\Z", p, re.S) for p in fields]
    return [(m[1], m[2].strip()) for m in out] if all(out) else None


def rows(v, typ, doc, w, defs):
    """The fields of a value, nested ones in turn: [{"what", "lean", "reads"}]."""
    v = v.strip()
    typ = typ.strip()
    while typ.startswith("(") and typ.endswith(")"):
        typ = typ[1:-1].strip()
    inner = re.fullmatch(r"some\s+\(?(\{.*\})\)?", v, re.S)
    if inner:
        v, typ = inner[1], re.sub(r"^Option\s+", "", typ).strip("() ")
    got = assignments(v)
    if got:
        head, _, arg = typ.partition(" ")
        out = []
        for f, x in got:
            d, t = w.fields.get(head, {}).get(f, (f, ""))
            if w.params.get(head) and t == w.params[head]:
                t = arg
            out += rows(x, t, doc + [d.rstrip(". ")], w, defs)
        return out
    if v.startswith("[") and v.endswith("]"):
        xs = [x for x in parts.split_top(v[1:-1], ",") if x]
        if xs and all(assignments(x) or x.startswith("[") for x in xs):
            return [r for k, x in enumerate(xs, 1) for r in rows(x, re.sub(r"^List\s+", "", typ), doc + [f"entry {k}"], w, defs)]
    reads = w.value(v, typ)
    by = [defs[n] for n in dict.fromkeys(re.findall(r"[A-Za-z_][\w.']*", re.sub(r'"[^"]*"', "", v))) if n in defs]
    full = v
    if len(by) == 1 and re.fullmatch(r"(some\s+)?[\w.']+", v):       # a named constant: show what it stands for
        full = by[0].split(":=", 1)[1].strip()
        reads, by = (parts.one(full)[1:-1], []) if re.fullmatch(r'"(?:[^"\\]|\\.)*"', full) else (reads, by)
    if v == "none":
        reads = "none (nothing recorded)"
    return [{"what": " › ".join(doc) or "the value", "lean": v, "reads": reads if reads != parts.one(v) else None, "by": by, "full": full}]


def record_rows(rec, w, defs):
    m = re.search(r"Record\s+(.+?)\s*:=(.*)\Z", re.sub(r"^\s*/--.*?-/", "", rec["src"], flags=re.S), re.S)
    whole = dict(assignments(code_only(m[2])) or [])
    if "value" not in whole:
        raise ValueError(f"{rec['name']}: cannot read the record's value")
    return rows(whole["value"], parts.one(m[1]), [], w, defs)


def numbers(lean):
    return list(dict.fromkeys(read.record_numbers(f"def R{'0' * 16} : X :=\n  {lean}\n").get("R" + "0" * 16, [])))


def strings(lean):
    return [s for s in re.findall(r'"((?:[^"\\]|\\.)*)"', lean) if len(read.flat(s)) >= 3]


# --- one item ---------------------------------------------------------------------------------------------------

def page_item(i, by_hand, english, text, whole=False):
    """What the page shows for an item. `text` is None where the paper is not included (the worked examples). `whole`: a
    record's words are not marked inside longer words (the Fig. 1 set was given out without it, so it stays as it was)."""
    w = parts.Words(i["words"])
    defs = {}
    for d in i["words"]:
        m = re.match(r"(?:/--.*?-/\s*)?(?:private\s+)?(?:def|abbrev)\s+(\S+)", d["src"], re.S)
        if m:
            defs[m[1]] = d["src"]
    passages, index = [], {}

    def passage(q, record=None):
        if q not in index:
            index[q] = len(passages)
            at = text and text.find(q)
            passages.append({"q": q, "at": at, "english": english.get(q), "records": []})
        p = passages[index[q]]
        if record and record not in p["records"]:
            p["records"].append(record)
        return index[q]

    records = []
    for k, r in enumerate(i["records"], 1):
        ps = [passage(q, k) for q in r["quotes"]]
        table = record_rows(r, w, defs)
        for row in table:
            row["where"] = []
            full = row.pop("full")
            for s in (strings(full) if text else []):
                near = [(text.find(s, passages[p]["at"], True, whole=whole)) for p in ps if passages[p]["at"]]
                at = next((x for x in near if x), None) or text.find(s, None, True, [passages[p]["at"] for p in ps if passages[p]["at"]], whole)
                if at:
                    row["where"].append({"say": s, "at": at})
            for n in (numbers(full) if text else []):
                near = [text.number(n, passages[p]["at"]) for p in ps if passages[p]["at"]]
                at = next((x for x in near if x), None)
                if at:
                    row["where"].append({"say": n, "at": at})
        records.append({"name": r["name"], "about": parts.one("".join(re.findall(r"/--(.*?)-/", r["src"], re.S)[:1])),
                        "src": r["src"], "rows": table, "passages": ps})
    others = [passage(q) for q in i["other_quotes"]]
    extra = [passage(q) for q in i.get("extra", [])]
    out = {k: i[k] for k in ("key", "claim", "title", "date", "abstract", "doi", "why_no_theorem", "marks", "theorem", "account")}
    out.update({k: i[k] for k in ("n", "answer", "why") if k in i})
    out.update(paper=i["key"].split(":")[0], parts=parts.read(i, by_hand), records=records, others=others, extra=extra,
               passages=passages, claim_at=text and text.find(i["claim"], None, True),
               words=[{"library": d["library"], "src": d["src"]} for d in i["words"]])
    if text:
        for p in passages:
            p["at"] = text.out(p["at"])
        for r in records:
            for row in r["rows"]:
                for x in row["where"]:
                    x["at"] = text.out(x["at"])
        out["claim_at"] = text.out(out["claim_at"])
    return out


# --- a paper ----------------------------------------------------------------------------------------------------

def sha(b):
    return hashlib.sha256(b).hexdigest()


def fetched(pid, run, data):
    """(source.json, the text, the bytes it came from), each checked against its hash."""
    lean = (run / "papers" / pid / f"{pid}.lean").read_text()
    want = re.search(r'source := "sha256:([0-9a-f]{64})"', lean)[1]
    raw_text = (data / "lake" / want).read_bytes()
    if sha(raw_text) != want:
        raise SystemExit(f"{pid}: the saved text does not have its hash")
    src = json.loads((run / "papers" / pid / "source.json").read_text())
    raw = (data / "lake" / src["raw_sha256"]).read_bytes()
    if sha(raw) != src["raw_sha256"]:
        raise SystemExit(f"{pid}: the saved bytes do not have their hash")
    return src, raw_text, raw


def paper(pid, run, data, sources=None):
    """(what the page needs of a paper, its Text, its PDF's bytes or None)."""
    if sources is not None:
        src = sources[pid]
        if not src.get("hash_ok", True):
            raise SystemExit(f"{pid}: its hashes did not hold where it was exported")
        raw_text, raw = (run / "papers" / pid / "text.txt").read_bytes(), b""
        if sha(raw_text) != src["text_sha256"]:
            raise SystemExit(f"{pid}: the saved text does not have its hash")
    else:
        src, raw_text, raw = fetched(pid, run, data)
    text = raw_text.decode("utf-8")
    pages, pdf, note = [], None, None
    if raw[:4] == b"%PDF":
        pdf = raw
        import logging
        from pypdf import PdfReader
        logging.getLogger("pypdf").setLevel(logging.CRITICAL)
        each = [p.extract_text() or "" for p in PdfReader(data / "lake" / src["raw_sha256"]).pages]
        if "\n".join(each) == text:
            at = 0
            for t in each:
                pages.append(at)
                at += len(t) + 1
    elif (data / "pdf" / f"{pid}.pdf").exists():
        pdf = (data / "pdf" / f"{pid}.pdf").read_bytes()
        note = "The reader read this paper's LaTeX source, shown under Text. The PDF is the same paper from arXiv."
    T = Text(text)
    return {"id": pid, "text": text, "pages": [T.u16[a] for a in pages], "note": note, "from": src["url"],
            "tier": src["tier"], "pdf": bool(pdf)}, T, pdf


def translated(f, pages):
    """The translation of a paper, one text for each page of its PDF; None if there is none."""
    if not f.exists():
        return None
    head, *rest = re.split(r"^=== (\d+)\n", f.read_text(), flags=re.M)
    out = [t.strip() for t in rest[1::2]]
    if head.strip() or [int(n) for n in rest[::2]] != list(range(1, len(pages) + 1)) or not all(out):
        raise SystemExit(f"{f}: needs one text for each of the {len(pages)} pages, in order")
    return out


def embed(x):
    return json.dumps(x, ensure_ascii=False).replace("<", "\\u003c").replace("\u2028", "\\u2028").replace("\u2029", "\\u2029")


def load(f, default=None):
    return json.loads(f.read_text()) if f.exists() or default is None else default


def one_set(folder, run, data):
    """(what the page holds of a set, its PDFs, a report of what is missing)."""
    meta, items = load(folder / "set.json"), load(folder / "items.json")
    by_hand, english, notes = (load(folder / f, {}) for f in ("parts.json", "translations.json", "notes.json"))
    sources = load(folder / "sources.json") if (folder / "sources.json").exists() else None
    papers, texts, pdfs, report = {}, {}, {}, []
    for pid in sorted({i["key"].split(":")[0] for i in items}):
        papers[pid], texts[pid], pdf = paper(pid, run, data, sources)
        papers[pid]["english"] = translated(folder / "full" / f"{pid}.txt", papers[pid]["pages"])
        if pid in notes:
            papers[pid]["note"] = notes[pid]
        if pdf:
            pdfs[pid] = base64.b64encode(pdf).decode()
        else:
            report.append(f"{pid}: no PDF")
        if pdf and papers[pid]["tier"] == "pdfConverted" and not papers[pid]["pages"]:
            report.append(f"{pid}: page numbers unknown (this pypdf gives other text)")
    shown = [page_item(i, by_hand.get(i["key"], {}), english, texts[i["key"].split(":")[0]], sources is not None) for i in items]
    for i in shown:
        lost = [p["q"][:60] for p in i["passages"] if not p["at"]]
        if lost:
            report.append(f"item {i['n']}: {len(lost)} of {len(i['passages'])} passages not placed: {lost}")
    about = folder / "about.txt"
    return {"id": meta["id"], "title": meta["title"], "about": about.read_text().strip() if about.exists() else "",
            "items": shown, "papers": papers}, pdfs, report


def page(sets, title=None):
    """(the HTML of a page with these sets [(folder, run, data)], a report of what is missing)."""
    got = [one_set(*s) for s in sets]
    ids = [d["id"] for d, _, _ in got]
    if len(set(ids)) != len(ids):
        raise SystemExit(f"two sets have the same id: {ids}")
    if len({p for d, _, _ in got for p in d["papers"]}) != sum(len(d["papers"]) for d, _, _ in got):
        raise SystemExit("a paper is in two sets")
    first = sets[0][0]                  # the worked examples are the same in every set
    by_hand = load(first / "parts.json", {})
    ex = [page_item(i, by_hand.get(i["key"], {}), {}, None) for i in load(first / "examples.json")]
    title = title or got[0][0]["title"]
    html = (HERE / "offline.html").read_text()
    scripts = "".join(f'<script type="text/plain" id="pdf-{k}">{v}</script>\n' for _, pdfs, _ in got for k, v in pdfs.items())
    slots = (("__TITLE__", title.replace("&", "&amp;").replace("<", "&lt;")), ("__PDFS__", scripts),
             ("__DATA__", embed({"title": title, "sets": [d for d, _, _ in got], "examples": ex})))
    for slot, value in slots:
        if html.count(slot) != 1:
            raise SystemExit(f"offline.html must have {slot} once")
        html = html.replace(slot, value)
    return html, [f"{d['title']}: {line}" for d, _, report in got for line in report]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("set", type=Path)
    ap.add_argument("--run", type=Path, required=True)
    ap.add_argument("--papers", type=Path, required=True)
    ap.add_argument("--with", dest="more", nargs=3, type=Path, action="append", default=[], metavar=("SET", "RUN", "PAPERS"),
                    help="another set in the same page")
    ap.add_argument("--title", help="the page's title, if not the first set's")
    ap.add_argument("-o", "--out", type=Path, required=True)
    a = ap.parse_args()
    html, report = page([(a.set, a.run, a.papers), *a.more], a.title)
    a.out.write_text(html, encoding="utf-8")
    print(f"{a.out}: {len(html.encode()) / 1e6:.1f} MB, sha256 {sha(html.encode())}")
    for line in report:
        print("  " + line)


if __name__ == "__main__":
    main()

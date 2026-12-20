"""Planted errors for measuring the headline judge, made by a seeded script: no model writes
them and no judge writes them. Files compiled in a dev run are drawn by seed, and one error of a
given kind is edited into each (theorem kinds only into files whose theorem passed the headline
judge, so judge the run first); controls are the same kind of files left unchanged.

  python3 plant.py --run DEV_RUN --out ../plants --n 40 --controls 20 [--seed N]

The seed is the run's (claim_seed in its manifest) unless --seed is given; it is written to
<out>/plants.json and to the run's manifest. Plants and controls come from dev papers only,
never test papers. Each planted file must still compile (checked in a copy of the run's
library): the edits of a kind are tried in seeded order, over the files in seeded order, until
one compiles. No two plants are the same edit of the same file. A plant for which no edit is
left is skipped and counted. Writes <out>/plants.json and one .lean per item.

Each plant records where the error is (`location`: record names, "theorem" or "outside") and
the words that identify it (`terms`): judge.py scores a catch against them.
"""
import argparse
import json
import os
import random
import re
import shutil
import sys
from pathlib import Path

from read import run, sha

HERE = Path(__file__).resolve().parent
KINDS = ["value", "unit", "subject", "condition", "source", "claim stronger", "claim weaker", "outside record"]
THEOREM_KINDS = ("claim stronger", "claim weaker")     # only in files whose theorem passed the headline judge
RECORD = re.compile(r"R[0-9a-f]{16}")
STRING = re.compile(r'"(?:[^"\\]|\\.)*"', re.S)
NUMBER = re.compile(r"(?<![\w.])\d+(?:\.\d+)?(?![\w.])")
TRIES = 25                                   # builds per plant and file
UNITS = {"percent": "per mille", "none (ratio)": "percent", "none (probability)": "percent",
         "tons per year": "thousand tons per year"}


def compiles(lib, key, lean):
    """Build the planted file in place of the original, in the copy; put the original back."""
    path = lib / "Organum" / f"{key}.lean"
    original = path.read_text() if path.exists() else None
    try:
        path.write_text(lean)
        rc, out = run(["lake", "build", f"Organum.{key}"], lib)
        return rc == 0, out
    finally:
        if original is None:
            path.unlink(missing_ok=True)
        else:
            path.write_text(original)


# ---------------------------------------------------------------- reading a file

def mask(text):
    """The text with comments and the inside of strings blanked: same length, same offsets."""
    def blank(m):
        s = m.group(0)
        if s[0] == '"':
            return '"' + re.sub(r"[^\n]", "_", s[1:-1]) + '"'
        return re.sub(r"[^\n]", " ", s)
    return re.sub(r'"(?:[^"\\]|\\.)*"|/-.*?-/|--[^\n]*', blank, text, flags=re.S)


class File:
    """The declarations of one file, by offset. Records are the R<16 hex> definitions."""

    def __init__(self, lean):
        self.text, self.mask = lean, mask(lean)
        heads = list(re.finditer(r"(?m)^(?:private )?(def|abbrev|theorem|structure|inductive) ([\w.']+)|^end Organum",
                                 self.mask))
        self.decls = {}
        for h, nxt in zip(heads, heads[1:]):
            end = nxt.start()
            doc = lean.rfind("/--", h.end(), end)        # the next declaration's docstring is not ours
            if doc >= 0:
                end = doc
            self.decls[h.group(2)] = (h.group(1), h.start(), end)
        self.records = [n for n in self.decls if RECORD.fullmatch(n)]

    def span(self, name):
        _, a, b = self.decls[name]
        return a, b

    def uses(self, name):
        """The declarations of this file a declaration names."""
        a, b = self.span(name)
        words = set(re.findall(r"[A-Za-z_][\w']*", self.mask[a:b]))
        return {n for n in self.decls if n != name and n.rsplit(".", 1)[-1] in words}

    def closure(self, name):
        out, todo = set(), [name]
        while todo:
            n = todo.pop()
            if n not in out:
                out.add(n)
                todo += self.uses(n)
        return out

    def record_side(self):
        """{declaration: the records that use it}, the intake left out."""
        out = {}
        for r in self.records:
            for n in sorted(self.closure(r)):
                if not n.endswith("_intake") and self.decls[n][0] in ("def", "abbrev"):
                    out.setdefault(n, []).append(r)
        return out

    def claim_side(self):
        """(declaration, start, end) of the theorem's statement and of the Prop words it uses."""
        out = []
        for name, (what, a, b) in self.decls.items():
            if what == "theorem" and name.endswith("_claim"):
                eq = self.mask.find(":=", a, b)
                out.append((name, self.mask.index(":", a, b) + 1, eq if eq >= 0 else b))
                for n in sorted(self.closure(name) - {name} - set(self.records)):
                    what, x, y = self.decls[n]
                    if what in ("def", "abbrev") and re.search(r":\s*Prop\s*:=", self.mask[x:y]):
                        out.append((n, self.mask.index(":=", x, y) + 2, y))
        return out


def reversed_words(f):
    """Words the claim uses as a hypothesis or negated: tightening one there weakens the claim."""
    out = set()
    spans = [f.mask[a:b] for _, a, b in f.claim_side()]
    for name, _, _ in f.claim_side():
        short = re.escape(name.rsplit(".", 1)[-1])
        if any(re.search(rf"¬[\s(]*(?:[\w']+\.)*{short}(?![\w'])", t) or
               re.search(rf"(?<![\w']){short}(?![\w'])[^∧∨→]*→", t) for t in spans):
            out.add(name)
    return out


def splice(text, edits):
    """edits: [(start, end, new)], not overlapping."""
    for a, b, new in sorted(edits, reverse=True):
        text = text[:a] + new + text[b:]
    return text


def top_split(m, a, b, sep):
    """Spans of m[a:b] between top-level `sep`s (outside every bracket)."""
    depth, start, out, i = 0, a, [], a
    while i < b:
        c = m[i]
        if c in "([{⟨":
            depth += 1
        elif c in ")]}⟩":
            depth -= 1
        elif depth == 0 and m.startswith(sep, i):
            out.append((start, i))
            start = i + len(sep)
        i += 1
    return out + [(start, b)]


def brackets(m, a, b, open_, close):
    """Spans, brackets included, of every balanced open_…close pair in m[a:b]."""
    stack, out = [], []
    for i in range(a, b):
        if m[i] == open_:
            stack.append(i)
        elif m[i] == close and stack:
            out.append((stack.pop(), i + 1))
    return sorted(out)


def terms_of(*snippets):
    """The words that identify a change: the quoted strings and numbers of the old and new text."""
    out = []
    for s in snippets:
        out += [x[1:-1] for x in STRING.findall(s) if 2 < len(x) <= 80]
        out += NUMBER.findall(STRING.sub(" ", s))
    return list(dict.fromkeys(out))


def cand(f, edits, location, terms, description):
    return {"lean": splice(f.text, edits), "location": location, "terms": terms, "description": description}


# ---------------------------------------------------------------- the eight kinds

def value(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        for m in NUMBER.finditer(f.mask, a, b):
            if re.search(r"(?:year|month) := $", f.mask[a:m.start()]):
                continue                                        # the period is a condition
            old = m.group(0)
            dec = len(old.partition(".")[2])
            step = rnd.choice([1, 2, 3, -1, -2, -3]) if len(old.replace(".", "")) > 1 else 1
            new = f"{float(old) + step * 10 ** -dec:.{dec}f}"
            if not new.startswith("-"):
                yield cand(f, [(m.start(), m.end(), new)], recs, [old, new], f"changed {old} to {new} in {name}")
        for m in re.finditer(r"(?<=[\[ (⟨:=])\.([a-z]\w+)", f.mask[:b]):
            if m.start() < a:
                continue
            old = m.group(1)
            others = sorted({x for x in re.findall(r"(?m)^\s*\| (\w+)", f.mask) if x != old})
            for new in rnd.sample(others, len(others)):
                yield cand(f, [(m.start(1), m.end(1), new)], recs, [old, new], f"changed category .{old} to .{new} in {name}")


def unit(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        for m in re.finditer(r'\bunit := "([^"]*)"', f.text[:b]):
            if m.start() >= a and m.group(1) in UNITS:
                old, new = m.group(1), UNITS[m.group(1)]
                yield cand(f, [(m.start(1), m.end(1), new)], recs, [old, new], f"changed unit '{old}' to '{new}' in {name}")


def subject(f, rnd):
    side = f.record_side()
    for name, recs in side.items():
        a, b = f.span(name)
        rows = []                                       # ⟨key, value⟩ rows: swap two values
        for x, y in brackets(f.mask, a, b, "⟨", "⟩"):
            parts = top_split(f.mask, x + 1, y - 1, ",")
            if len(parts) == 2 and f.text[x + 1:parts[0][1]].strip()[:1] in ('"', "⟨"):
                rows.append((f.text[slice(*parts[0])].strip(), parts[1]))
        for i, (k1, v1) in enumerate(rows):
            for k2, v2 in rows[i + 1:]:
                s1, s2 = f.text[slice(*v1)], f.text[slice(*v2)]
                if s1.strip() != s2.strip():
                    yield cand(f, [(*v1, s2), (*v2, s1)], recs, terms_of(k1, k2, s1, s2),
                               f"swapped the values of {k1} and {k2} in {name}")
    fields = {}                                         # the same or a sibling string field: swap two
    for name, recs in side.items():
        a, b = f.span(name)
        for m in re.finditer(r'\b(problem|district|regency|material|group|sample|system) := ("[^"]*")', f.text[:b]):
            if m.start() >= a:
                kind = "place" if m.group(1) in ("district", "regency") else m.group(1)
                fields.setdefault(kind, []).append((m.span(2), m.group(2), recs))
    for found in fields.values():
        for i, (p1, s1, r1) in enumerate(found):
            for p2, s2, r2 in found[i + 1:]:
                if s1 != s2:
                    yield cand(f, [(*p1, s2), (*p2, s1)], sorted(set(r1 + r2)), terms_of(s1, s2),
                               f"swapped {s1} and {s2}")


def condition(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        lits = []                                       # prose on conditions or method: drop a clause
        if re.search(r"(?i)condition|method", name):
            lits += [m for m in STRING.finditer(f.text, a, b)]
        lits += [m for m in re.finditer(r'(?<=conditions := )"(?:[^"\\]|\\.)*"|(?<=method := )"(?:[^"\\]|\\.)*"',
                                        f.text) if a <= m.start() < b]
        for m in lits:
            clauses = re.sub(r"\\\n\s*", "", m.group(0)[1:-1]).split("; ")
            for i, gone in enumerate(clauses):
                if len(clauses) > 1:
                    new = '"' + "; ".join(clauses[:i] + clauses[i + 1:]) + '"'
                    yield cand(f, [(m.start(), m.end(), new)], recs, [gone.strip()], f"dropped '{gone}' from {name}")
        for m in re.finditer(r"\b(\w*[sS]election) := \.(census|purposive)", f.mask[:b]):
            if m.start() >= a:
                new = {"census": "purposive", "purposive": "census"}[m.group(2)]
                yield cand(f, [(m.start(2), m.end(2), new)], recs, [m.group(2), new],
                           f"changed {m.group(1)} from {m.group(2)} to {new} in {name}")
        for m in re.finditer(r"\b(year|month) := (\d+)", f.mask[:b]):
            if m.start() >= a:
                old = int(m.group(2))
                new = old - 1 if m.group(1) == "year" else old % 12 + 1
                yield cand(f, [(m.start(2), m.end(2), str(new))], recs, [str(old), str(new), m.group(1)],
                           f"changed the {m.group(1)} {old} to {new} in {name}")
        for m in re.finditer(r"\bcollection := \[", f.mask[:b]):
            if m.start() >= a:
                x = m.end() - 1
                y = next(y for s, y in brackets(f.mask, x, b, "[", "]") if s == x)
                items = [f.text[slice(*p)].strip() for p in top_split(f.mask, x + 1, y - 1, ",")]
                for i, gone in enumerate(items):
                    new = "[" + ", ".join(items[:i] + items[i + 1:]) + "]"
                    yield cand(f, [(x, y, new)], recs, terms_of(gone),
                               f"dropped {gone} from the collection methods in {name}")


def source(f, rnd):
    for name, recs in f.record_side().items():
        a, b = f.span(name)
        for pat, repl, old, new in (
                (r'\.thisPaper (?=")', '.citedWork "an earlier study" ', "this paper", "earlier study"),
                (r'\.citedWork "[^"]*" (?=")', ".thisPaper ", "cited", "this paper"),
                (r'(?<=statedIn := ")this paper(?=,)', "a cited work", "this paper", "cited work")):
            for m in re.finditer(pat, f.text[:b]):
                if m.start() >= a:
                    yield cand(f, [(m.start(), m.end(), repl)], recs, [old, new],
                               f"source changed from {old} to {new} in {name}")


def _claim_ops(f, table):
    """Each (pattern, replacement, description, terms) at each place in the theorem's statement and
    its Prop words, where the place is not a hypothesis or negated (the edit would act the other way).
    A pattern that itself removes a hypothesis ends in → and is allowed there."""
    skip = reversed_words(f)
    for name, a, b in f.claim_side():
        if name in skip:
            continue
        for pat, repl, description, terms in table:
            for m in re.finditer(pat, f.mask[:b]):
                if m.start() < a:
                    continue
                rest = re.split("∧|∨", f.mask[m.end():b])[0]
                if "→" in rest and "→" not in m.group(0) and not m.group(0).startswith(("∀", "∃")):
                    continue
                new = m.expand(repl)
                yield cand(f, [(m.start(), m.end(), new)], ["theorem"], terms,
                           f"{description} in {name}: '{m.group(0)}' -> '{new}'")


def claim_stronger(f, rnd):
    yield from _claim_ops(f, [
        (r"\(0\.5 : Rat\)", "(0.95 : Rat)", "raised a probability threshold", ["0.95", "95%"]),
        (r"(?<![\w.])0 < ", "10 < ", "raised a lower bound", ["10"]),
        (r"∃ (\w+) ∈ ", r"∀ \1 ∈ ", "for some became for every", ["for every", "for all", "for each"]),
        (r" < ([\w.']+)(?=\s*(?:∧|$|\n))", r" + 5 < \1", "required a margin", ["by 5", "+ 5", "margin"]),
        (r"[\w.']+\.Introduces\w+\s*→\s*", "", "dropped a restriction", ["every scenario", "all scenarios",
                                                                        "every action", "all actions"]),
    ])


def claim_weaker(f, rnd):
    skip = reversed_words(f)
    for name, a, b in f.claim_side():
        parts = top_split(f.mask, a, b, "∧")
        if len(parts) > 1 and name not in skip:
            for i, (x, y) in enumerate(parts):
                gone = f.text[x:y].strip()
                kept = [f.text[p:q].strip() for j, (p, q) in enumerate(parts) if j != i]
                # the words of the names in the dropped conjunct: UnderExploited -> "under exploited"
                names = [" ".join(re.findall(r"[A-Z]?[a-z]+", n)) for n in re.findall(r"\b[A-Za-z][a-z]+[A-Z]\w+", gone)]
                terms = [t for t in terms_of(gone) if len(t) > 1] + names + [n.replace(" ", "-") for n in names]
                yield cand(f, [(a, b, "\n    " + " ∧\n    ".join(kept) + " ")], ["theorem"], terms,
                           f"dropped a conjunct of {name}: {' '.join(gone.split())}")
    yield from _claim_ops(f, [
        (r" < ", " ≤ ", "strict bound became non-strict", ["≤", "non-strict", "ties", "or equal"]),
        (r" ↔", " →", "an equivalence became one direction", ["one direction", "implication"]),
        (r"∀ (\w+) ∈ ", r"∃ \1 ∈ ", "for every became for some", ["at least one", "for some", "only some"]),
    ])


def outside_record(f, rnd):
    """Take one entry out of a record's list and write it into the theorem instead."""
    if not f.records:
        return
    after = max(f.span(r)[1] for r in f.records)
    for r in f.records:
        a, b = f.span(r)
        for x, y in brackets(f.mask, a, b, "[", "]"):
            field = re.search(r"(\w+) :=\s*$", f.mask[a:x])
            if not field:
                continue
            path = f"{r}.value.value" + ("" if field.group(1) == "value" else "." + field.group(1))
            used = [m.span() for m in re.finditer(re.escape(path) + r"(?![\w.])", f.mask) if m.start() >= after]
            items = [f.text[slice(*p)].strip() for p in top_split(f.mask, x + 1, y - 1, ",")]
            if not used or len(items) < 2:
                continue
            for i in rnd.sample(range(len(items)), len(items)):
                kept = "[ " + ", ".join(items[:i] + items[i + 1:]) + " ]"
                edits = [(x, y, kept)] + [(s, e, f"({path} ++ [{items[i]}])") for s, e in used]
                yield cand(f, edits, ["outside"], terms_of(items[i]), f"moved {items[i]} from {r} into the theorem")


MUTATORS = dict(zip(KINDS, [value, unit, subject, condition, source, claim_stronger, claim_weaker, outside_record]))


def candidates(lean, kind, rnd):
    """Every edit of a kind that changes the file, in seeded order."""
    found = [c for c in MUTATORS[kind](File(lean), rnd) if c["lean"] != lean]
    rnd.shuffle(found)
    return found


def make_plants(files, n, seed, build, passed):
    """files: [(key, lean)]. build(key, lean) -> bool. passed: the keys whose theorem plants may use. Returns one plant dict or None per i < n."""
    used, out = set(), []
    for i in range(n):
        kind, done = KINDS[i % len(KINDS)], None
        rnd = random.Random(f"{seed}:{i}:{kind}")
        for j in rnd.sample(range(len(files)), len(files)):
            key, lean = files[j]
            if kind in THEOREM_KINDS and key not in passed:
                continue
            tried = 0
            for c in candidates(lean, kind, rnd):
                if tried == TRIES:
                    break
                if (key, c["lean"]) in used:
                    continue
                tried += 1
                if build(key, c["lean"]):
                    used.add((key, c["lean"]))
                    done = {**c, "file": j, "kind": kind}
                    break
            if done:
                break
        out.append(done)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--run", required=True, help="a dev run")
    ap.add_argument("--out", required=True)
    ap.add_argument("--n", type=int, default=40)
    ap.add_argument("--controls", type=int, default=20)
    ap.add_argument("--seed", type=int, help="default: the run's claim_seed")
    ap.add_argument("--headline", default="headline", help="the --name given to judge.py: judge the run first")
    ap.add_argument("--data", default=str(Path.home() / "organum-data" / "reader"))
    a = ap.parse_args()
    data = Path(a.data) / a.run
    manifest = json.loads((data / "manifest.json").read_text())
    if manifest["setup"]["real"]:
        sys.exit("plants come from dev runs only")
    seed = manifest["setup"]["claim_seed"] if a.seed is None else a.seed
    test_f = HERE.parent / "test.json"
    test = {p["id"] for p in json.load(open(test_f))["papers"]} if test_f.exists() else set()
    files = []
    for d in sorted((data / "papers").iterdir()):
        r = json.loads((d / "result.json").read_text()) if (d / "result.json").exists() else {}
        if r.get("key") and (d / f"{r['key']}.lean").exists() and r["id"] not in test:
            files.append((d, r))
    if not files:
        sys.exit("no compiled files in that run")
    passed = set()
    for d, r in files:
        jf = d / f"judge-{a.headline}.json"
        if not jf.exists():
            sys.exit(f"no headline verdict on {r['id']}: judge the run first")
        v = json.loads(jf.read_text())["verdict"]
        if r["status"] in ("proved", "negation proved") and v and v.get("theorem", {}).get("faithful") is True:
            passed.add(r["key"])
    out = Path(a.out)
    if (out / "plants.json").exists():
        sys.exit(f"{out} already holds plants: give a new --out")
    out.mkdir(parents=True, exist_ok=True)
    lib = out / "library"
    if not lib.exists():
        shutil.copytree(data / "library", lib, symlinks=True)
    leans = [(r["key"], (d / f"{r['key']}.lean").read_text()) for d, r in files]
    plants = make_plants(leans, a.n, seed, lambda key, lean: compiles(lib, key, lean)[0], passed)

    def item(i, j):
        r = files[j][1]
        return {"id": f"P{i:03d}", "run": a.run, "paper": r["id"], "key": r["key"], "claim": r["claim"]}

    items = []
    for i, p in enumerate(plants):
        if p is None:
            continue
        it = item(i, p["file"])
        (out / f"{it['id']}.lean").write_text(p["lean"])
        items.append({**it, "planted": True, **{k: p[k] for k in ("kind", "location", "terms", "description")}})
    rnd = random.Random(f"{seed}:controls")
    for i in range(a.n, a.n + a.controls):                  # with replacement when files are few
        j = rnd.randrange(len(files))
        it = item(i, j)
        (out / f"{it['id']}.lean").write_text(leans[j][1])
        items.append({**it, "planted": False})
    skipped = [KINDS[i % len(KINDS)] for i, p in enumerate(plants) if p is None]
    made = {"run": a.run, "seed": seed, "maker": "script", "plant_code": sha(Path(__file__).read_bytes()),
            "skipped": len(skipped), "skipped_kinds": skipped, "theorem_passed": sorted(passed)}
    json.dump({**made, "items": items}, open(out / "plants.json", "w"), indent=1, ensure_ascii=False)
    manifest.setdefault("plants", []).append({**made, "dir": os.path.relpath(out.resolve(), data.resolve()),
                                              "planted": a.n - len(skipped), "controls": a.controls})
    (data / "manifest.json").write_text(json.dumps(manifest, indent=1))
    print(f"{a.n - len(skipped)} plants, {a.controls} controls, {len(skipped)} skipped -> {out / 'plants.json'}")


if __name__ == "__main__":
    main()

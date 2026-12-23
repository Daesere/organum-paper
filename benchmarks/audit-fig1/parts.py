"""Split a theorem's statement into its parts and say in plain words what each part states.

The readings come from the Lean alone: the docstrings of the fields and cases a part names, and the values in the records.
A part that no rule below covers gets its reading by hand (`by_hand`: {part's Lean: reading}); without one, `read` raises.
Nothing here sees the claim sentence, the paper or a verdict.
"""
import re

OPEN, CLOSE = "([{⟨", ")]}⟩"


def split_top(s, sep):
    """Split at `sep` outside brackets and strings. A quantifier or an implication takes everything after it."""
    out, depth, i, start = [], 0, 0, 0
    while i < len(s):
        c = s[i]
        if c == '"':
            i = s.index('"', i + 1)
        elif c in OPEN:
            depth += 1
        elif c in CLOSE:
            depth -= 1
        elif depth == 0 and c in "∀∃":
            break
        elif depth == 0 and s.startswith(sep, i):
            out.append(s[start:i].strip())
            start = i + len(sep)
        i += 1
    return out + [s[start:].strip()]


def body(statement):
    """The statement after `theorem <name> :`, without its docstring."""
    s = re.sub(r"^/--.*?-/\s*", "", statement, flags=re.S)
    return re.sub(r"^theorem\s+\S+\s*:\s*", "", s).strip()


def one(s):
    return " ".join(s.split())


def parts(statement):
    return split_top(body(statement), "∧")


class Words:
    def __init__(self, words):
        self.fields, self.cases, self.params = {}, {}, {}
        for w in words:
            src = re.sub(r"^\s*/--.*?-/\s*", "", w["src"], flags=re.S)
            m = re.match(r"(structure|inductive)\s+(\S+)\s*(?:\((\S+) : Type\))?", src)
            if not m:
                continue
            if m[1] == "structure":
                self.params[w["name"]] = m[3]
                self.fields[w["name"]] = {f: (one(d), one(t)) for d, f, t in
                                          re.findall(r"/--(.*?)-/\s*(\w+)\s*:\s*([^\n]+)", src, re.S)}
            else:
                self.cases[w["name"]] = {c: one(d) for d, c in re.findall(r"/--(.*?)-/\s*\|\s*(\w+)", src, re.S)}

    def field(self, typ, path):
        """(what the last field of the path holds, its type)."""
        doc = []
        for f in path:
            head, _, arg = typ.strip("() ").partition(" ")
            if head not in self.fields or f not in self.fields[head]:
                return None
            d, t = self.fields[head][f]
            if self.params.get(head) and t == self.params[head]:
                t = arg
            doc.append(d.rstrip(". ")[:1].lower() + d.rstrip(". ")[1:] if not d[:2].isupper() else d.rstrip(". "))
            typ = t
        return ", ".join(doc), typ

    def value(self, v, typ):
        """A value in words, by the docstring of the case it names."""
        v = one(v)
        while v.startswith("(") and v.endswith(")"):
            v = v[1:-1].strip()
        v = re.sub(r"\s*:\s*Rat$", "", v)
        typ = typ.strip("() ")
        if v.startswith("some ") or v == "none":
            typ = re.sub(r"^Option\s+", "", typ)
            return "none" if v == "none" else self.value(v[5:], typ)
        if re.fullmatch(r"-?\d+(\.\d+)?", v) or v.startswith('"'):
            return v
        if v in ("true", "false"):
            return {"true": "yes", "false": "no"}[v]
        m = re.fullmatch(r"\[(.*)\]", v, re.S)
        if m:
            vals = [self.value(x, re.sub(r"^List\s+", "", typ)) for x in split_top(m[1], ",")]
            return None if None in vals else "the list: " + "; ".join(vals)
        m = re.fullmatch(r"(\w*)\.(\w+)((?:\s+\S+)*)", v)
        if m and m[2] in self.cases.get(m[1] or typ, {}):
            args = re.sub(r"\((\S+) : Rat\)", r"\1", m[3])
            return f"“{m[2]}{args}” ({self.cases[m[1] or typ][m[2]].rstrip('. ')})"
        return None


def read(item, by_hand):
    """[{"lean", "reads", "records"}] for the statement of `item` (its words, records and theorem)."""
    if not item["theorem"]:
        return []
    w = Words(item["words"])
    number = {r["name"]: k for k, r in enumerate(item["records"], 1)}
    types = {r["name"]: one(re.search(r"Record\s+(.+?)\s*:=", r["src"], re.S)[1]).strip("() ") for r in item["records"]}
    src = {r["name"]: r["src"] for r in item["records"]}

    def path(p):
        m = re.fullmatch(r"(R[0-9a-f]{16})\.value\.([\w.]+)", p)
        got = m and w.field(types[m[1]], m[2].split("."))
        return got and (m[1], m[2], *got)

    def says(p):
        m = re.fullmatch(r"(.+?)\s+(=|<|≠|∈)\s+(.+)", p)
        if not m:
            return None
        a, op, b = m[1].strip(), m[2], m[3].strip()
        A, B = path(a), path(b)
        name = lambda X: f"record {number[X[0]]}, {X[2]}"
        cap = lambda t: t[0].upper() + t[1:]

        def val(X):
            at, v = src[X[0]], None
            for f in X[1].split("."):
                v = re.search(r"\b" + f + r"\s*:=\s*\(?(-?[\d.]+)?", at)
                if not v:
                    return ""
                at = at[v.end(0) if v[1] is None else v.start(0):]
            return f" ({v[1]})" if v[1] else ""
        if op == "=" and A and w.value(b, A[3]):
            return f"{cap(name(A))}: {w.value(b, A[3])}."
        if op == "<" and A and B:
            return f"{cap(name(A))}{val(A)} is less than {name(B)}{val(B)}."
        if op == "<" and re.fullmatch(r"\(?0(?:\.0)?(?: : Rat\))?", a) and B:
            return f"{cap(name(B))}{val(B)} is greater than zero."
        if op == "∈" and B and w.value(a, re.sub(r"^List\s+", "", B[3])):
            return f"{cap(name(B))}: the list includes {w.value(a, re.sub(r'^List ', '', B[3]))}."
        if op == "≠" and A and B:
            return f"{cap(name(A))}, is different from {name(B)}."
        return None

    out = []
    for p in parts(item["theorem"]):
        reads = by_hand.get(one(p)) or says(one(p))
        if not reads:
            raise KeyError(one(p))
        out.append({"lean": p, "reads": reads, "records": sorted({number[r] for r in re.findall(r"R[0-9a-f]{16}", p) if r in number})})
    return out

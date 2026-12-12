"""Exact-duplicate words (MAT-READ-3i): two words are duplicates when their declarations read the same after comments are dropped,
whitespace is collapsed and the word's own name is blanked, and they fill the same slots. A word named inside a declaration (a nested
helper type, the type of a constant) is compared by its own definition, not by its name.

A structure with no fields has no text beyond its name, so by that rule every fieldless property is the same word (band gap, lattice
constant, ...). With `fieldless=False` such a structure is only ever equal to itself or to an `abbrev` of it; that is what the
definition pass uses. `fieldless=True` applies the rule as written, for measurement."""
from __future__ import annotations

import collections
import hashlib
import re

from . import libindex

_COMMENT = re.compile(r"/-.*?-/|--[^\n]*", re.S)
_IDENT = re.compile(r"(?<![\w.'])[^\W\d][\w']*(?:\.[^\W\d][\w']*)*")
_INSTANCE = re.compile(r"instance\b[^:\n]*:\s*Organum\.(Subject|Property|Conditions|ObsMethod)\s+\(?([\w.']+)")
_EMPTY = re.compile(r"structure §(?: where)?(?: deriving [\w, .]+)?")


def resolve(name: str, token: str, words: dict):
    """The word `token` means inside the declaration of `name`: its namespaces searched inside out, then `token` as written."""
    parts = name.split(".")
    for n in range(len(parts), -1, -1):
        q = ".".join(parts[:n] + [token])
        if q in words:
            return q
    return None


class Index:
    def __init__(self, modules: list[tuple[str, str]]):
        """`modules`: (module name, Lean text), oldest first; the first word of a duplicate group is the oldest."""
        self.words: dict[str, dict] = {}
        inst = []
        for module, text in modules:
            lines = text.splitlines()
            for d in libindex.merge.spans(text):
                if d["kind"] in ("theorem", "lemma") or re.search(r"\bObs\b|SourceEntry", d["sig"]):
                    continue
                body = " ".join(_COMMENT.sub(" ", "\n".join(lines[d["start"]:d["end"]])).split())
                body = re.split(r" (?=(?:instance|namespace|end|open|section)\b)", body)[0]
                self.words.setdefault(d["name"], {"module": module, "kind": d["kind"], "body": body, "slots": set()})
            ns = []
            for line in lines:
                n = re.match(r"namespace\s+(\S+)", line)
                e = re.match(r"end\s+(\S+)", line)
                i = _INSTANCE.match(line)
                if n:
                    ns.append(n.group(1))
                elif e and ns and e.group(1) == ns[-1]:
                    ns.pop()
                elif i:
                    inst.append((".".join(ns + ["_"]), i.group(1), i.group(2)))
        for at, slot, token in inst:
            q = resolve(at, token, self.words)
            if q:
                self.words[q]["slots"].add(slot)

    def blanked(self, name: str) -> str:
        """The declaration with the word's own name written §."""
        def sub(m):
            return "§" if resolve(name, m.group(0), self.words) == name else m.group(0)
        return _IDENT.sub(sub, self.words[name]["body"])

    def fieldless(self, name: str) -> bool:
        return bool(_EMPTY.fullmatch(self.blanked(name)))

    def key(self, name: str, fieldless: bool = False, seen: frozenset = frozenset()) -> str:
        w, body = self.words[name], self.blanked(name)
        alias = re.fullmatch(r"abbrev § := ([\w.']+)", body)
        target = alias and resolve(name, alias.group(1).removeprefix("_root_."), self.words)
        if target and target not in seen:
            return self.key(target, fieldless, seen | {name})
        if not fieldless and _EMPTY.fullmatch(body):
            return f"own:{name}"

        def sub(m):
            before, after = body[:m.start()].rstrip(), body[m.end():].lstrip()
            if before.endswith("|") or (after.startswith(":") and not after.startswith(":=")):      # a constructor or field name
                return m.group(0)
            q = resolve(name, m.group(0), self.words)
            return f"«{self.key(q, fieldless, seen | {name})}»" if q and q != name and q not in seen else m.group(0)
        text = _IDENT.sub(sub, body) + " | " + " ".join(sorted(w["slots"]))
        return hashlib.sha1(text.encode()).hexdigest()

    def groups(self, fieldless: bool = False) -> list[list[str]]:
        g = collections.defaultdict(list)
        for name in self.words:
            g[self.key(name, fieldless)].append(name)
        return [x for x in g.values() if len(x) > 1]


def alias_duplicate(layer: libindex.Work, res: dict, lns: str, pending: set) -> None:
    """A newly built word (`res`: a concept of the definition pass) that duplicates a word outside the `pending` modules is rewritten
    to `abbrev New := Old`; `res` then names Old (the word the records use), `res["alias"]` the new name."""
    mods = [(m, layer.text(m)) for m in layer.modules() if m not in pending or m == res["module"]]
    index = Index(sorted(mods, key=lambda x: x[0] == res["module"]))
    new = res["qname"]
    if new not in index.words:
        return
    key = index.key(new)
    old = next((q for q, w in index.words.items() if w["module"] != res["module"] and index.key(q) == key), None)
    if old is None:
        return
    text = layer.text(res["module"])
    d = next(d for d in libindex.merge.spans(text) if d["name"] == new)
    doc = re.match(r"\s*(/--.*?-/)", "\n".join(text.splitlines()[d["start"]:d["end"]]), re.S)
    src = (f"import Organum\nimport Reading.{index.words[old]['module']}\n\nnamespace {lns}\n\n" + (doc.group(1) + "\n" if doc else "")
           + f"abbrev {new[len(lns) + 1:]} := _root_.{old}\n\nend {lns}\n")
    ok, out = layer.build(res["module"], src)
    if not ok:                                          # the word stays as it was defined
        layer.build(res["module"], text)
        res["alias_failed"] = {"of": old, "out": out[:500]}
        return
    res.update(alias=new, qname=old, src=src)
    print("ALIAS", new, ":=", old, flush=True)

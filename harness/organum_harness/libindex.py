"""The frozen reading library as the staged reader sees it, plus one arm's own namespace for new words.

`Work(frozen, work)` : `frozen` is the library at 7f3e2c8 (read only, 12 defining sources + 20 papers); `work` is a
directory of this arm's own files (`Reading/<module>.lean` and their `.olean`), searched before the frozen one.
Nothing is ever written into `frozen`.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "experiments" / "MAT-READ-1d"))
import merge  # noqa: E402  (spans/decls of a Lean file; written in MAT-READ-1d)

MEMBERS_CAP = 200

# MAT-READ-4d: retired duplicate words, {qualified name: the word it repeats}. A retired word stays in the library (it compiles and
# old records keep it) but the index no longer lists it.
RETIRED: dict[str, str] = {}


def stem(q: str) -> str:
    """A word's last name without a digit suffix (`W3c.ExperimentalConditions2` -> `ExperimentalConditions`)."""
    return re.sub(r"\d+$", "", q.split(".")[-1])


def members(body: str, kind: str, cap: int = MEMBERS_CAP) -> str:
    """The fields of a structure (or class) as `name : type`, or the constructors of an inductive, from the declaration's text,
    in one line of at most `cap` characters; "" for anything else."""
    if kind not in ("structure", "class", "inductive"):
        return ""
    code = re.sub(r"--[^\n]*", "", re.sub(r"/-.*?-/", "", body, flags=re.S))       # without comments
    code = re.split(r"^\s*deriving\b|\bderiving\b", code, flags=re.M)[0]
    if kind == "inductive":
        parts = code.split("|")[1:]
        names = [" ".join(p.split()) for p in parts]
        label = "constructors: "
    else:
        m = re.search(r"\bwhere\b", code)
        names = []
        for line in (code[m.end():] if m else "").splitlines():
            f = re.match(r"\s+\(?([^\s:(){}]+(?:\s+[^\s:(){}]+)*)\s*:(?!=)\s*(.+?)\)?\s*(?::=.*)?$", line)
            if f:
                names.append(f"{f.group(1)} : {' '.join(f.group(2).split())}")
        ext = re.search(r"\bextends\s+(.+?)\s+where\b", code, flags=re.S)
        if ext:
            names.insert(0, "extends " + " ".join(ext.group(1).split()))
        label = "fields: "
    if not names:
        return "no " + label.split(":")[0]
    out = label + "; ".join(names)
    return out if len(out) <= cap else out[:cap - 2] + " …"


class Work:
    def __init__(self, frozen: Path, work: Path, package: Path = ROOT):
        self.frozen, self.work, self.package = Path(frozen), Path(work), Path(package)
        (self.work / "Reading").mkdir(parents=True, exist_ok=True)
        self.entries = json.loads((self.frozen / "order.json").read_text())
        self.own: list[str] = []          # modules of this arm, in order
        # Lean resolves `Reading.X` through the first search-path directory that has a `Reading/` folder, so the
        # frozen files are linked (read only) into this arm's folder; new files are written beside the links.
        for f in (self.frozen / "Reading").iterdir():
            link = self.work / "Reading" / f.name
            if not link.exists() and not link.is_symlink():
                link.symlink_to(f)

    # -- paths and compiling
    def lean_path(self) -> str:
        return str(self.work)

    def env(self):
        e = dict(os.environ)
        e["LEAN_PATH"] = self.lean_path() + (":" + e["LEAN_PATH"] if e.get("LEAN_PATH") else "")
        return e

    def text(self, module: str) -> str:
        for d in (self.work, self.frozen):
            f = d / "Reading" / f"{module}.lean"
            if f.exists():
                return f.read_text()
        raise KeyError(module)

    def modules(self) -> list[str]:
        return [e["module"] for e in self.entries] + self.own

    def build(self, module: str, text: str, timeout: int = 900) -> tuple[bool, str]:
        """Compile `text` as module `Reading.<module>` in this arm's namespace; the file stays only if it compiles."""
        f = self.work / "Reading" / f"{module}.lean"
        f.write_text(text)
        p = subprocess.run(["lake", "env", "lean", "-R", str(self.work), "-o", str(f.with_suffix(".olean")), str(f)],
                           cwd=self.package, capture_output=True, text=True, env=self.env(), timeout=timeout)
        out = (p.stdout + p.stderr).replace(str(f), f"{module}.lean")
        ok = p.returncode == 0
        if ok and module not in self.own:
            self.own.append(module)
        return ok, out

    def check(self, text: str, timeout: int = 900) -> tuple[bool, str]:
        """Compile without keeping anything (claims files, planted tests)."""
        with tempfile.TemporaryDirectory() as d:
            f = Path(d) / "Check.lean"
            f.write_text(text)
            p = subprocess.run(["lake", "env", "lean", str(f)], cwd=self.package, capture_output=True, text=True,
                               env=self.env(), timeout=timeout)
        return p.returncode == 0, (p.stdout + p.stderr).replace(str(f), "Check.lean")

    # -- what the model sees
    def index_lines(self, members: bool = False) -> str:
        """module | name | kind [fills slot] | type | one-line doc, for every word of the frozen library and this arm's files;
        with `members`, the word's fields or constructors after it."""
        rows = []
        for e in self.entries:
            rows += self._rows(e["module"], (e.get("slots") or {}), members)
        for m in self.own:
            rows += self._rows(m, {}, members)
        return "\n".join(rows)

    def _rows(self, module, slots, with_members=False):
        out = []
        text = self.text(module)
        lines = text.splitlines()
        for d in merge.spans(text):
            if d["kind"] in ("theorem", "lemma") or re.search(r"\bObs\b|SourceEntry", d["sig"]) or d["name"] in RETIRED:
                continue
            sig = d["sig"] if d["kind"] not in ("structure", "inductive", "class") else "Type"
            slot = slots.get(d["name"])
            mem = members("\n".join(lines[d["start"]:d["end"]]), d["kind"]) if with_members else ""
            out.append(f"Reading.{module} | {d['name']} | {d['kind']}{f' [fills {slot}]' if slot else ''} | {sig} | {d['doc']}" + (f" | {mem}" if mem else ""))
        return out

    def words(self) -> dict[str, dict]:
        """qualified name -> {module, kind, doc, sig} for every word."""
        w = {}
        for m in self.modules():
            for d in merge.spans(self.text(m)):
                if d["kind"] in ("theorem", "lemma") or re.search(r"\bObs\b|SourceEntry", d["sig"]):
                    continue
                w.setdefault(d["name"], {"module": m, "kind": d["kind"], "doc": d["doc"], "sig": d["sig"]})
        return w

    def definitions(self, names: list[str], cap: int = 30000) -> str:
        """Full Lean text of the named words (qualified or by last component), with the module to import."""
        table = {}
        for m in self.modules():
            text, lines = self.text(m), self.text(m).splitlines()
            for d in merge.spans(text):
                table.setdefault(d["name"], []).append((m, "\n".join(lines[d["start"]:d["end"]]).rstrip()))
        out, seen = [], set()
        for n in names:
            hit = table.get(n) or [h for k, v in table.items() if k.endswith("." + n) for h in v]
            for m, body in hit[:2]:
                if (m, body) not in seen:
                    seen.add((m, body)); out.append(f"-- import Reading.{m}\n{body}")
        return "\n\n".join(out)[:cap]

    def imports_for(self, text: str) -> str:
        """`import` lines for every module whose top-level namespace the text names."""
        ns = {}
        for m in self.modules():
            for n, _ in merge.decls(self.text(m)):
                ns.setdefault(n.split(".")[0], set()).add(m)
        mods = []
        for n, ms in ns.items():
            if re.search(r"(?<![\w.])" + re.escape(n) + r"\.", text):
                mods += [m for m in sorted(ms) if m not in mods]
        return "".join(f"import Reading.{m}\n" for m in mods)

    def slot_map(self) -> dict[str, str]:
        """qualified type name -> the slot it fills (subject|property|conditions|method), frozen and this arm's files."""
        m = {}
        for e in self.entries:
            m.update(e.get("slots") or {})
        for mod in self.own:
            ns = ""
            for line in self.text(mod).splitlines():
                n = re.match(r"namespace\s+(\S+)", line)
                if n:
                    ns = n.group(1)
                i = re.match(r"instance\s*(?:\S+\s*)?:\s*Organum\.(Subject|Property|Conditions|ObsMethod)\s+(\S+)\s*:=", line)
                if i:
                    slot = {"ObsMethod": "method"}.get(i.group(1), i.group(1).lower())
                    m[f"{ns}.{i.group(2)}" if ns and "." not in i.group(2) else i.group(2)] = slot
        return m

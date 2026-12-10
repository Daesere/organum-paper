"""Fix groups, draw hidden cases, write the challenge, check an answer, score it.

The environment's side of a round. It holds the data, fixes groups of comparable results before
any draw, draws hidden cases at random and reports the draw, writes the Lean challenge (revealed
observations only), checks an answer by compiling it, and scores the answer on the hidden part.

Scores are calculated by `#eval`, not proved: they are labelled `"proved": false`.
"""
from __future__ import annotations

import hashlib
import json
import random
import re
import subprocess
from dataclasses import asdict, dataclass, field
from pathlib import Path

KINDS = ("measurement", "simulation", "summary", "copy")
STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
# Words an answer may not contain. The axiom check after compiling is the gate the rule sets
# (only propext, Classical.choice and Quot.sound); `sorry`, `native_decide` and `axiom` are also
# refused early. The rest would let an answer change how the checker's own files are read or
# how `#eval` computes a score, so they are refused to keep the check honest.
FORBIDDEN = ("sorry", "admit", "native_decide", "axiom", "implemented_by", "extern", "unsafe",
             "macro", "macro_rules", "elab", "elab_rules", "syntax", "notation", "infix", "infixl",
             "infixr", "prefix", "postfix", "run_cmd", "run_elab", "run_meta", "initialize")
NAME = re.compile(r"[a-z][A-Za-z0-9_]*\Z")


@dataclass(frozen=True)
class Row:
    """One observation as the store holds it. Values are integers in the challenge's unit."""
    id: int
    feat: dict[str, int]
    value: int
    source: int
    kind: str = "measurement"
    derived_from: tuple[int, ...] = ()

    @staticmethod
    def from_dict(d: dict) -> "Row":
        r = Row(int(d["id"]), {str(k): int(v) for k, v in d["feat"].items()}, int(d["value"]),
                int(d["source"]), d.get("kind", "measurement"), tuple(d.get("derived_from", ())))
        if r.kind not in KINDS:
            raise ValueError(f"row {r.id}: kind {r.kind!r} is not one of {KINDS}")
        return r


def _digest(obj) -> str:
    return hashlib.sha256(json.dumps(obj, sort_keys=True, separators=(",", ":")).encode()).hexdigest()


@dataclass(frozen=True)
class Groups:
    """Groups of comparable results, fixed before any draw. `digest` names them."""
    by: tuple[str, ...]
    members: dict[str, list[int]]
    digest: str


def fix_groups(rows: list[Row], by: list[str]) -> Groups:
    """Group rows that agree on the features `by`. The result does not depend on row order."""
    ids = [r.id for r in rows]
    if len(set(ids)) != len(ids):
        raise ValueError("row ids are not unique")
    names = set(rows[0].feat) if rows else set()
    for r in rows:
        if set(r.feat) != names:
            raise ValueError(f"row {r.id}: features {sorted(r.feat)} differ from {sorted(names)}")
    missing = set(by) - names
    if missing:
        raise ValueError(f"grouping features not present: {sorted(missing)}")
    members: dict[str, list[int]] = {}
    for r in rows:
        members.setdefault(json.dumps([r.feat[k] for k in by]), []).append(r.id)
    members = {k: sorted(v) for k, v in sorted(members.items())}
    return Groups(tuple(by), members, _digest({"by": list(by), "members": members}))


@dataclass(frozen=True)
class Draw:
    """Which cases are hidden. Seeded from the groups' digest and `seed`, so it is reproducible
    and cannot be made before the groups are fixed."""
    seed: int
    groups_digest: str
    fraction: float
    hidden: dict[str, list[int]] = field(default_factory=dict)

    def hidden_ids(self) -> set[int]:
        return {i for v in self.hidden.values() for i in v}


def draw(groups: Groups, fraction: float, seed: int) -> Draw:
    """Hide `round(fraction * n)` cases of each group of size n, keeping at least one revealed."""
    if not 0 < fraction < 1:
        raise ValueError("fraction must be strictly between 0 and 1")
    rng = random.Random(f"{groups.digest}:{seed}")
    hidden = {}
    for key, ids in groups.members.items():
        k = min(round(fraction * len(ids)), len(ids) - 1)
        hidden[key] = sorted(rng.sample(ids, k))
    return Draw(seed, groups.digest, fraction, hidden)


def _lean_obs(r: Row, names: list[str]) -> str:
    feat = ", ".join(f"{k} := {r.feat[k]}" for k in names)
    return (f"{{ id := ⟨{r.id}⟩, feat := {{ {feat} }}, value := ⟨{r.value}⟩, source := ⟨{r.source}⟩, "
            f"kind := .{r.kind}, derivedFrom := [{', '.join(f'⟨{i}⟩' for i in r.derived_from)}] }}")


def _lean_list(name: str, rows: list[Row], names: list[str]) -> str:
    body = ",\n  ".join(_lean_obs(r, names) for r in rows)
    return f"def {name} : List (Organum.Obs Feat unit) := [\n  {body}\n]\n"


def _lean_str(x: str) -> str:
    return json.dumps(x, ensure_ascii=False)


def write_challenge(out: Path, rows: list[Row], groups: Groups, d: Draw, unit: str,
                    data_version: str, sources: dict[int, tuple[str, str]]) -> None:
    """Write `public/Challenge.lean` and `public/draw.json` (for the reasoner) and
    `private/hidden.json` (for the environment only). `sources` names every source number:
    number -> (name, locator)."""
    if d.groups_digest != groups.digest:
        raise ValueError("the draw was not made on these groups")
    unnamed = sorted({r.source for r in rows} - set(sources))
    if unnamed:
        raise ValueError(f"source numbers with no entry in the source table: {unnamed}")
    names = sorted(rows[0].feat)
    for n in names:
        if not NAME.match(n):
            raise ValueError(f"feature name {n!r} is not a plain Lean identifier")
    hid = d.hidden_ids()
    shown = [r for r in sorted(rows, key=lambda r: r.id) if r.id not in hid]
    hidden = [r for r in sorted(rows, key=lambda r: r.id) if r.id in hid]
    report = {"data version": data_version, "seed": d.seed, "fraction": d.fraction,
              "groups digest": groups.digest, "grouped by": list(groups.by),
              "groups": {k: {"size": len(v), "hidden": len(d.hidden[k])} for k, v in groups.members.items()},
              "revealed": len(shown), "hidden": len(hidden), "hidden ids": sorted(hid)}
    pub, priv = out / "public", out / "private"
    pub.mkdir(parents=True, exist_ok=True)
    priv.mkdir(parents=True, exist_ok=True)
    used = sorted({r.source for r in rows})
    table = ",\n  ".join(f"{{ source := ⟨{i}⟩, name := {_lean_str(sources[i][0])}, "
                          f"locator := {_lean_str(sources[i][1])} }}" for i in used)
    gdraw = ", ".join(f"⟨{len(v)}, {len(d.hidden[k])}⟩" for k, v in groups.members.items())
    lines = ["import Organum", "", "/-!", "# Challenge", "",
             "Fill the blank: `def explain : Challenge.Blank := _`, in `Answer.lean`.",
             "It is scored by its sum of absolute errors on the hidden cases.", "",
             "## The draw, as reported by the environment", "", "```",
             *json.dumps(report, indent=1, sort_keys=True).splitlines(), "```", "-/", "",
             "namespace Challenge", "", "/-- The conditions of a case. -/", "structure Feat where",
             *[f"  {n} : Int" for n in names], "  deriving Repr", "",
             "/-- The unit of every value. -/", f"def unit : Organum.U := {unit}", "",
             "/-- The statement, with its blank: an answer is a term of this type. -/",
             "abbrev Blank : Type := Feat → Organum.Qty unit", "",
             "/-- How the hidden results were drawn: groups fixed first, then the draw. -/",
             f"def draw : Organum.Draw := ⟨{_lean_str(groups.digest)}, {d.seed}, [{gdraw}]⟩", "",
             "/-- The named sources. -/",
             f"def sources : List Organum.SourceEntry := [\n  {table}\n]", "",
             "/-- The revealed observations. -/", _lean_list("revealed", shown, names),
             "end Challenge", ""]
    (pub / "Challenge.lean").write_text("\n".join(lines))
    (pub / "draw.json").write_text(json.dumps(report, indent=1, sort_keys=True) + "\n")
    (priv / "hidden.json").write_text(json.dumps([asdict(r) for r in hidden], indent=1) + "\n")
    (priv / "meta.json").write_text(json.dumps({"features": names}) + "\n")


class Lean:
    """Compiles files with the Organum package's Lean, adding a directory to the search path."""

    def __init__(self, package: Path):
        self.package = Path(package)

    def compile(self, src: Path, olean: Path | None, search: Path, timeout: int = 600) -> tuple[int, str]:
        cmd = ["lake", "env", "lean", f"--root={src.parent}", str(src)] + (["-o", str(olean)] if olean else [])
        p = subprocess.run(cmd, cwd=self.package, capture_output=True, text=True, timeout=timeout,
                           env={**_env(), "LEAN_PATH": str(search)})
        return p.returncode, p.stdout + p.stderr


def _env() -> dict:
    import os
    return {k: v for k, v in os.environ.items() if k != "LEAN_PATH"}


def _axioms(out: str, name: str) -> set[str] | None:
    if f"'{name}' does not depend on any axioms" in out:
        return set()
    m = re.search(rf"'{re.escape(name)}' depends on axioms: \[([^\]]*)\]", out)
    return {a.strip() for a in m.group(1).split(",")} if m else None


def check(out: Path, answer_text: str, lean: Lean) -> dict:
    """Accept an answer only if it compiles, has the exact type trusted code states, and rests
    only on Lean's standard axioms. The trusted statement is written here, never by the answer."""
    pub, work = out / "public", out / "work"
    work.mkdir(exist_ok=True)
    bad = sorted({w for w in FORBIDDEN if re.search(rf"(?<![A-Za-z0-9_.]){w}(?![A-Za-z0-9_])", answer_text)})
    if bad:
        return {"accepted": False, "reason": f"forbidden words: {bad}"}
    rc, msg = lean.compile(pub / "Challenge.lean", work / "Challenge.olean", work)
    if rc:
        return {"accepted": False, "reason": "challenge did not compile", "log": msg}
    (work / "Answer.lean").write_text("import Challenge\n\nnamespace Answer\n\n" + answer_text + "\n\nend Answer\n")
    rc, msg = lean.compile(work / "Answer.lean", work / "Answer.olean", work)
    if rc:
        return {"accepted": False, "reason": "answer did not compile", "log": msg}
    (work / "Check.lean").write_text(
        "import Answer\n\nnoncomputable example : Challenge.Blank := Answer.explain\n\n"
        "#print axioms Answer.explain\n")
    rc, msg = lean.compile(work / "Check.lean", None, work)
    ax = _axioms(msg, "Answer.explain")
    if rc or ax is None:
        return {"accepted": False, "reason": "answer does not have the required type", "log": msg}
    if ax - STANDARD_AXIOMS:
        return {"accepted": False, "reason": f"non-standard axioms: {sorted(ax - STANDARD_AXIOMS)}"}
    return {"accepted": True, "axioms": sorted(ax)}


def score(out: Path, lean: Lean) -> dict:
    """The answer's error on the hidden cases, by `#eval` (calculated, not proved).
    Run after `check` accepted the answer."""
    work, priv = out / "work", out / "private"
    hidden = [Row.from_dict(d) for d in json.loads((priv / "hidden.json").read_text())]
    names = json.loads((priv / "meta.json").read_text())["features"]
    src = ["import Answer", "", "namespace Challenge", "", _lean_list("hidden", hidden, names),
           "end Challenge", "", "#eval Organum.sae Answer.explain Challenge.hidden", ""]
    (work / "Score.lean").write_text("\n".join(src))
    rc, msg = lean.compile(work / "Score.lean", None, work)
    nums = re.findall(r"^\d+$", msg, re.M)
    if rc or len(nums) != 1:
        raise RuntimeError(f"scoring failed:\n{msg}")
    sae = int(nums[0])
    result = {"hidden": len(hidden), "sae": sae, "mae": sae / len(hidden) if hidden else None,
              "proved": False}
    (out / "score.json").write_text(json.dumps(result, indent=1) + "\n")
    return result

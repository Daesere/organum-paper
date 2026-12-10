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
from decimal import Decimal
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
# A label is written in Lean as `«label»`, so any text without guillemets or line breaks will do.
LABEL = re.compile(r"[^«»\n\r]+\Z")


def _condition(v):
    """A condition's value as the store holds it: a number (int), a label (str), or a finite set
    of labels (list of str, kept sorted and without repeats)."""
    if isinstance(v, bool) or not isinstance(v, (int, str, list, tuple)):
        raise ValueError(f"condition value {v!r} is not an integer, a label or a list of labels")
    if isinstance(v, (list, tuple)):
        if not all(isinstance(x, str) for x in v):
            raise ValueError(f"condition value {v!r}: a set holds labels only")
        return tuple(sorted(set(v)))
    return v


def coarsest_exponent(values) -> int:
    """The coarsest power-of-ten unit that makes every value whole: the largest `k` such that every
    value is a whole multiple of `10 ** k`. A value is read as the shortest decimal that gives the
    same float (a float) or as written (a `str` or `Decimal`); an `int` is exact. Zero is whole at
    every scale, so a set of zeros gives `0`. The same rule serves every value set and every numeric
    condition; nothing is chosen per field."""
    ks = []
    for v in values:
        if isinstance(v, bool):
            raise ValueError("a boolean is not a number")
        d = Decimal(repr(v)) if isinstance(v, float) else Decimal(v)
        if not d.is_finite():
            raise ValueError(f"{v!r} is not a finite number")
        if d != 0:
            t = d.normalize().as_tuple()
            ks.append(t.exponent)
    return min(ks) if ks else 0


def whole_numbers(values) -> tuple[int, list[int]]:
    """`(k, ints)`: the exponent from `coarsest_exponent` and each value as a whole number of
    `10 ** k`, in order. Exact (decimal arithmetic), so `ints[i] * 10 ** k` is the value."""
    values = list(values)
    k = coarsest_exponent(values)
    out = []
    for v in values:
        d = Decimal(repr(v)) if isinstance(v, float) else Decimal(v)
        n = d.scaleb(-k)
        assert n == n.to_integral_value()
        out.append(int(n))
    return k, out


def _from_json(v):
    """As before labels existed, a number written as text or as a whole float reads as an
    integer; any other text is a label."""
    if isinstance(v, str) and re.fullmatch(r"\s*[+-]?\d+\s*", v):
        return int(v)
    if isinstance(v, float) and v.is_integer():
        return int(v)
    return v


def _kind(v) -> str:
    return "set" if isinstance(v, tuple) else "label" if isinstance(v, str) else "number"


@dataclass(frozen=True)
class Row:
    """One observation as the store holds it. Values are integers in the challenge's unit;
    conditions are integers, labels or finite sets of labels."""
    id: int
    feat: dict[str, int | str | tuple[str, ...]]
    value: int
    source: int
    kind: str = "measurement"
    derived_from: tuple[int, ...] = ()

    def __post_init__(self):
        object.__setattr__(self, "feat", {k: _condition(v) for k, v in self.feat.items()})

    @staticmethod
    def from_dict(d: dict) -> "Row":
        r = Row(int(d["id"]), {str(k): _from_json(v) for k, v in d["feat"].items()}, int(d["value"]),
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
    """Which cases are withheld, and which withheld case is hidden. Seeded from the groups'
    digest and `seed`, so it is reproducible and cannot be made before the groups are fixed."""
    seed: int
    groups_digest: str
    fraction: float
    withheld: dict[str, list[int]] = field(default_factory=dict)
    hidden: dict[str, int] = field(default_factory=dict)

    def hidden_ids(self) -> set[int]:
        return set(self.hidden.values())

    def withheld_ids(self) -> set[int]:
        return {i for v in self.withheld.values() for i in v}


def draw(groups: Groups, fraction: float, seed: int) -> Draw:
    """Withhold `round(fraction * n)` cases of each group of size n, keeping at least one
    revealed, then hide one withheld case of each group, each equally likely. The other withheld
    cases are the calibration cases."""
    if not 0 < fraction < 1:
        raise ValueError("fraction must be strictly between 0 and 1")
    rng = random.Random(f"{groups.digest}:{seed}")
    withheld, hidden = {}, {}
    for key, ids in groups.members.items():
        k = min(round(fraction * len(ids)), len(ids) - 1)
        withheld[key] = sorted(rng.sample(ids, k))
        if withheld[key]:
            hidden[key] = rng.choice(withheld[key])
    return Draw(seed, groups.digest, fraction, withheld, hidden)


def _lean_value(name: str, v) -> str:
    """A condition's value as a Lean term: a label is a constructor of `Challenge.Label.<name>`."""
    if isinstance(v, tuple):
        return f"({{{', '.join(_lean_value(name, x) for x in v)}}} : Finset Challenge.Label.{name})" if v \
            else f"(∅ : Finset Challenge.Label.{name})"
    if isinstance(v, str):
        return f"Challenge.Label.{name}.«{v}»"
    return str(v)


def _lean_feat(r: Row, names: list[str]) -> str:
    return ", ".join(f"{k} := {_lean_value(k, r.feat[k])}" for k in names)


def _conditions(rows: list[Row], names: list[str]) -> dict[str, tuple[str, list[str]]]:
    """Each condition's kind, and for labels and sets the labels it takes in any row (revealed or
    withheld), sorted. A condition must have one kind in every row."""
    out = {}
    for nm in names:
        kinds = {_kind(r.feat[nm]) for r in rows}
        if len(kinds) != 1:
            raise ValueError(f"condition {nm!r} mixes kinds: {sorted(kinds)}")
        kind = kinds.pop()
        labels = sorted({x for r in rows for x in (r.feat[nm] if kind == "set" else (r.feat[nm],))}) \
            if kind != "number" else []
        bad = [x for x in labels if not LABEL.match(x)]
        if bad:
            raise ValueError(f"condition {nm!r}: labels {bad} cannot be written in Lean")
        out[nm] = (kind, labels)
    return out


def _lean_obs(r: Row, names: list[str]) -> str:
    feat = _lean_feat(r, names)
    return (f"{{ id := ⟨{r.id}⟩, subject := PUnit.unit, property := PUnit.unit, conditions := {{ {feat} }}, "
            f"method := PUnit.unit, value := ⟨{r.value}⟩, source := ⟨{r.source}⟩, "
            f"kind := .{r.kind}, derivedFrom := [{', '.join(f'⟨{i}⟩' for i in r.derived_from)}] }}")


def _lean_list(name: str, rows: list[Row], names: list[str]) -> str:
    body = ",\n  ".join(_lean_obs(r, names) for r in rows)
    return f"def {name} : List (Organum.Obs PUnit PUnit Feat PUnit unit) := [\n  {body}\n]\n"


def _lean_str(x: str) -> str:
    return json.dumps(x, ensure_ascii=False)


def _lean_case(r: Row, names: list[str]) -> str:
    feat = _lean_feat(r, names)
    return f"(({{ {feat} }} : Challenge.Feat), ({r.value} : Int))"


def write_challenge(out: Path, rows: list[Row], groups: Groups, d: Draw, unit: str,
                    data_version: str, sources: dict[int, tuple[str, str]],
                    level: tuple[int, int] = (9, 10)) -> None:
    """Write `public/Challenge.lean` and `public/draw.json` (for the reasoner) and
    `private/withheld.json` (for the environment only). `sources` names every source number:
    number -> (name, locator). `level` is `(k, n)`: the band must cover k of n."""
    if d.groups_digest != groups.digest:
        raise ValueError("the draw was not made on these groups")
    k, n = level
    if not 0 <= k <= n or n <= 0:
        raise ValueError(f"level {k} of {n} is not 0 <= k <= n with n > 0")
    unnamed = sorted({r.source for r in rows} - set(sources))
    if unnamed:
        raise ValueError(f"source numbers with no entry in the source table: {unnamed}")
    names = sorted(rows[0].feat)
    for nm in names:
        if not NAME.match(nm):
            raise ValueError(f"feature name {nm!r} is not a plain Lean identifier")
    conds = _conditions(rows, names)
    label_types = []
    for nm, (kind, labels) in conds.items():
        if kind != "number":
            label_types += [f"/-- The labels of the condition `{nm}`. -/", f"inductive Label.{nm} where",
                            *[f"  | «{x}»" for x in labels], "  deriving DecidableEq, Repr", ""]
    field_type = {"number": lambda nm: "Int", "label": lambda nm: f"Label.{nm}",
                  "set": lambda nm: f"Finset Label.{nm}"}
    # `Finset` has no safe `Repr`, so a structure with a set condition derives only `DecidableEq`.
    has_set = any(kind == "set" for kind, _ in conds.values())
    wid = d.withheld_ids()
    by_id = {r.id: r for r in rows}
    shown = [r for r in sorted(rows, key=lambda r: r.id) if r.id not in wid]
    revealed = {key: [i for i in ids if i not in wid] for key, ids in groups.members.items()}
    report = {"data version": data_version, "seed": d.seed, "fraction": d.fraction,
              "groups digest": groups.digest, "grouped by": list(groups.by),
              "level": {"k": k, "n": n}, "hypothesis": "uniformAmongWithheld",
              "groups": {key: {"size": len(ids), "revealed": revealed[key],
                               "withheld": len(d.withheld[key])}
                         for key, ids in groups.members.items()},
              "revealed": len(shown), "withheld": len(wid), "hidden": len(d.hidden)}
    pub, priv = out / "public", out / "private"
    pub.mkdir(parents=True, exist_ok=True)
    priv.mkdir(parents=True, exist_ok=True)
    used = sorted({r.source for r in rows})
    table = ",\n  ".join(f"{{ source := ⟨{i}⟩, name := {_lean_str(sources[i][0])}, "
                          f"locator := {_lean_str(sources[i][1])} }}" for i in used)
    gdraw = ",\n  ".join(f"⟨{_lean_str(key)}, [{', '.join(map(str, revealed[key]))}], "
                         f"{len(d.withheld[key])}⟩" for key in groups.members)
    lines = ["import Organum", "", "/-!", "# Challenge", "",
             "In `Answer.lean`, give `def predictor : Challenge.Blank` and, optionally,",
             "`def width : Challenge.Width`. The environment builds the band from them and the",
             "withheld cases through a theorem whose premise is `Challenge.hypothesis`, and",
             "scores it by interval score on the hidden cases.", "",
             "## The draw, as reported by the environment", "", "```",
             *json.dumps(report, indent=1, sort_keys=True).splitlines(), "```", "-/", "",
             "namespace Challenge", "", *label_types, "/-- The conditions of a case. -/", "structure Feat where",
             *[f"  {nm} : {field_type[conds[nm][0]](nm)}" for nm in names],
             "  deriving DecidableEq" if has_set else "  deriving Repr", "",
             "/-- The conditions fill the conditions slot of an observation. -/",
             "instance : Organum.Conditions Feat := ⟨⟩", "",
             "/-- The unit of every value. -/", f"def unit : Organum.U := {unit}", "",
             "/-- The statement, with its blank: a predictor is a term of this type. -/",
             "abbrev Blank : Type := Feat → Organum.Qty unit", "",
             "/-- An optional width: the band at `x` is scaled by `width x` (`0` counts as `1`). -/",
             "abbrev Width : Type := Feat → Nat", "",
             f"/-- The level: the band must cover {k} of {n}. -/",
             f"def level : Organum.Level := ⟨{k}, {n}, by decide, by decide⟩", "",
             "/-- The environment's hypothesis: in each group, the hidden case is equally likely",
             "to be any one of the group's withheld cases. -/",
             "def hypothesis : Organum.DrawHypothesis := .uniformAmongWithheld", "",
             "/-- How the hidden results were drawn: groups fixed first, then each split into",
             "revealed and withheld cases. -/",
             f"def draw : Organum.Draw := ⟨{_lean_str(groups.digest)}, {d.seed}, [\n  {gdraw}\n]⟩", "",
             "/-- The named sources. -/",
             f"def sources : List Organum.SourceEntry := [\n  {table}\n]", "",
             "/-- The revealed observations: the fitting part of every group. -/",
             _lean_list("revealed", shown, names),
             "end Challenge", ""]
    (pub / "Challenge.lean").write_text("\n".join(lines))
    (pub / "draw.json").write_text(json.dumps(report, indent=1, sort_keys=True) + "\n")
    groups_priv = {key: {"calibration": [asdict(by_id[i]) for i in d.withheld[key] if i != d.hidden.get(key)],
                         "hidden": asdict(by_id[d.hidden[key]])}
                   for key in groups.members if key in d.hidden}
    (priv / "withheld.json").write_text(json.dumps(groups_priv, indent=1) + "\n")
    (priv / "meta.json").write_text(json.dumps({"features": names, "level": [k, n]}) + "\n")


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


# The proved routes to `Organum.Valid`: name -> (the method, built from the answer, and the proof).
# Acceptance is a term of `Organum.Valid Challenge.hypothesis Challenge.level method`, so a second
# route is one more entry here, with its own method and proof.
ROUTES = {
    "conformal": ("Organum.Conformal.band Challenge.level (fun x ↦ (Answer.predictor x).v) {width}",
                  "Organum.Conformal.band_valid _ _ _"),
}
WIDTH = re.compile(r"(?m)^\s*(?:noncomputable\s+)?(?:def|abbrev)\s+width\b")

# Run in the check file: an answer may not declare anything whose type names a draw hypothesis or
# a likelihood statement. The environment states the hypothesis; the answer gives a predictor.
NO_HYPOTHESIS = """open Lean Elab Command in
/-- Fail if a declaration of the answer has a type naming a draw hypothesis or `Organum.Valid`. -/
elab "#check_answer_states_no_hypothesis" : command => do
  let env ← getEnv
  for (name, info) in env.constants.map₁.toList do
    let some idx := env.getModuleIdxFor? name | continue
    unless env.header.moduleNames[idx.toNat]! == `Answer do continue
    if info.type.getUsedConstants.any
        (fun c => (`Organum.DrawHypothesis).isPrefixOf c || c == `Organum.Valid) then
      throwError "the answer states a draw hypothesis or a likelihood: {name}"

#check_answer_states_no_hypothesis
"""


def _method(answer_text: str, route: str = "conformal") -> str:
    width = "Answer.width" if WIDTH.search(answer_text) else "(fun _ ↦ 1)"
    return ROUTES[route][0].format(width=width)


def check(out: Path, answer_text: str, lean: Lean, route: str = "conformal") -> dict:
    """Accept an answer only if it compiles, gives a predictor (and optionally a width) of the
    types the challenge states, states no draw hypothesis of its own, and the band built from it
    has a proof of `Organum.Valid Challenge.hypothesis Challenge.level _` resting only on Lean's
    standard axioms. Every statement checked is written here, never by the answer."""
    pub, work = out / "public", out / "work"
    work.mkdir(exist_ok=True)
    (work / "accepted.json").unlink(missing_ok=True)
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
    method = _method(answer_text, route)
    has_width = WIDTH.search(answer_text) is not None
    (work / "Check.lean").write_text(
        "import Answer\n\n" + NO_HYPOTHESIS + "\n"
        "noncomputable example : Challenge.Blank := Answer.predictor\n"
        + ("noncomputable example : Challenge.Width := Answer.width\n" if has_width else "")
        + f"\ntheorem accepted : Organum.Valid Challenge.hypothesis Challenge.level\n    ({method}) :=\n"
        f"  {ROUTES[route][1]}\n\n#print axioms accepted\n")
    rc, msg = lean.compile(work / "Check.lean", None, work)
    if "states a draw hypothesis" in msg:
        return {"accepted": False, "reason": "the answer states its own draw hypothesis", "log": msg}
    ax = _axioms(msg, "accepted")
    if rc or ax is None:
        return {"accepted": False, "reason": "no proof of the likelihood statement for this answer", "log": msg}
    if ax - STANDARD_AXIOMS:
        return {"accepted": False, "reason": f"non-standard axioms: {sorted(ax - STANDARD_AXIOMS)}"}
    result = {"accepted": True, "route": route, "width": has_width, "axioms": sorted(ax)}
    (work / "accepted.json").write_text(json.dumps({**result, "method": method}) + "\n")
    return result


def score(out: Path, lean: Lean) -> dict:
    """The band's mean interval score on the hidden cases whose band is bounded, with the number
    of unbounded bands (whole line, infinite score) beside it. The bands are built in Lean from the answer
    and each group's calibration cases, and scored there by `Organum.intervalScore`, by `#eval`
    (calculated, not proved). An answer with no accepted likelihood proof gets no score."""
    work, priv = out / "work", out / "private"
    acc = work / "accepted.json"
    if not acc.exists():
        raise RuntimeError("no accepted likelihood proof: the answer gets no score")
    method = json.loads(acc.read_text())["method"]
    meta = json.loads((priv / "meta.json").read_text())
    names, (k, n) = meta["features"], meta["level"]
    groups = json.loads((priv / "withheld.json").read_text())
    cases = []
    for g in groups.values():
        cal = ", ".join(_lean_case(Row.from_dict(r), names) for r in g["calibration"])
        cases.append(f"([{cal}], {_lean_case(Row.from_dict(g['hidden']), names)})")
    body = ",\n  ".join(cases)
    src = ["import Answer", "",
           "/-- Each group's calibration cases and its hidden case. -/",
           f"def withheld : List (List (Challenge.Feat × Int) × (Challenge.Feat × Int)) := [\n  {body}\n]", "",
           f"def method : Organum.Method Challenge.Feat := {method}", "",
           "#eval show IO Unit from do",
           "  for (cal, h) in withheld do",
           "    match method cal h.1 with",
           "    | none => IO.println s!\"none {h.2}\"",
           "    | some (lo, hi) => IO.println s!\"{lo} {hi} {h.2} "
           "{(Organum.intervalScore Challenge.level (some (lo, hi)) h.2).getD 0}\"", ""]
    (priv / "Score.lean").write_text("\n".join(src))
    rc, msg = lean.compile(priv / "Score.lean", None, work)
    lines = [ln.split() for ln in msg.splitlines() if re.fullmatch(r"(none|-?\d+ -?\d+) -?\d+( \d+)?", ln)]
    if rc or len(lines) != len(groups):
        raise RuntimeError(f"scoring failed:\n{msg}")
    bounded = [tuple(map(int, ln)) for ln in lines if ln[0] != "none"]
    covered = sum(1 for lo, hi, y, _ in bounded if lo <= y <= hi) + (len(lines) - len(bounded))
    # The mean is over the bounded bands only (an unbounded band's score is infinite), so the
    # number of unbounded bands is always reported beside it.
    total = sum(sc for *_, sc in bounded)
    mean = total / ((n - k) * len(bounded)) if bounded and n > k else None
    result = {"hidden": len(lines), "level": [k, n], "covered": covered,
              "interval score": mean, "unbounded": len(lines) - len(bounded), "proved": False}
    (out / "score.json").write_text(json.dumps(result, indent=1) + "\n")
    return result

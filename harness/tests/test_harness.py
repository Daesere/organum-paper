import json
import shutil
from pathlib import Path

import pytest

from organum_harness import core, tables
from organum_harness.__main__ import PACKAGE


def rows(n_groups=3, per=5):
    """Value = 10 * a + b exactly, so `explain` below has zero error."""
    out, i = [], 0
    for a in range(n_groups):
        for b in range(per):
            out.append(core.Row(i, {"a": a, "b": b}, 10 * a + b, source=1 + i % 2))
            i += 1
    return out


# groups and draw

def test_groups_do_not_depend_on_row_order():
    r = rows()
    assert core.fix_groups(r, ["a"]) == core.fix_groups(list(reversed(r)), ["a"])


def test_groups_partition_rows():
    g = core.fix_groups(rows(), ["a"])
    assert len(g.members) == 3 and sorted(i for v in g.members.values() for i in v) == list(range(15))


def test_groups_refuse_bad_input():
    r = rows()
    with pytest.raises(ValueError):
        core.fix_groups(r + [r[0]], ["a"])
    with pytest.raises(ValueError):
        core.fix_groups(r, ["c"])
    with pytest.raises(ValueError):
        core.fix_groups(r + [core.Row(99, {"a": 0}, 0, 1)], ["a"])


def test_draw_is_reproducible_and_seeded():
    g = core.fix_groups(rows(4, 10), ["a"])
    assert core.draw(g, 0.3, 7) == core.draw(g, 0.3, 7)
    assert core.draw(g, 0.3, 7).hidden != core.draw(g, 0.3, 8).hidden


def test_draw_depends_on_the_fixed_groups():
    r = rows(4, 10)
    g1, g2 = core.fix_groups(r, ["a"]), core.fix_groups(r[:-1], ["a"])
    assert core.draw(g1, 0.3, 7).groups_digest != core.draw(g2, 0.3, 7).groups_digest


def test_draw_keeps_one_revealed_per_group():
    g = core.fix_groups(rows(3, 2), ["a"])
    d = core.draw(g, 0.9, 1)
    for k, ids in g.members.items():
        assert len(d.hidden[k]) == len(ids) - 1
    with pytest.raises(ValueError):
        core.draw(g, 1.0, 1)


# challenge

SOURCES = {1: ("Smith 2020", "doi:10.0000/a"), 2: ("Jones \"2021\"", "https://example.org/b")}


def make(tmp_path, seed=3, r=None):
    r = r or rows()
    g = core.fix_groups(r, ["a"])
    d = core.draw(g, 0.4, seed)
    core.write_challenge(tmp_path, r, g, d, "Organum.U.one", "toy-v1", SOURCES)
    return r, g, d


def test_challenge_reports_the_draw_and_hides_hidden_values(tmp_path):
    r, g, d = make(tmp_path)
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    report = json.loads((tmp_path / "public" / "draw.json").read_text())
    assert report["seed"] == 3 and report["groups digest"] == g.digest
    assert report["hidden ids"] == sorted(d.hidden_ids()) and g.digest in text
    hidden = json.loads((tmp_path / "private" / "hidden.json").read_text())
    assert sorted(h["id"] for h in hidden) == sorted(d.hidden_ids())
    for h in hidden:
        assert f"id := ⟨{h['id']}⟩" not in text
    for x in r:
        if x.id not in d.hidden_ids():
            assert f"id := ⟨{x.id}⟩" in text


def test_challenge_refuses_a_draw_on_other_groups(tmp_path):
    r = rows()
    g = core.fix_groups(r, ["a"])
    d = core.draw(core.fix_groups(r, ["b"]), 0.4, 1)
    with pytest.raises(ValueError):
        core.write_challenge(tmp_path, r, g, d, "Organum.U.one", "v", SOURCES)


def test_challenge_refuses_an_unnamed_source(tmp_path):
    r = rows() + [core.Row(99, {"a": 0, "b": 9}, 9, source=7)]
    g = core.fix_groups(r, ["a"])
    with pytest.raises(ValueError, match="7"):
        core.write_challenge(tmp_path, r, g, core.draw(g, 0.4, 1), "Organum.U.one", "v", SOURCES)


def test_challenge_states_the_blank_the_draw_and_the_sources(tmp_path):
    _, g, d = make(tmp_path)
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    assert "abbrev Blank : Type := Feat → Organum.Qty unit" in text
    assert f'def draw : Organum.Draw := ⟨"{g.digest}", 3, [' in text
    assert 'source := ⟨1⟩, name := "Smith 2020", locator := "doi:10.0000/a"' in text


def test_wellformed_is_not_required(tmp_path):
    """A simulation, and a copy that names no original (not WellFormed), are both accepted."""
    r = rows()
    r[0] = core.Row(0, r[0].feat, r[0].value, 1, kind="simulation")
    r[1] = core.Row(1, r[1].feat, r[1].value, 1, kind="copy")
    make(tmp_path, r=r)
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    hidden = {h["id"]: h["kind"] for h in json.loads((tmp_path / "private" / "hidden.json").read_text())}
    for i, kind in ((0, "simulation"), (1, "copy")):
        assert hidden.get(i) == kind or f"id := ⟨{i}⟩, feat := {{ a := 0, b := {i} }}, value := ⟨{i}⟩, source := ⟨1⟩, kind := .{kind}" in text


def test_forbidden_words_are_refused_before_compiling(tmp_path):
    class NoLean:
        def compile(self, *a, **k):
            raise AssertionError("must not compile")
    make(tmp_path)
    for t in ("def explain : Challenge.Feat → Organum.Qty Challenge.unit := sorry",
              "axiom explain : Challenge.Feat → Organum.Qty Challenge.unit",
              "macro \"explain\" : term => `(0)"):
        assert not core.check(tmp_path, t, NoLean())["accepted"]


# compiling, against the real package

lean_only = pytest.mark.skipif(shutil.which("lake") is None or not (PACKAGE / ".lake" / "build").is_dir(),
                               reason="needs `lake build` in the Organum package")
GOOD = "def explain (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨10 * f.a + f.b⟩"


@lean_only
def test_good_answer_is_accepted_and_scored_on_hidden_cases(tmp_path):
    _, _, d = make(tmp_path)
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, GOOD, lean)["accepted"]
    s = core.score(tmp_path, lean)
    assert s == {"hidden": len(d.hidden_ids()), "sae": 0, "mae": 0.0, "proved": False}


@lean_only
def test_score_is_the_sum_of_absolute_errors(tmp_path):
    _, _, d = make(tmp_path)
    lean = core.Lean(PACKAGE)
    off = "def explain (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨10 * f.a + f.b + 2⟩"
    assert core.check(tmp_path, off, lean)["accepted"]
    assert core.score(tmp_path, lean)["sae"] == 2 * len(d.hidden_ids())


@lean_only
def test_answers_that_should_fail_do(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    wrong_unit = "def explain (f : Challenge.Feat) : Organum.Qty Organum.U.percent := ⟨f.a⟩"
    no_compile = "def explain (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨f.c⟩"
    choice = ("noncomputable def explain (_ : Challenge.Feat) : Organum.Qty Challenge.unit :=\n"
              "  Classical.choice ⟨⟨0⟩⟩")
    r = core.check(tmp_path, wrong_unit, lean)
    assert not r["accepted"] and "type" in r["reason"]
    assert not core.check(tmp_path, no_compile, lean)["accepted"]
    assert core.check(tmp_path, choice, lean) == {"accepted": True, "axioms": ["Classical.choice"]}


@lean_only
def test_standard_axioms_accepted_others_rejected_after_compiling(tmp_path):
    """Gets past the word screen, so the axiom check after compiling decides."""
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    three = ("theorem t : ∀ p : Prop, p ∨ ¬p := fun p ↦ Classical.em p\n"
             "noncomputable def explain (_ : Challenge.Feat) : Organum.Qty Challenge.unit :=\n"
             "  have _ := t; ⟨0⟩")
    r = core.check(tmp_path, three, lean)
    assert r == {"accepted": True, "axioms": ["Classical.choice", "Quot.sound", "propext"]}
    for bad, ax in (("sorryAx Int false", "sorryAx"), ("have _ : 2 + 2 = 4 := (by decide +native); 0", "_native.decide")):
        t = f"def explain (_ : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨{bad}⟩"
        r = core.check(tmp_path, t, lean)
        assert not r["accepted"] and ax in r["reason"], r


@lean_only
def test_source_table_names_source_numbers(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, GOOD, lean)["accepted"]
    work = tmp_path / "work"
    (work / "Names.lean").write_text(
        "import Challenge\n#eval ((Organum.Source.lookup Challenge.sources ⟨2⟩).map (·.name))\n"
        "#eval decide Challenge.draw.WellFormed\n")
    rc, out = lean.compile(work / "Names.lean", None, work)
    assert rc == 0 and 'some "Jones \\"2021\\""' in out and "true" in out, out


# tables

def test_tables_rebuild_from_stored_results(tmp_path):
    tpl = (PACKAGE / "experiments" / "TEMPLATE.md").read_text()
    for name, res in (("e1", [{"seed": 1, "mae": 0.5}, {"seed": 2, "mae": 0.25}]), ("e2", None)):
        (tmp_path / name).mkdir()
        (tmp_path / name / "experiment.md").write_text(tpl.replace("NAME", name))
        if res is not None:
            (tmp_path / name / "results.json").write_text(json.dumps(res))
    paths = tables.rebuild(tmp_path)
    assert [p.name for p in paths] == ["table.md", "table.md", "TABLES.md"]
    t1 = (tmp_path / "e1" / "table.md").read_text()
    assert "| seed | mae |" in t1 and "| 2 | 0.25 |" in t1
    assert "(no results)" in (tmp_path / "e2" / "table.md").read_text()
    top = (tmp_path / "TABLES.md").read_text()
    assert "| e1 |" in top and "| e2 |" in top
    first = top
    tables.rebuild(tmp_path)
    assert (tmp_path / "TABLES.md").read_text() == first


def test_template_has_every_field(tmp_path):
    p = tmp_path / "experiment.md"
    p.write_text((PACKAGE / "experiments" / "TEMPLATE.md").read_text())
    assert set(tables.read_experiment(p)) >= set(tables.FIELDS)
    p.write_text("## Question\n\nx\n")
    with pytest.raises(ValueError):
        tables.read_experiment(p)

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
        assert len(d.withheld[k]) == len(ids) - 1 and d.hidden[k] in d.withheld[k]
    with pytest.raises(ValueError):
        core.draw(g, 1.0, 1)


# challenge

SOURCES = {1: ("Smith 2020", "doi:10.0000/a"), 2: ("Jones \"2021\"", "https://example.org/b")}


def make(tmp_path, seed=3, r=None, level=(1, 2)):
    """Groups of 5, 2 withheld in each: one calibration case and one hidden."""
    r = r or rows()
    g = core.fix_groups(r, ["a"])
    d = core.draw(g, 0.4, seed)
    core.write_challenge(tmp_path, r, g, d, "Organum.U.one", "toy-v1", SOURCES, level)
    return r, g, d


def test_draw_hides_one_withheld_case_per_group_each_equally_often():
    g = core.fix_groups(rows(1, 5), ["a"])
    key = next(iter(g.members))
    counts = {}
    for seed in range(4000):
        d = core.draw(g, 0.6, seed)
        pos = d.withheld[key].index(d.hidden[key])
        counts[pos] = counts.get(pos, 0) + 1
    assert sorted(counts) == [0, 1, 2] and all(abs(c - 4000 / 3) < 150 for c in counts.values())


def test_challenge_reports_the_draw_and_hides_withheld_cases(tmp_path):
    r, g, d = make(tmp_path)
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    report = json.loads((tmp_path / "public" / "draw.json").read_text())
    assert report["seed"] == 3 and report["groups digest"] == g.digest and g.digest in text
    assert report["hypothesis"] == "uniformAmongWithheld" and report["level"] == {"k": 1, "n": 2}
    assert "hidden ids" not in report and report["hidden"] == 3 and report["withheld"] == 6
    for key, ids in g.members.items():
        assert report["groups"][key]["revealed"] == [i for i in ids if i not in d.withheld[key]]
    withheld = json.loads((tmp_path / "private" / "withheld.json").read_text())
    for key, w in withheld.items():
        assert w["hidden"]["id"] == d.hidden[key]
        assert sorted([c["id"] for c in w["calibration"]] + [d.hidden[key]]) == d.withheld[key]
    for x in r:
        assert (f"id := ⟨{x.id}⟩" in text) == (x.id not in d.withheld_ids())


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
    assert "def hypothesis : Organum.DrawHypothesis := .uniformAmongWithheld" in text
    assert "def level : Organum.Level := ⟨1, 2, by decide, by decide⟩" in text
    assert f'def draw : Organum.Draw := ⟨"{g.digest}", 3, [' in text
    assert 'source := ⟨1⟩, name := "Smith 2020", locator := "doi:10.0000/a"' in text


def test_wellformed_is_not_required(tmp_path):
    """A simulation, and a copy that names no original (not WellFormed), are both accepted."""
    r = rows()
    r[0] = core.Row(0, r[0].feat, r[0].value, 1, kind="simulation")
    r[1] = core.Row(1, r[1].feat, r[1].value, 1, kind="copy")
    make(tmp_path, r=r)
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    w = json.loads((tmp_path / "private" / "withheld.json").read_text())
    hidden = {c["id"]: c["kind"] for g in w.values() for c in g["calibration"] + [g["hidden"]]}
    for i, kind in ((0, "simulation"), (1, "copy")):
        assert hidden.get(i) == kind or f"id := ⟨{i}⟩, subject := PUnit.unit, property := PUnit.unit, conditions := {{ a := 0, b := {i} }}, method := PUnit.unit, value := ⟨{i}⟩, source := ⟨1⟩, kind := .{kind}" in text


def test_forbidden_words_are_refused_before_compiling(tmp_path):
    class NoLean:
        def compile(self, *a, **k):
            raise AssertionError("must not compile")
    make(tmp_path)
    for t in ("def predictor : Challenge.Feat → Organum.Qty Challenge.unit := sorry",
              "axiom predictor : Challenge.Feat → Organum.Qty Challenge.unit",
              "macro \"predictor\" : term => `(0)"):
        assert not core.check(tmp_path, t, NoLean())["accepted"]


# compiling, against the real package

lean_only = pytest.mark.skipif(shutil.which("lake") is None or not (PACKAGE / ".lake" / "build").is_dir(),
                               reason="needs `lake build` in the Organum package")
GOOD = "def predictor (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨10 * f.a + f.b⟩"
OFF = "def predictor (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨10 * f.a + f.b + 2⟩"
ALL3 = ["Classical.choice", "Quot.sound", "propext"]


@lean_only
def test_a_predictor_is_accepted_and_scored_by_interval_score(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, GOOD, lean) == {"accepted": True, "route": "conformal", "width": False,
                                                "axioms": ALL3}
    assert core.score(tmp_path, lean) == {"hidden": 3, "level": [1, 2], "covered": 3, "interval score": 0.0,
                                          "unbounded": 0, "proved": False}
    # Off by 2 everywhere: radius 2, so the band is [y, y + 4] on every hidden case.
    assert core.check(tmp_path, OFF, lean)["accepted"]
    assert core.score(tmp_path, lean)["interval score"] == 4.0


@lean_only
def test_unbounded_bands_are_counted_beside_the_mean(tmp_path):
    """Level 9 of 10: the group with 9 calibration cases gets a bounded band, the group with 1
    gets the whole line. The mean is over the bounded band, with the unbounded one counted."""
    r = ([core.Row(i, {"a": 0, "b": i}, i, 1) for i in range(25)]
         + [core.Row(25 + j, {"a": 1, "b": j}, 10 + j, 1) for j in range(5)])
    make(tmp_path, r=r, level=(9, 10))
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, GOOD, lean)["accepted"]
    s = core.score(tmp_path, lean)
    assert s == {"hidden": 2, "level": [9, 10], "covered": 2, "interval score": 0.0, "unbounded": 1,
                 "proved": False}
    assert list(s).index("unbounded") == list(s).index("interval score") + 1
    t = tables.markdown_table([s])
    assert "| interval score | unbounded |" in t and "| 0 | 1 |" in t


@lean_only
def test_computable_predictor_using_classical_em_is_accepted_and_scored(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    t = ("theorem t : ∀ p : Prop, p ∨ ¬p := fun p ↦ Classical.em p\n"
         "def predictor (f : Challenge.Feat) : Organum.Qty Challenge.unit :=\n"
         "  have _ := t; ⟨10 * f.a + f.b⟩")
    assert core.check(tmp_path, t, lean) == {"accepted": True, "route": "conformal", "width": False,
                                             "axioms": ALL3}
    assert core.score(tmp_path, lean)["interval score"] == 0.0


@lean_only
def test_a_width_scales_the_band(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    t = OFF + "\ndef width (_ : Challenge.Feat) : Nat := 4"
    assert core.check(tmp_path, t, lean)["width"]
    # Scores are ⌈2 / 4⌉ = 1, so the radius is 1 and the band is f ± 4: width 8, still covered.
    assert core.score(tmp_path, lean)["interval score"] == 8.0


@lean_only
def test_an_answer_that_states_its_own_draw_hypothesis_is_rejected(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    own = ("def hypothesis : Organum.DrawHypothesis := .uniformAmongWithheld\n"
           "theorem mine : Organum.Valid hypothesis Challenge.level\n"
           "    (Organum.Conformal.band Challenge.level (fun (_ : Challenge.Feat) ↦ (0 : Int)) (fun _ ↦ 1)) :=\n"
           "  Organum.Conformal.band_valid _ _ _")
    for extra in (own, "def hypothesis : Organum.DrawHypothesis := .uniformAmongWithheld"):
        r = core.check(tmp_path, GOOD + "\n" + extra, lean)
        assert r["accepted"] is False and r["reason"] == "the answer states its own draw hypothesis", r
    assert core.check(tmp_path, GOOD, lean)["accepted"]


@lean_only
def test_an_answer_that_refers_to_a_withheld_case_does_not_compile(tmp_path):
    _, _, d = make(tmp_path)
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, GOOD, lean)["accepted"]
    core.score(tmp_path, lean)  # the scoring file, which names the withheld cases, now exists
    for name in ("Challenge.withheld", "withheld", "Challenge.hidden", "Challenge.calibration"):
        t = f"def predictor (_ : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨{name}.length⟩"
        r = core.check(tmp_path, t, lean)
        assert r["reason"] == "answer did not compile" and "Unknown identifier" in r["log"], r
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    assert all(f"id := ⟨{i}⟩" not in text for i in d.withheld_ids())


@lean_only
def test_no_accepted_proof_no_score(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, GOOD, lean)["accepted"]
    wrong = "def predictor (f : Challenge.Feat) : Organum.Qty Organum.U.percent := ⟨f.a⟩"
    r = core.check(tmp_path, wrong, lean)
    assert not r["accepted"] and "likelihood" in r["reason"]
    with pytest.raises(RuntimeError, match="no score"):
        core.score(tmp_path, lean)


@lean_only
def test_answers_that_should_fail_do(tmp_path):
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    no_compile = "def predictor (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨f.c⟩"
    no_predictor = "def explain (f : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨f.a⟩"
    assert not core.check(tmp_path, no_compile, lean)["accepted"]
    assert not core.check(tmp_path, no_predictor, lean)["accepted"]


@lean_only
def test_standard_axioms_accepted_others_rejected_after_compiling(tmp_path):
    """Gets past the word screen, so the axiom check after compiling decides."""
    make(tmp_path)
    lean = core.Lean(PACKAGE)
    for bad, ax in (("sorryAx Int false", "sorryAx"), ("have _ : 2 + 2 = 4 := (by decide +native); 0", "_native.decide")):
        t = f"def predictor (_ : Challenge.Feat) : Organum.Qty Challenge.unit := ⟨{bad}⟩"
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


def test_score_tables_keep_the_unbounded_count_beside_the_mean():
    recs = [{"interval score": 2.5, "seed": 1, "unbounded": 3}, {"seed": 2, "interval score": 1.0, "unbounded": 0}]
    t = tables.markdown_table(recs)
    assert t.splitlines()[0] == "| interval score | unbounded | seed |"
    with pytest.raises(ValueError, match="unbounded"):
        tables.markdown_table([{"seed": 1, "interval score": 2.5}])


def test_template_has_every_field(tmp_path):
    p = tmp_path / "experiment.md"
    p.write_text((PACKAGE / "experiments" / "TEMPLATE.md").read_text())
    assert set(tables.read_experiment(p)) >= set(tables.FIELDS)
    p.write_text("## Question\n\nx\n")
    with pytest.raises(ValueError):
        tables.read_experiment(p)


# categorical conditions

def cat_rows():
    """Value = 10 * a + (5 if phase is fcc) + number of elements: zero error for CAT_GOOD."""
    out = []
    for i in range(12):
        a, phase = i % 3, ("fcc", "bcc")[i % 2]
        els = (["Fe"], ["Fe", "Ni"], ["Ni", "Fe", "Ni"])[i % 3]
        out.append(core.Row(i, {"a": a, "phase": phase, "els": els},
                            10 * a + (5 if phase == "fcc" else 0) + len(set(els)), 1))
    return out


CAT_GOOD = ("def predictor (f : Challenge.Feat) : Organum.Qty Challenge.unit :=\n"
            "  ⟨10 * f.a + (match f.phase with | .«fcc» => 5 | .«bcc» => 0) + f.els.card⟩")


def test_conditions_can_be_labels_and_finite_sets(tmp_path):
    r = cat_rows()
    assert r[2].feat["els"] == ("Fe", "Ni")  # a set: sorted, without repeats
    make(tmp_path, r=r)
    text = (tmp_path / "public" / "Challenge.lean").read_text()
    assert "inductive Label.phase where\n  | «bcc»\n  | «fcc»\n  deriving DecidableEq, Repr" in text
    assert "  els : Finset Label.els\n  phase : Label.phase\n" in text
    assert "els := ({Challenge.Label.els.«Fe», Challenge.Label.els.«Ni»} : Finset Challenge.Label.els)" in text
    assert "phase := Challenge.Label.phase.«fcc»" in text or "phase := Challenge.Label.phase.«bcc»" in text


def test_numbers_read_from_json_as_before():
    row = core.Row.from_dict({"id": 1, "feat": {"a": "3", "b": 2.0, "c": "fcc", "d": ["x", "x"]},
                              "value": 0, "source": 1})
    assert row.feat == {"a": 3, "b": 2, "c": "fcc", "d": ("x",)}


def test_conditions_refuse_mixed_kinds_and_bad_values(tmp_path):
    r = rows()
    r[0] = core.Row(0, {"a": 0, "b": "zero"}, 0, 1)
    g = core.fix_groups(r, ["a"])
    with pytest.raises(ValueError, match="mixes kinds"):
        core.write_challenge(tmp_path, r, g, core.draw(g, 0.4, 1), "Organum.U.one", "v", SOURCES)
    for bad in (1.5, True, [1], "a«b"):
        with pytest.raises(ValueError):
            r2 = [core.Row(0, {"a": 0, "b": bad}, 0, 1)]
            core.write_challenge(tmp_path, r2, core.fix_groups(r2, ["a"]),
                                 core.draw(core.fix_groups(r2, ["a"]), 0.4, 1), "Organum.U.one", "v", SOURCES)


@lean_only
def test_a_predictor_on_labels_and_sets_is_accepted_and_scored(tmp_path):
    r = cat_rows()
    g = core.fix_groups(r, ["phase"])
    core.write_challenge(tmp_path, r, g, core.draw(g, 0.4, 3), "Organum.U.one", "v", SOURCES, (1, 2))
    lean = core.Lean(PACKAGE)
    assert core.check(tmp_path, CAT_GOOD, lean) == {"accepted": True, "route": "conformal", "width": False,
                                                    "axioms": ALL3}
    s = core.score(tmp_path, lean)
    assert s["hidden"] == 2 and s["interval score"] == 0.0 and s["unbounded"] == 0


def test_coarsest_unit_makes_every_value_whole():
    assert core.whole_numbers([1.5, 2.0, 0.25]) == (-2, [150, 200, 25])
    assert core.whole_numbers([1200, 300, 0]) == (2, [12, 3, 0])
    assert core.whole_numbers([0.0, 0.0]) == (0, [0, 0])
    assert core.whole_numbers([-0.5, 3]) == (-1, [-5, 30])
    k, n = core.whole_numbers([3.9223999999999997, 1.0])
    assert k == -16 and n == [39223999999999997, 10000000000000000]
    assert core.coarsest_exponent(["1.50", "2"]) == -1
    # shortest round-trip decimal, not the binary expansion (which would give -69 here)
    assert core.coarsest_exponent([5.921189464667501e-16]) == -31
    assert core.coarsest_exponent([0.1, 2.5e-05]) == -6
    with pytest.raises(ValueError):
        core.coarsest_exponent([float("nan")])
    with pytest.raises(ValueError):
        core.coarsest_exponent([True])


def test_reader_public_library_refuses_private(tmp_path):
    import pytest
    from organum_harness import reader
    bad = tmp_path / "private" / "x"
    bad.mkdir(parents=True)
    with pytest.raises(ValueError):
        reader.public_library(bad)
    ok = tmp_path / "lib"
    (ok / "Organum" / "private").mkdir(parents=True)
    (ok / "Organum.lean").write_text("import Organum.A")
    (ok / "Organum" / "A.lean").write_text("def a := 1")
    (ok / "Organum" / "private" / "B.lean").write_text("def hidden := 2")
    text = reader.public_library(ok)
    assert "def a" in text and "hidden" not in text
    m = reader.build_messages("ask", "PAPER", text)
    assert len(m) == 1 and "PAPER" in m[0]["content"] and "hidden" not in m[0]["content"]


def test_formalise_loop_with_a_fake_client(tmp_path):
    """The repair loop: first reply fails to compile, the second is accepted. No network, no Lean."""
    from types import SimpleNamespace as NS
    from organum_harness import formalise as F
    replies = ["```lean\nimport Organum\ndef x : Nat := sorry\n```", "```lean\nimport Organum\n-- ok\n/-! ## Not fitting\n- a thing: no unit\n-/\n```"]
    seen = []
    class C:
        class messages:
            @staticmethod
            def stream(**kw):
                seen.append(kw["messages"])
                t = replies[len(seen) - 1]
                m = NS(content=[NS(type="text", text=t)], stop_reason="end_turn",
                       usage=NS(input_tokens=10, output_tokens=5, cache_creation_input_tokens=0, cache_read_input_tokens=0))
                class Ctx:
                    def __enter__(self): return NS(get_final_message=lambda: m)
                    def __exit__(self, *a): return False
                return Ctx()
    orig, orig_x = F.compile_lean, F.records.extract
    F.compile_lean = lambda src, pkg, timeout=600, lean_path=None: orig(src, pkg, timeout) if "sorry" in src else (True, "")
    F.records.extract = lambda *a, **k: {"obs": [], "sources": [], "error": None}
    try:
        r = F.formalise("PAPER", "LIB", tmp_path, C)
    finally:
        F.compile_lean, F.records.extract = orig, orig_x
    assert r["ok"] and r["repairs"] == 1 and len(seen) == 2
    assert "forbidden" in r["attempts"][0]["compiler"] and r["attempts"][1]["not_fitting"] == ["a thing: no unit"]
    assert len(seen[1]) == 3 and "compiler reported" in seen[1][2]["content"]

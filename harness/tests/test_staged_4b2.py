"""MAT-READ-4b2: words are shown by name in the restatement's input, and the judge resumes from what it saved. No model call."""
import json
import re

from organum_harness import staged_3d, staged_4b
from test_staged_4b import reader


def test_the_mggac_record_is_shown_by_its_words_name(tmp_path):
    record = {"number": "1.09", "unit_h": "%", "obs_kind": "simulation", "source_note": "this paper",
              "types": {"S": "W3n.BenchmarkSystemSet", "P": "W3n.ErrorStatistic2", "C": "PUnit", "M": "W3c.MGGACFunctional"},
              "exprs": {"subject": '{ name := "41 solids" }', "property": "⟨⟩", "conditions": "PUnit.unit", "method": "⟨⟩"}}
    said = reader(tmp_path).fields_of(record)
    assert "method W3c.MGGACFunctional;" in said and "⟨⟩" not in said
    assert 'subject W3n.BenchmarkSystemSet { name := "41 solids" }; property W3n.ErrorStatistic2; conditions PUnit;' in said


def test_shown():
    f = staged_3d.shown
    assert f('{ formula := "MoS2" }', "W3b.MonolayerCompound") == 'W3b.MonolayerCompound { formula := "MoS2" }'
    assert f(".laboratory", "W3c.ExperimentalMeasurement2") == "W3c.ExperimentalMeasurement2.laboratory"
    assert f("W3c.BLOCFunctional.bloc", "W3c.BLOCFunctional") == "W3c.BLOCFunctional.bloc"
    assert f("⟨.scan⟩", "W3c.ScanFunctional") == "W3c.ScanFunctional ⟨.scan⟩"
    assert f("{ a := ⟨⟩, b := some 1 }", "L.X") == "L.X { b := some 1 }" and f("{ a := ⟨⟩ }", "L.X") == "L.X"


class Judge:
    """Restates and judges every id it is shown; stops (raises) after `limit` calls."""
    def __init__(self, limit=99):
        self.limit, self.calls = limit, []

    def json(self, stage, model, prompt):
        if len(self.calls) >= self.limit:
            raise KeyboardInterrupt
        self.calls.append(model)
        ids = re.findall(r"^(X\d+): ", prompt, re.M)
        return [{"id": i, "says": "s", "verdict": "different", "why": "w"} for i in ids]


def test_a_stopped_judge_resumes_without_redoing_what_it_saved(tmp_path):
    r = reader(tmp_path)
    r.judge_path = tmp_path / "judge.json"
    objs = [{"n": i} for i in range(5)]
    run = lambda: r.judge(objs, lambda o: f"f{o['n']}", lambda o: "q", size=2)
    r.m = Judge(limit=3)                       # batch 1 restated and judged, batch 2 restated, then stopped
    try:
        run()
    except KeyboardInterrupt:
        pass
    saved = json.loads(r.judge_path.read_text())
    assert sum("verdict" in v for v in saved.values()) == 2 and len(saved) == 4
    r.m = Judge()
    run()
    assert len(r.m.calls) == 3                 # batch 2: judge only; batch 3: restate and judge
    assert all(o["verdict"] == "different" and o["says"] == "s" for o in objs)
    r.m = Judge()
    run()
    assert r.m.calls == []
